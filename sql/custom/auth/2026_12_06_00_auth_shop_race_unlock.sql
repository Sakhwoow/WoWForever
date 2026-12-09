-- Forever HC shop: account-wide race unlocks, scoped to a realm.
-- Race 95 = High Order Skyborne; race 96 = Windshaper Skyborne.
CREATE TABLE IF NOT EXISTS `account_race_unlock` (
  `AccountID` int unsigned NOT NULL,
  `RealmID` int unsigned NOT NULL,
  `RaceID` tinyint unsigned NOT NULL,
  `ProductID` int unsigned NOT NULL,
  `SourcePurchaseID` bigint unsigned NOT NULL,
  `GrantedAt` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`AccountID`, `RealmID`, `RaceID`),
  KEY `idx_source_purchase` (`SourcePurchaseID`),
  KEY `idx_realm_race` (`RealmID`, `RaceID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Account race entitlements purchased in the in-game shop';
