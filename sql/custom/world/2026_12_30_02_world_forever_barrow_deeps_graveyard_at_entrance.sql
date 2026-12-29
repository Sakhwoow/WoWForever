-- Forever #215: after death in The Barrow Deeps (raid, map 3052, zone 16871) the ghost went to Azshara (safe loc 630, Bitter Reaches GY)
-- which is far from the raid ways in. The raid script sets no entrance location, so graveyard_zone decides.
-- Live ways in: Mount Hyjal portal (4868 -3378), Winterspring ruins (6301 -3852), Blackmaw Hold. The Hyjal portal is the main one
-- and world_safe_locs 1104152 is the spot just outside it ("The Barrow Deeps (raid) - exit outside"), the same spot players
-- are put at when they leave the raid. In a raid the player is revived at the teleport (Player::RepopAtGraveyard), no spirit healer needed.
-- Row (630, 16554) Blackmaw Hold dungeon and (630, 16) Azshara stay as they are: Azshara GY is right for them.
-- Rollback: DELETE FROM `graveyard_zone` WHERE `ID` = 1104152 AND `GhostZone` = 16871;
--           INSERT IGNORE INTO `graveyard_zone` (`ID`,`GhostZone`,`Comment`) VALUES (630,16871,'The Barrow Deeps (raid) - Azshara, Bitter Reaches GY');
-- Safe to run again.

SET NAMES utf8mb4;

DELETE FROM `graveyard_zone` WHERE `ID` = 630 AND `GhostZone` = 16871;
DELETE FROM `graveyard_zone` WHERE `ID` = 1104152 AND `GhostZone` = 16871;
INSERT INTO `graveyard_zone` (`ID`,`GhostZone`,`Comment`) VALUES
(1104152,16871,'The Barrow Deeps (raid) - outside the Mount Hyjal portal (#215)');
