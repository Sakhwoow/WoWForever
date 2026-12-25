-- #225 Confront Lorthuna (92646/93835): Ayessa, Elaadrin and their Windshapers / High Order mages attack each other.
-- Cause: 2026_10_05_03_world_forever_zephras_story set them to the Peacekeepers faction 3583 (Windshapers 3599 and the
-- High Order 3600 are enemies in FactionTemplate), but 2026_10_20_00_world_forever_actual_sniff_01_creature_template
-- re-inserted these creatures with 3599/3600. In combat Ayessa (253849) does not open her gossip, so the scene never starts.
-- Re-apply 3583 after the sniff files. Safe to run again.
-- Rollback (values before this file):
--   UPDATE `creature_template` SET `faction` = 3599 WHERE `entry` IN (253813, 253849, 254296, 256618);
--   UPDATE `creature_template` SET `faction` = 3600 WHERE `entry` IN (253812, 253847, 254294, 256619);
UPDATE `creature_template` SET `faction` = 3583 WHERE `entry` IN (253812, 253813, 254294, 254296, 253847, 253849, 256618, 256619);
