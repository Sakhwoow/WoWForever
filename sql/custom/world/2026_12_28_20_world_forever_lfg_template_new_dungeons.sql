SET NAMES utf8mb4;
-- Forever: the Group Finder could not send anyone into City of Dalaran (activity 896, LFGDungeons 3271), Ruins of Lordaeron (3272),
-- Hall of Thanes (3273) and Excavation Site: Wetlands (3274). LFGMgr::LoadLFGDungeons takes the way in from `lfg_dungeon_template`,
-- and when there is no row from the map's `areatrigger_teleport`. These four dungeons have neither (their doors are a Sewer Grate
-- or a server areatrigger), so the server logged "Failed to load dungeon ... cant find areatrigger for map ..." (DBErrors.log) and
-- the dungeon kept coordinates 0,0,0: "Enter" did nothing (player report 28 Dec 2026, City of Dalaran, ticket 330).
-- The rows below point the finder at the same inside landing the bots already use (world_safe_locs 1104130, 1104100, 1104102, 1104104).
-- `orientation` is in RADIANS here (world_safe_locs.Facing is degrees: 223.5 / 266.4 / 0 / 296.0). Read at world start, needs a restart.
-- Safe to run again. Undo: DELETE FROM `lfg_dungeon_template` WHERE `dungeonId` IN (3271,3272,3273,3274); (no rows existed before)
DELETE FROM `lfg_dungeon_template` WHERE `dungeonId` IN (3271,3272,3273,3274);
INSERT INTO `lfg_dungeon_template` (`dungeonId`,`name`,`position_x`,`position_y`,`position_z`,`orientation`,`requiredItemLevel`,`VerifiedBuild`) VALUES
(3271,'City of Dalaran',309.8,384.0,67.5,3.9,0,0),
(3272,'Ruins of Lordaeron',1804.15,149.174,70.399,4.65,0,0),
(3273,'Hall of Thanes',-95.62,-0.16,510.94,0,0,0),
(3274,'Excavation Site: Wetlands',-3698.41,-2355.64,165.531,5.167,0,0);
