/*
 * Per-character stack size limit for the in-game store ("stack expansion" product).
 */

#ifndef _STACK_LIMIT_H
#define _STACK_LIMIT_H

#include "Define.h"
#include "ObjectGuid.h"

class Player;
class ItemTemplate;

namespace StackLimit
{
    constexpr uint32 MinTier = 20;
    constexpr uint32 Step = 10;
    constexpr uint32 MaxTier = 500; // client DB2 cap until the global hotfix is raised to 1000

    void Load(ObjectGuid::LowType guid);
    void SetTier(ObjectGuid::LowType guid, uint32 tier);
    uint32 GetTier(ObjectGuid::LowType guid);
    uint32 GetMaxStackFor(Player const* player, ItemTemplate const* proto);
    uint32 GetMaxStackFor(ObjectGuid::LowType guid, ItemTemplate const* proto);
}

#endif
