-- #344: in the Grund and Gozwin camp (Dun Morogh) the Russian client showed "[UNUSED] Gozwin Vilesprocket" and "Chao-Ju".
-- 2026_10_28_00 renamed only creature_template (2756, 6046); creature_template_locale ruRU kept the old retail rows.
-- Same gap for 150 and 14242 (2026_11_05_61 renamed only the English template name). Names: Wowhead Forever ru
-- (dataEnv=16): 6046 "Гозвин Полузубчик", 2756 "Грунд Дрокда", 14242 "Сулхаса" (Title already right).
-- 150 has no Russian name on Wowhead ("[UNUSED] Brother Milius" there too), so it is a transliteration in the style of "Брат ..." (check).
-- Each row changes only while it still has the old name. Safe to run again. VerifiedBuild -344 marks our rows.
-- Rollback (restores the previous names):
--   UPDATE `creature_template_locale` SET `Name`='[UNUSED] Gozwin Vilesprocket', `VerifiedBuild`=69587 WHERE `entry`=6046 AND `locale`='ruRU';
--   UPDATE `creature_template_locale` SET `Name`='Чао-Цзю', `VerifiedBuild`=69587 WHERE `entry`=2756 AND `locale`='ruRU';
--   UPDATE `creature_template_locale` SET `Name`='[UNUSED] Brother Milius', `VerifiedBuild`=69587 WHERE `entry`=150 AND `locale`='ruRU';
--   UPDATE `creature_template_locale` SET `Name`='[UNUSED] Sulhasa', `VerifiedBuild`=69587 WHERE `entry`=14242 AND `locale`='ruRU';
SET NAMES utf8mb4;
UPDATE `creature_template_locale` SET `Name`='Гозвин Полузубчик', `VerifiedBuild`=-344 WHERE `entry`=6046 AND `locale`='ruRU' AND `Name`='[UNUSED] Gozwin Vilesprocket';
UPDATE `creature_template_locale` SET `Name`='Грунд Дрокда', `VerifiedBuild`=-344 WHERE `entry`=2756 AND `locale`='ruRU' AND `Name`='Чао-Цзю';
UPDATE `creature_template_locale` SET `Name`='Брат Милиус', `VerifiedBuild`=-344 WHERE `entry`=150 AND `locale`='ruRU' AND `Name`='[UNUSED] Brother Milius';
UPDATE `creature_template_locale` SET `Name`='Сулхаса', `VerifiedBuild`=-344 WHERE `entry`=14242 AND `locale`='ruRU' AND `Name`='[UNUSED] Sulhasa';
