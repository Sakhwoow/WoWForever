SET NAMES utf8mb4;

-- Shop portal "Excavation Site: Wetlands" (product 83) used the GM point WhelgarsExcavationSite (1328, -3446.8 -1818.8),
-- about 600 yards from the dungeon. The new point is the dungeon's own way out (world_safe_locs 1104105), 12 yards in front
-- of the entrance trigger (areatrigger spawn 9, radius 4), facing it. 1328 stays as it is (.tele).
-- The id is far above the reserved 2342-2399 block, so it cannot collide with teleports added by later files. Safe to run again.
DELETE FROM `game_tele` WHERE `name` = 'ExcavationSiteWetlandsEntrance';
INSERT INTO `game_tele` (`id`,`position_x`,`position_y`,`position_z`,`orientation`,`map`,`name`) VALUES
(100204,-3704.87,-2380.68,166.317,1.477,0,'ExcavationSiteWetlandsEntrance');
UPDATE `shop_product_action` SET `Param1` = 100204 WHERE `ProductID` = 83 AND `Index` = 0 AND `Action` = 11 AND `Param1` = 1328;
