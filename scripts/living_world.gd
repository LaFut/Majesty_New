extends RefCounted
const State = preload("res://scripts/world/world_state.gd")
const RULES = State.RULES

const Economy = preload("res://scripts/systems/economy.gd")
const Trade = preload("res://scripts/systems/trade.gd")
const Conflicts = preload("res://scripts/systems/conflicts.gd")
const PERIOD = State.PERIOD

static func advance(state: State, nodes: Array, delta: float, active := -1, after_turn := Callable()) -> void:
	state.elapsed += delta
	while state.elapsed + 0.00000001 >= PERIOD:
		state.elapsed = maxf(0.0, state.elapsed - PERIOD)
		state.turn += 1
		_step(state, nodes, active)
		if after_turn.is_valid():
			after_turn.call()

static func _step(state: State, nodes: Array, active: int) -> void:
	var regions: Dictionary = state.regions
	var turn: int = state.turn
	for region in state.regions.values():
		region.events.clear()
	for trip in state.trips:
		Trade.arrive(trip, regions, nodes, turn)
	state.trips = []
	for id in range(1, nodes.size()):
		var r: State.Region = regions[id]
		var hazard := r.dangerous()
		# Неурожай проходит волной по областям. Даже развитые деревни нуждаются в соседях.
		var season: int = (turn + nodes[id].map_seed % 12) % 12
		if season == 0 and not r.villages.is_empty():
			r.record(turn, "famine", "На полях неурожай, два хода без сбора зерна")
		Conflicts.develop(r, nodes[id].map_seed, turn, season < 2, id == active)
		for v in r.villages.values():
			if v.recovery > 0:
				if id != active:
					v.recovery = maxf(0, v.recovery - PERIOD)
					if v.recovery == 0:
						v.grain = v.capacity()
						v.elder = true
						v.families = maxi(1, v.families)
						r.record(turn, "recovered", v.name + " восстановлена")
				continue
			v.cooldown = maxi(0, v.cooldown - 1)
			var chance := RULES.raid_chance if hazard else RULES.guarded_raid_chance
			if v.cooldown == 0 and r.bandits() != null and State.roll(nodes[id].map_seed, turn, "raid/%d" % v.id) < chance:
				v.cooldown = RULES.raid_cooldown
				if id == active:
					r.record(turn, "raid_order", "", v.id)
				else:
					Conflicts.resolve(r, v, turn, r.bandits())
			Economy.harvest(r, v, turn, nodes[id].biome, season < 2)
	# Отправления только между соседями. Все доставки происходят на следующем ходу.
	var busy := {}
	for id in range(1, nodes.size()):
		for other in nodes[id].next:
			if not Trade.dispatch(state, nodes, id, other, busy):
				Trade.dispatch(state, nodes, other, id, busy)
	for id in range(1, nodes.size()):
		var r: State.Region = regions[id]
		var hazard := r.dangerous()
		for v in r.villages.values():
			if v.recovery <= 0 and v.damage == 0:
				Economy.build(r, v, turn, hazard)
