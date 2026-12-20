SET NAMES utf8mb4;

-- Dudd Fizzlescroll (260873), Booty Bay: 12.12 height 20.51 was 2.2 yards under the deck (the NPC was hidden below the planks, not clickable).
-- Live check 20.12: .go xyz -14412.4 411.9 24 lands on z 22.72 (same deck level as Oglethorpe 22.8).
UPDATE `creature` SET `position_z`=22.72 WHERE `guid`=26087300 AND `id`=260873;
