-- Forever #446: Непроглядная пучина, Святилище Гелихаста (103015) и Алтарь Глубин (94485) ничего не делали при нажатии.
-- Оба объекта кнопки (тип 1), действие у них в связанной ловушке (Data3): 94039 накладывает «Благословение Черных Глубин»
-- (8733), 94040 переносит ко входу «Телепортом Черных Глубин» (8735, точка в spell_target_position). Ядро при нажатии кнопки
-- связанную ловушку не запускает (GameObject::Use, GAMEOBJECT_TYPE_BUTTON только UseDoorOrButton), радиус ловушек 0, скриптов
-- нет. Алтарь 94485 стоит по живым снифам Forever (2026_11_21_32, вместо 103016 с благословением), значит у Аку'мая перенос
-- ко входу, а благословение даёт только Святилище.
-- Правка: SmartGameObjectAI на использование (событие 64, только OnGossipHello; через замок 93 идёт Spell::EffectOpenLock ->
-- GameObject::Use, тот же путь) кастует заклинание ловушки самим игроком на себя, триггерно.
-- Святилищу автозакрытие 65536 -> 1000 мс: 65536 это ванильная запись «1 секунда» (/0x10000), в мс кнопка висела «занятой»
-- 65 секунд, и остальные в группе не могли нажать.
-- Откат: UPDATE gameobject_template SET AIName='' WHERE entry IN (103015,94485);
--        UPDATE gameobject_template SET Data2=65536 WHERE entry=103015;
--        DELETE FROM smart_scripts WHERE source_type=1 AND entryorguid IN (103015,94485);
SET NAMES utf8mb4;

UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (103015,94485) AND `ScriptName`='';
UPDATE `gameobject_template` SET `Data2`=1000 WHERE `entry`=103015 AND `type`=1 AND `Data2`=65536;

DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `entryorguid` IN (103015,94485);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`event_param_string`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`action_param7`,`action_param_string`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_param_string`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(103015,1,0,0,'',64,0,100,0,1,0,0,0,0,'',134,8733,2,0,0,0,0,0,NULL,7,0,0,0,0,NULL,0,0,0,0,'Shrine of Gelihast - On Gossip Hello - Invoker Cast Blessing of Blackfathom (8733, linked trap 94039)'),
(94485,1,0,0,'',64,0,100,0,1,0,0,0,0,'',134,8735,2,0,0,0,0,0,NULL,7,0,0,0,0,NULL,0,0,0,0,'Altar of the Deeps - On Gossip Hello - Invoker Cast Blackfathom Teleport (8735, linked trap 94040)');
