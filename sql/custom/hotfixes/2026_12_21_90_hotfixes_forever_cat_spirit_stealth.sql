-- Forever: квест 98342 «Великий дух кошки», игрок Still Alive (21.12.2026).
-- Благословение статуи (заклинание 1309054, MOD_STEALTH) снималось при открытии реликвии: у ауры стоял флаг прерывания Action (0x4),
-- а «Открывание» (6478, замок сундуков «открыть на коленях») не имеет признака NOT_AN_ACTION. Проверено на ГМ-друиде 21.12.
-- Переопределяем запись SpellInterrupts 246777 (заклинание 1309054): AuraInterruptFlags1 без Action, 1074445319 -> 1074445315.
-- Остальные флаги (урон, атака, лут, предмет, взаимодействие) остаются. Откат: AuraInterruptFlags1 = 1074445319 и тот же запуск.
SET NAMES utf8mb4;
DELETE FROM `spell_interrupts` WHERE `ID` = 246777;
INSERT INTO `spell_interrupts` (`ID`,`DifficultyID`,`InterruptFlags`,`AuraInterruptFlags1`,`AuraInterruptFlags2`,`ChannelInterruptFlags1`,`ChannelInterruptFlags2`,`SpellID`,`VerifiedBuild`) VALUES
(246777,0,0,1074445315,16,0,0,1309054,71427);
DELETE FROM `hotfix_data` WHERE `TableHash` = 1720692227 AND `RecordId` = 246777;
INSERT INTO `hotfix_data` (`Id`,`UniqueId`,`TableHash`,`RecordId`,`Status`,`VerifiedBuild`) VALUES
(98760107,987600107,1720692227,246777,1,71427);
