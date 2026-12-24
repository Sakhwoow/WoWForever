-- Keeper night 2026-12-25: values our earlier files set and the imports of 2026-12-17/18 overwrote or refilled (2026_12_18_01
-- sniff_full, 2026_12_18_03 fill_gaps refilled zeros and NULLs we had set on purpose). Every change is conditional on the value
-- the import left. Safe to run again.

SET NAMES utf8mb4;

-- 1. NPC flags (quest givers, vendors, the wardrobe click, trainer)
UPDATE `creature_template` SET `npcflag` = `npcflag` | 16777217 WHERE `entry` = 254128 AND (`npcflag` & 16777217) <> 16777217;
UPDATE `creature_template` SET `npcflag` = `npcflag` | 128 WHERE `entry` IN (254151, 256672) AND (`npcflag` & 128) = 0;
UPDATE `creature_template` SET `npcflag` = `npcflag` | 2 WHERE `entry` IN (257021, 269452) AND (`npcflag` & 2) = 0;
UPDATE `creature_template` SET `npcflag` = `npcflag` | 48 WHERE `entry` = 254081 AND (`npcflag` & 48) <> 48;
UPDATE `creature_template` SET `npcflag` = `npcflag` | 16 WHERE `entry` = 258930 AND (`npcflag` & 16) = 0;

-- 2. Factions (2026_10_27_97: Horde hand-in) and the "cannot be attacked by players" bit. 251904 and 257065 stay at 3578:
--    2026_11_11_62 and 2026_11_14_10 made them hostile again after 2026_10_26_24 (live), and no import changed them.
UPDATE `creature_template` SET `faction` = 3591 WHERE `entry` = 252085 AND `faction` = 3562;
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 0x200 WHERE `entry` IN (252481, 254151, 258239, 258135) AND (`unit_flags` & 0x200) = 0;

-- 3. Auras (cultists frozen, 2026_11_02_30; 1931, 2026_11_25_52)
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` IN (252764, 252767) AND `auras` = '445187';
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 1931 AND `auras` = '3287';

-- 4. Game objects: Dalaran mailboxes (2026_11_09_44), sewer grate lock (2026_11_08_00), Windstone (2026_11_01_10), Orgrimmar
--    signs (section 8 of 2026_11_10_60), Lady's Tear Moss (2026_12_07_60), Kobold Tracks (2026_11_19_98)
UPDATE `gameobject_template` SET `Data0` = 0 WHERE `type` = 19 AND `Data0` = 161772   AND `entry` IN (560880,560881,560883,560884,560885,560886,560887,560888,560901,561073,561074,561075,651604);
UPDATE `gameobject_template` SET `Data1` = 0 WHERE `entry` = 656283 AND `Data1` = 4468;
UPDATE `gameobject_template` SET `Data0` = 0 WHERE `entry` = 697118 AND `Data0` = 4566;
UPDATE `gameobject_template` SET `Data0` = 1 WHERE `type` = 5 AND `entry` IN (658883, 658884, 658886, 658896, 658897, 658898, 658899, 658900, 658901, 658902, 658903, 658904, 658905, 658906, 658907, 658908, 658909, 658910, 658916, 658941, 658943, 658944, 658945, 658947, 658967, 658979, 659006, 659092, 659097, 659099, 659153, 659155, 659157);
UPDATE `gameobject_template` SET `Data20` = 4097 WHERE `entry` = 619450 AND `Data20` = 4096;
UPDATE `gameobject_template` SET `Data5` = 1, `Data20` = 1 WHERE `entry` = 563442 AND `type` = 10 AND `Data5` = 0 AND `Data20` = 0;

-- 5. Prerequisites live does not ask for (2026_11_28_14, 2026_12_03_96, 2026_12_12_10)
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 95288 AND `PrevQuestID` = 94928;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 79192 AND `PrevQuestID` = 79008;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 464 AND `PrevQuestID` = 473;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 769 AND `PrevQuestID` = 768;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 1275 AND `PrevQuestID` = 3765;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 2873 AND `PrevQuestID` = 2872;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 4768 AND `PrevQuestID` = 4769;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 5082 AND `PrevQuestID` = 6603;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 5211 AND `PrevQuestID` = 5241;

-- 6. Library books reward no Comprehension Charm (2026_12_03_97)
UPDATE `quest_template` SET `RewardItem1`=0, `RewardAmount1`=0 WHERE `RewardItem1`=211779 AND `ID` IN (78124,78127,78142,78145,78146,78147,78148,78149,79091,79092,79093,79094,79095,79535,79947,79948,79949,79950,79951,79952,  81947,81949,81952,81953,81954,81955,81956,84395,84396,84397,84398,84399,84400,84401,84402);

-- 7. No follow-up quest offered (2026_12_12_18, 2026_10_20_01, 2026_10_21_04)
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 36 AND `RewardNextQuest` = 38;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 125 AND `RewardNextQuest` = 89;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 163 AND `RewardNextQuest` = 5;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 164 AND `RewardNextQuest` = 95;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 165 AND `RewardNextQuest` = 148;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 235 AND `RewardNextQuest` = 6383;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 315 AND `RewardNextQuest` = 413;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 742 AND `RewardNextQuest` = 6383;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 762 AND `RewardNextQuest` = 1139;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 994 AND `RewardNextQuest` = 990;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 995 AND `RewardNextQuest` = 990;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1056 AND `RewardNextQuest` = 1057;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1076 AND `RewardNextQuest` = 1077;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1097 AND `RewardNextQuest` = 353;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1206 AND `RewardNextQuest` = 1203;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1266 AND `RewardNextQuest` = 1324;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1383 AND `RewardNextQuest` = 1388;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1427 AND `RewardNextQuest` = 1428;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1465 AND `RewardNextQuest` = 1438;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1472 AND `RewardNextQuest` = 1476;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1507 AND `RewardNextQuest` = 1508;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1531 AND `RewardNextQuest` = 79360;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1532 AND `RewardNextQuest` = 79360;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1681 AND `RewardNextQuest` = 1682;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1715 AND `RewardNextQuest` = 1688;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 1716 AND `RewardNextQuest` = 1738;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 2260 AND `RewardNextQuest` = 2281;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 2298 AND `RewardNextQuest` = 2281;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 2926 AND `RewardNextQuest` = 2962;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 2927 AND `RewardNextQuest` = 2926;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 2970 AND `RewardNextQuest` = 2972;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 2972 AND `RewardNextQuest` = 3841;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 2996 AND `RewardNextQuest` = 1801;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 3001 AND `RewardNextQuest` = 1801;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 3701 AND `RewardNextQuest` = 4341;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 3842 AND `RewardNextQuest` = 3843;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 3908 AND `RewardNextQuest` = 3909;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 3941 AND `RewardNextQuest` = 3942;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4005 AND `RewardNextQuest` = 3961;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4129 AND `RewardNextQuest` = 4130;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4341 AND `RewardNextQuest` = 4342;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4485 AND `RewardNextQuest` = 1661;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4486 AND `RewardNextQuest` = 1661;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4581 AND `RewardNextQuest` = 1011;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4734 AND `RewardNextQuest` = 4735;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 4841 AND `RewardNextQuest` = 5064;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 5241 AND `RewardNextQuest` = 5211;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6382 AND `RewardNextQuest` = 6383;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6604 AND `RewardNextQuest` = 4861;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6606 AND `RewardNextQuest` = 969;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6608 AND `RewardNextQuest` = 6607;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6609 AND `RewardNextQuest` = 6607;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6611 AND `RewardNextQuest` = 6610;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6612 AND `RewardNextQuest` = 6610;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6623 AND `RewardNextQuest` = 6622;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 6625 AND `RewardNextQuest` = 6624;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 7507 AND `RewardNextQuest` = 7508;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 7581 AND `RewardNextQuest` = 7583;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 7582 AND `RewardNextQuest` = 7583;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 7621 AND `RewardNextQuest` = 7622;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 8114 AND `RewardNextQuest` = 8115;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 8121 AND `RewardNextQuest` = 8122;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 79235 AND `RewardNextQuest` = 79236;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 79236 AND `RewardNextQuest` = 79242;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 94842 AND `RewardNextQuest` = 94843;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 94877 AND `RewardNextQuest` = 95329;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 95156 AND `RewardNextQuest` = 95184;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 95293 AND `RewardNextQuest` = 95294;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 95943 AND `RewardNextQuest` = 96009;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 97182 AND `RewardNextQuest` = 97183;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 98219 AND `RewardNextQuest` = 536;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 98291 AND `RewardNextQuest` = 98297;
UPDATE `quest_template` SET `RewardNextQuest` = 0 WHERE `ID` = 98461 AND `RewardNextQuest` = 305;

-- 8. Kill credit, cursor icon, title and subtitle live does not have (sniff corrections 2026_10_20_01 to 2026_10_21_04, 2026_12_06_80)
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (570,604) AND `KillCredit1` = 44032;
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (2271,2272) AND `KillCredit1` = 2358;
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (3118) AND `KillCredit1` = 41007;
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (3272,3273) AND `KillCredit1` = 34614;
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (4005,4007) AND `KillCredit1` = 4006;
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (1935,1936) AND `KillCredit1` = 1934;
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (263394) AND `KillCredit1` = 263427;
UPDATE `creature_template` SET `KillCredit1` = 0 WHERE `entry` IN (252457) AND `KillCredit1` = 263426;
UPDATE `creature_template` SET `IconName` = NULL WHERE `entry` IN (68,1976,3296,5595,5624,1738,1742,1743,1744,1745,1746,2209,2210,5725) AND `IconName` = 'Directions';
UPDATE `creature_template` SET `IconName` = NULL WHERE `entry` = 7940 AND `IconName` = 'Buy';
UPDATE `creature_template` SET `IconName` = NULL WHERE `entry` = 11798 AND `IconName` = 'Taxi';
UPDATE `creature_template` SET `subname` = NULL WHERE (`entry` = 29512 AND `subname` = 'Mooncloth Tailoring Specialist') OR (`entry` = 29538 AND `subname` = 'Tools of the Trade');
UPDATE `creature_template_locale` SET `Title` = NULL WHERE `locale` = 'ruRU' AND `entry` IN (3628,3678,6466,6566,11145,12778,12788,29512,29538) AND `Title` IS NOT NULL;

-- 9. Russian completion line and area text where the English quest has none (sniff corrections 2026_10_21_00, 2026_10_21_04)
UPDATE `quest_template_locale` l JOIN `quest_template` q ON q.`ID` = l.`ID` SET l.`QuestCompletionLog` = ''
WHERE l.`locale` = 'ruRU' AND l.`ID` IN (354,356,362,365,368,369,371,375,380,381,398,426,427,451,480,516,821,822,862,868,873,878,896,962,1013,1062,1131,1195,1221,1491,3902,5725,5727,6543) AND IFNULL(q.`QuestCompletionLog`, '') = '' AND l.`QuestCompletionLog` <> '';
UPDATE `quest_template_locale` l JOIN `quest_template` q ON q.`ID` = l.`ID` SET l.`AreaDescription` = ''
WHERE l.`locale` = 'ruRU' AND l.`ID` IN (869) AND IFNULL(q.`AreaDescription`, '') = '' AND l.`AreaDescription` <> '';

-- 10. Craftsman's Writs: the writ is the quest's StartItem, the tier's Coin Pouch (sections 1 and 2 of 2026_11_29_50)
UPDATE `quest_template` q JOIN (     SELECT o.`QuestID`, MIN(o.`ObjectID`) AS `writ`     FROM `quest_objectives` o     WHERE o.`Type` = 1 AND o.`Order` = 0 AND o.`Amount` = 1 AND (o.`Flags` & 0x20) <> 0     GROUP BY o.`QuestID`     HAVING COUNT(*) = 1 ) w ON w.`QuestID` = q.`ID` SET q.`StartItem` = w.`writ` WHERE q.`StartItem` = 0   AND q.`LogTitle` LIKE 'Craftsman''s Writ:%'   AND (q.`Flags` & 0x8) = 0;
UPDATE `quest_template` q SET q.`RewardItem1` = CASE q.`RewardFactionOverride1` WHEN 7500 THEN 284584 WHEN 12500 THEN 284585 ELSE 284586 END,     q.`RewardAmount1` = 1 WHERE q.`LogTitle` LIKE 'Craftsman''s Writ:%'   AND q.`RewardFactionID1` IN (2586, 2587)   AND q.`RewardFactionOverride1` IN (7500, 12500, 20000)   AND q.`RewardItem1` = 0 AND q.`RewardItem2` = 0 AND q.`RewardItem3` = 0 AND q.`RewardItem4` = 0   AND q.`RewardChoiceItemID1` = 0;
