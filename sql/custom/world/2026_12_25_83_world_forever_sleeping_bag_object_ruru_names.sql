-- Forever: русские названия трёх объектов цепочки на спальный мешок.
-- Заявка Хранителя #117 (игрок Isoqle, 25.12.2026). В forever_world.gameobject_template_locale нет строки ruRU
-- у объектов заданий 79974, 79975, 79976: 424007 Carved Figurine, 406918 Messenger Bag,
-- 424006 Hastily Rolled-Up Satchel. Названия взяты с Wowhead (ru), номера объектов те же.
-- Только добавление (INSERT IGNORE), чужие строки не меняет, повторный прогон ничего не меняет.
--
-- Откат:
-- DELETE FROM `gameobject_template_locale` WHERE `locale`='ruRU' AND `VerifiedBuild`=-117
--   AND `entry` IN (406918,424006,424007);

SET NAMES utf8mb4;

INSERT IGNORE INTO `gameobject_template_locale` (`entry`,`locale`,`name`,`castBarCaption`,`unk1`,`VerifiedBuild`) VALUES
(406918,'ruRU','Сумка посланника','','',-117),
(424006,'ruRU','Наскоро завернутая сумка','','',-117),
(424007,'ruRU','Вырезанная статуэтка','','',-117);
