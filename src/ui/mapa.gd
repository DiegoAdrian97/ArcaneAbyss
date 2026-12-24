extends UiScreen
## Region map (or dungeon rooms): player, discovered places, shrines with fast travel, quest markers.

const U := preload("res://src/ui/ui2.gd")
## Metres covered by assets/regions/<id>/mapa.png, centred on the origin.
const SPAN := 512.0

var zoom := 1.0
## World position (x, z) under the canvas centre.
var center := Vector2.ZERO
var _canvas: Control
var _marks: Dictionary = {}
var _tex: Texture2D
var _dungeon: Dictionary = {}
var _centered := false

func _init() -> void:
	title = "Mapa"

const NAMES := {&"espada_mesa": "La espada", &"muneco_practica": "Muñeco de práctica",
	&"cofre_ysra": "Cofre del galpón", &"tablon": "Tablón", &"banco_rescoldo": "Banco de hechizos", &"primera_fractura": "La fractura del bosque"}

## {id: {pos: Vector2, name: String, node: Node3D}} of every place, NPC and interactable in the loaded level.
static func places(root: Node) -> Dictionary:
	var out := {}
	if root == null:
		return out
	for n: Node in root.find_children("*", "Node3D", true, false):
		var id: StringName
		var label := ""
		if n is TriggerZone:
			id = (n as TriggerZone).reach_id
			label = (n as TriggerZone).title
		elif n is Npc:
			id = (n as Npc).npc_id
			label = (n as Npc).def.display_name
		elif n is Interactable:
			id = (n as Interactable).uid
			# Los marcadores de misión usan el id corto ("valle/tablon" -> "tablon").
			id = StringName(String(id).trim_prefix("valle/"))
			label = NAMES.get(id, "")
		if id != &"" and (n is TriggerZone or not out.has(id)):
			var at: Vector3 = (n as Node3D).global_position
			out[id] = {"pos": Vector2(at.x, at.z), "name": label if label != "" else String(id).capitalize(), "poi": n is TriggerZone, "node": n}
	return out

## Markers of the current step of every active quest.
static func quest_marks() -> Dictionary:
	var out := {}
	for q: StringName in QuestService.active_quests():
		var step := QuestService.current_step(q)
		var def := Database.get_def(&"quest", q) as QuestDefinition
		if step and def and step.marker != &"":
			out[step.marker] = def.display_name
	return out

func _fill() -> void:
	var world := World.current
	var root: Node = world.level_root if is_instance_valid(world) else null
	_dungeon = root.call(&"layout_map") if root and root.has_method(&"layout_map") else {}
	_marks = places(root)
	var region := GameSession.world.region
	var path := "res://assets/regions/%s/mapa.png" % region
	_tex = load(path) if _dungeon.is_empty() and ResourceLoader.exists(path) else null
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var frame := UiFrame.new(6.0, 0.0, false)
	frame.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(frame)
	_canvas = Control.new()
	_canvas.name = "lienzo"
	_canvas.clip_contents = true
	_canvas.focus_mode = FOCUS_ALL
	_canvas.draw.connect(_draw_map)
	_canvas.gui_input.connect(_on_canvas_input)
	_canvas.focus_entered.connect(_canvas.queue_redraw)
	_canvas.focus_exited.connect(_canvas.queue_redraw)
	_canvas.resized.connect(_recenter_once)
	frame.add_child(_canvas)

	var side := U.panel(0.34)
	row.add_child(side[0])
	var col: VBoxContainer = side[1]
	var where: String = UiKit.REGION_NAMES.get(region, String(region).capitalize())
	if not _dungeon.is_empty():
		where = "Bajo tierra"
	col.add_child(UiKit.wrap_label(where, UiKit.H3, UiKit.BONE, 0.0, UiKit.display()))
	col.add_child(UiKit.title("Santuarios", UiKit.BODY + 2))
	var shrines := Shrine.travel_list()
	if shrines.is_empty():
		col.add_child(U.empty("Ninguno despierto."))
	var why := ""
	if GameSession.in_combat:
		why = "Estás en combate."
	elif Expedition.active():
		why = "Estás en una expedición."
	elif not is_instance_valid(world):
		why = "No hay mundo cargado."
	for s: Dictionary in shrines:
		var b := U.action("viajar_" + String(s.id), s.nombre, _travel.bind(s.id), why)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if why == "":
			b.tooltip_text = "Viajar a %s, %s" % [s.nombre, UiKit.REGION_NAMES.get(s.region, s.region)]
		b.focus_entered.connect(func() -> void:
			if s.region == GameSession.world.region:
				center = Vector2(s.pos.x, s.pos.z)
				_canvas.queue_redraw())
		col.add_child(b)
	col.add_child(UiKit.title("Referencias", UiKit.BODY + 2))
	for kind: Array in [["vos", "Vos"], ["santuario", "Santuario"], ["mision", "Objetivo de misión"], ["lugar", "Lugar descubierto"]]:
		var line := UiKit.hbox(10)
		var mark := UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void: _glyph(ci, kind[0], c, r * 0.55), 30.0)
		line.add_child(mark)
		line.add_child(UiKit.label(kind[1], UiKit.SMALL, UiKit.ASH))
		col.add_child(line)
	hint("Rueda  + −", "Acercar")
	hint("Arrastrar  ←↑↓→", "Mover")
	hint("C", "Centrar")

func _first_focus() -> Control:
	return _canvas

func _travel(id: StringName) -> void:
	if not World.current.travel(id):
		U.fail("No se puede viajar ahora.")

func _player() -> Node3D:
	return GameSession.player if is_instance_valid(GameSession.player) else null

func _recenter_once() -> void:
	if not _centered and _canvas.size.x > 0.0:
		_centered = true
		recenter()

func recenter() -> void:
	var p := _player()
	center = Vector2(p.global_position.x, p.global_position.z) if p else Vector2.ZERO
	if not _dungeon.is_empty():
		var box := Rect2()
		for r: Dictionary in _dungeon.rooms:
			box = Rect2(r.rect) if box.size == Vector2.ZERO else box.merge(Rect2(r.rect))
		center = box.get_center() * RoomTemplate.CELL
	_canvas.queue_redraw()

func set_zoom(z: float) -> void:
	zoom = clampf(z, 1.0, 6.0)
	_canvas.queue_redraw()

## Pixels per metre.
func _scale() -> float:
	return minf(_canvas.size.x, _canvas.size.y) / SPAN * zoom * (2.0 if not _dungeon.is_empty() else 1.0)

func _to_px(world_xz: Vector2) -> Vector2:
	return _canvas.size / 2.0 + (world_xz - center) * _scale()

func _glyph(ci: CanvasItem, kind: String, at: Vector2, r: float) -> void:
	match kind:
		"vos":
			var yaw := _player().global_rotation.y if _player() else 0.0
			var f := Vector2(-sin(yaw), -cos(yaw))
			var s := f.orthogonal()
			var pts := PackedVector2Array([at + f * r * 1.5, at - f * r + s * r, at - f * r * 0.3, at - f * r - s * r])
			ci.draw_colored_polygon(pts, UiKit.BONE)
			pts.append(pts[0])
			ci.draw_polyline(pts, UiKit.OBSIDIAN, 2.0, true)
		"santuario":
			ci.draw_circle(at, r, UiKit.OBSIDIAN)
			ci.draw_arc(at, r, 0, TAU, 24, UiKit.MANA.lightened(0.4), 2.5, true)
			ci.draw_line(at + Vector2(0, -r * 0.6), at + Vector2(0, r * 0.6), UiKit.BONE, 2.0, true)
		"mision":
			UiGlyphs.diamond(ci, at, r * 1.25, UiKit.OBSIDIAN)
			UiGlyphs.diamond(ci, at, r, UiKit.FRACTURE)
		_:
			UiGlyphs.diamond(ci, at, r, UiKit.OBSIDIAN)
			UiGlyphs.diamond(ci, at, r * 0.65, UiKit.BRASS)

func _text(at: Vector2, text: String, color: Color) -> void:
	var w := 320.0
	var p := at + Vector2(-w / 2.0, 30)
	_canvas.draw_string_outline(UiKit.font(), p, text, HORIZONTAL_ALIGNMENT_CENTER, w, UiKit.fs(20), 8, UiKit.OBSIDIAN)
	_canvas.draw_string(UiKit.font(), p, text, HORIZONTAL_ALIGNMENT_CENTER, w, UiKit.fs(20), color)

func _draw_map() -> void:
	var s := _scale()
	_canvas.draw_rect(Rect2(Vector2.ZERO, _canvas.size), UiKit.OBSIDIAN)
	if _tex:
		_canvas.draw_texture_rect(_tex, Rect2(_to_px(Vector2(-SPAN, -SPAN) / 2.0), Vector2(SPAN, SPAN) * s), false)
	elif _dungeon.is_empty():
		_text(_canvas.size / 2.0, "Nadie dibujó este lugar.", UiKit.ASH)
	for r: Dictionary in _dungeon.get("rooms", []):
		var rect := Rect2(_to_px(Vector2(r.rect.position) * RoomTemplate.CELL), Vector2(r.rect.size) * RoomTemplate.CELL * s).grow(-2)
		if not r.visited and not r.current:
			_canvas.draw_rect(rect, Color(UiKit.BRASS_DIM, 0.35), false, 1.0)
			continue
		_canvas.draw_rect(rect, UiKit.SLATE_HI if r.current else UiKit.SLATE)
		_canvas.draw_rect(rect, UiKit.BONE if r.current else UiKit.BRASS, false, 1.5)
		if r.id == _dungeon.boss:
			_glyph(_canvas, "mision", rect.get_center(), 9.0)
	for l: Dictionary in _dungeon.get("links", []):
		_canvas.draw_circle(_to_px((Vector2(l.cell) + Vector2(0.5, 0.5)) * RoomTemplate.CELL), 4.0, UiKit.BAD if l.lock else UiKit.BRASS)
	var quests := quest_marks()
	for id: StringName in _marks:
		var m: Dictionary = _marks[id]
		if m.poi and GameSession.world.pois.has(id) and not quests.has(id):
			_glyph(_canvas, "lugar", _to_px(m.pos), 8.0)
			_text(_to_px(m.pos), m.name, UiKit.BONE)
	for sh: Dictionary in Shrine.travel_list():
		if sh.region == GameSession.world.region and _dungeon.is_empty():
			_glyph(_canvas, "santuario", _to_px(Vector2(sh.pos.x, sh.pos.z)), 10.0)
	for id: Variant in quests:
		if _marks.has(id):
			var at := _to_px(_marks[id].pos)
			_glyph(_canvas, "mision", at, 10.0)
			_text(at, quests[id], UiKit.FRACTURE.lightened(0.35))
	if _player():
		var p := _player().global_position
		_glyph(_canvas, "vos", _to_px(Vector2(p.x, p.z)), 11.0)
	if _canvas.has_focus():
		_canvas.draw_rect(Rect2(Vector2.ZERO, _canvas.size).grow(-2), UiKit.BONE, false, 2.0)

func _on_canvas_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	var mm := event as InputEventMouseMotion
	var pan := Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down") if event is InputEventKey else Vector2.ZERO
	if mb and mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		set_zoom(zoom * (1.2 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2))
	elif mm and mm.button_mask & MOUSE_BUTTON_MASK_LEFT:
		center -= mm.relative / _scale()
	elif pan != Vector2.ZERO:
		center += pan * 60.0 / _scale()
	else:
		return
	_canvas.accept_event()
	_canvas.queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if not k.pressed:
		return
	match k.keycode:
		KEY_PLUS, KEY_KP_ADD, KEY_EQUAL: set_zoom(zoom * 1.25)
		KEY_MINUS, KEY_KP_SUBTRACT: set_zoom(zoom / 1.25)
		KEY_C: recenter()
		_: return
	get_viewport().set_input_as_handled()
