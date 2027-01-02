-- Forever #497: the «Shipping Label» (Транспортная этикетка, items 280179 Alliance and 280180 Horde) never came out of a stocked crate.
-- Live: the quest text says "A torn shipping label can be found on the side of the now fully stocked crate" (quests 98247 / 98248,
-- started by the label itself, 2026_11_20_63 made the label stay in the bags). Our Stock Crate spells (1247426-1247443, 1247446-1247457,
-- `spell_loot_template`) gave only the Sealed crate, and no loot table, spell or script anywhere hands out the labels
-- (forever_characters and forever_characters_hc: 0 label items ever), so the quest line «Shipping Label» -> «You're Hired!» could not start.
-- Now every Stock Crate spell also gives the label of the player's faction, but only while the player has neither the label in the bags
-- nor the label quest in the log or done (so once; a label that was thrown away comes again with the next stocked crate until the quest is taken).
-- The faction is cut by the item's own flags (280179 Alliance, 280180 Horde; Loot.cpp ItemAllowedForPlayer).
-- Conditions (source type 12 = spell loot): 47 QUESTSTATE quest, state mask 1 (not taken), 2 ITEM NOT (the label, count 1).
-- Safe to run again. Rollback:
--   DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 12 AND `SourceGroup` BETWEEN 1247426 AND 1247457 AND `SourceEntry` IN (280179, 280180);
--   DELETE FROM `spell_loot_template` WHERE `Entry` BETWEEN 1247426 AND 1247457 AND `Item` IN (280179, 280180);
SET NAMES utf8mb4;

DELETE FROM `spell_loot_template` WHERE `Entry` BETWEEN 1247426 AND 1247457 AND `Item` IN (280179, 280180);
INSERT INTO `spell_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT s.`Entry`, 0, l.`Item`, 100, 0, 1, 0, 1, 1, CONCAT('Stock Crate: Shipping Label once (#497), ', l.`Side`)
FROM (SELECT DISTINCT `Entry` FROM `spell_loot_template` WHERE `Entry` BETWEEN 1247426 AND 1247457 AND `Item` BETWEEN 248765 AND 248779) s
JOIN (SELECT 280179 AS `Item`, 'Alliance' AS `Side` UNION ALL SELECT 280180, 'Horde') l;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 12 AND `SourceGroup` BETWEEN 1247426 AND 1247457 AND `SourceEntry` IN (280179, 280180);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `ConditionStringValue1`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`)
SELECT 12, t.`Entry`, t.`Item`, 0, 0, 47, 0, IF(t.`Item` = 280179, 98247, 98248), 1, 0, '', 0, 0, 0, '', 'Shipping Label only while its quest is not taken (#497)'
FROM `spell_loot_template` t WHERE t.`Entry` BETWEEN 1247426 AND 1247457 AND t.`Item` IN (280179, 280180)
UNION ALL
SELECT 12, t.`Entry`, t.`Item`, 0, 0, 2, 0, t.`Item`, 1, 0, '', 1, 0, 0, '', 'Shipping Label only if not already in the bags (#497)'
FROM `spell_loot_template` t WHERE t.`Entry` BETWEEN 1247426 AND 1247457 AND t.`Item` IN (280179, 280180);
