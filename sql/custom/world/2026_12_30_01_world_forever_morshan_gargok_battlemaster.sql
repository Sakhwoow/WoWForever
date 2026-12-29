-- #377 Forever: в лагере Мор'Шан (Северные Степи) нет боевого мастера Warsong Gulch Гаргока (19910).
-- Шаблон 19910 в базе есть (npcflag 1048577, меню 8076, battlemaster_entry 19910 -> 2, экипировка, адон с волком),
-- а спавна у лагеря не было. Точка и поворот те же, что в AzerothCore и Legion (1034.16 -2092.87 124.893, 4.62512).
-- Только добавление одной строки. Откат: DELETE FROM `creature` WHERE `guid`=920377001 AND `id`=19910;
SET NAMES utf8mb4;

DELETE FROM `creature` WHERE `guid` = 920377001;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curHealthPct`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`unit_flags3`,`ScriptName`,`StringId`,`VerifiedBuild`) VALUES
(920377001,19910,1,0,0,'0',0,0,0,-1,0,1,1034.16,-2092.87,124.893,4.62512,600,0,0,NULL,0,NULL,NULL,NULL,NULL,'',NULL,0);
