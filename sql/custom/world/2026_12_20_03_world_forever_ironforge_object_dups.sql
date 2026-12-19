SET NAMES utf8mb4;

-- Стальгорн (город, карта 0, z > 480): объекты заспавнены дважды на одном месте, старым набором (VerifiedBuild = 0,
-- guid 9878xxxxxx, базовые данные) и новым (VerifiedBuild > 0, снято с клиента, guid 2150xxxx, 4300xxxx).
-- Затронуты жаровни (Dwarven Brazier), почтовые ящики (Mailbox), наковальни, горны, печки и др.
-- Удаляем старую копию, только если рядом (меньше 0.5 по X и Y, меньше 1.5 по Z) есть новая с тем же именем и типом шаблона
-- и ни одна из двух не привязана к игровому событию. Новые копии и событийные украшения не трогаем.
-- Список guid собирается во вложенной выборке (hash join), чтобы удаление шло быстро на таблице в 60 тысяч строк.

DELETE FROM `gameobject` WHERE `guid` IN (
  SELECT `guid` FROM (
    SELECT DISTINCT o.`guid` AS `guid` FROM `gameobject` o
    JOIN `gameobject` n ON n.`map` = o.`map` AND n.`guid` <> o.`guid` AND n.`VerifiedBuild` > 0
      AND ABS(n.`position_x` - o.`position_x`) < 0.5 AND ABS(n.`position_y` - o.`position_y`) < 0.5 AND ABS(n.`position_z` - o.`position_z`) < 1.5
    JOIN `gameobject_template` ot ON ot.`entry` = o.`id`
    JOIN `gameobject_template` nt ON nt.`entry` = n.`id` AND nt.`name` = ot.`name` AND nt.`type` = ot.`type`
    WHERE o.`VerifiedBuild` = 0 AND o.`map` = 0
      AND o.`position_x` BETWEEN -5200 AND -4600 AND o.`position_y` BETWEEN -1300 AND -700 AND o.`position_z` > 480
      AND NOT EXISTS (SELECT 1 FROM `game_event_gameobject` e WHERE e.`guid` IN (o.`guid`, n.`guid`))
  ) AS `dups`
);
