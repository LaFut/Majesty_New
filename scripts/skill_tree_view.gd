extends Control
## Визуальное дерево навыков выбранного гоблина: узлы-кнопки + связи-предки.
## Клик по узлу выбирает его (сигнал node_selected), обучение выполняет сам гоблин.

const UI = preload("res://scripts/ui_style.gd")
const TalentTreesScript = preload("res://scripts/talent_trees.gd")

const NODE_W := 128.0
const NODE_H := 44.0
const COL_GAP := 10.0
const ROW_GAP := 12.0
const PAD := 8.0

var goblin: Node = null
var _buttons: Dictionary = {} # id -> Button
var _rects: Dictionary = {} # id -> Rect2
var _nodes: Dictionary = {} # id -> Dictionary
var _available: Array = []

signal node_selected(node_id: String)

func build_for(g: Node) -> void:
	goblin = g
	for ch: Node in get_children():
		ch.queue_free()
	_buttons.clear()
	_rects.clear()
	_nodes.clear()
	_available.clear()
	if g == null or not is_instance_valid(g) or not g.has_method("talent_tree_data"):
		custom_minimum_size = Vector2(0, 0)
		queue_redraw()
		return
	_available = g.tree_available_nodes() if g.has_method("tree_available_nodes") else []
	var tree: Dictionary = g.talent_tree_data()
	var branches: Array = tree.get("branches", [])
	var max_rows: int = 0
	for br: Variant in branches:
		max_rows = maxi(max_rows, (br.get("nodes", []) as Array).size())
	custom_minimum_size = Vector2(maxf(300.0, float(branches.size()) * (NODE_W + COL_GAP) + PAD * 2.0),
		maxf(120.0, float(max_rows) * (NODE_H + ROW_GAP) + PAD * 2.0))
	for bi in range(branches.size()):
		var br: Dictionary = branches[bi]
		var nodes: Array = br.get("nodes", [])
		for ri in range(nodes.size()):
			var n: Dictionary = nodes[ri]
			var id: String = str(n.get("id", ""))
			_nodes[id] = n
			var pos := Vector2(PAD + float(bi) * (NODE_W + COL_GAP), PAD + float(ri) * (NODE_H + ROW_GAP))
			var rect := Rect2(pos, Vector2(NODE_W, NODE_H))
			_rects[id] = rect
			var btn := Button.new()
			btn.position = pos
			btn.size = Vector2(NODE_W, NODE_H)
			btn.text = str(n.get("name", id))
			btn.clip_text = true
			btn.add_theme_font_size_override("font_size", 11)
			btn.focus_mode = Control.FOCUS_NONE
			var learned: bool = bool(g.tree_has(id))
			var unlocked: bool = _available.has(id)
			var affordable: bool = bool(g.can_learn_tree_talent(id))
			var fill: Color = UI.RAISED
			var edge: Color = UI.EDGE
			var font_col: Color = UI.MUTED
			if learned:
				fill = Color(0.14, 0.30, 0.22, 0.98)
				edge = UI.MINT
				font_col = UI.MINT
			elif affordable:
				fill = UI.RAISED
				edge = UI.GOLD
				font_col = UI.TEXT
			elif unlocked:
				fill = Color(0.16, 0.20, 0.17, 0.96)
				edge = Color(UI.GOLD, 0.35)
				font_col = UI.MUTED
			else:
				fill = Color(0.09, 0.12, 0.11, 0.94)
				edge = Color(UI.EDGE, 0.45)
				font_col = UI.MUTED
			btn.add_theme_stylebox_override("normal", UI.box(fill, edge, 8))
			btn.add_theme_stylebox_override("hover", UI.box(fill.lightened(0.08), edge.lightened(0.1), 8))
			btn.add_theme_stylebox_override("pressed", UI.box(fill, UI.GOLD, 8))
			btn.add_theme_color_override("font_color", font_col)
			btn.add_theme_color_override("font_hover_color", font_col.lightened(0.15))
			btn.add_theme_color_override("font_pressed_color", font_col)
			var st: String = "Изучен" if learned else ("Доступен" if affordable else ("Нужно золото" if unlocked else "Закрыт"))
			btn.tooltip_text = "%s — %s\n%s · ур.%d · %d зол." % [str(n.get("name", id)), str(n.get("desc", "")), st, int(n.get("level", 1)), int(TalentTreesScript.gold_cost(id))]
			btn.pressed.connect(_on_button_pressed.bind(id))
			add_child(btn)
			_buttons[id] = btn
	queue_redraw()

func _on_button_pressed(node_id: String) -> void:
	node_selected.emit(node_id)

func _draw() -> void:
	if goblin == null or not is_instance_valid(goblin):
		return
	var base_line := Color(0.55, 0.62, 0.55, 0.45)
	var learned_line := Color(0.45, 0.9, 0.65, 0.85)
	for id: Variant in _nodes.keys():
		var n: Dictionary = _nodes[id]
		if not _rects.has(id):
			continue
		var child_rect: Rect2 = _rects[id]
		var req_src: Variant = n.get("req", [])
		if req_src is Array:
			for r: Variant in req_src:
				var rid: String = str(r)
				if not _rects.has(rid):
					continue
				var parent_rect: Rect2 = _rects[rid]
				var p1 := Vector2(parent_rect.position.x + parent_rect.size.x * 0.5, parent_rect.position.y + parent_rect.size.y)
				var p2 := Vector2(child_rect.position.x + child_rect.size.x * 0.5, child_rect.position.y)
				var col: Color = learned_line if (goblin.tree_has(rid) and goblin.tree_has(str(id))) else base_line
				if not goblin.tree_has(rid):
					col = base_line
				_draw_connector(p1, p2, col)

func _draw_connector(a: Vector2, b: Vector2, col: Color) -> void:
	var mid_y: float = (a.y + b.y) * 0.5
	var w: float = 2.0
	draw_line(a, Vector2(a.x, mid_y), col, w, true)
	draw_line(Vector2(a.x, mid_y), Vector2(b.x, mid_y), col, w, true)
	draw_line(Vector2(b.x, mid_y), b, col, w, true)
