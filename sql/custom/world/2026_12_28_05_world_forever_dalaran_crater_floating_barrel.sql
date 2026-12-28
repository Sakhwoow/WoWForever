-- Ticket 309, 28.12.2026. Dalaran Crater (Alterac Mountains 17.6 83.9, map 0): "Barrel of Melon Juice" 30019115 and "Food Crate" 30019130
-- share one point (-45.29, 279.22) at z 66.04, the old VMaNGOS 1.12 building height (VerifiedBuild=0), same as Kegan/Belamoore fixed in ticket 287.
-- Client ground there is about 58.5-60: nearest spawns re-grounded by ticket 287 from data/maps are Kegan 20017313 (6.7 yd, 59.88),
-- guard 20017303 (6.9 yd, 59.63), Belamoore 20017341 (7.6 yd, 58.55). So the barrel hangs ~7 yards in the air. Set z to 58.90.
-- Only position_z, only with the old z (ABS<0.05), so a re-run changes nothing.
-- Rollback: UPDATE gameobject SET position_z=66.04 WHERE guid IN (30019115,30019130);

UPDATE `gameobject` SET `position_z`=58.90 WHERE `guid`=30019115 AND `id`=3659 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(66.04))<0.05; -- Barrel of Melon Juice
UPDATE `gameobject` SET `position_z`=58.90 WHERE `guid`=30019130 AND `id`=3695 AND `map`=0 AND `VerifiedBuild`=0 AND ABS(`position_z`-(66.04))<0.05; -- Food Crate
