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

#ifndef TRINITY_CHAT_BRIDGE_H
#define TRINITY_CHAT_BRIDGE_H

#include "Define.h"

// Launcher chat bridge, stage 2 (launcher -> game). The launcher chat service inserts rows into characters.chat_bridge_in
// (sender, message); once a second the world reads them, deletes them and posts "[General] [<sender> (Launcher)]: <text>" to
// everybody in the world-wide general channel (ChatChannels id 1) as SayAs (not a player, so it is never mirrored back).
// Switched on with worldserver.conf Forever.ChatBridge.Enabled (the same key as stage 1, game -> launcher).
namespace ChatBridge
{
    TC_GAME_API void Update(uint32 diff);
}

#endif
