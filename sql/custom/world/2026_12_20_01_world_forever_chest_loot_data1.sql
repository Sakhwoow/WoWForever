SET NAMES utf8mb4;

-- Сундуки-объекты, у которых лут добавлен в gameobject_loot_template под ID самого объекта (Entry = entry),
-- а ядро берёт лут из gameobject_template.Data1 (chest.chestLoot) и там пусто (или Data1 = 0).
-- Из-за этого объекты открываются пустыми, у них нет курсора взаимодействия, а квесты не завершить:
--   694855 Overgrown Duskweed   -> квест 99130 «Заманчивое предложение» (предмет 286214)
--   694785 Junk Pile            -> квест 99143 «Бутылки и безделушки» (предмет 286209)
--   562103/562105/562106 Waterlogged Saw/Axe/Toolbox -> квест 91733 «Downstream»
--   562114 Mining Tools         -> квест 91732 «Good Steel»
--   672821/673093/673094 Relic of the Fang/Claw/Silent Shadow (Data1 = 0) -> квесты 98342, 98396, 98404 «The Great Cat Spirit»
--   386691/386759 Library Book  -> квесты 79091, 79092
-- Правка: Data1 = entry только там, где строки лута лежат под entry, а под текущим Data1 строк лута нет.
-- Идемпотентно: после первого прогона Data1 = entry и условие больше не срабатывает.

UPDATE `gameobject_template` SET `Data1` = `entry`
WHERE `entry` IN (694855, 694785, 562103, 562105, 562106, 562114, 672821, 673093, 673094, 386691, 386759)
  AND `type` = 3
  AND `Data1` <> `entry`
  AND EXISTS (SELECT 1 FROM `gameobject_loot_template` l WHERE l.`Entry` = `gameobject_template`.`entry`)
  AND NOT EXISTS (SELECT 1 FROM `gameobject_loot_template` x WHERE x.`Entry` = `gameobject_template`.`Data1`);
