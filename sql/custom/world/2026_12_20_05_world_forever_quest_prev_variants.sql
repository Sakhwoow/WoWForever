SET NAMES utf8mb4;

-- Квесты с несколькими вариантами предыдущего квеста одного названия (версии для рас, фракций, специализаций).
-- Каждый вариант имеет NextQuestID = D, и ядро само разрешает D, если выполнен ЛЮБОЙ из них
-- (Player::SatisfyQuestDependentPreviousQuests), но у D дополнительно стоит PrevQuestID = один из вариантов
-- (Player::SatisfyQuestPreviousQuest требует именно его), поэтому игрок, выполнивший другой вариант, не может взять D.
-- Убираем PrevQuestID у D только там, где есть второй предыдущий квест с тем же названием, что и указанный в PrevQuestID:
--   618 Facing Negolash (615 / 8553), 1123 Rabine Saturna (1000 / 1004, 1018), 2952 The Sparklematic 5200! (2951 / 4601, 4602),
--   3638 и 3642 The Pledge of Secrecy (3526 / 3629, 3633, 4181 и 3635 / 3637), 7637 Emphasis on Sacrifice (7638 / 7670),
--   9033 Echoes of War (9121 / 9122, 9123), 10089 Forge Camps of the Legion (10386 / 10387), 92459 Friend of the Kirin Tor (92458 / 96984).
-- Остальные случаи (другие названия у альтернатив) не трогаем, их нужно проверять отдельно.

UPDATE `quest_template_addon` d
JOIN `quest_template_addon` p ON p.`ID` = d.`PrevQuestID` AND p.`NextQuestID` = d.`ID`
JOIN `quest_template_addon` p2 ON p2.`NextQuestID` = d.`ID` AND p2.`ID` <> p.`ID`
JOIN `quest_template` pt ON pt.`ID` = p.`ID`
JOIN `quest_template` p2t ON p2t.`ID` = p2.`ID` AND p2t.`LogTitle` = pt.`LogTitle`
SET d.`PrevQuestID` = 0
WHERE d.`ID` IN (618, 1123, 2952, 3638, 3642, 7637, 9033, 10089, 92459) AND d.`PrevQuestID` > 0;
