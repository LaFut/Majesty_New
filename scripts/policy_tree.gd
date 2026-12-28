extends RefCounted
class_name PolicyTree

## Дерево решений v2 (Scored Decision Tree) — гибрид с Utility AI.
## Фазы: SAFETY → LOYALTY → SOCIAL → NEEDS (взвешенный выбор по потребностям).
## Каждый лист возвращает action, path, weight, confidence, reason, alternatives и trace
## (посещённые узлы с ветками — для «живого» дерева на дашборде).
## P1-A: пороги/гейты синхронизированы с goblin_brain.gd и goblin_combat_planner.gd
## (ratio >= required, reach/leash/безопасность, экспедиция, барабан), а принудительный
## policy-побег убран — побег остаётся за _should_flee()/правилами носильщика в goblin.gd.

const GoblinBrainScript = preload("res://scripts/goblin_brain.gd")
const LAIR_RATIO_REQUIRED_DEFAULT := 0.75 # calc_required_attack_ratio(1.0, false) в goblin_combat_planner.gd

static func _leaf(action: String, path: String, node_id: String, node_type: String, reason: String,
		weight: float = 1.0, confidence: float = 1.0, alternatives: Array = [], trace: Array = []) -> Dictionary:
	if alternatives.is_empty():
		alternatives = [{"action": "wander", "weight": 0.20}]
	return {
		"action": action,
		"path": path,
		"node_id": node_id,
		"node_type": node_type,
		"reason": reason,
		"weight": weight,
		"confidence": confidence,
		"alternatives": alternatives,
		"trace": trace,
	}

static func _tr(node_id: String, node_type: String, branch: String) -> Dictionary:
	return {"node": node_id, "type": node_type, "branch": branch}

static func _stim_node(g: Node, kind: String) -> Node2D:
	if not g.has_method("_find_nearest_stimulus"):
		return null
	var s: Variant = g._find_nearest_stimulus(kind)
	if s == null or not is_instance_valid(s) or not (s is Node2D):
		return null
	return s as Node2D

static func _stim_dist(g: Node, kind: String) -> float:
	var n: Node2D = _stim_node(g, kind)
	if n == null:
		return 9999.0
	return (g as Node2D).global_position.distance_to(n.global_position)

static func _build_context(g: Node) -> Dictionary:
	var hp_ratio: float = float(g.hp) / float(maxi(1, int(g.max_hp)))
	var motivation: float = clampf(float(g.carry_motivation) / 100.0, 0.0, 1.0)
	var king: Variant = g.king if "king" in g else null
	var king_under_attack: bool = false
	if g.has_method("_king_in_danger"):
		king_under_attack = bool(g._king_in_danger())
	elif king != null and is_instance_valid(king) and ("under_attack_timer" in king) and float(king.under_attack_timer) > 0.0:
		king_under_attack = true
	var world: Variant = g.world if "world" in g else null
	var nearest_enemy_dist: float = 9999.0
	var enemy_power_ratio: float = 0.0
	var plan_cache: Dictionary = {}
	if g.has_method("_find_nearest_enemy"):
		var e: Variant = g._find_nearest_enemy()
		if e != null and is_instance_valid(e):
			nearest_enemy_dist = (g as Node2D).global_position.distance_to((e as Node2D).global_position)
			if nearest_enemy_dist <= 300.0 and g.has_method("_best_attack_plan"):
				plan_cache = g._best_attack_plan(false)
				enemy_power_ratio = float(plan_cache.get("ratio", 0.0))
	if "policy_attack_plan_cache" in g:
		g.policy_attack_plan_cache = plan_cache
	var attack_plan_ok: bool = not plan_cache.is_empty() \
		and plan_cache.get("target", null) != null and not bool(plan_cache.get("rejected", false))
	var attack_required: float = float(plan_cache.get("required", Goblin.ATTACK_RATIO_REQUIRED))
	var engage_locked: bool = ("_engage_lock_cd" in g) and float(g._engage_lock_cd) > 0.0
	var under_attack: bool = bool(g._under_attack_now()) if g.has_method("_under_attack_now") else false
	var path_locked: bool = ("_path_fail_cd" in g) and float(g._path_fail_cd) > 0.0
	var leash: float = float(g._personal_leash()) if g.has_method("_personal_leash") else 300.0
	var allies_nearby: int = 0
	if world != null and world.has_method("get_goblins"):
		for other: Variant in world.get_goblins():
			if other == g or not is_instance_valid(other):
				continue
			if (g as Node2D).global_position.distance_to((other as Node2D).global_position) <= float(g.ALLY_JOIN_RADIUS):
				allies_nearby += 1
	var carry_need: float = 0.0
	if g.has_method("_carry_need_factor"):
		carry_need = float(g._carry_need_factor())
	var has_lair_bounty: bool = false
	if g.has_method("_has_lair_bounty"):
		has_lair_bounty = bool(g._has_lair_bounty())
	var lair_plan_cache: Dictionary = {}
	if has_lair_bounty and not under_attack and not engage_locked and g.has_method("_best_lair_attack_plan") \
			and world != null and world.has_method("get_lairs"):
		lair_plan_cache = g._best_lair_attack_plan()
	if "policy_lair_plan_cache" in g:
		g.policy_lair_plan_cache = lair_plan_cache
	var lair_plan_ok: bool = not lair_plan_cache.is_empty() \
		and lair_plan_cache.get("target", null) != null and not bool(lair_plan_cache.get("rejected", false))
	var lair_ratio: float = float(lair_plan_cache.get("ratio", 0.0))
	var lair_required: float = float(lair_plan_cache.get("required", LAIR_RATIO_REQUIRED_DEFAULT))
	var village_hint: Dictionary = {}
	if g.has_method("_village_raid_hint"):
		village_hint = g._village_raid_hint()
	var raid_candidate: Dictionary = {}
	if world != null and world.has_method("get_villages") and g.has_method("_find_raid_candidate"):
		raid_candidate = g._find_raid_candidate()
	var escort_active: bool = false
	if g.has_method("_should_escort_king"):
		escort_active = bool(g._should_escort_king())
	var dr: Dictionary = {}
	if "drives" in g and g.drives is Dictionary:
		dr = (g.drives as Dictionary).duplicate()
	var free_self: bool = bool(g._free_for_self()) if g.has_method("_free_for_self") else false
	var archer_seek_ally: bool = false
	var archer_can_seek: bool = false
	if "goblin_type" in g and int(g.goblin_type) == int(Goblin.GoblinType.ARCHER):
		archer_can_seek = not (("state" in g) and int(g.state) in [
			int(Goblin.State.CARRYING), int(Goblin.State.FLEEING), int(Goblin.State.HEALING)
		])
	if archer_can_seek and nearest_enemy_dist < 80.0 and g.has_method("_find_nearest_ally"):
		archer_seek_ally = g._find_nearest_ally(320.0) != null
	var drummer_follow: bool = false
	if "goblin_type" in g and int(g.goblin_type) == int(Goblin.GoblinType.DRUMMER):
		if g.has_method("_drummer_follow_needed"):
			drummer_follow = bool(g._drummer_follow_needed())
		elif free_self and ("_assigned_warrior" in g) and g._assigned_warrior != null and is_instance_valid(g._assigned_warrior):
			drummer_follow = (g as Node2D).global_position.distance_to((g._assigned_warrior as Node2D).global_position) > 80.0
	var pack_follow: bool = false
	if "goblin_type" in g and int(g.goblin_type) != int(Goblin.GoblinType.ARCHER) \
			and int(g.goblin_type) != int(Goblin.GoblinType.DRUMMER):
		if g.has_method("_pack_follow_needed"):
			pack_follow = bool(g._pack_follow_needed())
		elif free_self and ("_pack_leader" in g) and g._pack_leader != null and is_instance_valid(g._pack_leader):
			pack_follow = float(dr.get("pack", 0.0)) > 0.3 and (g as Node2D).global_position.distance_to((g._pack_leader as Node2D).global_position) > 60.0
	var current_action: String = str(g._current_choice) if "_current_choice" in g else ""
	# --- Needs-контекст (P1-A): те же цели/гейты, что и в goblin_brain.gd ---
	var king_needs_carrier: bool = false
	if king != null and is_instance_valid(king) and ("has_target" in king) and bool(king.has_target) \
			and king.has_method("has_free_slot") and king.has_free_slot():
		king_needs_carrier = float(g.carry_motivation) > 5.0
	var carry_score: float = 0.0
	if "king" in g:
		carry_score = GoblinBrainScript.carry_score_raw(g)
	var gold_blocked: bool = false
	var gold_candidate: Dictionary = {}
	if "brain" in g and g.brain != null:
		gold_blocked = bool(g.brain._gold_safety_blocked(g))
		if world != null and world.has_method("get_stimuli"):
			gold_candidate = g.brain.evaluate_gold(g, free_self)
	var food_node: Node2D = _stim_node(g, "food")
	var food_dist: float = 9999.0
	if food_node != null:
		food_dist = (g as Node2D).global_position.distance_to(food_node.global_position)
	var explore_node: Node2D = _stim_node(g, "explore")
	var explore_dist: float = 9999.0
	var explore_reward_mult: float = 1.0
	if explore_node != null:
		explore_dist = (g as Node2D).global_position.distance_to(explore_node.global_position)
		if "power" in explore_node:
			explore_reward_mult += float(explore_node.power) * 0.25
		if "reward_gold" in explore_node:
			explore_reward_mult += clampf(float(explore_node.reward_gold) / 20.0, 0.0, 0.6)
	var stone_node: Node2D = _stim_node(g, "stone")
	var stone_dist: float = 9999.0
	var stone_home_dist: float = 9999.0
	var stone_scared: bool = false
	if stone_node != null:
		stone_dist = (g as Node2D).global_position.distance_to(stone_node.global_position)
		if g.has_method("_home_pos"):
			stone_home_dist = stone_node.global_position.distance_to(g._home_pos())
		if nearest_enemy_dist < 150.0 or (stone_dist < nearest_enemy_dist and nearest_enemy_dist < 210.0):
			stone_scared = true
		if king_under_attack or under_attack:
			stone_scared = true
	var flag_node: Node2D = _stim_node(g, "collection_flag")
	var collect_flag_dist: float = 9999.0
	var flag_taken: bool = false
	var flag_unsafe: bool = false
	if flag_node != null:
		collect_flag_dist = (g as Node2D).global_position.distance_to(flag_node.global_position)
		flag_taken = ("taken" in flag_node) and bool(flag_node.taken)
		if g.has_method("_flag_node_unsafe"):
			flag_unsafe = bool(g._flag_node_unsafe(flag_node.global_position))
	var exp_candidate: Dictionary = {}
	if "brain" in g and g.brain != null and world != null and ("expedition" in world):
		exp_candidate = g.brain.evaluate_expedition(g, path_locked)
	var drum_inf: float = float(g._stimulus_influence("drum")) if g.has_method("_stimulus_influence") else 0.0
	var bravado_eff: float = float(g._bravado_effective()) if g.has_method("_bravado_effective") else float(dr.get("bravado", 0.0))
	var skill_gold_desire: float = float(g._skill_gold_desire_bonus()) if g.has_method("_skill_gold_desire_bonus") else 0.0
	var roam_active: bool = ("_roam_timer" in g) and float(g._roam_timer) > 0.0
	return {
		"hp_ratio": hp_ratio,
		"current_action": current_action,
		"goblin_type": int(g.goblin_type) if "goblin_type" in g else -1,
		"motivation": motivation,
		"king_under_attack": king_under_attack,
		"nearest_enemy_dist": nearest_enemy_dist,
		"enemy_power_ratio": enemy_power_ratio,
		"attack_plan_ok": attack_plan_ok,
		"attack_required": attack_required,
		"attack_plan_rejected": plan_cache.get("rejected", false),
		"allies_nearby": allies_nearby,
		"carry_need": carry_need,
		"carry_score": carry_score,
		"king_needs_carrier": king_needs_carrier,
		"has_lair_bounty": has_lair_bounty,
		"lair_plan_ok": lair_plan_ok,
		"lair_ratio": lair_ratio,
		"lair_required": lair_required,
		"village_raid_marked": bool(village_hint.get("marked", false)),
		"village_raid_dist": float(village_hint.get("dist", 9999.0)),
		"raid_available": not raid_candidate.is_empty(),
		"raid_marked": bool(raid_candidate.get("marked", false)),
		"raid_score": float(raid_candidate.get("score", 0.0)),
		"raid_ratio": float(raid_candidate.get("ratio", 0.0)),
		"raid_required": float(raid_candidate.get("required", 0.0)),
		"escort_active": escort_active,
		"archer_seek_ally": archer_seek_ally,
		"drummer_follow": drummer_follow,
		"pack_follow": pack_follow,
		"drives": dr,
		"path_locked": path_locked,
		"free_self": free_self,
		"leash": leash,
		"under_attack": under_attack,
		"engage_locked": engage_locked,
		"personality": str(g.personality) if "personality" in g else "",
		"bravado_effective": bravado_eff,
		"skill_gold_desire": skill_gold_desire,
		"roam_active": roam_active,
		"drum_influence": drum_inf,
		"drum_dist": _stim_dist(g, "drum"),
		"food_dist": food_dist,
		"gold_dist": float(gold_candidate.get("dist", 9999.0)),
		"gold_candidate_ok": not gold_candidate.is_empty(),
		"gold_score": float(gold_candidate.get("score", 0.0)),
		"gold_blocked": gold_blocked,
		"gold_home_dist": float(gold_candidate.get("home_dist", 0.0)),
		"gold_reach": maxf(leash * 2.2, 220.0),
		"gold_lure": bool(gold_candidate.get("lure", false)),
		"explore_dist": explore_dist,
		"explore_eligible": float(g._explore_eligible()) if g.has_method("_explore_eligible") else 1.0,
		"explore_reward_mult": explore_reward_mult,
		"stone_dist": stone_dist,
		"stones": int(g.stones) if "stones" in g else 0,
		"stone_home_dist": stone_home_dist,
		"stone_scared": stone_scared,
		"collect_flag_dist": collect_flag_dist,
		"flag_taken": flag_taken,
		"flag_unsafe": flag_unsafe,
		"flag_revisit_cd": float(g._flag_revisit_cd) if "_flag_revisit_cd" in g else 0.0,
		"expedition_action": str(exp_candidate.get("action", "")),
		"expedition_score": float(exp_candidate.get("score", 0.0)),
	}

static func evaluate_ctx(ctx: Dictionary) -> Dictionary:
	var hp_ratio: float = float(ctx.get("hp_ratio", 1.0))
	var motivation: float = float(ctx.get("motivation", 1.0))
	var nearest_enemy_dist: float = float(ctx.get("nearest_enemy_dist", 9999.0))
	var enemy_power_ratio: float = float(ctx.get("enemy_power_ratio", 0.0))
	var allies_nearby: int = int(ctx.get("allies_nearby", 0))
	var carry_need: float = float(ctx.get("carry_need", 0.0))
	var king_under_attack: bool = bool(ctx.get("king_under_attack", false))
	var has_lair_bounty: bool = bool(ctx.get("has_lair_bounty", false))
	var escort_active: bool = bool(ctx.get("escort_active", false))
	var food_dist: float = float(ctx.get("food_dist", 9999.0))
	var gold_dist: float = float(ctx.get("gold_dist", 9999.0))
	var explore_dist: float = float(ctx.get("explore_dist", 9999.0))
	var explore_eligible: float = float(ctx.get("explore_eligible", 1.0))
	var stone_dist: float = float(ctx.get("stone_dist", 9999.0))
	var stones: int = int(ctx.get("stones", 0))
	var collect_flag_dist: float = float(ctx.get("collect_flag_dist", 9999.0))
	var path_locked: bool = bool(ctx.get("path_locked", false))
	var free_self: bool = bool(ctx.get("free_self", true))
	var leash: float = float(ctx.get("leash", 300.0))
	var under_attack: bool = bool(ctx.get("under_attack", false))
	var engage_locked: bool = bool(ctx.get("engage_locked", false))
	var attack_plan_ok: bool = bool(ctx.get("attack_plan_ok", true))
	var attack_required: float = float(ctx.get("attack_required", Goblin.ATTACK_RATIO_REQUIRED))
	var lair_plan_ok: bool = bool(ctx.get("lair_plan_ok", false))
	var lair_ratio: float = float(ctx.get("lair_ratio", 0.0))
	var lair_required: float = float(ctx.get("lair_required", LAIR_RATIO_REQUIRED_DEFAULT))
	var goblin_type_ctx: int = int(ctx.get("goblin_type", -1))
	var is_warrior_ctx: bool = goblin_type_ctx == int(Goblin.GoblinType.WARRIOR)
	var trace: Array = []

	# --- SAFETY ---
	if hp_ratio < Goblin.FLEE_HP_RATIO:
		trace.append(_tr("safety_hp30", "safety", "yes"))
		return _leaf("flee", "hp<0.25 → flee", "safety_hp30", "safety",
			"HP ниже 25% — бежать", 1.0, 1.0, [], trace)
	trace.append(_tr("safety_hp30", "safety", "no"))
	if hp_ratio < 0.50 and nearest_enemy_dist < 120.0:
		trace.append(_tr("safety_hp50", "safety", "yes"))
		if allies_nearby >= 2 and attack_plan_ok and enemy_power_ratio >= attack_required:
			trace.append(_tr("safety_hp50_support", "safety", "yes"))
			return _leaf("attack", "hp<0.50 & enemy<120 & allies>=2 & ratio>=required → attack",
				"safety_hp50_support", "safety", "Ранен, но есть поддержка и перевес — атаковать", 0.9, 0.85, [], trace)
		trace.append(_tr("safety_hp50_support", "safety", "no"))
		return _leaf("flee", "hp<0.50 & enemy<120 & no support → flee",
			"safety_hp50", "safety", "Ранен, враг рядом, поддержки нет — бежать", 0.9, 0.9, [], trace)
	trace.append(_tr("safety_hp50", "safety", "no"))

	# --- LOYALTY ---
	if king_under_attack:
		trace.append(_tr("loyalty_king", "loyalty", "yes"))
		if hp_ratio < 0.35 and allies_nearby == 0:
			trace.append(_tr("loyalty_king_alone", "loyalty", "yes"))
			return _leaf("flee", "king_under_attack & hp<0.35 & alone → flee",
				"loyalty_king_alone", "loyalty", "Король в опасности, но я слишком слаб и один — бежать", 0.7, 0.8, [], trace)
		trace.append(_tr("loyalty_king_alone", "loyalty", "no"))
		return _leaf("defend_king", "king_under_attack → defend_king",
			"loyalty_king", "loyalty", "Король в опасности — защищать", 1.0, 0.95, [], trace)
	trace.append(_tr("loyalty_king", "loyalty", "no"))

	# --- SOCIAL ---
	if escort_active:
		trace.append(_tr("social_escort", "social", "yes"))
		return _leaf("escort", "king carried & moving → escort",
			"social_escort", "social", "Король движется на носилках — сопровождать", 0.8, 0.9, [], trace)
	trace.append(_tr("social_escort", "social", "no"))
	if bool(ctx.get("drummer_follow", false)):
		trace.append(_tr("social_drummer", "social", "yes"))
		return _leaf("follow_warrior", "drummer far from assigned warrior → follow_warrior",
			"social_drummer", "social", "Барабанщик идёт к своему воину, чтобы подбадривать его", 0.7, 0.85, [], trace)
	trace.append(_tr("social_drummer", "social", "no"))
	if bool(ctx.get("archer_seek_ally", false)):
		trace.append(_tr("social_archer", "social", "yes"))
		return _leaf("seek_ally", "archer alone & enemy<80 → seek_ally",
			"social_archer", "social", "Лучник в опасности — идёт к ближайшему союзнику", 0.7, 0.85, [], trace)
	trace.append(_tr("social_archer", "social", "no"))
	if bool(ctx.get("pack_follow", false)):
		trace.append(_tr("social_pack", "social", "yes"))
		return _leaf("follow_pack", "pack drive>0.3 & leader far → follow_pack",
			"social_pack", "social", "Тянется к стае и идёт за лидером", 0.5, 0.75, [], trace)
	trace.append(_tr("social_pack", "social", "no"))

	# --- NEEDS (scored layer) ---
	var dr: Dictionary = ctx.get("drives", {}) if ctx.get("drives", {}) is Dictionary else {}
	var d_hunger: float = float(dr.get("hunger", 0.0))
	var d_safety: float = float(dr.get("safety", 0.0))
	var d_greed: float = float(dr.get("greed", 0.0))
	var d_loyalty: float = float(dr.get("loyalty", 0.0))
	var d_pack: float = float(dr.get("pack", 0.0))
	var d_bravado: float = float(dr.get("bravado", 0.0))
	var d_fatigue: float = float(dr.get("fatigue", 0.0))
	var d_fear: float = float(dr.get("fear", 0.0))
	var bravado_effective: float = float(ctx.get("bravado_effective", d_bravado))
	var carry_score: float = float(ctx.get("carry_score", 0.0))
	var king_needs_carrier: bool = bool(ctx.get("king_needs_carrier", false))
	var skill_gold_desire: float = float(ctx.get("skill_gold_desire", 0.0))
	var drum_influence: float = float(ctx.get("drum_influence", 0.0))
	var personality: String = str(ctx.get("personality", ""))
	var roam_active: bool = bool(ctx.get("roam_active", false))
	var cand: Dictionary = {}

	# Переноска (порог оставлен как есть до P2).
	if carry_need > 0.3 and motivation > 0.4:
		cand["carry"] = 0.35 + 0.25 * carry_need + 0.25 * motivation + d_loyalty * 0.05 + d_pack * 0.05
	# Штурм логова — строго по плану логова (ratio >= required), не по силе случайного врага.
	if has_lair_bounty and lair_plan_ok and lair_ratio >= lair_required and not under_attack and not engage_locked:
		cand["attack_lair"] = 0.65 + 0.15 * minf(lair_ratio, 2.0) + d_greed * 0.10 + d_bravado * 0.10
	# Грабёж деревни — тот же кандидат, что нашёл _find_raid_candidate() в goblin.gd.
	var raid_available: bool = bool(ctx.get("raid_available", bool(ctx.get("village_raid_marked", false))))
	if raid_available:
		var raid_base: float = float(ctx.get("raid_score", 0.80 + d_greed * 0.15 + d_bravado * 0.05 + d_pack * 0.05))
		var raid_req: float = float(ctx.get("raid_required", 0.0))
		if raid_req <= 0.0 or float(ctx.get("raid_ratio", raid_req)) >= raid_req:
			cand["raid_village"] = raid_base
	# Атака — только если планировщик принял план и ratio >= required.
	if attack_plan_ok and enemy_power_ratio >= attack_required and nearest_enemy_dist < 300.0 and not engage_locked:
		var attack_sc: float = 0.35 + 0.15 * minf(enemy_power_ratio, 2.0) + 0.10 * (1.0 - nearest_enemy_dist / 300.0) + d_bravado * 0.20 + d_pack * 0.05
		if is_warrior_ctx:
			attack_sc *= 1.6
		cand["attack"] = attack_sc
	# Еда — формула goblin_brain.evaluate_needs (reach от поводка, порог > 0.10).
	var food_avail: bool = false
	var food_reach: float = minf(600.0, maxf(220.0, leash * 1.5))
	if not path_locked and food_dist <= food_reach:
		var prox_food: float = 1.0 - clampf(food_dist / 600.0, 0.0, 1.0)
		var motiv_pct: float = motivation * 100.0
		var food_need: float = clampf((65.0 - motiv_pct) / 65.0, 0.0, 1.0)
		var food_seek: float = 0.0
		if food_need > 0.0 and prox_food > 0.0:
			var role_food: float = 1.15
			if goblin_type_ctx == int(Goblin.GoblinType.GATHERER):
				role_food = 0.85
			elif goblin_type_ctx != int(Goblin.GoblinType.CARRIER):
				role_food = 0.95
			food_seek = (0.22 + 0.50 * food_need) * prox_food * role_food
			if not free_self:
				food_seek *= 0.35
		elif free_self and motiv_pct < 85.0 and prox_food > 0.0:
			food_seek = prox_food * 0.22
		food_seek += d_fatigue * 0.06
		if food_seek > 0.10:
			cand["eat_food"] = food_seek
			food_avail = true
	# Золото — гейты evaluate_gold (reach/safety/кулдаун), score из кандидата мозга или fallback-формула.
	var gold_avail: bool = false
	var gold_blocked: bool = bool(ctx.get("gold_blocked", false))
	var gold_home_dist: float = float(ctx.get("gold_home_dist", 0.0))
	var gold_reach: float = float(ctx.get("gold_reach", maxf(leash * 2.2, 220.0)))
	var gold_lure: bool = bool(ctx.get("gold_lure", false))
	if ctx.has("gold_candidate_ok"):
		gold_avail = bool(ctx.get("gold_candidate_ok", false)) and not gold_blocked
	elif not path_locked and not gold_blocked and gold_dist < 600.0 and gold_home_dist <= gold_reach:
		gold_avail = true
	if gold_avail:
		if ctx.has("gold_score"):
			cand["gold"] = float(ctx.get("gold_score", 0.0))
		else:
			var prox_gold: float = 1.0 - clampf(gold_dist / 600.0, 0.0, 1.0)
			var home_factor: float = 1.0
			if gold_home_dist > leash * 1.2:
				var t_home: float = clampf((gold_home_dist - leash * 1.2) / maxf(gold_reach - leash * 1.2, 1.0), 0.0, 1.0)
				home_factor = lerpf(0.85, 0.55, t_home)
			var gold_sc: float = prox_gold * 1.25 * home_factor
			if gold_lure:
				gold_sc *= 1.22
			if goblin_type_ctx == int(Goblin.GoblinType.GATHERER):
				gold_sc *= 1.35
			elif goblin_type_ctx == int(Goblin.GoblinType.WARRIOR):
				gold_sc *= 0.55
			elif goblin_type_ctx == int(Goblin.GoblinType.CARRIER):
				gold_sc *= 0.90
			elif goblin_type_ctx == int(Goblin.GoblinType.ARCHER):
				gold_sc *= 0.95
			elif goblin_type_ctx == int(Goblin.GoblinType.DRUMMER):
				gold_sc *= 0.80
			if personality == "greedy":
				gold_sc *= 1.35
			elif personality == "coward":
				gold_sc *= 0.85
			if not free_self:
				gold_sc *= 0.35 if king_needs_carrier else 0.55
			gold_sc += d_greed * 0.22
			if not gold_lure:
				gold_sc += skill_gold_desire
			if not free_self:
				gold_sc = minf(gold_sc, 0.30 if king_needs_carrier else 0.42)
			cand["gold"] = gold_sc
	# Разведка — clamp(leash*2.5, 200, 700) и множители мозга (eligibility не зануляет).
	var explore_avail: bool = false
	var explore_range: float = clampf(leash * 2.5, 200.0, 700.0)
	if not path_locked and explore_eligible > 0.0 and explore_dist <= explore_range:
		var explore_reward_mult: float = float(ctx.get("explore_reward_mult", 1.0))
		var prox_exp: float = 1.0 - clampf(explore_dist / explore_range, 0.0, 1.0)
		var elig_factor: float = 0.65 + 0.35 * clampf(explore_eligible, 0.0, 1.0)
		var explore_sc: float = (0.30 + 0.35 * prox_exp + 0.12 * bravado_effective) * explore_reward_mult * elig_factor
		if carry_score > 0.4:
			explore_sc *= 0.55
		if not free_self and explore_dist > 120.0:
			explore_sc *= 0.15
		explore_sc += d_greed * 0.12 + d_bravado * 0.10 + (1.0 - d_fear) * 0.04
		explore_sc += skill_gold_desire * 0.8
		if roam_active and explore_dist < 400.0:
			explore_sc *= 1.5
		cand["explore"] = explore_sc
		explore_avail = true
	# Камни — формула _stone_motivation + home/страх/переноска.
	var stone_avail: bool = false
	var stone_home_dist: float = float(ctx.get("stone_home_dist", 0.0))
	var stone_scared: bool = bool(ctx.get("stone_scared", false))
	if not path_locked and stones < 5 and stone_dist < 650.0 and stone_home_dist <= leash * 2.4:
		var stones_n: int = clampi(stones, 0, 5)
		var carry_drive: float = clampf(motivation + drum_influence * 0.6, 0.0, 1.0)
		var prox_st: float = 1.0 - clampf(stone_dist / 650.0, 0.0, 1.0)
		var urgency: float = 1.0 - 0.185 * float(stones_n)
		var stone_sc: float = prox_st * (0.26 + 0.36 * urgency)
		if not free_self:
			stone_sc *= 0.55
		stone_sc *= lerpf(1.0, 0.78, clampf(carry_drive, 0.0, 1.0))
		if goblin_type_ctx == int(Goblin.GoblinType.PEON):
			stone_sc *= 1.15
		elif goblin_type_ctx == int(Goblin.GoblinType.GATHERER):
			stone_sc *= 1.20
		elif goblin_type_ctx in [int(Goblin.GoblinType.WARRIOR), int(Goblin.GoblinType.ARCHER), int(Goblin.GoblinType.DRUMMER)]:
			stone_sc *= 0.75
		if personality == "greedy":
			stone_sc *= 0.85
		elif personality == "brave":
			stone_sc *= 1.05
		if stones_n >= 3:
			stone_sc *= 0.72
		stone_sc = clampf(stone_sc, 0.0, 0.65)
		if stone_home_dist > leash * 1.2:
			var t_far: float = clampf((stone_home_dist - leash * 1.2) / maxf(leash * 1.2, 1.0), 0.0, 1.0)
			stone_sc *= lerpf(1.0, 0.40, t_far)
		if stone_scared:
			stone_sc = minf(stone_sc, 0.06)
		elif king_needs_carrier:
			stone_sc = minf(stone_sc, carry_score * 0.80)
		cand["stone"] = stone_sc
		stone_avail = true
	# Флаг сбора — гейты evaluate_collection_flag; при low_score лист не добавляется.
	var flag_avail: bool = false
	var flag_revisit_cd: float = float(ctx.get("flag_revisit_cd", 0.0))
	var flag_taken: bool = bool(ctx.get("flag_taken", false))
	var flag_unsafe: bool = bool(ctx.get("flag_unsafe", false))
	if not path_locked and flag_revisit_cd <= 0.0 and not flag_taken and collect_flag_dist <= 900.0:
		var low_score: bool = flag_unsafe or hp_ratio < 0.45 or nearest_enemy_dist < 170.0 \
			or king_under_attack or under_attack
		if not low_score:
			var prox_cf: float = 1.0 - clampf(collect_flag_dist / 900.0, 0.0, 1.0)
			var cf_sc: float = (0.48 + 0.30 * prox_cf) * (0.92 + 0.16 * bravado_effective) \
				+ d_loyalty * 0.06 + d_pack * 0.04
			if personality == "coward":
				cf_sc *= 0.90
			elif personality == "brave":
				cf_sc *= 1.05
			if not free_self:
				cf_sc = minf(cf_sc * 0.30, minf(0.24, maxf(0.05, carry_score * 0.55)))
			cand["collect_flag"] = cf_sc
			flag_avail = true
	# Зов барабана — воин с влиянием барабана (тот же кандидат, что в evaluate_needs).
	var rally_avail: bool = false
	if not path_locked and goblin_type_ctx == int(Goblin.GoblinType.WARRIOR) and drum_influence > 0.1:
		cand["rally"] = drum_influence * 0.6
		rally_avail = true
	# Экспедиция — ключ/клетка из evaluate_expedition (гейты уже проверены в мозге).
	var exp_action: String = str(ctx.get("expedition_action", ""))
	var exp_avail: bool = false
	if (exp_action == "collect_key" or exp_action == "rescue_cage") and float(ctx.get("expedition_score", 0.0)) > 0.0:
		cand[exp_action] = float(ctx.get("expedition_score", 0.0))
		exp_avail = true

	# Базовый wander: бонус только когда рядом нет ни одного доступного стимула/кандидата.
	var no_stimulus_near: bool = not food_avail and not gold_avail and not explore_avail and not stone_avail \
		and not flag_avail and not raid_available and not rally_avail and not exp_avail and not has_lair_bounty
	var wander_base: float = 0.18 + d_bravado * 0.04 + d_greed * 0.04 + (0.135 if no_stimulus_near else 0.0)
	var scores: Dictionary = {"wander": wander_base}
	for key_c: Variant in cand.keys():
		scores[key_c] = cand[key_c]
	var reasons: Dictionary = {
		"carry": "Нужно нести носилки и есть мотивация",
		"attack_lair": "Есть награда за логово и план штурма выгоден",
		"raid_village": "Есть метка грабежа деревни — идти грабить",
		"attack": "Выгодная цель рядом",
		"eat_food": "Низкая мотивация и рядом еда",
		"gold": "Рядом золото",
		"explore": "Рядом флаг разведки",
		"stone": "Нужны камни для бросков",
		"collect_flag": "Флаг сбора — безопасная точка сбора",
		"rally": "Воин идёт на зов барабана",
		"collect_key": "Рядом ключ экспедиции — подобрать",
		"rescue_cage": "Рядом клетка экспедиции — освободить",
		"wander": "Нет срочных потребностей — бродить",
	}

	var best_action: String = "wander"
	var best_score: float = wander_base
	var current_action: String = str(ctx.get("current_action", ""))
	var ordered: Array = scores.keys()
	ordered.sort()
	for key: Variant in ordered:
		var sc: float = float(scores[key])
		# Микро-инерция: при близких весах дерево не дёргает текущее действие.
		if current_action != "" and str(key) == current_action:
			sc += 0.04
		if sc > best_score:
			best_score = sc
			best_action = str(key)
	var alts: Array = []
	for key: Variant in ordered:
		if str(key) == best_action:
			continue
		alts.append({"action": str(key), "weight": float(scores[key])})
	alts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.get("weight", 0.0)) > float(b.get("weight", 0.0)))
	if alts.size() > 3:
		alts = alts.slice(0, 3)
	var second: float = float(alts[0].get("weight", 0.0)) if alts.size() > 0 else 0.0
	var confidence: float = clampf(best_score / maxf(best_score + second, 0.001), 0.0, 1.0)
	trace.append(_tr("needs", "needs", best_action))
	return _leaf(best_action, "needs → %s" % best_action,
		"needs", "needs", str(reasons.get(best_action, best_action)), best_score, confidence, alts, trace)

static func evaluate(g: Node) -> Dictionary:
	return evaluate_ctx(_build_context(g))
