extends RefCounted
const Enemy = preload("res://scripts/enemy.gd")

static func spawn(world, type: Enemy.EnemyType, pos: Vector2) -> Enemy:
	world.sim_stats["enemy_spawned"] = int(world.sim_stats.get("enemy_spawned",0)) + 1
	var e: Enemy = Enemy.new()
	e.enemy_type = type
	world.add_child(e)
	e.global_position = pos
	e.setup(world.map, world.king, world)
	configure(world, e, 16 + int(type) * 3)
	# Плавная эскалация, рассчитанная на час+: не взлетает за первые 10 минут.
	# Множители живут в Enemy и сохраняются при level-up (_recalc_stats).
	if world.world_pressure_level > 0:
		e.hp_mult = world.pressure_hp_mult(world.world_pressure_level)
		e.dmg_mult = 1.0 + minf(float(world.world_pressure_level) * 0.012, 0.55)
		e._recalc_stats()
		e.hp = e.max_hp
	world.enemies.append(e)
	world._mark_hostile_cache_dirty()
	return e

static func configure(world, e: Node, base_exp: int) -> void:
	e.level_cap = 2 + mini(4, int(world.world_pressure_level / 6))
	e.exp_to_next_base = base_exp
	e.exp_to_next = base_exp

static func at_home(world, type: Enemy.EnemyType, pos: Vector2, home: Vector2, patrol: Array[Vector2], smart: bool = false, lair: Node = null, role: String = "stray") -> Enemy:
	world.sim_stats["enemy_spawned"] = int(world.sim_stats.get("enemy_spawned",0)) + 1
	var e: Enemy = Enemy.new()
	e.enemy_type = type
	world.add_child(e)
	var safe_pos: Vector2 = world._snap_world_pos(pos)
	var safe_home: Vector2 = world._snap_world_pos(home)
	e.global_position = safe_pos
	e.setup(world.map, world.king, world, safe_home, patrol)
	if lair == null:
		configure(world, e, 16 + int(type) * 3)
	e.is_smart = smart or e.is_smart
	if type == Enemy.EnemyType.ARCHER:
		e.is_smart = true
	e.lair = lair
	e.lair_id = int(lair.lair_id) if lair != null and ("lair_id" in lair) else -1
	e.role = role
	world.enemies.append(e)
	world._mark_hostile_cache_dirty()
	return e

static func from_lair(world, lair: Node, type: int, role: String, is_sally: bool, attacker: Node = null) -> Node:
	if lair == null or not is_instance_valid(lair) or not lair.alive:
		return null
	if role != "defender" and not lair.can_spawn_more():
		world.inc_stat("lair_cap_blocked")
		lair.notify_cap_blocked("lair_cap_blocked")
		return null
	if not world._can_auto_spawn_enemy():
		world.inc_stat("global_cap_blocked")
		lair.notify_cap_blocked("global_cap_blocked")
		world.record_world_event("global_cap_blocked", {"enemies": world.get_enemies().size(), "cap": world.global_auto_enemy_cap(), "source": "lair", "lair_id": lair.lair_id})
		return null
	var rng: RandomNumberGenerator = lair.rng
	var pos: Vector2 = lair.global_position + Vector2(rng.randf_range(-22.0, 22.0), rng.randf_range(-22.0, 22.0))
	var patrol: Array[Vector2] = []
	if lair.poi_type == "bandit_camp" and role == "resident":
		patrol = [
			world._snap_world_pos(lair.global_position + Vector2(80, 0)),
			world._snap_world_pos(lair.global_position + Vector2(-70, 30)),
			world._snap_world_pos(lair.global_position + Vector2(0, -70)),
		]
	var e: Enemy = at_home(world, type as Enemy.EnemyType, pos, lair.global_position, patrol, role == "defender" or type == Enemy.EnemyType.ARCHER, lair, role)
	var map_scale: float = maxf(1.0, float(world.map.map_width) / 64.0) if world.map != null and ("map_width" in world.map) else 1.0
	e.roam_radius = float(lair.roam_radius) * minf(map_scale, 1.25)
	e.sally_duration = float(lair.sally_duration)
	e.retreat_hp_ratio = 0.0 if role == "defender" else float(lair.retreat_hp_ratio)
	# Сначала общая прогрессия (exp-порог), затем кап уровня логова — иначе он затирается.
	configure(world, e, 14 + int(type) * 4)
	e.level_cap = int(lair.level_cap) + mini(3, int(world.world_pressure_level / 5))
	for step in range(lair.training):
		e.gain_exp(e.exp_to_next)
	if role == "defender":
		e.leash_radius = 280.0
		e._target_memory_timer = 8.0
		if attacker != null and is_instance_valid(attacker):
			e.last_seen_pos = attacker.global_position
			e._target = attacker
		world.inc_stat("lair_defender_spawn")
		world.record_world_event("lair_defender_spawn", {"lair_id": lair.lair_id, "type": str(type), "enemy": e.name, "bound": lair.get_bound_count(), "cap": lair.effective_bound_cap()})
		if attacker != null and is_instance_valid(attacker):
			e._enter_state(Enemy.EnemyState.ALERT)
			e.search_timer = 8.0
		else:
			e._enter_state(Enemy.EnemyState.GUARD)
	elif is_sally:
		e._roam_timer = e.sally_duration
		world.inc_stat("lair_sally")
		world.record_world_event("lair_sally", {"lair_id": lair.lair_id, "type": str(type), "enemy": e.name, "bound": lair.get_bound_count(), "cap": lair.effective_bound_cap()})
		e._enter_state(Enemy.EnemyState.ROAM)
		e._pick_roam_target()
	return e
