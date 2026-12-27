extends RefCounted
const State = preload("res://scripts/world/world_state.gd")
const RULES = State.RULES

static func train(r: State.Region, v: State.VillageData, turn: int) -> void:
	if v.training < RULES.training_limit:
		v.training = v.training + 1
		r.record(turn, "militia_trained", "%s — ополчение набралось опыта (+%d)" % [v.name, v.training])

static func harvest(r: State.Region, v: State.VillageData, turn: int, biome: String, failed_crop: bool) -> void:
	if v.families == 0:
		return
	var surplus := 2 if biome == "meadow" or turn % 2 == 0 else 1
	var production := 0 if failed_crop else int(v.families) + surplus
	if v.damage > 0:
		production = maxi(0, production - 2)
		v.damage -= 1
		if v.damage == 0:
			r.record(turn, "repaired", v.name + " завершила ремонт")
	var balance: int = v.grain + production - v.families
	v.hunger = mini(2, v.hunger + 1) if balance < 0 else 0
	v.grain = clampi(balance, 0, v.capacity())

static func build(r: State.Region, v: State.VillageData, turn: int, hazard: bool) -> void:
	if v.work > 0:
		v.work -= 1
		if v.work == 0:
			v.buildings.append(v.project)
			r.record(turn, "built", "%s — построен %s" % [v.name, State.BUILDINGS[v.project]])
			v.project = ""
		return
	if v.families == 0:
		return
	if "tower" in v.buildings and v.elder and v.training < RULES.training_limit and v.grain >= v.families + RULES.drill_cost + 2:
		v.grain -= RULES.drill_cost
		train(r, v, turn)
		return
	if v.grain < v.families + RULES.construction_cost:
		return
	var priority := ["tower", "house", "barn"] if hazard else ["house", "barn", "tower"]
	for kind in priority:
		if kind not in v.buildings:
			v.grain -= RULES.construction_cost
			v.project = kind
			v.work = 2
			return
