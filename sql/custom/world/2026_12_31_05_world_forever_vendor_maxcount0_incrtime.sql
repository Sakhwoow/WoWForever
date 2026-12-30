SET NAMES utf8mb4;
-- Forever #415: у Лорелеи Песни Зимы (12022, Лунная поляна) нет в продаже «Формулы: рунический арканитовый жезл» (16243).
-- Причина: файл 2026_10_20_01_world_forever_actual_sniff_11_old_npc_vendor.sql по снифам официального сервера
-- сделал 19 товаров неограниченными (maxcount = 0), а время восстановления запаса (incrtime) оставил прежним.
-- Ядро считает пару maxcount = 0 и incrtime <> 0 ошибкой и при загрузке выбрасывает товар
-- (ObjectMgr::IsVendorItemValid, DBErrors.log «has `maxcount`=0 for item ... but `incrtime`<>0, ignore»).
-- Исправление: incrtime = 0 у этих 19 строк, товар продаётся без ограничения, как на официальном сервере.
-- Повторный запуск ничего не меняет (условие incrtime > 0).
-- Откат: UPDATE с прежними incrtime из списка ниже (2700, 7200, 10800, 600, 3600).
UPDATE `npc_vendor` SET `incrtime` = 0
WHERE `type` = 1 AND `ExtendedCost` = 0 AND `maxcount` = 0 AND `incrtime` > 0 AND (`entry`, `item`) IN (
  (1313, 9301),   -- Maria Lumere, incrtime было 2700
  (1347, 6274),   -- Alexandra Bolero, 7200
  (1347, 10325),  -- Alexandra Bolero, 7200
  (3356, 12162),  -- Sumi, 7200
  (3413, 16041),  -- Sovik, 10800
  (3413, 16042),  -- Sovik, 10800
  (3413, 18647),  -- Sovik, 600
  (4561, 16217),  -- Daniel Bartlett, 7200
  (4577, 5772),   -- Millie Gregorian, 7200
  (4577, 6275),   -- Millie Gregorian, 3600
  (4577, 10321),  -- Millie Gregorian, 3600
  (4577, 10323),  -- Millie Gregorian, 3600
  (4577, 10326),  -- Millie Gregorian, 3600
  (4589, 7451),   -- Joseph Moore, 7200
  (4610, 9301),   -- Algernon, 2700
  (4610, 13477),  -- Algernon, 2700
  (4617, 6342),   -- Thaddeus Webb, 7200
  (12022, 14483), -- Lorelae Wintersong, 7200
  (12022, 16243)  -- Lorelae Wintersong, 7200
);
