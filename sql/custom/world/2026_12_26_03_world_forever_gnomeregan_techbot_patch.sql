-- #237 (26.12.2026): Гномреган, при смерти Техбота (6231) гибла вся группа. Убрано заклинание «Patch» (10860) на самого Техбота.
-- Причина взята по файлам SmartAI (VMaNGOS spell list 62310), в игре не проверено. Владелец: применить.
-- Откат: INSERT INTO smart_scripts VALUES (6231,0,4,0,'',0,0,100,0,20000,30000,30000,60000,0,'',11,10860,0,0,0,0,0,0,'',1,0,0,0,0,'',0,0,0,0,'VMaNGOS spell list 62310');
DELETE FROM smart_scripts WHERE entryorguid=6231 AND source_type=0 AND id=4 AND action_param1=10860;
