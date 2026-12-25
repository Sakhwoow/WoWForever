SET NAMES utf8mb4;
-- Доска #212 (nemopank): Барнил Каменный Кубок (716, меню 5483) бесплатно выдавал главы I-IV любому, кто не сдал 338, и сбор
-- страниц обходился. Главы 2756-2759 это награды заданий 339-342, а пункты «я потерял главу» возвращают уже полученную.
-- Из условий VMaNGOS перенесли только «338 не сдан». Добавлено: своё задание главы сдано и главы нет ни в сумках, ни в банке.
-- Можно запускать повторно.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 5483 AND `SourceEntry` IN (0, 1, 2, 3) AND `ElseGroup` = 0
    AND (`ConditionTypeOrReference` = 2 OR (`ConditionTypeOrReference` = 8 AND `ConditionValue1` IN (339, 340, 341, 342)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 5483, 0, 0, 0, 8, 0, 339, 0, 0, 0, 0, 0, '', 'Barnil Stonepot - misplaced Chapter I only if quest 339 is rewarded'),
(15, 5483, 0, 0, 0, 2, 0, 2756, 1, 1, 1, 0, 0, '', 'Barnil Stonepot - misplaced Chapter I only if it is not in bags or bank'),
(15, 5483, 1, 0, 0, 8, 0, 340, 0, 0, 0, 0, 0, '', 'Barnil Stonepot - misplaced Chapter II only if quest 340 is rewarded'),
(15, 5483, 1, 0, 0, 2, 0, 2757, 1, 1, 1, 0, 0, '', 'Barnil Stonepot - misplaced Chapter II only if it is not in bags or bank'),
(15, 5483, 2, 0, 0, 8, 0, 341, 0, 0, 0, 0, 0, '', 'Barnil Stonepot - misplaced Chapter III only if quest 341 is rewarded'),
(15, 5483, 2, 0, 0, 2, 0, 2758, 1, 1, 1, 0, 0, '', 'Barnil Stonepot - misplaced Chapter III only if it is not in bags or bank'),
(15, 5483, 3, 0, 0, 8, 0, 342, 0, 0, 0, 0, 0, '', 'Barnil Stonepot - misplaced Chapter IV only if quest 342 is rewarded'),
(15, 5483, 3, 0, 0, 2, 0, 2759, 1, 1, 1, 0, 0, '', 'Barnil Stonepot - misplaced Chapter IV only if it is not in bags or bank');
