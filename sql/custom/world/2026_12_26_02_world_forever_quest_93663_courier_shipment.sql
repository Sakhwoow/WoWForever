-- WoW Forever: quest 93663 "Lost in Transit" (Пропажа в пути, Dar 5591 -> Magtoor 1776) could not be done (заявка #174).
-- Its only objective is item 260452 "Courier's Shipment" (quest_objectives 9366300), but the item had no source at all:
-- no creature/gameobject/spell loot, no gameobject_questitem, no object. Only the courier corpse 255831 (guid 48176052,
-- Swamp of Sorrows -10450.6 -2910.2 20.856) stands by the water as decoration. No sniff or dump has the real source.
-- Owner decision (board, #174): put the shipment next to the courier's body. HAND-PLACED, best guess, replace from a sniff.
--   Object 8380400 "Courier's Shipment" (forever 8380xxx range, fits the 23-bit guid entry), chest, crate model 335,
--   lock 43 (the usual quest chest lock), quest 93663 only; loot 8380400 gives 260452 only to players on the quest.
--   Spawn guid 48176060, 1.5 yd from the corpse, 30 s respawn. New spawn: works after the next planned restart.
-- Rollback: nothing existed before, all rows are new:
--   DELETE FROM gameobject WHERE guid=48176060; DELETE FROM gameobject_questitem WHERE GameObjectEntry=8380400;
--   DELETE FROM gameobject_loot_template WHERE Entry=8380400; DELETE FROM gameobject_template_locale WHERE entry=8380400;
--   DELETE FROM gameobject_template WHERE entry=8380400;
-- Safe to run again.

DELETE FROM `gameobject_template` WHERE `entry`=8380400;
INSERT INTO `gameobject_template` (`entry`,`type`,`displayId`,`name`,`IconName`,`castBarCaption`,`unk1`,`size`,`Data0`,`Data1`,`Data2`,`Data3`,`Data8`,`ContentTuningId`,`RequiredLevel`,`AIName`,`ScriptName`,`StringId`,`VerifiedBuild`) VALUES
(8380400,3,335,'Courier''s Shipment','','','',1,43,8380400,0,0,93663,0,0,'','',NULL,0);

DELETE FROM `gameobject_template_locale` WHERE `entry`=8380400 AND `locale`='ruRU';
INSERT INTO `gameobject_template_locale` (`entry`,`locale`,`name`,`castBarCaption`,`unk1`,`VerifiedBuild`) VALUES
(8380400,'ruRU','Груз курьера','','',0);

DELETE FROM `gameobject_loot_template` WHERE `Entry`=8380400;
INSERT INTO `gameobject_loot_template` (`Entry`,`ItemType`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(8380400,0,260452,100,1,1,0,1,1,'Courier''s Shipment - Courier''s Shipment (quest 93663)');

DELETE FROM `gameobject_questitem` WHERE `GameObjectEntry`=8380400;
INSERT INTO `gameobject_questitem` (`GameObjectEntry`,`Idx`,`ItemId`,`VerifiedBuild`) VALUES
(8380400,0,260452,0);

DELETE FROM `gameobject` WHERE `guid`=48176060;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`StringId`,`VerifiedBuild`) VALUES
(48176060,8380400,0,8,0,'0',0,0,0,-1,-10449.5,-2909.0,20.86,1.1809,0,0,0.556296,0.830984,30,255,1,'',NULL,0);
