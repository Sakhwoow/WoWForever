SET NAMES utf8mb4;
-- Krol'dok Stronghold (map 3039), #268: the exit landing (world_safe_locs 1104123) was 10 y NORTH of the entrance trigger,
-- that is deeper in the cave. The dungeon lies to the north, the way out is to the south, so a player leaving had to walk
-- back through the entrance trigger and was pulled in again. Turning the landing (2026_12_27_07) does not help with that.
-- New landing: 20 y from the trigger on the outside (south), on the navmesh floor, facing away from the cave (degrees).
-- The spot is from the navmesh, not from live data. The entrance trigger gets its normal 4 y size back.
-- Safe to run again. Undo: LocX -7659.97, LocY -3713.1, LocZ 157.51, Facing 344.5; ShapeData0/1 of 322 = 2.
UPDATE `world_safe_locs` SET `LocX` = -7688.4, `LocY` = -3717.6, `LocZ` = 157.9, `Facing` = 198.1 WHERE `ID` = 1104123 AND `MapID` = 0;
UPDATE `areatrigger_create_properties` SET `ShapeData0` = 4, `ShapeData1` = 4 WHERE `Id` = 322 AND `IsCustom` = 1;
