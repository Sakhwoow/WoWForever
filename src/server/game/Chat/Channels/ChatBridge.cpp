/*
 * This file is part of the TrinityCore Project. See AUTHORS file for Copyright information
 *
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <http://www.gnu.org/licenses/>.
 */

#include "ChatBridge.h"
#include "AsyncCallbackProcessor.h"
#include "Channel.h"
#include "ChannelMgr.h"
#include "Config.h"
#include "DatabaseEnv.h"
#include "Log.h"
#include "Player.h"
#include "RealmList.h"
#include "Timer.h"
#include "Util.h"
#include "WorldSession.h"
#include <string>
#include <unordered_map>

namespace
{
    constexpr uint32 BRIDGE_CHANNEL_ID = 1;         // ChatChannels id of the world-wide "General"
    constexpr uint32 POLL_INTERVAL_MS = 1000;
    constexpr uint32 MAX_ROWS_PER_POLL = 20;

    QueryCallbackProcessor _queries;
    IntervalTimer _pollTimer;
    bool _timerInit = false;
    bool _polling = false;

    // The launcher chat settings of the player (acore_site.chat_profiles.src) also apply in the game. A source switched off there
    // is not delivered: VKontakte and Telegram by their own switches, launcher messages by the switch of this world ("pve" on PvE,
    // "hc" on Hardcore), as the launcher has no switch of its own. System announcements are always delivered.
    constexpr uint32 PREFS_INTERVAL_MS = 10000;
    constexpr uint32 HARDCORE_REALM_ID = 73;

    enum BridgeSource : uint8
    {
        SOURCE_SYSTEM   = 0,
        SOURCE_VK       = 1,
        SOURCE_TG       = 2,
        SOURCE_LAUNCHER = 4
    };

    // mask of BridgeSource the player does not want, only for players who switched something off
    std::unordered_map<uint32, uint8> _hiddenByAccount;     // game account id
    std::unordered_map<uint32, uint8> _hiddenByBnet;        // Battle.net account id (other game accounts of the same player)
    uint32 _prefsTimeLeft = 0;                              // 0: read at once after the world start
    bool _prefsUnavailableLogged = false;

    bool SwitchedOff(std::string const& settings, char const* source)
    {
        // the chat service stores JSON.stringify output, without spaces: {"vk":"off","tg":"gen","pve":"tab","hc":"gen"}
        return settings.find(std::string("\"") + source + "\":\"off\"") != std::string::npos;
    }

    void ForgetSettings()
    {
        _hiddenByAccount.clear();
        _hiddenByBnet.clear();
    }

    void LoadSettings(QueryResult result)
    {
        ForgetSettings();
        if (!result)
            return;

        char const* world = sRealmList->GetCurrentRealmId().Realm == HARDCORE_REALM_ID ? "hc" : "pve";
        do
        {
            Field* fields = result->Fetch();
            std::string const settings = fields[2].GetString();
            uint8 hidden = 0;
            if (SwitchedOff(settings, "vk"))
                hidden |= SOURCE_VK;
            if (SwitchedOff(settings, "tg"))
                hidden |= SOURCE_TG;
            if (SwitchedOff(settings, world))
                hidden |= SOURCE_LAUNCHER;
            if (!hidden)
                continue;

            _hiddenByAccount[fields[0].GetUInt32()] = hidden;
            if (uint32 bnetAccount = fields[1].GetUInt32())
                _hiddenByBnet[bnetAccount] = hidden;
        } while (result->NextRow());
    }

    void RefreshSettings()
    {
        // The tables belong to the site. A missing column or table in a query makes the core abort, so look before reading: the
        // columns are also invisible here without the SELECT grant. In both cases nothing is hidden.
        _queries.AddCallback(LoginDatabase.AsyncQuery(
            "SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = 'acore_site' AND "
            "((table_name = 'chat_profiles' AND column_name IN ('account_id', 'src')) OR "
            "(table_name = 'forever_shop_account_link' AND column_name IN ('site_user_id', 'game_account_id', 'bnet_account_id')))")
            .WithChainingCallback([](QueryCallback& callback, QueryResult result)
        {
            if (!result || result->Fetch()[0].GetUInt64() != 5)
            {
                ForgetSettings();
                if (!_prefsUnavailableLogged)
                    TC_LOG_ERROR("server.worldserver", "Chat bridge: the launcher chat settings are not readable (acore_site.chat_profiles "
                        "and forever_shop_account_link), every player gets all messages");
                _prefsUnavailableLogged = true;
                return;
            }

            _prefsUnavailableLogged = false;
            callback.SetNextQuery(LoginDatabase.AsyncQuery(
                "SELECT l.game_account_id, l.bnet_account_id, p.src FROM acore_site.chat_profiles p "
                "JOIN acore_site.forever_shop_account_link l ON l.site_user_id = p.account_id WHERE p.src LIKE '%\"off\"%'"));
        })
            .WithCallback([](QueryResult result)
        {
            LoadSettings(std::move(result));
        }));
    }

    bool IsHidden(Player const* player, BridgeSource source)
    {
        WorldSession const* session = player->GetSession();
        auto itr = _hiddenByAccount.find(session->GetAccountId());
        if (itr != _hiddenByAccount.end())
            return (itr->second & source) != 0;

        itr = _hiddenByBnet.find(session->GetBattlenetAccountId());
        return itr != _hiddenByBnet.end() && (itr->second & source) != 0;
    }

    // WoW chat escapes (|c colours, |H links, |T textures) would let launcher users fake item links: no '|' at all
    std::string Clean(std::string const& text, size_t maxLength)
    {
        std::string out;
        for (char c : text)
        {
            if (c == '|')
                c = '/';
            else if (c == '\r' || c == '\n' || c == '\t')
                c = ' ';
            out += c;
        }
        if (utf8length(out) > maxLength)
            utf8truncate(out, maxLength);
        return out;
    }

    // The line of a message that did not come from the game: "[1. Общий][ВКонтакте] GM Name: text" (owner, 25.12.2026). A channel
    // message cannot carry a label before the name (the client draws the name itself, in brackets), so the whole line is built
    // here, in the colour of the General chat and with the labels of the launcher.
    std::string Line(char const* label, char const* labelColor, std::string const& name, bool gm, std::string const& body)
    {
        std::string line = Trinity::StringFormat("|cffffc0c0[1. Общий]|r|cff{}[{}]|r ", labelColor, label);
        if (gm)
            line += "|cff5ec8ffGM " + name + ":|r |cffffc0c0" + body + "|r";
        else
            line += "|cffffc0c0" + name + ": " + body + "|r";
        return line;
    }

    void Post(std::string const& sender, std::string const& text, std::string const& src, bool gm)
    {
        // "vk:Name" and "tg:Name" come from the VKontakte and Telegram chats, src "forum" from the forum chat, everything else
        // from the launcher. Announcements of the server ("СЕРВЕР") stay a channel message.
        std::string who = sender;
        char const* label = "Лаунчер";
        char const* labelColor = "ffd100";
        BridgeSource source = who == "СЕРВЕР" ? SOURCE_SYSTEM : SOURCE_LAUNCHER;
        if (who.compare(0, 3, "vk:") == 0)
        {
            who.erase(0, 3);
            label = "ВКонтакте";
            labelColor = "7ba3d6";
            source = SOURCE_VK;
        }
        else if (who.compare(0, 3, "tg:") == 0)   // Telegram group (bridge on the owner's PC, 21.12.2026)
        {
            who.erase(0, 3);
            label = "Telegram";
            labelColor = "2aabee";
            source = SOURCE_TG;
        }
        else if (src == "forum")   // hidden together with the launcher messages: players have no switch of its own for the forum
        {
            label = "Форум";
            labelColor = "ff9f40";
        }
        std::string name = Clean(who, 20);
        if (gm && name.compare(0, 3, "GM ") == 0)
            name.erase(0, 3);
        std::string const body = Clean(text, 255);
        if (body.empty())
            return;

        std::function<bool(Player const*)> skip;
        if (source != SOURCE_SYSTEM && (!_hiddenByAccount.empty() || !_hiddenByBnet.empty()))
            skip = [source](Player const* listener) { return IsHidden(listener, source); };

        // src "keeper": the Keeper of Azeroth is shown by name only, without a source label (owner, 25.12.2026)
        std::string const line = src == "keeper"
            ? Trinity::StringFormat("|cffffc0c0[1. Общий]|r|cff5ec8ff[{}]|r|cffffc0c0: {}|r", name, body)
            : Line(label, labelColor, name, gm, body);

        // one shared channel with cross-faction channels (ForTeam returns the same manager), else one per faction
        ChannelMgr* done = nullptr;
        for (Team team : { ALLIANCE, HORDE })
        {
            ChannelMgr* mgr = ChannelMgr::ForTeam(team);
            if (!mgr || mgr == done)
                continue;
            done = mgr;
            if (Channel* channel = mgr->FindSystemChannel(BRIDGE_CHANNEL_ID))
            {
                if (source == SOURCE_SYSTEM)
                    channel->SayAs(name + " (Лаунчер)", body, skip);
                else
                    channel->SystemLine(line, skip);
            }
        }
    }
}

void ChatBridge::Update(uint32 diff)
{
    _queries.ProcessReadyCallbacks();

    if (!sConfigMgr->GetBoolDefault("Forever.ChatBridge.Enabled", false))
        return;

    if (_prefsTimeLeft <= diff)
    {
        _prefsTimeLeft = PREFS_INTERVAL_MS;
        RefreshSettings();
    }
    else
        _prefsTimeLeft -= diff;

    if (!_timerInit)
    {
        _pollTimer.SetInterval(POLL_INTERVAL_MS);
        _timerInit = true;
    }
    _pollTimer.Update(diff);
    if (!_pollTimer.Passed() || _polling)
        return;
    _pollTimer.Reset();
    _polling = true;

    _queries.AddCallback(CharacterDatabase.AsyncQuery(
        Trinity::StringFormat("SELECT id, sender, message, src, gm FROM chat_bridge_in ORDER BY id LIMIT {}", MAX_ROWS_PER_POLL).c_str())
        .WithCallback([](QueryResult result)
    {
        _polling = false;
        if (!result)
            return;

        uint64 lastId = 0;
        do
        {
            Field* fields = result->Fetch();
            lastId = fields[0].GetUInt64();
            Post(fields[1].GetString(), fields[2].GetString(), fields[3].GetString(), fields[4].GetUInt8() != 0);
        } while (result->NextRow());

        // the rows are gone as soon as they are posted (a world restart between the two loses at most one second of messages)
        CharacterDatabase.PExecute("DELETE FROM chat_bridge_in WHERE id <= {}", lastId);
    }));
}
