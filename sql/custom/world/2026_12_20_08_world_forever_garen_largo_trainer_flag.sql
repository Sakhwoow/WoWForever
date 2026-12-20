SET NAMES utf8mb4;

-- Garen Largo (260093), Paladin Trainer in Undercity: npcflag = 3 (gossip + quest giver), no trainer flags.
-- Classic 1.60 opens the trainer window only through a gossip option, and Player::PrepareGossipMenu adds the automatic
-- "Train me." option only for creatures with UNIT_NPC_FLAG_TRAINER (16); his gossip menu 42463 has no trainer option, so a paladin
-- sees no way to train. Peer paladin trainers have npcflag 51 (gossip + quest giver + trainer + class trainer).
-- Checked 20.12.2026: he is the only spawned creature with trainer data, no trainer flag and no trainer gossip option.
UPDATE `creature_template` SET `npcflag` = `npcflag` | 48 WHERE `entry` = 260093 AND (`npcflag` & 48) <> 48;
