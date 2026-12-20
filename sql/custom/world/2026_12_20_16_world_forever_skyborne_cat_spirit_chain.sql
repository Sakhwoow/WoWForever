SET NAMES utf8mb4;

-- Druid cat form chain for Skyborne (player report Hiromi 20.12.2026). "The Windborne Great Cat Spirit" 98341 (Dendrite Starblaze, both
-- Skyborne factions) had PrevQuestID = 98340 "The Great Cat Spirit", the HORDE version (Tauren / Skyborne Horde). The Alliance version of the
-- same quest is 98393 (Mathrengyl Bearwalker, Darnassus), in the same ExclusiveGroup 98340, so an Alliance Skyborne druid could never take
-- 98341 and the rest of the chain (98404, 98738). The hard PrevQuestID is dropped and both versions point to 98341 with NextQuestID, so the
-- core accepts ANY of them (Player::SatisfyQuestDependentPreviousQuests), same as the other fixes of 2026_12_20_04 and _05.
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 98341 AND `PrevQuestID` = 98340;
UPDATE `quest_template_addon` SET `NextQuestID` = 98341 WHERE `ID` IN (98340, 98393) AND `NextQuestID` = 0;
