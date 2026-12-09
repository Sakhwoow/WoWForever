-- Accounts that bought the personal XP rate (shop action 13 "XpRate", or a GM: INSERT IGNORE INTO account_xp_rate_unlock (AccountID, Source) VALUES (id, 'gm')).
-- Valid for every realm, for good. Without a row the command ".xp rate" keeps x1 (scripts/World/xp_rate.cpp).
CREATE TABLE IF NOT EXISTS `account_xp_rate_unlock` (
  `AccountID` int unsigned NOT NULL,
  `Source` varchar(64) NOT NULL DEFAULT '' COMMENT 'shop product / gm',
  `Created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`AccountID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Accounts with the personal XP rate (.xp rate 0.5-5)';
