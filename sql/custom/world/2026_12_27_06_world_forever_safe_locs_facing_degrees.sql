SET NAMES utf8mb4;
-- world_safe_locs.Facing is in DEGREES (core: DegToRad), these custom spots were written in radians, so players arrived
-- facing almost due north whatever was intended. Hyjal Summit (1104149) landed players facing the way out up the slope
-- (player report 27 Dec 2026, a wall at the entrance). Same fault as The Barrow Deeps (2026_12_25_96).
-- Safe to run again (absolute values, guarded by the old value). Undo: set Facing back to the radian value in the comment.
UPDATE `world_safe_locs` SET `Facing`=179.9 WHERE `ID`=1101201 AND `MapID`=0 AND `Facing`<6.29; -- was 3.14
UPDATE `world_safe_locs` SET `Facing`=179.9 WHERE `ID`=1101202 AND `MapID`=0 AND `Facing`<6.29; -- was 3.14
UPDATE `world_safe_locs` SET `Facing`=179.9 WHERE `ID`=1101203 AND `MapID`=0 AND `Facing`<6.29; -- was 3.14
UPDATE `world_safe_locs` SET `Facing`=266.4 WHERE `ID`=1104100 AND `MapID`=2999 AND `Facing`<6.29; -- was 4.65
UPDATE `world_safe_locs` SET `Facing`=88.4 WHERE `ID`=1104101 AND `MapID`=0 AND `Facing`<6.29; -- was 1.542
UPDATE `world_safe_locs` SET `Facing`=290.8 WHERE `ID`=1104103 AND `MapID`=0 AND `Facing`<6.29; -- was 5.075
UPDATE `world_safe_locs` SET `Facing`=296.0 WHERE `ID`=1104104 AND `MapID`=2998 AND `Facing`<6.29; -- was 5.167
UPDATE `world_safe_locs` SET `Facing`=264.6 WHERE `ID`=1104105 AND `MapID`=0 AND `Facing`<6.29; -- was 4.618
UPDATE `world_safe_locs` SET `Facing`=91.2 WHERE `ID`=1104120 AND `MapID`=2970 AND `Facing`<6.29; -- was 1.591
UPDATE `world_safe_locs` SET `Facing`=320.3 WHERE `ID`=1104121 AND `MapID`=0 AND `Facing`<6.29; -- was 5.59
UPDATE `world_safe_locs` SET `Facing`=18.0 WHERE `ID`=1104122 AND `MapID`=3039 AND `Facing`<6.29; -- was 0.315
UPDATE `world_safe_locs` SET `Facing`=198.1 WHERE `ID`=1104123 AND `MapID`=0 AND `Facing`<6.29; -- was 3.457
UPDATE `world_safe_locs` SET `Facing`=90.0 WHERE `ID`=1104124 AND `MapID`=2994 AND `Facing`<6.29; -- was 1.571
UPDATE `world_safe_locs` SET `Facing`=314.9 WHERE `ID`=1104125 AND `MapID`=1 AND `Facing`<6.29; -- was 5.496
UPDATE `world_safe_locs` SET `Facing`=274.3 WHERE `ID`=1104126 AND `MapID`=2974 AND `Facing`<6.29; -- was 4.788
UPDATE `world_safe_locs` SET `Facing`=143.2 WHERE `ID`=1104127 AND `MapID`=1 AND `Facing`<6.29; -- was 2.5
UPDATE `world_safe_locs` SET `Facing`=298.5 WHERE `ID`=1104128 AND `MapID`=3001 AND `Facing`<6.29; -- was 5.209
UPDATE `world_safe_locs` SET `Facing`=223.5 WHERE `ID`=1104130 AND `MapID`=2959 AND `Facing`<6.29; -- was 3.9
UPDATE `world_safe_locs` SET `Facing`=43.5 WHERE `ID`=1104148 AND `MapID`=0 AND `Facing`<6.29; -- was 0.759
UPDATE `world_safe_locs` SET `Facing`=179.9 WHERE `ID`=1104149 AND `MapID`=2981 AND `Facing`<6.29; -- was 3.14
UPDATE `world_safe_locs` SET `Facing`=247.6 WHERE `ID`=1104150 AND `MapID`=1 AND `Facing`<6.29; -- was 4.322
UPDATE `world_safe_locs` SET `Facing`=99.8 WHERE `ID`=1104152 AND `MapID`=1 AND `Facing`<6.29; -- was 1.7419
