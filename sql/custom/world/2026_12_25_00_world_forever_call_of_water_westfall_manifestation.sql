SET NAMES utf8mb4;

-- Quest 94503 "Call of Water" (Alliance shaman): taken at the Forgotten Shrine (619896) in Westfall and turned in to "Minor Manifestation of Water"
-- (5895, "Speak to the Minor Manifestation of Water in Westfall"), which has no spawn anywhere (only the Horde brazier script in Silverpine summons it),
-- so the quest cannot be turned in (Sumrak1988, forum 939, 23.12.2026). Spawn it next to the shrine, where the player stands after taking the quest.
-- A permanent spawn, not a summon: a player who already holds 94503 can turn it in without abandoning. Height checked against the map file (32.99).
-- Takes effect after the world restarts. Safe to run again.
DELETE FROM `creature` WHERE `guid` = 48186102 AND `id` = 5895;
INSERT IGNORE INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curHealthPct`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`unit_flags3`,`ScriptName`,`StringId`,`VerifiedBuild`)
VALUES (48186102,5895,0,0,0,'0',0,0,0,-1,0,0,-10800.0,1418.0,33.0,1.6,285,0,0,NULL,0,NULL,NULL,NULL,NULL,'',NULL,0);
