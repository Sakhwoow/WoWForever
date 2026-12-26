SET NAMES utf8mb4;
-- Forever: заявка #241 (27.12.2026). Агат маны (5514) на панели серый и с цифрой 0, хотя лежит в сумке и срабатывает.
-- Заряд на сервере верный (-1, ячейка 1, как у всех самоцветов), DB2 сервера и клиента совпадают. Единственное отличие агата в Item.db2:
-- класс 4 (броня), подкласс 0, тогда как цитрин 5513, рубин 8007, изумруд 8008 и камни здоровья имеют класс 0, подкласс 8.
-- Пробная правка: даём агату класс 0, подкласс 8, остальные поля записи Item как в DB2 (Material 1, значок 134104, звуки 24).
-- Причина на клиенте не доказана, правка обратимая. Действует после перезапуска мира (клиент получает запись при входе).
-- Откат: DELETE FROM `item` WHERE `ID`=5514 AND `VerifiedBuild`=71542; DELETE FROM `hotfix_data` WHERE `Id`=98760241; и перезапуск.
DELETE FROM `item` WHERE `ID` = 5514;
INSERT INTO `item` (`ID`,`ClassID`,`SubclassID`,`Material`,`InventoryType`,`SheatheType`,`ItemPetFoodID`,`SoundOverrideSubclassID`,`IconFileDataID`,`ItemGroupSoundsID`,`ContentTuningID`,`ModifiedCraftingReagentItemID`,`Unknown1200`,`CraftingQualityID`,`ItemSquishEraID`,`RecraftReagentCountPercentage`,`OrderSource`,`VerifiedBuild`) VALUES
(5514,0,8,1,0,0,0,-1,134104,24,0,0,0,0,0,0,0,71542);
DELETE FROM `hotfix_data` WHERE `TableHash` = 1344507586 AND `RecordId` = 5514;
INSERT INTO `hotfix_data` (`Id`,`UniqueId`,`TableHash`,`RecordId`,`Status`,`VerifiedBuild`) VALUES
(98760241,987600241,1344507586,5514,1,71542);
