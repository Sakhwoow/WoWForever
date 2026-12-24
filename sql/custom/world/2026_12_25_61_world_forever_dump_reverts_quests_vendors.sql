-- Keeper night 2026-12-25: quest links, vendor goods, trainer spells, quest objectives, gossip and teleports that our earlier
-- files removed or set and the imports of 2026-12-17/18 put back. Only listed keys, every change conditional. Safe to run again.

SET NAMES utf8mb4;

-- 1. Quest givers and takers (2026_12_06_52, 2026_12_03_72, 2026_11_29_22, 2026_12_10_57, 2026_12_04_61, 2026_12_12_70,
--    2026_11_29_50 "writ quests start from their writ only", 2026_12_01_51, 2026_12_12_10)
DELETE FROM `creature_queststarter` WHERE (`id`, `quest`) IN ((8395,3381),(255897,94841),(383,99143),(12736,908),(8379,94316));
DELETE FROM `creature_questender` WHERE (`id`, `quest`) IN ((8395,3381),(13602,7042),(1423,99129),(5953,96822),(12736,908),(15116,8229),(15119,8228));
DELETE FROM `gameobject_queststarter` WHERE (`id`, `quest`) IN ((645166,95912));
DELETE FROM `game_event_creature_quest` WHERE (`id`, `quest`) IN ((15116,8229),(15119,8228));

-- 2. Cenarion Hold AQ quests are offered without the inactive event 86 (2026_12_11_10)
DELETE FROM `game_event_creature_quest` WHERE `eventEntry` = 86 AND `id` IN (15498, 15499, 15500, 15540)   AND `quest` IN (8507, 8556, 8557, 8558, 8689, 8690, 8691, 8692, 8693, 8694, 8695, 8696, 8697, 8698, 8699, 8700, 8701, 8702, 8703, 8704,                   8705, 8706, 8707, 8708, 8709, 8710, 8711, 8712, 8731, 8800);
DELETE FROM `game_event_seasonal_questrelation` WHERE `eventEntry` = 86   AND `questId` IN (8507, 8556, 8557, 8558, 8689, 8690, 8691, 8692, 8693, 8694, 8695, 8696, 8697, 8698, 8699, 8700, 8701, 8702, 8703, 8704,                     8705, 8706, 8707, 8708, 8709, 8710, 8711, 8712, 8731, 8800);

-- 3. Vendor goods live does not sell (2026_12_11_64, 2026_12_03_70, 2026_11_29_50, 2026_12_03_30)
DELETE FROM `npc_vendor` WHERE `type` = 1 AND `item` IN (211779, 212160);
DELETE FROM `npc_vendor` WHERE `type` = 1 AND `entry` = 3537 AND `item` IN (210410, 211487, 210709);
DELETE FROM `npc_vendor` WHERE `type` = 1 AND `entry` = 3134 AND `item` = 210709;
-- 13435 keeps 34262 and 34319: 2026_12_17_30 saw him sell them on live later.
DELETE FROM `npc_vendor` WHERE `entry` IN (13420, 13429, 13432, 13433) AND `item` IN (17195, 34261, 34262, 34319);
DELETE FROM `npc_vendor` WHERE `entry` = 13435 AND `item` = 17195;
DELETE FROM `npc_vendor` WHERE `entry` IN (13418, 13430, 13431, 13434, 13436) AND `item` = 21215;
DELETE FROM `npc_vendor` WHERE `entry` = 227853 AND `type` = 1 AND (`item`, `ExtendedCost`) IN (   (226405, 9083), (236414, 9077), (228121, 9084), (228175, 9078), (228176, 9078), (228189, 9080),   (232454, 9083), (232455, 9083), (232456, 9083), (232457, 9083));
DELETE FROM `npc_vendor` WHERE `entry` = 15078 AND `item` = 274974 AND `ExtendedCost` = 11646;

-- 4. Spells live trainers do not teach (section 2 of 2026_12_11_30). Tiger's Fury 5217 is left out on purpose: it is the
--    castable spell the core scripts, and the trainers are the only place a druid can learn it (independent check 25.12).
DELETE FROM `trainer_spell` WHERE `SpellId` IN (1038, 25895, 19977, 19978, 19979, 25890);
DELETE FROM `trainer_spell` WHERE `TrainerId` = 1 AND `SpellId` IN (3561, 3562, 3563, 3565, 3566, 3567, 10059, 11416, 11417, 11418, 11419, 11420);
DELETE FROM `trainer_spell` WHERE `SpellId` IN (33389, 33392);
DELETE FROM `trainer_spell` WHERE `SpellId` IN (27870, 27871, 1240770, 1240771, 1240772, 1240773, 1240774, 1238299, 1238300, 1326047, 1238073);

-- 5. Trainer rows sniffed again with ReqLevel 0 (2026_10_22_00; every statement only touches ReqLevel = 0)
UPDATE `trainer_spell` SET `ReqLevel` = 6 WHERE `TrainerId` = 10 AND `SpellId` = 332 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 6 WHERE `TrainerId` = 10 AND `SpellId` = 2484 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 1 WHERE `TrainerId` = 10 AND `SpellId` = 8017 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 4 WHERE `TrainerId` = 10 AND `SpellId` = 8042 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 1 WHERE `TrainerId` = 11 AND `SpellId` = 8017 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 4 WHERE `TrainerId` = 11 AND `SpellId` = 8042 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 10 WHERE `TrainerId` = 17 AND `SpellId` = 99 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 8 WHERE `TrainerId` = 17 AND `SpellId` = 339 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 6 WHERE `TrainerId` = 17 AND `SpellId` = 467 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 4 WHERE `TrainerId` = 17 AND `SpellId` = 774 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 14 WHERE `TrainerId` = 17 AND `SpellId` = 782 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 10 WHERE `TrainerId` = 17 AND `SpellId` = 1058 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 1 WHERE `TrainerId` = 17 AND `SpellId` = 1126 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 6 WHERE `TrainerId` = 17 AND `SpellId` = 5177 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 14 WHERE `TrainerId` = 17 AND `SpellId` = 5178 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 8 WHERE `TrainerId` = 17 AND `SpellId` = 5186 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 14 WHERE `TrainerId` = 17 AND `SpellId` = 5187 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 14 WHERE `TrainerId` = 17 AND `SpellId` = 5211 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 12 WHERE `TrainerId` = 17 AND `SpellId` = 5229 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 10 WHERE `TrainerId` = 17 AND `SpellId` = 5232 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 4 WHERE `TrainerId` = 17 AND `SpellId` = 8921 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 10 WHERE `TrainerId` = 17 AND `SpellId` = 8924 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 12 WHERE `TrainerId` = 17 AND `SpellId` = 8936 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 10 WHERE `TrainerId` = 17 AND `SpellId` = 16689 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 12 WHERE `TrainerId` = 17 AND `SpellId` = 437138 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 1 WHERE `TrainerId` = 20 AND `SpellId` = 1494 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 1 WHERE `TrainerId` = 28 AND `SpellId` = 465 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 4 WHERE `TrainerId` = 28 AND `SpellId` = 19740 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 1 WHERE `TrainerId` = 29 AND `SpellId` = 465 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 6 WHERE `TrainerId` = 29 AND `SpellId` = 498 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 6 WHERE `TrainerId` = 29 AND `SpellId` = 639 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 99 WHERE `TrainerId` = 29 AND `SpellId` = 679 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 8 WHERE `TrainerId` = 29 AND `SpellId` = 853 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 8 WHERE `TrainerId` = 29 AND `SpellId` = 1152 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 4 WHERE `TrainerId` = 29 AND `SpellId` = 19740 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 6 WHERE `TrainerId` = 29 AND `SpellId` = 21082 AND `ReqLevel` = 0;
UPDATE `trainer_spell` SET `ReqLevel` = 1 WHERE `TrainerId` = 1233 AND `SpellId` = 1126 AND `ReqLevel` = 0;

-- 6. Quest objectives: exploration doubles (2026_12_12_92), Stalk With The Earthmother (2026_12_10_26), Three Kings of Flame
--    (2026_12_12_10), River Ends (2026_12_05_65), The Debt (2026_12_14_44), Bugged 93949 credit (2026_11_06_60)
DELETE FROM `quest_objectives_locale` WHERE `ID` IN (90000760,90002010,90005780,90008700,90011490,90012650,90014480,90016580,90022400,90029890,90048110,90048420,90060250);
DELETE FROM `quest_objectives` WHERE `VerifiedBuild` = 0 AND `ID` IN (90000760,90002010,90005780,90008700,90011490,90012650,90014480,90016580,90022400,90029890,90048110,90048420,90060250);
DELETE FROM `quest_objectives` WHERE (`ID`, `QuestID`) IN ((7616001,76160),(7615601,76156));
DELETE FROM `quest_objectives` WHERE `ID`=90089616 AND `QuestID`=8961 AND `ObjectID`=21989;
DELETE FROM `quest_objectives_locale` WHERE `QuestId` = 7790;
DELETE FROM `quest_objectives` WHERE `ID` = 90077900 AND `QuestID` = 7790 AND `ObjectID` = 14732;
DELETE FROM `quest_classic_money` WHERE `ID` = 7790 AND `RewardMoney` = 0 AND `RewardMoneyMaxLevel` = 0;
DELETE FROM `quest_objectives_locale` WHERE `ID` = 9400220;
DELETE FROM `quest_objectives` WHERE `ID` = 9400220 AND `QuestID` = 95034;
UPDATE `quest_objectives` SET `ObjectID` = 251727 WHERE `ID` = 468000 AND `QuestID` = 93949 AND `ObjectID` = 257066;

-- 7. Quest 25873 is not in WoW Forever (2026_12_06_59)
DELETE FROM `quest_objectives_locale` WHERE `QuestId` = 25873;
DELETE FROM `quest_objectives` WHERE `QuestID` = 25873;
DELETE FROM `quest_offer_reward` WHERE `ID` = 25873;
DELETE FROM `quest_request_items` WHERE `ID` = 25873;
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25873;
DELETE FROM `quest_poi` WHERE `QuestID` = 25873;
DELETE FROM `quest_template_locale` WHERE `ID` = 25873;
DELETE FROM `quest_template` WHERE `ID` = 25873;

-- 8. Gossip, models and teleports: greeting menus replaced by 2026_12_13_50, one display for 14275 (2026_12_08_40), the dual-spec
--    line on the unlearn window (2026_12_11_03), old HyjalSummit teleport (2026_12_10_90), teleports that crash the client
--    (2026_12_07_23)
DELETE FROM `creature_template_gossip` WHERE (`CreatureID`, `MenuID`) IN ((255894,342),(263399,42965));
DELETE FROM `creature_template_model` WHERE `CreatureID` = 14275 AND `Idx` = 1 AND `CreatureDisplayID` = 3764;
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 4461 AND `OptionID` = 1;
DELETE FROM `game_tele` WHERE (`id`, `name`) IN ((495,'HyjalSummit'),(2330,'ScarletRaidPhase'),(2334,'DalaranCityForever'));

-- 9. Resistances retail does not have (2026_10_11_11): only rows 2026_12_17_50 added.
DELETE FROM `creature_template_resistance` WHERE (`CreatureID`, `School`, `Resistance`) IN (
  (40,2,21),(119,5,20),(157,5,40),(157,6,10),(334,6,100),(423,5,50),(474,3,10),(475,2,21),
  (476,2,24),(521,2,80),(521,3,80),(521,4,80),(521,5,80),(521,6,80),(594,2,10),(594,3,10),
  (594,4,10),(594,5,10),(594,6,10),(619,2,10),(619,3,10),(619,4,10),(619,5,10),(619,6,10),
  (628,2,4),(628,3,7),(628,6,1),(1035,4,25),(1035,5,25),(1035,6,25),(1051,6,100),(1052,6,100),
  (1053,6,100),(1054,6,100),(1169,6,100),(1199,3,10),(1201,3,10),(1222,6,100),(1225,2,40),(1225,4,40),
  (1225,6,40),(1236,2,39),(1253,2,30),(1253,6,70),(1258,2,5),(1258,3,8),(1258,6,2),(1495,6,10),
  (1496,6,10),(1509,3,1),(1514,2,30),(1514,3,10),(1514,4,10),(1514,5,160),(1514,6,20),(1515,6,10),
  (1519,6,10),(1706,2,10),(1706,3,10),(1706,4,10),(1706,5,10),(1706,6,10),(1707,2,10),(1707,3,10),
  (1707,4,10),(1707,5,10),(1707,6,10),(1708,2,10),(1708,3,10),(1708,4,10),(1708,5,10),(1708,6,10),
  (1711,2,10),(1711,3,10),(1711,4,10),(1711,5,10),(1711,6,10),(1715,2,10),(1715,3,10),(1715,4,10),
  (1715,5,10),(1715,6,10),(1725,2,10),(1725,3,10),(1725,4,10),(1725,5,10),(1725,6,10),(1726,2,10),
  (1726,3,10),(1726,4,10),(1726,5,10),(1726,6,10),(1735,6,10),(1736,6,10),(1737,6,10),(1739,6,10),
  (1741,6,10),(1742,6,10),(1743,6,10),(1745,6,10),(1746,6,10),(1838,2,10),(1838,3,10),(1838,4,10),
  (1838,5,10),(1838,6,10),(1839,2,15),(1839,3,15),(1839,4,15),(1839,5,15),(1839,6,15),(1841,2,5),
  (1841,3,5),(1841,4,5),(1841,5,5),(1841,6,5),(1843,2,15),(1843,3,15),(1843,4,15),(1843,5,15),
  (1843,6,15),(1846,2,5),(1846,3,5),(1846,4,5),(1846,5,5),(1846,6,5),(1854,2,10),(1854,3,10),
  (1854,4,10),(1854,5,10),(1854,6,10),(1981,6,100),(2038,6,32),(2149,6,100),(2175,6,10),(2209,6,10),
  (2210,6,10),(2241,3,100),(2252,3,35),(2253,3,36),(2254,3,37),(2255,3,38),(2256,3,39),(2287,3,40),
  (2405,6,10),(2416,3,37),(2418,6,10),(2419,6,10),(2575,6,100),(2577,6,100),(2597,3,100),(2605,3,40),
  (3272,2,70),(3272,5,30),(3630,2,2),(3630,3,2),(3630,4,2),(3630,5,2),(3630,6,2),(3631,2,2),
  (3631,3,2),(3631,4,2),(3631,5,2),(3631,6,2),(3653,2,60),(3662,6,68),(3773,6,104),(3936,2,10),
  (3936,3,10),(3936,4,10),(3936,5,10),(3936,6,10),(4053,6,25),(4062,6,100),(4064,6,100),(4111,2,81),
  (4112,2,80),(4114,2,82),(4116,2,90),(4366,2,15),(4366,3,15),(4366,4,15),(4366,5,15),(4366,6,15),
  (4368,2,15),(4368,3,15),(4368,4,15),(4368,5,15),(4368,6,15),(4371,2,15),(4371,3,15),(4371,4,15),
  (4371,5,15),(4371,6,15),(4396,2,74),(4398,2,80),(4399,2,86),(4400,2,84),(4619,6,128),(4787,2,30),
  (4787,6,70),(5056,2,2),(5056,3,2),(5056,4,2),(5056,5,2),(5056,6,2),(5269,3,30),(5269,6,70),
  (5288,3,1),(5349,2,85),(5349,3,85),(5349,4,85),(5349,5,85),(5349,6,85),(5694,2,10),(5694,3,10),
  (5694,4,10),(5694,5,10),(5694,6,10),(5725,6,10),(5756,2,2),(5756,3,2),(5756,4,2),(5756,5,2),
  (5756,6,2),(5760,6,160),(5769,2,10),(5769,3,10),(5769,4,10),(5769,5,10),(5769,6,10),(5834,2,55),
  (5834,3,55),(5834,4,55),(5834,5,55),(5834,6,55),(5839,6,100),(5840,6,100),(5844,6,100),(5846,6,100),
  (6123,6,100),(6124,6,100),(6200,6,204),(6201,6,209),(6202,6,214),(6352,2,108),(6389,6,10),(6523,6,100),
  (7099,5,20),(7106,6,200),(7107,6,204),(7108,6,208),(7109,6,200),(7110,6,205),(7111,6,212),(7325,2,10),
  (7325,3,10),(7325,4,10),(7325,5,10),(7325,6,10),(7432,3,50),(7433,3,50),(7434,3,50),(7455,3,55),
  (7455,5,25),(7456,3,55),(7456,5,25),(7489,6,10),(8211,2,90),(8211,3,90),(8211,4,90),(8211,5,90),
  (8211,6,90),(8213,2,153),(8213,3,51),(8213,4,51),(8213,5,51),(8213,6,51),(8303,2,40),(8303,3,10),
  (8303,5,230),(8303,6,60),(8337,6,100),(8504,6,100),(8566,6,100),(8637,6,100),(8889,2,100),(8889,5,20),
  (8890,2,100),(8890,5,20),(10038,6,10),(10077,2,100),(10077,3,100),(10077,4,100),(10077,5,100),(10077,6,100),
  (10665,6,10),(10837,2,5),(10837,3,5),(10837,4,5),(10837,5,5),(10837,6,5),(10882,2,2),(10882,3,2),
  (10882,4,2),(10882,5,2),(10882,6,2),(11034,2,30),(11034,3,10),(11034,4,10),(11034,5,10),(11034,6,70),
  (11035,2,30),(11035,6,70),(11036,2,30),(11036,6,70),(11039,2,30),(11039,6,70),(11063,2,30),(11063,6,70),
  (11079,2,10),(11079,3,10),(11079,4,10),(11079,5,10),(11079,6,10),(11440,2,54),(11440,3,54),(11440,4,54),
  (11440,5,54),(11440,6,54),(11442,2,54),(11442,3,54),(11442,4,54),(11442,5,54),(11442,6,54),(11443,2,53),
  (11443,3,53),(11443,4,53),(11443,5,53),(11443,6,53),(11871,2,2),(11871,3,2),(11871,4,2),(11871,5,2),
  (11871,6,2),(11876,6,148),(11896,2,5),(11896,3,5),(11896,4,5),(11896,5,5),(11896,6,5),(11898,2,5),
  (11898,3,5),(11898,4,5),(11898,5,5),(11898,6,5),(12428,6,10),(12431,2,70),(12431,3,70),(12431,4,70),
  (12431,5,70),(12431,6,70),(12432,2,28),(12432,4,28),(12432,6,28),(14232,2,60),(14232,3,60),(14232,4,60),
  (14232,5,60),(14232,6,60),(14343,2,20),(14343,3,20),(14343,5,87),(14343,6,30),(14721,2,10),(14721,3,10),
  (14721,4,10),(14721,5,10),(14721,6,10),(14984,2,10),(14984,3,10),(14984,4,10),(14984,5,10),(14984,6,10),
  (15021,2,10),(15021,3,10),(15021,4,10),(15021,5,10),(15021,6,10),(15022,2,10),(15022,3,10),(15022,4,10),
  (15022,5,10),(15022,6,10),(15692,6,100),(16072,2,10),(16072,3,10),(16072,4,10),(16072,5,10),(16072,6,10));
