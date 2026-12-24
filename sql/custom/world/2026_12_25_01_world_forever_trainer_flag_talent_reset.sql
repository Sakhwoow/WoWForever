SET NAMES utf8mb4;

-- Talent reset does nothing (no money taken, talents stay) at 15 class trainers: WorldSession::HandleConfirmRespecWipeOpcode looks the NPC up with
-- UNIT_NPC_FLAG_TRAINER (16) and silently drops the request when it is missing. Their menus open training and the unlearn option without the flag,
-- so everything else works and the fault shows only on the final confirmation (Sumrak1988, forum 941, 23.12.2026, Eldrun Stormbreaker 258098 in
-- Ironforge, npcflag 3). Add the trainer flags (16 + 32) to every spawned class trainer that offers the unlearn option and lacks flag 16:
-- shaman 251374 252382 254082 258098, hunter 251376 251507, mage 251379 252373 254086, rogue 251389 252379 254087, warrior 251964 252377 254088.
-- Takes effect after the world restarts. Safe to run again.
UPDATE `creature_template` SET `npcflag` = `npcflag` | 48
WHERE `entry` IN (251374,251376,251379,251389,251507,251964,252373,252377,252379,252382,254082,254086,254087,254088,258098)
  AND `trainer_class` > 0 AND (`npcflag` & 16) = 0;
