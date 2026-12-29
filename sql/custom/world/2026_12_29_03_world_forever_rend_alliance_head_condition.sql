SET NAMES utf8mb4;
-- Заявка #358: Ренд Чёрная Рука (10429) при каждом убийстве роняет «Голову Ренда Чёрной Руки» 227911,
-- которая начинает задание 84377 (сдача Мэтиасу Шоу в Штормграде). Предмет не помечен фракцией, и Орда видит его рядом
-- со своей головой 12630 (задание 4974). Условие добычи: предмет получает только команда Альянса (ConditionType 6, значение 469),
-- как у прочих предметов Альянса в creature_loot_template. Только добавление строки, перезапуск не нужен (reload conditions).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 1 AND `SourceGroup` = 10429 AND `SourceEntry` = 227911 AND `ConditionTypeOrReference` = 6;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `ConditionStringValue1`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`)
VALUES (1, 10429, 227911, 0, 0, 6, 0, 469, 0, 0, '', 0, 0, 0, '', 'Warchief Rend Blackhand: Head of Rend Blackhand (starts 84377) only for Alliance team, #358');
