-- Whispers to the Keeper of Azeroth (ChatBridge). Separate tables: a world or a chat service without this feature never sees them.
CREATE TABLE IF NOT EXISTS `chat_whisper_out` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `kind` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '0 whisper to the Keeper, 1 his answer was not delivered',
  `guid` bigint unsigned NOT NULL DEFAULT 0,
  `name` varchar(48) NOT NULL,
  `level` tinyint unsigned NOT NULL DEFAULT 0,
  `team` tinyint unsigned NOT NULL DEFAULT 0,
  `message` varchar(512) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `chat_whisper_in` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `target` varchar(48) NOT NULL COMMENT 'character name',
  `message` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `reserved_name` (`name`) VALUES ('Хранитель'), ('Джарвис'), ('Овчарка');
