SET NAMES utf8mb4;
-- Quest "Taming the Beast" (Приручение зверя) 6088, tauren hunter, Swoop (Перепелятник, 2970) in Mulgore (#390).
-- The Taming Rod (spell 19692) is a 20 second channel and the quest is only credited when the dummy aura on the beast runs out
-- (spell_quest_taming_the_beast, AURA_REMOVE_BY_EXPIRE). Swoop (smart_scripts 2970 id 0, range 0..5, repeat 15..21 s) casts Swoop 5708
-- (MOD_STUN 2 s) on its victim: the stun calls Unit::CastStop and the channel breaks, so the quest could not be finished
-- (the first cast comes at once in melee, the next one always falls inside the next 20 s).
-- Fix: the Swoop script is skipped while the beast carries the rod aura (19692, effect 1). Other behaviour is unchanged.
-- Rollback: DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 2970 AND `SourceId` = 0; then reload conditions (or restart).
-- Safe to run again.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 2970 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,2970,0,0,1,1,19692,1,0,1,0,0,'','Swoop does not cast Swoop (stun) while it carries the Taming Rod aura (quest Taming the Beast 6088)');
