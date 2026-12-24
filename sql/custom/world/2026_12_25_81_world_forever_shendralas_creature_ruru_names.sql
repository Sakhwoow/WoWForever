-- Forever, Шендралас и окрестности (Пустоши): русские имена существ, которые в игре были латиницей (доска #200, 25.12.2026).
-- Имена и подписи взяты из русской локали Wowhead Forever (nether.wowhead.com/forever/tooltip/npc/<id>?locale=7),
-- сверены с русскими текстами заданий в quest_template_locale. В подписи 253139 исправлена опечатка «Индендант».
-- Только добавление. Откат: DELETE FROM creature_template_locale WHERE VerifiedBuild=-200;

SET NAMES utf8mb4;

-- Дающие и принимающие задания Шендраласа (13)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(253136,'ruRU','Оргрул',NULL,-200), -- Orgrul
(253177,'ruRU','Нерлок',NULL,-200), -- Nerlokh
(253471,'ruRU','Мордент Вечерняя Тень',NULL,-200), -- Mordent Evenshade
(253527,'ruRU','Ког''таг Храбрый','Кочевой вождь из племени Дыбогривов',-200), -- Kog'thug the Brave
(253851,'ruRU','Хагиак',NULL,-200), -- Hagiak
(254040,'ruRU','Рокрен',NULL,-200), -- Rokren
(254578,'ruRU','Митера',NULL,-200), -- Mithera
(254656,'ruRU','Магистр Кирандис',NULL,-200), -- Magister Kirandis
(254674,'ruRU','Вещедрев',NULL,-200), -- Woodwyrd
(254717,'ruRU','Виндел','Кузнец',-200), -- Vindael
(255385,'ruRU','Лиранна',NULL,-200), -- Liranne
(255486,'ruRU','Историк Бираксас',NULL,-200), -- Historian Biraxas
(255678,'ruRU','Кволга Мудрая',NULL,-200); -- Quolga the Wise

-- Цели тех же заданий, торговцы и прочие жители зоны и соседних стоянок (35)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(251343,'ruRU','Шен''драларский горожанин',NULL,-200), -- Shen'dralar Citizen
(252691,'ruRU','Адариен','Хозяин таверны',-200), -- Adarien
(252695,'ruRU','Защитник столпа',NULL,-200), -- Pylon Protector
(252696,'ruRU','Осколочный страж',NULL,-200), -- Shard Guard
(252711,'ruRU','Ветхий защитник столпа',NULL,-200), -- Decrepit Pylon Protector
(253097,'ruRU','Мирда',NULL,-200), -- Mirda
(253139,'ruRU','Горхак','Интендант клана Маграм',-200), -- Gorhak
(253163,'ruRU','Гролкар',NULL,-200), -- Grolkar
(253272,'ruRU','Некромант из племени Маграм',NULL,-200), -- Magram Necromancer
(253274,'ruRU','Некрохан из племени Маграм',NULL,-200), -- Magram Necrokhan
(253275,'ruRU','Некрохан-изгой',NULL,-200), -- Outcast Necrokhan
(253431,'ruRU','Пленник из племени Гелкис',NULL,-200), -- Gelkis Captive
(253446,'ruRU','Изможденные кости',NULL,-200), -- Haggard Bones
(253524,'ruRU','Кочевник из племени Дыбогривов',NULL,-200), -- Bristleback Nomad
(253526,'ruRU','Череполом из племени Дыбогривов',NULL,-200), -- Bristleback Skullcrusher
(253529,'ruRU','Хряк из племени Дыбогривов',NULL,-200), -- Bristleback Snortsnout
(254283,'ruRU','Разведчик-изгой',NULL,-200), -- Outcast Scout
(254284,'ruRU','Мародер-изгой',NULL,-200), -- Outcast Marauder
(254490,'ruRU','Костяной червь Пустошей',NULL,-200), -- Desolace Bone Worm
(254566,'ruRU','Разбойная роза',NULL,-200), -- Rowdy Rose
(254567,'ruRU','Тлетворный тюльпан',NULL,-200), -- Terrible Tulip
(254572,'ruRU','Буйный бархатец',NULL,-200), -- Malevolent Marigold
(255003,'ruRU','Гимаши',NULL,-200), -- Gimashi
(255174,'ruRU','Слепой визгун',NULL,-200), -- Blind Screecher
(255560,'ruRU','Страж из племени Маграм',NULL,-200), -- Magram Guardian
(255697,'ruRU','Шен''драларский ученый',NULL,-200), -- Shen'dralar Scholar
(255701,'ruRU','Маралий','Хозяйственные товары',-200), -- Maralus
(255703,'ruRU','Нария','Торговка едой',-200), -- Naria
(255704,'ruRU','Арондел','Продавец напитков',-200), -- Arondel
(255705,'ruRU','Керелла','Для бодрости духа',-200), -- Kerelle
(255721,'ruRU','Джараэл','Кожевничество',-200), -- Jarael
(255724,'ruRU','Меланори','Портняжное дело',-200), -- Melanori
(255759,'ruRU','Шен''драларский защитник',NULL,-200), -- Shen'dralas Protector
(264149,'ruRU','Нестабильный разлом маны',NULL,-200), -- Unstable Mana Rift
(276401,'ruRU','Формирующийся защитник столпа',NULL,-200); -- Nascent Pylon Protector
