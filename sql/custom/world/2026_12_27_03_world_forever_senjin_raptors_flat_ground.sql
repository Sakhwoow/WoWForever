SET NAMES utf8mb4;

-- Заявка #100946 (тема форума 946, продолжение #249): в Сен'Джине у Зьольнира Emerald Riding Raptor (267291, спавн 21200603)
-- и Violet Riding Raptor (267298, спавн 21200605) стоят на склоне 19° у скального обрыва (склон 40-70° юго-западнее):
-- по карте высот (maps 0001_33_41) у Emerald хвост выше головы на 0,9 ярда, у Violet бок врезан на 0,3-0,6 ярда, т.е. «под наклоном и в скале».
-- Остальные ящеры ряда (Swift Orange/Blue/Olive, Turquoise) стоят на склоне 8-10° с перекосом до 0,25 ярда, их не трогаем.
-- Переносим два ящера на ровную площадку севернее (склон 2-4°, перекос по телу ящера до 0,1 ярда, высота земли 20,3):
-- в vmaps рядом нет моделей, у спавнов рядом нет NPC и объектов. Ксар'Ти сдвинута файлом 2026_12_27_02, двойные ящеры убраны файлом 2026_12_27_01.
-- Условие по старым координатам (с допуском: поля float) делает файл повторяемым.
-- Откат:
--   UPDATE `creature` SET `position_x` = -860.384, `position_y` = -4881.26, `position_z` = 22.0908, `orientation` = 1.27409 WHERE `guid` = 21200603;
--   UPDATE `creature` SET `position_x` = -862.769, `position_y` = -4878.34, `position_z` = 20.6925, `orientation` = 0.506145 WHERE `guid` = 21200605;
-- (и убрать этот файл из ядра, иначе при старте перенос повторится).
UPDATE `creature`
SET `position_x` = -855.5, `position_y` = -4873.5, `position_z` = 20.35, `orientation` = 4.71
WHERE `guid` = 21200603 AND `id` = 267291 AND `map` = 1
  AND ABS(`position_x` + 860.384) < 0.01 AND ABS(`position_y` + 4881.26) < 0.01;

UPDATE `creature`
SET `position_x` = -857.5, `position_y` = -4870.5, `position_z` = 20.35, `orientation` = 5.2
WHERE `guid` = 21200605 AND `id` = 267298 AND `map` = 1
  AND ABS(`position_x` + 862.769) < 0.01 AND ABS(`position_y` + 4878.34) < 0.01;
