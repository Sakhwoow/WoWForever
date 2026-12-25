-- Chat bridge: where a line of the launcher chat came from and whether a GM wrote it (the game draws "[1. Общий][Форум] GM Name:").
-- Filled by the launcher chat service, read by ChatBridge::Update. The world applies this file itself at start, do not run it by hand.
ALTER TABLE `chat_bridge_in`
  ADD COLUMN `src` varchar(8) NOT NULL DEFAULT '' COMMENT 'forum: written in the forum chat',
  ADD COLUMN `gm` tinyint unsigned NOT NULL DEFAULT 0 COMMENT 'the sender is a GM';
