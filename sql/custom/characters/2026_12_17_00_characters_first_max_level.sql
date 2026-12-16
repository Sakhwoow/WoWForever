-- Realm-first records: who reached the maximum level and when (written by Player::GiveLevel).
-- The site (launcher tab "First on the server") decides eligibility: bots, GM accounts and jumps (old_level < max - 1, e.g. boosts) are filtered there.
CREATE TABLE IF NOT EXISTS `character_first_max_level` (
  `guid` bigint unsigned NOT NULL,
  `account` int unsigned NOT NULL,
  `race` tinyint unsigned NOT NULL,
  `class` tinyint unsigned NOT NULL,
  `gender` tinyint unsigned NOT NULL DEFAULT 0,
  `old_level` tinyint unsigned NOT NULL COMMENT 'level before the one that reached max (59 = natural leveling)',
  `level` tinyint unsigned NOT NULL,
  `reached_at` bigint unsigned NOT NULL COMMENT 'unix time (server clock)',
  `played_total` int unsigned NOT NULL DEFAULT 0 COMMENT 'seconds played at that moment',
  PRIMARY KEY (`guid`),
  KEY `idx_reached_at` (`reached_at`),
  KEY `idx_account` (`account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
