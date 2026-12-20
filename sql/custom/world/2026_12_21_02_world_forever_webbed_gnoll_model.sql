SET NAMES utf8mb4;
-- Webbed Mudsnout Gnoll (261928, Hillsbrook Foothills at 62.2 69.2) is the turn-in NPC of the Craftsman's Writ "Free Action Potion" (94215).
-- The sniffed row had the placeholder display 123 (a pale untextured model) and no Russian name. Model of the ordinary Mudsnout Gnoll (2372),
-- name as its Russian one with "webbed". Safe to run again.
UPDATE `creature_template_model` SET `CreatureDisplayID`=10643 WHERE `CreatureID`=261928 AND `Idx`=0;
DELETE FROM `creature_template_locale` WHERE `entry`=261928 AND `locale`='ruRU';
INSERT INTO `creature_template_locale` (`entry`,`locale`,`Name`,`NameAlt`,`Title`,`TitleAlt`,`VerifiedBuild`)
VALUES (261928,'ruRU','Опутанный гнолл из стаи Грязного Рыла',NULL,NULL,NULL,0);
