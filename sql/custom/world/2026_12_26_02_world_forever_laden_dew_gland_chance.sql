-- Quest 2605 "The Thirsty Goblin": Laden Dew Gland (8428) from Thistleshrub Dew Collector (5481).
-- A player killed 30+ without a drop at 10 % (VMaNGOS 1.12). Wowhead Classic npc=5481 shows 63 of 431 (14.6 %).
-- Rollback: UPDATE creature_loot_template SET Chance=10, Comment='VMaNGOS 1.12' WHERE Entry=5481 AND Item=8428;
UPDATE `creature_loot_template` SET `Chance`=14.6, `Comment`='Wowhead Classic 63/431' WHERE `Entry`=5481 AND `ItemType`=0 AND `Item`=8428;
