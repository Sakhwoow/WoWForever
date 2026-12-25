-- Строка общего канала с несколькими ссылками длиннее 255 знаков, игра принимает до 511 байт (25.12.2026).
ALTER TABLE `chat_bridge_out` MODIFY `message` varchar(511) NOT NULL;
