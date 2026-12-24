-- Forever: проход на гору Хиджал из Зимних Ключей (доска #205, 25.12.2026).
-- Ворота Doodad_HyjalGate01 (177307, guid 30049094, карта 1, 4571.6 -3924.9 943.4) пришли из VMaNGOS вместе с
-- классическим миром, где гора Хиджал закрыта. В Forever Хиджал это зона 55-60 (карта Зимних Ключей 50.8 / 83.7,
-- выход из ущелья Темного Шепота), по описаниям живого сервера стены и ворот там нет, вместо них туннель.
-- Дверь стоит закрытой (state 1) и перекрывает пеший проход.
-- Убираем только этот спавн, шаблон объекта не трогаем. Повторный запуск ничего не меняет.
-- Откат:
--   INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,
--   `terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,
--   `spawntimesecs`,`animprogress`,`state`,`ScriptName`,`StringId`,`VerifiedBuild`) VALUES
--   (30049094,177307,1,0,0,'0',0,0,0,-1,4571.62,-3924.89,943.37,0.506217,0.012336,-0.000323,0.250435,0.968055,900,100,1,'',NULL,0);

SET NAMES utf8mb4;

DELETE FROM `gameobject` WHERE `guid` = 30049094 AND `id` = 177307 AND `map` = 1;
