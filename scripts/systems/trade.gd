extends RefCounted
const State = preload("res://scripts/world/world_state.gd")
const RULES = State.RULES

static func dispatch(state: State, nodes: Array, a: int, b: int, busy: Dictionary) -> bool:
	var src: State.Region = state.regions[a]
	var dst: State.Region = state.regions[b]
	for v in src.villages.values():
		if v.recovery > 0 or busy.has(Vector2i(a,v.id)):
			continue
		var family: bool = v.hunger >= 2 and v.families > 1
		if not family and (v.families == 0 or v.grain < v.families + 2):
			continue
		for target in dst.villages.values():
			if target.recovery > 0 or busy.has(Vector2i(b,target.id)):
				continue
			if family:
				if target.families >= target.homes() or target.grain <= target.families:
					continue
				v.families -= 1
				v.hunger = 0
			else:
				if target.grain >= target.families or target.hunger >= 2:
					continue
				v.grain -= 2
			busy[Vector2i(a,v.id)] = true
			busy[Vector2i(b,target.id)] = true
			state.trips.append({"a":a,"b":b,"from":v.id,"to":target.id,"family":family})
			var cargo := "Семья" if family else "Обоз с зерном"
			src.record(state.turn, "departed", "%s в пути → %s" % [cargo, nodes[b].title])
			dst.record(state.turn, "incoming", "%s в пути из области «%s»" % [cargo, nodes[a].title])
			return true
	return false

static func arrive(t: Dictionary, regions: Dictionary, nodes: Array, turn: int) -> void:
	var src: State.Region = regions[t.a]
	var dst: State.Region = regions[t.b]
	var origin: State.VillageData = src.villages[t.from]
	var target: State.VillageData = dst.villages[t.to]
	var route := "%s → %s" % [nodes[t.a].title, nodes[t.b].title]
	var outcome := ""
	var kind := "delivered"
	if target.recovery > 0:
		kind = "returned"
		if t.family:
			origin.families += 1
		else:
			var lost := maxi(0, origin.grain + 2 - origin.capacity())
			origin.grain += 2 - lost
			if lost > 0:
				outcome = "Потеряно зерна %d. " % lost
		outcome += "Путь закрыт, возврат"
	elif t.family:
		kind = "migrated"
		target.families += 1
		outcome = "Семья переселилась"
	elif (src.dangerous() or dst.dangerous()) and State.roll(nodes[t.a].map_seed, turn, "road/%d" % t.b) < RULES.interception_chance:
		kind = "intercepted"
		var camp := (src if src.dangerous() else dst).bandits()
		camp.treasure = mini(50, camp.treasure + 2)
		outcome = "Обоз перехвачен"
	else:
		target.grain = mini(target.capacity(),target.grain + 2)
		outcome = "Доставлено зерно (+2)"
	for r in [src,dst]:
		r.record(turn, kind, outcome + " · " + route)
