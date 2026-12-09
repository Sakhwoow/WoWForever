-- Hidden Enemies (5727), Forever: finishing the talk with Neeru Fireblade (3216) did not count the quest objective.
-- The VMaNGOS gossip script 66 (smart_scripts 950000298, run from creature 3216 gossip 3704/4) used SMART_ACTION_COMPLETE_QUEST (152),
-- which only completes quests flagged COMPLETION_EVENT, COMPLETION_AREA_TRIGGER or TRACKING_EVENT. 5727 has Flags 0 and a plain
-- creature objective (quest_objectives.ObjectID 3216, Amount 1), so the talk ended with the objective still open.
-- Now the script gives kill credit for creature 3216 to the player who made the choice (SMART_ACTION_CALL_KILLEDMONSTER, 33,
-- target 7 = invoker). Checked live on 9 Dec 2026, both players on the quest got the objective by repeating the talk.
-- Only quest 5727 was affected among the VMaNGOS gossip scripts on Forever (12721 is a different expansion's quest). Safe to run again.
UPDATE `smart_scripts` SET `action_type` = 33, `action_param1` = 3216, `action_param2` = 0, `action_param3` = 0,
    `comment` = 'VMaNGOS gossip_scripts 66 (kill credit Neeru 3216 for quest 5727, was COMPLETE_QUEST)'
WHERE `entryorguid` = 950000298 AND `source_type` = 9 AND `id` = 0 AND `action_type` IN (152, 33);
