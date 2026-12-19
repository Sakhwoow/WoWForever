SET NAMES utf8mb4;

-- Стальгорн, тронный зал: NPC Делиана (Deliana) заспавнена дважды на одном месте.
-- Старый спавн: guid 20302422, entry 16013 (VerifiedBuild 0). Новый: guid 21500019, entry 230319 (build 70425).
-- Оставляем новый (текущая версия, у него актуальные квесты 84147-84202 и 97447-97450 для всех рас),
-- старый спавн удаляем только если рядом есть новый. Шаблон creature_template 16013 не трогаем.

DELETE c FROM `creature` c
JOIN `creature` n ON n.`guid` = 21500019 AND n.`id` = 230319 AND n.`map` = c.`map`
  AND ABS(n.`position_x` - c.`position_x`) < 1 AND ABS(n.`position_y` - c.`position_y`) < 1
WHERE c.`guid` = 20302422 AND c.`id` = 16013;

-- Два квеста, которые давала только старая Делиана (Альянс), у новой нет: переносим, чтобы не потерять.
-- 8922 «A Supernatural Device», 8929 «In Search of Anthion» (у Орды их выдаёт 230317).
INSERT IGNORE INTO `creature_queststarter` (`id`, `quest`, `VerifiedBuild`) VALUES
(230319, 8922, 0),
(230319, 8929, 0);
