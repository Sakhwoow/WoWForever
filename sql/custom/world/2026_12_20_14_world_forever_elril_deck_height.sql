SET NAMES utf8mb4;

-- Elril Everlight (274931), Booty Bay: 12.12 height 16.86 was 5.7 yards under the deck, the NPC stood in the water (owner check 20.12).
-- Live probe 20.12: .go xyz -14470 497.9 25 lands on z 22.57 (top deck, same level as Oglethorpe 22.8 and Dudd 22.72).
UPDATE `creature` SET `position_z`=22.57 WHERE `guid`=27493100 AND `id`=274931;
