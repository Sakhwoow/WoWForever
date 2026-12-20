SET NAMES utf8mb4;

-- Дубли существ: старая копия (VerifiedBuild = 0, базовые данные) и новая (VerifiedBuild > 0, снято с клиента) стоят на одном месте
-- под одним именем. Скан копии базы (20.12.2026) дал 14 пар: ездовые животные-украшения у конюшен (Штормград, Стальгорн, Громовой Утёс,
-- Оргриммар и др.), продавец Ajay Green (у старой копии 9 товаров, у новой 24) и Деляна в Стальгорне (её старую копию убирает файл 02).
-- Удаляем старую копию из списка пар только если она всё ещё на месте, новая копия существует рядом (меньше 0.5 по X и Y, меньше 1.5
-- по Z) под тем же именем шаблона и ни одна из двух не привязана к игровому событию. Новые копии не трогаем. Строки creature_addon
-- удаляемых существ убираются вместе с ними. Явный список guid вместо общего поиска нужен для скорости: таблица creature 92 тысячи строк.

DELETE a FROM `creature_addon` a
JOIN (
    SELECT 20081390 AS `old_guid`, 21500043 AS `new_guid` UNION ALL
    SELECT 20081392 AS `old_guid`, 21500042 AS `new_guid` UNION ALL
    SELECT 20081394 AS `old_guid`, 21500044 AS `new_guid` UNION ALL
    SELECT 20095125 AS `old_guid`, 21500066 AS `new_guid` UNION ALL
    SELECT 987700012 AS `old_guid`, 21200328 AS `new_guid` UNION ALL
    SELECT 987700004 AS `old_guid`, 46110001 AS `new_guid` UNION ALL
    SELECT 987700005 AS `old_guid`, 46110003 AS `new_guid` UNION ALL
    SELECT 987700009 AS `old_guid`, 46110004 AS `new_guid` UNION ALL
    SELECT 987700154 AS `old_guid`, 48166038 AS `new_guid` UNION ALL
    SELECT 987700153 AS `old_guid`, 48166039 AS `new_guid` UNION ALL
    SELECT 987700011 AS `old_guid`, 48176009 AS `new_guid` UNION ALL
    SELECT 987700010 AS `old_guid`, 48176010 AS `new_guid` UNION ALL
    SELECT 987700002 AS `old_guid`, 46110002 AS `new_guid`
) AS p ON p.`old_guid` = a.`guid`
JOIN `creature` o ON o.`guid` = p.`old_guid` AND o.`VerifiedBuild` = 0
JOIN `creature` n ON n.`guid` = p.`new_guid` AND n.`VerifiedBuild` > 0 AND n.`map` = o.`map`
  AND ABS(n.`position_x` - o.`position_x`) < 0.5 AND ABS(n.`position_y` - o.`position_y`) < 0.5 AND ABS(n.`position_z` - o.`position_z`) < 1.5
JOIN `creature_template` ot ON ot.`entry` = o.`id`
JOIN `creature_template` nt ON nt.`entry` = n.`id` AND nt.`name` = ot.`name`
WHERE NOT EXISTS (SELECT 1 FROM `game_event_creature` e WHERE e.`guid` IN (o.`guid`, n.`guid`));

DELETE o FROM `creature` o
JOIN (
    SELECT 20081390 AS `old_guid`, 21500043 AS `new_guid` UNION ALL
    SELECT 20081392 AS `old_guid`, 21500042 AS `new_guid` UNION ALL
    SELECT 20081394 AS `old_guid`, 21500044 AS `new_guid` UNION ALL
    SELECT 20095125 AS `old_guid`, 21500066 AS `new_guid` UNION ALL
    SELECT 987700012 AS `old_guid`, 21200328 AS `new_guid` UNION ALL
    SELECT 987700004 AS `old_guid`, 46110001 AS `new_guid` UNION ALL
    SELECT 987700005 AS `old_guid`, 46110003 AS `new_guid` UNION ALL
    SELECT 987700009 AS `old_guid`, 46110004 AS `new_guid` UNION ALL
    SELECT 987700154 AS `old_guid`, 48166038 AS `new_guid` UNION ALL
    SELECT 987700153 AS `old_guid`, 48166039 AS `new_guid` UNION ALL
    SELECT 987700011 AS `old_guid`, 48176009 AS `new_guid` UNION ALL
    SELECT 987700010 AS `old_guid`, 48176010 AS `new_guid` UNION ALL
    SELECT 987700002 AS `old_guid`, 46110002 AS `new_guid`
) AS p ON p.`old_guid` = o.`guid`
JOIN `creature` n ON n.`guid` = p.`new_guid` AND n.`VerifiedBuild` > 0 AND n.`map` = o.`map`
  AND ABS(n.`position_x` - o.`position_x`) < 0.5 AND ABS(n.`position_y` - o.`position_y`) < 0.5 AND ABS(n.`position_z` - o.`position_z`) < 1.5
JOIN `creature_template` ot ON ot.`entry` = o.`id`
JOIN `creature_template` nt ON nt.`entry` = n.`id` AND nt.`name` = ot.`name`
WHERE o.`VerifiedBuild` = 0
  AND NOT EXISTS (SELECT 1 FROM `game_event_creature` e WHERE e.`guid` IN (o.`guid`, n.`guid`));
