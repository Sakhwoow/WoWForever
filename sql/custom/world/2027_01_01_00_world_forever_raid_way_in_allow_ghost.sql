-- #443 Forever: a ghost can walk into the raid ways in of Hyjal Summit (48181904) and The Barrow Deeps (48181900, 48181905).
-- Since 0.1.45 a release inside a raid no longer revives at the graveyard (Player::RepopAtGraveyard): the ghost appears at the
-- outdoor graveyard (Hyjal Summit: Crater 1742, no spirit healer there) and has to run back and enter the raid, where it comes
-- back to life on arrival (HandleMoveWorldportAck). The ways in are server-side triggers, and AreaTrigger::SearchUnits skips a
-- ghost unless the template has ActionSetFlags AllowWhileGhost (0x8, AreaTriggerActionSetFlag): with 0 the ghost stood in the
-- portal and nothing happened (Server.log PvE 31.12 21:52, Pa, no "[raids] way in" line while the ghost was at the portal).
-- Safe to run again. Revert:
--   UPDATE `areatrigger_template` SET `ActionSetFlags` = `ActionSetFlags` & ~8 WHERE `Id` IN (48181900, 48181904, 48181905) AND `IsCustom` = 1;
SET NAMES utf8mb4;

UPDATE `areatrigger_template` SET `ActionSetFlags` = `ActionSetFlags` | 8 WHERE `Id` IN (48181900, 48181904, 48181905) AND `IsCustom` = 1;
