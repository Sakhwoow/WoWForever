SET NAMES utf8mb4;
-- The Barrow Deeps (raid 3052): the invisible way out threw players out of the raid a few dozen yards from where they
-- arrive (Forever PvE report, 25 Dec 2026). The exit sphere 48181903 from 2026_12_10_90 was a guess ("INFERRED spot") at
-- 1154.93 723.11 685.5. Live combat logs put raid trash right there (2026_12_13_85: Spectral Wildkin at 1157.6 728.1,
-- Forlorn Sentinel at 1121.2 726.7), so it is raid floor. Server log 25 Dec: the raid leader stood at 1152 720 684 at
-- 06:22:06 and was outside (4869 -3356, map 1) by 06:22:24; the same at 06:05.
-- The real way out is not known (no sniff from inside, no portal object). Until it is, there is no walk-out exit: players
-- leave with a hearthstone, a summon or by leaving the group. The template and action rows stay.
-- Safe to run again.
--
-- Undo (the old spot):
-- INSERT INTO `areatrigger` (`SpawnId`,`AreaTriggerCreatePropertiesId`,`IsCustom`,`MapId`,`SpawnDifficulties`,`PosX`,`PosY`,`PosZ`,`Orientation`,`PhaseUseFlags`,`PhaseId`,`PhaseGroup`,`ScriptName`,`Comment`,`VerifiedBuild`) VALUES
-- (48181903,48181903,1,3052,'243,256',1154.93,723.11,685.5,0,1,0,0,'','The Barrow Deeps (raid) - exit (INFERRED spot)',0);

DELETE FROM `areatrigger` WHERE `SpawnId` = 48181903 AND `IsCustom` = 1 AND `MapId` = 3052;
