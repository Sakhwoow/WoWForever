-- Forever #421: "A Sealed Crate" for the Sealed Apprentice Crates gave no Merchant's Favor (currency 3402) at Dokimi
-- <Inventory Intake> (256386, the Crossroads) and Marcy Baker (256390, Three Corners).
-- Cause: 2026_12_18_01_world_forever_sniff_full replaced the quest_template rows of 91899 and 91904 with the sniffed rows
-- (VerifiedBuild 70338). Live gives the Favor of these quests through a treasure picker (EG Link quests.enUS 1.60.1.71427:
-- 91899 picker 4518, 91904 picker 4522, no currencies in the quest rewards), and our core does not hand out treasure
-- pickers (HandleQueryTreasurePicker: "Missing treasure picker implementation"), so the sniffed row left the quests with
-- no Favor at all. The other eight crate quests (91900-91903, 91905-91908) were not in that sniff and kept their Favor.
-- Amounts as before the sniff (2026_11_05_99 restore data and Wowhead, see 2026_11_24_61):
--   91899  Sealed Apprentice Crate (white) 248765   5 Favor
--   91904  Sealed Apprentice Crate (green) 248770  10 Favor
-- Only rows that still have no currency reward are changed. Safe to run again.
-- Rollback: UPDATE `quest_template` SET `RewardCurrencyID1`=0, `RewardCurrencyQty1`=0 WHERE `ID` IN (91899, 91904);
SET NAMES utf8mb4;

UPDATE `quest_template` SET `RewardCurrencyID1` = 3402, `RewardCurrencyQty1` = 5
  WHERE `ID` = 91899 AND `RewardCurrencyID1` = 0 AND `RewardCurrencyQty1` = 0;
UPDATE `quest_template` SET `RewardCurrencyID1` = 3402, `RewardCurrencyQty1` = 10
  WHERE `ID` = 91904 AND `RewardCurrencyID1` = 0 AND `RewardCurrencyQty1` = 0;
