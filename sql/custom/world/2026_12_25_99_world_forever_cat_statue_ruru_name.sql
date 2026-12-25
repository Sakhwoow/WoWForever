SET NAMES utf8mb4;
-- Статуя кошки (объект 673394, два спавна, задание 98342) подписана по-английски, замечено при разборе доски #171.
-- Официального названия не нашли (wowhead объект не знает); взято из названия задания 98342 «Дух Великой Кошки».
-- Откат: DELETE FROM gameobject_template_locale WHERE locale='ruRU' AND VerifiedBuild=-171;
INSERT IGNORE INTO `gameobject_template_locale` (`entry`, `locale`, `name`, `VerifiedBuild`) VALUES
(673394, 'ruRU', 'Статуя духа Великой Кошки', -171);
