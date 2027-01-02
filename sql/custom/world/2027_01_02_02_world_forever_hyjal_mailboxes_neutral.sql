-- Forever #478: the two mailboxes on the Summit of Eternity in Mount Hyjal (map 1, 5204.7 -3326.2 and 5151.5 -3381.7)
-- cannot be opened by Horde players. Both templates (602722, 655669) carried faction template 55 in
-- gameobject_template_addon (restore SQL 2026_11_05_99). FactionTemplate 55 = Alliance group (FactionGroup 2, EnemyGroup 4 = Horde),
-- so the client treats the box as a hostile object for Horde. Hyjal is a neutral hub and has no Horde mailbox at all.
-- The server does not check the object's faction on opening (Player::GetGameObjectIfCanInteractWith: distance and type only).
-- Now faction 0 as on the 228 neutral mailboxes (and the other 378 mailbox templates with no addon row). The Alliance-town
-- mailboxes (Stormwind port, Ironforge, Theramore) keep 55 / 12 on purpose.
-- Rollback: UPDATE `gameobject_template_addon` SET `faction` = 55 WHERE `entry` IN (602722, 655669);
-- Safe to run again (absolute value). Needs a world restart (object templates are read at start); no rebuild.

SET NAMES utf8mb4;

UPDATE `gameobject_template_addon` SET `faction` = 0 WHERE `entry` IN (602722, 655669);
