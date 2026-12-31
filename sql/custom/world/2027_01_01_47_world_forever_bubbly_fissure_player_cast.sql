-- Forever #409: «Бурлящая расщелина» не даёт воздух («Испытание морского льва», и в любых водоёмах).
-- Причина. Ловушки воздуха (тип 6, заклинание «Пузыри воздуха» 17775) кастуют его от самого объекта. У 17775 эффект
-- 35 (аура на группу в области), цели 22/15. SpellMgr при загрузке переписывает такие эффекты: «Area auras may not
-- target area (they're self cast)» (SpellMgr.cpp, LoadSpellInfoCorrections), цель становится TARGET_UNIT_CASTER.
-- Каст от объекта попадает в сам объект (Spell::SelectImplicitCasterObjectTargets -> AddGOTarget), игрок ауру не получает.
-- Поэтому не помогли ни связка расщелины 177524 с ловушкой 176744 (2026_12_31_01), ни фракция 14 (2026_12_31_07).
-- Правка. Поле ловушки playerCast (Data16): ядро (GameObject::Update, GO_ACTIVATED) даёт игроку, который подплыл,
-- скастовать 17775 на себя триггерно. Цель «кастующий» = игрок, аура дыхания под водой (82) на 4 с, ловушка повторяет
-- каждые 4 с, пока игрок в радиусе 8 м.
-- У сундука Орды в Нефтяном болоте (177794, Степи 56.6 8.3) у видимых пузырей 3740 (тип 2) ловушки воздуха нет ни в каких
-- данных (наши, 3.3.5, 1.12). Ставим туда такую же невидимую ловушку 176744.
-- Повторный прогон безвреден.
-- Откат: UPDATE gameobject_template SET Data16=0 WHERE type=6 AND Data3=17775;
--        DELETE FROM gameobject WHERE guid=48409001 AND id=176744;
SET NAMES utf8mb4;

UPDATE `gameobject_template` SET `Data16`=1 WHERE `type`=6 AND `Data3`=17775 AND `Data16`=0;

INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnDifficulties`,`phaseUseFlags`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`StringId`,`VerifiedBuild`)
SELECT 48409001,176744,1,0,0,'0',0,0,0,-1,1051.41,-3111.54,71.1984,0,0,0,0,1,10,100,1,'',NULL,0 FROM DUAL
    WHERE NOT EXISTS (SELECT 1 FROM `gameobject` WHERE `guid`=48409001)
      AND NOT EXISTS (SELECT 1 FROM (SELECT `guid` FROM `gameobject` WHERE `id`=176744 AND `map`=1
                      AND ABS(`position_x`-1051.41)<5 AND ABS(`position_y`+3111.54)<5) `x`);
