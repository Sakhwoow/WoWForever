-- Personal XP rate (.xp rate) now takes fractional values 0.5..5 (scripts/World/xp_rate.cpp): `rate` holds hundredths (250 = x2.5).
-- Old rows hold whole numbers 2..5 and become 200..500. Safe to run again (new values are never below 50).
ALTER TABLE `character_xp_rate` MODIFY `rate` smallint unsigned NOT NULL COMMENT 'experience multiplier in hundredths, 50..500';
UPDATE `character_xp_rate` SET `rate` = `rate` * 100 WHERE `rate` < 50;
