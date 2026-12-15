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

// Personal experience rate, a feature of the account: without the unlock every character earns the normal x1. The unlock is a row in
// auth.account_xp_rate_unlock, valid for the whole account on every realm, for good, and is obtained in one of two ways: for free, when any
// character of the account reaches the maximum level (also by the boost service, Source 'maxlevel'), or with the shop product (action 13
// "XpRate"). Without it ".xp rate <number>" answers that the max level or the product is needed.
// The unlock opens ".xp rate <number>" with any number from XpRateCommand.Min (0.5) to XpRateCommand.Max (5), also fractional, e.g. ".xp rate 2.5"
// (".xp rate" shows the current one, ".xp rate default" goes back to x1 and is always allowed). The multiplier applies to all experience
// the player earns (kills, quests, exploration) through the OnGiveXP hook and is kept per character in `character_xp_rate`
// (characters database, hundredths: 250 = x2.5), so it survives relogs and restarts. A rate saved for an account that has no unlock
// is ignored. Hardcore realms (Classic.Hardcore = 1) ignore the command unless XpRateCommand.AllowHardcore = 1 (test only).
//
// worldserver.conf: XpRateCommand.Enable (1), XpRateCommand.Min (0.5), XpRateCommand.Max (5), XpRateCommand.AllowHardcore (0).

#include "Chat.h"
#include "ChatCommand.h"
#include "Config.h"
#include "DatabaseEnv.h"
#include "Player.h"
#include "RBAC.h"
#include "ScriptMgr.h"
#include "StringFormat.h"
#include "WorldSession.h"
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <mutex>
#include <string>
#include <unordered_map>

using namespace Trinity::ChatCommands;

namespace
{
    constexpr uint32 BaseRate = 100;                    // x1 in hundredths

    std::mutex RatesLock;
    std::unordered_map<uint64, uint32> PersonalRates;   // character guid -> chosen rate in hundredths, only players with a rate other than x1

    bool Enabled()
    {
        if (!sConfigMgr->GetBoolDefault("XpRateCommand.Enable", true))
            return false;
        return sConfigMgr->GetBoolDefault("XpRateCommand.AllowHardcore", false) || !sConfigMgr->GetBoolDefault("Classic.Hardcore", false);
    }

    uint32 MinRate()
    {
        return uint32(std::clamp(std::lround(sConfigMgr->GetFloatDefault("XpRateCommand.Min", 0.5f) * 100.0f), 1L, 10000L));
    }

    uint32 MaxRate()
    {
        return std::max(MinRate(), uint32(std::clamp(std::lround(sConfigMgr->GetFloatDefault("XpRateCommand.Max", 5.0f) * 100.0f), 1L, 10000L)));
    }

    std::string FormatRate(uint32 rate)
    {
        uint32 const whole = rate / 100;
        uint32 const frac = rate % 100;
        if (!frac)
            return Trinity::StringFormat("{}", whole);
        if (!(frac % 10))
            return Trinity::StringFormat("{}.{}", whole, frac / 10);
        return Trinity::StringFormat("{}.{:02}", whole, frac);
    }

    bool HasUnlock(uint32 accountId)
    {
        return bool(LoginDatabase.PQuery("SELECT 1 FROM account_xp_rate_unlock WHERE AccountID = {}", accountId));
    }

    // a character at the maximum level (reached or boosted) opens the personal rate for the whole account for good
    void GrantMaxLevelUnlock(Player* player)
    {
        if (!player->IsMaxLevel())
            return;

        LoginDatabase.PExecute("INSERT IGNORE INTO account_xp_rate_unlock (AccountID, Source) VALUES ({}, 'maxlevel')",
            player->GetSession()->GetAccountId());
    }

    uint32 GetRate(uint64 guid)
    {
        std::lock_guard<std::mutex> guard(RatesLock);
        auto itr = PersonalRates.find(guid);
        return itr != PersonalRates.end() ? itr->second : BaseRate;
    }

    void SetRate(Player* player, uint32 rate)
    {
        uint64 const guid = player->GetGUID().GetCounter();
        {
            std::lock_guard<std::mutex> guard(RatesLock);
            if (rate == BaseRate)
                PersonalRates.erase(guid);
            else
                PersonalRates[guid] = rate;
        }

        if (rate == BaseRate)
            CharacterDatabase.PExecute("DELETE FROM character_xp_rate WHERE guid = {}", guid);
        else
            CharacterDatabase.PExecute("REPLACE INTO character_xp_rate (guid, rate) VALUES ({}, {})", guid, rate);
    }

    // "2.5", "2,5", "3" -> hundredths; false for anything else
    bool ParseRate(std::string text, uint32& rate)
    {
        std::replace(text.begin(), text.end(), ',', '.');
        if (text.empty() || text.size() > 8)
            return false;
        for (char c : text)
            if (!(c >= '0' && c <= '9') && c != '.')
                return false;

        char* end = nullptr;
        double const value = std::strtod(text.c_str(), &end);
        if (end != text.c_str() + text.size() || !std::isfinite(value) || value <= 0.0 || value > 100.0)
            return false;

        rate = uint32(std::lround(value * 100.0));
        return true;
    }
}

class xp_rate_PlayerScript : public PlayerScript
{
public:
    xp_rate_PlayerScript() : PlayerScript("xp_rate_PlayerScript") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        if (!Enabled())
            return;

        // also catches characters that were already at the maximum level before this rule and boosted ones
        GrantMaxLevelUnlock(player);

        uint64 const guid = player->GetGUID().GetCounter();
        QueryResult result = CharacterDatabase.PQuery("SELECT rate FROM character_xp_rate WHERE guid = {}", guid);
        if (!result)
            return;

        // only an account with the unlock has a personal rate; the allowed range may have been changed since the rate was chosen
        if (!HasUnlock(player->GetSession()->GetAccountId()))
            return;

        uint32 const rate = std::clamp<uint32>((*result)[0].GetUInt16(), MinRate(), MaxRate());
        std::lock_guard<std::mutex> guard(RatesLock);
        if (rate != BaseRate)
            PersonalRates[guid] = rate;
        else
            PersonalRates.erase(guid);
    }

    void OnLevelChanged(Player* player, uint8 /*oldLevel*/) override
    {
        if (Enabled())
            GrantMaxLevelUnlock(player);
    }

    void OnLogout(Player* player) override
    {
        std::lock_guard<std::mutex> guard(RatesLock);
        PersonalRates.erase(player->GetGUID().GetCounter());
    }

    void OnDelete(ObjectGuid guid, uint32 /*accountId*/) override
    {
        CharacterDatabase.PExecute("DELETE FROM character_xp_rate WHERE guid = {}", guid.GetCounter());
    }

    void OnGiveXP(Player* player, uint32& amount, Unit* /*victim*/) override
    {
        uint32 const rate = GetRate(player->GetGUID().GetCounter());
        if (rate != BaseRate)
            amount = uint32((uint64(amount) * rate + BaseRate / 2) / BaseRate);
    }
};

class xp_rate_commandscript : public CommandScript
{
public:
    xp_rate_commandscript() : CommandScript("xp_rate_commandscript") { }

    std::span<ChatCommandBuilder const> GetCommands() const override
    {
        static ChatCommandTable commandTable =
        {
            // every player, like .commands; what the command does is decided by the account's shop product
            { "xp rate", HandleXpRateCommand, rbac::RBAC_PERM_COMMAND_COMMANDS, Console::No },
        };
        return commandTable;
    }

    static bool HandleXpRateCommand(ChatHandler* handler, Tail args)
    {
        Player* player = handler->GetSession()->GetPlayer();
        ChatHandler chat(handler->GetSession());

        if (!Enabled())
        {
            chat.SendSysMessage("Личный рейт опыта на этом реалме недоступен.");
            return true;
        }

        uint32 const minRate = MinRate();
        uint32 const maxRate = MaxRate();
        std::string_view arg = args;
        while (!arg.empty() && arg.front() == ' ')
            arg.remove_prefix(1);
        while (!arg.empty() && arg.back() == ' ')
            arg.remove_suffix(1);

        uint64 const guid = player->GetGUID().GetCounter();

        if (arg == "default" || arg == "0")
        {
            SetRate(player, BaseRate);
            chat.SendSysMessage("Рейт опыта сброшен: x1.");
            return true;
        }

        if (!HasUnlock(handler->GetSession()->GetAccountId()))
        {
            chat.SendSysMessage("Ваш рейт опыта: x1. Чтобы выбирать рейтинг опыта от x0.5 до x5, достигните максимального уровня на любом персонаже аккаунта или приобретите товар в магазине.");
            return true;
        }

        if (arg.empty())
        {
            chat.SendSysMessage(Trinity::StringFormat("Ваш рейт опыта: x{}. Выбрать: .xp rate <число от {} до {}>, сбросить: .xp rate default.",
                FormatRate(GetRate(guid)), FormatRate(minRate), FormatRate(maxRate)));
            return true;
        }

        uint32 requested = 0;
        if (!ParseRate(std::string(arg), requested) || requested < minRate || requested > maxRate)
        {
            chat.SendSysMessage(Trinity::StringFormat("Рейт опыта должен быть числом от {} до {}.", FormatRate(minRate), FormatRate(maxRate)));
            return true;
        }

        SetRate(player, requested);
        chat.SendSysMessage(Trinity::StringFormat("Рейт опыта установлен: x{}. Он действует на убийства, задания и исследование.", FormatRate(requested)));
        return true;
    }
};

void AddSC_xp_rate()
{
    new xp_rate_PlayerScript();
    new xp_rate_commandscript();
}
