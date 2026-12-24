-- Forever, заявка #108. Декоративный портал у входа в Огненную пропасть (trigger 2230).
-- Из 28 порталов файла 2026_10_13_40 снифы 18.12 заняли guid 21500001-21500099; 27 вернулись под guid
-- 987800408-987800434 (2026_12_17_50), Огненной пропасти среди них не было.
-- Портал только украшение, вход работает через areatrigger_teleport 2230.
DELETE FROM `gameobject` WHERE `guid`=987800500;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`VerifiedBuild`) VALUES
(987800500,1100001,1,0,0,'0',0,0,0,-1,1818.4,-4427.26,-10.4478,0.0,0.0,0.0,0.0,1.0,120,255,1,'',0);
