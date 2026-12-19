SET NAMES utf8mb4;

-- 1) Циклические «крошки» (breadcrumb): квест B помечен как крошка для T (BreadcrumbForQuestId = T), а у T PrevQuestID = B.
--    Ядро разрешает крошку только если T доступен, а T требует выполненный B: оба квеста недоступны никому
--    (в DBErrors.log: «Quest T should not be unlocked by breadcrumb quest B»). Убираем PrevQuestID у T, как у остальных
--    целей крошек (у 117 из 140 целей PrevQuestID = 0). Пары: 1680/1681, 1820/1821, 1825/1838, 2205/2206, 2241/2242,
--    2519/2518, 4542/4841, 9035/9062, 10788/9529, 11481/29682, 11573/11504, 96408/96392, 96638/96101, 98240/98245.
UPDATE `quest_template_addon` t
JOIN `quest_template_addon` b ON b.`ID` = t.`PrevQuestID` AND ABS(b.`BreadcrumbForQuestId`) = t.`ID`
SET t.`PrevQuestID` = 0
WHERE t.`PrevQuestID` > 0;

-- 2) «The Criminal Element» (92517, Констебль Аонда): PrevQuestID = 92514 «Welcome to Shen'dar Village» (версия для Орды),
--    у Альянса та же задача 93461. Оба квеста имеют NextQuestID = 92517, ядро само проверяет «выполнен любой из предыдущих»
--    (Player::SatisfyQuestDependentPreviousQuests), а PrevQuestID жёстко требовал только 92514. Убираем его.
UPDATE `quest_template_addon` a
JOIN `quest_template_addon` x ON x.`ID` = 93461 AND x.`NextQuestID` = 92517
SET a.`PrevQuestID` = 0
WHERE a.`ID` = 92517 AND a.`PrevQuestID` = 92514;

-- 3) «The Adventurer» для ночных эльфов (96630) и орков (96652): нет NPC, выдающего квест. Как у остальных рас, квест даёт
--    тот же NPC, у которого сдаётся предыдущий (921 Tenaron Stormgrip 3514, 794 Zureetha Fargaze 3145).
INSERT IGNORE INTO `creature_queststarter` (`id`, `quest`, `VerifiedBuild`) VALUES
(3514, 96630, 0),
(3145, 96652, 0);
