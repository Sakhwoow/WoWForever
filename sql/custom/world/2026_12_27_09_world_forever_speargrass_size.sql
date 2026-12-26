SET NAMES utf8mb4;
-- #264, quest 97242: the Speargrass bush (gameobject 661092) sparkles but the cursor does not catch it; of 7 characters
-- on the quest 6 had gathered Cattail and only 1 Speargrass. Server data and code treat both the same, positions match the
-- sniff. The grass model is a clump of thin blades, so the bush is made bigger to be easier to hit with the mouse.
-- A guess, not tested in game; differs from live. Safe to run again. Undo: size = 1.
UPDATE `gameobject_template` SET `size` = 1.6 WHERE `entry` = 661092;
