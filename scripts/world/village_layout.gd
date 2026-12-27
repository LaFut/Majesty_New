extends RefCounted
const VILLAGE_TYPE_NAMES := {"meadow": "Луговой хутор", "old_road": "Придорожный хутор", "dark_forest": "Лесная заимка", "bog": "Топяной хутор"}

static func fits(center_cell: Vector2i, map_ref: Node, village_type: String, is_rich: bool) -> bool:
	var walk: Dictionary = {}
	for dy in range(-4, 4):
		for dx in range(-5, 5):
			walk[Vector2i(dx, dy)] = map_ref.is_walkable(Vector2i(center_cell.x + dx, center_cell.y + dy))
	# 2x2 площадки под амбар и дома
	var patches2: Array = []
	for dy in range(-4, 3):
		for dx in range(-5, 4):
			if walk.get(Vector2i(dx, dy), false) and walk.get(Vector2i(dx + 1, dy), false) \
					and walk.get(Vector2i(dx, dy + 1), false) and walk.get(Vector2i(dx + 1, dy + 1), false):
				patches2.append({"dx": dx, "dy": dy})
	patches2.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: float = float(int(a["dx"])) * float(int(a["dx"])) + float(int(a["dy"])) * float(int(a["dy"]))
		var db: float = float(int(b["dx"])) * float(int(b["dx"])) + float(int(b["dy"])) * float(int(b["dy"]))
		return da < db)
	var req_houses: int = 6 if is_rich else (2 if village_type == "dark_forest" else 4)
	var req_gardens: int = 4 if is_rich else (2 if village_type == "dark_forest" else 3)
	if patches2.size() < req_houses + 1:
		return false
	var occ: Dictionary = {}
	# Амбар — самая центральная 2x2 площадка.
	var barn_p: Dictionary = patches2[0]
	_mark_2x2(occ, barn_p)
	# Дома — следующие свободные 2x2, по близости к центру.
	var houses := 0
	for p: Variant in patches2:
		if houses >= req_houses:
			break
		var pd: Dictionary = p
		if _overlaps_2x2(occ, pd):
			continue
		_mark_2x2(occ, pd)
		houses += 1
	if houses < req_houses:
		return false
	# Грядки 2x1 или 1x2.
	var g_patches: Array = []
	for dy in range(-4, 4):
		for dx in range(-5, 4):
			if walk.get(Vector2i(dx, dy), false) and walk.get(Vector2i(dx + 1, dy), false):
				g_patches.append({"dx": dx, "dy": dy, "w": 2, "h": 1})
	for dy in range(-4, 3):
		for dx in range(-5, 5):
			if walk.get(Vector2i(dx, dy), false) and walk.get(Vector2i(dx, dy + 1), false):
				g_patches.append({"dx": dx, "dy": dy, "w": 1, "h": 2})
	g_patches.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: float = float(int(a["dx"])) * float(int(a["dx"])) + float(int(a["dy"])) * float(int(a["dy"]))
		var db: float = float(int(b["dx"])) * float(int(b["dx"])) + float(int(b["dy"])) * float(int(b["dy"]))
		return da < db)
	var gardens := 0
	for p: Variant in g_patches:
		if gardens >= req_gardens:
			break
		var pd: Dictionary = p
		var gx: int = int(pd["dx"]); var gy: int = int(pd["dy"])
		var w: int = int(pd["w"]); var h: int = int(pd["h"])
		if occ.has(Vector2i(gx, gy)) or occ.has(Vector2i(gx + w - 1, gy + h - 1)):
			continue
		occ[Vector2i(gx, gy)] = true
		if w == 2:
			occ[Vector2i(gx + 1, gy)] = true
			gardens += 1
		else:
			occ[Vector2i(gx, gy + 1)] = true
			gardens += 1
	if gardens < req_gardens:
		return false
	# Колодец и костёр — две ближайшие свободные клетки к центру.
	var free_cells := 0
	for cell in walk:
		if walk[cell] and not occ.has(cell):
			free_cells += 1
	return free_cells >= 2

static func _mark_2x2(occ: Dictionary, p: Dictionary) -> void:
	var dx: int = int(p["dx"]); var dy: int = int(p["dy"])
	occ[Vector2i(dx, dy)] = true
	occ[Vector2i(dx + 1, dy)] = true
	occ[Vector2i(dx, dy + 1)] = true
	occ[Vector2i(dx + 1, dy + 1)] = true

static func _overlaps_2x2(occ: Dictionary, p: Dictionary) -> bool:
	var dx: int = int(p["dx"]); var dy: int = int(p["dy"])
	return occ.has(Vector2i(dx, dy)) or occ.has(Vector2i(dx + 1, dy)) \
		or occ.has(Vector2i(dx, dy + 1)) or occ.has(Vector2i(dx + 1, dy + 1))
