-- Forever: русское название «Почтовый ящик» для почтовых ящиков без перевода.
-- Заявка Хранителя #165 (игрок nemopank, 24.12.2026): в порту Штормграда ящик подписан «Mailbox».
-- В forever_world.gameobject_template_locale нет строки ruRU у семи шаблонов типа 19 (почтовый ящик),
-- у которых есть спавны: 696274 и 642744 (порт Штормграда), 602722 и 655669 (Хиджал, карта 1),
-- 659816, 659829, 659837 (карта 0). Остальные шаблоны ящиков с ruRU уже называются «Почтовый ящик».
-- Только добавление (INSERT IGNORE), чужие строки не меняет, повторный прогон ничего не меняет.
--
-- Откат:
-- DELETE FROM `gameobject_template_locale` WHERE `locale`='ruRU' AND `VerifiedBuild`=-165
--   AND `entry` IN (602722,642744,655669,659816,659829,659837,696274);

SET NAMES utf8mb4;

INSERT IGNORE INTO `gameobject_template_locale` (`entry`,`locale`,`name`,`castBarCaption`,`unk1`,`VerifiedBuild`) VALUES
(602722,'ruRU','Почтовый ящик',NULL,NULL,-165),
(642744,'ruRU','Почтовый ящик',NULL,NULL,-165),
(655669,'ruRU','Почтовый ящик',NULL,NULL,-165),
(659816,'ruRU','Почтовый ящик',NULL,NULL,-165),
(659829,'ruRU','Почтовый ящик',NULL,NULL,-165),
(659837,'ruRU','Почтовый ящик',NULL,NULL,-165),
(696274,'ruRU','Почтовый ящик',NULL,NULL,-165);
