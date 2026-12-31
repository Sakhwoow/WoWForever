-- Forever #433: a ghost could not enter a classic dungeon or Molten Core on the corpse run (since 0.1.45 a release inside an
-- instance sends the ghost to the outdoor graveyard). The entrance triggers come from 2026_09_28_02_hotfixes_classic_areatriggers.sql
-- with AreaTriggerActionSetID 0, and Player::IsInAreaTrigger ignores a trigger for a ghost unless its action set has
-- AllowWhileGhost (0x8), as retail portals do. One new action set 60433 with Flags 8 (sent to the client as a hotfix) for the
-- 33 instance entrances: Blackrock Spire 1468, Blackrock Depths 1466, Molten Core 2886 (inside Blackrock Depths), Deadmines,
-- Stockade, Shadowfang Keep, Wailing Caverns, Razorfen Kraul and Downs, Blackfathom Deeps, Uldaman, Gnomeregan, Sunken Temple,
-- Scarlet Monastery, Zul'Farrak, Stratholme, Ragefire Chasm, Scholomance, Maraudon, Dire Maul. Exits are left as they are.
-- Rollback: UPDATE area_trigger SET AreaTriggerActionSetID=0 WHERE AreaTriggerActionSetID=60433; delete action set 60433 and hotfix_data 98760433.
SET NAMES utf8mb4;

DELETE FROM `area_trigger_action_set` WHERE `ID`=60433;
INSERT INTO `area_trigger_action_set` (`ID`,`Flags`,`VerifiedBuild`) VALUES (60433,8,0);

DELETE FROM `hotfix_data` WHERE `Id`=98760433 OR (`TableHash`=1548466975 AND `RecordId`=60433);
INSERT INTO `hotfix_data` (`Id`,`UniqueId`,`TableHash`,`RecordId`,`Status`,`VerifiedBuild`) VALUES (98760433,433000001,1548466975,60433,1,0);

UPDATE `area_trigger` SET `AreaTriggerActionSetID`=60433 WHERE `VerifiedBuild`=0 AND `AreaTriggerActionSetID` IN (0,60433) AND `ID` IN (45,78,101,145,228,244,257,286,324,442,446,523,610,612,614,902,924,1466,1468,2214,2216,2217,2230,2567,2886,3133,3134,3183,3184,3185,3186,3187,3189);
