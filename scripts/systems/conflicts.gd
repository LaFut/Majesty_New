extends RefCounted
const State = preload("res://scripts/world/world_state.gd")
const RULES = State.RULES

const Economy = preload("res://scripts/systems/economy.gd")

static func develop(r: State.Region, map_seed: int, turn: int, famine: bool, active: bool) -> void:
	for camp in r.lairs.values():
		if not camp.alive or camp.training >= RULES.training_limit:
			continue
		var chance := RULES.bandit_hunt_chance if camp.kind == "bandit_camp" else RULES.hunt_chance
		if not active and not famine and State.roll(map_seed, turn, "hunt/%s" % camp.pos) < chance:
			camp.treasure = mini(50, camp.treasure + 2)
		# Награбленное с обозов и деревень тоже идёт на укрепления.
		if camp.treasure >= RULES.fortification_cost:
			camp.treasure -= RULES.fortification_cost
			camp.training = camp.training + 1
			r.record(turn, "fortified", "%s — укрепления и опыт охраны +%d" % [State.CAMP_NAMES[camp.kind], camp.training], camp.id)

# На открытой карте перед вызовом отряд должен физически дойти до цели.
static func resolve(r: State.Region, v: State.VillageData, turn: int, camp: State.LairData) -> void:
	if not camp.alive or v.recovery > 0:
		return
	if "tower" in v.buildings and v.families >= 2 and v.damage == 0:
		Economy.train(r, v, turn)
		r.record(turn, "defended", v.name + " отбила налёт", v.id)
		return
	var taken := mini(2, v.grain)
	v.grain -= taken
	camp.treasure = mini(50, camp.treasure + taken)
	v.damage = 2
	r.record(turn, "raided", "%s — налёт, потеряно зерна %d" % [v.name, taken], v.id)
