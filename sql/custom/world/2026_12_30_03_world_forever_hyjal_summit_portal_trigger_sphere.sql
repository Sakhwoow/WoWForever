-- Forever #378 (via #396): the Mount Hyjal portal between the torches (Summit of Eternity, map 1) is seen but does nothing on entry.
-- The player is in a 10-man raid group, no red text, an invisible wall behind the portal; no entry into map 2981 was ever logged.
-- The working way in to The Barrow Deeps (trigger 48181900) is a sphere (Shape 0). This trigger (48181904) is a tall cylinder
-- (radius 8, height 160, offset -80) which was never proven live. Now the same shape as the working one, radius 8 (the old
-- cylinder also had radius 8). Position, action (world_safe_locs 1104149, map 2981) and the portal object stay as they are.
-- Rollback: UPDATE `areatrigger_create_properties` SET `Shape` = 4, `ShapeData0` = 8, `ShapeData1` = 8, `ShapeData2` = 160,
--   `ShapeData3` = 160, `ShapeData4` = -80, `ShapeData5` = -80 WHERE `Id` = 48181904 AND `IsCustom` = 1;
-- Safe to run again (absolute values). Needs a world restart (static triggers are read at start); no rebuild.

SET NAMES utf8mb4;

UPDATE `areatrigger_create_properties` SET `Shape` = 0, `ShapeData0` = 8, `ShapeData1` = 8, `ShapeData2` = 0,
    `ShapeData3` = 0, `ShapeData4` = 0, `ShapeData5` = 0
WHERE `Id` = 48181904 AND `IsCustom` = 1;
