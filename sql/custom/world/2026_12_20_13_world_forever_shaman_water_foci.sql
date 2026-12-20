SET NAMES utf8mb4;

-- Shaman "Call of Water" chain (Sumrak1988, 20.12.2026): the waterskin spells need a spell focus object that the world does not have
-- (same class as focus 2274 in 2026_12_20_09). Client names (SpellFocusObject.db2):
--   2275 "находиться рядом с водопадом Каменной Стражи" (quest 94499, item 265747, spell 1277050), Redridge Mountains, player map
--        coordinates 71.8, 59.9 converted with UiMapAssignment of UiMap 1433 to world -9442.3, -3239.9; height 62 is a guess from the
--        nearest spawns (49-97 on the slope), so the radius is 40 yards (the check is 3D).
--   2276 "Воды Астранаара" (quest 94500, item 265772, spell 1277112), Astranaar in Ashenvale. No exact spot known yet: the object sits in
--        the middle of the town and has a wide radius so the whole town works. Narrow it when a player gives the spot.
-- Unseen spell focus objects. Safe to run again.
DELETE FROM `gameobject_template` WHERE `entry` IN (48186904, 48186905);
INSERT INTO `gameobject_template` (`entry`,`type`,`displayId`,`name`,`Data0`,`Data1`) VALUES
(48186904,8,299,'Stonewatch Falls (spell focus)',2275,40),
(48186905,8,299,'Waters of Astranaar (spell focus)',2276,100);
DELETE FROM `gameobject` WHERE `guid` IN (48186005, 48186006) OR `id` IN (48186904, 48186905);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`spawnDifficulties`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,
    `spawntimesecs`,`animprogress`,`state`) VALUES
(48186005,48186904,0,'0',-9442.3,-3239.9,62,0,0,0,0,1,300,255,1),
(48186006,48186905,1,'0',2720,-420,110,0,0,0,0,1,300,255,1);
