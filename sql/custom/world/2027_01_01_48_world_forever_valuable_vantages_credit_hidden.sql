-- Valuable Vantages (98095), request #456: the credit NPCs 270573 and 270574 could be targeted (health bar, tooltip
-- "Credit, level 1, Beast"), and the quest objectives had no Russian text.
--
-- Cause: 2026_12_06_73 gave 270573-270575 faction 7 and unit_flags 768 (immune to players and NPCs) only. The live-sniffed
--   270575 (2026_12_18_01 sniff_full, build 70425) has unit_flags 33555200 (768 + 33554432 NOT_SELECTABLE), unit_flags2 67110912 and
--   unit_flags3 32768. 270575 got those back from the sniff file, 270573/270574 stayed selectable. The model (display 13069) is the
--   invisible trigger model, so only targeting and the nameplate showed them.
--   Place Vial 1306700 picks its targets by entry (conditions 13/2) and the core does not check the untargetable flag for entry
--   targets (SpellInfo::CheckTarget, the check is commented out), so the kill credit from SmartAI still works as for 270575.
-- 1. 270573 and 270574 take the live flags of 270575 (unit_flags, unit_flags2, unit_flags3).
-- 2. Spawn 987700139 (270573 at -275.01 -296.91 170.41) is removed: 2026_11_25_20 had moved the southern credit to Dun Garok
--    (guid 920017003), 2026_12_17_50 (external dump gaps) put a second one back on the western spot. A vial placed in the west
--    would have given the southern credit as well.
-- 3. Russian objective lines (quest_objectives_locale) from Wowhead Forever (nether.wowhead.com/forever/tooltip/quest/98095?locale=7).
--    The Russian story text (QuestDescription) has no source yet and stays English.
-- Safe to run again. Rollback: docs/keeper-server-reports/456-202601012330.md.

UPDATE `creature_template` SET `unit_flags`=33555200, `unit_flags2`=67110912, `unit_flags3`=32768 WHERE `entry` IN (270573,270574);

DELETE FROM `creature` WHERE `guid`=987700139 AND `id`=270573;

INSERT IGNORE INTO `quest_objectives_locale` (`ID`,`locale`,`QuestId`,`StorageIndex`,`Description`,`VerifiedBuild`) VALUES
(476860,'ruRU',98095,0,'Разместите западный флакон',-456),
(476861,'ruRU',98095,1,'Разместите северный флакон',-456),
(476862,'ruRU',98095,2,'Разместите южный флакон',-456);
