SET NAMES utf8mb4;

-- #475: «Неизбывные мучения» (97291), Жгуч-трава 673933 в Подгороде: из травы выпадало 50 %, число взято из двух открытий в снифе
-- («1 of 2 openings»), при единственном спавне с респауном 120 с игрок кликал и получал пустой лист. Квестовые травы-соседки
-- (Мракоцвет 694855, Куча хлама 694785) отдают квестовый предмет всегда (100 %, сверено с Wowhead 141/141 и 191/191). Ставим 100 %.
-- Откат: UPDATE gameobject_loot_template SET Chance = 50 WHERE Entry = 673933 AND Item = 281300; (файл на сервере /root/ops/misc/475_blisterweed_loot_backup_20270102.sql)
UPDATE `gameobject_loot_template` SET `Chance` = 100 WHERE `Entry` = 673933 AND `Item` = 281300 AND `Chance` <> 100;
