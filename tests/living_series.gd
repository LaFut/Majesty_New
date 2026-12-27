extends SceneTree
## Продолжительный прогон без сцен вылазок и без доступа к файлу игрока.
const Journey = preload("res://scripts/journey.gd")
const Living = preload("res://scripts/living_world.gd")

func _init() -> void:
	var failures := 0
	var routes := 0
	var moves := 0
	var shipments := 0
	var developed := 0
	var turns := []
	var size := 0
	var started := Time.get_ticks_msec()
	for value in range(1,20) + [101]:
		var run := Journey.new(value, Journey.BELL if value % 2 == 1 else Journey.FEAST)
		run.ensure_world()
		if value in [1,101]:
			for arc in [Journey.BELL,Journey.FEAST]:
				for seconds in [20.0,300.0,1800.0]:
					var reached := _routes(Journey.new(value,arc),run.living,0,seconds)
					if reached == 0:
						failures += 1
					routes += reached
		var trips := 0
		for step in range(120):
			var before := Time.get_ticks_usec()
			Living.advance(run.living,run.nodes,30.0)
			turns.append(Time.get_ticks_usec()-before)
			if not Journey.WorldSave.valid(run.living.snapshot(),run.nodes):
				failures += 1
				push_error("invalid world seed %d turn %d" % [value,step+1])
				break
			for t in run.living.trips:
				trips += 1
				if t.family:
					moves += 1
				else:
					shipments += 1
		if trips == 0:
			failures += 1
		for r in run.living.regions.values():
			if r.villages.values().any(func(v): return not v.buildings.is_empty()):
				developed += 1
		size = maxi(size,var_to_bytes(run.living.snapshot()).size())
	turns.sort()
	print("series_ms=",Time.get_ticks_msec()-started," p95_us=",turns[int(turns.size()*0.95)]," max_bytes=",size,
		" routes=",routes," shipments=",shipments," moves=",moves," developed=",developed," failures=",failures)
	quit(1 if failures or moves == 0 or shipments == 0 or developed == 0 else 0)

# Ускоренный проход всех развилок. Маршруты одной кампании получают независимые копии.
func _routes(run: Journey, state: Journey.State, id: int, seconds: float) -> int:
	if id == 7:
		return 1
	var count := 0
	for next in run.nodes[id].next:
		var branch: Journey.State = state.fork()
		var result := Journey.Result.new()
		result.won = true
		result.living = branch
		var path := Journey.new(run.world_seed,run.arc)
		path.history = run.history.duplicate(true)
		if not path.select(next):
			return 0
		Living.advance(branch,run.nodes,seconds)
		path.complete(result)
		if path.living.turn != int(path.history.size()*seconds/Living.PERIOD) or not Journey.WorldSave.valid(path.living.snapshot(),path.nodes):
			return 0
		var reached := _routes(path,path.living,next,seconds)
		if reached == 0:
			return 0
		count += reached
	return count
