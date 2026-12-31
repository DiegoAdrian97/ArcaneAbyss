class_name HudRadar
extends Control
## Radar redondo: mapa de la región (o salas visitadas), gente con misión, objetivos, santuarios y enemigos cerca.

const BASE := 250.0
const ENEMY_RANGE := 40.0
const CHASING: Array[StringName] = [&"persecucion", &"ataque", &"recuperacion"]

## La lista del HUD (se comparte, no se copia).
var goals: Array[Dictionary] = []
## {node, kind, clamp, filled}
var marks: Array[Dictionary] = []
var _rooms: Array[Rect2] = []
var _sheets: Dictionary[StringName, Texture2D] = {} ## región -> mapa, las que están en este continente
var _wait := 0.0

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _opt(key: StringName) -> Variant:
	return SettingsService.get_value(&"gameplay", key)

func diameter() -> float:
	return BASE * clampf(float(_opt(&"radar_size")), 0.7, 1.5)

func apply() -> void:
	visible = bool(_opt(&"radar"))
	modulate.a = clampf(float(_opt(&"radar_opacity")), 0.4, 1.0)
	size = Vector2.ONE * diameter()
	_wait = 0.0

func collect() -> void:
	marks.clear()
	_rooms.clear()
	var p := GameSession.player
	if not is_instance_valid(p) or not is_instance_valid(World.current) or not is_instance_valid(World.current.level_root):
		return
	var root := World.current.level_root
	if root.has_method(&"layout_map"):
		_sheets.clear()
		for r: Dictionary in (root.call(&"layout_map") as Dictionary).rooms:
			if r.visited or r.current:
				_rooms.append(Rect2(Vector2(r.rect.position) * RoomTemplate.CELL, Vector2(r.rect.size) * RoomTemplate.CELL))
	elif _sheets.is_empty():
		# Una vez: si se suelta, se vuelve a leer y descomprimir del disco.
		_sheets[&"continente"] = load("res://assets/regions/continente/mapa.png")
		for def in Continent.built():
			var path := "res://assets/regions/%s/%s.png" % [def.id, "mapa" if def.id == &"abismo" else "mapa_borde"]
			_sheets[def.id] = load(path) if ResourceLoader.exists(path) else null
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		if n is Shrine:
			marks.append({"node": n, "kind": &"santuario"})
	if _opt(&"radar_enemies"):
		if Coop.net.local_id>1 and Coop.net.viewing and Coop.shared.expires>0:
			for replica: Node3D in Coop.shared.replicas.values():
				if is_instance_valid(replica) and replica.global_position.distance_to(p.global_position)<=ENEMY_RANGE:
					marks.append({"node":replica,"kind":&"enemigo","filled":false})
		for n: Node in get_tree().get_nodes_in_group(&"enemies"):
			var e := n as Enemy
			if e and not e.combatant.has_meta("coop_suspended") and not e.is_dead() and e.global_position.distance_to(p.global_position) <= ENEMY_RANGE:
				marks.append({"node": e, "kind": &"enemigo", "filled": e.state in CHASING})
	# Al final: se dibujan encima.
	for g: Dictionary in goals:
		marks.append({"node": g.place.node, "kind": g.kind, "clamp": g.kind != &"ofrece"})

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = 0.2
		collect()
	queue_redraw()

func _draw() -> void:
	var p := GameSession.player
	if not is_instance_valid(p):
		return
	var radius := size.x / 2.0
	var mid := size / 2.0
	var reach := float(_opt(&"radar_range"))
	var scale_ := radius / reach
	var yaw: float = p.rotation.y
	var turn := yaw if _opt(&"radar_rotates") else 0.0
	var me := Vector2(p.global_position.x, p.global_position.z)
	var circle := PackedVector2Array()
	for i in 48:
		circle.append(mid + Vector2.from_angle(i * TAU / 48.0) * radius)
	draw_colored_polygon(circle, Color(UiKit.OBSIDIAN, 0.86))
	for id: StringName in _sheets:
		if _sheets[id] == null:
			continue
		var whole := id == &"continente"
		if (id == &"abismo") != (p.global_position.y > Continent.SKY):
			continue
		var o := Vector3(MundoData.X0, 0, MundoData.Z0) + Vector3(1, 0, 1) * MundoData.LADO * 0.5 if whole else Continent.origin_of(id)
		var off := me - Vector2(o.x, o.z)
		var half := MundoData.LADO * 0.5 if whole else Region.half_of(id) # el mapa.png cubre toda la región
		var far := half + reach
		if absf(off.x) > far or absf(off.y) > far:
			continue
		var pieces: Array = [circle]
		if absf(off.x) > half - reach or absf(off.y) > half - reach: # cerca del borde: solo la parte que le toca
			var land := PackedVector2Array()
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				land.append(mid + (corner * half - off).rotated(turn) * scale_)
			pieces = Geometry2D.intersect_polygons(land, circle)
		for piece: PackedVector2Array in pieces:
			var uvs := PackedVector2Array()
			for at: Vector2 in piece:
				uvs.append(((at - mid).rotated(-turn) / scale_ + off) / (half * 2.0) + Vector2(0.5, 0.5))
			if not Geometry2D.triangulate_polygon(piece).is_empty():
				draw_colored_polygon(piece, Color(0.68, 0.66, 0.64) if id == &"abismo" else Color(0.42, 0.41, 0.4), uvs, _sheets[id])
	for r: Rect2 in _rooms:
		var quad := PackedVector2Array()
		for corner: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			quad.append(mid + (corner - me).rotated(turn) * scale_)
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(quad, circle):
			# Las esquinas que apenas asoman no se pueden triangular.
			if not Geometry2D.triangulate_polygon(piece).is_empty():
				draw_colored_polygon(piece, UiKit.SLATE_HI)
				piece.append(piece[0])
				draw_polyline(piece, Color(UiKit.BRASS, 0.8), 1.5, true)
	draw_arc(mid, radius, 0, TAU, 96, UiKit.OBSIDIAN, 6.0, true)
	draw_arc(mid, radius, 0, TAU, 96, UiKit.BRASS, 2.0, true)
	for i in range(1, 12):
		var d := Vector2.from_angle(i * TAU / 12.0 - PI / 2.0 + turn)
		draw_line(mid + d * (radius - (9.0 if i % 3 == 0 else 5.0)), mid + d * radius, UiKit.BRASS, 1.5, true)
	var north := mid + Vector2.UP.rotated(turn) * (radius - 4.0)
	draw_circle(north, UiKit.fs(13), UiKit.OBSIDIAN)
	draw_arc(north, UiKit.fs(13), 0, TAU, 24, UiKit.BRASS_DIM, 1.0, true)
	draw_string(UiKit.display(), north + Vector2(-20, UiKit.fs(7)), "N", HORIZONTAL_ALIGNMENT_CENTER, 40, UiKit.fs(21), UiKit.BONE)
	for m: Dictionary in marks:
		if not is_instance_valid(m.node):
			continue
		var at3: Vector3 = (m.node as Node3D).global_position
		var off := (Vector2(at3.x, at3.z) - me).rotated(turn) * scale_
		var rim := radius - 12.0
		if off.length() > rim:
			if not m.get("clamp", false):
				continue
			off = off.limit_length(rim)
		var at := mid + off
		if m.kind == &"enemigo" and not m.filled:
			draw_circle(at, 6.0, Color(UiKit.OBSIDIAN, 0.7))
			draw_arc(at, 5.0, 0, TAU, 16, UiKit.BAD, 2.0, true)
		else:
			UiGlyphs.mark(self, m.kind, at, 5.0 if m.kind == &"enemigo" else 7.5)
	for mate: Dictionary in Coop.teammates(): # lejos se queda en el borde, marcando para dónde está
		var at3: Vector3 = mate.pos
		if (at3.y > Continent.SKY) != (p.global_position.y > Continent.SKY):
			continue
		var off := (Vector2(at3.x, at3.z) - me).rotated(turn) * scale_
		UiGlyphs.mark(self, &"compa", mid + off.limit_length(radius - 12.0), 7.0, float(mate.yaw) - turn)
	UiGlyphs.mark(self, &"vos", mid, 7.0, yaw - turn)
