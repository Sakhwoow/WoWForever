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
#include "ChatPackets.h"
#include "Config.h"
#include "DatabaseEnv.h"
#include "Log.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "RealmList.h"
#include "Timer.h"
#include "Util.h"
#include "WorldSession.h"
#include <cstdlib>
#include <sstream>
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
    bool _pollingWhispers = false;

    // The name the answers come from, in reserved_name. Two words on purpose (#467): the client puts the sender name after "/w" on the reply key, and it reads two words as name and surname, so a one-word name ate the first word of the answer (#467)
    char const* const KEEPER_NAME = "Хранитель Азерота";

    enum WhisperKind : uint8
    {
        WHISPER_TO_KEEPER     = 0,
        WHISPER_NOT_DELIVERED = 1
    };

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
        SOURCE_LAUNCHER = 4,
        SOURCE_OTHER_WORLD = 8   // lines of the other Forever world, hidden by the player's switch of that world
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
        char const* other = sRealmList->GetCurrentRealmId().Realm == HARDCORE_REALM_ID ? "pve" : "hc";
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
            if (SwitchedOff(settings, other))
                hidden |= SOURCE_OTHER_WORLD;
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

    // «Общий» can sit in a chat window of its own that shows no system messages (the player's saved chat settings). A system
    // line would land in another window for such a player, so they get a channel message instead (owner, 26.12.2026).
    bool KeepsGeneralApart(Player const* player)
    {
        std::istringstream settings(player->GetSession()->GetAccountData(PER_CHARACTER_CHAT_CACHE)->Data);
        std::string const general = "Общий";
        bool inWindow = false, inMessages = false, inChannels = false;
        bool visible = false, hasGeneral = false, hasSystem = false;
        bool apart = false, together = false;

        for (std::string line; std::getline(settings, line); )
        {
            while (!line.empty() && (line.back() == '\r' || line.back() == ' '))
                line.pop_back();

            if (line.rfind("WINDOW ", 0) == 0)
            {
                inWindow = true;
                inMessages = inChannels = visible = hasGeneral = hasSystem = false;
            }
            else if (!inWindow)
                continue;
            else if (line == "SHOWN 1" || (line.rfind("DOCKED ", 0) == 0 && line != "DOCKED 0"))
                visible = true;
            else if (line == "MESSAGES")
                inMessages = true;
            else if (line == "CHANNELS")
                inChannels = true;
            else if (line == "END")
            {
                if (inMessages || inChannels)
                    inMessages = inChannels = false;
                else
                {
                    inWindow = false;
                    if (visible && hasGeneral)
                        (hasSystem ? together : apart) = true;
                }
            }
            else if (inMessages && line == "SYSTEM")
                hasSystem = true;
            else if (inChannels && (line == general || line == "General"))
                hasGeneral = true;
            else if (line.rfind("ZONECHANNELS ", 0) == 0 && (std::strtoull(line.c_str() + 13, nullptr, 10) & 1))
                hasGeneral = true;
        }

        return apart && !together;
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
        else if (src == "pve")   // the other Forever world (owner, 27.12.2026: every world sees every other one)
        {
            label = "Forever PvE";
            labelColor = "8fd460";
            source = SOURCE_OTHER_WORLD;
        }
        else if (src == "hc")
        {
            label = "Forever HC";
            labelColor = "ff6b5b";
            source = SOURCE_OTHER_WORLD;
        }
        else if (src == "x1")
        {
            label = "WotLK Classic x1";
            labelColor = "ffffff";
        }
        else if (src == "x3")
        {
            label = "WotLK TBC x3";
            labelColor = "ff8fcb";
        }
        else if (src == "x5")
        {
            label = "WotLK x5";
            labelColor = "4fe3a5";
        }
        else if (src == "tst")
        {
            label = "WotLK Test";
            labelColor = "ff4040";
        }
        else if (src == "cls")
        {
            label = "Classic 1.12";
            labelColor = "8c96ff";
        }
        else if (src == "leg")
        {
            label = "Legion";
            labelColor = "ffe14d";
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
        // from and message are the channel variant of the same line, for those who keep General in a window of its own.
        std::string const line = src == "keeper"
            ? Trinity::StringFormat("|cffffc0c0[1. Общий]|r|cff5ec8ff[{}]|r|cffffc0c0: {}|r", name, body)
            : Line(label, labelColor, name, gm, body);
        // The client draws the sender itself, in brackets, so the source takes the sender's place and the nick opens the
        // text: "[1. Общий] [ВКонтакте]: GM Name: text" (owner, 26.12.2026: the source first, then the nick).
        std::string const from = src == "keeper" ? name : std::string(label);
        std::string const message = src == "keeper" ? body
            : gm ? Trinity::StringFormat("|cff5ec8ffGM {}:|r {}", name, body) : name + ": " + body;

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
                {
                    channel->SystemLine(line, [&skip](Player const* listener) { return (skip && skip(listener)) || KeepsGeneralApart(listener); });
                    channel->SayAs(from, message, [&skip](Player const* listener) { return (skip && skip(listener)) || !KeepsGeneralApart(listener); });
                }
            }
        }
    }
    void QueueWhisper(WhisperKind kind, uint64 guid, std::string name, uint8 level, uint8 team, std::string text)
    {
        CharacterDatabase.EscapeString(name);
        CharacterDatabase.EscapeString(text);
        CharacterDatabase.PExecute("INSERT INTO chat_whisper_out (kind, guid, name, level, team, message) VALUES ({}, {}, '{}', {}, {}, '{}')",
            uint32(kind), guid, name, uint32(level), uint32(team), text);
    }

    // CHAT_MSG_WHISPER from the Keeper, or CHAT_MSG_WHISPER_INFORM ("To [...]") about the player's own line
    void SendKeeperWhisper(Player const* player, ChatMsg type, std::string const& text)
    {
        WorldPackets::Chat::Chat packet;
        packet.Initialize(type, LANG_UNIVERSAL, nullptr, nullptr, text);
        packet.SenderName = KEEPER_NAME;
        packet.TargetName = KEEPER_NAME;
        packet.FakeSenderName = true;               // a name without a character behind it
        player->SendDirectMessage(packet.Write());
    }

    void PollWhispers()
    {
        if (_pollingWhispers)
            return;
        _pollingWhispers = true;

        _queries.AddCallback(CharacterDatabase.AsyncQuery(
            Trinity::StringFormat("SELECT id, target, message FROM chat_whisper_in ORDER BY id LIMIT {}", MAX_ROWS_PER_POLL).c_str())
            .WithCallback([](QueryResult result)
        {
            _pollingWhispers = false;
            if (!result)
                return;

            uint64 lastId = 0;
            do
            {
                Field* fields = result->Fetch();
                lastId = fields[0].GetUInt64();
                std::string target = fields[1].GetString();
                std::string const body = Clean(fields[2].GetString(), 255);
                if (body.empty() || !normalizePlayerName(target))
                    continue;

                if (Player const* player = ObjectAccessor::FindConnectedPlayerByName(target))
                    SendKeeperWhisper(player, CHAT_MSG_WHISPER, body);
                else
                    QueueWhisper(WHISPER_NOT_DELIVERED, 0, target, 0, 0, body);
            } while (result->NextRow());

            CharacterDatabase.PExecute("DELETE FROM chat_whisper_in WHERE id <= {}", lastId);
        }));
    }
}

bool ChatBridge::WhisperKeeper(Player* sender, std::string const& target, std::string const& text)
{
    if (sender->GetSession()->IsBot() || !sConfigMgr->GetBoolDefault("Forever.ChatBridge.Enabled", false))
        return false;

    // "target" has passed normalizePlayerName: first letter upper case, the rest lower case
    if (target != "Хранитель" && target != "Джарвис" && target != "Овчарка" && target != "Хранитель азерота")
        return false;

    QueueWhisper(WHISPER_TO_KEEPER, sender->GetGUID().GetCounter(), sender->GetName(), sender->GetLevel(), uint8(sender->GetTeamId()), text);
    SendKeeperWhisper(sender, CHAT_MSG_WHISPER_INFORM, text);
    return true;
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
    if (!_pollTimer.Passed())
        return;
    _pollTimer.Reset();
    PollWhispers();
    if (_polling)
        return;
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
