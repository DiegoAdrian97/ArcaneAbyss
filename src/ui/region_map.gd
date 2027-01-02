class_name RegionMap
extends Control
## Map canvas (surface texture or dungeon rooms): player, places, shrines and quest marks, with zoom and pan.
## With `focus` set it frames that quest; without it, shows every active quest and offer.

signal survey_changed
signal quest_clicked(id: StringName)

const UiMap := preload("res://src/ui/mapa.gd")
## Metres seen at zoom 1. Each region's own map covers its whole square.
const SPAN := 512.0
## The whole world (tools/mundo/mundo.py): x, z, width, height.
const LAND := Rect2(MundoData.X0, MundoData.Z0, MundoData.LADO, MundoData.LADO)
const USE_SATELLITE := true
const FAR := 0.0625 ## zoom with all of it in view
const Lugares := preload("res://src/world/mundo/lugares.gd")

static var _icons: Dictionary = {}
static var _landmarks: Dictionary = {}

static func _load_landmarks() -> void:
	if not _icons.is_empty():
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hitos_mapa.json"))
	for p: Dictionary in Mundo.FIJOS:
		if not data.lugares.has(p.t):
			continue
		var kind: String = data.lugares[p.t]
		_landmarks[p.t] = {"pos": Vector2(p.x, p.z), "kind": kind}
		if _icons.has(kind):
			continue
		var colors := {"#": Color("17151c"), "w": Color("fff6da"), "g": Color("ffab38" if kind == "ciudad" else "90bcd4")}
		var pixels: Array = data[kind]
		var icon := Image.create_empty(pixels.size(), pixels.size(), false, Image.FORMAT_RGBA8)
		for y in pixels.size():
			for x in pixels.size():
				icon.set_pixel(x, y, colors.get(pixels[y][x], Color.TRANSPARENT))
		_icons[kind] = ImageTexture.create_from_image(icon)

var focus: StringName
## Line written over the bottom of the map (why there is no mark, "Terminada").
var caption := "":
	set(v):
		caption = v
		queue_redraw()
var zoom := 1.0:
	set(v):
		zoom = v
		_redraw_view()
## World position (x, z) under the canvas centre.
var center := Vector2.ZERO:
	set(v):
		center = v.clamp(LAND.position, LAND.end) if relief else v
		_redraw_view()
## {quest, kind, pos, label, later}: what is drawn for quests; the focused one first.
var marks: Array[Dictionary] = []

var _places: Dictionary = {}
var _sheets: Array[Array] = [] ## [Texture2D, Rect2 in metres], far to near
var _dungeon: Dictionary = {}
## The player moved the view: stop refitting on resize.
var _manual := false
var _press := Vector2.INF
var _tween: Tween
var _used: Array[Rect2] = []
var _aloft := false
var _satellite := false
var _map_detail := preload("res://src/ui/map_tiles.gd").new()

const Atlas3D = preload("res://src/ui/map3d/atlas.gd")
var relief: Atlas3D


func toggle_relief() -> bool:
	if relief:
		relief.hide()
		relief.queue_free()
		relief = null
		_paper.show()
		_redraw_view()
		return true
	if not _preview() or not (_satellite or _aloft) or _sheets.is_empty() or not Mundo.datos() or not _mask:
		return false
	relief = Atlas3D.new()
	relief.setup(Mundo.datos(), _sheets[0][0])
	if _aloft:
		var region := World.current.level_root
		var terrain := region.get_node_or_null("Terrain") as Terrain if region else null
		if not terrain or not terrain.data:
			relief.free()
			relief = null
			return false
		relief.set_sky(terrain.data, _sheets[0][1])
	relief.set_survey(_mask, _all_visible())
	var origins := {}
	for id: String in ["valle","ciudad","marjal","cordillera","abismo"]:
		if (id == "abismo") == _aloft:
			var origin := Continent.origin_of(StringName(id))
			origin.y = 0.0
			origins[id] = origin
	relief.populate(origins, [] if _aloft else Mundo.info().get("caminos", []), _known_patch)
	add_child(relief)
	relief.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_paper.hide()
	_manual = true
	_redraw_view()
	return true


func _known_patch(pos: Vector2) -> bool:
	if _all_visible():
		return true
	var tile := Vector2i(((pos - LAND.position)/512).floor())
	return LAND.has_point(pos) and _atlas.detail_at(tile.x,tile.y,true)


var _paper: Control
var _fog: ShaderMaterial
var _mask: ImageTexture
var _revision := -1
var _fade: Tween
var _atlas: WorldState.Survey


func _preview() -> bool:
	return is_instance_valid(World.current) and World.current.map_preview()


func _all_visible() -> bool:
	return _preview() and World.current.preview_all


func _setup_paper() -> void:
	var base := ColorRect.new()
	base.color = UiKit.OBSIDIAN
	base.mouse_filter = MOUSE_FILTER_IGNORE
	base.show_behind_parent = true
	add_child(base)
	base.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_paper = Control.new()
	_paper.mouse_filter = MOUSE_FILTER_IGNORE
	_paper.show_behind_parent = true
	add_child(_paper)
	_paper.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_paper.draw.connect(_draw_paper)
	if _dungeon.is_empty():
		_atlas = GameSession.world.atlas(_aloft)
		var d := Mundo.datos()
		_atlas.index_map(d.zona if d and not _aloft else PackedByteArray())
		_fog = ShaderMaterial.new()
		_fog.shader = preload("res://assets/shaders/map_fog.gdshader")
		_sync_mask()


func _sync_mask() -> void:
	if not _atlas or not is_visible_in_tree():
		return
	_paper.material = null if _all_visible() else _fog
	if _revision != _atlas.revision:
		var image := Image.create_from_data(512, 2048, false, Image.FORMAT_R8, _atlas.bits)
		var prior := _mask
		_mask = ImageTexture.create_from_image(image)
		_fog.set_shader_parameter(&"survey", _mask)
		_fog.set_shader_parameter(&"previous", prior if prior else _mask)
		if _fade:
			_fade.kill()
		if prior:
			_fog.set_shader_parameter(&"fade", 0.0)
			_fade = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_fade.tween_property(_fog, "shader_parameter/fade", 1.0, 0.3)
		else:
			_fog.set_shader_parameter(&"fade", 1.0)
		_revision = _atlas.revision
		survey_changed.emit()
	if relief:
		relief.set_survey(_mask, _all_visible())
	_paper.queue_redraw()


func _draw_paper() -> void:
	var s := _scale()
	if s <= 0.0 or _sheets.is_empty():
		return
	if _fog:
		_fog.set_shader_parameter(&"origin", _to_px(LAND.position))
		_fog.set_shader_parameter(&"ppm", s)
	for sheet: Array in _sheets:
		var area: Rect2 = sheet[1]
		_paper.draw_texture_rect(sheet[0], Rect2(_to_px(area.position), area.size * s), false, Color.WHITE if (_aloft or _satellite) else Color(0.8, 0.8, 0.8))
	if _satellite:
		_map_detail.paint(_paper, LAND, center, s, null if _all_visible() else _atlas)


func _redraw_view() -> void:
	if relief:
		relief.sync(center, _scale())
	if _paper:
		_paper.queue_redraw()
	queue_redraw()


func _grid() -> void:
	for i in 33:
		var a := LAND.position + Vector2(i * 256, 0)
		var b := LAND.position + Vector2(0, i * 256)
		draw_line(_to_px(a), _to_px(a + Vector2(0, 8192)), Color(1,1,1,0.3))
		draw_line(_to_px(b), _to_px(b + Vector2(8192, 0)), Color(1,1,1,0.3))
	for polygon in _outlines:
		var points := PackedVector2Array()
		for p in polygon:
			points.append(_to_px(Vector2(p[0], p[1])))
		if points.size() >= 3:
			points.append(points[0])
			draw_polyline(points, Color.TOMATO, 2.0)


var _outlines: Array = []


func preview_key(code: Key) -> bool:
	if not _preview() or not _atlas:
		return false
	match code:
		KEY_F6:
			World.current.preview_grid = not World.current.preview_grid
			var path := "res://docs/rework-mapa/zonas.json"
			if _outlines.is_empty() and FileAccess.file_exists(path):
				for zone: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(path)):
					_outlines.append(zone.poligono_mundo)
		KEY_F7:
			World.current.preview_all = not World.current.preview_all
		KEY_F8:
			World.current.preview_all = false
			_atlas = WorldState.Survey.new()
			_atlas.index_map(PackedByteArray())
			if _aloft:
				GameSession.world.sky_map = _atlas
			else:
				GameSession.world.surface_map = _atlas
			_revision = -1
			_mask = null
			_map_detail._clear()
		_:
			return false
	_sync_mask()
	refresh()
	return true


func _init() -> void:
	name = "lienzo"
	clip_contents = true
	focus_mode = FOCUS_ALL
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	resized.connect(_redraw_view)
	resized.connect(func() -> void:
		if not _manual:
			recenter(false))

func _ready() -> void:
	var world := World.current
	var root: Node = world.level_root if is_instance_valid(world) else null
	_dungeon = root.call(&"layout_map") if root and root.has_method(&"layout_map") else {}
	_places = UiMap.places(root)
	_aloft = GameSession.world.region == &"abismo"
	_setup_paper()
	_map_detail.background_loaded.connect(_background_ready)
	visibility_changed.connect(_background_visibility)
	tree_exiting.connect(_release_background)
	_background_visibility()
	refresh()


func _release_background() -> void:
	if relief:
		toggle_relief()
	if _fog:
		_fog.set_shader_parameter(&"survey", null)
		_fog.set_shader_parameter(&"previous", null)
		_mask = null
		_revision = -1
	_sheets.clear()
	_redraw_view()
	_satellite = false


func _background_visibility() -> void:
	if not is_visible_in_tree():
		_release_background()
	elif _sheets.is_empty():
		_sync_mask()
		_load_background()


func _background_ready(aerial: Texture2D) -> void:
	if not is_visible_in_tree():
		return
	if aerial != null and aerial.get_size() == Vector2(4096, 4096):
		_sheets.append([aerial, LAND])
		_satellite = true
	else:
		_legacy_background()
	_redraw_view()


func _load_background() -> void:
	if not _dungeon.is_empty():
		return
	if not _aloft:
		_load_landmarks()
		if USE_SATELLITE:
			_map_detail.request_background(get_tree())
			return
	_legacy_background()


func _legacy_background() -> void:
	if not _aloft:
		_sheet("continente", LAND)
	for def in Continent.built():
		if (def.id == &"abismo") != _aloft:
			continue
		_sheet(def.id, Rect2(def.origin.x - def.half, def.origin.z - def.half, def.half * 2.0, def.half * 2.0))

func _sheet(id: String, area: Rect2) -> void:
	var path := "res://assets/regions/%s/%s.png" % [id, "mapa" if id in ["continente", "abismo"] else "mapa_borde"] # con la silueta fundida
	if ResourceLoader.exists(path):
		_sheets.append([load(path), area])

## Where quest `id` is done, delivered or offered. Empty if finished or not in this level.
static func marks_of(id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var state := QuestService.state(id)
	if state == &"completada" and not QuestService.can_start(id):
		return out
	if state == &"" or state == &"completada":
		for o: Dictionary in QuestPlaces.offers():
			if o.quest == id:
				out.append(_mark_dict(id, &"ofrece", o.place, "Hablá con %s" % o.place.name))
		return out
	if QuestPlaces.is_turn_in(id):
		var to := QuestPlaces.turn_in(id) if state == &"eleccion" else QuestPlaces.objective(id)
		if not to.is_empty():
			out.append(_mark_dict(id, &"entrega", to, "Entregale a %s" % to.name))
		return out
	var here := QuestPlaces.objective(id)
	if not here.is_empty():
		out.append(_mark_dict(id, &"mision", here, (Database.get_def(&"quest", id) as QuestDefinition).display_name))
	var later := QuestPlaces.turn_in(id)
	if not later.is_empty() and (here.is_empty() or (later.pos as Vector2).distance_to(here.pos) > 3.0):
		out.append(_mark_dict(id, &"entrega", later, "Después: %s" % later.name, true))
	return out

static func _mark_dict(id: StringName, kind: StringName, place: Dictionary, label: String, later := false) -> Dictionary:
	return {"quest": id, "kind": kind, "pos": place.pos, "label": label, "later": later}

func refresh() -> void:
	marks.clear()
	if focus != &"":
		marks.append_array(marks_of(focus))
	var ids := QuestService.active_quests()
	if focus == &"":
		for o: Dictionary in QuestPlaces.offers():
			ids.append(o.quest)
	for id in ids:
		if id != focus:
			marks.append_array(marks_of(id).filter(func(m: Dictionary) -> bool: return not m.later))
	# El diario puede señalar una oferta elegida sin revelar terreno. En el mapa
	# general, solo anunciar ofertas donde el personaje ya estuvo.
	if focus == &"" and _atlas and not _all_visible():
		marks = marks.filter(func(m: Dictionary) -> bool: return m.kind != &"ofrece" or _atlas.state(m.pos) == 2)
	set_process(focus != &"" or Coop.net.local_id > 0 or _atlas != null)
	queue_redraw()

## Marks quest `id` and glides until the player and its place fit.
func focus_quest(id: StringName) -> void:
	focus = id
	_manual = false
	refresh()
	recenter(true)

func recenter(animate := false) -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var p := _player()
	var at := Vector2(p.global_position.x, p.global_position.z) if p else Vector2.ZERO
	var z := zoom
	if focus != &"":
		var box := Rect2(at, Vector2.ZERO)
		var found := false
		for m: Dictionary in marks:
			if m.quest == focus:
				box = box.expand(m.pos) if p or found else Rect2(m.pos, Vector2.ZERO)
				found = true
		var room := (size - Vector2(260, 220)).max(Vector2(100, 100))
		var fit := minf(room.x / maxf(box.size.x, 1.0), room.y / maxf(box.size.y, 1.0))
		z = clampf(fit / _base_scale(), FAR if _dungeon.is_empty() else 1.0, 3.5) if found else 1.6
		at = box.get_center()
		if _dungeon.is_empty():
			# No mostrar la nada más allá del borde del mapa.
			var half := size / 2.0 / (_base_scale() * z)
			var lim := (LAND.size / 2.0 - half).max(Vector2.ZERO)
			at = at.clamp(LAND.get_center() - lim, LAND.get_center() + lim)
	elif not _dungeon.is_empty():
		var rooms := Rect2()
		for r: Dictionary in _dungeon.rooms:
			rooms = Rect2(r.rect) if rooms.size == Vector2.ZERO else rooms.merge(Rect2(r.rect))
		at = rooms.get_center() * RoomTemplate.CELL
	if _tween:
		_tween.kill()
	if animate and is_inside_tree():
		_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale().set_parallel()
		_tween.tween_property(self, "center", at, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "zoom", z, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		center = at
		zoom = z

func center_on(world_xz: Vector2) -> void:
	_take_over()
	center = world_xz

func set_zoom(z: float) -> void:
	_take_over()
	zoom = clampf(z, FAR if _dungeon.is_empty() else 1.0, 6.0)

## Mantener el punto del mundo bajo el cursor incluso al cambiar de escala de detalle.
func zoom_at(pixel: Vector2, value: float) -> void:
	if _scale() <= 0.0:
		return
	var before := _to_world(pixel)
	set_zoom(value)
	center += before - _to_world(pixel)


func _take_over() -> void:
	_manual = true
	if _tween:
		_tween.kill()

func _player() -> Node3D:
	return GameSession.player if is_instance_valid(GameSession.player) else null

func _base_scale() -> float:
	return minf(size.x, size.y) / SPAN * (2.0 if not _dungeon.is_empty() else 1.0)

## Pixels per metre.
func _scale() -> float:
	return _base_scale() * zoom

func _to_px(world_xz: Vector2) -> Vector2:
	if relief:
		return relief.project(world_xz)
	return size / 2.0 + (world_xz - center) * _scale()

## Convierte una posición del mapa en coordenadas del mundo.
func _to_world(pixel: Vector2) -> Vector2:
	if relief:
		return relief.pick(pixel)
	return center + (pixel - size / 2.0) / _scale()


## Devuelve las coordenadas del mundo bajo el mouse.
func teleport_target() -> Vector2:
	if not is_visible_in_tree():
		return Vector2.INF

	if not _dungeon.is_empty():
		return Vector2.INF

	return _target_at(get_local_mouse_position())


func _target_at(mouse: Vector2) -> Vector2:

	if not Rect2(Vector2.ZERO, size).has_point(mouse):
		return Vector2.INF

	if _scale() <= 0.0:
		return Vector2.INF

	var target := _to_world(mouse)

	if _aloft:
		if _sheets.is_empty() or not (_sheets[0][1] as Rect2).has_point(target):
			return Vector2.INF
	elif not LAND.has_point(target):
		return Vector2.INF

	return target


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	if relief:
		var move := Vector2(int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)), int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W)))
		var turn := int(Input.is_physical_key_pressed(KEY_E)) - int(Input.is_physical_key_pressed(KEY_Q))
		if move != Vector2.ZERO or turn:
			relief.yaw += turn * _delta
			center_on(center + relief.pan(move.normalized() * 460.0 * _delta))
	if _atlas and (_revision != _atlas.revision or (_paper.material == null) != _all_visible()):
		_sync_mask()
		refresh()
	if focus != &"" or Coop.net.local_id > 0:
		queue_redraw() # el aro respira

## Writes `text` next to `at` where it covers nothing. `force` writes it even if crowded.
func _label(at: Vector2, r: float, text: String, color: Color, force := false) -> void:
	if not Rect2(Vector2.ZERO, size).has_point(at):
		return
	var px := UiKit.fs(20)
	var f := UiKit.font()
	var box := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	var spots: Array[Vector2] = [at + Vector2(-box.x / 2.0, r + 4), at + Vector2(-box.x / 2.0, -r - 4 - box.y),
		at + Vector2(r + 8, -box.y / 2.0), at + Vector2(-r - 8 - box.x, -box.y / 2.0)]
	var pick := Rect2()
	for spot in spots:
		var rect := Rect2(spot.clamp(Vector2(6, 6), (size - box - Vector2(6, 6)).max(Vector2(6, 6))), box)
		if not _used.any(func(u: Rect2) -> bool: return u.intersects(rect)):
			pick = rect
			break
	if pick.size == Vector2.ZERO:
		if not force:
			return
		pick = Rect2(spots[0].clamp(Vector2(6, 6), (size - box - Vector2(6, 6)).max(Vector2(6, 6))), box)
	_used.append(pick)
	var base := pick.position + Vector2(0, f.get_ascent(px))
	draw_string_outline(f, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 8, UiKit.OBSIDIAN)
	draw_string(f, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

func _occupy(at: Vector2, r: float) -> void:
	_used.append(Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0))

func _draw() -> void:
	var s := _scale()
	_used.clear()
	if _map_detail.is_loading_background():
		_label(size / 2.0, 20.0, "Cargando mapa…", UiKit.ASH, true)
		return
	if _preview() and World.current.preview_grid and not _aloft and _dungeon.is_empty():
		_grid()
	if _dungeon.is_empty() and not _aloft:
		# Debajo de misiones y compañeros, incluso al alejar hasta ver el continente.
		var side := clampf(30.0 - s * 4.0, 16.0, 30.0)
		for landmark: Dictionary in _landmarks.values():
			if not _all_visible() and _atlas.state(landmark.pos) < (1 if landmark.kind in ["ciudad", "fortaleza"] else 2):
				continue
			var center_px := _to_px(landmark.pos)
			# De cerca, dejar visible la geometría; el pie del icono apunta al lugar.
			var icon_center := center_px - Vector2(0, side * 0.5) if s > 0.5 else center_px
			var bounds := Rect2(icon_center - Vector2.ONE * side * 0.5, Vector2.ONE * side)
			if bounds.intersects(Rect2(Vector2.ZERO, size)):
				draw_texture_rect(_icons[landmark.kind], bounds, false)
				_occupy(icon_center, side * 0.5)
	if _sheets.is_empty() and _dungeon.is_empty():
		_label(size / 2.0, 20.0, "Nadie dibujó este lugar.", UiKit.ASH, true)
	for r: Dictionary in _dungeon.get("rooms", []):
		var rect := Rect2(_to_px(Vector2(r.rect.position) * RoomTemplate.CELL), Vector2(r.rect.size) * RoomTemplate.CELL * s).grow(-2)
		if not r.visited and not r.current:
			draw_rect(rect, Color(UiKit.BRASS_DIM, 0.35), false, 1.0)
			continue
		draw_rect(rect, UiKit.SLATE_HI if r.current else UiKit.SLATE)
		draw_rect(rect, UiKit.BONE if r.current else UiKit.BRASS, false, 1.5)
		if r.id == _dungeon.boss and focus == &"":
			UiGlyphs.mark(self, &"mision", rect.get_center(), 9.0)
	for l: Dictionary in _dungeon.get("links", []):
		draw_circle(_to_px((Vector2(l.cell) + Vector2(0.5, 0.5)) * RoomTemplate.CELL), 4.0, UiKit.BAD if l.lock else UiKit.BRASS)

	var note := Rect2()
	if caption != "":
		var w := size.x - 48.0
		var h := UiKit.italic().get_multiline_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, w, UiKit.fs(UiKit.BODY)).y
		note = Rect2(0, size.y - h - 32.0, size.x, h + 32.0)
		_used.append(note)
	if _player():
		var p := _player().global_position
		_occupy(_to_px(Vector2(p.x, p.z)), 12.0)
	for m: Dictionary in marks:
		_occupy(_to_px(m.pos), 15.0 if m.quest == focus else 9.0)

	if _dungeon.is_empty():
		for sh: Dictionary in Shrine.travel_list():
			if (sh.pos.y > Continent.SKY) == _aloft:
				UiGlyphs.mark(self, &"santuario", _to_px(Vector2(sh.pos.x, sh.pos.z)), 10.0 if s > 0.4 else 7.0)
	var pois: Array[Dictionary] = []
	for id: StringName in _places:
		var m: Dictionary = _places[id]
		if s > 0.6 and m.poi and is_instance_valid(m.node) and (m.node as Node).is_inside_tree() and GameSession.world.pois.has(id) and not (m.node as Node).get_parent().has_meta(&"lugar") and not marks.any(func(q: Dictionary) -> bool: return q.pos.distance_to(m.pos) < 3.0):
			UiGlyphs.mark(self, &"lugar", _to_px(m.pos), 8.0)
			_occupy(_to_px(m.pos), 8.0)
			pois.append(m)

	if _dungeon.is_empty() and not _aloft and s > 0.14: # lo descubierto en el mundo abierto, esté armado o no
		var view := Rect2(Vector2.ZERO, size).grow(10)
		for p: Dictionary in Mundo.info().lugares:
			var at := _to_px(Vector2(p.x, p.z))
			if view.has_point(at) and GameSession.world.pois.has(StringName(Lugares.ficha(p))):
				if not _landmarks.has(p.t):
					UiGlyphs.mark(self, &"lugar", at, 8.0 if s > 0.6 else 5.0)
				if s > 0.6:
					_occupy(at, 8.0)
					pois.append({"pos": Vector2(p.x, p.z), "name": Lugares.titulo(p)})

	# Primero las apagadas: la enfocada queda arriba.
	for i in range(marks.size() - 1, -1, -1):
		var m := marks[i]
		var at := _to_px(m.pos)
		var mine: bool = m.quest == focus
		var r := 10.0
		if focus != &"":
			r = (13.0 if m.later else 18.0) if mine else 7.0
		_quest_mark(m, at, r, mine)
	var ring := {}
	for m: Dictionary in marks:
		if m.quest == focus and not m.later:
			ring = m
			break
	if not ring.is_empty():
		var t := sin(Time.get_ticks_msec() / 1000.0 * 2.4)
		draw_arc(_to_px(ring.pos), 34.0 + 4.0 * t, 0.0, TAU, 48, Color(UiGlyphs.QUEST_GOLD if ring.kind != &"mision" else UiKit.FRACTURE, 0.6 + 0.25 * t), 2.5, true)
		_occupy(_to_px(ring.pos), 34.0)
	for mate: Dictionary in Coop.teammates():
		if (mate.pos.y > Continent.SKY) == _aloft:
			var at := _to_px(Vector2(mate.pos.x, mate.pos.z))
			UiGlyphs.mark(self, &"compa", at, 11.0, mate.yaw)
			_label(at, 14.0, mate.name, UiGlyphs.COMPA, true)
	if _player():
		var p := _player().global_position
		UiGlyphs.mark(self, &"vos", _to_px(Vector2(p.x, p.z)), 11.0, _player().global_rotation.y)

	if zoom < 0.6 and _dungeon.is_empty() and not _aloft: # de lejos se leen las tierras, no los lugares
		var level := GameSession.character.level
		for id: StringName in Mundo.centros():
			var progress := _atlas.region_percent(id, Mundo.datos())
			if progress <= 0.0 and not _all_visible():
				continue
			var def := Database.get_def(&"region", id) as RegionDefinition
			var text: String = UiKit.REGION_NAMES.get(id, def.display_name)
			_label(_to_px(Mundo.centros()[id]), 0.0, text + " · %.1f%%" % progress + ("" if level >= def.level_min else " · Nv. %d" % def.level_min), UiKit.BONE if level >= def.level_min else UiKit.ASH, true)
	# Etiquetas, por importancia: la enfocada, las demás misiones, los lugares.
	for m: Dictionary in marks:
		if focus == &"" or m.quest == focus:
			var color := UiKit.FRACTURE.lightened(0.35) if m.kind == &"mision" else UiGlyphs.QUEST_GOLD
			_label(_to_px(m.pos), 36.0 if not ring.is_empty() and m == ring else 14.0, m.label, Color(color, 0.75 if m.later else 1.0), m.quest == focus and not m.later)
	if _dungeon.is_empty() and not _aloft and s > 0.3 and (_all_visible() or _atlas.state(Vector2(-136, -196)) == 2):
		var valley := Continent.origin_of(&"valle")
		var woods := _to_px(Vector2(valley.x-136,valley.z-196))
		draw_circle(woods,94.0*s,Color(0.3,0.8,0.76,0.13))
		UiGlyphs.mark(self,&"lugar",woods,8.0)
		_label(woods,10.0,"Bosque de los Susurros",Color("98e0d7"), true)
	for m in pois:
		_label(_to_px(m.pos), 10.0, m.name, UiKit.BONE if focus == &"" else UiKit.ASH)

	if caption != "":
		draw_rect(note, Color(UiKit.OBSIDIAN, 0.88))
		draw_multiline_string(UiKit.italic(), note.position + Vector2(24, 16 + UiKit.italic().get_ascent(UiKit.fs(UiKit.BODY))), caption,
			HORIZONTAL_ALIGNMENT_CENTER, size.x - 48.0, UiKit.fs(UiKit.BODY), -1, UiKit.BONE)
	if has_focus():
		draw_rect(Rect2(Vector2.ZERO, size).grow(-2), UiKit.BONE, false, 2.0)

## Quest mark; the ones that are not the point are drawn faded.
func _quest_mark(m: Dictionary, at: Vector2, r: float, mine: bool) -> void:
	UiGlyphs.mark(self, m.kind, at, r)
	if focus != &"" and (not mine or m.later):
		draw_circle(at, r * 1.4, Color(UiKit.OBSIDIAN, 0.45))

func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	var mm := event as InputEventMouseMotion
	var pan := Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down") if event is InputEventKey else Vector2.ZERO
	if relief and mm and mm.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		relief.yaw -= mm.relative.x * 0.006
		relief.pitch = clampf(relief.pitch + mm.relative.y * 0.006, deg_to_rad(20), PI / 2)
		_redraw_view()
	elif relief and mb and mb.pressed and mb.double_click and mb.button_index == MOUSE_BUTTON_LEFT:
		center_on(relief.pick(mb.position))
	elif mb and mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		zoom_at(mb.position, zoom * (1.2 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2))
	elif mb and mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			_press = mb.position
		elif mb.position.distance_to(_press) < 6.0:
			click(mb.position)
		return
	elif mm and mm.button_mask & MOUSE_BUTTON_MASK_LEFT:
		center_on(center - (relief.pan(mm.relative) if relief else mm.relative / _scale()))
	elif pan != Vector2.ZERO:
		center_on(center + pan * 60.0 / _scale())
	else:
		return
	accept_event()

## Selects the quest whose mark is under `at` (canvas pixels).
func click(at: Vector2) -> void:
	var best := 30.0
	var hit: StringName
	for m: Dictionary in marks:
		var d := _to_px(m.pos).distance_to(at)
		if d < best:
			best = d
			hit = m.quest
	if hit != &"":
		quest_clicked.emit(hit)

func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if not k.pressed:
		return
	match k.keycode:
		KEY_PLUS, KEY_KP_ADD, KEY_EQUAL: set_zoom(zoom * 1.25)
		KEY_MINUS, KEY_KP_SUBTRACT: set_zoom(zoom / 1.25)
		KEY_C:
			_manual = false
			recenter(true)
		_: return
	get_viewport().set_input_as_handled()
