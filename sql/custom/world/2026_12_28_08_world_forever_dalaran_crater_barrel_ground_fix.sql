-- Ticket 309 (follow-up to 2026_12_28_05), 28.12.2026. Client ground (data/maps/0000_32_31.map, triangle interpolation as in the core)
-- at the barrel point (-45.29, 279.22) is 58.06, not 58.90 (that was estimated from neighbouring creatures): 0.84 yd of air under the barrel.
-- Nearest vmap model FILE0003125A has bounds x -51.9..-47.5, y 277.3..281.1, z 53.9..60.0, i.e. 2.2 yd west of the barrel, not under it.
-- Set z to 58.10 for both objects. Accepts the old 1.12 height (66.04) and the value of file _05 (58.90), so the order of runs does not matter;
-- a re-run changes nothing.
-- Rollback: UPDATE gameobject SET position_z=66.04 WHERE guid IN (30019115,30019130);

UPDATE `gameobject` SET `position_z`=58.10 WHERE `guid`=30019115 AND `id`=3659 AND `map`=0 AND `VerifiedBuild`=0 AND (ABS(`position_z`-(66.04))<0.05 OR ABS(`position_z`-(58.90))<0.05); -- Barrel of Melon Juice
UPDATE `gameobject` SET `position_z`=58.10 WHERE `guid`=30019130 AND `id`=3695 AND `map`=0 AND `VerifiedBuild`=0 AND (ABS(`position_z`-(66.04))<0.05 OR ABS(`position_z`-(58.90))<0.05); -- Food Crate
