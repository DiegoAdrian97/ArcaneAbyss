class_name World
extends Node3D
## Escena de juego: carga región o mazmorra, ubica al jugador, sigue el combate y suelta botín.

const PLAYER := "res://scenes/player/player.tscn"
const ATMOSPHERE := "res://scenes/gfx/atmosphere.tscn"
const DUNGEON := "res://src/dungeon/dungeon_builder.gd"
const AGGRO_RANGE := 35.0

static var current: World

@onready var actors: Node3D = $actors
@onready var effects: Node3D = $effects
@onready var drops: Node3D = $drops
## Región o mazmorra cargada.
var level_root: Node3D
var player: Player
var build_mode: BuildMode
var _aggro_timer := 0.0
var rng := RandomNumberGenerator.new()

func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null

func _ready() -> void:
	rng.randomize()
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.hour_changed.connect(func(_h: float) -> void: _update_ambience())
	build_mode = BuildMode.new()
	build_mode.name = "BuildMode"
	add_child(build_mode)

func _physics_process(delta: float) -> void:
	_aggro_timer -= delta
	if _aggro_timer <= 0.0:
		_aggro_timer = 0.5
		if is_instance_valid(player) and enemy_engaged():
			GameSession.set_in_combat(true)

## Hay algún enemigo persiguiendo o atacando cerca (para música y guardado).
func enemy_engaged() -> bool:
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		var e := n as Enemy
		if e and not e.is_dead() and e.state in [&"persecucion", &"ataque", &"recuperacion"] \
				and e.global_position.distance_to(player.global_position) < AGGRO_RANGE:
			return true
	return false

func clear() -> void:
	for container: Node in [actors, effects, drops]:
		for c in container.get_children():
			container.remove_child(c)
			c.queue_free()
	if level_root:
		remove_child(level_root)
		level_root.queue_free()
		level_root = null
	player = null

func region_def() -> RegionDefinition:
	return Database.get_def(&"region", GameSession.world.region) as RegionDefinition

func load_region(id: StringName, entry: StringName = &"inicio") -> void:
	clear()
	GameSession.world.region = id
	var def := region_def()
	if def and ResourceLoader.exists(def.scene_path):
		level_root = (load(def.scene_path) as PackedScene).instantiate() as Node3D
	else:
		var stub := StubRegion.new()
		stub.region_id = id
		level_root = stub
	add_child(level_root)
	_ensure_atmosphere()
	var at: Transform3D
	if entry == &"guardado":
		at = Transform3D(Basis(Vector3.UP, GameSession.world.yaw), GameSession.world.position)
	elif String(entry).begins_with(Shrine.KEY):
		var d: Dictionary = GameSession.flag(entry, {})
		at = Transform3D(Basis.IDENTITY, JsonUtil.vec3(d.get("pos")) + Vector3(0, 0.1, 1.5))
	else:
		at = level_root.call(&"entry", entry)
	spawn_player(at)
	LootDrop.restore(drops)
	_update_ambience()
	await _warm_up()

func load_dungeon(params: Dictionary) -> void:
	clear()
	if ResourceLoader.exists(DUNGEON):
		level_root = (load(DUNGEON) as GDScript).new() as Node3D
		add_child(level_root)
		await level_root.call(&"build", params)
	else:
		level_root = StubRegion.new()
		add_child(level_root)
	_ensure_atmosphere()
	spawn_player(level_root.call(&"entry", &"inicio"))
	var stratum := Database.get_def(&"stratum", StringName(params.get(&"stratum_id", &""))) as StratumDefinition
	AudioService.music(stratum.music if stratum else &"cripta")
	AudioService.ambience(stratum.ambience if stratum else [&"cripta"])
	AudioService.set_reverb(&"cripta")
	LootDrop.restore(drops)
	await _warm_up(stratum.boss if stratum else &"custodio")

## Viaje rápido a un santuario activo.
func travel(shrine_uid: StringName) -> bool:
	if GameSession.in_combat:
		return false
	for s in Shrine.travel_list():
		if s.id == shrine_uid:
			SaveService.autosave()
			UiManager.close()
			if s.region == GameSession.world.region and is_instance_valid(player):
				player.global_position = s.pos + Vector3(0, 0.1, 1.5)
				player.velocity = Vector3.ZERO
				player.reset_physics_interpolation()
			else:
				SceneRouter.goto_region(s.region, StringName(Shrine.KEY + shrine_uid))
			return true
	return false

## Dibuja una vez, detrás de la pantalla de carga, lo que aparece peleando: si no, el primer golpe o
## hechizo congela el juego mientras la placa compila.
func _warm_up(boss: StringName = &"") -> void:
	if DisplayServer.get_name() == "headless" or player == null:
		return
	var holder := Node3D.new()
	player.head.add_child(holder)
	holder.position = Vector3(0, 0, -6)
	SpellVfx.warmup(holder)
	var seen := {}
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		seen[(n as Enemy).def.id] = true
	for id: StringName in [&"acechador", &"esbirro_oseo", &"guardian", &"hechicero", &"invocador", &"espectro", boss]:
		seen[id] = true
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
	player.transform = at
	actors.add_child(player)
	player.respawn_point = at

func _ensure_atmosphere() -> void:
	if level_root.find_children("*", "Atmosphere", true, false).is_empty() and ResourceLoader.exists(ATMOSPHERE):
		level_root.add_child((load(ATMOSPHERE) as PackedScene).instantiate())

func _update_ambience() -> void:
	var def := region_def()
	if def == null or GameSession.world.expedition.get(&"active", false):
		return
	AudioService.music(def.music)
	AudioService.ambience(def.ambience_night if Lantern.is_night(GameSession.world.hour) else def.ambience_day)
	AudioService.set_reverb(def.reverb)

func _on_enemy_killed(info: Dictionary) -> void:
	var loot := LootService.drop(info, rng, GameSession.world.region, GameSession.character.pity,
		GameSession.stats.get_stat(&"hallazgo_magico"), GameSession.stats.get_stat(&"oro_pct"))
	if Expedition.active():
		for id: StringName in loot.resources:
			loot.resources[id] = roundi(loot.resources[id] * Expedition.reward_mult())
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
