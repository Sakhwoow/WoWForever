SET NAMES utf8mb4;

-- Captain Aransas (218229), Booty Bay: she stood in open water at (-14424.6, 466, 3.95), the floor under her is the seabed (z -17.7, owner check 20.12).
-- Wowhead Classic lists her at map 27.4, 76.6 / 27.6, 76.4 (Stranglethorn Vale), world about (-14427.4, 472.4) and (-14418.9, 459.6).
-- Live probes 20.12 (.go xyz from z 12, then .gps): floor 9.43 at (-14427.4, 472.4) and 9.50 at (-14418.9, 459.6), a pier. Moved to the first point.
UPDATE `creature` SET `position_x`=-14427.4, `position_y`=472.4, `position_z`=9.43 WHERE `guid`=47610005 AND `id`=218229;
