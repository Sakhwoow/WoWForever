SET NAMES utf8mb4;

-- Doubled dungeon bosses (board #208). 2026_12_17_52_world_forever_sniff_gaps.sql added a second spawn of a patrolling
-- creature, captured at another point of its own patrol. Removed (the original dungeon sniff spawn stays):
--   Hall of Thanes (3065): Faldrim Anvilmar 21500135 (stays 21400023), Plunder 21500136 (stays 21400024),
--                          Dark Iron Summoner 43000415 from 2026_12_18_01 (stays 21400101, its patrol runs through the point);
--   Ruins of Lordaeron (2999): Witherfang 21500133 (stays 21300000).
-- A spawn is removed only while the one that stays exists with the same entry and map. A second run changes nothing.

DELETE sg FROM `spawn_group` sg
  JOIN `creature` c ON c.`guid` = sg.`spawnId`
  JOIN `creature` o ON o.`id` = c.`id` AND o.`map` = c.`map`
    AND o.`guid` = CASE c.`guid` WHEN 21500133 THEN 21300000 WHEN 21500135 THEN 21400023 WHEN 21500136 THEN 21400024 WHEN 43000415 THEN 21400101 END
 WHERE sg.`spawnType` = 0
   AND (c.`guid`, c.`id`, c.`map`) IN ((21500133, 250483, 2999), (21500135, 261306, 3065), (21500136, 261311, 3065), (43000415, 263438, 3065));

DELETE a FROM `creature_addon` a
  JOIN `creature` c ON c.`guid` = a.`guid`
  JOIN `creature` o ON o.`id` = c.`id` AND o.`map` = c.`map`
    AND o.`guid` = CASE c.`guid` WHEN 21500133 THEN 21300000 WHEN 21500135 THEN 21400023 WHEN 21500136 THEN 21400024 WHEN 43000415 THEN 21400101 END
 WHERE (c.`guid`, c.`id`, c.`map`) IN ((21500133, 250483, 2999), (21500135, 261306, 3065), (21500136, 261311, 3065), (43000415, 263438, 3065));

DELETE c FROM `creature` c
  JOIN `creature` o ON o.`id` = c.`id` AND o.`map` = c.`map`
    AND o.`guid` = CASE c.`guid` WHEN 21500133 THEN 21300000 WHEN 21500135 THEN 21400023 WHEN 21500136 THEN 21400024 WHEN 43000415 THEN 21400101 END
 WHERE (c.`guid`, c.`id`, c.`map`) IN ((21500133, 250483, 2999), (21500135, 261306, 3065), (21500136, 261311, 3065), (43000415, 263438, 3065));
