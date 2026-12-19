-- Launcher chat bridge, stage 1 (game -> launcher): messages typed by real players in the world-wide general channel (id 1).
-- Written by Channel::Say when Forever.ChatBridge.Enabled = 1; read and deleted by the launcher chat service.
CREATE TABLE IF NOT EXISTS `chat_bridge_out` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `sent_at` bigint unsigned NOT NULL COMMENT 'unix time (server clock)',
  `guid` bigint unsigned NOT NULL,
  `account` int unsigned NOT NULL,
  `name` varchar(24) NOT NULL,
  `race` tinyint unsigned NOT NULL,
  `class` tinyint unsigned NOT NULL,
  `team` tinyint unsigned NOT NULL COMMENT '0 = Alliance, 1 = Horde',
  `level` tinyint unsigned NOT NULL,
  `message` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sent_at` (`sent_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
