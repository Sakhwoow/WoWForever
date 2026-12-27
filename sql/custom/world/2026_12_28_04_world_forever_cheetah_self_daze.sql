-- #305: Aspect of the Cheetah 5118 / Aspect of the Pack 13159 dazed a hunter next to an Elemental Convergence (616992): its trap
-- 616510 (playerCast) makes the player cast Elemental Convergence 1271953 on themselves every 5 sec, and that self hit counted as a
-- strike. Script classic_spell_hun_travel_aspect_daze (classic_spell_scripts.cpp) skips procs caused by the hunter's own spells.
-- Rollback: before this file there were no spell_script_names rows for 5118 and 13159; delete the two rows below.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (5118, 13159) AND `ScriptName` = 'classic_spell_hun_travel_aspect_daze';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(5118, 'classic_spell_hun_travel_aspect_daze'),
(13159, 'classic_spell_hun_travel_aspect_daze');
