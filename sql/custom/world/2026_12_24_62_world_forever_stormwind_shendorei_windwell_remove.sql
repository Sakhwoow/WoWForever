-- Forever: убрать постоянный спавн «Ветряной колодец шен'дорай» (271929) у аукциона Штормграда.
-- Заявка Хранителя #162 (игрок nemopank, 24.12.2026): игрушка «стоит несколько дней и не исчезает».
-- Причина: существо 271929 призывает игрушка (заклинание 1309618, SUMMON 28, SummonProperties 6819,
-- длительность 15 минут). Сниф 71346 поймал чужой призыв игрока, и импорт снифов записал его
-- постоянным спавном (guid 21500053, файлы 2026_12_17_52_world_forever_sniff_gaps.sql и
-- 2026_12_18_01_world_forever_sniff_full.sql). addon, pool, spawn_group, события и формации у guid нет.
-- Удаление по guid И entry И координатам, чужие спавны не задевает. Повторный прогон ничего не меняет.
--
-- Откат (вернуть строку как было):
-- INSERT IGNORE INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curHealthPct`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`unit_flags3`,`ScriptName`,`StringId`,`VerifiedBuild`) VALUES
-- (21500053,271929,0,0,0,'0',0,0,0,-1,0,0,-8817.14453,643.93323,94.31201,0.0,300,0.0,0,NULL,0,NULL,NULL,NULL,NULL,'',NULL,71346);

SET NAMES utf8mb4;

DELETE FROM `creature`
 WHERE `guid` = 21500053 AND `id` = 271929 AND `map` = 0
   AND `position_x` BETWEEN -8822 AND -8812
   AND `position_y` BETWEEN 639 AND 649;

-- На случай, если guid сменится при новом импорте: тот же призыв игрушки в той же точке.
DELETE FROM `creature`
 WHERE `id` = 271929 AND `map` = 0
   AND `position_x` BETWEEN -8822 AND -8812
   AND `position_y` BETWEEN 639 AND 649;
