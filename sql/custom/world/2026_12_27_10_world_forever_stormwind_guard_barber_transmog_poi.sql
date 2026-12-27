SET NAMES utf8mb4;
-- Forever, доска #279: у стражников Штормграда (меню 435: 68, 1976, 29712, 267007) три пункта из снифа
-- "Учитель профессии" (дубль), "Парикмахерская" и "Трансмогрификатор" ничего не делали: ни метки, ни подменю.
-- 1) Парикмахерская получает точку 2202 (парикмахер Штормграда, рядом стоит Jelinek Sharpshear).
-- 2) Трансмогрификатор получает новую точку 900201 у Fyrenz Vishonar (creature 270581, -8975.73 889.549 106).
-- 3) Лишний пункт-дубль "Учитель профессии" (OptionID 13, 96904) без действия убран: рабочий пункт 12 ведёт в меню 421.
-- Идемпотентно. Откат: см. docs/forever-guard-poi-279-2026-12-27.md.
DELETE FROM `points_of_interest` WHERE `ID` = 900201;
INSERT INTO `points_of_interest` (`ID`,`PositionX`,`PositionY`,`PositionZ`,`Icon`,`Flags`,`Importance`,`Name`,`WMOGroupID`,`VerifiedBuild`) VALUES
(900201, -8975.73, 889.549, 106, 7, 99, 0, 'Stormwind Transmogrifier', 0, 0);
DELETE FROM `points_of_interest_locale` WHERE `ID` = 900201 AND `locale` = 'ruRU';
INSERT INTO `points_of_interest_locale` (`ID`,`locale`,`Name`,`VerifiedBuild`) VALUES
(900201, 'ruRU', 'Штормград: трансмогрификатор', 0);
UPDATE `gossip_menu_option` SET `ActionPoiID` = 2202 WHERE `MenuID` = 435 AND `OptionID` = 14 AND `GossipOptionID` = 141988 AND `ActionPoiID` = 0;
UPDATE `gossip_menu_option` SET `ActionPoiID` = 900201 WHERE `MenuID` = 435 AND `OptionID` = 15 AND `GossipOptionID` = 141989 AND `ActionPoiID` = 0;
DELETE l FROM `gossip_menu_option_locale` l JOIN `gossip_menu_option` o ON o.`MenuID` = l.`MenuID` AND o.`OptionID` = l.`OptionID`
  WHERE l.`MenuID` = 435 AND l.`OptionID` = 13 AND o.`GossipOptionID` = 96904 AND o.`ActionMenuID` = 0 AND o.`ActionPoiID` = 0;
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 435 AND `OptionID` = 13 AND `GossipOptionID` = 96904 AND `ActionMenuID` = 0 AND `ActionPoiID` = 0;
