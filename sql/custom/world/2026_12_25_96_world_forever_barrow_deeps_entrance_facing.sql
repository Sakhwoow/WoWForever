SET NAMES utf8mb4;
-- The Barrow Deeps (raid 3052): you arrived facing the way out and walked straight back out (Forever PvE report, 25 Dec 2026).
-- world_safe_locs.Facing is in DEGREES (core uses DegToRad), 2026_12_10_90 wrote 3.9 meant as radians.
-- 3.9 rad = 223.5 degrees: you now face into the raid and the exit sphere is behind you. The exit stays.
-- Safe to run again.  Undo: UPDATE `world_safe_locs` SET `Facing`=3.9 WHERE `ID`=1104151;
UPDATE `world_safe_locs` SET `Facing`=223.5 WHERE `ID`=1104151 AND `MapID`=3052;
