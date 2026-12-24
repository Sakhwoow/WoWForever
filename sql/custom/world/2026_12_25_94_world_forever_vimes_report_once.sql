-- Квест 1288 "Донесение Ваймса" (Vimes's Report): сдавался бесконечно, каждый раз давал опыт
-- (285 до 43 уровня, на 60 уровне 1 серебряная 80 медных). Доска Хранителя #212, nemopank 25.12.2026.
-- Причина: SpecialFlags = 1 (повторяемое). Убираем только этот бит, задание остаётся, сдаётся один раз.
-- Откат: UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` | 1 WHERE `ID` = 1288;
SET NAMES utf8mb4;
UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` & ~1 WHERE `ID` = 1288 AND (`SpecialFlags` & 1) = 1;
