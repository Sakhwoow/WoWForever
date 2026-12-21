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
#include "Timer.h"
#include "Util.h"
#include <string>

namespace
{
    constexpr uint32 BRIDGE_CHANNEL_ID = 1;         // ChatChannels id of the world-wide "General"
    constexpr uint32 POLL_INTERVAL_MS = 1000;
    constexpr uint32 MAX_ROWS_PER_POLL = 20;

    QueryCallbackProcessor _queries;
    IntervalTimer _pollTimer;
    bool _timerInit = false;
    bool _polling = false;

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

    void Post(std::string const& sender, std::string const& text)
    {
        // a sender written as "vk:Name" comes from the VKontakte chat (chat service, 21.12.2026): shown as "Name (ВК)" instead of "(Лаунчер)"
        std::string who = sender;
        std::string tag = " (Лаунчер)";
        if (who.compare(0, 3, "vk:") == 0)
        {
            who.erase(0, 3);
            tag = " (ВК)";
        }
        else if (who.compare(0, 3, "tg:") == 0)   // Telegram group (bridge on the owner's PC, 21.12.2026)
        {
            who.erase(0, 3);
            tag = " (ТГ)";
        }
        std::string const name = Clean(who, 20) + tag;
        std::string const body = Clean(text, 255);
        if (body.empty())
            return;

        // one shared channel with cross-faction channels (ForTeam returns the same manager), else one per faction
        ChannelMgr* done = nullptr;
        for (Team team : { ALLIANCE, HORDE })
        {
            ChannelMgr* mgr = ChannelMgr::ForTeam(team);
            if (!mgr || mgr == done)
                continue;
            done = mgr;
            if (Channel* channel = mgr->FindSystemChannel(BRIDGE_CHANNEL_ID))
                channel->SayAs(name, body);
        }
    }
}

void ChatBridge::Update(uint32 diff)
{
    _queries.ProcessReadyCallbacks();

    if (!sConfigMgr->GetBoolDefault("Forever.ChatBridge.Enabled", false))
        return;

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
        Trinity::StringFormat("SELECT id, sender, message FROM chat_bridge_in ORDER BY id LIMIT {}", MAX_ROWS_PER_POLL).c_str())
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
            Post(fields[1].GetString(), fields[2].GetString());
        } while (result->NextRow());

        // the rows are gone as soon as they are posted (a world restart between the two loses at most one second of messages)
        CharacterDatabase.PExecute("DELETE FROM chat_bridge_in WHERE id <= {}", lastId);
    }));
}
