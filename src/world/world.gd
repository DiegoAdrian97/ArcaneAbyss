class_name World
extends Node3D
## Escena de juego: carga región o mazmorra, ubica al jugador, sigue el combate y suelta botín.

const PLAYER := "res://scenes/player/player.tscn"
const ATMOSPHERE := "res://scenes/gfx/atmosphere.tscn"
const DUNGEON := "res://src/dungeon/dungeon_builder.gd"
const AGGRO_RANGE := 35.0
const CLOSE_RANGE := 6.0
const WAKE_DIST := 74.0 ## más cerca que esto se despiertan los dormidos a la vista
const BEHIND_DIST := 45.0 ## a tu espalda y más lejos que esto tampoco se simulan (ya no dan sombra)
var _map_hotkeys := OS.has_feature("editor") and OS.get_cmdline_user_args().has("--map-baker-hotkeys")


const MAP_BAKER_PATH := "res://tools/mapa/map_baker.gd"

var _map_baker: Node


static var current: World
## Las capturas lo apagan: precalentar todos los efectos no entra en la memoria de una máquina sin placa.
static var warm := true
static var stream := true ## igual con traer la región vecina

@onready var actors: Node3D = $actors
@onready var effects: Node3D = $effects
@onready var drops: Node3D = $drops
## Región que pisa el jugador, o mazmorra.
var level_root: Node3D
var continent: Continent ## null en una mazmorra
var player: Player
var build_mode: BuildMode
# Revisar una fracción por paso. Las referencias muertas salen al recorrer su lote.
var _sleepers: Array[Array] = [[],[],[],[],[],[]]
var _cursor := 0
var _next_slot := 0
var _sim_clock := 0.0

func park_enemy(actor: Enemy) -> void:
	if not actor.sleep_queued:
		actor.sleep_queued = true
		_sleepers[_next_slot].append(actor)
		_next_slot = (_next_slot + 1) % _sleepers.size()
	actor.sleep_since = _sim_clock
	actor.set_physics_process(false)
	actor.combatant.set_physics_process(false)

func _poll_sleepers(delta: float) -> void:
	_sim_clock += delta
	var batch := _sleepers[_cursor]
	_cursor = (_cursor + 1) % _sleepers.size()
	if batch.is_empty():
		return
	var hero := player.global_position if is_instance_valid(player) else Vector3.INF
	for i in range(batch.size()-1,-1,-1):
		if not is_instance_valid(batch[i]):
			batch.remove_at(i)
			continue
		var e := batch[i] as Enemy
		if not e.is_inside_tree() or e.sleep_since < 0.0:
			e.sleep_queued = false
			batch.remove_at(i)
			continue
		if hero == Vector3.INF or not e.can_sleep() or Coop.nearest(e.global_position, INF) <= WAKE_DIST or (e.global_position.distance_squared_to(hero) <= WAKE_DIST * WAKE_DIST and not _behind(e.global_position)):
			e.sleep_queued = false
			e.wake_simulation()
			batch.remove_at(i)

## ¿Lejos y fuera de la pantalla, a tu espalda? El margen cubre el campo de visión más abierto.
func _behind(at: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return false
	var to := at - cam.global_position
	return to.length_squared() > BEHIND_DIST * BEHIND_DIST and to.normalized().dot(-cam.global_basis.z) < -0.2

## Las patrullas tranquilas que quedaron atrás dejan de simularse hasta que las mires o te acerques.
func _park_unseen() -> void:
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		var e := n as Enemy
		if e and e.sleep_since < 0.0 and _behind(e.global_position) and e.can_sleep() and (e.flying or e.is_on_floor()):
			if e.anim:
				e.anim.active = false
			if e.nav:
				e.nav.avoidance_enabled = false
			park_enemy(e)

var _aggro_timer := 0.0
var rng := RandomNumberGenerator.new()

func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null

func _ready() -> void:
	add_child(preload("res://src/magic/vfx/impact_response.gd").new())
	rng.randomize()
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.hour_changed.connect(func(_h: float) -> void: _update_ambience())
	build_mode = BuildMode.new()
	build_mode.name = "BuildMode"
	add_child(build_mode)

var _survey_timer := 0.0
var _lookouts: Array[Dictionary] = []
var preview_all := false
var preview_grid := false


func map_preview() -> bool:
	return OS.has_feature("editor") and SaveService.dir == "user://test/map-preview/saves" and Coop.net.local_id == 0


static func map_bounds(aloft: bool) -> Rect2:
	if not aloft:
		return WorldState.Survey.LAND
	var origin := Continent.origin_of(&"abismo")
	var half := Region.half_of(&"abismo")
	return Rect2(Vector2(origin.x, origin.z) - Vector2.ONE * half, Vector2.ONE * half * 2.0)


func _survey_position() -> void:
	if not is_instance_valid(continent) or continent.map_baking or not stream or not is_instance_valid(player):
		return
	if not player.is_inside_tree() or player.dead or not player.riding or Expedition.active():
		return
	var pos := player.global_position
	var sky := GameSession.world.region == &"abismo"
	if sky != (pos.y > Continent.SKY):
		return
	var d := Mundo.datos()
	if d == null:
		return
	var bounds := map_bounds(sky)
	var atlas := GameSession.world.atlas(sky)
	var zones := PackedByteArray() if sky else d.zona
	var at := Vector2(pos.x, pos.z)
	var lookout := false
	if not sky and not player.riding.seated() and player.is_on_floor():
		if _lookouts.is_empty():
			for place: Dictionary in Mundo.FIJOS:
				if place.t in ["nr_cielo", "ml_lente", "torre_eco", "fv_torre", "ce_torre"]:
					_lookouts.append(place)
		for p in _lookouts:
			if at.distance_squared_to(Vector2(p.x, p.z)) <= 144.0 and absf(pos.y - p.y) < 35.0:
				lookout = true
				break
	var radius := WorldState.Survey.radius(player.riding.seated(), player.riding.flying, lookout)
	atlas.reveal(at, radius, zones, 0, bounds)
	# Solo la posición actual de aliados presentes, nunca sus guardados ni sus santuarios.
	for mate: Dictionary in Coop.teammates():
		var other: Vector3 = mate.pos
		if WorldState.Survey.nearby(pos, other, Continent.SKY):
			atlas.reveal(Vector2(other.x, other.z), 100, zones, mate.peer, bounds)


func _physics_process(delta: float) -> void:
	_survey_timer -= delta
	if _survey_timer <= 0.0 and not SceneRouter.busy:
		_survey_timer = 0.35
		_survey_position()
	_poll_sleepers(delta)
	_aggro_timer -= delta
	if _aggro_timer <= 0.0:
		_aggro_timer = 0.5
		_park_unseen()
		if is_instance_valid(player) and enemy_engaged():
			GameSession.set_in_combat(true)

## Hay algún enemigo persiguiendo o atacando cerca (para música y guardado).
func enemy_engaged() -> bool:
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		var e := n as Enemy
		if e == null or e.is_dead() or e.combatant.has_meta("coop_suspended") or not e.state in [&"persecucion", &"ataque", &"recuperacion"]:
			continue
		# El que quedó buscándote del otro lado de una pared no te impide descansar ni viajar.
		var far := e.global_position.distance_to(player.global_position)
		if far < CLOSE_RANGE or (far < AGGRO_RANGE and EnemyFx.clear_line(get_world_3d(), player.eye_position(), e.combatant.aim_point())):
			return true
	return false

func clear() -> void:
	if is_inside_tree() and current == self:
		get_tree().call_group(&"impact_response", &"reset_field")
	for batch in _sleepers:
		for actor in batch:
			if is_instance_valid(actor):
				actor.sleep_queued = false
				actor.wake_simulation()
		batch.clear()
	for container: Node in [actors, effects, drops]:
		for c in container.get_children():
			container.remove_child(c)
			c.queue_free()
	for root: Node in [continent, level_root]:
		if root and root.get_parent() == self:
			remove_child(root)
			root.queue_free()
	continent = null
	level_root = null
	player = null
	Continent.Purga.later()

## Lo anterior se libera al final del cuadro: cargar encima tendría dos regiones enteras en la memoria de la placa.
func _let_go() -> void:
	for i in 2:
		await get_tree().process_frame

func region_def() -> RegionDefinition:
	return Database.get_def(&"region", GameSession.world.region) as RegionDefinition

func load_region(id: StringName, entry: StringName = &"inicio") -> void:
	clear()
	await _let_go()
	var goal := Vector3.INF # dónde va a aparecer, si no es una entrada de una zona a mano
	if entry == &"guardado":
		goal = GameSession.world.position
		if Mundo.es_zona(id) and not Sector.MANO.has(id) and Continent.at_mano(goal) == &"valle": # partida de cuando esa zona era un lugar aparte
			goal = Mundo.puerta(id)
			entry = &"inicio"
	elif String(entry).begins_with(Shrine.KEY):
		goal = JsonUtil.vec3((GameSession.flag(entry, {}) as Dictionary).get("pos"))
	elif Mundo.es_zona(id) and not Sector.MANO.has(id):
		goal = Mundo.puerta(id)
	var mapped := Database.get_def(&"region", id) != null # las de prueba no están en el mapa
	if mapped and goal.is_finite():
		id = Continent.at(goal) # justo en la frontera, el piso puede ser de la otra
	GameSession.world.region = id
	var def := region_def()
	var open := mapped and goal.is_finite() and Continent.at_mano(goal) == &"" # en la tierra de alrededor, que se arma de a sectores
	if open:
		level_root = null
	elif def and ResourceLoader.exists(def.scene_path):
		level_root = (load(def.scene_path) as PackedScene).instantiate() as Node3D
	else:
		var stub := StubRegion.new()
		stub.region_id = id
		level_root = stub
	if open or level_root is Region:
		continent = Continent.new()
		continent.name = "Continente"
		add_child(continent)
		var seasons := (load("res://src/world/outdoor_events.gd") as GDScript).new() as Node3D
		seasons.name = "Ciclos"
		continent.add_child(seasons)
		continent.region_ready.connect(func(other: StringName) -> void: LootDrop.restore(drops, String(other)))
		if open:
			level_root = await continent.mundo.alrededor(goal)
			if not is_instance_valid(level_root):
				return
		else:
			level_root.position = Continent.origin_of(id)
			continent.add_child(level_root)
	else:
		add_child(level_root)
	_ensure_atmosphere()
	# Recién cargado, el suelo existe para la física desde el paso siguiente: antes, todo se ubica a ciegas.
	for i in 2:
		await get_tree().physics_frame
	var at: Transform3D
	if entry == &"guardado":
		at = Transform3D(Basis(Vector3.UP, GameSession.world.yaw), goal)
	elif String(entry).begins_with(Shrine.KEY):
		at = Transform3D(Basis.IDENTITY, beside(shrine_pos(StringName(String(entry).trim_prefix(Shrine.KEY)), goal)))
	elif open:
		at = Transform3D(Basis.IDENTITY, goal)
	else:
		at = level_root.call(&"entry", entry)
	if continent:
		if not open:
			continent.add(level_root as Region)
			if id != &"abismo":
				await continent.mundo.alrededor(at.origin, 30.0) # cerca del borde, el suelo de al lado también
	else:
		LootDrop.restore(drops, String(id))
	spawn_player(at)
	_survey_position()
	_update_ambience()
	await _warm_up()
	if continent and stream:
		continent.bring_neighbours()

## Cruzar a otra zona caminando o volando: sin pantalla de carga. Lo que se pisa (`level_root`) lo lleva el continente.
func enter_region(id: StringName) -> void:
	GameSession.world.region = id
	_update_ambience()
	EventBus.region_entered.emit(id)

func load_dungeon(params: Dictionary) -> void:
	clear()
	await _let_go()
	if ResourceLoader.exists(DUNGEON):
		level_root = (load(DUNGEON) as GDScript).new() as Node3D
		add_child(level_root)
		await level_root.call(&"build", params)
	else:
		level_root = StubRegion.new()
		add_child(level_root)
	_ensure_atmosphere()
	spawn_player(level_root.call(&"entry", &"inicio"))
	LootDrop.restore(drops, LootDrop.place_of(Vector3.ZERO))
	var stratum := Database.get_def(&"stratum", StringName(params.get(&"stratum_id", &""))) as StratumDefinition
	AudioService.music(stratum.music if stratum else &"cripta")
	AudioService.ambience(stratum.ambience if stratum else [&"cripta"])
	AudioService.set_reverb(&"cripta")
	await _warm_up(stratum.boss if stratum else &"custodio")

## Altura del terreno en ese punto; -INF en una mazmorra o fuera del mapa.
static func ground_y(at: Vector3) -> float:
	if not is_instance_valid(current):
		return -INF
	if is_instance_valid(current.continent):
		return current.continent.height_at(at.x, at.z)
	var root := current.level_root
	return float(root.call(&"height_at", at.x, at.z)) if is_instance_valid(root) and root.has_method(&"height_at") else -INF

## El santuario de verdad, si está en este nivel: la posición guardada puede ser de una versión anterior del mapa.
func shrine_pos(uid: StringName, saved: Vector3) -> Vector3:
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		if n is Shrine and (n as Shrine).uid == uid:
			return (n as Shrine).global_position
	return saved

## Un lugar para pararse al lado de `pos`: con piso, lugar para el cuerpo y sin pared en el medio.
func beside(pos: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var body := CapsuleShape3D.new()
	body.radius = 0.4
	body.height = 1.7
	var fits := PhysicsShapeQueryParameters3D.new()
	fits.shape = body
	fits.collision_mask = 1
	for reach: float in [1.6, 2.1, 2.8]:
		for i in 12:
			# Primero de frente (+Z) y después abriendo hacia los costados.
			var turn := ceilf(i / 2.0) * TAU / 12.0 * (1.0 if i % 2 else -1.0)
			var at := pos + Vector3(0, 0, reach).rotated(Vector3.UP, turn)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 2.0, at + Vector3.DOWN * 2.0, 1))
			if hit.is_empty() or hit.normal.y < 0.75 or absf(hit.position.y - pos.y) > 1.1:
				continue
			var stand: Vector3 = hit.position
			fits.transform.origin = stand + Vector3.UP * 1.0
			var eye := Vector3.UP * 1.6
			if space.intersect_shape(fits, 1).is_empty() and space.intersect_ray(PhysicsRayQueryParameters3D.create(pos + eye, stand + eye, 1)).is_empty():
				return stand + Vector3.UP * 0.05
	var blind := pos + Vector3(0, 0.1, 1.5)
	return Vector3(blind.x, maxf(blind.y, ground_y(blind) + 0.1), blind.z)

## Teletransporte libre desde el mapa del mundo.
func teleport_to_map(target: Vector2) -> bool:
	if not map_preview():
		return false
	if not is_instance_valid(player):
		return false

	if not is_instance_valid(continent):
		return false

	if not target.is_finite():
		return false

	if Expedition.active():
		return false

	var destination := Vector3(
		target.x,
		0.0,
		target.y
	)

	# Abismo y superficie comparten X/Z. La altura no debe depender del orden de carga.
	var aloft := GameSession.world.region == &"abismo"
	if aloft:
		destination.y = Continent.origin_of(&"abismo").y
	elif not Rect2(MundoData.X0, MundoData.Z0, MundoData.LADO, MundoData.LADO).has_point(target):
		return false
	var region_id := Continent.at_mano(destination)
	var region: Region = continent.regions.get(region_id)
	if aloft and (region_id != &"abismo" or not is_instance_valid(region)):
		return false
	var terrain_y := region.height_at(target.x, target.y) if is_instance_valid(region) else continent.mundo.height_at(target.x, target.y)
	if not is_finite(terrain_y) or (terrain_y > Continent.SKY) != aloft:
		return false

	destination.y = terrain_y + 1.0

	UiManager.close()

	player.velocity = Vector3.ZERO

	player.place(
		Transform3D(
			player.global_basis,
			destination
		)
	)

	continent.arrive(player.global_position)

	player.reset_physics_interpolation()

	return true

## Viaje rápido a un santuario activo.
func travel(shrine_uid: StringName) -> bool:
	if GameSession.in_combat:
		return false
	for s in Shrine.travel_list():
		if s.id == shrine_uid:
			SaveService.autosave()
			UiManager.close()
			var here: bool = is_instance_valid(continent.under(s.pos)) if continent else level_root is StubRegion
			if is_instance_valid(player) and here:
				player.place(Transform3D(player.global_basis, beside(shrine_pos(s.id, s.pos))))
				if continent:
					continent.arrive(player.global_position)
			else:
				SceneRouter.goto_region(s.region, StringName(Shrine.KEY + shrine_uid))
			return true
	return false

## Dibuja una vez, detrás de la pantalla de carga, lo que aparece peleando: si no, el primer golpe o
## hechizo congela el juego mientras la placa compila.
func _warm_up(boss: StringName = &"") -> void:
	if DisplayServer.get_name() == "headless" or player == null or not warm:
		return
	var holder := Node3D.new()
	player.head.add_child(holder)
	holder.position = Vector3(0, 0, -6)
	SpellVfx.warmup(holder)
	var seen := {}
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		if n is Enemy: # el grupo también tiene braseros y placas de jefe
			seen[(n as Enemy).def.id] = true
	for id: StringName in [&"acechador", &"esbirro_oseo", &"guardian", &"hechicero", &"invocador", &"espectro", boss]:
		seen[EnemySpawner.regional_id(GameSession.world.region, id)] = true
	if GameSession.world.region == &"ciudad":
		seen[&"saboteador_faro"] = true
	for id: StringName in seen:
		for m in EnemyFactory.preview(id):
			m.scale = Vector3.ONE * 0.2
			holder.add_child(m)
	# Con 4 cuadros quedaba a la vista la bruma violeta de los hechizos precalentados.
	for i in 12:
		await get_tree().process_frame
	holder.queue_free()

func spawn_player(at: Transform3D) -> void:
	if not ResourceLoader.exists(PLAYER):
		return
	player = (load(PLAYER) as PackedScene).instantiate() as Player
	# Una partida guardada cayendo al vacío vuelve a la superficie.
	at.origin.y = maxf(at.origin.y, ground_y(at.origin) + 0.05)
	player.transform = at
	actors.add_child(player)
	player.respawn_point = at

func _ensure_atmosphere() -> void:
	var host: Node = continent if continent else level_root
	if host.find_children("*", "Atmosphere", true, false).is_empty() and ResourceLoader.exists(ATMOSPHERE):
		host.add_child((load(ATMOSPHERE) as PackedScene).instantiate())

func _update_ambience() -> void:
	var def := region_def()
	if def == null or GameSession.world.expedition.get(&"active", false):
		return
	AudioService.music(def.music)
	AudioService.ambience(def.ambience_night if Lantern.is_night(GameSession.world.hour) else def.ambience_day)
	AudioService.set_reverb(def.reverb)

func _on_enemy_killed(info: Dictionary) -> void:
	if int(GameSession.flag(&"encargo", -1)) == 6 and String(info.get("id","")).begins_with("espectro"):
		var kills := int(GameSession.flag(&"bajas_eco",0)) + 1
		GameSession.set_flag(&"bajas_eco", kills)
		EventBus.toast.emit("Espectros eliminados %d/20" % kills, &"bien")
		if kills >= 20:
			GameSession.set_flag(&"encargo", -1)
			GameSession.set_flag(&"encargo_dia_6", GameSession.world.day)
			GameSession.add_resource(&"oro", 200)
	var reward := &""
	var chance := 0.08
	match String(info.get("id", "")):
		"devorador_estrellas":
			reward = &"grifo"
			chance = 0.16
		"coloso_lunar":
			reward = &"buey"
			chance = 0.20
		_:
			if info.get("elite", false) and not Expedition.active():
				reward = {&"marjal": &"pantera", &"cordillera": &"buey"}.get(GameSession.world.region, &"")
	if reward != &"" and not Mounts.owned(reward) and rng.randf() < chance:
		GameSession.set_flag(Mounts.flag(reward), true)
		EventBus.toast.emit("Nueva montura · " + String(Mounts.DEFS[reward].kind), &"bien")
	var shared: bool = info.has("loot") # de visita: lo que sorteó el anfitrión
	var loot: Dictionary = info.loot if shared else LootService.drop(info, rng, GameSession.world.region, GameSession.character.pity,
		GameSession.stats.get_stat(&"hallazgo_magico"), GameSession.stats.get_stat(&"oro_pct"))
	if not shared:
		if Expedition.active():
			for id: StringName in loot.resources:
				loot.resources[id] = roundi(loot.resources[id] * Expedition.reward_mult())
		Coop.trip.share_kill(info, loot)
	spill(drops, info.get("pos", Vector3.ZERO) + Vector3(0, 0.6, 0), loot)

## Convierte {items, resources} en LootDrop. pos es local a parent; si hay World van a `drops`.
static func spill(parent: Node, pos: Vector3, loot: Dictionary) -> Array[LootDrop]:
	var into := parent
	if is_instance_valid(current) and current.is_inside_tree() and parent != current.drops:
		if parent is Node3D and (parent as Node3D).is_inside_tree():
			pos = current.drops.to_local((parent as Node3D).to_global(pos))
		into = current.drops
	var out: Array[LootDrop] = []
	for it: ItemInstance in loot.get("items", []):
		out.append(LootDrop.spawn(into, pos, LootDrop.of_item(it)))
	var res: Dictionary = loot.get("resources", {})
	for id: StringName in res:
		if int(res[id]) > 0:
			out.append(LootDrop.spawn(into, pos, LootDrop.of_resource(id, int(res[id]))))
	return out



func _get_map_baker() -> Node:

	if not OS.has_feature("editor") or Coop.net.local_id > 0:
		return null

	if not is_instance_valid(continent):
		return null

	if not is_instance_valid(_map_baker):

		var script := load(MAP_BAKER_PATH) as Script

		if script == null:
			push_error("No se pudo cargar Map Baker.")
			return null

		_map_baker = script.new()

		add_child(_map_baker)

		_map_baker.setup(continent)

	return _map_baker


func _start_map_baker(full: bool) -> void:

	var baker := _get_map_baker()

	if baker == null:
		return

	if baker.baking:
		return

	if full:

		await baker.bake_all(true)

	else:

		# Ciudad de las Agujas.
		await baker.bake_test(8, 8)


func _start_map_baker_area(area: Rect2) -> Error:
	var baker := _get_map_baker()

	if baker == null:
		return ERR_UNAVAILABLE

	if baker.baking:
		return ERR_BUSY

	var result: Error = await baker.bake_area(area)
	return result


func _start_map_baker_full_refresh() -> void:
	var baker := _get_map_baker()

	if baker == null:
		return

	if baker.baking:
		return

	await baker.bake_all(false)


func _input(event: InputEvent) -> void:
	if not _map_hotkeys or Coop.net.local_id > 0:
		return

	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if not event.ctrl_pressed:
		return

	if not event.shift_pressed:
		return

	match event.keycode:

		KEY_F, KEY_F9:

			get_viewport().set_input_as_handled()

			_start_map_baker.call_deferred(false)

		KEY_G, KEY_F10:

			get_viewport().set_input_as_handled()

			_start_map_baker.call_deferred(true)
