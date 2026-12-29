SET NAMES utf8mb4;
-- Заявка #369: квест 4743 «Печать Вознесения». После сдачи у игрока остаются «Неоткованная печать Вознесения» (12323) и
-- «Сфера драконьей энергии» (12300): сдача забирает только цель задания 12324, а у квеста не заданы ItemDrop.
-- В оригинале (classic, база cmangos) эти предметы тоже не отбирались; здесь только убираем хлам из сумок после сдачи
-- (Player::RewardQuest уничтожает ItemDrop, пока не стоит QUEST_FLAGS_EX_NO_ITEM_REMOVAL). До сдачи на ход задания не влияет.
-- Было: ItemDrop1..4 = 0, ItemDropQuantity1..4 = 0.
-- Откат: UPDATE `quest_template` SET `ItemDrop1`=0,`ItemDropQuantity1`=0,`ItemDrop2`=0,`ItemDropQuantity2`=0 WHERE `ID`=4743;
UPDATE `quest_template` SET `ItemDrop1` = 12323, `ItemDropQuantity1` = 1, `ItemDrop2` = 12300, `ItemDropQuantity2` = 1
WHERE `ID` = 4743 AND `ItemDrop1` = 0 AND `ItemDrop2` = 0 AND `ItemDrop3` = 0 AND `ItemDrop4` = 0;
