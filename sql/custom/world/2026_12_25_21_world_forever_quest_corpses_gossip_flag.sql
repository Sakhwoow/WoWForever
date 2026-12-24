SET NAMES utf8mb4;

-- Quest givers of a gossip option that nobody can talk to (keeper board #21, Erza Vector, 23.12.2026): the official sniff of 12.18
-- (2026_12_18_01_world_forever_sniff_full.sql) wrote npcflag 0 over two corpses, so the client offers no interaction at all.
--   259013 Resaan Nimbuswalker: menu 42472 "Retrieve the heirloom." gives item 266434 for 94897 The Fate of a Loved One
--          (30 characters had the quest taken, none could finish it)
--   258130 Jorel Windsinger: menu 41923 gives the credit of 94489 The Wounds of Betrayal
-- Both options carry conditions on the quest, so the gossip flag shows only to a player who has something to say to them
-- (Player::CanSeeGossipOn). Safe to run again. Undo: npcflag = 0 for the two entries.
UPDATE `creature_template` SET `npcflag` = `npcflag` | 1 WHERE `entry` IN (258130, 259013) AND (`npcflag` & 1) = 0;
