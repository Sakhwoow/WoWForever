-- Предметы с обычным стаком 30-100, которые 02.12.2026 подняты до 500 вместе с 20-ками, получают свой стак обратно
-- (расширение стаков только для предметов со стаком 20 и меньше, владелец 30.12.2026).
UPDATE `item_sparse` SET `Stackable` = 30 WHERE `ID` IN (20558, 20559, 20560, 216619, 274895) AND `Stackable` = 500;
UPDATE `item_sparse` SET `Stackable` = 40 WHERE `ID` IN (18224, 19807, 22726) AND `Stackable` = 500;
UPDATE `item_sparse` SET `Stackable` = 50 WHERE `ID` IN (12586, 15420, 21229, 255663, 274030) AND `Stackable` = 500;
UPDATE `item_sparse` SET `Stackable` = 99 WHERE `ID` IN (216637, 235786, 287961) AND `Stackable` = 500;
UPDATE `item_sparse` SET `Stackable` = 100 WHERE `ID` IN (3673, 19307, 20557, 21177, 21436, 21438, 22260, 22484, 254432, 276117, 276124, 276126) AND `Stackable` = 500;
