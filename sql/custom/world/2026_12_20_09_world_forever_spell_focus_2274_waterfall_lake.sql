SET NAMES utf8mb4;

-- Shaman quest 94497 Call of Water (Hervdana Saegrund 258203, Wetlands): the Unfilled Brown Waterskin (item 265732, spell 1276954
-- -> item 265734 Full Brown Waterskin) needs spell focus 2274 (client name "Соленое водопадное озеро"). Our world had no
-- gameobject with that focus (nor does the external dump, upstream or Efficient Games data), so the client said "Requires ..."
-- (player report 20.12.2026). Same class as the Hyjal foci 2293/2301 (2026_12_11_43). Wowhead: "fill the skin at the bottom
-- of the waterfalls below Hervdana's cave"; the spot is Wetlands map 65, 75 (owner, 20.12), converted with UiMapAssignment of
-- UiMap 1437 to world -4215.1, -3077.6 (Hervdana herself is at 66.0, 76.7); ground height 8.5 from the herb and ore spawns
-- next to it (z 8-9). Unseen spell focus object, radius 30 yards. Safe to run again (also clears a copy placed by .gobject add).
DELETE FROM `gameobject_template` WHERE `entry` = 48186903;
INSERT INTO `gameobject_template` (`entry`,`type`,`displayId`,`name`,`Data0`,`Data1`) VALUES
(48186903,8,299,'Salty Waterfall Lake (spell focus)',2274,30);
DELETE FROM `gameobject` WHERE `guid` = 48186004 OR `id` = 48186903;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`spawnDifficulties`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,
    `spawntimesecs`,`animprogress`,`state`) VALUES
(48186004,48186903,0,'0',-4215.1,-3077.6,8.5,0,0,0,0,1,300,255,1);
