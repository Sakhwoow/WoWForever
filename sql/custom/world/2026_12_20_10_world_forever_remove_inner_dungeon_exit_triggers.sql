SET NAMES utf8mb4;

-- Dungeons threw players out in the middle of the run (reports 19-20.12: Wailing Caverns after Naralex and 24 s after "lead on" at the
-- start (owner test 20.12), Deadmines, Shadowfang Keep before Fenrus). Cause: 2026_12_17_50_world_forever_external_dump_gaps added six
-- "exit" rows to `areatrigger_teleport` for triggers of the client's AreaTrigger.db2 that sit INSIDE the dungeons (3766 Wailing Caverns
-- (-108.6,160.9,-79.8) r9, 3746 Deadmines (-30,-375,59) r6, 255 Shadowfang Keep (-223,2102,97) r5, 1105 Gnomeregan (-377,44,-156) r15,
-- 1828 Blackrock Depths (497,13,-70) r10, 822 Uldaman (-234,319,-48) r20). They are not the exits: the real exits are the hotfix triggers
-- 226 (-172,139,-67), 119 (-14,-393,65), 194 (-231,2105,80), 322, 1472, 882 (rows with the same target in `areatrigger_teleport`,
-- untouched). Walking past an inner trigger (the Wailing Caverns one lies on the way to the first pack, trigger 3766 also carries the
-- Darkmoon chest script) teleported the player out. The six rows did not exist before 17.12, so deleting them restores the earlier
-- behaviour. Safe to run again.
DELETE FROM `areatrigger_teleport` WHERE (`ID`, `PortLocID`) IN ((255,1100194),(822,1100882),(1105,1100322),(1828,1101472),(3746,1100119),(3766,1100226));
