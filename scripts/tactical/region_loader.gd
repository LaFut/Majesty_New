extends RefCounted
const State = preload("res://scripts/world/world_state.gd")

static func spawn_village(world, site: Dictionary, farm: State.VillageData) -> Village:
	var v := Village.new()
	v.name = "Village_%d" % site.id
	v.village_id = site.id
	v.village_type = site.type
	v.is_rich = site.rich
	v.map = world.map
	v.world = world
	v.display_name_ru = site.name
	v.apply_layout(world.map.world_to_grid(site.pos))
	world.add_child(v)
	v.global_position = site.pos
	if farm != null:
		v.start_campaign(farm)
	else:
		v.setup_villagers(site.peasants,true)
	return v
