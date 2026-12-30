SET NAMES utf8mb4;
-- Hunter Tame Beast (Приручение зверя, 1515) on Swoops (Перепелятник) in Mulgore (#410, follow-up of #390).
-- In Forever 1515 is a 20 second channel with a periodic aura on the beast (effect 1, PERIODIC_TRIGGER_SPELL,
-- classic_spell_hun_tame_beast_channel); the beast is tamed only when that aura runs out.
-- Wiry Swoop 2969, Swoop 2970 and Taloned Swoop 2971 (smart_scripts id 0, range 0..5, repeat 15..21 s) cast Swoop 5708
-- (MOD_STUN 2 s) on their victim: the stun stops the channel, so these beasts could not be tamed at all.
-- #390 (2026_12_30_02) skips the cast only under the quest rod aura 19692. Here one more row per beast skips it under 1515.
-- Rows with ElseGroup 0 are joined by AND: with NegativeCondition 1 the cast is skipped while either aura is on the beast.
-- Other behaviour is unchanged, the stun comes back at most 5 s after the aura is gone.
-- Rollback: DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` IN (2969,2970,2971) AND `SourceId` = 0 AND `ConditionTypeOrReference` = 1 AND `ConditionValue1` = 1515; then reload conditions (or restart).
-- Safe to run again; the #390 row (ConditionValue1 19692) is not touched.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` IN (2969,2970,2971) AND `SourceId` = 0 AND `ConditionTypeOrReference` = 1 AND `ConditionValue1` = 1515;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,2969,0,0,1,1,1515,1,0,1,0,0,'','Wiry Swoop does not cast Swoop (stun) while being tamed (Tame Beast 1515)'),
(22,1,2970,0,0,1,1,1515,1,0,1,0,0,'','Swoop does not cast Swoop (stun) while being tamed (Tame Beast 1515)'),
(22,1,2971,0,0,1,1,1515,1,0,1,0,0,'','Taloned Swoop does not cast Swoop (stun) while being tamed (Tame Beast 1515)');
