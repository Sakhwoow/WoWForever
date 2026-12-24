-- Forever, весь мир: русские имена существ, которые в игре были латиницей (доска #201, 25.12.2026).
-- Имена и подписи взяты из русской локали Wowhead Forever (nether.wowhead.com/forever/tooltip/npc/<id>?locale=7),
-- английское имя там совпадает с нашим. Подпись заполнена только там, где она есть у нас. Своего перевода нет.
-- Только добавление. Откат: DELETE FROM creature_template_locale WHERE VerifiedBuild=-201;

SET NAMES utf8mb4;

-- Восточные королевства (1-100 из 195)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(212252,'ruRU','Уборочный голем V000-A',NULL,-201), -- Harvest Golem V000-A
(217305,'ruRU','Древний элементаль огня',NULL,-201), -- Ancient Fire Elemental
(218230,'ruRU','Вендел Матерс',NULL,-201), -- Wendel Mathers
(254560,'ruRU','Сумеречный тенемант',NULL,-201), -- Twilight Shadowmancer
(254770,'ruRU','Пеллук',NULL,-201), -- Pelluk
(255272,'ruRU','Тобин Уилдон',NULL,-201), -- Tobin Wheeldon
(255273,'ruRU','Джастон Валариас',NULL,-201), -- Jaston Valarias
(255303,'ruRU','Ловчий',NULL,-201), -- Stalker
(255829,'ruRU','Клагобой',NULL,-201), -- Clugfist
(255849,'ruRU','Болдер''окский маг',NULL,-201), -- Bolder'ok Magus
(255850,'ruRU','Болдер''окский громила',NULL,-201), -- Bolder'ok Brute
(255877,'ruRU','Охотник Мур','Рыбак',-201), -- Hunter Moore
(255890,'ruRU','Костолом из Порохового порта',NULL,-201), -- Powderfuse Bruiser
(255891,'ruRU','Грынгл','Горняк',-201), -- Grungle
(255894,'ruRU','Хозяйка таверны Звебряц','Хозяйка таверны',-201), -- Innkeeper Zizplink
(255895,'ruRU','Гриззек','Потребительские товары',-201), -- Grizzek
(255897,'ruRU','Фриз Искродох','Специализированные товары',-201), -- Friz Frazzlespark
(255906,'ruRU','Снаргл',NULL,-201), -- Snargl
(255993,'ruRU','Гракна','Укротительница ветрокрылов',-201), -- Grakna
(255996,'ruRU','Рог''марский рубака',NULL,-201), -- Rog'mar Grunt
(256410,'ruRU','Реджинальд Холмсби','Смотритель стойл',-201), -- Reginald Holmsby
(256418,'ruRU','Кром''рош',NULL,-201), -- Krom'rosh
(256433,'ruRU','Плотник',NULL,-201), -- Woodworker
(256434,'ruRU','Дровосек с лесопилки Тернера',NULL,-201), -- Turner's Mill Lumberjack
(256438,'ruRU','Халлиган Тернер','Бригадир',-201), -- Halligan Turner
(256655,'ruRU','Горг','Повар',-201), -- Gorg
(256657,'ruRU','Креза Темный Шип','Оружие и доспехи',-201), -- Kreza Darkthorn
(256658,'ruRU','Гур''док','Подмастерье кузнеца',-201), -- Gur'dok
(256673,'ruRU','Грик','Смотритель стойл',-201), -- Grik
(256675,'ruRU','Хозяйка таверны Тока','Хозяйка таверны',-201), -- Innkeeper Toka
(256710,'ruRU','Тран''гул',NULL,-201), -- Tran'gul
(256728,'ruRU','На''зо',NULL,-201), -- Na'zok
(256738,'ruRU','Корзина товаров для алхимии',NULL,-201), -- Basket of Alchemy Goods
(256749,'ruRU','Рог''марский новобранец',NULL,-201), -- Rog'mar Trainee
(256831,'ruRU','Подмастерье Клара',NULL,-201), -- Apprentice Claire
(256881,'ruRU','Властитель Килгар',NULL,-201), -- Overlord Kilgar
(256891,'ruRU','Палач Морг',NULL,-201), -- Executioner Morg
(256892,'ruRU','Каргра Слепая',NULL,-201), -- Kargra the Blind
(256899,'ruRU','Чогг''зак',NULL,-201), -- Chogg'Zac
(257001,'ruRU','Старый Гниложев',NULL,-201), -- Old Rot-Chum
(257017,'ruRU','Сумеречный ворг',NULL,-201), -- Twilight Worg
(257055,'ruRU','Клоброк',NULL,-201), -- Clobrok
(257057,'ruRU','Жиж',NULL,-201), -- Glop
(257058,'ruRU','Гобам',NULL,-201), -- Gobam
(257059,'ruRU','Чух''чох','Кровавый король Болдер''ока',-201), -- Chub'chob
(257062,'ruRU','Шмякк Шестербряк','Организатор боев',-201), -- Jezap Jinglesprocket
(257250,'ruRU','Маршал Райан',NULL,-201), -- Marshal Ryan
(257281,'ruRU','Ма''лют','Недоросток из клана Раздробленного Хребта',-201), -- Sos'mol
(257292,'ruRU','Браккит','Банкир',-201), -- Brakkit
(257294,'ruRU','Илиз Паросвист','Банкир',-201), -- Lizi Pinchwhistle
(257304,'ruRU','Элис',NULL,-201), -- Alyce
(257429,'ruRU','Разозленный тенегорнский землекоп',NULL,-201), -- Furious Shadowforge Digger
(257450,'ruRU','Рог''марский разведчик',NULL,-201), -- Rog'mar Scout
(257558,'ruRU','Демар Брант','Рыцарь-командир',-201), -- Demar Brant
(257673,'ruRU','Угкрагг','Опозоренный солдат из клана Черной Горы',-201), -- Ugkragg
(257861,'ruRU','Адмирал Ламора',NULL,-201), -- Admiral Lamora
(257901,'ruRU','Буканьер из братства Восточных Морей',NULL,-201), -- Eastsea Buccaneer
(257910,'ruRU','Мушкетер из братства Восточных Морей',NULL,-201), -- Eastsea Musketeer
(257915,'ruRU','Налетчик из братства Восточных Морей',NULL,-201), -- Eastsea Raider
(257916,'ruRU','Бомбардир из братства Восточных Морей',NULL,-201), -- Eastsea Bombardier
(258023,'ruRU','Сержант Мракан',NULL,-201), -- Sergeant Riftan
(258031,'ruRU','Неза Кровоморда',NULL,-201), -- Neza Bloodsnout
(258048,'ruRU','Джом-Джом',NULL,-201), -- Jom-jom
(258317,'ruRU','Бенджи Вилер',NULL,-201), -- Benjy Wheeler
(258522,'ruRU','Сажемех',NULL,-201), -- Sootfur
(258570,'ruRU','Да''грош',NULL,-201), -- Da'grosh
(258573,'ruRU','Илистый оракул',NULL,-201), -- Mudfin Oracle
(258686,'ruRU','Фархолдский дозорный',NULL,-201), -- Farholde Lookout
(258697,'ruRU','Фермер Элбрим',NULL,-201), -- Farmer Elbrim
(258922,'ruRU','Голодный кроколиск',NULL,-201), -- Hungry Crocolisk
(258963,'ruRU','Швыряш',NULL,-201), -- Hurley
(259049,'ruRU','Робби Холмсби',NULL,-201), -- Robbie Holmsby
(259050,'ruRU','Элинор Холмсби',NULL,-201), -- Eleanor Holmsby
(259051,'ruRU','Дозорный Фредерикс',NULL,-201), -- Watcher Fredericks
(259052,'ruRU','Рог''марский браконьер',NULL,-201), -- Rog'mar Poacher
(259054,'ruRU','Патриарх диких равнин',NULL,-201), -- Wildplains Patriarch
(259055,'ruRU','Охотница диких равнин',NULL,-201), -- Wildplains Huntress
(259056,'ruRU','Комук',NULL,-201), -- Komuk
(259057,'ruRU','Данстон Виллис',NULL,-201), -- Dunston Willis
(259158,'ruRU','Растреп',NULL,-201), -- Fuzzle
(259179,'ruRU','Душегуб из стаи Красногорья',NULL,-201), -- Redridge Thug
(259254,'ruRU','Потерянная лошадь',NULL,-201), -- Lost Horse
(259258,'ruRU','Новообращенный фермер',NULL,-201), -- Converted Farmer
(259263,'ruRU','Рыщущий койот',NULL,-201), -- Coyote Prowler
(259352,'ruRU','Дозорный Корнелий',NULL,-201), -- Watcher Cornelius
(259766,'ruRU','Мика Дарби','Товары для кузнецов',-201), -- Mika Darby
(259901,'ruRU','Игтар Ярый Горн','Тенегорнский кузнец',-201), -- Igthar Forgefury
(259961,'ruRU','Управляющий пристанью Просвистун',NULL,-201), -- Wharfmaster Whizzbuzz
(259962,'ruRU','Фимбо Смазляп',NULL,-201), -- Fimbo Greasemitz
(259988,'ruRU','Пузожор',NULL,-201), -- Gorgegut
(260211,'ruRU','Командир разведчиков Варгас',NULL,-201), -- Scoutmaster Vargas
(260231,'ruRU','Арго Солесвист',NULL,-201), -- Argo Brinewhistle
(260235,'ruRU','Тискач',NULL,-201), -- Trapclaw
(260244,'ruRU','Чудовищный жесткозуб',NULL,-201), -- Monstrous Threshadon
(260343,'ruRU','Мака','Потребительские товары',-201), -- Maka
(260390,'ruRU','Капитан Бенткойн',NULL,-201), -- Captain Bentcoin
(260391,'ruRU','Капитан Хейнес',NULL,-201), -- Captain Haynes
(260429,'ruRU','Агент Торговой Компании',NULL,-201), -- Venture Co. Agent
(260487,'ruRU','Гритта Подкормита','Рыболовные снасти',-201), -- Gritta Chumwater
(260525,'ruRU','Сал Свечекрут','Смотритель стойл',-201); -- Tallow Sparksocket

-- Восточные королевства (101-195 из 195)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(260540,'ruRU','Джаспер Переключ',NULL,-201), -- Jasper Geartoggle
(260543,'ruRU','Миззи','Банкир',-201), -- Mizzy
(260558,'ruRU','Крикс','Опытный рыбак',-201), -- Krix
(260559,'ruRU','Жабрякс','Хозяйственные товары',-201), -- Gilliwigs
(260560,'ruRU','Колокрута','Яды',-201), -- Krikshank
(260561,'ruRU','Дина Мита',NULL,-201), -- Dina Mite
(260562,'ruRU','Пороховой Мелбин','Мастер гоблинского инженерного дела',-201), -- Melbin Powderfuse
(260563,'ruRU','Миа Болтостряв',NULL,-201), -- Mia Tanglewrench
(260564,'ruRU','Рекс Вмонтаж',NULL,-201), -- Rex Hardwire
(260565,'ruRU','Кор''гар','Инженерные материалы',-201), -- Kor'gar
(260566,'ruRU','Физзикс Взрывострел','Ружейник',-201), -- Fizzix Boomshot
(260568,'ruRU','Джаззл Втихарь',NULL,-201), -- Jazzle Cheapshot
(260570,'ruRU','Штоп Иглофьють','Товары для портных',-201), -- Stitch Pinwizzle
(260861,'ruRU','Часовая Велгрин',NULL,-201), -- Sentry Welgrin
(260862,'ruRU','Часовой Эган',NULL,-201), -- Sentry Egan
(260863,'ruRU','Часовой Риверс',NULL,-201), -- Sentry Rivers
(260864,'ruRU','Часовая Тиллман',NULL,-201), -- Sentry Tillman
(260931,'ruRU','Пальцешмяк',NULL,-201), -- Clubtoe
(260968,'ruRU','Сумеречный терзатель',NULL,-201), -- Twilight Mauler
(260969,'ruRU','Сумеречный подстрекатель',NULL,-201), -- Twilight Instigator
(260993,'ruRU','Краг''рог',NULL,-201), -- Crag'rog
(260995,'ruRU','Огр-шахтер',NULL,-201), -- Ogre Miner
(261313,'ruRU','Налук','Мясник',-201), -- Naluk
(261497,'ruRU','Сумеречный призыватель огня',NULL,-201), -- Twilight Firecaller
(261711,'ruRU','Усиленный громила',NULL,-201), -- Empowered Brute
(261961,'ruRU','Хекши','Зандаларский шпион',-201), -- Hekshi
(262006,'ruRU','Сумеречный ритуальный круг',NULL,-201), -- Twilight Ritual Circle
(262024,'ruRU','Кирала Мягкая Трава','Серебряный Рассвет',-201), -- Kirala Fairgrass
(262033,'ruRU','Подозрительный искатель приключений',NULL,-201), -- Suspicious Adventurer
(262284,'ruRU','Спек',NULL,-201), -- Spek
(262294,'ruRU','Дурганон',NULL,-201), -- Durganon
(262306,'ruRU','Мукомонджи',NULL,-201), -- Mukomonji
(262388,'ruRU','Джуо','Изгнанник из племени Сухокожих',-201), -- Juo
(262399,'ruRU','Гелинда Медносверк',NULL,-201), -- Gelinda Coppergleam
(262473,'ruRU','Пеплочешуйный дракончик',NULL,-201), -- Cinderscale Whelp
(262477,'ruRU','Пеплочешуйный воин',NULL,-201), -- Cinderscale Warrior
(263071,'ruRU','Мастер клинка Кайджо',NULL,-201), -- Blademaster Kaijo
(263120,'ruRU','Грей Донбрайт',NULL,-201), -- Gray Dawnbright
(263141,'ruRU','Жогрон',NULL,-201), -- Scaldaron
(263190,'ruRU','Тан''джани',NULL,-201), -- Tan'jani
(263230,'ruRU','Дорб','Редкие товары',-201), -- Dorb
(263307,'ruRU','Луговая гадюка',NULL,-201), -- Glade Viper
(263315,'ruRU','Омбасса',NULL,-201), -- Ombassa
(263316,'ruRU','Растерзанная туша',NULL,-201), -- Picked Carcass
(263326,'ruRU','Мадам Афер','Посредница черного рынка',-201), -- Madam Swyndle
(263348,'ruRU','Бродячий долгоног',NULL,-201), -- Roving Tallstrider
(263367,'ruRU','Слибо Пшибрызг',NULL,-201), -- Sleebo Fizzlespout
(263369,'ruRU','Г43-П4К',NULL,-201), -- G45-B4G
(263380,'ruRU','Призрачная Пасть',NULL,-201), -- Ghostmaw
(263384,'ruRU','Мистер Графед','Посредник черного рынка',-201), -- Mister Graphed
(263440,'ruRU','Хамур',NULL,-201), -- Hamur
(263455,'ruRU','Бал''мог',NULL,-201), -- Bal'mog
(263615,'ruRU','Крек Тлетворный',NULL,-201), -- Krek the Noxious
(263749,'ruRU','Гронок Мясник',NULL,-201), -- Gronok the Butcher
(265190,'ruRU','Ловчий',NULL,-201), -- Stalker
(266357,'ruRU','Бартон',NULL,-201), -- Barton
(266508,'ruRU','Сержант Даннет',NULL,-201), -- Sergeant Danneth
(266593,'ruRU','Сержант Даннет',NULL,-201), -- Sergeant Danneth
(266847,'ruRU','Анастасия Миллер',NULL,-201), -- Anastasia Miller
(266862,'ruRU','Молодой бледноклык',NULL,-201), -- Juvenile Paletusk
(267065,'ruRU','Контрабандист Синдиката',NULL,-201), -- Syndicate Smuggler
(268423,'ruRU','Залфан Тень Луны',NULL,-201), -- Zalfan Moonshadow
(268992,'ruRU','Зиммикс Искропых',NULL,-201), -- Zimmix Sputterspark
(269166,'ruRU','Геммил',NULL,-201), -- Gemmil
(269647,'ruRU','Мус''хале',NULL,-201), -- Mus'hale
(269756,'ruRU','Зловредный мираж',NULL,-201), -- Malevolent Mirage
(270054,'ruRU','Тове Краснокамень','Посланница',-201), -- Tove Redstone
(270191,'ruRU','Павшая небеснорожденная',NULL,-201), -- Fallen Skyborne
(270192,'ruRU','Утонувшая небеснорожденная',NULL,-201), -- Drowned Skyborne
(270263,'ruRU','Провидица Марет Огнеглаз','Наставница шаманов',-201), -- Farseer Maret Firetend
(270278,'ruRU','Бордольф Люторуб','Наставник воинов',-201), -- Bordolf Axegrim
(270280,'ruRU','Торин Древожил','Наставник охотников',-201), -- Torin Treehame
(270438,'ruRU','Страж смерти Масодж',NULL,-201), -- Deathstalker Masoj
(270664,'ruRU','Паутинный ядожвал',NULL,-201), -- Venomweb Spitter
(270667,'ruRU','Фархолдский жрец',NULL,-201), -- Farholde Priest
(270772,'ruRU','Знахарь Ти''ик',NULL,-201), -- Witch Doctor Ti'ik
(270780,'ruRU','Куджо',NULL,-201), -- Qujo
(271008,'ruRU','Рог''марский шаман-новобранец',NULL,-201), -- Rog'mar Shaman Initiate
(271458,'ruRU','Неру',NULL,-201), -- Neru
(272228,'ruRU','Часовой жатвы',NULL,-201), -- Harvest Sentry
(272284,'ruRU','Потерянный защитник',NULL,-201), -- Lost Defender
(272377,'ruRU','Краб-долгожитель',NULL,-201), -- Methuselah Crab
(272420,'ruRU','Гал''нок',NULL,-201), -- Gal'nok
(272612,'ruRU','Артист','Задорные танцоры',-201), -- Performer
(272641,'ruRU','Саманта Вилер',NULL,-201), -- Samantha Wheeler
(272957,'ruRU','Аделберт Эдмундс',NULL,-201), -- Adelbert Edmunds
(272958,'ruRU','Рикард Харди',NULL,-201), -- Rickard Hardee
(273286,'ruRU','Кримеон',NULL,-201), -- Crimeon
(275035,'ruRU','Охранник Пиратской Бухты',NULL,-201), -- Booty Bay Enforcer
(275088,'ruRU','Разъяренный каменорский рубака',NULL,-201), -- Enraged Stonard Grunt
(275980,'ruRU','Фархолдский шахтер',NULL,-201), -- Farholde Miner
(276318,'ruRU','Идриет Мшистая Могила',NULL,-201), -- Idrieth Mossgrove
(276799,'ruRU','Габрандал Мэттерс',NULL,-201), -- Gabrandal Matters
(277727,'ruRU','Дейрек Дюк',NULL,-201), -- Deyrek Duke
(277881,'ruRU','Нетопырь-кровокрыл',NULL,-201); -- Bloodwing Bat

-- Калимдор (1-100 из 183)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(221935,'ruRU','Аватара древня',NULL,-201), -- Treant Avatar
(221985,'ruRU','Тирисий',NULL,-201), -- Tyrisius
(235892,'ruRU','Принц Халанокс',NULL,-201), -- Prince Halanox
(235903,'ruRU','Эккаль',NULL,-201), -- Ekkal
(235906,'ruRU','Старейшина Шипохруст',NULL,-201), -- Elder Bramblesnap
(235909,'ruRU','Фурза',NULL,-201), -- Furze
(236028,'ruRU','Медовая оса',NULL,-201), -- Honey Wasp
(236770,'ruRU','Корса',NULL,-201), -- Korsa
(236867,'ruRU','Душекрад из племени Легаши',NULL,-201), -- Legashi Soulstealer
(236874,'ruRU','Призыватель ада из племени Легаши',NULL,-201), -- Legashi Hellraiser
(236876,'ruRU','Черный страж из племени Легаши',NULL,-201), -- Legashi Blackguard
(237007,'ruRU','Граал',NULL,-201), -- Graal
(237733,'ruRU','Дозорный из клана Черночревов',NULL,-201), -- Blackmaw Den Watcher
(237738,'ruRU','Ведмедь из клана Черночревов',NULL,-201), -- Blackmaw Ursa
(239822,'ruRU','Командир Песня Истины',NULL,-201), -- Commander Truesong
(239831,'ruRU','Сария Светлая Луна',NULL,-201), -- Saria Fairmoon
(239939,'ruRU','Лорд Сартисс',NULL,-201), -- Lord Sarthiss
(240482,'ruRU','Бердан Скаловар','Хозяин таверны',-201), -- Berdun Cliffbrew
(244425,'ruRU','Матриарх из племени Древокожих',NULL,-201), -- Barkskin Matriarch
(244511,'ruRU','Зет''ган',NULL,-201), -- Zet'gan
(244512,'ruRU','Ортак Ломгок','Хозяин таверны',-201), -- Ortak Lomgok
(244517,'ruRU','Сефира Эвербрайт',NULL,-201), -- Sefira Everbright
(244525,'ruRU','Хиджальский медведь',NULL,-201), -- Hyjal Bear
(244530,'ruRU','Зараженный хиджальский медведь',NULL,-201), -- Tainted Hyjal Bear
(246920,'ruRU','Эльф крови – чародей',NULL,-201), -- Blood Elf Arcanist
(247006,'ruRU','Лейтенант Солнечный Герб',NULL,-201), -- Lieutenant Suncrest
(247013,'ruRU','Следопыт Лидрея',NULL,-201), -- Ranger Lydrea
(247449,'ruRU','Син''дорайский фолиант призыва',NULL,-201), -- Sin'dorei Tome of Summoning
(247470,'ruRU','Макринни-землекоп',NULL,-201), -- Makrinni Burrower
(247473,'ruRU','Изви Златопшик',NULL,-201), -- Izvi Gildfizz
(248042,'ruRU','Зараженный хиджальский олень',NULL,-201), -- Tainted Hyjal Stag
(248366,'ruRU','Разломий',NULL,-201), -- Fraxinus
(248395,'ruRU','Зараженный куст',NULL,-201), -- Tainted Shrubbery
(248419,'ruRU','Мирт',NULL,-201), -- Mirt
(248709,'ruRU','Сколодрев','Оскверненный древний',-201), -- Sunderbark
(249051,'ruRU','Целастрий едкий',NULL,-201), -- Celastrus the Bitter
(249052,'ruRU','Сухобород',NULL,-201), -- Witherbeard
(249216,'ruRU','Воин из племени Древокожих',NULL,-201), -- Barkskin Warrior
(249217,'ruRU','Шаман из племени Древокожих',NULL,-201), -- Barkskin Shaman
(249218,'ruRU','Тотемист из племени Древокожих',NULL,-201), -- Barkskin Totemic
(249219,'ruRU','Дозорный из племени Древокожих',NULL,-201), -- Barkskin Den Watcher
(249220,'ruRU','Гарпия из стаи Червивого Крыла',NULL,-201), -- Wormwing Harpy
(249221,'ruRU','Ведьма ветра из стаи Червивого Крыла',NULL,-201), -- Wormwing Windwitch
(249222,'ruRU','Налетчица из стаи Червивого Крыла',NULL,-201), -- Wormwing Ambusher
(249225,'ruRU','Духоклык-вожак',NULL,-201), -- Ghostfang Alpha
(249226,'ruRU','Плакальщица смерти',NULL,-201), -- Death Wailer
(249230,'ruRU','Пес-осквернитель',NULL,-201), -- Defiling Hound
(249234,'ruRU','Джохун "Зуботык" Диллас',NULL,-201), -- Johun "Punchy" Dillas
(249474,'ruRU','Ржаволистная лиса',NULL,-201), -- Rustleaf Fox
(249490,'ruRU','Дикохрипый химерок',NULL,-201), -- Wildbreath Chimaerok
(249491,'ruRU','Горный шквалолаз',NULL,-201), -- Mountain Squallclimber
(249493,'ruRU','Ночной саблезуб-страж',NULL,-201), -- Nightsaber Guardian
(249518,'ruRU','Моркхан Арканей',NULL,-201), -- Morqhan Arkanev
(249549,'ruRU','Фенвик Жимопрыг','Начинающий ракетопланер',-201), -- Fenwick Togglespring
(249550,'ruRU','Веннзут Жимопрыг',NULL,-201), -- Wennzut Togglespring
(249551,'ruRU','Сектант культа Черношипа','Культ Черношипа',-201), -- Blackthorne Cultist
(249853,'ruRU','Сказитель Нок',NULL,-201), -- Lorekeeper Nok
(249855,'ruRU','Унеле',NULL,-201), -- Unele
(249968,'ruRU','Хназ Огнепых',NULL,-201), -- Hnaz Blunderflame
(249974,'ruRU','Сталеклюв-ветеран',NULL,-201), -- Battlescarred Steelbeak
(250384,'ruRU','Гома Древокожий',NULL,-201), -- Goma Barkskin
(252063,'ruRU','Страж из племени Мертвого Леса',NULL,-201), -- Deadwood Den Guardian
(252096,'ruRU','Скверновод из племени Мертвого Леса',NULL,-201), -- Deadwood Fel-Tender
(252116,'ruRU','Тотемист из племени Мертвого Леса',NULL,-201), -- Deadwood Totemic
(252457,'ruRU','Маззогор',NULL,-201), -- Mazzogore
(253066,'ruRU','Умарак','Клан Колкар',-201), -- Umarak
(253140,'ruRU','Молкар','Интендант клана Гелкис',-201), -- Molkar
(253166,'ruRU','Талра',NULL,-201), -- Talra
(253713,'ruRU','Мулара','Глас Терадрас',-201), -- Mulara
(254444,'ruRU','Ловчий',NULL,-201), -- Stalker
(255009,'ruRU','Ветеран Третьей войны',NULL,-201), -- Veteran of the Third War
(255151,'ruRU','Рилин Каменный Шип',NULL,-201), -- Rhylin Stonethorn
(255247,'ruRU','Стайный бес',NULL,-201), -- Swarming Imp
(255669,'ruRU','Заразная кровь Агамаггана',NULL,-201), -- Virulent Blood of Agamaggan
(255683,'ruRU','Шалла''кал','Дикий полубог',-201), -- Shalla'kal
(255691,'ruRU','Призрачный ледяной змей',NULL,-201), -- Spectral Frostwyrm
(255693,'ruRU','Кала''т','Дикий полубог',-201), -- Kala'th
(255771,'ruRU','Тихошерст',NULL,-201), -- Whisperfur
(255773,'ruRU','Бри','Дикий полукотик',-201), -- Brie
(256222,'ruRU','Кетарас',NULL,-201), -- Ketharas
(256626,'ruRU','Феннар Моховая Грива',NULL,-201), -- Fennar Mossmane
(256627,'ruRU','Старейшина Туманная Лапа',NULL,-201), -- Elder Mistpaw
(256628,'ruRU','Талрук Толстомех','Страж запасов',-201), -- Thalruk Thickfur
(256629,'ruRU','Дала Яснозуб',NULL,-201), -- Dala Fairmaw
(256646,'ruRU','Оси Туманная Лапа',NULL,-201), -- Osi Mistpaw
(256650,'ruRU','Старейшина Хвоеуст',NULL,-201), -- Elder Pinespeaker
(256660,'ruRU','Тобон Сочекоготь',NULL,-201), -- Thobon Sapclaw
(256714,'ruRU','Жук-копальщик',NULL,-201), -- Burrow Beetle
(256809,'ruRU','Агрессивный хиджальский олень',NULL,-201), -- Predatory Hyjal Stag
(256978,'ruRU','Бреруфа',NULL,-201), -- Brerufa
(257315,'ruRU','Аш''алари',NULL,-201), -- Ash'alari
(258380,'ruRU','Кайтир Жиготес','Хозяйка таверны',-201), -- Caitir Flinthew
(258908,'ruRU','Норуу','Кенарийский друид',-201), -- Noruu
(259585,'ruRU','Мастер-грибовед Шуром','Изумрудный Круг',-201), -- Master Mycologist Shurome
(259695,'ruRU','Реналард','Дикий бог',-201), -- Renalard
(259875,'ruRU','Вождь Грознорык',NULL,-201), -- Chieftain Deeproar
(259876,'ruRU','Некромистик из племени Мертвого Леса',NULL,-201), -- Deadwood Death Mystic
(260383,'ruRU','Сержант Улка','Кор''кронский гвардеец',-201), -- Sergeant Ulka
(260405,'ruRU','Управляющий пристанью Паропшик',NULL,-201), -- Wharfmaster Steamfizzle
(260419,'ruRU','Слизнечрев','Телохранитель Таззика',-201); -- Slugjaw

-- Калимдор (101-183 из 183)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(260422,'ruRU','Пепельный послушник',NULL,-201), -- Ashen Acolyte
(260439,'ruRU','Порабощенный помощник',NULL,-201), -- Subjugated Assistant
(260440,'ruRU','Брашанн Темномрак',NULL,-201), -- Brashann Grimdark
(260443,'ruRU','Дазка Сон Теней',NULL,-201), -- Dazka Shadowsleep
(260444,'ruRU','Тайеха Мрачная Клятва',NULL,-201), -- Tyaeha Darkoath
(260445,'ruRU','Извивающийся слизнюк',NULL,-201), -- Wriggling Slime
(260626,'ruRU','Колокольчик','Распорядительница полетов',-201), -- Bluebell
(260661,'ruRU','Сума Мохогрив',NULL,-201), -- Suma Mossmane
(260818,'ruRU','Фреззли Шустрый Ловкач',NULL,-201), -- Frezzlie Popwhiz
(260822,'ruRU','Оскверненный лесовик',NULL,-201), -- Tainted Grovewalker
(260825,'ruRU','Феба Высокопарящая',NULL,-201), -- Phoebe Highfeather
(260826,'ruRU','Заррат Червивое Крыло',NULL,-201), -- Zarrat Wormwing
(260857,'ruRU','Таззик',NULL,-201), -- Tazzik
(261998,'ruRU','Берсерк из крепости Кенария',NULL,-201), -- Cenarion Hold Berserker
(262036,'ruRU','Сломанная баллиста',NULL,-201), -- Ruined Ballista
(262041,'ruRU','Бор''дорк',NULL,-201), -- Bor'dorc
(262044,'ruRU','Зелизакс',NULL,-201), -- Zelizax
(262072,'ruRU','Ненасытный',NULL,-201), -- The Ravenous
(262143,'ruRU','Разведчик Рарул',NULL,-201), -- Scout Raroul
(263406,'ruRU','Элейна Шепот Луны',NULL,-201), -- Elaena Moonwhisper
(263569,'ruRU','Брианн Эмбриз','Интендант тераморского экспедиционного отряда',-201), -- Bryanna Embreeze
(263757,'ruRU','Сквернопых',NULL,-201), -- Felflick
(263935,'ruRU','Старый Ржаворык',NULL,-201), -- Old Rusthowl
(264079,'ruRU','Паучок с Мрачной вершины',NULL,-201), -- Gloomrise Hatchling
(264081,'ruRU','Ткач с Мрачной вершины',NULL,-201), -- Gloomrise Spinner
(264082,'ruRU','Мать выводка Вальракс',NULL,-201), -- Broodmother Valraxx
(264083,'ruRU','Солдат с Мрачной вершины',NULL,-201), -- Gloomrise Soldier
(264089,'ruRU','Элунет',NULL,-201), -- Eluneth
(264096,'ruRU','Обглоданный труп',NULL,-201), -- Gnawed Corpse
(264302,'ruRU','Пробужденный слизнюк оскверненного пепла',NULL,-201), -- Awakened Fel Ash Slime
(264306,'ruRU','Пробужденный слизнюк оскверненного пепла',NULL,-201), -- Awakened Fel Ash Slime
(264333,'ruRU','Мрачнокорень',NULL,-201), -- Grimroot
(264473,'ruRU','Бунтовщица из племени Высокопарящих',NULL,-201), -- Highfeather Maverick
(264508,'ruRU','Курьер Черношипа',NULL,-201), -- Blackthorne Courier
(264521,'ruRU','Дейтор Бреллан',NULL,-201), -- Daythor Brellan
(264570,'ruRU','Адепт Черношипа',NULL,-201), -- Blackthorne Adept
(264795,'ruRU','Марн Вечный Рог','Круг Кенария',-201), -- Marn Euhorn
(264797,'ruRU','Айсарра Ночной Луг','Хранительница знаний',-201), -- Aisarra Nightmeadow
(265576,'ruRU','Реттрик','Интендант Прибамбасска',-201), -- Rettrick
(265577,'ruRU','Зиппи Шумоболт','Интендант Круговзора',-201), -- Zippie Fizzbolt
(265586,'ruRU','Тилаэна',NULL,-201), -- Thylaen
(265788,'ruRU','Кал''тинзан',NULL,-201), -- Kal'tinzan
(265862,'ruRU','Эно Рунное Копыто',NULL,-201), -- Enho Runehoof
(265866,'ruRU','Тригг Железнорук','Ремонт',-201), -- Trigg Ironhand
(265883,'ruRU','Чаграк Молотобоец','Ремонт',-201), -- Chagrak Hammerstrike
(265893,'ruRU','Дендарро',NULL,-201), -- Dendarro
(265895,'ruRU','Марука',NULL,-201), -- Maruke
(265896,'ruRU','Престарелый боевой кодо',NULL,-201), -- Elderly War Kodo
(265962,'ruRU','Сбежавшая овца',NULL,-201), -- Escaped Sheep
(266802,'ruRU','Тарк Горакс',NULL,-201), -- Thark Gorax
(266803,'ruRU','Квинтий Вейнворт',NULL,-201), -- Quintus Wainworth
(266861,'ruRU','Неланна Остроглаз','Интендант',-201), -- Nelanna Keeneye
(266886,'ruRU','Сломанный ветролет',NULL,-201), -- Ruined Flying Machine
(266887,'ruRU','Сломанная катапульта',NULL,-201), -- Ruined Catapult
(267097,'ruRU','Маэрион Телемахес',NULL,-201), -- Maerion Thaelemaches
(267109,'ruRU','Гальвинкуам Листволорд','Круг Кенария',-201), -- Galvinquam Leafsyre
(267113,'ruRU','Костозис','Дикий бог',-201), -- Marrosis
(267121,'ruRU','Ясиро',NULL,-201), -- Yashiro
(267125,'ruRU','Плотоядный глодатель',NULL,-201), -- Fleshflayer Ravener
(267158,'ruRU','Джереман','Дикий бог',-201), -- Jereman
(267227,'ruRU','Бурый ездовой кодо',NULL,-201), -- Brown Riding Kodo
(267439,'ruRU','Страж ужаса Заркул',NULL,-201), -- Doomguard Xarkul
(267525,'ruRU','Вижжик Пыльвижж',NULL,-201), -- Wizzik Dustfizz
(268044,'ruRU','Лорен Рейвенлок',NULL,-201), -- Loren Ravenlock
(268168,'ruRU','Лисбаэль Высокопарящая',NULL,-201), -- Lisbael Highfeather
(268606,'ruRU','Тера Шепот Сумрака',NULL,-201), -- Thera Duskwhisper
(268705,'ruRU','Ака''рай',NULL,-201), -- Aka'rai
(269057,'ruRU','Зеркальная Чешуя',NULL,-201), -- Mirrorscale
(269213,'ruRU','Злобоград',NULL,-201), -- Hailspite
(270094,'ruRU','Громосерд',NULL,-201), -- Stormheart
(270919,'ruRU','Угберт',NULL,-201), -- Ugbert
(272112,'ruRU','Куротель',NULL,-201), -- Kurothel
(273287,'ruRU','Тайлер Самуэльс',NULL,-201), -- Tyler Samuels
(274258,'ruRU','Громила Глубокого Шрама',NULL,-201), -- Deepscar Brute
(274776,'ruRU','Доктор Нимер',NULL,-201), -- Doctor Nimer
(274965,'ruRU','Защитник Стародревья из Альянса',NULL,-201), -- Elderwild Alliance Defender
(275055,'ruRU','Охранник Круговзора',NULL,-201), -- Everlook Enforcer
(275174,'ruRU','Жрец Черношипа','Культ Черношипа',-201), -- Blackthorne Priest
(275273,'ruRU','Брелинда Макфэрри',NULL,-201), -- Brelinda McFarry
(276595,'ruRU','Доминик Эно',NULL,-201), -- Dominik Eno
(277042,'ruRU','Теурен Темная Лоза','Парикмахер',-201), -- Teuren Vineshade
(277369,'ruRU','Брент Ардер',NULL,-201), -- Brenth Arder
(278305,'ruRU','Велициан','Дикий бог',-201); -- Velician

-- Подземелья, поля боя и прочие карты (1-100 из 123)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(222525,'ruRU','Патрульный из клана Ярости Горна',NULL,-201), -- Anvilrage Patrol
(222530,'ruRU','Бывалый путешественник',NULL,-201), -- Rugged Traveler
(222531,'ruRU','Потрепанная путешественница',NULL,-201), -- Ragged Traveler
(246020,'ruRU','Тень верховного мага',NULL,-201), -- Shade of the Archmage
(246297,'ruRU','Аметистовая крепость',NULL,-201), -- Violet Hold
(246600,'ruRU','Отзвук маны',NULL,-201), -- Mana Echo
(246664,'ruRU','Фрагментированный караульный',NULL,-201), -- Fragmented Sentry
(246668,'ruRU','Кирин-торский чародей',NULL,-201), -- Kirin Tor Wizard
(246683,'ruRU','Фантом маны',NULL,-201), -- Mana Phantom
(246754,'ruRU','Риум',NULL,-201), -- Rheaume
(246805,'ruRU','Кирин-торский чародей',NULL,-201), -- Kirin Tor Wizard
(246888,'ruRU','Волшебный элементаль',NULL,-201), -- Arcane Elemental
(246890,'ruRU','Чародейский манаментальчик',NULL,-201), -- Arcane Manaling
(246893,'ruRU','Чародейский манаментальчик',NULL,-201), -- Arcane Manaling
(247001,'ruRU','Насыщенный осколок',NULL,-201), -- Saturated Remnant
(247003,'ruRU','Ищущий осколок',NULL,-201), -- Seeking Remnant
(247016,'ruRU','Зачарованный древень',NULL,-201), -- Suffused Treant
(247195,'ruRU','Сухозев',NULL,-201), -- Withermaw
(247198,'ruRU','Костерыл Несломленный',NULL,-201), -- Bonesnout the Unbroken
(247206,'ruRU','Бесаан Бесноватый',NULL,-201), -- Impaan the Imprisoner
(247207,'ruRU','Исполин из клана Черночревов',NULL,-201), -- Blackmaw Behemoth
(247209,'ruRU','Старейшина-шаман Кровогрив',NULL,-201), -- Elder Shaman Bloodmane
(247234,'ruRU','Варрокс Мутное Копыто',NULL,-201), -- Varrox Bleakhoof
(247235,'ruRU','Подчинитель из племени Легаши',NULL,-201), -- Legashi Subjugator
(247237,'ruRU','Берсерк из клана Черночревов',NULL,-201), -- Blackmaw Berserker
(247248,'ruRU','Призыватель из племени Легаши',NULL,-201), -- Legashi Summoner
(247996,'ruRU','Когберт',NULL,-201), -- Clawbert
(248765,'ruRU','Старейшина Шипохруст',NULL,-201), -- Elder Bramblesnap
(249717,'ruRU','Плотоядный плеточник',NULL,-201), -- Flesh-Eating Lasher
(250023,'ruRU','Раб из клана Черночревов',NULL,-201), -- Blackmaw Thrall
(250027,'ruRU','Охотник за головами из клана Черночревов',NULL,-201), -- Blackmaw Headhunter
(250034,'ruRU','Паутинный матриарх',NULL,-201), -- Tunnelweb Matriarch
(250187,'ruRU','Бешеный кровоклык',NULL,-201), -- Bladetooth Frenzy
(250621,'ruRU','Кадавр',NULL,-201), -- Cadaver
(253201,'ruRU','Титанозавр',NULL,-201), -- Titanosaur
(254856,'ruRU','Злой фолиант',NULL,-201), -- Angry Tome
(255066,'ruRU','Павший маг',NULL,-201), -- Fallen Mage
(255071,'ruRU','Сточное исчадие',NULL,-201), -- Sewer Fiend
(255262,'ruRU','Капеллан из Алькаца',NULL,-201), -- Alcaz Chaplain
(255271,'ruRU','Искатель истины из Братства Справедливости',NULL,-201), -- Defias Truthfinder
(255276,'ruRU','Наемник из Братства Справедливости',NULL,-201), -- Defias Mercenary
(255309,'ruRU','Охотник за головами из Братства Справедливости',NULL,-201), -- Defias Bounty Hunter
(255347,'ruRU','Убийца из племени Легаши',NULL,-201), -- Legashi Slayer
(255364,'ruRU','Чародей-отступник',NULL,-201), -- Renegade Conjurer
(255366,'ruRU','Раскаленный прислужник',NULL,-201), -- Molten Servitor
(255373,'ruRU','Зачаровывательница из клана Страшаз',NULL,-201), -- Strashaz Enchantress
(255377,'ruRU','Тюремщик из Алькаца',NULL,-201), -- Alcaz Jailer
(255391,'ruRU','Надзиратель Рекс',NULL,-201), -- Overseer Wrex
(255394,'ruRU','Воитель из клана Черночревов',NULL,-201), -- Blackmaw Champion
(255995,'ruRU','Солдат из клана Страшаз',NULL,-201), -- Strashaz Soldier
(255997,'ruRU','Повелительница приливов Ка''засс',NULL,-201), -- Tidemistress Ca'zass
(256028,'ruRU','Заблудший',NULL,-201), -- The Lost One
(256236,'ruRU','Дознаватель',NULL,-201), -- The Questioner
(257016,'ruRU','Катерина Чистильщица',NULL,-201), -- Katerina the Cleaner
(257885,'ruRU','Крол''докский центурион',NULL,-201), -- Krol'dok Centurion
(257888,'ruRU','Крол''докский шаман',NULL,-201), -- Krol'dok Shaman
(257900,'ruRU','Пленник из стаи Красногорья',NULL,-201), -- Redridge Prisoner
(258038,'ruRU','Хулиган из стаи Темношкуров',NULL,-201), -- Shadowhide Bully
(258040,'ruRU','Насылатель проклятий из стаи Темношкуров',NULL,-201), -- Shadowhide Curseweaver
(258042,'ruRU','Сумеречный рубака',NULL,-201), -- Twilight Grunt
(258102,'ruRU','Сумеречный загонщик',NULL,-201), -- Twilight Outrider
(258104,'ruRU','Сумеречный лейтенант',NULL,-201), -- Twilight Lieutenant
(258152,'ruRU','Гарпунщик из клана Черночревов',NULL,-201), -- Blackmaw Spearfisher
(258264,'ruRU','Порочный совух',NULL,-201), -- Depraved Owlbeast
(258329,'ruRU','Раздувшийся гризли',NULL,-201), -- Bloated Grizzly
(258516,'ruRU','Друид из клана Черночревов',NULL,-201), -- Blackmaw Druid
(258668,'ruRU','Ритуалист из племени Легаши',NULL,-201), -- Legashi Ritualist
(258687,'ruRU','Крол''докский громила',NULL,-201), -- Krol'dok Brute
(258792,'ruRU','Восставший часовой',NULL,-201), -- Risen Sentry
(258797,'ruRU','Герой глубин',NULL,-201), -- Champion of the Deep
(258799,'ruRU','Исследователь из клана Соленой Чешуи',NULL,-201), -- Brinescale Explorer
(258804,'ruRU','Колдунья из клана Соленой Чешуи',NULL,-201), -- Brinescale Sorceress
(258818,'ruRU','Пучинный ползун',NULL,-201), -- Chasm Crawler
(258849,'ruRU','Грязекоп из племени Соленой Чешуи',NULL,-201), -- Saltscale Muckdweller
(258897,'ruRU','Макрура-щелкун',NULL,-201), -- Makrura Snapper
(258905,'ruRU','Зул''алай',NULL,-201), -- Zul'Alai
(258924,'ruRU','Вар''така',NULL,-201), -- Var'Taka
(258964,'ruRU','Нар''гурк','Осквернитель',-201), -- Nar'gurk
(258966,'ruRU','Рабомучитель Грокс',NULL,-201), -- Slavecrusher Grox
(258968,'ruRU','Властитель Магг',NULL,-201), -- Overlord Mugg
(258972,'ruRU','Сумеречный командир Зармок',NULL,-201), -- Twilight Commander Zarmok
(259281,'ruRU','Военачальница Ашка',NULL,-201), -- War Handler Ashka
(259283,'ruRU','Рычеклык',NULL,-201), -- Snarlfang
(259285,'ruRU','Страховой',NULL,-201), -- Terrorhowl
(259979,'ruRU','Убийца из шайки Солевидцев',NULL,-201), -- Saltseer Murderer
(259981,'ruRU','Сектант из шайки Солевидцев',NULL,-201), -- Saltseer Cultist
(259987,'ruRU','Изверг из шайки Солевидцев',NULL,-201), -- Saltseer Manhunter
(260042,'ruRU','Капитан Морожад',NULL,-201), -- Captain Dreadrise
(260096,'ruRU','Жрица из клана Соленой Чешуи',NULL,-201), -- Brinescale Priestess
(260202,'ruRU','Живая Смерть',NULL,-201), -- Deathless Marrow
(260243,'ruRU','Мин''лот-Змей',NULL,-201), -- Min'loth the Serpent
(260353,'ruRU','Коронер из шайки Солевидцев',NULL,-201), -- Saltseer Coroner
(260386,'ruRU','Командир Фолкар','Кор''кронский гвардеец',-201), -- Commander Folkar
(261786,'ruRU','Сталешкурый равазавр',NULL,-201), -- Ironhide Ravasaur
(261809,'ruRU','Нанайя',NULL,-201), -- Nanaya
(261812,'ruRU','Громокопыт',NULL,-201), -- Thunderhoof
(261813,'ruRU','Ядогорб',NULL,-201), -- Venomridge
(261993,'ruRU','Король Оп',NULL,-201), -- King Op
(262065,'ruRU','Ездовой волк',NULL,-201), -- Riding Wolf
(262067,'ruRU','Сумеречный батрак',NULL,-201); -- Twilight Peon

-- Подземелья, поля боя и прочие карты (101-123 из 123)
INSERT IGNORE INTO `creature_template_locale` (`entry`,`locale`,`Name`,`Title`,`VerifiedBuild`) VALUES
(262383,'ruRU','Акула Черного Копья',NULL,-201), -- Darkspear Shark
(263072,'ruRU','Пиранья',NULL,-201), -- Piranha
(263196,'ruRU','Нечестивый некромант',NULL,-201), -- Profane Necromancer
(263742,'ruRU','Зин''ака',NULL,-201), -- Zin'aka
(263899,'ruRU','Неумирающее подношение',NULL,-201), -- Undying Offering
(264770,'ruRU','Каменщик Коннери',NULL,-201), -- Mason Connery
(264773,'ruRU','Босс Туф',NULL,-201), -- Bossman Toof
(268300,'ruRU','Безмозглый проглот',NULL,-201), -- Mindless Gorger
(268321,'ruRU','Укрощенный элементаль',NULL,-201), -- Bound Elemental
(268462,'ruRU','Насыщенная маной бешенка',NULL,-201), -- Mana-Rich Frenzy
(268476,'ruRU','Неумирающий колдун',NULL,-201), -- Deathless Sorcerer
(268478,'ruRU','Неумирающий страж',NULL,-201), -- Deathless Guardian
(268731,'ruRU','Джако Бойе',NULL,-201), -- Jacko Boie
(268743,'ruRU','Рекси Меднохватьс',NULL,-201), -- Rexxie Copperclutch
(268834,'ruRU','Бешеный кровосос',NULL,-201), -- Bloodstarved Frenzy
(268864,'ruRU','Разносчик чумы из племени Легаши',NULL,-201), -- Legashi Plaguebringer
(268865,'ruRU','Зараженный роевик',NULL,-201), -- Festering Swarmer
(269104,'ruRU','Осененный луной странник',NULL,-201), -- Moontouched Wanderer
(269134,'ruRU','Некромант из Кирин-Тора',NULL,-201), -- Kirin Tor Necromancer
(269280,'ruRU','Кирин-торский чародей',NULL,-201), -- Kirin Tor Wizard
(269475,'ruRU','Фантом маны',NULL,-201), -- Mana Phantom
(277474,'ruRU','Приверженец из клана Черночревов',NULL,-201), -- Blackmaw Devotee
(277860,'ruRU','Древний кроколиск',NULL,-201); -- Ancient Crocolisk
