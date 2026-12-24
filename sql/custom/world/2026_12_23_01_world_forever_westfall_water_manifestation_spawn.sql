SET NAMES utf8mb4;

-- Quest 94502 "Call of Water" (Alliance, Stendel's Pond in Westfall): the invisible "Corrupt Minor Manifestation of Water" (5894, drops quest item 7812) has
-- only one spawn in the world, in Silverpine at the Horde shrine (418.9 1831.7 map 0). The Westfall shrines (63674 at -10807 1399 and -10799 1423) have none,
-- so after drinking the Sapta (spell 8899) the player sees nothing (Sumrak1988, 23.12.2026). Copy of the Silverpine spawn 20084707 next to the Westfall shrines,
-- standing still (the original walks path 810058940), aura 8203 (invisibility, as in creature_template_addon). Position is a guess between the two shrines, z 33.6.
-- Takes effect after the world restarts. Safe to run again.
DELETE FROM `creature_addon` WHERE `guid` = 48186101;
DELETE FROM `creature` WHERE `guid` = 48186101;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curHealthPct`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`unit_flags3`,`ScriptName`,`StringId`,`VerifiedBuild`)
SELECT 48186101,`id`,0,0,0,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,-10803.0,1411.0,33.6,`orientation`,`spawntimesecs`,0,0,`curHealthPct`,0,`npcflag`,`unit_flags`,`unit_flags2`,`unit_flags3`,`ScriptName`,`StringId`,`VerifiedBuild` FROM `creature` WHERE `guid` = 20084707;
INSERT INTO `creature_addon` (`guid`,`PathId`,`mount`,`MountCreatureID`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`)
SELECT 48186101,0,`mount`,`MountCreatureID`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras` FROM `creature_addon` WHERE `guid` = 20084707;
