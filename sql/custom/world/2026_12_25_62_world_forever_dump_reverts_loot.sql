-- Keeper night 2026-12-25: loot rows our earlier files removed (seen not to drop on live) and 2026_12_17_50 added back from the
-- third-party dump. Every key below was checked: the row did not exist before that import. Rows the 2026-12-18 sniffs added are
-- not touched. Safe to run again.

SET NAMES utf8mb4;

-- 1. The unlabeled Waylaid Crate drops nowhere on live (2026_12_03_67); all these rows came from the dump.
DELETE FROM `creature_loot_template` WHERE `ItemType` = 0 AND `Item` = 248549;

-- 2. Zephras Isle drops replaced by Wowhead rates (2026_12_13_71), dungeon boss blue groups (2026_12_02_60), world-drop bags
--    (2026_12_04_65), sniff corrections (2026_10_21_00, 2026_10_21_04)
DELETE FROM `creature_loot_template` WHERE (`Entry`, `ItemType`, `Item`) IN (
  (199,0,4496),(515,0,1468),(643,0,273293),(644,0,273289),(645,0,273298),(646,0,284715),
  (1666,1,30098),(1763,0,273297),(3098,0,5763),(3670,0,273089),(3671,0,273088),(3674,0,273137),
  (4420,0,274161),(4422,0,274160),(4887,0,273839),(6229,0,274068),(6243,0,273840),(250927,0,1418),
  (251115,0,805),(251245,0,2318),(251245,0,2553),(251284,0,2318),(251284,0,2553),(251284,0,2934),
  (251284,0,4409),(251291,0,2553),(251291,0,2934),(251661,0,2553),(251707,0,2318),(251918,0,4409),
  (251918,0,8181),(251966,0,1431),(251966,0,3190),(252068,0,2553),(252664,0,3292),(252665,0,2075),
  (252665,0,14110),(252762,0,856),(252802,0,2553),(252820,0,2553),(253195,0,4409),(253282,0,2553),
  (253282,0,2934),(253282,0,4674),(253283,0,1416),(253511,0,2553),(254588,0,8181),(254589,0,2318),
  (254596,0,4409),(254596,0,5069),(255534,0,2553),(256092,0,856),(256092,0,2553),(257521,0,2553),
  (257532,0,4409),(270201,0,3290),(270201,0,4686),(276415,0,4674),(276416,0,3285));
DELETE FROM `reference_loot_template` WHERE (`Entry`, `ItemType`, `Item`) IN (
  (30496,0,805),(30496,0,828),(30496,0,4496),(30496,0,5571),(30496,0,5572),(30497,0,805),
  (30497,0,828),(30497,0,4496),(30497,0,5571),(30497,0,5572));
DELETE FROM `skinning_loot_template` WHERE `Entry` = 118 AND `ItemType` = 0 AND `Item` = 2318 AND ABS(`Chance` - 39.9457) < 0.005;
-- Old Moneybag in the Bundle of Scrolls and in 213565 (2026_12_03_98, 2026_11_30_91)
DELETE FROM `item_loot_template` WHERE (`Entry`, `ItemType`, `Item`) IN ((277651,0,4957),(213565,0,4957));
