extends Node2D
## Сторожевая башня на стоянке короля (улучшение watchtower).
## Гоблин-лучник не входит в отряд, не занимает лимит 20 и не выбирается игроком.
## Приоритет целей: враги с hunts_king / роль raider; не стреляет по жителям,
## крысам стоянки и карательным отрядам. Сносится вместе со стоянкой.

const MAX_HP_DEFAULT := 80
const ATTACK_DAMAGE_DEFAULT := 4
const ATTACK_RANGE_DEFAULT := 280.0
const ATTACK_COOLDOWN_DEFAULT := 1.2

var world: Node = null
var map: Node = null
var camp: Node = null
var is_watchtower: bool = true
var hp: int = MAX_HP_DEFAULT
var max_hp: int = MAX_HP_DEFAULT
var attack_damage: int = ATTACK_DAMAGE_DEFAULT
var attack_range: float = ATTACK_RANGE_DEFAULT
var attack_cooldown: float = ATTACK_COOLDOWN_DEFAULT
var _attack_cd: float = 0.0
var _target: Node2D = null
var _active: bool = true
var _destroyed: bool = false
var _hit_flash: float = 0.0
var _shot_flash: float = 0.0
var _aim_dir: Vector2 = Vector2.RIGHT
var _bob_t: float = 0.0


func setup(_world: Node, _map: Node, _camp: Node, pos: Vector2) -> void:
	world = _world
	map = _map
	camp = _camp
	hp = max_hp
	position = pos
	if is_inside_tree():
		global_position = pos


func _is_sim_active() -> bool:
	if world == null or not is_instance_valid(world):
		return false
	if world.has_method("is_sim_active"):
		return bool(world.is_sim_active())
	return true


func _is_valid_target(e: Variant) -> bool:
	if e == null or not is_instance_valid(e):
		return false
	if not ("global_position" in e):
		return false
	if "alive" in e and not bool(e.alive):
		return false
	if "is_camp_vermin" in e and bool(e.is_camp_vermin):
		return false
	if "is_villager" in e and bool(e.is_villager):
		return false
	if "is_human_soldier" in e and bool(e.is_human_soldier):
		return false
	if "is_punitive" in e and bool(e.is_punitive):
		return false
	if global_position.distance_to((e as Node2D).global_position) > attack_range:
		return false
	return true


func _is_priority_target(e: Variant) -> bool:
	if "hunts_king" in e and bool(e.hunts_king):
		return true
	if "role" in e and str(e.role) == "raider":
		return true
	return false


func _pick_target() -> Node2D:
	if world == null or not world.has_method("get_enemies"):
		return null
	var best: Node2D = null
	var best_prio: bool = false
	var best_d: float = INF
	for e: Variant in world.get_enemies():
		if not _is_valid_target(e):
			continue
		var d: float = global_position.distance_to((e as Node2D).global_position)
		var prio: bool = _is_priority_target(e)
		if best == null or (prio and not best_prio) or (prio == best_prio and d < best_d):
			best = e as Node2D
			best_prio = prio
			best_d = d
	return best


func _process(delta: float) -> void:
	_bob_t += delta
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_shot_flash = maxf(0.0, _shot_flash - delta)
	if not _active or _destroyed:
		return
	if not _is_sim_active():
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	if _target != null and not _is_valid_target(_target):
		_target = null
	if _target == null:
		_target = _pick_target()
	if _target == null:
		queue_redraw()
		return
	var to_target: Vector2 = _target.global_position - global_position
	if to_target.length_squared() > 0.0001:
		_aim_dir = to_target.normalized()
	if _attack_cd <= 0.0:
		_fire_at(_target)
	queue_redraw()


func _fire_at(target: Node2D) -> void:
	if target == null or not is_instance_valid(target):
		return
	_attack_cd = attack_cooldown
	_shot_flash = 0.14
	if world != null and world.has_method("inc_stat"):
		world.inc_stat("watchtower_shots_fired")
	var hp_before: int = int(target.hp) if "hp" in target else 0
	if target.has_method("take_damage"):
		target.take_damage(attack_damage, self)
	var hp_after: int = 0
	if is_instance_valid(target) and ("hp" in target):
		hp_after = int(target.hp)
	var dealt: int = maxi(0, hp_before - hp_after)
	if dealt > 0 and world != null and world.has_method("inc_stat"):
		world.inc_stat("watchtower_damage_dealt", dealt)
	if world != null and world.has_method("record_world_event"):
		world.record_world_event("watchtower_shot", {
			"x": global_position.x, "y": global_position.y,
			"target": str(target.name), "damage": dealt,
		})
	queue_redraw()


func take_damage(amount: int, _attacker: Node = null) -> void:
	if _destroyed or not _active or hp <= 0:
		return
	hp = maxi(0, hp - maxi(1, amount))
	_hit_flash = 0.3
	queue_redraw()
	if hp <= 0:
		_destroy()


func _destroy() -> void:
	if _destroyed:
		return
	_destroyed = true
	_active = false
	_target = null
	if world != null:
		if world.has_method("inc_stat"):
			world.inc_stat("watchtower_destroyed")
		if world.has_method("record_world_event"):
			var cid: int = int(camp.camp_id) if camp != null and is_instance_valid(camp) and ("camp_id" in camp) else -1
			world.record_world_event("watchtower_destroyed", {"x": global_position.x, "y": global_position.y, "camp_id": cid})
	visible = false
	if is_inside_tree():
		queue_free()


func on_camp_removed() -> void:
	# Стоянка разобрана — башня сносится без зачёта watchtower_destroyed.
	_active = false
	_destroyed = true
	_target = null
	visible = false


func _draw() -> void:
	var bob: float = sin(_bob_t * 2.0) * 1.0
	# Тень
	draw_circle(Vector2(0, 10), 15.0, Color(0, 0, 0, 0.18))
	# Опора-сруб
	var wood := Color(0.42, 0.30, 0.18)
	var wood_dark := Color(0.30, 0.20, 0.12)
	var wood_light := Color(0.56, 0.42, 0.25)
	draw_rect(Rect2(-9, -18 + bob, 18, 28), wood)
	draw_rect(Rect2(-9, -18 + bob, 18, 28), wood_dark, false, 1.5)
	draw_line(Vector2(-9, -12 + bob), Vector2(9, -2 + bob), wood_dark, 1.0)
	draw_line(Vector2(9, -12 + bob), Vector2(-9, -2 + bob), wood_dark, 1.0)
	# Настил
	draw_rect(Rect2(-14, -24 + bob, 28, 6), wood_light)
	draw_rect(Rect2(-14, -24 + bob, 28, 6), wood_dark, false, 1.0)
	# Перила
	draw_line(Vector2(-14, -30 + bob), Vector2(-6, -30 + bob), wood_dark, 2.0)
	draw_line(Vector2(6, -30 + bob), Vector2(14, -30 + bob), wood_dark, 2.0)
	# Гоблин-лучник наверху
	var skin := Color(0.45, 0.68, 0.28)
	var flash_mix: float = clampf(_hit_flash / 0.3, 0.0, 1.0)
	var body_col: Color = skin.lerp(Color(1.0, 0.45, 0.35), flash_mix * 0.7)
	draw_circle(Vector2(0, -34 + bob), 5.0, body_col)
	draw_circle(Vector2(-2, -36 + bob), 1.2, Color(1, 1, 0.9))
	draw_circle(Vector2(2, -36 + bob), 1.2, Color(1, 1, 0.9))
	# Лук и направление выстрела
	var dir: Vector2 = _aim_dir
	var perp := Vector2(-dir.y, dir.x)
	var hand: Vector2 = Vector2(0, -32 + bob) + dir * 5.0
	draw_line(hand + perp * 5.0, hand + dir * 3.0, Color(0.55, 0.38, 0.2), 1.5)
	draw_line(hand - perp * 5.0, hand + dir * 3.0, Color(0.55, 0.38, 0.2), 1.5)
	draw_line(hand + perp * 5.0, hand - perp * 5.0, Color(0.85, 0.85, 0.8, 0.8), 0.8)
	if _shot_flash > 0.0:
		draw_line(hand, hand + dir * 16.0, Color(1.0, 0.92, 0.55, 0.85), 1.8)
		draw_circle(hand + dir * 16.0, 2.0, Color(1.0, 0.95, 0.7, 0.9))
	# Крыша-навес
	var roof := PackedVector2Array([
		Vector2(-13, -44 + bob), Vector2(0, -54 + bob), Vector2(13, -44 + bob),
	])
	draw_colored_polygon(roof, Color(0.55, 0.25, 0.2))
	draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[0]]), Color(0.3, 0.14, 0.1), 1.2)
	# Полоска HP
	var ratio: float = clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	var bar_pos := Vector2(-16, -66 + bob)
	draw_rect(Rect2(bar_pos, Vector2(32, 4)), Color(0.1, 0.1, 0.1, 0.65))
	draw_rect(Rect2(bar_pos, Vector2(32.0 * ratio, 4)), Color(0.35, 0.8, 0.4, 0.95))
	draw_rect(Rect2(bar_pos, Vector2(32, 4)), Color(1, 1, 1, 0.4), false, 1.0)
	var f := ThemeDB.fallback_font
	if f != null:
		draw_string(f, Vector2(-34, -70 + bob), "Башня %d/%d" % [hp, max_hp], HORIZONTAL_ALIGNMENT_CENTER, 68, 9, Color(0.85, 0.95, 0.85, 0.9))
