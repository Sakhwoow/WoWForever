SET NAMES utf8mb4;

-- Sapta Sight (spell 8899, item 6637 "Water Sapta", quest 94502 "Call of Water", Stendel's Pond in Westfall) needs a "Shaman Shrine" gameobject
-- as implicit target (conditions 13/4/8899, entry 101750). The only 101750 in the world sits at map 0 (425, 1864), while the Westfall shrines
-- are the generic entry 63674 (two spawns at -10807 1399 and -10799 1423, about 46 60 on the Westfall map). Player Sumrak1988 got "no target" (22.12.2026).
-- Add the generic shrine as a second allowed target. Safe to run again.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 4 AND `SourceEntry` = 8899 AND `ElseGroup` = 1;
INSERT INTO `conditions` SELECT `SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, 1, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, 63674, `ConditionValue3`, `ConditionStringValue1`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, 'Sapta Sight (8899): also the generic Shaman Shrine 63674 (Westfall, Stendels Pond has no 101750)' FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 4 AND `SourceEntry` = 8899 AND `ElseGroup` = 0;
