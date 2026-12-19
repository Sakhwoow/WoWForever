-- Launcher chat bridge, stage 2 (launcher -> game): messages written in the launcher chat.
-- Inserted by the launcher chat service, read and deleted by ChatBridge::Update once a second (Forever.ChatBridge.Enabled = 1).
CREATE TABLE IF NOT EXISTS `chat_bridge_in` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sender` varchar(48) NOT NULL COMMENT 'launcher nickname',
  `message` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
