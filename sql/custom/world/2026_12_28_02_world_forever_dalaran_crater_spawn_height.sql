SET NAMES utf8mb4;

-- Dalaran Crater (Alterac Mountains, map 0): old VMaNGOS 1.12 spawn heights (VerifiedBuild=0, baseline_01) do not match the 71139 client terrain.
-- Ground in the crater is flat at 56-60; spawns hung 6-9 yards above it (Kegan Darkmar, Warden Belamoore, two shield guards at z 66.07) or sat 2-8 yards inside it.
-- No WMO/vmap model stands under them (nearest model 19.7 yards), navmesh has one floor. Z is set to the ground height from data/maps (TC triangle interpolation).
-- Only position_z changes, only rows with VerifiedBuild=0 and the old z (guard AND ABS(z-old)<0.05 makes a re-run a no-op). Ticket 287, 28.12.2026.

UPDATE `creature` SET `position_z`=63.14 WHERE `guid`=20017094 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(55.51))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=57.48 WHERE `guid`=20017103 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.29))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=56.94 WHERE `guid`=20017109 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.40))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=58.89 WHERE `guid`=20017113 AND `id`=2272 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.52))<0.05; -- Dalaran_Theurgist
UPDATE `creature` SET `position_z`=57.06 WHERE `guid`=20017288 AND `id`=2272 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.30))<0.05; -- Dalaran_Theurgist
UPDATE `creature` SET `position_z`=56.31 WHERE `guid`=20017289 AND `id`=2411 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.36))<0.05; -- Ricter
UPDATE `creature` SET `position_z`=58.41 WHERE `guid`=20017296 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(51.56))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=58.55 WHERE `guid`=20017302 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(66.07))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=59.63 WHERE `guid`=20017303 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(57.92))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=57.37 WHERE `guid`=20017306 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(66.07))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=59.88 WHERE `guid`=20017313 AND `id`=2414 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(66.07))<0.05; -- Kegan_Darkmar
UPDATE `creature` SET `position_z`=57.71 WHERE `guid`=20017340 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(55.27))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=58.55 WHERE `guid`=20017341 AND `id`=2415 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(66.13))<0.05; -- Warden_Belamoore
UPDATE `creature` SET `position_z`=58.85 WHERE `guid`=20017347 AND `id`=2272 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.89))<0.05; -- Dalaran_Theurgist
UPDATE `creature` SET `position_z`=59.01 WHERE `guid`=20017349 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.52))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=59.36 WHERE `guid`=20017351 AND `id`=2271 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.39))<0.05; -- Dalaran_Shield_Guard
UPDATE `creature` SET `position_z`=59.45 WHERE `guid`=20017355 AND `id`=2272 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(54.91))<0.05; -- Dalaran_Theurgist
UPDATE `creature` SET `position_z`=59.63 WHERE `guid`=25069212 AND `id`=2272 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(57.92))<0.05; -- Dalaran_Theurgist
UPDATE `creature` SET `position_z`=57.71 WHERE `guid`=25069360 AND `id`=2272 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(55.27))<0.05; -- Dalaran_Theurgist
UPDATE `creature` SET `position_z`=59.01 WHERE `guid`=25069396 AND `id`=2272 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(53.52))<0.05; -- Dalaran_Theurgist

UPDATE `waypoint_path_node` SET `PositionZ`=58.75 WHERE `PathId`=800171130 AND `NodeId`=1 AND ABS(`PositionZ`-(53.37))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.07 WHERE `PathId`=800171130 AND `NodeId`=2 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=58.31 WHERE `PathId`=800171130 AND `NodeId`=3 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=56.64 WHERE `PathId`=800171130 AND `NodeId`=4 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=56.43 WHERE `PathId`=800171130 AND `NodeId`=5 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=56.53 WHERE `PathId`=800171130 AND `NodeId`=6 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=56.83 WHERE `PathId`=800171130 AND `NodeId`=7 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=56.64 WHERE `PathId`=800171130 AND `NodeId`=8 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=58.07 WHERE `PathId`=800171130 AND `NodeId`=9 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.77 WHERE `PathId`=800171130 AND `NodeId`=10 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.59 WHERE `PathId`=800171130 AND `NodeId`=11 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=58.89 WHERE `PathId`=800171130 AND `NodeId`=12 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=59.74 WHERE `PathId`=800173510 AND `NodeId`=1 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.04 WHERE `PathId`=800173510 AND `NodeId`=2 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=58.50 WHERE `PathId`=800173510 AND `NodeId`=3 AND ABS(`PositionZ`-(53.24))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.26 WHERE `PathId`=800173510 AND `NodeId`=4 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.63 WHERE `PathId`=800173510 AND `NodeId`=5 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.76 WHERE `PathId`=800173510 AND `NodeId`=6 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.77 WHERE `PathId`=800173510 AND `NodeId`=7 AND ABS(`PositionZ`-(54.92))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.87 WHERE `PathId`=800173510 AND `NodeId`=8 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=56.83 WHERE `PathId`=800173510 AND `NodeId`=9 AND ABS(`PositionZ`-(53.28))<0.05;
UPDATE `waypoint_path_node` SET `PositionZ`=57.10 WHERE `PathId`=800173510 AND `NodeId`=10 AND ABS(`PositionZ`-(53.28))<0.05;
