SET NAMES utf8mb4;
-- Доска #23: задание 92640 «Отчаянные времена», у Айессы (251968) не засчитывается цель «Заручитесь поддержкой Ваятелей ветра».
-- 2026_10_21_00_..._adopt_11_gossip удалил пункт 40962/0 (136544 -> 40961, там зачёт). Остался пункт 40962/1 (136542 -> 40960),
-- а выбор «Есть.» в меню 40960 давал только кредит задания 92708 (его и так дают принятие и разговор, 2026_10_27_29).
-- По снифу official 70338 (12.10.2026) игрок на 92640 идёт именно так: 40962/136542 -> 40960 -> «Есть.», у Элаадрина
-- 40964/136547 -> 40966 -> «Есть.», после чего задание сдаётся. Даём зачёт на этих ветках; старые ветки (40961, 40967) не трогаем.
-- Зачёт целей по порядку: ядро не даст его до разговора с Валеннией и при неактивном задании. Можно запускать повторно.

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 251968 AND `id` IN (4)) OR (`entryorguid` = 252475 AND `id` IN (2, 3)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`,
    `event_flags`, `event_param1`, `event_param2`, `action_type`, `action_param1`, `target_type`, `comment`) VALUES
(251968, 0, 4, 0, 62, 0, 100, 0, 40960, 0, 33, 251968, 7, 'Ayessa Dawnsinger - On Gossip Select 40960 - Quest Credit Recruit the Windshapers'),
(252475, 0, 2, 3, 62, 0, 100, 0, 40966, 0, 33, 252475, 7, 'Elaadrin Evengale - On Gossip Select 40966 - Quest Credit Recruit the High Order'),
(252475, 0, 3, 0, 61, 0, 100, 0, 0, 0, 72, 0, 7, 'Elaadrin Evengale - Linked - Close Gossip');

-- Пункты с планом Валеннии (OptionID 1) показывать по тем же правилам, что и пункты OptionID 0: задание идёт, цель не зачтена,
-- с Валеннией уже поговорили.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (40962, 40964) AND `SourceEntry` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 40962, 1, 0, 0, 47, 0, 92640, 8, 0, 0, 0, 0, '', 'Ayessa Dawnsinger - plan option while Desperate Times is in progress'),
(15, 40962, 1, 0, 0, 48, 0, 465809, 0, 0, 0, 0, 0, '', 'Ayessa Dawnsinger - plan option if the Windshapers were not recruited yet'),
(15, 40962, 1, 0, 0, 48, 0, 465840, 0, 1, 0, 0, 0, '', 'Ayessa Dawnsinger - plan option after Speak with Valennia Stormfist'),
(15, 40964, 1, 0, 0, 47, 0, 92640, 8, 0, 0, 0, 0, '', 'Elaadrin Evengale - plan option while Desperate Times is in progress'),
(15, 40964, 1, 0, 0, 48, 0, 465810, 0, 0, 0, 0, 0, '', 'Elaadrin Evengale - plan option if the High Order was not recruited yet'),
(15, 40964, 1, 0, 0, 48, 0, 465840, 0, 1, 0, 0, 0, '', 'Elaadrin Evengale - plan option after Speak with Valennia Stormfist');
