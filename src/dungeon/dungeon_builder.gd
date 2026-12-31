class_name DungeonBuilder
extends Node3D
## Instancia un layout: salas, cerraduras, navmesh, botín, peligros, encuentros, jefe y salida.
## World lo usa con `await build(params)`; params = WorldState.expedition.

signal built()

const ATMOSPHERE := "res://scenes/gfx/atmosphere.tscn"
const NOTES := {
	&"osario": ["Registro del osario", "«Los de la fila norte no se cuentan. El tabique suena hueco; que siga sonando así.»"],
	&"biblioteca": ["Diario del último custodio", "«Juramos que nadie cruzaría. El juramento sigue en pie. Nosotros, no tanto.»"],
	&"santuario": ["Plegaria gastada", "«Descansá acá. Más abajo el fuego recuerda cada nombre.»"],
}

## false = hornea la navmesh en el hilo principal (tests).
@export var threaded := true

var layout: Dictionary = {}
var rooms: Array[RoomTemplate] = []
var encounters: Dictionary = {}
var locks: Array[ShortcutDoor] = []
var mods: ExpeditionModifiers
var level: int = 1
var navigation: NavigationRegion3D
var current_room := -1
var visited: Dictionary = {}

var _stratum: StratumDefinition
var _cells: Dictionary = {}
var _uid := ""
var _helping := false ## es la mazmorra del anfitrión: sin rejas ni enemigos propios
var _tick := 0.0
var _elapsed := 0.0
var _burst_in := 6.0
var _warned := 0
var _seals: Array[Node3D] = []

func build(params: Dictionary) -> void:
	_stratum = Database.get_def(&"stratum", StringName(params.get(&"stratum_id", &""))) as StratumDefinition
	var seed_value := int(params.get(&"seed", 0))
	_helping = params.get(&"coop", false)
	var depth := maxi(1, int(params.get(&"depth", 1)))
	mods = ExpeditionModifiers.new(params.get(&"modifiers", []))
	if _stratum:
		layout = DungeonGenerator.generate(&"abismo", seed_value, _stratum.main_path, _stratum.branches)
		level = Expedition.level_for(_stratum, depth)
	else:
		layout = DungeonGenerator.generate(&"cripta", seed_value)
		level = maxi(GameSession.character.level, 3) + (depth - 1) * 2
	if layout.is_empty():
		return
	if not EventBus.boss_ended.is_connected(_open_arena):
		EventBus.boss_ended.connect(_open_arena)
	_uid = "exp%d" % seed_value
	_place_rooms()
	_setup_atmosphere()
	await _bake_navmesh()
	# Después de la navmesh: las rejas no deben partirla.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "botin"])
	_place_locks()
	_populate(rng, depth)
	current_room = -1
	_enter_room(layout.start)
	built.emit()
	if _stratum and not _helping:
		QuestService.notify(&"reach", StringName("umbral_estrato_%d" % _stratum.index))

## Transformación de una sala: su huella local (0..w, 0..d) girada y apoyada en la grilla.
static func room_transform(r: Dictionary) -> Transform3D:
	var s: Vector2i = RoomCatalog.ROOMS[r.template].size
	var w := s.x * RoomTemplate.CELL
	var d := s.y * RoomTemplate.CELL
	var shift: Vector3 = [Vector3.ZERO, Vector3(d, 0, 0), Vector3(w, 0, d), Vector3(0, 0, w)][r.rot]
	return Transform3D(Basis(Vector3.UP, -PI * 0.5 * int(r.rot)),
		Vector3(r.cell.x * RoomTemplate.CELL, int(r.level) * 2.0, r.cell.y * RoomTemplate.CELL) + shift)

func _place_rooms() -> void:
	var holder := Node3D.new()
	holder.name = "salas"
	add_child(holder)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([layout.seed, "utileria"])
	for r: Dictionary in layout.rooms:
		var room := RoomCatalog.scene(r.template).instantiate() as RoomTemplate
		room.transform = room_transform(r)
		holder.add_child(room)
		Sondas.mark(room, AABB(Vector3.ZERO, Vector3(room.size.x * RoomTemplate.CELL, room.height, room.size.y * RoomTemplate.CELL)))
		var used: Array = []
		for l: Dictionary in layout.links:
			if l.a == r.id:
				used.append(l.sa)
			if l.b == r.id:
				used.append(l.sb)
		_scatter(room, rng, used.map(func(s: int) -> Vector3: return socket_transform(r.id, s).origin))
		_open_circles(room)
		room.assemble(used)
		rooms.append(room)
		for x in (r.size as Vector2i).x:
			for z in (r.size as Vector2i).y:
				_cells[(r.cell as Vector2i) + Vector2i(x, z)] = r.id
		if _stratum:
			for light: Node in room.find_children("*", "DynamicLight", false, false):
				var l := light as DynamicLight
				if l.light_color.b > l.light_color.g:
					l.light_color = _stratum.accent_color

## Entre las piedras del círculo pasa el jugador pero no la navmesh (radio 0,5): sin enlaces, adentro queda una isla.
func _open_circles(room: RoomTemplate) -> void:
	for c: Node in room.get_children():
		var p := c as KitPiece
		if p == null or p.piece != &"circulo_piedra" or p.transform.basis.y.length() < 0.5: # los aplastados se pisan
			continue
		for gap: Array in [[Vector3(0.9, 0, 0.37), Vector3(2.6, 0, 0.37)], [Vector3(-0.9, 0, 0.3), Vector3(-2.6, 0, 0.3)], [Vector3(0.04, 0, -0.9), Vector3(0.04, 0, -2.6)]]:
			var link := NavigationLink3D.new()
			link.start_position = p.transform * (gap[0] as Vector3)
			link.end_position = p.transform * (gap[1] as Vector3)
			room.add_child(link)

## Escombros y velas distintos en cada expedición.
func _scatter(room: RoomTemplate, rng: RandomNumberGenerator, mouths: Array) -> void:
	for m in room.markers(&"detritus"):
		var piece: StringName = [&"escombros", &"huesos", &"calaveras", &"velas", &"urna", &"libros", &""][rng.randi() % 7]
		if piece == &"":
			continue
		var p := KitPiece.new()
		p.piece = piece
		var s := rng.randf_range(0.7, 1.1)
		p.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s),
			m.position + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
		var at := room.transform * p.position
		if mouths.any(func(mouth: Vector3) -> bool: return mouth.distance_to(at) < 3.0):
			p.free() # delante de una puerta corta el paso
			continue
		room.add_child(p)

func _setup_atmosphere() -> void:
	if not ResourceLoader.exists(ATMOSPHERE):
		return
	var weather := GameSession.world.forecast
	var atm := (load(ATMOSPHERE) as PackedScene).instantiate() as Atmosphere
	atm.avanzar_hora = false
	atm.clima_inicial = &"despejado"
	add_child(atm)
	var ambience := &"cripta"
	if _stratum and ResourceLoader.exists("res://data/region_ambiente/estrato_%d.tres" % _stratum.index):
		ambience = StringName("estrato_%d" % _stratum.index)
	atm.set_region(ambience)
	GameSession.world.weather = weather
	if mods.flags.has(&"niebla_arcana"):
		atm.region = atm.region.duplicate() as RegionAmbience
		atm.region.niebla_densidad *= 3.5
		atm.region.volumetrica *= 2.0
		atm.region.niebla_color = Color(0.22, 0.05, 0.2)

func _bake_navmesh() -> void:
	navigation = NavigationRegion3D.new()
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.agent_radius = 0.5
	nm.agent_height = 2.0
	nm.agent_max_climb = 0.5
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	var data := NavigationMeshSourceGeometryData3D.new()
	if is_inside_tree():
		NavigationServer3D.parse_source_geometry_data(nm, data, get_node(^"salas"))
	if threaded and is_inside_tree():
		var done := [false]
		NavigationServer3D.bake_from_source_geometry_data_async(nm, data, func() -> void: done[0] = true)
		while not done[0]:
			await get_tree().process_frame
	else:
		NavigationServer3D.bake_from_source_geometry_data(nm, data)
	navigation.navigation_mesh = nm
	if is_inside_tree(): # la región deja en el mapa su grilla, más gruesa: con esa los umbrales quedan cortados
		var map := get_world_3d().navigation_map
		NavigationServer3D.map_set_cell_size(map, nm.cell_size)
		NavigationServer3D.map_set_cell_height(map, nm.cell_height)
	add_child(navigation)

## Punto y orientación de una boca, en mundo (-Z local mira hacia afuera de la sala).
func socket_transform(room_id: int, socket: int) -> Transform3D:
	var s := DungeonGenerator.world_socket(layout.rooms[room_id], socket)
	var out: Vector2i = DungeonGenerator.DIRS[s.dir]
	var at := Vector3((s.cell.x + 0.5) * RoomTemplate.CELL, int(s.level) * 2.0, (s.cell.y + 0.5) * RoomTemplate.CELL)
	return Transform3D(Basis(Vector3.UP, -PI * 0.5 * int(s.dir)), at + Vector3(out.x, 0, out.y) * RoomTemplate.CELL * 0.5)

func _place_locks() -> void:
	if _helping:
		return
	for l: Dictionary in layout.links:
		if l.lock == "":
			continue
		var s := ShortcutDoor.new()
		s.kind = "reja"
		s.uid = StringName("%s/reja_%d_%d" % [_uid, l.a, l.b])
		s.transform = socket_transform(l.a, l.sa)
		s.set_meta(&"link", l)
		match String(l.lock):
			"llave":
				s.key_flag = StringName(_uid + "_llave")
			"sello":
				s.remote_only = true
			"atajo":
				s.inside_only = true
		add_child(s)
		_dress_gate(s)
		locks.append(s)

func _dress_gate(s: ShortcutDoor) -> void:
	var body := s.get(&"_body") as Node
	for mesh in body.find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).visible = false
	body.add_child(KitLib.visual(&"reja"))

func _global_points(room: RoomTemplate, role: StringName) -> Array:
	return room.markers(role).map(func(m: Marker3D) -> Vector3: return room.transform * m.position)

func _marker_transform(room: RoomTemplate, m: Marker3D) -> Transform3D:
	return room.transform * m.transform

func _populate(rng: RandomNumberGenerator, depth: int) -> void:
	var plan := DungeonPopulation.plan(layout, mods, GameSession.difficulty, depth, _stratum)
	for r: Dictionary in layout.rooms:
		var room := rooms[r.id]
		var chest: Chest = null
		for m in room.markers(&"cofre"):
			if r.role != &"arena":
				chest = _chest(room, m, r)
		for m in room.markers(&"santuario"):
			_shrine(room, m)
		for m in room.markers(&"llave"):
			if r.id == layout.ids.get(layout.key_room, -1):
				var key := DungeonKey.new()
				key.uid = StringName(_uid + "/llave")
				key.flag = StringName(_uid + "_llave")
				key.transform = _marker_transform(room, m)
				add_child(key)
		# La llave tiene que estar aunque la sala elegida no tenga puesto propio.
		if r.id == layout.ids.get(layout.key_room, -1) and room.markers(&"llave").is_empty():
			var key := DungeonKey.new()
			key.uid = StringName(_uid + "/llave")
			key.flag = StringName(_uid + "_llave")
			key.transform = _marker_transform(room, room.markers(&"centro")[0])
			add_child(key)
		for m in room.markers(&"secreto"):
			var wall := SecretWall.new()
			wall.uid = StringName("%s/pared_%d" % [_uid, r.id])
			wall.size = Vector3(4.0, 5.0, 0.6)
			wall.transform = _marker_transform(room, m)
			add_child(wall)
			if chest:
				chest.hidden = true
				_hide(chest)
				wall.reveals = [wall.get_path_to(chest)]
		for m in room.markers(&"acertijo"):
			var puzzle := PuzzleGlyphs.new()
			puzzle.uid = StringName("%s/glifos_%d" % [_uid, r.id])
			puzzle.order.assign([[2, 0, 1], [1, 2, 0], [0, 2, 1]][rng.randi() % 3])
			puzzle.transform = _marker_transform(room, m)
			add_child(puzzle)
			if chest:
				chest.hidden = true
				_hide(chest)
				puzzle.reveals = [puzzle.get_path_to(chest)]
			var names := ["la luna", "la estrella", "la montaña"]
			_note(puzzle.transform * Transform3D(Basis.IDENTITY, Vector3(3.2, 0, 1.0)), "Losa grabada",
				"«Primero %s, después %s, al final %s.»" % [names[puzzle.order[0]], names[puzzle.order[1]], names[puzzle.order[2]]],
				"%s/pista_glifos_%d" % [_uid, r.id])
		for m in room.markers(&"trampa"):
			var trap := TrapZone.new()
			trap.kind = m.get_meta(&"kind", "pinchos")
			trap.size = Vector3(3.2, 1.0, 3.2)
			trap.transform = _marker_transform(room, m)
			add_child(trap)
		for m in room.markers(&"nota"):
			if NOTES.has(r.template):
				_note(_marker_transform(room, m), NOTES[r.template][0], NOTES[r.template][1], "cripta/nota_%s" % r.template,
					&"pista_pared" if r.template == &"osario" else &"")
		_breakables(room, r, rng)
		if plan.has(r.id):
			_encounter(room, r, plan[r.id].ids, plan[r.id].elites)
		if r.id == layout.boss:
			var boss: StringName = _stratum.boss if _stratum else &"custodio"
			if _stratum and GameSession.world.expedition.get(&"secret", false):
				boss = StringName(GameSession.world.expedition.get(&"ritual", &"devorador_estrellas"))
			_encounter(room, r, [boss] as Array[StringName], 0, true)
	for s in locks:
		var l: Dictionary = s.get_meta(&"link")
		if l.lock == "sello" and not encounters.has(l.a):
			s.open()
	_story()

## Lo que la historia pone en cada estrato (07_ids_mundo): en la sala de entrada, que siempre se alcanza.
func _story() -> void:
	if _stratum == null:
		return
	var start := entry()
	match _stratum.index:
		3: # la placa de la forja (m11)
			var plate := Note.new()
			plate.dialogue_id = &"nota_18"
			plate.uid = &"inscripcion_forja"
			plate.transform = _beside(start, 2.4)
			add_child(plate)
		4: # el eco que espera (m11)
			var echo := (load("res://scenes/interact/npc.tscn") as PackedScene).instantiate() as Npc
			echo.npc_id = &"eco_arcanista"
			echo.transform = _beside(start, 2.4)
			add_child(echo)

## Al costado de donde se aparece, mirando hacia ahí, y sin tapar el paso.
static func _beside(start: Transform3D, side: float) -> Transform3D:
	var at := start.origin + start.basis.x * side - start.basis.z * 1.5
	return Transform3D(Basis.looking_at((at - start.origin).slide(Vector3.UP).normalized()), at)

func _encounter(room: RoomTemplate, r: Dictionary, ids: Array[StringName], elites: int, boss: bool = false) -> void:
	if _helping:
		return
	var enc := DungeonEncounter.new()
	enc.name = "%s_%d" % [r.template, r.id]
	enc.ids = ids
	enc.elites = elites
	enc.level = level
	enc.mods = mods
	enc.boss = boss
	for role: StringName in [&"melee", &"ranged", &"heavy", &"elite", &"boss"]:
		var pts := _global_points(room, role)
		if not pts.is_empty():
			enc.points[role] = pts
	enc.position = room.transform * room.markers(&"centro")[0].position
	add_child(enc)
	encounters[r.id] = enc
	enc.cleared.connect(_on_cleared.bind(r))

func _on_cleared(r: Dictionary) -> void:
	for s in locks:
		var l: Dictionary = s.get_meta(&"link")
		if l.lock == "sello" and l.a == r.id:
			s.open()
	if r.role == &"elite":
		EventBus.toast.emit("El sello se rompió: la reja cede.", &"bien")
		if not _stratum:
			_quest_interact(&"cripta_sala_elite")
	if r.id == layout.boss:
		_victory()

func _quest_interact(id: StringName) -> void:
	GameSession.world.opened[id] = true
	QuestService.notify(&"interact", id)

func _victory() -> void:
	if Expedition.active():
		GameSession.world.expedition[&"victory"] = true
	var room := rooms[layout.boss]
	if not _stratum:
		GameSession.world.opened[&"custodio"] = true
	for m in room.markers(&"portal"):
		var portal := Portal.new()
		portal.kind = "salida"
		portal.target = GameSession.world.region if _stratum else &"valle" # se sale por donde se bajó
		portal.target_entry = &"pozo" if _stratum else &"cripta"
		portal.uid = StringName(_uid + "/salida")
		portal.transform = _marker_transform(room, m)
		add_child(portal)
	for m in room.markers(&"cofre"):
		_chest(room, m, layout.rooms[layout.boss])
	if _stratum and _stratum.index == 5 and not GameSession.character.decisions.has(&"m13_decision"):
		var core := NucleoHechizo.new()
		core.transform = _marker_transform(room, room.markers(&"centro")[0])
		add_child(core)
	var first_flag := StringName("primera_%s" % (_stratum.id if _stratum else &"cripta"))
	var first: bool = not GameSession.flag(first_flag, false)
	GameSession.set_flag(first_flag, true)
	var reward := {&"oro": 150, &"esencia": 6, &"fragmento_runa": 2} if first else {&"oro": 40, &"esencia": 1}
	for id: StringName in reward:
		GameSession.add_resource(id, roundi(reward[id] * Expedition.reward_mult()))
	EventBus.toast.emit("Primera victoria: recompensa completa." if first else "Victoria.", &"botin")

func _chest(room: RoomTemplate, m: Marker3D, r: Dictionary) -> Chest:
	var c := Chest.new()
	c.tier = "jefe" if r.role == &"arena" else ("oculto" if r.role in [&"osario", &"acertijo"] else "raro" if r.role in [&"cofre", &"elite"] else "comun")
	c.level = level
	c.uid = StringName("%s/cofre_%d" % [_uid, r.id])
	if r.role == &"cofre" and not _stratum and r.template == &"cofre" and r.id == layout.ids.get(9, -1):
		c.quest_id = &"cripta_cofre_bifurcacion"
		if not GameSession.world.opened.has(&"cripta_cofre_bifurcacion"):
			c.uid = &"cripta_cofre_bifurcacion"
	c.transform = _marker_transform(room, m)
	add_child(c)
	return c

func _hide(chest: Chest) -> void:
	if not chest.is_done() and not GameSession.world.opened.has(StringName(chest.uid + ":visto")):
		chest.visible = false
		chest.enabled = false
		chest.process_mode = Node.PROCESS_MODE_DISABLED

func _shrine(room: RoomTemplate, m: Marker3D) -> void:
	var s := Shrine.new()
	s.uid = StringName("%s/santuario" % (_uid if _stratum else "cripta"))
	s.shrine_name = "Santuario del Abismo" if _stratum else "Santuario de la Cripta"
	s.transform = _marker_transform(room, m)
	add_child(s)
	for mesh in s.find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).visible = false
	var stone := KitLib.visual(&"columna_ritual")
	stone.scale = Vector3.ONE * 0.7
	s.add_child(stone)

func _note(at: Transform3D, title: String, text: String, uid: String, flag: StringName = &"") -> void:
	var note := Inscription.new()
	note.title = title
	note.text = text
	note.uid = StringName(uid)
	note.sets_flag = flag
	note.book = true
	note.transform = at
	add_child(note)

func _breakables(room: RoomTemplate, r: Dictionary, rng: RandomNumberGenerator) -> void:
	for m in room.markers(&"detritus"):
		var roll := rng.randf()
		var at := room.transform * (m.position + Vector3(0.7, 0, 0.4))
		if roll < 0.3:
			var urn := Breakable.new()
			urn.uid = StringName("%s/urna_%d_%d" % [_uid, r.id, m.get_index()])
			urn.level = level
			urn.position = at
			add_child(urn)
		elif roll < 0.4:
			var vein := ResourceNode.new()
			vein.kind = "mineral" if rng.randf() < 0.6 else "esencia"
			vein.uid = StringName("%s/veta_%d_%d" % [_uid, r.id, m.get_index()])
			vein.position = at
			add_child(vein)

func entry(_id: StringName = &"inicio") -> Transform3D:
	if rooms.is_empty():
		return Transform3D.IDENTITY
	var start := rooms[layout.start]
	return start.transform * start.markers(&"inicio")[0].transform

func room_at(pos: Vector3) -> int:
	return _cells.get(Vector2i(floori(pos.x / RoomTemplate.CELL), floori(pos.z / RoomTemplate.CELL)), -1)

## Salas a `hops` salas de distancia; los pasillos no cuentan.
func neighbors(id: int, hops: int = 1) -> Dictionary:
	var out := {id: 0}
	var queue: Array = [id]
	while not queue.is_empty():
		var at: int = queue.pop_front()
		for l: Dictionary in layout.links:
			var next: int = l.b if l.a == at else (l.a if l.b == at else -1)
			if next < 0 or out.has(next):
				continue
			var cost := 0 if layout.rooms[next].role == &"pasillo" else 1
			if int(out[at]) + cost <= hops:
				out[next] = int(out[at]) + cost
				queue.append(next)
	return out

func _enter_room(id: int) -> void:
	current_room = id
	visited[id] = true
	var near := neighbors(id)
	for i in rooms.size():
		rooms[i].visible = near.has(i)
	if not is_inside_tree():
		return
	var parent: Node = World.current.actors if is_instance_valid(World.current) else self
	for i: int in near:
		if encounters.has(i):
			(encounters[i] as DungeonEncounter).activate(parent)

func _process(delta: float) -> void:
	if layout.is_empty():
		return
	_elapsed += delta
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.25
		var who: Node3D = GameSession.player if is_instance_valid(GameSession.player) else null
		if who == null:
			who = get_viewport().get_camera_3d()
		if who:
			var id := room_at(who.global_position)
			if id >= 0 and id != current_room:
				_enter_room(id)
		_check_time()
		_check_arena()
	if mods.flags.has(&"suelo_inestable") and is_instance_valid(GameSession.player):
		_burst_in -= delta
		if _burst_in <= 0.0:
			_burst_in = randf_range(5.0, 9.0)
			TrapZone.burst(GameSession.player, &"fisico", 2.0, 1.1)

## La arena se cierra cuando la pelea empieza con el jugador adentro.
func _check_arena() -> void:
	var enc := encounters.get(layout.boss) as DungeonEncounter
	var who := GameSession.player as Node3D
	if enc == null or not _seals.is_empty() or enc.alive.is_empty() or not is_instance_valid(enc.alive[0]) or not is_instance_valid(who) \
			or room_at(who.global_position) != layout.boss:
		return
	var boss := enc.alive[0] as Boss
	if boss == null or not boss.fighting:
		return
	var doors: Array[Transform3D] = []
	for l: Dictionary in layout.links:
		if l.a == layout.boss or l.b == layout.boss:
			var at := socket_transform(layout.boss, l.sa if l.a == layout.boss else l.sb)
			if at.origin.distance_to(who.global_position) < 2.0:
				return # todavía en el umbral: cerrar lo dejaría trabado en la reja
			doors.append(at)
	for at in doors:
		var body := StaticBody3D.new()
		body.transform = at
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(RoomTemplate.CELL, 6.0, 0.5)
		shape.shape = box
		shape.position.y = 3.0
		body.add_child(shape)
		body.add_child(KitLib.visual(&"reja"))
		add_child(body)
		_seals.append(body)

func _open_arena(_boss: Node = null, _victory_: bool = false) -> void:
	for s in _seals:
		if is_instance_valid(s):
			s.queue_free()
	_seals.clear()

func _check_time() -> void:
	if mods.time_limit <= 0.0:
		return
	var left := mods.time_limit - _elapsed
	var marks := [300.0, 60.0, 0.0]
	if _warned < marks.size() and left <= marks[_warned]:
		EventBus.toast.emit(["Quedan 5 minutos.", "¡Queda un minuto!", "Se acabó el tiempo del contrarreloj."][_warned],
			&"mal" if _warned == 2 else &"info")
		_warned += 1

## Para el minimapa. cells en coordenadas de grilla (4 m).
func layout_map() -> Dictionary:
	var list: Array = []
	for r: Dictionary in layout.get("rooms", []):
		list.append({"id": r.id, "rect": Rect2i(r.cell, r.size), "role": r.role, "level": r.level,
			"visited": visited.has(r.id), "current": r.id == current_room})
	var links: Array = []
	for l: Dictionary in layout.get("links", []):
		var s := DungeonGenerator.world_socket(layout.rooms[l.a], l.sa)
		links.append({"a": l.a, "b": l.b, "lock": l.lock, "cell": s.cell, "dir": s.dir})
	var who: Node3D = GameSession.player if is_instance_valid(GameSession.player) else null
	return {"rooms": list, "links": links, "boss": layout.get("boss", -1),
		"player": Vector2(who.global_position.x, who.global_position.z) / RoomTemplate.CELL if who else Vector2.ZERO,
		"yaw": who.global_rotation.y if who else 0.0}
