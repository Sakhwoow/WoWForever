-- Forever: тикет форума 912, квест 92528 «Среди верующих» (21.12.2026).
-- Пункт меню шкафа 254128 (Фалаат, остров Зефир) «Спрятаться за шкафом» из снифа имеет OptionNpc=0 (обычная реплика),
-- а ядро запускает SpellClick (заклинание 1261177, npc_spellclick_spells) только при OptionNpc=15 (GossipOptionNpc::Spellclick).
SET NAMES utf8mb4;
UPDATE gossip_menu_option SET OptionNpc=15 WHERE MenuID=41095 AND OptionID=0 AND OptionNpc=0;
