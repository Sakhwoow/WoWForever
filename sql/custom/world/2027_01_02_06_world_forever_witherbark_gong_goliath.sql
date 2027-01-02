SET NAMES utf8mb4;

-- #505: «Молот Сухокожих» (216483, заклинание 436278 «Удар в гонг») ничего не делал, а с «Голиафа из племени Сухокожих» (218032) не падала добыча.
-- Как это устроено на живом сервере (Wowhead SoD/Classic, комментарии к предмету и к голиафу): молот падает с троллей пещеры Сухокожих
-- в Арати, в глубине пещеры бьёшь в гонг, появляются голиаф 35 уровня и два помощника (герои Сухокожих 218029), с голиафа падает руна.
-- Заклинание 436278 только посылает событие 89640 самому игроку. Обработчика события у нас не было, условий места тоже.
-- Что сделано:
--  1. Добыча голиафа: LootID=218032 (файл 2026_11_30_42 пересоздал шаблон с LootID=0 и стёр добычу из 2026_11_20_81 и 2026_11_26_70).
--     Вернули 253711 «Наручи голиафа» 44.76 (Wowhead WoW Forever 47/105), 4306 «Шелковый материал» 27.14 и 3771 «Рулька дикой свиньи» 4.29
--     (те же числа, что стояли в 2026_11_26_70). Руны Focused Rage (213109) в данных Forever нет, её не добавляем.
--  2. Событие 89640: три призыва, голиаф в точке гонга и два героя по бокам, исчезают через 30 минут, если их не убили.
--     Тело после смерти остаётся (добычу можно взять): призыв TEMPSUMMON_TIMED_OR_DEAD_DESPAWN.
--  3. Условия на заклинание 436278 (conditions, тип 17): только рядом с меткой гонга (20 ярдов) и не раньше, чем добиты прежние голиаф и герои.
--     Метка: «Gong Bunny» 26937 (невидимый, не выбирается), guid 48165030.
--  4. Постоянные голиафы (12 точек) и герои (10 точек) в деревне Сухокожих убраны: на живом сервере их нет, они появляются только от гонга.
--     Пулы 48165000-48165006 удалены вместе с ними.
-- INFERRED: место гонга взято по двум телам живого захвата 29.11 (-2093.3,-3375.3,59.5 и -2091.8,-3374.5,59.3), самого гонга в наших данных нет;
-- положение помощников и радиус 20 ярдов выбраны нами, подтвердить в игре у гонга.
-- Откат: rows из /root/ops/misc/505_witherbark_backup_20270102.sql (mysql forever_world < файл) и
--   DELETE FROM event_scripts WHERE id=89640; DELETE FROM conditions WHERE SourceTypeOrReferenceId=17 AND SourceEntry=436278;
--   DELETE FROM creature WHERE guid=48165030; DELETE FROM creature_loot_template WHERE Entry=218032;
--   UPDATE creature_template_difficulty SET LootID=0 WHERE Entry=218032 AND DifficultyID=0;
-- Файл можно запускать повторно.

-- 1. Добыча голиафа
UPDATE `creature_template_difficulty` SET `LootID` = 218032 WHERE `Entry` = 218032 AND `DifficultyID` = 0 AND `LootID` = 0;
DELETE FROM `creature_loot_template` WHERE `Entry` = 218032 AND `Item` IN (253711, 4306, 3771);
INSERT INTO `creature_loot_template` (`Entry`,`ItemType`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(218032, 0, 253711, 44.76, 0, 1, 0, 1, 1, 'Wowhead WoW Forever 47/105'),
(218032, 0, 4306, 27.14, 0, 1, 0, 1, 1, 'Wowhead + Icy Veins 27.14%'),
(218032, 0, 3771, 4.29, 0, 1, 0, 1, 1, 'Wowhead + Icy Veins 4.29%');

-- 4. Постоянные голиафы и герои в деревне убраны (копия строк в /root/ops/misc/505_witherbark_backup_20270102.sql)
DELETE FROM `pool_members` WHERE `type` = 0 AND `spawnId` BETWEEN 48165000 AND 48165021;
DELETE FROM `pool_template` WHERE `entry` BETWEEN 48165000 AND 48165006;
DELETE FROM `creature` WHERE `guid` BETWEEN 48165000 AND 48165021 AND `id` IN (218029, 218032);

-- 3. Метка гонга
DELETE FROM `creature` WHERE `guid` = 48165030;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curHealthPct`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`unit_flags3`,`ScriptName`,`StringId`,`VerifiedBuild`) VALUES
(48165030, 26937, 0, 45, 317, '0', 0, 0, 0, -1, 0, 0, -2092.5, -3375.5, 59.4, 0, 300, 0, 0, 100, 0, NULL, NULL, NULL, NULL, '', NULL, 71139);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 436278;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`ConditionStringValue1`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17, 0, 436278, 0, 0, 29, 0, 26937, 20, 0, '', 0, 84, 0, '', 'Удар в гонг: только рядом с гонгом в пещере Сухокожих (метка 26937)'),
(17, 0, 436278, 0, 0, 29, 0, 218032, 100, 0, '', 1, 215, 0, '', 'Удар в гонг: не раньше, чем добит прежний голиаф'),
(17, 0, 436278, 0, 0, 29, 0, 218029, 100, 0, '', 1, 215, 0, '', 'Удар в гонг: не раньше, чем добиты прежние герои Сухокожих');

-- 2. Событие 89640 от «Удара в гонг»: источник игрок, призыв тремя строками
DELETE FROM `event_scripts` WHERE `id` = 89640;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`,`Comment`) VALUES
(89640, 0, 10, 218032, 1800000, 0, -2092.5, -3375.5, 59.4, 0, 'Удар в гонг Сухокожих: голиаф'),
(89640, 0, 10, 218029, 1800000, 0, -2089.5, -3377.5, 59.4, 0, 'Удар в гонг Сухокожих: герой справа'),
(89640, 0, 10, 218029, 1800000, 0, -2095.5, -3373.5, 59.4, 0, 'Удар в гонг Сухокожих: герой слева');
