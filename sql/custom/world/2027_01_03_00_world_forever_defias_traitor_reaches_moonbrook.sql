-- Forever #514 (Forever PvE): "The Defias Brotherhood" (155) is not credited when The Defias Traitor (467) reaches Moonbrook.
-- Cause: 2026_12_31_90_world_classic_script_import_dropped_steps.sql added a "Move Idle" step (action 89) at the start of
--   the node 94 action list (950001111). Node 94 is the last but one node of path 810004670; node 95 is the last one.
--   MoveIdle replaces the waypoint movement, so the traitor stops at node 94, never reaches node 95, SmartAI::WaypointReached
--   never sets the end of the path and SmartAI::EndPath never gives the escort quest credit (2026_11_13_30 depends on that).
--   Later the player walks away, the escort range check fails the escort and the quest is not credited.
-- Fix: take the idle step out again (the path end already stops him, and the escort start despawns him 5 s later)
--   and put the text step back to id 0 as it was after 2026_11_13_30. Other escorts with the same step were checked:
--   Keeshan 349, Taelan 1842 and Dorius 8284 end their escorts by their own actions, they are not touched.
-- Safe to run again.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 950001111 AND `source_type` = 9 AND `id` = 0 AND `action_type` = 89;
UPDATE `smart_scripts` SET `id` = 0 WHERE `entryorguid` = 950001111 AND `source_type` = 9 AND `id` = 1 AND `action_type` = 1
  AND NOT EXISTS (SELECT 1 FROM (SELECT `id` FROM `smart_scripts` WHERE `entryorguid` = 950001111 AND `source_type` = 9 AND `id` = 0) AS t);
