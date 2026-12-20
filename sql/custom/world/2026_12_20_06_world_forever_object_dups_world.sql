SET NAMES utf8mb4;

-- Дубли объектов по всему миру (продолжение 2026_12_20_03, там только Стальгорн): старый набор (VerifiedBuild = 0, guid 9878xxxxxx,
-- 3000xxxx, базовые данные) и новый (VerifiedBuild > 0, снято с клиента) стоят на одном месте. Скан на копии базы показал 386 старых
-- копий, 131 из них в Стальгорне (уже убраны файлом 03), остальные: стулья и скамейки в Штормграде и в Метро (карта 369),
-- костры и жаровни, вывески и ящик почты, кузница, книги Зала исследователей, статуя в Штормграде.
-- Удаляем старую копию, только если рядом (меньше 0.5 по X и Y, меньше 1.5 по Z) есть новая с тем же именем и типом шаблона,
-- ни одна из двух не привязана к игровому событию и у шаблона старой копии нет записей выдачи и сдачи квестов
-- (три вывески Метро, Doodad_DwarfSign_Alchemist01, Doodad_GnomeSign_Engineer01, Doodad_DwarfSign_Fireworks01, выдают квест, их не трогаем).
-- Новые копии не трогаем.

DELETE FROM `gameobject` WHERE `guid` IN (
  SELECT `guid` FROM (
    SELECT DISTINCT o.`guid` AS `guid` FROM `gameobject` o
    JOIN `gameobject` n ON n.`map` = o.`map` AND n.`guid` <> o.`guid` AND n.`VerifiedBuild` > 0
      AND ABS(n.`position_x` - o.`position_x`) < 0.5 AND ABS(n.`position_y` - o.`position_y`) < 0.5 AND ABS(n.`position_z` - o.`position_z`) < 1.5
    JOIN `gameobject_template` ot ON ot.`entry` = o.`id`
    JOIN `gameobject_template` nt ON nt.`entry` = n.`id` AND nt.`name` = ot.`name` AND nt.`type` = ot.`type`
    WHERE o.`VerifiedBuild` = 0
      AND NOT EXISTS (SELECT 1 FROM `game_event_gameobject` e WHERE e.`guid` IN (o.`guid`, n.`guid`))
      AND NOT EXISTS (SELECT 1 FROM `gameobject_queststarter` qs WHERE qs.`id` = o.`id`)
      AND NOT EXISTS (SELECT 1 FROM `gameobject_questender` qe WHERE qe.`id` = o.`id`)
  ) AS `dups`
);
