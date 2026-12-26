-- Quest 90902 "Rediscovering the Light" (board #227): the quest credited only Holy Light rank 1 (635), but the server casts the highest
-- known rank for any lower-rank action bar button (WorldSession::HandleCastSpellOpcode -> Player::ResolveSupersededRank, Classic 1.60),
-- so a paladin who knows rank 2+ (level 4+, or Human/Dwarf with rank 2 from the start) can never cast 635 and the Injured Deathguard
-- never counted. Now every Holy Light rank (635, 639, 647, 1026, 1042, 3472, 10328, 10329, 25292) does the same as rank 1:
-- ids 11-18 repeat event 4 (credit to the healer, then link 5 -> line, full health, stand up, despawn, phase 2).
-- Events 4-10 are unchanged. Safe to run again.
SET NAMES utf8mb4;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 259377 AND `source_type` = 0 AND `id` BETWEEN 11 AND 18;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
  `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
  `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
  `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(259377, 0, 11, 5, 8, 1, 100, 0, 639, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 2 hit (phase 1) - Quest credit to the healer'),
(259377, 0, 12, 5, 8, 1, 100, 0, 647, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 3 hit (phase 1) - Quest credit to the healer'),
(259377, 0, 13, 5, 8, 1, 100, 0, 1026, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 4 hit (phase 1) - Quest credit to the healer'),
(259377, 0, 14, 5, 8, 1, 100, 0, 1042, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 5 hit (phase 1) - Quest credit to the healer'),
(259377, 0, 15, 5, 8, 1, 100, 0, 3472, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 6 hit (phase 1) - Quest credit to the healer'),
(259377, 0, 16, 5, 8, 1, 100, 0, 10328, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 7 hit (phase 1) - Quest credit to the healer'),
(259377, 0, 17, 5, 8, 1, 100, 0, 10329, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 8 hit (phase 1) - Quest credit to the healer'),
(259377, 0, 18, 5, 8, 1, 100, 0, 25292, 0, 0, 0, 0, 33, 259377, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Injured Deathguard - On Holy Light rank 9 hit (phase 1) - Quest credit to the healer');
