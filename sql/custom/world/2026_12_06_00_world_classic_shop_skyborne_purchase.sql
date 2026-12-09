-- HC-only test product: one bonus unlocks both Skyborne races for account characters on realm 73.
-- Change the test price and enablement before any public release.
INSERT IGNORE INTO `shop_group`
  (`ID`, `Name`, `IconFileDataID`, `Ordering`, `Enabled`, `Realms`)
VALUES
  (90, 'Расы', 136243, 90, 1, '73');

INSERT IGNORE INTO `shop_product`
  (`ID`, `GroupID`, `Name`, `Description`, `IconFileDataID`, `Price`, `NormalPrice`, `Ordering`, `Enabled`, `Realms`)
VALUES
  (9001, 90, 'Небеснорождённые', 'Открывает обе расы небеснорождённых для всех персонажей аккаунта на HC. Тестовая цена — 1 бонус.', 136243, 1, 0, 1, 1, '73');

INSERT IGNORE INTO `shop_product_action` (`ProductID`, `Index`, `Action`, `Param1`, `Param2`) VALUES
  (9001, 0, 11, 95, 0),
  (9001, 1, 11, 96, 0);
