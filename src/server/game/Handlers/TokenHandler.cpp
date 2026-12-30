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

#include "CharacterCache.h"
#include "CharmInfo.h"
#include "Chat.h"
#include "Config.h"
#include "DB2Stores.h"
#include "DatabaseEnv.h"
#include "GameTime.h"
#include "Item.h"
#include "ItemEnchantmentMgr.h"
#include "ItemTemplate.h"
#include "Log.h"
#include "Mail.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Opcodes.h"
#include "Pet.h"
#include "Player.h"
#include "PlayerDump.h"
#include "Random.h"
#include "RealmList.h"
#include "ShopBoost.h"
#include "ShopWallet.h"
#include "StackLimit.h"
#include "SpellMgr.h"
#include "StringConvert.h"
#include "StringFormat.h"
#include "TokenPackets.h"
#include "World.h"
#include "WorldPacket.h"
#include "World.h"
#include "WorldSession.h"
#include <atomic>
#include <algorithm>
#include <mutex>
#include <set>
#include <unordered_map>

void WorldSession::HandleCommerceTokenGetLog(WorldPackets::Token::CommerceTokenGetLog& commerceTokenGetLog)
{
    WorldPackets::Token::CommerceTokenGetLogResponse response;

    response.ClientToken = commerceTokenGetLog.ClientToken;
    response.Result = TOKEN_RESULT_ERROR_DISABLED;

    SendPacket(response.Write());
}

void WorldSession::HandleCommerceTokenGetMarketPrice(WorldPackets::Token::CommerceTokenGetMarketPrice& commerceTokenGetMarketPrice)
{
    WorldPackets::Token::CommerceTokenGetMarketPriceResponse response;

    response.Price = 0;
    response.ClientToken = commerceTokenGetMarketPrice.ClientToken;
    response.Result = TOKEN_RESULT_ERROR_DISABLED;

    SendPacket(response.Write());
}

// Classic 1.60 catalog shop: the client asks at login when it last fetched the catalog. CLASSIC_CATALOG_PROBE: layout not
// known yet (decoder captured while this reply arrives); send "never" as an int64 timestamp.
void WorldSession::HandleGetLastCatalogFetch(WorldPackets::Null& /*null*/)
{
    WorldPacket data(SMSG_LAST_CATALOG_FETCH_RESPONSE, 8);
    data << int64(0);
    SendPacket(&data);
}

// Classic 1.60 in-game Store, products from the world tables shop_group / shop_product / shop_product_action, plus the Gold
// Market tab built from the characters table shop_gold_listing (gold sold by players for points).
// Classic.Shop.Enabled = 0 answers like the official server (result 2, nothing for sale).
// Prices are shop points; the client shows fixed point / 10000 in its currency format.
static constexpr uint64 ShopPriceFixedPoint(uint32 points) { return uint64(points) * 10000; }

static bool IsStackExpansionProduct(ShopProduct const& product)
{
    return std::ranges::any_of(product.Actions, [](ShopProductAction const& action) { return action.Action == ShopAction::StackExpansion; });
}

static uint32 GetStackExpansionPrice(uint32 tier)
{
    return tier > StackLimit::MinTier ? tier - StackLimit::MinTier + StackLimit::Step : StackLimit::Step;
}

static uint32 GetShopProductPrice(ShopProduct const& product, ObjectGuid target)
{
    if (IsStackExpansionProduct(product))
        return GetStackExpansionPrice(StackLimit::GetTier(target.GetCounter()));
    return product.Price;
}

namespace
{
std::string_view CheckCharacterLoggedOut(uint32 accountId, ObjectGuid character);
std::string_view CheckCharacterTransfer(uint32 accountId, ObjectGuid character, uint32 destinationRealmAddress);
bool BeginCharacterTransfer(uint32 accountId, ObjectGuid character, uint32 destinationRealmAddress);

constexpr uint32 GoldMarketGroupID = 0x40000000;
constexpr uint32 GoldMarketProductBase = 0x40000000;    // product id = base + listing id
constexpr uint32 GoldMarketMaxListings = 500;

struct GoldListing
{
    uint32 ID = 0;
    uint32 SellerAccount = 0;
    uint32 Gold = 0;
    uint32 Price = 0;
};

ShopProduct MakeGoldListingProduct(GoldListing const& listing)
{
    ShopProduct product;
    product.ID = GoldMarketProductBase + listing.ID;
    product.GroupID = GoldMarketGroupID;
    product.Name = Trinity::StringFormat("{} золота", listing.Gold);
    product.Description = "Золото от другого игрока для этого персонажа.";
    product.IconFileDataID = 133784;    // inv_misc_coin_01
    product.Price = listing.Price;
    product.Actions.push_back({ .Action = ShopAction::Gold, .Param1 = int32(std::min<uint64>(uint64(listing.Gold) * GOLD, std::numeric_limits<int32>::max())) });
    product.InGameOnly = true;
    return product;
}

Optional<GoldListing> GetGoldListing(uint32 listingId)
{
    if (QueryResult result = CharacterDatabase.PQuery("SELECT ID, SellerAccount, Gold, Price FROM shop_gold_listing WHERE ID = {}", listingId))
    {
        Field* fields = result->Fetch();
        return GoldListing{ .ID = fields[0].GetUInt32(), .SellerAccount = fields[1].GetUInt32(), .Gold = fields[2].GetUInt32(), .Price = fields[3].GetUInt32() };
    }
    return {};
}

// a product from the world tables or a Gold Market listing (built into storage)
ShopProduct const* FindShopProduct(uint32 productId, Optional<ShopProduct>& storage, Optional<GoldListing>& listing)
{
    if (ShopProduct const* product = sObjectMgr->GetShopProduct(productId))
        return product;

    if (productId > GoldMarketProductBase)
    {
        listing = GetGoldListing(productId - GoldMarketProductBase);
        if (listing)
            return &storage.emplace(MakeGoldListingProduct(*listing));
    }
    return nullptr;
}
}

void WorldSession::HandleBattlePayGetProductList(WorldPackets::Null& /*null*/)
{
    SendShopProductList();
    SendShopDistributionList();
}

// boost / character service tokens of the account (also sent with the character list, see HandleCharEnum)
void WorldSession::SendShopDistributionList()
{
    WorldPackets::BattlePay::DistributionListResponse distributions;
    // Hardcore Character Transfer token on the character screen: on realms whose characters may leave once dead (transfer rules), while
    // the account has a dead character there (died before or after, like official); anywhere with Classic.Shop.VasTest
    if (sConfigMgr->GetBoolDefault("Classic.Shop.Enabled", false) && (sConfigMgr->GetBoolDefault("Classic.Shop.VasTest", false) ||
        (LoginDatabase.PQuery("SELECT 1 FROM character_transfer_rule WHERE SourceRealm = {} AND DeadOnly = 1", sRealmList->GetCurrentRealmId().Realm) &&
         CharacterDatabase.PQuery("SELECT 1 FROM characters WHERE account = {} AND deleteDate IS NULL AND (playerFlags & {} OR health = 0) LIMIT 1",
            GetAccountId(), uint32(PLAYER_FLAGS_GHOST)))))
    {
        WorldPackets::BattlePay::DistributionObject& distribution = distributions.Distributions.emplace_back();
        distribution.DistributionID = 1;
        distribution.DeliverableID = 900001;
        distribution.PurchaseID = 1;
        WorldPackets::BattlePay::Deliverable& token = distribution.Product.emplace();
        token.DeliverableID = 900001;
        token.Type = 39;                // HardcoreCharacterTransfer
        token.Flags = 0x400;            // character service token
        uint32 const price = uint32(std::max(sConfigMgr->GetIntDefault("Classic.Shop.HardcoreTransferPrice", 1499), 0));
        token.Name = price ? Trinity::StringFormat("Перенос хардкорного персонажа за {} бонусов", price) : std::string("Перенос хардкорного персонажа");
    }

    // character boost tokens of the account (auth.account_boost_token): a boost button for each boost type on the character screen
    if (sConfigMgr->GetBoolDefault("Classic.Shop.Enabled", false))
        if (QueryResult boosts = LoginDatabase.PQuery("SELECT ID, BoostType FROM account_boost_token WHERE AccountID = {} AND UsedGuid = 0", GetAccountId()))
        {
            do
            {
                distributions.Distributions.push_back(MakeBoostDistribution((*boosts)[0].GetUInt32(), (*boosts)[1].GetUInt32(), 1));
            } while (boosts->NextRow());
        }

    SendPacket(distributions.Write());
}

// a character boost token as the client's distribution: deliverable Type 1, BoostID = boost type (GetUpgradeDistributions, 70058
// 0x242A220); status 1 = usable
WorldPackets::BattlePay::DistributionObject WorldSession::MakeBoostDistribution(uint32 tokenId, uint32 boostType, int32 status)
{
    WorldPackets::BattlePay::DistributionObject distribution;
    distribution.DistributionID = BoostDistributionIdBase + tokenId;
    distribution.Status = status;
    distribution.DeliverableID = 800000 + boostType;
    distribution.PurchaseID = distribution.DistributionID;
    WorldPackets::BattlePay::Deliverable& boost = distribution.Product.emplace();
    boost.DeliverableID = distribution.DeliverableID;
    boost.Type = 1;
    boost.BoostID = int32(boostType);
    boost.Name = "Буст персонажа";
    return distribution;
}

// boost button used: the character (offline, below the boost level) is raised to the boost level and gets the boost's items by mail
void WorldSession::HandleBattlePayDistributionAssignToTarget(WorldPackets::BattlePay::DistributionAssignToTarget& assign)
{
    WorldPackets::BattlePay::StartDistributionAssignToTargetResponse response;
    response.ClientToken = assign.ClientToken;
    response.DistributionID = assign.DistributionID;

    uint32 tokenId = assign.DistributionID > BoostDistributionIdBase ? uint32(assign.DistributionID - BoostDistributionIdBase) : 0;
    QueryResult token = tokenId ? LoginDatabase.PQuery("SELECT BoostType FROM account_boost_token WHERE ID = {} AND AccountID = {} AND UsedGuid = 0",
        tokenId, GetAccountId()) : nullptr;
    uint32 boostType = token ? (*token)[0].GetUInt32() : 0;
    uint8 boostLevel = boostType == 4 ? 50 : boostType == 8 ? 70 : boostType == 11 ? 80 : 60;   // CharacterServiceInfo boost levels

    std::string_view error;
    QueryResult character = CharacterDatabase.PQuery("SELECT level, class FROM characters WHERE guid = {} AND account = {} AND deleteDate IS NULL",
        assign.TargetCharacter.GetCounter(), GetAccountId());
    if (!token)
        error = "такого буста нет";
    else if (!character || !IsLegitCharacterForAccount(assign.TargetCharacter))
        error = "это не ваш персонаж";
    else if ((*character)[0].GetUInt8() >= boostLevel)
        error = "персонаж уже достиг этого уровня";
    else
        error = CheckCharacterLoggedOut(GetAccountId(), assign.TargetCharacter);

    TC_LOG_INFO("entities.player", "Shop: boost token {} (type {}) for {} by account {}, spec choice {}: {}", tokenId, boostType,
        assign.TargetCharacter.ToString(), GetAccountId(), assign.ProductChoice, error.empty() ? "ok" : error);

    if (!error.empty())
    {
        response.Result = 1;
        SendPacket(response.Write());
        WorldPackets::BattlePay::CharacterUpgradeState aborted(SMSG_CHARACTER_UPGRADE_ABORTED);
        aborted.Character = assign.TargetCharacter;
        SendPacket(aborted.Write());
        return;
    }

    LoginDatabase.DirectPExecute("UPDATE account_boost_token SET UsedRealm = {}, UsedGuid = {}, UsedTime = NOW() WHERE ID = {}",
        sRealmList->GetCurrentRealmId().Realm, assign.TargetCharacter.GetCounter(), tokenId);

    SendPacket(response.Write());

    WorldPackets::BattlePay::DistributionUpdate used;
    used.Distribution = MakeBoostDistribution(tokenId, boostType, 2);
    used.Distribution.Revoked = true;
    SendPacket(used.Write());

    WorldPackets::BattlePay::CharacterUpgradeState started(SMSG_CHARACTER_UPGRADE_STARTED);
    started.Character = assign.TargetCharacter;
    SendPacket(started.Write());

    // the character is offline: level in the database (stats, talent points and spells follow at login; spells from trainers)
    CharacterDatabase.DirectPExecute("UPDATE characters SET level = {}, xp = 0 WHERE guid = {}", boostLevel, assign.TargetCharacter.GetCounter());
    sCharacterCache->UpdateCharacterLevel(assign.TargetCharacter, boostLevel);
    // the set and the gold are given at the character's first login (ShopBoost::GrantBoostSet), together with the class spells and
    // skills: worn at once, no trip to a mailbox
    ShopBoost::MarkPending(assign.TargetCharacter.GetCounter(), boostType);

    WorldPackets::BattlePay::CharacterUpgradeState complete(SMSG_CHARACTER_UPGRADE_COMPLETE);
    complete.Character = assign.TargetCharacter;
    SendPacket(complete.Write());
}

// Classic 1.60 character services, work in progress (Classic.Shop.VasTest). The Store's character service window (and the character
// screen's service token) ask for the account's characters and the target realms. For now: the characters of this realm.
void WorldSession::HandleGetVasAccountCharacterList(WorldPackets::BattlePay::GetVasAccountCharacterList& request)
{
    TC_LOG_DEBUG("network", "Shop: VAS character list request {} {}", request.Unknown1, request.Unknown2);
    WorldPackets::BattlePay::GetVasAccountCharacterListResult result;
    result.ClientToken = request.Unknown1;
    result.Unknown = request.Unknown2;

    uint32 realmAddress = sRealmList->GetCurrentRealmId().GetAddress();
    std::shared_ptr<Realm const> realm = sRealmList->GetCurrentRealm();
    if (QueryResult characters = CharacterDatabase.PQuery("SELECT guid, name, race, class, gender, level FROM characters WHERE account = {} AND deleteDate IS NULL ORDER BY name", GetAccountId()))
    {
        do
        {
            Field* fields = characters->Fetch();
            WorldPackets::BattlePay::VasCharacter& character = result.Characters.emplace_back();
            character.Guid = ObjectGuid::Create<HighGuid::Player>(fields[0].GetUInt64());
            character.WowAccountGuid = ObjectGuid::Create<HighGuid::WowAccount>(GetAccountId());
            character.VirtualRealmAddress = realmAddress;
            character.Name = fields[1].GetString();
            character.Race = int8(fields[2].GetUInt8());
            character.Class = int8(fields[3].GetUInt8());
            character.Sex = int8(fields[4].GetUInt8());
            character.Level = fields[5].GetUInt8();
            character.RealmName = realm ? realm->Name : "";
        } while (characters->NextRow());
    }
    SendPacket(result.Write());
}

void WorldSession::HandleGetVasTransferTargetRealmList(WorldPackets::BattlePay::GetVasTransferTargetRealmList& request)
{
    TC_LOG_DEBUG("network", "Shop: VAS target realm list request {} {}", request.Unknown1, request.Unknown2);
    WorldPackets::BattlePay::GetVasTransferTargetRealmListResult result;
    result.Unknown1 = request.Unknown1;     // client token
    result.Unknown2 = 0;                    // result, 0 = ok
    result.Unknown3 = request.Unknown2;     // the client sends it back in its character list request (15 = character transfer)
    Battlenet::RealmHandle current = sRealmList->GetCurrentRealmId();
    if (QueryResult realms = LoginDatabase.PQuery("SELECT id, name FROM realmlist WHERE id <> {} ORDER BY id", current.Realm))
    {
        do
        {
            WorldPackets::BattlePay::VasTransferTargetRealm& realm = result.Realms.emplace_back();
            realm.RealmAddress = Battlenet::RealmHandle(current.Region, current.Site, (*realms)[0].GetUInt32()).GetAddress();
            realm.Name = (*realms)[1].GetString();
        } while (realms->NextRow());
    }
    SendPacket(result.Write());
}

// target side of a realm transfer: load the dumps addressed to this realm onto the same account (a taken name loads with a
// temporary one and the character renames at login); called at start and every minute (classic_shop_commands.cpp)
void WorldSession::ProcessIncomingCharacterTransfers()
{
    uint32 realmId = sRealmList->GetCurrentRealmId().Realm;

    // the dump loader commits in the background: a load counts as done once the character is really there (status 3 -> 1);
    // a rejected one (e.g. a duplicate key) becomes failed, so a GM can retry or return it (the dump stays in the row)
    if (QueryResult loaded = LoginDatabase.PQuery("SELECT ID, TargetGuid, Name FROM character_transfer WHERE TargetRealm = {} AND Status = 3", realmId))
    {
        do
        {
            Field* fields = loaded->Fetch();
            bool arrived = CharacterDatabase.PQuery("SELECT 1 FROM characters WHERE guid = {}", fields[1].GetUInt64()) != nullptr;
            if (arrived)
                LoginDatabase.DirectPExecute("UPDATE character_transfer SET Status = 1 WHERE ID = {}", fields[0].GetUInt32());
            else
                LoginDatabase.DirectPExecute("UPDATE character_transfer SET Status = 2, Message = 'the character database rejected the character (see DBErrors.log)' WHERE ID = {}",
                    fields[0].GetUInt32());
            TC_LOG_INFO("entities.player", "Realm transfer {}: {} {}", fields[0].GetUInt32(), fields[2].GetString(), arrived ? "is in the database" : "was NOT saved");
        } while (loaded->NextRow());
    }

    QueryResult result = LoginDatabase.PQuery("SELECT ID, AccountID, Name, Dump FROM character_transfer WHERE TargetRealm = {} AND Status = 0 ORDER BY ID", realmId);
    if (!result)
        return;

    do
    {
        Field* fields = result->Fetch();
        uint32 id = fields[0].GetUInt32();
        uint32 accountId = fields[1].GetUInt32();
        std::string name = fields[2].GetString();
        std::string dump = fields[3].GetString();

        ObjectGuid::LowType newGuid = sObjectMgr->GetGenerator<HighGuid::Player>().GetNextAfterMaxUsed();

        // rows a deleted character left behind under the guid the loader picks would make its whole transaction fail (duplicate key)
        static constexpr std::string_view CharacterGuidTables[] =
        {
            "character_account_data", "character_achievement", "character_achievement_progress", "character_action", "character_aura",
            "character_aura_effect", "character_cuf_profiles", "character_declinedname", "character_favorite_auctions",
            "character_fishingsteps", "character_glyphs", "character_homebind", "character_inventory", "character_pvp_talent",
            "character_queststatus", "character_queststatus_daily", "character_queststatus_monthly", "character_queststatus_objectives",
            "character_queststatus_objectives_criteria", "character_queststatus_objectives_criteria_progress", "character_queststatus_rewarded",
            "character_queststatus_seasonal", "character_queststatus_weekly", "character_reputation", "character_select_screen_equipment_cache",
            "character_skills", "character_spell", "character_spell_charges", "character_spell_cooldown", "character_talent",
            "character_equipmentsets", "character_transmog_outfits",
        };
        if (!CharacterDatabase.PQuery("SELECT 1 FROM characters WHERE guid = {}", newGuid))
        {
            for (std::string_view table : CharacterGuidTables)
                CharacterDatabase.DirectPExecute("DELETE FROM `{}` WHERE guid = {}", table, newGuid);
            CharacterDatabase.DirectPExecute("DELETE FROM character_currency WHERE CharacterGuid = {}", newGuid);
        }

        PlayerDumpReader reader;
        DumpReturn loaded = reader.LoadDumpFromString(dump, accountId, name, 0);
        if (loaded == DUMP_SUCCESS)
        {
            LoginDatabase.DirectPExecute("UPDATE character_transfer SET Status = 3, TargetGuid = {}, Finished = NOW() WHERE ID = {}", newGuid, id);
            TC_LOG_INFO("entities.player", "Realm transfer {}: {} of account {} loaded as guid {}", id, name, accountId, newGuid);
        }
        else
        {
            std::string_view reason = loaded == DUMP_TOO_MANY_CHARS ? "the account has too many characters on this realm" : "the character data could not be loaded";
            LoginDatabase.DirectPExecute("UPDATE character_transfer SET Status = 2, Message = '{}', Finished = NOW() WHERE ID = {}", reason, id);
            TC_LOG_ERROR("entities.player", "Realm transfer {}: {} of account {} failed: {}", id, name, accountId, reason);
        }
    } while (result->NextRow());
}

void WorldSession::HandleRequestCharacterGuildFollowInfo(WorldPackets::BattlePay::RequestCharacterGuildFollowInfo& request)
{
    WorldPackets::BattlePay::QueryGuildFollowInfoResponse response;
    response.Character = request.Character;
    SendPacket(response.Write());
}

// when the account's transfer was checked: an older check (the dialog was closed) must not turn the next request into a transfer.
// Character screen packets are handled on the world thread.
static std::unordered_map<uint32 /*accountId*/, time_t> hardcoreTransferCheckedAt;
static constexpr time_t HARDCORE_TRANSFER_CHECK_SECONDS = 120;

// character screen Hardcore Character Transfer token used: a realm transfer of a dead character to the picked ruleset for
// Classic.Shop.HardcoreTransferPrice shop points, under the same rules as the Store's transfer (auth.character_transfer_rule). The flow sends the same request twice, first to validate
// (which of its flag bits says so is not known): the first one is only checked, an identical second one moves the character.
void WorldSession::HandleBattlePayDistributionAssignVas(WorldPackets::BattlePay::DistributionAssignVas& assign)
{
    // at error level on purpose: the flags that tell the check from the confirmation are still unknown, real use will show them
    TC_LOG_ERROR("network", "Shop: transfer token {} for {} to super district {} by account {} (flags {} {} {}, client token {})", assign.DistributionID,
        assign.Character.ToString(), assign.DesiredSuperDistrictID, GetAccountId(), assign.Flags[0], assign.Flags[1], assign.Flags[2], assign.ClientToken);

    WorldPackets::BattlePay::DistributionAssignVasResponse response;
    response.ClientToken = assign.ClientToken;

    // destination ruleset -> its realm
    uint32 targetRealm = 0;
    if (uint32 contentSet = GetClassicContentSetForSuperDistrict(assign.DesiredSuperDistrictID))
        if (QueryResult realm = LoginDatabase.PQuery("SELECT id FROM realmlist WHERE contentSetId = {} LIMIT 1", contentSet))
            targetRealm = (*realm)[0].GetUInt32();
    Battlenet::RealmHandle current = sRealmList->GetCurrentRealmId();
    uint32 targetAddress = Battlenet::RealmHandle(current.Region, current.Site, targetRealm).GetAddress();

    std::string_view error;
    if (!sConfigMgr->GetBoolDefault("Classic.Shop.Enabled", false))
        error = "магазин закрыт";
    else if (!targetRealm)
        error = "неизвестный реалм назначения";
    else if (!IsLegitCharacterForAccount(assign.Character))
        error = "это не ваш персонаж";
    else
        error = CheckCharacterTransfer(GetAccountId(), assign.Character, targetAddress);

    uint32 const price = uint32(std::max(sConfigMgr->GetIntDefault("Classic.Shop.HardcoreTransferPrice", 1499), 0));
    if (error.empty() && price && ShopWallet::Balance(GetAccountId()) < price)
        error = "недостаточно бонусов";

    if (!error.empty())
    {
        TC_LOG_INFO("network", "Shop: transfer token refused: {}", error);
        _hardcoreTransferValidated.reset();
        response.StoreError = 1;
        SendPacket(response.Write());
        return;
    }

    std::pair<ObjectGuid, uint32> request(assign.Character, targetAddress);
    time_t const now = GameTime::GetGameTime();
    if (_hardcoreTransferValidated != request || now - hardcoreTransferCheckedAt[GetAccountId()] > HARDCORE_TRANSFER_CHECK_SECONDS)
    {
        _hardcoreTransferValidated = request;          // validation step
        hardcoreTransferCheckedAt[GetAccountId()] = now;
        SendPacket(response.Write());
        return;
    }

    _hardcoreTransferValidated.reset();

    // charged first, returned if the character can not be written out; the key is per attempt, so a later retry is charged again
    std::string const key = Trinity::StringFormat("hc-transfer-{}-{}-{}-{}", current.Realm, assign.Character.GetCounter(), now, GameTime::GetGameTimeMS());
    if (price && !ShopWallet::Debit(GetAccountId(), price, "Магазин Forever: перенос хардкорного персонажа", key).ok)
        response.StoreError = 1;
    else if (!BeginCharacterTransfer(GetAccountId(), assign.Character, targetAddress))
    {
        response.StoreError = 1;
        if (price && !ShopWallet::Credit(GetAccountId(), price, "Магазин Forever: возврат за перенос персонажа", key + "-refund").ok)
            TC_LOG_ERROR("network", "Shop: {} points of account {} for the failed transfer of {} were NOT returned (key {})", price,
                GetAccountId(), assign.Character.ToString(), key);
    }
    else
    {
        _legitCharacters.erase(assign.Character);
        if (price)
            LoginDatabase.PExecute("INSERT INTO shop_purchase_log (AccountID, ProductID, Price, CharacterGUID) VALUES ({}, {}, {}, {})",
                GetAccountId(), 900001, price, assign.Character.GetCounter());
    }
    SendPacket(response.Write());
}

// also sent after a purchase, so a sold Gold Market listing leaves the open Store at once
void WorldSession::SendShopProductList()
{
    bool const enabled = sConfigMgr->GetBoolDefault("Classic.Shop.Enabled", false);

    WorldPackets::BattlePay::ProductListResponse response;
    response.Result = enabled ? 0 : 2;
    // Currency shown next to a price: 1 = US ($), 2 = EU, 3 = KR ... (client's store currency info). Configurable so a
    // realm can try another one without a code change; 0 = whatever the client falls back to.
    response.CurrencyID = enabled ? uint32(sConfigMgr->GetIntDefault("Classic.Shop.CurrencyID", 1)) : 0;
    // Display flags for every product card, straight from the client's BattlepayDisplayFlags enum:
    // 0 = client default (round icon frame), 8 = UseSquareIconBorder (square frame, item icon corners visible),
    // other bits = CardAlwaysShowsTexture / CardDoesNotShowModel / HiddenPrice etc. Configurable for experiments.
    uint32 const displayFlags = enabled ? uint32(sConfigMgr->GetIntDefault("Classic.Shop.DisplayFlags", 0)) : 0;

    if (enabled)
    {
        for (auto const& [id, shopGroup] : sObjectMgr->GetShopGroups())
        {
            WorldPackets::BattlePay::ProductGroup& group = response.Groups.emplace_back();
            group.GroupID = shopGroup.ID;
            group.IconFileDataID = shopGroup.IconFileDataID;
            group.Ordering = shopGroup.Ordering;
            group.Name = shopGroup.Name;
        }

        uint32 deliverableId = 0;
        for (auto const& [id, shopProduct] : sObjectMgr->GetShopProducts())
        {
            // faction-only products (portals to a faction's cities) are shown to that faction; at the character screen everything is listed
            if (_player && shopProduct.Faction && shopProduct.Faction != (_player->GetTeam() == ALLIANCE ? 1u : 2u))
                continue;

            WorldPackets::BattlePay::DisplayInfo display;
            display.FileDataID = shopProduct.IconFileDataID;
            display.Name1 = shopProduct.Name;
            uint32 shopProductPrice = shopProduct.Price;
            if (IsStackExpansionProduct(shopProduct) && _player)
                shopProductPrice = GetStackExpansionPrice(StackLimit::GetTier(_player->GetGUID().GetCounter()));
            display.Name3 = shopProduct.Description;
            if (IsStackExpansionProduct(shopProduct) && _player)
            {
                uint32 tier = StackLimit::GetTier(_player->GetGUID().GetCounter());
                display.Name3 = Trinity::StringFormat("Сейчас: максимум {} предметов в стопке.\nПосле покупки: {}.\n",
                    tier, std::min<uint32>(tier + StackLimit::Step, StackLimit::MaxTier)) + shopProduct.Description;
            }
            // per-product flags win over the global default (used for testing which bit is the square border)
            uint32 const productDisplayFlags = shopProduct.DisplayFlags ? shopProduct.DisplayFlags : displayFlags;
            if (productDisplayFlags)
                display.Flags = productDisplayFlags;

            WorldPackets::BattlePay::Product& product = response.Products.emplace_back();
            product.ProductID = shopProduct.ID;
            product.CurrentPriceFixedPoint = ShopPriceFixedPoint(shopProductPrice);
            product.NormalPriceFixedPoint = ShopPriceFixedPoint(std::max(shopProduct.NormalPrice, shopProductPrice));
            // 0x1/0x2 visible/buyable in one client context, 0x4/0x8 in the other (entry info builder 70291 0x2fb9520)
            product.Flags = 0x1 | 0x2 | 0x4 | 0x8;
            product.Display = display;
            // product Type -> character service (70338 0x2E378F0): 15 = CharacterTransfer, Buy Now opens the character / realm window
            if (std::ranges::any_of(shopProduct.Actions, [](ShopProductAction const& action) { return action.Action == ShopAction::RealmTransfer; }))
                product.Type = 15;

            for (ShopProductAction const& action : shopProduct.Actions)
            {
                if (action.Action != ShopAction::Item)
                    continue;

                WorldPackets::BattlePay::Deliverable& deliverable = response.Deliverables.emplace_back();
                deliverable.DeliverableID = ++deliverableId;
                deliverable.ItemID = action.Param1;
                deliverable.Quantity = action.Param2;
                if (ItemTemplate const* proto = sObjectMgr->GetItemTemplate(action.Param1))
                    deliverable.Name = proto->GetName(GetSessionDbcLocale());
                if (deliverable.Name.size() > 255)
                    deliverable.Name.resize(255);
                product.DeliverableIDs.push_back(deliverable.DeliverableID);
            }

            WorldPackets::BattlePay::ShopEntry& entry = response.Entries.emplace_back();
            entry.EntryID = shopProduct.ID;
            entry.GroupID = shopProduct.GroupID;
            entry.ProductID = shopProduct.ID;
            entry.Ordering = shopProduct.Ordering;
            entry.Display = display;
        }

        // Gold Market: most gold first
        if (QueryResult result = CharacterDatabase.PQuery("SELECT ID, SellerAccount, Gold, Price FROM shop_gold_listing ORDER BY Gold DESC, Price ASC, ID ASC LIMIT {}", GoldMarketMaxListings))
        {
            WorldPackets::BattlePay::ProductGroup& group = response.Groups.emplace_back();
            group.GroupID = GoldMarketGroupID;
            group.IconFileDataID = 133784;
            group.Ordering = 1000;
            group.Name = "Золотой рынок";

            int32 ordering = 0;
            do
            {
                Field* fields = result->Fetch();
                ShopProduct listingProduct = MakeGoldListingProduct({ .ID = fields[0].GetUInt32(), .SellerAccount = fields[1].GetUInt32(), .Gold = fields[2].GetUInt32(), .Price = fields[3].GetUInt32() });

                WorldPackets::BattlePay::DisplayInfo display;
                display.FileDataID = listingProduct.IconFileDataID;
                display.Name1 = listingProduct.Name;
                display.Name3 = listingProduct.Description;
                if (displayFlags)
                    display.Flags = displayFlags;

                WorldPackets::BattlePay::Product& product = response.Products.emplace_back();
                product.ProductID = listingProduct.ID;
                product.CurrentPriceFixedPoint = ShopPriceFixedPoint(listingProduct.Price);
                product.NormalPriceFixedPoint = product.CurrentPriceFixedPoint;
                product.Flags = 0x1 | 0x2 | 0x4 | 0x8;
                product.Display = display;

                WorldPackets::BattlePay::ShopEntry& entry = response.Entries.emplace_back();
                entry.EntryID = listingProduct.ID;
                entry.GroupID = GoldMarketGroupID;
                entry.ProductID = listingProduct.ID;
                entry.Ordering = ++ordering;
                entry.Display = display;
            } while (result->NextRow());
        }
    }

    SendPacket(response.Write());
}

void WorldSession::HandleBattlePayGetPurchaseList(WorldPackets::Null& /*null*/)
{
    WorldPackets::BattlePay::PurchaseListResponse response;
    response.Result = sConfigMgr->GetBoolDefault("Classic.Shop.Enabled", false) ? 0 : 2;
    SendPacket(response.Write());
}

namespace
{
constexpr int32 ShopPurchaseStatusPending = 9;  // waiting for confirmation: C_StoreSecure.PurchaseProductConfirm (70338 0x19cfc70) requires it
constexpr int32 ShopPurchaseStatusFinished = 6; // HasPurchaseInProgress (70291 0x1af9ed0) treats 6 as done
constexpr int32 ShopPurchaseResultError = 1;

uint32 GetShopPoints(uint32 accountId)
{
    // Shop points are the site bonus balance of the linked site account (acore_site.account_coins).
    return ShopWallet::Balance(accountId);
}

// Purchase state: a purchase is charged once, then delivered or refunded (auth.shop_purchase).
// The client can repeat the confirmation packet; the state keeps the reward and the charge single.
enum class ShopPurchaseState : uint8
{
    None,
    Charged,
    Delivered,
    Refunded
};

ShopPurchaseState GetShopPurchaseState(uint64 purchaseId)
{
    if (QueryResult result = LoginDatabase.PQuery("SELECT `Status` FROM shop_purchase WHERE `PurchaseID` = {}", purchaseId))
    {
        std::string_view status = (*result)[0].GetStringView();
        if (status == "charged")
            return ShopPurchaseState::Charged;
        if (status == "delivered")
            return ShopPurchaseState::Delivered;
        if (status == "refunded")
            return ShopPurchaseState::Refunded;
    }
    return ShopPurchaseState::None;
}

void SetShopPurchaseState(uint64 purchaseId, std::string_view status)
{
    LoginDatabase.PExecute("UPDATE shop_purchase SET `Status` = '{}' WHERE `PurchaseID` = {}", status, purchaseId);
}

// price: what this purchase really costs. It is not product.Price for a price that depends on the character (stack expansion):
// the confirmation window showed the shop table's 5 while 10, 20 ... 80 were taken.
WorldPackets::BattlePay::Purchase MakeShopPurchase(uint64 purchaseId, ShopProduct const& product, uint32 price, int32 status, int32 result, int64 timeCreated, uint32 points)
{
    WorldPackets::BattlePay::Purchase purchase;
    purchase.PurchaseID = purchaseId;
    purchase.Status = status;
    purchase.ResultCode = result;
    purchase.ProductID = product.ID;
    purchase.BasePrice = ShopPriceFixedPoint(price);
    purchase.UserPrice = ShopPriceFixedPoint(price);
    purchase.TimeCreated = timeCreated;
    purchase.WalletName = Trinity::StringFormat("Игровые бонусы: {}", points);
    return purchase;
}

// changing a character in the database: not while it is in the world, is being loaded, or its logout is still being saved
std::string_view CheckCharacterLoggedOut(uint32 accountId, ObjectGuid character)
{
    if (ObjectAccessor::FindConnectedPlayer(character))
        return "сначала выйдите из игры этим персонажем";
    if (WorldSession const* session = sWorld->FindSession(accountId); session && session->PlayerLoading())
        return "персонаж ещё загружается";
    QueryResult result = CharacterDatabase.PQuery("SELECT online FROM characters WHERE guid = {} AND account = {} AND deleteDate IS NULL", character.GetCounter(), accountId);
    if (!result)
        return "это не ваш персонаж";
    if ((*result)[0].GetUInt8())
        return "персонаж ещё сохраняется, попробуйте ещё раз";
    return {};
}

// realm transfer rules (auth.character_transfer_rule, support site Shop admin -> Transfers): a transfer needs its row
std::string_view CheckCharacterTransfer(uint32 accountId, ObjectGuid character, uint32 destinationRealmAddress)
{
    uint32 sourceRealm = sRealmList->GetCurrentRealmId().Realm;
    uint32 targetRealm = Battlenet::RealmHandle(destinationRealmAddress).Realm;
    if (targetRealm == sourceRealm)
        return "персонаж уже на этом реалме";
    if (!LoginDatabase.PQuery("SELECT 1 FROM realmlist WHERE id = {}", targetRealm))
        return "неизвестный реалм";
    if (std::string_view error = CheckCharacterLoggedOut(accountId, character); !error.empty())
        return error;
    // the loader of the target realm refuses a full account after the character has already left here
    if (QueryResult chars = LoginDatabase.PQuery("SELECT numchars FROM realmcharacters WHERE realmid = {} AND acctid = {}", targetRealm, accountId))
        if (uint32((*chars)[0].GetUInt8()) >= sWorld->getIntConfig(CONFIG_CHARACTERS_PER_REALM))
            return "на реалме назначения нет свободного места для персонажа";

    {
        QueryResult rule = LoginDatabase.PQuery("SELECT DeadOnly FROM character_transfer_rule WHERE SourceRealm = {} AND TargetRealm = {}", sourceRealm, targetRealm);
        if (!rule)
            return "characters of this realm can not move to that realm";
        if ((*rule)[0].GetUInt8())
        {
            // dead: released (ghost) or still lying dead (no health)
            QueryResult state = CharacterDatabase.PQuery("SELECT playerFlags, health FROM characters WHERE guid = {}", character.GetCounter());
            if (!state || (!((*state)[0].GetUInt32() & PLAYER_FLAGS_GHOST) && (*state)[1].GetUInt32() != 0))
                return "only characters that died can move to that realm";
        }
    }

    if (LoginDatabase.PQuery("SELECT 1 FROM character_transfer WHERE AccountID = {} AND SourceRealm = {} AND SourceGuid = {} AND Status = 0", accountId, sourceRealm, character.GetCounter()))
        return "this character is already being transferred";
    return {};
}

// source side of a realm transfer: the character's dump goes to auth.character_transfer for the target realm, then the character
// is removed here. Returns false (and nothing changed) when the dump can not be written.
bool BeginCharacterTransfer(uint32 accountId, ObjectGuid character, uint32 destinationRealmAddress)
{
    std::string dump;
    PlayerDumpWriter writer;
    if (writer.WriteDumpToString(dump, character.GetCounter()) != DUMP_SUCCESS)
        return false;

    std::string name;
    sCharacterCache->GetCharacterNameByGuid(character, name);
    std::string escapedDump = dump;
    LoginDatabase.EscapeString(escapedDump);
    std::string escapedName = name;
    LoginDatabase.EscapeString(escapedName);
    // DirectExecute reports no error: the character is removed only when its transfer row really appeared
    std::string const rows = Trinity::StringFormat("SELECT COUNT(*) FROM character_transfer WHERE AccountID = {} AND SourceRealm = {} AND SourceGuid = {}",
        accountId, sRealmList->GetCurrentRealmId().Realm, character.GetCounter());
    QueryResult before = LoginDatabase.Query(rows.c_str());
    if (!before)
        return false;
    LoginDatabase.DirectExecute(Trinity::StringFormat("INSERT INTO character_transfer (AccountID, SourceRealm, SourceGuid, TargetRealm, Name, Dump) "
        "VALUES ({}, {}, {}, {}, '{}', '{}')", accountId, sRealmList->GetCurrentRealmId().Realm, character.GetCounter(),
        Battlenet::RealmHandle(destinationRealmAddress).Realm, escapedName, escapedDump).c_str());

    // the character is removed here only when the whole dump is there
    QueryResult stored = LoginDatabase.PQuery("SELECT LENGTH(Dump) FROM character_transfer WHERE AccountID = {} AND SourceRealm = {} AND SourceGuid = {} "
        "AND TargetRealm = {} ORDER BY ID DESC LIMIT 1", accountId, sRealmList->GetCurrentRealmId().Realm, character.GetCounter(),
        Battlenet::RealmHandle(destinationRealmAddress).Realm);
    if (!stored || (*stored)[0].GetUInt64() != dump.size())
    {
        TC_LOG_ERROR("entities.player", "Realm transfer: the dump of {} ({}) of account {} was not stored, the character stays here", name, character.ToString(), accountId);
        LoginDatabase.DirectPExecute("DELETE FROM character_transfer WHERE AccountID = {} AND SourceRealm = {} AND SourceGuid = {} AND Status = 0",
            accountId, sRealmList->GetCurrentRealmId().Realm, character.GetCounter());
        return false;
    }

    Player::DeleteFromDB(character, accountId, true, true);
    TC_LOG_INFO("entities.player", "Realm transfer: {} ({}) of account {} left for realm address {:X}", name, character.ToString(), accountId, destinationRealmAddress);
    return true;
}

AtLoginFlags GetShopServiceFlag(int32 service)
{
    switch (ShopService(service))
    {
        case ShopService::Rename:        return AT_LOGIN_RENAME;
        case ShopService::Customize:     return AT_LOGIN_CUSTOMIZE;
        case ShopService::RaceChange:    return AT_LOGIN_CHANGE_RACE;
        case ShopService::FactionChange: return AT_LOGIN_CHANGE_FACTION;
        default:                         return AT_LOGIN_NONE;
    }
}

// checked before the confirmation, so nothing is charged for a product that cannot be applied; player is null at character select
std::string_view CheckShopProduct(ShopProduct const& product, Player const* player)
{
    if (product.InGameOnly && !player)
        return "войдите в игру этим персонажем, чтобы купить";

    if (!player)
        return {};

    if (product.Faction && product.Faction != (player->GetTeam() == ALLIANCE ? 1u : 2u))
        return "этот товар недоступен вашей фракции";

    for (ShopProductAction const& action : product.Actions)
    {
        switch (action.Action)
        {
            case ShopAction::Teleport:
                if (!sObjectMgr->GetGameTele(uint32(action.Param1)))
                    return "точка телепорта не найдена";
                if (!player->IsAlive())
                    return "нельзя телепортироваться мёртвым";
                if (player->IsInCombat())
                    return "нельзя телепортироваться в бою";
                if (player->IsInFlight() || player->GetTransport())
                    return "нельзя телепортироваться в полёте или на транспорте";
                if (player->GetMap()->Instanceable())
                    return "нельзя телепортироваться из подземелья или с поля боя";
                break;
            case ShopAction::Gold:
                if (player->GetMoney() + uint64(action.Param1) > MAX_MONEY_AMOUNT)
                    return "персонаж не может нести столько золота";
                break;
            case ShopAction::Spell:
                if (player->HasSpell(action.Param1))
                    return "персонаж уже знает это";
                break;
            case ShopAction::Service:
                if ((ShopService(action.Param1) == ShopService::RaceChange || ShopService(action.Param1) == ShopService::FactionChange) && player->GetLevel() < 10)
                    return "персонаж должен быть 10 уровня";
                break;
            case ShopAction::Profession:
                // the store teaches the profession too: no trainer is needed, a character may keep more than two
                break;
            case ShopAction::StackExpansion:
                if (StackLimit::GetTier(player->GetGUID().GetCounter()) >= StackLimit::MaxTier)
                    return "у персонажа уже максимальный размер стака";
                break;
            case ShopAction::XpRate:
                if (LoginDatabase.PQuery("SELECT 1 FROM account_xp_rate_unlock WHERE AccountID = {}", player->GetSession()->GetAccountId()))
                    return "рейтинг опыта уже доступен на этом аккаунте";
                break;
            case ShopAction::Level:
                if (player->GetLevel() >= action.Param1)
                    return "персонаж уже достиг этого уровня";
                break;
            case ShopAction::Title:
                if (player->HasTitle(sCharTitlesStore.LookupEntry(action.Param1)))
                    return "у персонажа уже есть этот титул";
                break;
            default:
                break;
        }
    }
    return {};
}

// the "learn profession" spell of a skill line (the one a trainer teaches): needed when the store gives a profession
// the character has never trained, so the profession appears in the spellbook and the trade skill window opens
static uint32 GetProfessionLearnSpell(uint32 skill)
{
    switch (skill)
    {
        case 171: return 2259;   // Alchemy
        case 164: return 2018;   // Blacksmithing
        case 165: return 2108;   // Leatherworking
        case 182: return 2366;   // Herbalism
        case 186: return 2575;   // Mining
        case 197: return 3908;   // Tailoring
        case 202: return 4036;   // Engineering
        case 333: return 7411;   // Enchanting
        case 393: return 8613;   // Skinning
        default: return 0;
    }
}

// items are mailed to target, boost tokens go to the account; everything else is applied to player (in game only, see CheckShopProduct)
void ApplyShopProduct(ShopProduct const& product, Player* player, ObjectGuid target, uint32 accountId)
{
    for (ShopProductAction const& action : product.Actions)
        if (action.Action == ShopAction::BoostToken)
            LoginDatabase.DirectPExecute("INSERT INTO account_boost_token (AccountID, BoostType, Source) VALUES ({}, {}, 'shop product {}')",
                accountId, action.Param1, product.ID);

    // items by mail, MAX_MAIL_ITEMS per mail
    std::vector<std::pair<uint32, uint32>> stacks;
    for (ShopProductAction const& action : product.Actions)
    {
        if (action.Action != ShopAction::Item)
            continue;

        ItemTemplate const* proto = sObjectMgr->GetItemTemplate(action.Param1);
        uint32 maxStack = proto ? std::max<uint32>(proto->GetMaxStackSize(), 1) : 1;
        for (uint32 left = action.Param2; left > 0; left -= std::min(left, maxStack))
            stacks.emplace_back(action.Param1, std::min(left, maxStack));
    }

    // the buyer is in the game and the goods are for this very character: put the items straight into the bags,
    // whatever does not fit goes by mail as before (offline target or a gift to another character: all by mail)
    bool fellToMail = false;
    if (player && player->GetGUID() == target)
    {
        std::vector<std::pair<uint32, uint32>> mailStacks;
        for (auto const& stack : stacks)
        {
            ItemPosCountVec dest;
            if (player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, stack.first, stack.second) == EQUIP_ERR_OK)
            {
                // "of the X" items get a suffix like a drop would
                if (Item* item = player->StoreNewItem(dest, stack.first, true, GenerateItemRandomBonusListId(stack.first)))
                {
                    player->SendNewItem(item, stack.second, true, false);
                    continue;
                }
            }
            mailStacks.push_back(stack);
        }
        fellToMail = !mailStacks.empty();
        stacks = std::move(mailStacks);
    }

    if (!stacks.empty())
    {
        Player* receiver = ObjectAccessor::FindConnectedPlayer(target);
        CharacterDatabaseTransaction trans = CharacterDatabase.BeginTransaction();
        for (std::size_t i = 0; i < stacks.size(); i += MAX_MAIL_ITEMS)
        {
            MailDraft draft("Покупка в магазине", fellToMail
                ? Trinity::StringFormat("Спасибо за покупку: {}. В сумках не хватило места, остальное во вложении.", product.Name)
                : Trinity::StringFormat("Спасибо за покупку: {}.", product.Name));
            for (std::size_t j = i; j < std::min(stacks.size(), i + MAX_MAIL_ITEMS); ++j)
            {
                if (Item* item = Item::CreateItem(stacks[j].first, stacks[j].second, ItemContext::NONE, receiver))
                {
                    if (uint32 bonusList = GenerateItemRandomBonusListId(stacks[j].first))   // "of the X" items get a suffix like a drop would
                        item->SetItemRandomBonusList(bonusList);
                    item->SaveToDB(trans);
                    draft.AddItem(item);
                }
            }
            draft.SendMailTo(trans, MailReceiver(receiver, target.GetCounter()), MailSender(MAIL_NORMAL, UI64LIT(0), MAIL_STATIONERY_GM), MAIL_CHECK_MASK_NOT_RETURNABLE);
        }
        CharacterDatabase.CommitTransaction(trans);
    }

    if (!player)
        return;

    for (ShopProductAction const& action : product.Actions)
    {
        switch (action.Action)
        {
            case ShopAction::StackExpansion:
            {
                ObjectGuid::LowType guid = target.GetCounter();
                uint32 tier = StackLimit::GetTier(guid);
                uint32 step = action.Param1 > 0 ? uint32(action.Param1) : StackLimit::Step;
                uint32 newTier = std::min<uint32>(tier + step, StackLimit::MaxTier);
                if (newTier != tier)
                {
                    StackLimit::SetTier(guid, newTier);
                    if (player && player->GetGUID() == target)
                        ChatHandler(player->GetSession()).SendSysMessage(Trinity::StringFormat(
                            "Максимальный размер стака увеличился с {} до {}.", tier, newTier));
                }
                break;
            }
            case ShopAction::Gold:
                player->ModifyMoney(action.Param1);
                break;
            case ShopAction::XpRate:
                LoginDatabase.DirectPExecute("INSERT IGNORE INTO account_xp_rate_unlock (AccountID, Source) VALUES ({}, 'shop product {}')", accountId, product.ID);
                ChatHandler(player->GetSession()).SendSysMessage("Рейтинг опыта открыт для всех персонажей аккаунта. Выбрать: .xp rate <число от 0.5 до 5>, сбросить: .xp rate default.");
                break;
            case ShopAction::Spell:
                player->LearnSpell(action.Param1, false);
                break;
            case ShopAction::Service:
            {
                AtLoginFlags flag = GetShopServiceFlag(action.Param1);
                player->SetAtLoginFlag(flag);
                CharacterDatabasePreparedStatement* stmt = CharacterDatabase.GetPreparedStatement(CHAR_UPD_ADD_AT_LOGIN_FLAG);
                stmt->setUInt16(0, uint16(flag));
                stmt->setUInt64(1, player->GetGUID().GetCounter());
                CharacterDatabase.Execute(stmt);
                break;
            }
            case ShopAction::Profession:
            {
                // the store teaches the profession too: learn the profession spell first, so the profession window appears
                uint32 skill = action.Param1;
                if (!player->HasSkill(skill))
                    if (uint32 learnSpell = GetProfessionLearnSpell(skill))
                        if (!player->HasSpell(learnSpell))
                            player->LearnSpell(learnSpell, false);
                if (std::vector<SkillLineAbilityEntry const*> const* abilities = sDB2Manager.GetSkillLineAbilitiesBySkill(skill))
                {
                    for (SkillLineAbilityEntry const* ability : *abilities)
                    {
                        if (ability->ClassMask && !(ability->ClassMask & player->GetClassMask()))
                            continue;
                        if (!ability->RaceMask.IsEmpty() && !ability->RaceMask.HasRace(player->GetRace()))
                            continue;
                        if (!sSpellMgr->GetSpellInfo(ability->Spell, DIFFICULTY_NONE) || player->HasSpell(ability->Spell))
                            continue;
                        player->LearnSpell(ability->Spell, false, skill, true);
                    }
                }
                uint16 value = uint16(action.Param2);
                player->SetSkill(skill, std::max<uint16>(player->GetSkillStep(skill), std::max<uint16>(value / 75, 1)), value, value);
                break;
            }
            case ShopAction::Level:
                player->GiveLevel(uint8(action.Param1));
                player->SetXP(0);
                break;
            case ShopAction::Teleport:
                if (GameTele const* tele = sObjectMgr->GetGameTele(uint32(action.Param1)))
                    player->TeleportTo(tele->mapId, tele->position_x, tele->position_y, tele->position_z, tele->orientation);
                break;
            case ShopAction::Title:
                player->SetTitle(sCharTitlesStore.LookupEntry(action.Param1));
                break;
            case ShopAction::Reputation:
                player->SetReputation(action.Param1, action.Param2);
                break;
            default:
                break;
        }
    }
}
}

// Buy Now: answer with a purchase id, the purchase itself (the confirmation reads product, price and wallet name from it) and
// the confirmation request. Points are checked here and taken in the confirmation response.
void WorldSession::HandleBattlePayStartPurchase(WorldPackets::BattlePay::StartPurchase& startPurchase)
{
    // the client sends no target (also at character select): in game the player, at character select the last played character
    ObjectGuid target = _player ? _player->GetGUID() : startPurchase.TargetCharacter;
    if (target.IsEmpty())
        if (QueryResult result = CharacterDatabase.PQuery("SELECT guid FROM characters WHERE account = {} AND deleteDate IS NULL ORDER BY logout_time DESC LIMIT 1", GetAccountId()))
            target = ObjectGuid::Create<HighGuid::Player>((*result)[0].GetUInt64());

    StartShopPurchase(startPurchase.ClientToken, startPurchase.ProductID, target, 0);
}

// the character service window (product Type 15, realm transfer): the same purchase steps, for the picked character and realm
void WorldSession::HandleBattlePayStartVasPurchase(WorldPackets::BattlePay::StartVasPurchase& startVasPurchase)
{
    TC_LOG_INFO("network", "Shop: account {} asks for product {} for {} to realm address {:X}", GetAccountId(), startVasPurchase.ProductID,
        startVasPurchase.Character.ToString(), startVasPurchase.DestinationRealmAddress);
    StartShopPurchase(startVasPurchase.ClientToken, startVasPurchase.ProductID, startVasPurchase.Character, startVasPurchase.DestinationRealmAddress);
}

void WorldSession::StartShopPurchase(uint32 clientToken, uint32 productId, ObjectGuid target, uint32 transferRealmAddress)
{
    static std::atomic<uint64> nextPurchaseId{ uint64(GameTime::GetGameTime()) << 16 };

    WorldPackets::BattlePay::StartPurchaseResponse response;
    response.ClientToken = clientToken;
    response.PurchaseID = ++nextPurchaseId;

    Optional<ShopProduct> listingProduct;
    Optional<GoldListing> listing;
    ShopProduct const* product = FindShopProduct(productId, listingProduct, listing);
    uint32 points = GetShopPoints(GetAccountId());
    uint32 shopPrice = product ? GetShopProductPrice(*product, target) : 0;
    bool const isTransfer = product && std::ranges::any_of(product->Actions, [](ShopProductAction const& action) { return action.Action == ShopAction::RealmTransfer; });

    std::string_view error;
    if (!sConfigMgr->GetBoolDefault("Classic.Shop.Enabled", false) || !product)
        error = "товар недоступен";
    else if (target.IsEmpty() || !IsLegitCharacterForAccount(target))
        error = "не выбран персонаж";
    else if (points < shopPrice)
        error = "недостаточно бонусов";
    else if (listing && listing->SellerAccount == GetAccountId())
        error = "это ваш собственный лот";
    else if (isTransfer != (transferRealmAddress != 0))
        error = "выберите персонажа и реалм в окне переноса";
    else if (isTransfer)
        error = CheckCharacterTransfer(GetAccountId(), target, transferRealmAddress);
    else
        error = CheckShopProduct(*product, _player);

    if (!error.empty())
    {
        TC_LOG_DEBUG("network", "Shop: account {} could not buy product {}: {} (points {})", GetAccountId(), productId, error, points);
        if (_player)
            ChatHandler(this).SendSysMessage(Trinity::StringFormat("Магазин: {} (у вас {} бонусов, цена — {}).", error, points, product ? shopPrice : 0));
        // purchase id 0: the client raises the purchase error; any other id makes it wait for a confirmation ("Connecting to Shop")
        response.PurchaseResult = ShopPurchaseResultError;
        response.PurchaseID = 0;
        SendPacket(response.Write());
        return;
    }

    ShopPendingPurchase& pending = _shopPendingPurchase.emplace();
    pending.PurchaseID = response.PurchaseID;
    pending.ProductID = product->ID;
    pending.ServerToken = urand(1, std::numeric_limits<int32>::max());
    pending.Target = target;
    pending.TimeCreated = GameTime::GetGameTime();
    pending.TransferRealmAddress = transferRealmAddress;

    SendPacket(response.Write());

    WorldPackets::BattlePay::PurchaseUpdate update;
    update.Purchases.push_back(MakeShopPurchase(pending.PurchaseID, *product, shopPrice, ShopPurchaseStatusPending, 0, pending.TimeCreated, points));
    SendPacket(update.Write());

    WorldPackets::BattlePay::ConfirmPurchase confirm;
    confirm.PurchaseID = pending.PurchaseID;
    confirm.ServerToken = pending.ServerToken;
    SendPacket(confirm.Write());
}

void WorldSession::HandleBattlePayConfirmPurchaseResponse(WorldPackets::BattlePay::ConfirmPurchaseResponse& confirmPurchaseResponse)
{
    if (!_shopPendingPurchase || _shopPendingPurchase->ServerToken != confirmPurchaseResponse.ServerToken)
        return;

    ShopPendingPurchase pending = *_shopPendingPurchase;
    _shopPendingPurchase.reset();

    Optional<ShopProduct> listingProduct;
    Optional<GoldListing> listing;
    ShopProduct const* product = FindShopProduct(pending.ProductID, listingProduct, listing);

    uint32 points = GetShopPoints(GetAccountId());
    uint32 shopPrice = product ? GetShopProductPrice(*product, pending.Target) : 0;
    if (!product)
    {
        // removed meanwhile (a Gold Market listing someone else bought): end the purchase with an error
        ShopProduct gone;
        gone.ID = pending.ProductID;
        if (_player && confirmPurchaseResponse.ConfirmPurchase)
            ChatHandler(this).SendSysMessage("Магазин: это предложение больше недоступно.");
        WorldPackets::BattlePay::PurchaseUpdate update;
        update.Purchases.push_back(MakeShopPurchase(pending.PurchaseID, gone, 0, ShopPurchaseStatusFinished,
            confirmPurchaseResponse.ConfirmPurchase ? ShopPurchaseResultError : 0, pending.TimeCreated, points));
        SendPacket(update.Write());
        SendShopProductList();
        return;
    }

    int32 result = 0;
    if (confirmPurchaseResponse.ConfirmPurchase)
    {
        // the player can not have changed character (in game -> character select logs out), but recheck what can change meanwhile
        if (points < shopPrice || !IsLegitCharacterForAccount(pending.Target)
            || !(pending.TransferRealmAddress ? CheckCharacterTransfer(GetAccountId(), pending.Target, pending.TransferRealmAddress) : CheckShopProduct(*product, _player)).empty())
            result = ShopPurchaseResultError;
        // the transfer goes first: if the character can not be written out, nothing is charged
        else if (pending.TransferRealmAddress && !BeginCharacterTransfer(GetAccountId(), pending.Target, pending.TransferRealmAddress))
            result = ShopPurchaseResultError;
        else
        {
            if (pending.TransferRealmAddress)
                _legitCharacters.erase(pending.Target);

            if (listing)
            ShopPurchaseState state = GetShopPurchaseState(pending.PurchaseID);
            if (state == ShopPurchaseState::Delivered || state == ShopPurchaseState::Refunded)
            {
                // repeated confirmation packet: the reward was already applied (or refunded), report the current balance only
                points = GetShopPoints(GetAccountId());
            }
            else if (state == ShopPurchaseState::Charged)
            {
                // a previous attempt charged the points but did not finish: never charge or deliver twice
                result = ShopPurchaseResultError;
                if (_player)
                    ChatHandler(this).SendSysMessage("Магазин: покупка уже обрабатывается. Если товар не пришёл, обратитесь в поддержку.");
            }
            else
            {
                // Unified wallet: the charge is a site ledger entry, serialized and idempotent on the site side.
                ShopWallet::Result debit = ShopWallet::Debit(GetAccountId(), shopPrice,
                    Trinity::StringFormat("Магазин Forever: {}", product->Name),
                    Trinity::StringFormat("shop-purchase-{}", pending.PurchaseID));

                if (!debit.ok)
                {
                    result = ShopPurchaseResultError;
                    if (_player)
                    {
                        if (debit.code == -2)
                            ChatHandler(this).SendSysMessage("Магазин: игровой аккаунт не привязан к аккаунту на сайте. Привяжите его на сайте перед покупкой.");
                        else if (debit.code == -3)
                            ChatHandler(this).SendSysMessage("Магазин: недостаточно бонусов.");
                        else
                            ChatHandler(this).SendSysMessage("Магазин: не удалось списать бонусы. Попробуйте позже.");
                    }
                }
                else
                {
                    LoginDatabase.PExecute("INSERT INTO shop_purchase (`PurchaseID`, `AccountID`, `ProductID`, `Price`, `TargetGUID`, `Status`) "
                        "VALUES ({}, {}, {}, {}, {}, 'charged')",
                        pending.PurchaseID, GetAccountId(), product->ID, shopPrice, pending.Target.GetCounter());

                    if (listing)
                    {
                        // Gold Market: the listing is gone once bought; the seller's account gets the price minus the fee
                        CharacterDatabase.DirectPExecute("DELETE FROM shop_gold_listing WHERE ID = {}", listing->ID);
                        // fee percent from auth.shop_config (support site GM part), else the config; at least 1 point while the percent is not 0
                        int32 feePercent = sConfigMgr->GetIntDefault("Classic.Shop.GoldMarketFee", 10);
                        if (QueryResult feeResult = LoginDatabase.Query("SELECT Value FROM shop_config WHERE Name = 'GoldMarketFee'"))
                            feePercent = Trinity::StringTo<int32>((*feeResult)[0].GetStringView()).value_or(feePercent);
                        feePercent = std::clamp(feePercent, 0, 100);
                        uint32 fee = uint32(uint64(listing->Price) * feePercent / 100);
                        if (feePercent && !fee)
                            fee = 1;
                        if (listing->SellerAccount && listing->Price > fee)
                        {
                            ShopWallet::Result payout = ShopWallet::Credit(listing->SellerAccount, listing->Price - fee,
                                Trinity::StringFormat("Золотой рынок: продажа лота {}", listing->ID),
                                Trinity::StringFormat("gold-sale-{}", listing->ID));
                            if (!payout.ok)
                                TC_LOG_ERROR("entities.player", "Shop: Gold Market payout to account {} failed (code {})",
                                    listing->SellerAccount, payout.code);
                        }
                        TC_LOG_INFO("entities.player", "Shop: Gold Market listing {} ({} gold, {} points, fee {}) of account {} sold to account {}",
                            listing->ID, listing->Gold, listing->Price, fee, listing->SellerAccount, GetAccountId());
                    }

                    LoginDatabase.PExecute("INSERT INTO shop_purchase_log (AccountID, ProductID, Price, CharacterGUID) VALUES ({}, {}, {}, {})",
                        GetAccountId(), product->ID, shopPrice, pending.Target.GetCounter());
                    points = debit.balance;

                    try
                    {
                        ApplyShopProduct(*product, _player, pending.Target, GetAccountId());
                        SetShopPurchaseState(pending.PurchaseID, "delivered");
                        if (std::ranges::any_of(product->Actions, [](ShopProductAction const& action) { return action.Action == ShopAction::BoostToken; }))
                            SendShopDistributionList();     // the new boost button on the character screen

                        TC_LOG_INFO("entities.player", "Shop: account {} bought product {} ({}) for {} points for {}", GetAccountId(), product->ID, product->Name, product->Price, pending.Target.ToString());
                        if (_player)
                            ChatHandler(this).SendSysMessage(Trinity::StringFormat("Магазин: спасибо за покупку «{}». Осталось бонусов: {}.", product->Name, points));
                    }
                    catch (...)
                    {
                        // delivery failed after the charge: refund the points and keep the state for the audit
                        TC_LOG_ERROR("entities.player", "Shop: purchase {} delivery failed, refunding {} points to account {}",
                            pending.PurchaseID, product->Price, GetAccountId());
                        ShopWallet::Result refund = ShopWallet::Credit(GetAccountId(), shopPrice,
                            Trinity::StringFormat("Возврат покупки {}", pending.PurchaseID),
                            Trinity::StringFormat("refund-{}", pending.PurchaseID));
                        SetShopPurchaseState(pending.PurchaseID, "refunded");
                        points = refund.ok ? refund.balance : GetShopPoints(GetAccountId());
                        result = ShopPurchaseResultError;
                        if (_player)
                            ChatHandler(this).SendSysMessage("Магазин: не удалось выдать товар, бонусы возвращены.");
                    }
                }
            }
        }
    }

    WorldPackets::BattlePay::PurchaseUpdate update;
    update.Purchases.push_back(MakeShopPurchase(pending.PurchaseID, *product, shopPrice, ShopPurchaseStatusFinished, result, pending.TimeCreated, points));
    SendPacket(update.Write());

    // the open Store must show the next step's price at once: it kept the old one and the player bought step after step
    if (listing || IsStackExpansionProduct(*product))
        SendShopProductList();

    // realm transfer done: the character service window's "complete" screen (one per purchase), and the character list without it
    if (pending.TransferRealmAddress && confirmPurchaseResponse.ConfirmPurchase && !result)
    {
        WorldPackets::BattlePay::VasPurchaseComplete complete;
        complete.ProductID = product->ID;
        complete.Character = pending.Target;
        complete.DestinationRealmAddress = pending.TransferRealmAddress;
        if (QueryResult realm = LoginDatabase.PQuery("SELECT name FROM realmlist WHERE id = {}", Battlenet::RealmHandle(pending.TransferRealmAddress).Realm))
            complete.RealmName = (*realm)[0].GetString();
        SendPacket(complete.Write());
    }
}

namespace ShopBoost
{
namespace
{
std::mutex PendingLock;
std::unordered_map<uint64, uint32> Pending;     // guid -> boost type
std::atomic<PostBoostHook> PostHook{ nullptr };
}

void SetPostBoostHook(PostBoostHook hook)
{
    PostHook = hook;
}

void LoadPending()
{
    CharacterDatabase.DirectExecute("CREATE TABLE IF NOT EXISTS shop_boost_pending (guid BIGINT UNSIGNED NOT NULL PRIMARY KEY, boost_type INT UNSIGNED NOT NULL DEFAULT 6, boosted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB");

    std::lock_guard<std::mutex> lock(PendingLock);
    Pending.clear();
    if (QueryResult result = CharacterDatabase.Query("SELECT guid, boost_type FROM shop_boost_pending"))
        do
        {
            Pending[(*result)[0].GetUInt64()] = (*result)[1].GetUInt32();
        } while (result->NextRow());
    TC_LOG_INFO("server.loading", ">> Loaded {} boosted characters waiting for their class spells", Pending.size());
}

void MarkPending(uint64 guid, uint32 boostType)
{
    CharacterDatabase.DirectPExecute("REPLACE INTO shop_boost_pending (guid, boost_type) VALUES ({}, {})", guid, boostType);
    std::lock_guard<std::mutex> lock(PendingLock);
    Pending[guid] = boostType;
}

bool TakePending(uint64 guid, uint32& boostType)
{
    {
        std::lock_guard<std::mutex> lock(PendingLock);
        auto itr = Pending.find(guid);
        if (itr == Pending.end())
            return false;
        boostType = itr->second;
        Pending.erase(itr);
    }
    CharacterDatabase.PExecute("DELETE FROM shop_boost_pending WHERE guid = {}", guid);
    return true;
}

namespace
{
// A granted pet is one the hunter has raised: a fresh tame is Rebellious (no training points), Unhappy and loses loyalty until it runs
// away. The boost makes it a Best Friend, fed, and teaches the highest rank of each damage ability of its family that its level and
// training points allow, with autocast on (the same as the bots' granted pet).
void RaiseBoostPet(Pet* pet)
{
    pet->InitLoyalty(Pet::BEST_FRIEND, Pet::GetLoyaltyStartPoints(Pet::BEST_FRIEND));
    pet->SetPower(POWER_HAPPINESS, Pet::HAPPINESS_MAX);

    CreatureTemplate const* tpl = pet->GetCreatureTemplate();
    CreatureFamilyEntry const* family = tpl && tpl->family ? sCreatureFamilyStore.LookupEntry(tpl->family) : nullptr;
    if (!family)
        return;

    uint32 budget = pet->GetTrainingPointsTotal();
    std::vector<uint32> learned;
    std::set<uint32> chains;
    for (uint8 line = 0; line < 2; ++line)
    {
        if (!family->SkillLine[line])
            continue;
        std::vector<SkillLineAbilityEntry const*> const* abilities = sDB2Manager.GetSkillLineAbilitiesBySkill(family->SkillLine[line]);
        if (!abilities)
            continue;
        for (SkillLineAbilityEntry const* ability : *abilities)
        {
            uint32 const first = sSpellMgr->GetFirstSpellInChain(ability->Spell);
            if (!Pet::GetSpellTrainingPoints(ability->Spell) || !chains.insert(first).second)
                continue;
            // the highest rank of the chain the pet's level reaches and the points pay for
            uint32 best = 0;
            for (uint32 id = first; id; id = sSpellMgr->GetNextSpellInChain(id))
            {
                SpellInfo const* info = sSpellMgr->GetSpellInfo(id, DIFFICULTY_NONE);
                if (!info || info->SpellLevel > pet->GetLevel() || Pet::GetSpellTrainingPoints(id) > budget)
                    break;
                best = id;
            }
            SpellInfo const* info = best ? sSpellMgr->GetSpellInfo(best, DIFFICULTY_NONE) : nullptr;
            if (!info || info->IsPositive() || !info->IsAutocastable())
                continue;
            bool damaging = false;
            for (SpellEffectInfo const& eff : info->GetEffects())
                damaging = damaging || eff.IsEffect(SPELL_EFFECT_SCHOOL_DAMAGE) || eff.IsEffect(SPELL_EFFECT_WEAPON_DAMAGE)
                        || eff.IsEffect(SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL) || eff.IsEffect(SPELL_EFFECT_NORMALIZED_WEAPON_DMG)
                        || eff.IsEffect(SPELL_EFFECT_WEAPON_PERCENT_DAMAGE);
            if (!damaging)
                continue;
            budget -= Pet::GetSpellTrainingPoints(best);
            learned.push_back(best);
        }
    }

    for (uint32 spellId : learned)
    {
        pet->learnSpell(spellId);
        if (SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId, DIFFICULTY_NONE))
        {
            pet->ToggleAutocast(info, true);
            if (CharmInfo* ci = pet->GetCharmInfo())
                ci->SetSpellAutocast(info, true);
        }
    }
    pet->UpdateTrainingPoints();
}

// a hunter without a pet gets a tamed beast of its faction's classic starter pair (Young Wolf, Dire Mottled Boar)
bool GrantHunterPet(Player* player)
{
    if (player->GetClass() != CLASS_HUNTER || player->GetLevel() < 10)
        return false;
    // a pet already, summoned, dismissed or stabled
    if (!player->GetPetGUID().IsEmpty() || player->GetTemporaryUnsummonedPetNumber())
        return false;
    if (PetStable const* stable = player->GetPetStable())
        if (stable->CurrentPetIndex || !stable->UnslottedPets.empty()
            || std::ranges::any_of(stable->ActivePets, [](Optional<PetStable::PetInfo> const& pet) { return pet.has_value(); })
            || std::ranges::any_of(stable->StabledPets, [](Optional<PetStable::PetInfo> const& pet) { return pet.has_value(); }))
            return false;
    // where a pet can be summoned
    if (!player->IsInWorld() || player->IsBeingTeleported() || !player->IsAlive() || player->IsInCombat() || player->IsInFlight()
        || player->GetTransport() || player->IsMounted() || player->GetVehicle())
        return false;

    uint32 const entry = player->GetTeam() == ALLIANCE ? 299 : 3099;
    CreatureTemplate const* tpl = sObjectMgr->GetCreatureTemplate(entry);
    if (!tpl || !tpl->IsTameable(false, tpl->GetDifficulty(DIFFICULTY_NONE)))
        return false;
    // the steps of Spell::EffectTameCreature after the tame itself
    Pet* pet = player->CreateTamedPetFrom(entry, /*spell_id=*/0);
    if (!pet)
        return false;
    pet->GetMap()->AddToMap(pet->ToCreature());
    player->SetMinion(pet, true);
    RaiseBoostPet(pet);
    pet->SavePetToDB(PET_SAVE_AS_CURRENT);
    player->PetSpellInitialize();
    // a teleport before the next save unsummons the pet and saves summonedPetNumber = 0: store it now
    if (CharmInfo const* ci = pet->GetCharmInfo())
        CharacterDatabase.DirectPExecute("UPDATE characters SET summonedPetNumber = {} WHERE guid = {}", ci->GetPetNumber(), player->GetGUID().GetCounter());
    return true;
}
}

uint32 LearnClassSpells(Player* player)
{
    uint32 total = 0;
    // a spell's ReqAbility is often the previous rank or a spell of another trainer: repeat until a pass teaches nothing
    for (int pass = 0; pass < 8; ++pass)
    {
        uint32 learned = 0;
        for (auto const& [id, trainer] : sObjectMgr->GetTrainers())
        {
            if (trainer.GetType() == Trainer::Type::Tradeskill || trainer.GetType() == Trainer::Type::Pet)
                continue;
            learned += trainer.TeachAvailableSpellsFree(player);
        }
        total += learned;
        if (!learned)
            break;
    }
    // the level was raised in the database: level-range skills catch up with it
    player->UpdateSkillsForLevel();

    // weapon skills (and Defense, Unarmed): the proficiency spells above give the skill at 1; a player who trained and used them has
    // five per level, the cap
    static constexpr uint32 weaponSkills[] =
    {
        SKILL_SWORDS, SKILL_TWO_HANDED_SWORDS, SKILL_AXES, SKILL_TWO_HANDED_AXES, SKILL_MACES, SKILL_TWO_HANDED_MACES,
        SKILL_POLEARMS, SKILL_STAVES, SKILL_DAGGERS, SKILL_FIST_WEAPONS, SKILL_BOWS, SKILL_GUNS, SKILL_CROSSBOWS,
        176 /*Thrown*/, SKILL_WANDS, SKILL_UNARMED, SKILL_DEFENSE
    };
    for (uint32 skill : weaponSkills)
    {
        if (!player->HasSkill(skill))
            continue;
        uint16 const cap = std::max<uint16>(uint16(player->GetLevel() * 5), player->GetPureMaxSkillValue(skill));
        if (player->GetPureSkillValue(skill) < cap || player->GetPureMaxSkillValue(skill) < cap)
            player->SetSkill(skill, player->GetSkillStep(skill), cap, cap);
    }

    // the "Additional" talent tab (dual spec): the class trainers sell it for gold, the boost opens it
    if (player->PurchaseClassicDualSpec())
        ++total;

    // vanilla riding as the trainer opens it: Apprentice (skill 75, the race's ground mount, +60%) from level 40, Journeyman (skill 150 and
    // the race's swift mount, +100%) from level 60. (The trainer pass above leaves riding out, as it does for the bots.)
    if (player->GetLevel() >= 40)
    {
        uint32 mountSpell = 0, swiftSpell = 0;
        switch (player->GetRace())
        {
            case RACE_HUMAN:        mountSpell = 458;   swiftSpell = 23229; break;    // Brown Horse, Swift Brown Steed
            case RACE_ORC:          mountSpell = 580;   swiftSpell = 23250; break;    // Timber Wolf, Swift Brown Wolf
            case RACE_DWARF:        mountSpell = 6899;  swiftSpell = 23238; break;    // Brown Ram, Swift Brown Ram
            case RACE_NIGHTELF:     mountSpell = 10793; swiftSpell = 23221; break;    // Striped Nightsaber, Swift Frostsaber
            case RACE_UNDEAD_PLAYER:mountSpell = 17462; swiftSpell = 17465; break;    // Red Skeletal Horse, Green Skeletal Warhorse
            case RACE_TAUREN:       mountSpell = 18990; swiftSpell = 23249; break;    // Brown Kodo, Great Brown Kodo
            case RACE_GNOME:        mountSpell = 10873; swiftSpell = 23225; break;    // Red Mechanostrider, Swift Green Mechanostrider
            case RACE_TROLL:        mountSpell = 8395;  swiftSpell = 23241; break;    // Emerald Raptor, Swift Blue Raptor
            default: break;
        }
        uint16 const ridingSkill = player->GetLevel() >= 60 ? 150 : 75;
        if (player->GetSkillValue(SKILL_RIDING) < ridingSkill)
        {
            if (!player->HasSkill(SKILL_RIDING))
                if (SkillRaceClassInfoEntry const* rcInfo = sDB2Manager.GetSkillRaceClassInfo(SKILL_RIDING, player->GetRace(), player->GetClass()))
                    player->LearnDefaultSkill(rcInfo);
            player->SetSkill(SKILL_RIDING, ridingSkill / 75, ridingSkill, ridingSkill);
            ++total;
        }
        for (uint32 spellId : { mountSpell, player->GetLevel() >= 60 ? swiftSpell : 0u })
            if (spellId && !player->HasSpell(spellId))
                if (SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId, DIFFICULTY_NONE); info && info->HasAura(SPELL_AURA_MOUNTED))
                {
                    player->LearnSpell(spellId, false);
                    ++total;
                }
    }
    // the hunter's pet: the class trainers teach Tame Beast, but a tame is a trip into the world
    if (GrantHunterPet(player))
        ++total;

    // what a module adds (the bot module: quest-taught class abilities and the talent build)
    if (PostBoostHook hook = PostHook.load())
        hook(player);

    return total;
}

uint32 GrantBoostSet(Player* player, uint32 boostType)
{
    // the boost's items (world.shop_boost_item). RandomPropertyID = the "of the X" suffix (an ItemBonusList); Item::CreateItem adds none,
    // so it is set here (0 = a random one from the item's pool, if it has one)
    struct SetStack { uint32 ItemId; uint32 Count; uint32 BonusList; bool Bag; };
    std::vector<SetStack> stacks;
    if (QueryResult items = WorldDatabase.PQuery("SELECT ItemID, Count, RandomPropertyID FROM shop_boost_item WHERE BoostType = {} AND ClassID IN (0, {})", boostType, uint32(player->GetClass())))
    {
        do
        {
            uint32 itemId = (*items)[0].GetUInt32();
            ItemTemplate const* proto = sObjectMgr->GetItemTemplate(itemId);
            if (!proto)
                continue;
            uint32 maxStack = std::max<uint32>(proto->GetMaxStackSize(), 1);
            for (uint32 left = std::max<uint32>((*items)[1].GetUInt32(), 1); left > 0; left -= std::min(left, maxStack))
                stacks.push_back({ itemId, std::min(left, maxStack), (*items)[2].GetUInt32(), proto->GetContainerSlots() > 0 });
        } while (items->NextRow());
    }
    // bags first, so the rest has somewhere to go
    std::stable_sort(stacks.begin(), stacks.end(), [](SetStack const& a, SetStack const& b) { return a.Bag && !b.Bag; });

    uint32 given = 0;
    std::vector<Item*> leftovers;
    for (SetStack const& stack : stacks)
    {
        Item* item = Item::CreateItem(stack.ItemId, stack.Count, ItemContext::NONE, player);
        if (!item)
            continue;
        if (uint32 bonusList = stack.BonusList ? stack.BonusList : GenerateItemRandomBonusListId(stack.ItemId))
            item->SetItemRandomBonusList(bonusList);

        uint16 equipPos = 0;
        ItemPosCountVec storePos;
        InventoryResult canEquip = player->CanEquipItem(NULL_SLOT, equipPos, item, false);
        if (canEquip != EQUIP_ERR_OK && !stack.Bag)
        {
            // the slot is taken by the starting gear of a new character (legs, weapon...): move that item into the bags, then equip the boost's item
            uint16 swapPos = 0;
            if (player->CanEquipItem(NULL_SLOT, swapPos, item, true) == EQUIP_ERR_OK)
            {
                uint8 swapSlot = uint8(swapPos & 255);
                if (Item* oldItem = player->GetItemByPos(INVENTORY_SLOT_BAG_0, swapSlot))
                {
                    ItemPosCountVec oldDest;
                    if (player->CanStoreItem(NULL_BAG, NULL_SLOT, oldDest, oldItem, false) == EQUIP_ERR_OK)
                    {
                        player->RemoveItem(INVENTORY_SLOT_BAG_0, swapSlot, true);
                        player->StoreItem(oldDest, oldItem, true);
                        canEquip = player->CanEquipItem(NULL_SLOT, equipPos, item, false);
                    }
                }
            }
        }
        if (canEquip == EQUIP_ERR_OK)
            player->EquipItem(equipPos, item, true);
        else if (player->CanStoreItem(NULL_BAG, NULL_SLOT, storePos, item, false) == EQUIP_ERR_OK)
            player->StoreItem(storePos, item, true);
        else
        {
            leftovers.push_back(item);
            continue;
        }
        ++given;
    }

    // no room left: the rest by mail, as before
    if (!leftovers.empty())
    {
        CharacterDatabaseTransaction trans = CharacterDatabase.BeginTransaction();
        for (std::size_t i = 0; i < leftovers.size(); i += MAX_MAIL_ITEMS)
        {
            MailDraft draft("Буст персонажа", "В сумках не хватило места. Вот остальное снаряжение.");
            for (std::size_t j = i; j < std::min(leftovers.size(), i + MAX_MAIL_ITEMS); ++j)
            {
                leftovers[j]->SaveToDB(trans);
                draft.AddItem(leftovers[j]);
            }
            draft.SendMailTo(trans, MailReceiver(player, player->GetGUID().GetCounter()), MailSender(MAIL_NORMAL, UI64LIT(0), MAIL_STATIONERY_GM), MAIL_CHECK_MASK_NOT_RETURNABLE);
        }
        CharacterDatabase.CommitTransaction(trans);
        given += uint32(leftovers.size());
    }

    if (uint64 gold = uint64(std::max(sConfigMgr->GetIntDefault("Classic.Shop.BoostGold", 250), 0)) * GOLD)
        player->ModifyMoney(int64(gold));
    return given;
}
}
