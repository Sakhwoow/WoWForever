-- Marn Euhorn 264795 (ru: Марн Вечный Рог, Hyjal Summit camp, map 1) stands under the floor of a platform model
-- (player report, keeper board #521, 03.01.2027). Why: spawn 26479500 came from 2026_11_05_99 (AnoCore restore,
-- VerifiedBuild 0) with z 1648.81 = the terrain height from .map at 5225.57 -3298.39 (checked: difference 0.00). The same spot
-- carries a walkable platform model (vmap FILE0004BF9E, flat floor at z 1654.55 under the spot).
-- Measured on the server from vmaps/mmaps:
--   * navmesh has two polygons at this x/y: terrain 1648.9 (an isolated pocket under the platform, NOT connected to open
--     ground) and the platform floor 1655.1 (connected to open ground, so players can walk onto it);
--   * the model floor is 1654.55 in 7 probe points inside 2 yd (flat), nothing above the spawn point between the floor and the next surface at 1692.
-- x, y and orientation are not changed, only z is raised by 5.74 yd to the platform floor (+0.01).
-- Rollback: UPDATE `creature` SET `position_z`=1648.81 WHERE `guid`=26479500 AND `id`=264795;
-- (row copy: /home/admin/ops/logs/521_marn_euhorn_backup_20270103.sql on the server)
-- Safe to run again (second run matches 0 rows).
SET NAMES utf8mb4;
UPDATE `creature` SET `position_z` = 1654.56
WHERE `guid` = 26479500 AND `id` = 264795 AND `map` = 1
  AND ABS(`position_x` - 5225.57) < 0.05 AND ABS(`position_y` - (-3298.39)) < 0.05
  AND ABS(`position_z` - 1648.81) < 0.05;
