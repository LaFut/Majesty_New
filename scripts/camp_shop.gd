extends RefCounted
## Данные лавки и кузни на стоянке: зелья временного действия, снаряжение по классам, патенты короля.
## Цены зелий/снаряжения — в личных деньгах гоблина; патенты — в казне короля.

const POTION_ORDER := ["rage", "stoneskin", "swift", "vigor"]
const POTIONS := {
	"rage": {
		"name_ru": "Ярость", "icon": "rage",
		"desc": "+%d%% урона на %d с",
		"dur": [12.0, 15.0, 18.0], "cd": [45.0, 45.0, 45.0],
		"price": [18, 23, 28], "val": [0.20, 0.28, 0.35],
	},
	"stoneskin": {
		"name_ru": "Каменная кожа", "icon": "stoneskin",
		"desc": "−%d%% входящего урона на %d с",
		"dur": [10.0, 12.0, 15.0], "cd": [40.0, 40.0, 40.0],
		"price": [16, 20, 24], "val": [0.20, 0.27, 0.34],
	},
	"swift": {
		"name_ru": "Быстрота", "icon": "swift",
		"desc": "+%d%% скорости на %d с",
		"dur": [12.0, 14.0, 16.0], "cd": [30.0, 30.0, 30.0],
		"price": [14, 18, 22], "val": [0.25, 0.35, 0.45],
	},
	"vigor": {
		"name_ru": "Бодрость", "icon": "vigor",
		"desc": "+%d мотивации сразу",
		"dur": [0.0, 0.0, 0.0], "cd": [60.0, 60.0, 60.0],
		"price": [12, 15, 18], "val": [30.0, 45.0, 60.0],
	},
}
const POTION_GLOBAL_CD := 8.0

const WEAPON_PRICES := [45, 95, 170]
const ARMOR_PRICES := [40, 85, 150]
const ARMOR_HP_BONUS := [0.08, 0.12, 0.16]
const ARCHER_RANGE_BONUS := [10.0, 20.0, 30.0]

# Бонусы оружия по типу гоблина (индексы Goblin.GoblinType):
# 0 PEON — урон броска камня, 1 CARRIER — расход мотивации (отрицательный),
# 2 WARRIOR — урон в ближнем бою, 3 GATHERER — скорость сбора,
# 4 ARCHER — урон (дальность отдельно), 5 DRUMMER — радиус ауры.
const WEAPON_BONUS := {
	0: [0.10, 0.15, 0.20],
	1: [-0.08, -0.14, -0.20],
	2: [0.08, 0.12, 0.16],
	3: [0.10, 0.15, 0.20],
	4: [0.05, 0.08, 0.12],
	5: [0.08, 0.12, 0.16],
}
const WEAPON_NAMES := {
	0: ["Кожаная праща", "Окольцованная праща", "Королевская праща"],
	1: ["Простое коромысло", "Укреплённое коромысло", "Королевское коромысло"],
	2: ["Короткий меч", "Стальной меч", "Королевский клинок"],
	3: ["Мешок сборщика", "Вместительный мешок", "Королевский мешок"],
	4: ["Короткий лук", "Длинный лук", "Королевский лук"],
	5: ["Простой барабан", "Боевой барабан", "Королевский барабан"],
}
const ARMOR_NAMES := ["Кожаный доспех", "Кольчуга", "Королевские латы"]

const PATENT_TRADE_CHARTER := "trade_charter"
const PATENT_APOTHECARY := "apothecary_patent"
const PATENT_FORGE := "forge_patent"
const PATENT_ROYAL_WARRANT := "royal_warrant"
const PATENT_ORDER := [PATENT_TRADE_CHARTER, PATENT_APOTHECARY, PATENT_FORGE, PATENT_ROYAL_WARRANT]

const SHOP_OPEN_DELAY := 10.0
const FORGE_OPEN_DELAY := 25.0
const SHOP_INTERACT_RADIUS := 70.0
const SERVICE_TIME := 1.2
const SHOPPING_COOLDOWN := 20.0
const ROYAL_WARRANT_DISCOUNT := 0.15


static func potion_def(kind: String) -> Dictionary:
	return POTIONS.get(kind, {})


static func potion_price(kind: String, tier: int, price_mult: float = 1.0) -> int:
	var d: Dictionary = POTIONS.get(kind, {})
	if d.is_empty():
		return 0
	var base_price: int = int((d["price"] as Array)[clampi(tier - 1, 0, 2)])
	return maxi(1, int(round(float(base_price) * price_mult)))


static func potion_value(kind: String, tier: int) -> float:
	var d: Dictionary = POTIONS.get(kind, {})
	if d.is_empty():
		return 0.0
	return float((d["val"] as Array)[clampi(tier - 1, 0, 2)])


static func potion_duration(kind: String, tier: int) -> float:
	var d: Dictionary = POTIONS.get(kind, {})
	if d.is_empty():
		return 0.0
	return float((d["dur"] as Array)[clampi(tier - 1, 0, 2)])


static func potion_cooldown(kind: String, tier: int) -> float:
	var d: Dictionary = POTIONS.get(kind, {})
	if d.is_empty():
		return 0.0
	return float((d["cd"] as Array)[clampi(tier - 1, 0, 2)])


static func potion_description(kind: String, tier: int) -> String:
	var d: Dictionary = POTIONS.get(kind, {})
	if d.is_empty():
		return ""
	var val: float = potion_value(kind, tier)
	var dur: float = potion_duration(kind, tier)
	if kind == "vigor":
		return str(d["desc"]) % int(round(val))
	return str(d["desc"]) % [int(round(val * 100.0)), int(round(dur))]


static func weapon_price(tier: int, price_mult: float = 1.0) -> int:
	return maxi(1, int(round(float(WEAPON_PRICES[clampi(tier - 1, 0, 2)]) * price_mult)))


static func armor_price(tier: int, price_mult: float = 1.0) -> int:
	return maxi(1, int(round(float(ARMOR_PRICES[clampi(tier - 1, 0, 2)]) * price_mult)))


static func weapon_bonus(goblin_type: int, tier: int) -> float:
	if tier <= 0:
		return 0.0
	var arr: Array = WEAPON_BONUS.get(goblin_type, [])
	if arr.is_empty():
		return 0.0
	return float(arr[clampi(tier - 1, 0, 2)])


static func armor_hp_bonus(tier: int) -> float:
	if tier <= 0:
		return 0.0
	return float(ARMOR_HP_BONUS[clampi(tier - 1, 0, 2)])


static func archer_range_bonus(tier: int) -> float:
	if tier <= 0:
		return 0.0
	return float(ARCHER_RANGE_BONUS[clampi(tier - 1, 0, 2)])


static func weapon_name(goblin_type: int, tier: int) -> String:
	if tier <= 0:
		return "—"
	var names: Array = WEAPON_NAMES.get(goblin_type, [])
	if names.is_empty():
		return "Оружие"
	return "%s %s" % [str(names[clampi(tier - 1, 0, 2)]), ["I", "II", "III"][clampi(tier - 1, 0, 2)]]


static func weapon_bonus_text(goblin_type: int, tier: int) -> String:
	if tier <= 0:
		return ""
	var b: float = weapon_bonus(goblin_type, tier)
	match goblin_type:
		0: return "+%d%% урона броском камня" % int(round(b * 100.0))
		1: return "−%d%% расхода мотивации при переноске" % int(round(-b * 100.0))
		2: return "+%d%% урона в ближнем бою" % int(round(b * 100.0))
		3: return "+%d%% скорости сбора" % int(round(b * 100.0))
		4: return "+%d%% урона, +%d px дальности" % [int(round(b * 100.0)), int(round(archer_range_bonus(tier)))]
		5: return "+%d%% радиуса ауры" % int(round(b * 100.0))
	return ""


static func armor_name(tier: int) -> String:
	if tier <= 0:
		return "—"
	return "%s %s" % [str(ARMOR_NAMES[clampi(tier - 1, 0, 2)]), ["I", "II", "III"][clampi(tier - 1, 0, 2)]]


static func armor_bonus_text(tier: int) -> String:
	if tier <= 0:
		return ""
	var txt: String = "+%d%% max HP" % int(round(armor_hp_bonus(tier) * 100.0))
	if tier >= 3:
		txt += ", +1 броня"
	return txt
