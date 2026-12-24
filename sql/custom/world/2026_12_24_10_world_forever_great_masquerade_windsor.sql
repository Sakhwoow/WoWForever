SET NAMES utf8mb4;
-- The Great Masquerade (6403), keeper board #106 (24.12.2026): on PvE two players with Stormwind Rendezvous (6402) handed in could
-- not get the quest from Reginald Windsor. Two data faults around the scripted event (classic_stormwind_rendezvous.cpp):
--
-- 1) Reginald Windsor (12580) and his horse Mercutio (12581) stand in Stormwind as permanent spawns. They came with the sniff packs
--    of 17-18.12 (2026_12_17_52_world_forever_sniff_gaps.sql, 2026_12_18_01_world_forever_sniff_full.sql, guids 21500015-21500017):
--    the capture caught another player's event, Windsor riding in at the gate and Windsor on the walk near General Jonathan (that one
--    even as random movement over 155 yards). Windsor exists only as Squire Rowe's summon (VMaNGOS, the script): a permanent Windsor
--    has no player and no Rowe, his script unsummons him every 5 minutes (idle timer) and he comes back 5 minutes later, he offers
--    the quest away from the event and starts the walk from the wrong place, and a player who meets him never asks Rowe at all.
--    The guids are checked with the entry, since the 215000xx range was used before by other spawns.
--
-- 2) At the keep's gate the script switches Windsor to the talk flag only ("I am ready, as are my forces"), but 12580 has no gossip
--    menu, and Player::CanSeeGossipOn drops the talk flag for a creature without one (same fault as 2026_11_12_22 for Squire Rowe
--    and others). The player could not tell Windsor to go on, the event stood until the 10-minute idle timer and the quest never
--    completed. Menu 91012580 (Forever numbering, 91000000 + entry) with npc_text 5633 (broadcast text 8255), the text the script
--    already shows. The script still builds the options.
--
-- Rollback: re-run the 12580/12581 rows of 2026_12_18_01_world_forever_sniff_full.sql (creature and creature_addon, guids
-- 21500015-21500017) and DELETE the menu rows below. Safe to run again.

DELETE ca FROM `creature_addon` ca JOIN `creature` c ON c.`guid` = ca.`guid`
WHERE c.`guid` IN (21500015,21500016,21500017) AND c.`id` IN (12580,12581);
DELETE FROM `creature` WHERE `guid` IN (21500015,21500016,21500017) AND `id` IN (12580,12581);

DELETE FROM `gossip_menu` WHERE `MenuID` = 91012580;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES
(91012580,5633,0);

DELETE FROM `creature_template_gossip` WHERE `CreatureID` = 12580;
INSERT INTO `creature_template_gossip` (`CreatureID`,`MenuID`,`VerifiedBuild`) VALUES
(12580,91012580,0);
