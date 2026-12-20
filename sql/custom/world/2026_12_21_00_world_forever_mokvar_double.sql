SET NAMES utf8mb4;
-- Mokvar in Grommash Hold (Orgrimmar) stood twice again and sold the dungeon set pieces to everybody.
--
-- 2026_10_28_81 removed the Forever twin 230317 and moved its stock to the vanilla 16012, but the sniffed vendor conditions stayed
-- on 230317 (conditions type 23, 280 rows: every item is sold only after one of its set quests is rewarded, 144 items, 71 quests).
-- Then the Wowhead spawn import (2026_11_20_93, guid 47600404) put the twin back on the same spot. The result: two Mokvars on one
-- spot, 16012 sold all 144 items without any quest and the twin (the one with the conditions) showed nothing to a player without
-- the quests.
--
-- Fix: the twin's spawn goes, 16012 takes over the quests the twin gave and took (28 starts and 36 ends only the twin had) and the
-- vendor conditions. Safe to run again (INSERT IGNORE on the primary keys, the rest is DELETE by key).
DELETE FROM `creature` WHERE `guid`=47600404 AND `id`=230317;
DELETE FROM `creature_addon` WHERE `guid`=47600404;

INSERT IGNORE INTO `creature_queststarter` (`id`,`quest`,`VerifiedBuild`)
SELECT 16012,`quest`,`VerifiedBuild` FROM `creature_queststarter` WHERE `id`=230317;
INSERT IGNORE INTO `creature_questender` (`id`,`quest`,`VerifiedBuild`)
SELECT 16012,`quest`,`VerifiedBuild` FROM `creature_questender` WHERE `id`=230317;

INSERT IGNORE INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,
    `ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`ConditionStringValue1`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`)
SELECT `SourceTypeOrReferenceId`,16012,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,
    `ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`ConditionStringValue1`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`
FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=230317;
