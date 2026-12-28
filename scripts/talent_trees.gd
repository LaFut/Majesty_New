extends RefCounted
## Данные деревьев навыков по типам гоблинов и агрегатор эффектов (P1).
## Не меняет старые ветки талантов (TALENT_BRANCHES) — они остаются fallback-системой.

const TYPE_KEYS := ["peon", "carrier", "warrior", "gatherer", "archer", "drummer"]

const TREES := {
	"peon": {
		"name_ru": "Пеон",
		"branches": [
			{"id": "learning", "name_ru": "Ученик", "nodes": [
				{"id": "peon_quick_learner", "name": "Быстрый ученик", "level": 2, "cost": 1, "req": [], "desc": "+25% опыта за действия", "fx": {"exp_mult": 0.25}},
				{"id": "peon_adaptable", "name": "Адаптивный", "level": 3, "cost": 1, "req": ["peon_quick_learner"], "desc": "+15% ко всем склонностям", "fx": {"aptitude_mult": 0.15}},
				{"id": "peon_eager", "name": "Ретивый", "level": 5, "cost": 2, "req": ["peon_adaptable"], "desc": "+10% скорости, +5% урона", "fx": {"speed_mult": 0.10, "dmg_mult": 0.05}},
				{"id": "peon_versatile", "name": "Разносторонний", "level": 8, "cost": 3, "req": ["peon_eager", "peon_survival_instinct", "peon_team_player"], "desc": "+10 HP, +5% урона/скорости, +10% опыта", "fx": {"hp_flat": 10.0, "dmg_mult": 0.05, "speed_mult": 0.05, "exp_mult": 0.10}},
				{"id": "peon_chosen", "name": "Избранник", "level": 9, "cost": 3, "req": ["peon_versatile"], "desc": "+20% опыта, +10% к склонностям", "fx": {"exp_mult": 0.20, "aptitude_mult": 0.10}},
			]},
			{"id": "toughness", "name_ru": "Стойкость", "nodes": [
				{"id": "peon_resilient", "name": "Живучий", "level": 3, "cost": 1, "req": [], "desc": "+15 HP, +1 броня", "fx": {"hp_flat": 15.0, "armor": 1}},
				{"id": "peon_survival_instinct", "name": "Инстинкт выживания", "level": 6, "cost": 2, "req": ["peon_resilient"], "desc": "+20% регенерации, −15% урона при HP < 40%", "fx": {"regen_mult": 0.20, "low_hp_dr": 0.15}},
			]},
			{"id": "work", "name_ru": "Трудолюбие", "nodes": [
				{"id": "peon_work_ethic", "name": "Трудолюбие", "level": 4, "cost": 1, "req": [], "desc": "−20% расход мотивации при переноске", "fx": {"carry_drain_mult": -0.20}},
				{"id": "peon_team_player", "name": "Командный игрок", "level": 6, "cost": 2, "req": ["peon_work_ethic"], "desc": "+10% опыта, −10% расхода мотивации при переноске", "fx": {"carry_drain_mult": -0.10, "exp_mult": 0.10}},
			]},
		],
	},
	"carrier": {
		"name_ru": "Носильщик",
		"branches": [
			{"id": "wall", "name_ru": "Стена", "nodes": [
				{"id": "carrier_sturdy", "name": "Крепкий", "level": 2, "cost": 1, "req": [], "desc": "+10 HP, +1 броня", "fx": {"hp_flat": 10.0, "armor": 1}},
				{"id": "carrier_thick_hide", "name": "Толстая шкура", "level": 5, "cost": 2, "req": ["carrier_sturdy"], "desc": "+20 HP, +2 броня", "fx": {"hp_flat": 20.0, "armor": 2}},
				{"id": "carrier_unyielding", "name": "Неуступчивый", "level": 6, "cost": 2, "req": ["carrier_iron_will", "carrier_thick_hide"], "desc": "−25% урона при HP < 40%, не убегает с носилок", "fx": {"low_hp_dr": 0.25}},
				{"id": "carrier_team_anchor", "name": "Опора отряда", "level": 7, "cost": 2, "req": ["carrier_unyielding"], "desc": "+15% восстановления мотивации в ауре", "fx": {"aura_motiv_mult": 0.15}},
				{"id": "carrier_burden_master", "name": "Мастер ноши", "level": 8, "cost": 3, "req": ["carrier_unyielding"], "desc": "+20% опыта, −15% расхода мотивации при переноске", "fx": {"exp_mult": 0.20, "carry_drain_mult": -0.15}},
				{"id": "carrier_last_stand", "name": "Последний рубеж", "level": 9, "cost": 3, "req": ["carrier_burden_master"], "desc": "HP < 50%: +20% урона; +2 брони", "fx": {"low_hp_dmg_mult": 0.20, "armor": 2}},
			]},
			{"id": "logistics", "name_ru": "Логистика", "nodes": [
				{"id": "carrier_steady_pace", "name": "Ровный шаг", "level": 3, "cost": 1, "req": [], "desc": "−10% расхода мотивации при переноске", "fx": {"carry_drain_mult": -0.10}},
				{"id": "carrier_mule", "name": "Вьючный", "level": 4, "cost": 1, "req": ["carrier_steady_pace"], "desc": "+25% восстановления мотивации от барабана", "fx": {"carry_recover_mult": 0.25}},
				{"id": "carrier_iron_will", "name": "Железная воля", "level": 5, "cost": 2, "req": ["carrier_mule"], "desc": "Мотивация не падает ниже 15 при переноске", "fx": {"carry_motivation_floor": 15.0}},
			]},
			{"id": "mastery", "name_ru": "Мастерство", "nodes": [
				{"id": "carrier_fortress", "name": "Крепость", "level": 10, "cost": 3, "req": ["carrier_last_stand"], "desc": "+25 HP, +2 брони, +10% урона", "fx": {"hp_flat": 25.0, "armor": 2, "dmg_mult": 0.10}},
				{"id": "carrier_marathon", "name": "Марафон", "level": 12, "cost": 3, "req": ["carrier_fortress"], "desc": "−20% расход мотивации, +20% восстановления в ауре, +10% скорости", "fx": {"carry_drain_mult": -0.20, "carry_recover_mult": 0.20, "speed_mult": 0.10}},
				{"id": "carrier_unstoppable", "name": "Несокрушимый", "level": 14, "cost": 3, "req": ["carrier_marathon"], "desc": "+20 HP, −20% урона при HP < 40%", "fx": {"hp_flat": 20.0, "low_hp_dr": 0.20}},
				{"id": "carrier_titan", "name": "Титановая ноша", "level": 16, "cost": 3, "req": ["carrier_unstoppable"], "desc": "+30 HP, +2 брони, −15% расход мотивации", "fx": {"hp_flat": 30.0, "armor": 2, "carry_drain_mult": -0.15}},
			]},
		],
	},
	"warrior": {
		"name_ru": "Воин",
		"branches": [
			{"id": "strength", "name_ru": "Сила", "nodes": [
				{"id": "warrior_fierce", "name": "Свирепый", "level": 2, "cost": 1, "req": [], "desc": "+15% урона в ближнем бою", "fx": {"dmg_mult": 0.15}},
				{"id": "warrior_reckless", "name": "Безрассудный", "level": 4, "cost": 2, "req": ["warrior_fierce"], "desc": "+25% урона, +10% получаемого урона", "fx": {"dmg_mult": 0.25, "dmg_taken_mult": 0.10}},
				{"id": "warrior_cleave", "name": "Рассечение", "level": 6, "cost": 2, "req": ["warrior_reckless"], "desc": "Атаки по монстрам задевают врагов в 30 px (50% урона)", "fx": {"cleave": 0.50, "cleave_radius": 30.0}},
				{"id": "warrior_bloodthirst", "name": "Кровожадность", "level": 8, "cost": 3, "req": ["warrior_cleave"], "desc": "+5% урона за убийство (до +30%, сброс 10 с)", "fx": {"bloodthirst": 1.0}},
			]},
			{"id": "defense", "name_ru": "Защита", "nodes": [
				{"id": "warrior_tough", "name": "Крепкий", "level": 2, "cost": 1, "req": [], "desc": "+15 HP, +1 броня", "fx": {"hp_flat": 15.0, "armor": 1}},
				{"id": "warrior_steadfast", "name": "Стойкий", "level": 4, "cost": 2, "req": ["warrior_tough"], "desc": "−15% урона при HP > 60%", "fx": {"high_hp_dr": 0.15}},
				{"id": "warrior_retaliate", "name": "Возмездие", "level": 6, "cost": 2, "req": ["warrior_steadfast"], "desc": "+20% урона при HP < 50%", "fx": {"low_hp_dmg_mult": 0.20}},
				{"id": "warrior_unbreakable", "name": "Несокрушимый", "level": 8, "cost": 3, "req": ["warrior_retaliate"], "desc": "HP < 50%: +20% урона; HP < 40%: −20% получаемого урона; HP < 30%: не убегает", "fx": {"low_hp_dmg_mult": 0.20, "low_hp_dr": 0.20, "no_flee_low": 1.0}},
			]},
			{"id": "tactics", "name_ru": "Тактика", "nodes": [
				{"id": "warrior_intimidate", "name": "Устрашение", "level": 5, "cost": 2, "req": ["warrior_fierce", "warrior_tough"], "desc": "−10% получаемого урона", "fx": {"dmg_taken_mult": -0.10}},
				{"id": "warrior_intercept", "name": "Перехват", "level": 7, "cost": 2, "req": ["warrior_intimidate"], "desc": "+20% урона по врагам, которые нацелились на короля", "fx": {"defend_dmg_mult": 0.20}},
			]},
			{"id": "mastery", "name_ru": "Мастерство", "nodes": [
				{"id": "warrior_warlord", "name": "Закалённый рубака", "level": 10, "cost": 3, "req": ["warrior_cleave", "warrior_retaliate"], "desc": "+12% урона, +10% HP, +1 броня", "fx": {"dmg_mult": 0.12, "hp_mult": 0.10, "armor": 1}},
				{"id": "warrior_cruel", "name": "Жестокий", "level": 12, "cost": 3, "req": ["warrior_warlord"], "desc": "15% шанс крита (×2.5), +25% урона по логовам", "fx": {"crit_chance": 0.15, "crit_extra_mult": 0.5, "siege_dmg_mult": 0.25}},
				{"id": "warrior_berserk_rage", "name": "Ярость берсерка", "level": 14, "cost": 3, "req": ["warrior_cruel"], "desc": "HP < 50%: +20% урона, +10% скорости", "fx": {"low_hp_dmg_mult": 0.20, "speed_mult": 0.10}},
				{"id": "warrior_legend", "name": "Военный вождь", "level": 16, "cost": 3, "req": ["warrior_berserk_rage"], "desc": "+15% урона, +20 HP, +20% регенерации", "fx": {"dmg_mult": 0.15, "hp_flat": 20.0, "regen_mult": 0.20}},
			]},
		],
	},
	"gatherer": {
		"name_ru": "Собиратель",
		"branches": [
			{"id": "gather", "name_ru": "Сбор", "nodes": [
				{"id": "gatherer_keen_eye", "name": "Зоркий глаз", "level": 2, "cost": 1, "req": [], "desc": "+20% золота с находок", "fx": {"gather_gold_mult": 0.20}},
				{"id": "gatherer_prospector", "name": "Старатель", "level": 4, "cost": 2, "req": ["gatherer_keen_eye"], "desc": "+30% золота, +25% опыта за сбор", "fx": {"gather_gold_mult": 0.30, "gather_exp_mult": 0.25}},
				{"id": "gatherer_treasure_sense", "name": "Чуйка на сокровища", "level": 6, "cost": 2, "req": ["gatherer_prospector"], "desc": "+15% золота с находок", "fx": {"gather_gold_mult": 0.15}},
			]},
			{"id": "mobility", "name_ru": "Мобильность", "nodes": [
				{"id": "gatherer_nimble", "name": "Ловкий", "level": 2, "cost": 1, "req": [], "desc": "+15% скорости", "fx": {"speed_mult": 0.15}},
				{"id": "gatherer_scout", "name": "Разведчик", "level": 4, "cost": 2, "req": ["gatherer_nimble"], "desc": "+20% скорости, +10% опыта", "fx": {"speed_mult": 0.20, "exp_mult": 0.10}},
				{"id": "gatherer_pathfinder", "name": "Следопыт", "level": 6, "cost": 2, "req": ["gatherer_scout"], "desc": "+30% скорости, −20% урона при побеге", "fx": {"speed_mult": 0.30, "flee_dr": 0.20}},
			]},
			{"id": "defense", "name_ru": "Защита", "nodes": [
				{"id": "gatherer_self_reliant", "name": "Самостоятельный", "level": 5, "cost": 2, "req": ["gatherer_keen_eye", "gatherer_nimble"], "desc": "+20 HP, +1 броня, +15% внебоевой регенерации", "fx": {"hp_flat": 20.0, "armor": 1, "regen_mult": 0.15}},
				{"id": "gatherer_evasive", "name": "Увертливый", "level": 7, "cost": 2, "req": ["gatherer_self_reliant"], "desc": "+25% шанс уклонения от атаки", "fx": {"dodge_chance": 0.25}},
				{"id": "gatherer_resourceful", "name": "Находчивый", "level": 9, "cost": 3, "req": ["gatherer_treasure_sense", "gatherer_pathfinder", "gatherer_evasive"], "desc": "+40% золота, +30% скорости, +2 брони", "fx": {"gather_gold_mult": 0.40, "speed_mult": 0.30, "armor": 2}},
			]},
			{"id": "mastery", "name_ru": "Мастерство", "nodes": [
				{"id": "gatherer_merchant", "name": "Торговец", "level": 10, "cost": 3, "req": ["gatherer_treasure_sense", "gatherer_pathfinder"], "desc": "+30% золота, +10% скорости", "fx": {"gather_gold_mult": 0.30, "speed_mult": 0.10}},
				{"id": "gatherer_explorer", "name": "Исследователь", "level": 12, "cost": 3, "req": ["gatherer_merchant"], "desc": "+15% скорости, −20% урона при побеге, +20% опыта за сбор", "fx": {"speed_mult": 0.15, "flee_dr": 0.20, "gather_exp_mult": 0.20}},
				{"id": "gatherer_golden_touch", "name": "Золотое касание", "level": 14, "cost": 3, "req": ["gatherer_explorer"], "desc": "+30% золота, +10 HP, +2 брони", "fx": {"gather_gold_mult": 0.30, "hp_flat": 10.0, "armor": 2}},
				{"id": "gatherer_trail_master", "name": "Хозяин троп", "level": 16, "cost": 3, "req": ["gatherer_golden_touch"], "desc": "+15% скорости, +15% урона, +20% регенерации", "fx": {"speed_mult": 0.15, "dmg_mult": 0.15, "regen_mult": 0.20}},
			]},
		],
	},
	"archer": {
		"name_ru": "Лучник",
		"branches": [
			{"id": "accuracy", "name_ru": "Точность", "nodes": [
				{"id": "archer_precise", "name": "Точный", "level": 2, "cost": 1, "req": [], "desc": "+15% урона, +10% дальности", "fx": {"dmg_mult": 0.15, "range_mult": 0.10}},
				{"id": "archer_vital_shot", "name": "Прицельный выстрел", "level": 4, "cost": 2, "req": ["archer_precise"], "desc": "20% шанс тройного урона", "fx": {"crit_chance": 0.20, "crit_extra_mult": 1.0}},
				{"id": "archer_piercing", "name": "Пронзающий", "level": 6, "cost": 2, "req": ["archer_vital_shot"], "desc": "Атаки игнорируют 2 брони цели", "fx": {"armor_pierce": 2.0}},
				{"id": "archer_marksmanship", "name": "Снайперская подготовка", "level": 8, "cost": 3, "req": ["archer_piercing"], "desc": "+30% урона, +20% дальности, +10% шанс крита", "fx": {"dmg_mult": 0.30, "range_mult": 0.20, "crit_chance": 0.10}},
			]},
			{"id": "mobility", "name_ru": "Мобильность", "nodes": [
				{"id": "archer_mobile", "name": "Мобильный", "level": 2, "cost": 1, "req": [], "desc": "+15% скорости", "fx": {"speed_mult": 0.15}},
				{"id": "archer_kiting", "name": "Кайтинг", "level": 4, "cost": 2, "req": ["archer_mobile"], "desc": "+20% скорости при HP > 50%", "fx": {"speed_mult": 0.20}},
				{"id": "archer_disengage", "name": "Отход", "level": 6, "cost": 2, "req": ["archer_kiting"], "desc": "+15% скорости, +20% урона при HP < 50%", "fx": {"speed_mult": 0.15, "low_hp_dmg_mult": 0.20}},
			]},
			{"id": "support", "name_ru": "Поддержка", "nodes": [
				{"id": "archer_covering_fire", "name": "Прикрывающий огонь", "level": 5, "cost": 2, "req": ["archer_precise", "archer_mobile"], "desc": "+15% урона", "fx": {"dmg_mult": 0.15}},
				{"id": "archer_suppressive", "name": "Подавляющий огонь", "level": 7, "cost": 2, "req": ["archer_covering_fire"], "desc": "+10% урона", "fx": {"dmg_mult": 0.10}},
			]},
			{"id": "mastery", "name_ru": "Мастерство", "nodes": [
				{"id": "archer_deadly", "name": "Смертоносный", "level": 10, "cost": 3, "req": ["archer_marksmanship"], "desc": "+15% урона, +10% шанс крита, +10 HP, +1 броня", "fx": {"dmg_mult": 0.15, "crit_chance": 0.10, "hp_flat": 10.0, "armor": 1}},
				{"id": "archer_barrage", "name": "Шквал", "level": 12, "cost": 3, "req": ["archer_deadly"], "desc": "+15% урона, +10% дальности", "fx": {"dmg_mult": 0.15, "range_mult": 0.10}},
				{"id": "archer_hunter", "name": "Охотник", "level": 14, "cost": 3, "req": ["archer_barrage"], "desc": "+20% дальности, +2 бронепробития, +20% регенерации", "fx": {"range_mult": 0.20, "armor_pierce": 2.0, "regen_mult": 0.20}},
				{"id": "archer_death_shot", "name": "Смертельный выстрел", "level": 16, "cost": 3, "req": ["archer_hunter"], "desc": "+15% крита (×2.5), +10% урона, +20 HP", "fx": {"crit_chance": 0.15, "crit_extra_mult": 0.5, "dmg_mult": 0.10, "hp_flat": 20.0}},
			]},
		],
	},
	"drummer": {
		"name_ru": "Барабанщик",
		"branches": [
			{"id": "aura", "name_ru": "Аура", "nodes": [
				{"id": "drummer_inspiring", "name": "Вдохновляющий", "level": 2, "cost": 1, "req": [], "desc": "+15% радиуса, +10% силы ауры", "fx": {"aura_radius_mult": 0.15, "aura_power_mult": 0.10}},
				{"id": "drummer_rallying", "name": "Ободряющий", "level": 4, "cost": 2, "req": ["drummer_inspiring"], "desc": "+25% восстановления мотивации в ауре", "fx": {"aura_motiv_mult": 0.25}},
				{"id": "drummer_war_drummer", "name": "Боевой барабанщик", "level": 6, "cost": 2, "req": ["drummer_rallying"], "desc": "+10% урона союзникам в ауре", "fx": {"aura_dmg_mult": 0.10}},
				{"id": "drummer_unstoppable_march", "name": "Неостановимый марш", "level": 8, "cost": 3, "req": ["drummer_war_drummer"], "desc": "+30% радиуса, +25% силы ауры, +15% урона", "fx": {"aura_radius_mult": 0.30, "aura_power_mult": 0.25, "aura_dmg_mult": 0.15}},
			]},
			{"id": "survival", "name_ru": "Выживаемость", "nodes": [
				{"id": "drummer_hardy", "name": "Крепкий", "level": 2, "cost": 1, "req": [], "desc": "+15 HP, +1 броня", "fx": {"hp_flat": 15.0, "armor": 1}},
				{"id": "drummer_resilient", "name": "Живучий", "level": 4, "cost": 2, "req": ["drummer_hardy"], "desc": "+20% регенерации, −10% урона", "fx": {"regen_mult": 0.20, "dmg_taken_mult": -0.10}},
				{"id": "drummer_last_stand", "name": "Последний бой", "level": 6, "cost": 2, "req": ["drummer_resilient"], "desc": "+50% радиуса и +30% силы ауры; при HP < 30% не убегает", "fx": {"aura_radius_mult": 0.50, "aura_power_mult": 0.30, "no_flee_low": 1.0}},
			]},
			{"id": "team", "name_ru": "Команда", "nodes": [
				{"id": "drummer_harmony", "name": "Гармония", "level": 5, "cost": 2, "req": ["drummer_inspiring", "drummer_hardy"], "desc": "+20% к восстановлению мотивации и обучению поддержке в ауре", "fx": {"aura_power_mult": 0.20}},
				{"id": "drummer_conductor", "name": "Дирижёр", "level": 7, "cost": 2, "req": ["drummer_harmony"], "desc": "+20% восстановления мотивации в ауре, +10% опыта (себе)", "fx": {"aura_motiv_mult": 0.20, "exp_mult": 0.10}},
			]},
			{"id": "mastery", "name_ru": "Мастерство", "nodes": [
				{"id": "drummer_thunder_rhythm", "name": "Громовой ритм", "level": 10, "cost": 3, "req": ["drummer_unstoppable_march"], "desc": "+20% силы ауры", "fx": {"aura_power_mult": 0.20}},
				{"id": "drummer_march", "name": "Марш", "level": 12, "cost": 3, "req": ["drummer_thunder_rhythm"], "desc": "+15% радиуса ауры", "fx": {"aura_radius_mult": 0.15}},
				{"id": "drummer_warcry", "name": "Клич", "level": 14, "cost": 3, "req": ["drummer_march"], "desc": "+10% урона союзникам в ауре, +20% мотивации в ауре", "fx": {"aura_dmg_mult": 0.10, "aura_motiv_mult": 0.20}},
				{"id": "drummer_legend", "name": "Легенда орды", "level": 16, "cost": 3, "req": ["drummer_warcry"], "desc": "+25% силы ауры, +20 HP, +1 броня", "fx": {"aura_power_mult": 0.25, "hp_flat": 20.0, "armor": 1}},
			]},
		],
	},
}

static func type_key(goblin_type: int) -> String:
	if goblin_type < 0 or goblin_type >= TYPE_KEYS.size():
		return "peon"
	return TYPE_KEYS[goblin_type]

static func tree_for_type(goblin_type: int) -> Dictionary:
	return TREES.get(type_key(goblin_type), TREES["peon"])

static func tree_for_key(key: String) -> Dictionary:
	return TREES.get(key, TREES["peon"])

static func node_by_id(node_id: String) -> Dictionary:
	for type_key_v: Variant in TREES.keys():
		var tree: Dictionary = TREES[type_key_v]
		for br: Variant in tree.get("branches", []):
			for n: Variant in br.get("nodes", []):
				if str(n.get("id", "")) == node_id:
					return n
	return {}

static func node_branch_id(node_id: String) -> String:
	for type_key_v: Variant in TREES.keys():
		var tree: Dictionary = TREES[type_key_v]
		for br: Variant in tree.get("branches", []):
			for n: Variant in br.get("nodes", []):
				if str(n.get("id", "")) == node_id:
					return str(br.get("id", ""))
	return ""

static func node_belongs_to_type(node_id: String, goblin_type: int) -> bool:
	var tree: Dictionary = tree_for_type(goblin_type)
	for br: Variant in tree.get("branches", []):
		for n: Variant in br.get("nodes", []):
			if str(n.get("id", "")) == node_id:
				return true
	return false

static func all_node_ids(goblin_type: int) -> Array:
	var out: Array = []
	var tree: Dictionary = tree_for_type(goblin_type)
	for br: Variant in tree.get("branches", []):
		for n: Variant in br.get("nodes", []):
			out.append(str(n.get("id", "")))
	return out

static func total_nodes(goblin_type: int) -> int:
	return all_node_ids(goblin_type).size()

static func node_cost(node_id: String) -> int:
	var n: Dictionary = node_by_id(node_id)
	return int(n.get("cost", 1))

static func gold_cost(node_id: String) -> int:
	# P0/P1: ранние тиры возвращены к 5/10/16, мастерские 8+ — 32/44/60/80.
	var n: Dictionary = node_by_id(node_id)
	var lvl: int = int(n.get("level", 1))
	if lvl <= 3:
		return 5
	if lvl <= 5:
		return 10
	if lvl <= 7:
		return 16
	if lvl <= 9:
		return 32
	if lvl <= 11:
		return 44
	if lvl <= 13:
		return 60
	return 80

static func aggregate(learned: Dictionary, fx_key: String, goblin_type: int = -1) -> float:
	var total: float = 0.0
	if learned.is_empty():
		return 0.0
	for id: Variant in learned.keys():
		if not bool(learned[id]):
			continue
		# P0/P1: пеонские узлы сохраняются после эволюции, но не дают бонусов не-пеонам.
		if goblin_type > 0 and str(id).begins_with("peon_"):
			continue
		var n: Dictionary = node_by_id(str(id))
		if n.is_empty():
			continue
		var fx: Dictionary = n.get("fx", {})
		if fx.has(fx_key):
			total += float(fx[fx_key])
	return total

static func has_flag(learned: Dictionary, fx_key: String) -> bool:
	return aggregate(learned, fx_key) > 0.0
