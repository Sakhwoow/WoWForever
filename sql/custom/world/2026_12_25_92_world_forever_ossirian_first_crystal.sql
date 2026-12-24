SET NAMES utf8mb4;
-- Forever: Ruins of Ahn'Qiraj (map 509), Ossirian the Unscarred: the crystal that stands before the pull (patch 1.11).
-- classic_instance_ruins_of_ahnqiraj keeps exactly this spawn id (CLASSIC_AQ20_PYLON_KEPT_SPAWN_ID = 30399461) and
-- expects it at the central spot, which SpawnNewCrystals therefore leaves out of the first two crystals. The spawn was
-- missing from forever_world, so no crystal was visible until the fight had started and the raid had none near the boss.
-- Spot, rotation and respawn time as in the sniffed 180619 spawn of the Legion world (guid 49746).
-- Only adds one row. Rollback: DELETE FROM `gameobject` WHERE `guid` = 30399461 AND `id` = 180619;
INSERT IGNORE INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnDifficulties`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `VerifiedBuild`) VALUES
(30399461, 180619, 509, 0, 0, '148', 0, 0, 0, -1, -9407.72, 1960.21, 85.6391, 1.11701, 0, 0, 0.529919, 0.848048, 300, 100, 1, 0);
