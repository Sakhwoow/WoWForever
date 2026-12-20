SET NAMES utf8mb4;
-- Teleport: Moonglade (18960) was taught by nobody: no trainer_spell row, no quest reward. The druid quest "Moonglade" (5921, 5922,
-- Skyborne 94913 and 94914) tells the player to use it, so 204 of 208 druids above level 10 with Bear Form could not finish the chain
-- (chat report of the Skyborne druid players, 2026-12-21). Every druid trainer (every trainer that teaches Mark of the Wild 1126)
-- now teaches it from level 10. The price 3 silver is the one of the other level 10 druid spells (the original price is not known).
-- Safe to run again (the primary key is TrainerId + SpellId).
INSERT IGNORE INTO `trainer_spell` (`TrainerId`,`SpellId`,`MoneyCost`,`ReqSkillLine`,`ReqSkillRank`,`ReqLevel`,`VerifiedBuild`)
SELECT DISTINCT `TrainerId`,18960,300,0,0,10,0 FROM `trainer_spell` WHERE `SpellId`=1126;
