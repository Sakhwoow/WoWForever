SET NAMES utf8mb4;
-- Shen'dralas quests had no turn-in point on the map (board #199, 25.12.2026). Player Onika could not tell where to hand in
-- "A Heart of Crystal" 99257 and "Corpsefeeder's Carapace" 93574: neither had a quest_poi row, so the log and the map showed
-- nothing. Same method as 2026_12_10_53 (which covered only quests without objectives): one point at the ender's single spawn
-- (ObjectiveIndex -1), on the client map of that spot.
-- UiMap: 2652 as our scoon_polestar guides and the existing points of the same enders; 93041 1443 (Desolace, the same spot as
-- the points of 1368-1384); 93574 1412, the same spot as 93601.
-- INFERRED: live's turn-in points for these quests are not sniffed. Enders whose map could not be confirmed (253136, 253851,
-- 254717, 255678) are left out. Rows go in only for a quest that still has no map point, so later live data wins.
-- Only additions. Safe to run again.

DROP TEMPORARY TABLE IF EXISTS `tmp_turnin_poi_1225`;
CREATE TEMPORARY TABLE `tmp_turnin_poi_1225` (`QuestID` int unsigned NOT NULL PRIMARY KEY, `MapID` int NOT NULL, `UiMapID` int NOT NULL, `X` int NOT NULL, `Y` int NOT NULL, `Z` int NOT NULL);
INSERT INTO `tmp_turnin_poi_1225` (`QuestID`,`MapID`,`UiMapID`,`X`,`Y`,`Z`) VALUES
(92914,1,2652,-2531,1308,153), -- Strange Pylons (ender creature 253471)
(93016,1,2652,-2531,1308,153), -- (ender creature 253471)
(93034,1,2652,-2217,1590,60), -- (ender creature 253177)
(93037,1,2652,-2217,1590,60), -- (ender creature 253177)
(93041,1,1443,-1924,2605,65), -- (ender creature 5397 Uthek the Wise)
(93125,1,2652,-2217,1590,60), -- (ender creature 253177)
(93341,1,2652,-2939,943,135), -- (ender creature 254578)
(93362,1,2652,-2939,943,135), -- (ender creature 254578)
(93568,1,2652,-2805,1057,132), -- (ender creature 255385)
(93574,1,1412,-2326,534,216), -- Corpsefeeder's Carapace (ender creature 253527)
(93609,1,2652,-2939,943,135), -- (ender creature 254578)
(93644,1,2652,-2531,1308,153), -- (ender creature 253471)
(96010,1,2652,-2531,1308,153), -- (ender creature 253471)
(96018,1,2652,-2531,1308,153), -- (ender creature 253471)
(99257,1,2652,-2961,1090,148), -- A Heart of Crystal (ender creature 255486)
(99258,1,2652,-2961,1090,148); -- Mana Mania (ender creature 255486)

INSERT INTO `quest_poi_points` (`QuestID`,`Idx1`,`Idx2`,`X`,`Y`,`Z`,`VerifiedBuild`)
SELECT t.`QuestID`,0,0,t.`X`,t.`Y`,t.`Z`,0 FROM `tmp_turnin_poi_1225` t
WHERE NOT EXISTS (SELECT 1 FROM `quest_poi` p WHERE p.`QuestID` = t.`QuestID`) AND NOT EXISTS (SELECT 1 FROM `quest_poi_points` pp WHERE pp.`QuestID` = t.`QuestID`);
INSERT INTO `quest_poi` (`QuestID`,`BlobIndex`,`Idx1`,`ObjectiveIndex`,`QuestObjectiveID`,`QuestObjectID`,`MapID`,`UiMapID`,`Priority`,`Flags`,`WorldEffectID`,`PlayerConditionID`,`NavigationPlayerConditionID`,`SpawnTrackingID`,`AlwaysAllowMergingBlobs`,`VerifiedBuild`)
SELECT t.`QuestID`,0,0,-1,0,0,t.`MapID`,t.`UiMapID`,0,0,0,0,0,0,0,0 FROM `tmp_turnin_poi_1225` t
WHERE NOT EXISTS (SELECT 1 FROM `quest_poi` p WHERE p.`QuestID` = t.`QuestID`);
DROP TEMPORARY TABLE `tmp_turnin_poi_1225`;
