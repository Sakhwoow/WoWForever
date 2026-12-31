-- Sos'mol 257281 (ru: Ма'лют, turn-in of "Задание мастера: эликсир силы огра") still stands inside the ruin tower in Alterac
-- Mountains after 2026_12_06_61 (player report, keeper board #444, 01.01.2027). Why: 2026_12_06_61 took z 172.22 from a dev
-- "fall onto the spot" test, but at 358.5 -293.3 that surface is an inner face of the tower wall model under the ramp: the
-- collision there has a wall 1 yd away and the ramp 13 yd above, and the navmesh has no floor at 172 (only 163 and 185.6,
-- the 163 pocket is not connected to the open ground). Measured on the server from vmaps/mmaps (no live sniff or upstream point
-- exists for this spawn, Wowhead pin 38.4 61.2 = 357.6 -291.867):
--   * the stone ramp ends at the tower on a landing at z 185.1, open sky above, navmesh poly connected to the ground;
--   * the tower roof (z 195.42) is a separate navmesh island of 6 polys, not reachable on foot, so it is not used.
-- New point 356.6 -292.37 is on that landing, 1.1 yd from the Wowhead pin, 2.1 yd from the old point, free of any model
-- surface at body height for 2.5 yd, floor 185.11 (+0.01). Orientation unchanged.
-- Rollback: UPDATE `creature` SET `position_x`=358.5, `position_y`=-293.3, `position_z`=172.22 WHERE `guid`=25728100 AND `id`=257281;
-- Safe to run again (second run matches 0 rows).
SET NAMES utf8mb4;
UPDATE `creature` SET `position_x` = 356.6, `position_y` = -292.37, `position_z` = 185.12
WHERE `guid` = 25728100 AND `id` = 257281 AND `map` = 0
  AND ABS(`position_x` - 358.5) < 0.05 AND ABS(`position_y` - (-293.3)) < 0.05;
