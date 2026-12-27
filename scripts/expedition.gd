extends Node2D
## Цели похода-экспедиции (шаг 3): куски ключа → портал, пленники, обряд.
## Работает и как standalone-цель (Main.objective_mode), и как миссия Goal.PORTAL/Goal.RITUAL.
## Не меняет существующие enum StimulusType (WHIP==3) и инварианты отряда.

const Enemy = preload("res://scripts/enemy.gd")
const GoblinScript = preload("res://scripts/goblin.gd")

var world: Node = null
var mode: String = "portal" # "portal" | "ritual"
var required_keys: int = 3
var keys_collected: int = 0
var portal_active: bool = false
var portal_pos: Vector2 = Vector2.ZERO
var key_points: Array = [] # {pos: Vector2, taken: bool}

var required_rescues: int = 2
var rescued: int = 0
var cages: Array = [] # {pos: Vector2, taken: bool, channel: float, by: Node}

var ritual_pos: Vector2 = Vector2.ZERO
var ritual_required: float = 30.0
var ritual_hold: float = 0.0
var ritual_active: bool = false
var ritual_done: bool = false
var ritual_cooldown: float = 0.0
var ritual_contested: float = 0.0
var _rng := RandomNumberGenerator.new()
var _redraw_acc: float = 0.0

func setup(w: Node, m: String) -> void:
	world = w
	mode = m
	if mode == "portal":
		required_rescues = 0
		required_keys = 3
	else:
		required_rescues = 2
		required_keys = 3
	if world.map != null:
		_rng.seed = int(world.map.map_seed) + 4242
	var half := Vector2(float(world.tile_size) / 2.0, float(world.tile_size) / 2.0)
	portal_pos = world.map.grid_to_world(world.map.finish_cell) + half
	_place_keys()
	if required_rescues > 0:
		_place_cages()
		_spawn_guards()
		ritual_pos = _pick_off_route(0.72, 1.0, 150.0)
	z_as_relative = false
	z_index = 6
	if world != null and world.has_method("record_world_event"):
		world.record_world_event("expedition_started", {
			"mode": mode, "keys_required": required_keys, "rescues_required": required_rescues,
			"ritual_seconds": ritual_required, "portal_x": portal_pos.x, "portal_y": portal_pos.y,
		})
	if world != null and world.has_method("_show_note"):
		if mode == "portal":
			world._show_note("Цель: собрать %d кусков ключа и активировать портал" % required_keys)
		else:
			world._show_note("Цель: %d ключа, спасти %d пленных, провести обряд" % [required_keys, required_rescues])

func _world_pos(cell: Vector2i) -> Vector2:
	return world.map.grid_to_world(cell) + Vector2(float(world.tile_size) / 2.0, float(world.tile_size) / 2.0)

func _start_pos() -> Vector2:
	return _world_pos(world.map.start_cell)

func _finish_pos() -> Vector2:
	return _world_pos(world.map.finish_cell)

func _snap_walkable(pos: Vector2) -> Vector2:
	if world == null or world.map == null:
		return pos
	var cell: Vector2i = world.map.world_to_grid(pos)
	if not world.map.is_walkable(cell):
		cell = world.map.find_nearest_walkable(cell, 18)
	if cell.x < 0:
		return _start_pos()
	return _world_pos(cell)

func _reachable_from_start(pos: Vector2) -> bool:
	if world == null or world.map == null:
		return true
	if world.map.has_method("same_component"):
		return world.map.same_component(_start_pos(), pos)
	return not world.map.get_path_world(_start_pos(), pos).is_empty()

func _reachable_both(pos: Vector2) -> bool:
	if world == null or world.map == null:
		return true
	if world.map.has_method("same_component"):
		return world.map.same_component(_start_pos(), pos) and world.map.same_component(_finish_pos(), pos)
	return not world.map.get_path_world(_start_pos(), pos).is_empty() and not world.map.get_path_world(_finish_pos(), pos).is_empty()

func _pick_off_route(t: float, side: float, dist: float) -> Vector2:
	var a: Vector2 = _start_pos()
	var b: Vector2 = _finish_pos()
	var base: Vector2 = a.lerp(b, t)
	var dir: Vector2 = b - a
	if dir.length() < 1.0:
		dir = Vector2.RIGHT
	dir = dir.normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x) * side
	for mult: float in [1.0, 0.8, 0.6, 1.25]:
		var cand: Vector2 = _snap_walkable(base + perp * dist * mult)
		if _reachable_both(cand):
			return cand
	# fallback: ближайшая достижимая точка рядом с маршрутом
	for i in range(1, 12):
		var tt: float = clampf(t + 0.04 * float(i), 0.1, 0.9)
		var p2: Vector2 = _snap_walkable(a.lerp(b, tt))
		if _reachable_both(p2):
			return p2
	return _snap_walkable(base)

func _place_keys() -> void:
	var ts: Array[float] = [0.24, 0.5, 0.78]
	if required_keys == 4:
		ts = [0.2, 0.42, 0.62, 0.82]
	for i in range(required_keys):
		var t: float = ts[i] if i < ts.size() else 0.5
		var side: float = -1.0 if (i % 2) == 0 else 1.0
		var pos: Vector2 = _pick_off_route(t, side, 300.0 + float(i) * 30.0)
		key_points.append({"pos": pos, "taken": false})

func _place_cages() -> void:
	var ts: Array[float] = [0.2, 0.48, 0.8]
	var sides: Array[float] = [1.0, -1.0, 1.0]
	for i in range(3):
		var pos: Vector2 = _pick_off_route(ts[i], sides[i], 330.0 + float(i % 2) * 40.0)
		cages.append({"pos": pos, "taken": false, "channel": 0.0, "by": null})

func _spawn_guards() -> void:
	if world == null or not world.has_method("_spawn_enemy_home"):
		return
	for ci in range(cages.size()):
		var center: Vector2 = cages[ci]["pos"]
		var types: Array = [Enemy.EnemyType.RAT, Enemy.EnemyType.ROAD_RAIDER, Enemy.EnemyType.ARCHER] if ci % 2 == 0 else [Enemy.EnemyType.RAT, Enemy.EnemyType.FOREST_SPIDER, Enemy.EnemyType.ARCHER]
		for gi in range(types.size()):
			var ang: float = TAU * (float(gi) / float(maxi(1, types.size()))) + 0.7
			var gp: Vector2 = _snap_walkable(center + Vector2(cos(ang), sin(ang)) * 52.0)
			var no_patrol: Array[Vector2] = []
			world._spawn_enemy_home(types[gi], gp, center, no_patrol, false, null, "stray")

func _alive_goblins() -> Array:
	if world == null or not world.has_method("get_goblins"):
		return []
	var out: Array = []
	for g: Variant in world.get_goblins():
		if is_instance_valid(g) and (not ("alive" in g) or bool(g.alive)):
			out.append(g)
	return out

func _nearest_goblin(pos: Vector2, max_dist: float) -> Node2D:
	var best: Node2D = null
	var best_d: float = max_dist
	var list: Array = _alive_goblins()
	if world != null and world.king != null and is_instance_valid(world.king):
		list.append(world.king)
	for g: Variant in list:
		if not is_instance_valid(g) or not (g is Node2D):
			continue
		var d: float = pos.distance_to((g as Node2D).global_position)
		if d < best_d:
			best_d = d
			best = g
	return best

func _enemies_near(pos: Vector2, radius: float) -> int:
	if world == null:
		return 0
	var n: int = 0
	if world.has_method("get_enemies"):
		for e: Variant in world.get_enemies():
			if not is_instance_valid(e):
				continue
			if "alive" in e and not bool(e.alive):
				continue
			if ("neutral" in e) and bool(e.neutral) and not (("provoked" in e) and bool(e.provoked)):
				continue
			if pos.distance_to((e as Node2D).global_position) <= radius:
				n += 1
	if world.has_method("get_human_combatants"):
		for h: Variant in world.get_human_combatants():
			if is_instance_valid(h) and (not ("alive" in h) or bool(h.alive)):
				if pos.distance_to((h as Node2D).global_position) <= radius:
					n += 1
	return n

func _collect_key(i: int) -> void:
	if i < 0 or i >= key_points.size() or bool(key_points[i]["taken"]):
		return
	key_points[i]["taken"] = true
	keys_collected += 1
	if world != null:
		if world.has_method("inc_stat"):
			world.inc_stat("key_fragments_collected")
		if world.has_method("_show_note"):
			world._show_note("Кусок ключа собран: %d/%d" % [keys_collected, required_keys])
		if world.has_method("record_world_event"):
			world.record_world_event("key_fragment_collected", {"index": i, "total": keys_collected, "required": required_keys,
				"x": key_points[i]["pos"].x, "y": key_points[i]["pos"].y})
	if keys_collected >= required_keys and not portal_active:
		portal_active = true
		if world != null:
			if world.has_method("inc_stat"):
				world.inc_stat("portal_activated")
			if world.has_method("_show_note"):
				world._show_note("Портал активирован!" if mode == "portal" else "Портал активирован! Осталось спасти пленных и провести обряд.")
			if world.has_method("record_world_event"):
				world.record_world_event("portal_activated", {"mode": mode})

func _rescue_cage(i: int) -> void:
	if i < 0 or i >= cages.size() or bool(cages[i]["taken"]):
		return
	cages[i]["taken"] = true
	rescued += 1
	if world != null:
		if world.has_method("inc_stat"):
			world.inc_stat("goblin_rescued")
		if world.has_method("_show_note"):
			world._show_note("Пленник освобождён: %d/%d" % [rescued, required_rescues])
		if world.has_method("record_world_event"):
			world.record_world_event("goblin_rescued", {"cage_index": i, "total": rescued, "required": required_rescues,
				"x": cages[i]["pos"].x, "y": cages[i]["pos"].y})
		# Спасённый вступает в отряд только при наличии свободного слота; лидером не становится.
		if world.get_goblins().size() < int(world.MAX_GOBLINS) and world.has_method("_spawn_goblin"):
			var p: Vector2 = _snap_walkable((cages[i]["pos"] as Vector2) + Vector2(26.0, 0.0))
			world._spawn_goblin(GoblinScript.GoblinType.PEON, p)

func _process(delta: float) -> void:
	if world == null or not world.has_method("is_sim_active") or not world.is_sim_active():
		return
	# 1) Куски ключа: подбирает любой живой гоблин или король.
	for i in range(key_points.size()):
		if bool(key_points[i]["taken"]):
			continue
		var kp: Vector2 = key_points[i]["pos"]
		if _nearest_goblin(kp, 44.0) != null:
			_collect_key(i)
	# 2) Пленные: канал 4 с, только если рядом нет живых врагов.
	for i in range(cages.size()):
		if bool(cages[i]["taken"]):
			continue
		var cp: Vector2 = cages[i]["pos"]
		var rescuer: Node2D = _nearest_goblin(cp, 64.0)
		if rescuer != null and _enemies_near(cp, 150.0) == 0:
			cages[i]["by"] = rescuer
			cages[i]["channel"] = float(cages[i]["channel"]) + delta
			if float(cages[i]["channel"]) >= 4.0:
				_rescue_cage(i)
		else:
			cages[i]["by"] = null
			cages[i]["channel"] = maxf(0.0, float(cages[i]["channel"]) - delta * 0.5)
	# 3) Обряд (только в режиме ritual/expedition).
	if mode != "portal" and not ritual_done:
		ritual_cooldown = maxf(0.0, ritual_cooldown - delta)
		var unlocked: bool = portal_active and rescued >= required_rescues
		var king_in: bool = world.king != null and is_instance_valid(world.king) and world.king.global_position.distance_to(ritual_pos) <= 104.0
		var contested: bool = _enemies_near(ritual_pos, 120.0) > 0
		if unlocked and king_in:
			if contested:
				ritual_contested += delta
				if ritual_contested >= 6.0:
					ritual_contested = 0.0
					ritual_hold = 0.0
					ritual_active = false
					ritual_cooldown = 8.0
					if world.has_method("inc_stat"):
						world.inc_stat("ritual_interrupted")
					if world.has_method("_show_note"):
						world._show_note("Обряд сорван! Повторите через %d с" % int(ritual_cooldown))
					if world.has_method("record_world_event"):
						world.record_world_event("ritual_interrupted", {"hold": ritual_hold, "cooldown": ritual_cooldown})
			else:
				ritual_contested = 0.0
				if not ritual_active and ritual_cooldown <= 0.0:
					ritual_active = true
					if world.has_method("inc_stat"):
						world.inc_stat("ritual_started")
					if world.has_method("record_world_event"):
						world.record_world_event("ritual_started", {"required": ritual_required})
				if ritual_active:
					ritual_hold += delta
					if ritual_hold >= ritual_required:
						ritual_hold = ritual_required
						ritual_done = true
						ritual_active = false
						if world.has_method("inc_stat"):
							world.inc_stat("ritual_completed")
						if world.has_method("_show_note"):
							world._show_note("Обряд завершён!")
						if world.has_method("record_world_event"):
							world.record_world_event("ritual_completed", {"seconds": ritual_required})
		else:
			ritual_contested = 0.0
			if ritual_active:
				ritual_hold = maxf(0.0, ritual_hold - delta * 2.0)
				if ritual_hold <= 0.0:
					ritual_active = false
	_redraw_acc += delta
	if _redraw_acc >= 0.1:
		_redraw_acc = 0.0
		queue_redraw()

func is_won() -> bool:
	if world == null:
		return false
	if mode == "portal":
		if not portal_active:
			return false
		if world.king == null or not is_instance_valid(world.king):
			return false
		return world.king.global_position.distance_to(portal_pos) < float(world.tile_size) * 1.2
	return ritual_done

func progress_text() -> String:
	if mode == "portal":
		return "Ключи: %d/%d" % [keys_collected, required_keys]
	var parts: Array[String] = []
	parts.append("Ключи: %d/%d" % [keys_collected, required_keys])
	parts.append("Пленные: %d/%d" % [rescued, required_rescues])
	if portal_active and rescued >= required_rescues:
		parts.append("Обряд: %d/%dс" % [int(ritual_hold), int(ritual_required)])
	else:
		parts.append("Обряд: закрыт")
	return " • ".join(parts)

func _draw() -> void:
	var gold := Color("ffd174")
	var cyan := Color("7fe7ff")
	var red := Color("ff6b5c")
	var font := ThemeDB.fallback_font
	# Куски ключа
	for i in range(key_points.size()):
		if bool(key_points[i]["taken"]):
			continue
		var kp: Vector2 = key_points[i]["pos"]
		draw_circle(kp, 9.0, gold)
		draw_arc(kp, 14.0, 0.0, TAU, 24, gold, 2.5, true)
		if font != null:
			draw_string(font, kp + Vector2(-30, -20), "Ключ", HORIZONTAL_ALIGNMENT_CENTER, 60, 12, gold)
	# Клетки с пленными
	for i in range(cages.size()):
		if bool(cages[i]["taken"]):
			continue
		var cp2: Vector2 = cages[i]["pos"]
		draw_rect(Rect2(cp2 + Vector2(-12, -12), Vector2(24, 24)), Color("d9b46a"), false, 2.0)
		draw_arc(cp2, 30.0, 0.0, TAU, 28, Color(red, 0.5), 1.5, true)
		var ch: float = float(cages[i]["channel"])
		if ch > 0.0:
			draw_arc(cp2, 22.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(ch / 4.0, 0.0, 1.0), 28, cyan, 3.0, true)
		if font != null:
			draw_string(font, cp2 + Vector2(-40, -22), "Пленник" + (" %.1f" % ch if ch > 0.0 else ""), HORIZONTAL_ALIGNMENT_CENTER, 80, 12, red)
	# Портал
	var pc: Color = cyan if portal_active else Color(0.55, 0.6, 0.65, 0.75)
	draw_arc(portal_pos, 42.0, 0.0, TAU, 36, pc, 4.0, true)
	if portal_active:
		draw_arc(portal_pos, 30.0, 0.0, TAU, 30, Color(cyan, 0.6), 2.0, true)
	if font != null:
		draw_string(font, portal_pos + Vector2(-55, -56), "Портал" + (" ✓" if portal_active else ""), HORIZONTAL_ALIGNMENT_CENTER, 110, 15, pc)
	# Обряд
	if mode != "portal" and ritual_pos != Vector2.ZERO:
		var rc: Color = red if ritual_cooldown > 0.0 else (cyan if (portal_active and rescued >= required_rescues) else Color(0.6, 0.6, 0.6, 0.7))
		draw_arc(ritual_pos, 104.0, 0.0, TAU, 48, Color(rc, 0.35), 2.0, true)
		if ritual_hold > 0.0:
			draw_arc(ritual_pos, 104.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(ritual_hold / ritual_required, 0.0, 1.0), 64, cyan, 5.0, true)
		if font != null:
			draw_string(font, ritual_pos + Vector2(-70, -118), "Обряд %d/%dс" % [int(ritual_hold), int(ritual_required)], HORIZONTAL_ALIGNMENT_CENTER, 140, 15, rc)
