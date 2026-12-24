SET NAMES utf8mb4;
-- Квест паладина 99187 The Reliquary of Tyr (Реликварий Тира), Логово Черночревов (карта 2974), доска #213 (25.12.2026).
-- Предмет 286415 нужен только этому квесту и падает только с Elder Shaman Bloodmane (247209), шанс стоял 1.82 процента.
-- Это оценка из 2026_11_20_81 по счётчику Wowhead (3 из 165 убийств), а в убийства входят все, у кого задания нет,
-- поэтому для квестовой добычи такая доля ничего не значит: паладин с заданием почти никогда предмет не получал.
-- Остальные квестовые предметы боссов этого подземелья (249692, 249696, 249697, 276893) падают всегда, пока задание взято.
-- Ставим так же 100 процентов (INFERRED). QuestRequired=1 не меняется: без задания предмет не выпадает.
-- Безопасно запускать повторно.
-- Откат:
--   UPDATE `creature_loot_template` SET `Chance`=1.82, `Comment`='Wowhead WoW Forever 3/165 est'
--   WHERE `Entry`=247209 AND `ItemType`=0 AND `Item`=286415;
UPDATE `creature_loot_template`
SET `Chance`=100, `Comment`='Elder Shaman Bloodmane: Reliquary of Tyr (quest 99187), every kill while on the quest (INFERRED, was 1.82)'
WHERE `Entry`=247209 AND `ItemType`=0 AND `Item`=286415;
