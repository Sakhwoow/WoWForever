-- #409 Forever: «Бурлящая расщелина» (177524) снова даёт воздух под водой.
-- Обновление по снифам 2026_10_20_01 перевело 177524 в тип 8 (фокус заклинаний) и обнулило Data2.
-- У типа 8 поле Data2 это linkedTrap: ядро само ставит связанную ловушку в точке объекта.
-- Ловушка 176744 «Bubbly Fissure» (тип 6, радиус 8, заклинание 17775 «Пузыри воздуха», serverOnly).
-- Откат: UPDATE gameobject_template SET Data2 = 0 WHERE entry = 177524;
SET NAMES utf8mb4;
UPDATE `gameobject_template` SET `Data2` = 176744 WHERE `entry` = 177524 AND `type` = 8;
