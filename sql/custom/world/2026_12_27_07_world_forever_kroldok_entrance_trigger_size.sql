SET NAMES utf8mb4;
-- Krol'dok Stronghold (map 3039), ForeverCore #268: after leaving the dungeon a player is pulled straight back in.
-- The exit landing (world_safe_locs 1104123, map 0, -7659.97 -3713.1) is 10.1 y from the entrance trigger (areatrigger 32,
-- create properties 322, -7669.7 -3710.4). The trigger was a 4 y sphere; the player's own reach adds about 1.5 y (see Blackmaw,
-- 2026_12_16_75), so only about 4.6 y were free between the landing and the trigger. The landing also faced the trigger:
-- world_safe_locs.Facing is in DEGREES (core DegToRad); 2026_12_27_06 turned the old radian 3.457 into 198.1, i.e. due west,
-- straight at the trigger (bearing from the landing to the trigger is 164.5 deg).
-- Fix: a 2 y sphere (about 3.5 y with the player's reach, about 6.6 y free) and a landing that faces away (344.5 deg).
-- The spots themselves are INFERRED (no live data), so they are not moved. Only areatrigger 32 uses create properties 322.
-- Safe to run again (absolute values). Undo: ShapeData0/1 back to 4, Facing of 1104123 back to 198.1 (3.457 before 06).
UPDATE `areatrigger_create_properties` SET `ShapeData0` = 2, `ShapeData1` = 2 WHERE `Id` = 322 AND `IsCustom` = 1;
UPDATE `world_safe_locs` SET `Facing` = 344.5 WHERE `ID` = 1104123 AND `MapID` = 0;
