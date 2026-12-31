class_name EnemySpawner
extends Node3D
## Grupo de enemigos de una zona. Persiste muertes en WorldState.killed_unique[uid] = día.

signal cleared

## El grupo existe solo cerca del jugador: el valle puede tener muchos sin que cada uno cueste siempre.
const NEAR := 90.0
const CLOSE := 50.0
const CROWD := 55 ## con tantos a la vez, los grupos de lejos esperan
const FAR := 120.0

## Región canónica -> sufijo de variante.
const SUFFIX := {&"marjal": "pantano", &"cordillera": "hielo", &"abismo": "vacio"}

@export var spawner_id: StringName
@export var enemy_ids: Array[StringName] = []
@export var count: int = 3
@export var level_min: int = 1
@export var level_max: int = 3
## Región (marjal, cordillera, abismo) o sufijo directo (pantano, hielo, vacio): usa la variante si existe.
@export var region_tag: StringName
@export_range(0.0, 1.0) var elite_chance: float = 0.06
## rest = vuelve al descansar en un santuario; day = al cambiar de día; never = único.
@export_enum("rest", "day", "never") var respawn: String = "rest"
@export var radius: float = 6.0
## Solo mientras esta misión está activa (vacío = siempre).
@export var only_quest: StringName
## El grupo se va para siempre cuando este flag está puesto (vacío = nunca).
@export var until_flag: StringName

var alive: Array[Enemy] = []
var _quest_step := ""
var _wait := 0.0

func _wild() -> bool:
	if only_quest != &"" or until_flag != &"" or respawn == "never":
		return false
	for prefix: String in ["valle/bosque_", "valle/confin_", "ciudad/afueras_", "ciudad/lejos_"]:
		if String(spawner_id).begins_with(prefix):
			return true
	return String(spawner_id).contains("/suelta_") # las patrullas del mundo abierto

# Conservar los puestos originales para persistencia y para reponer los objetivos de misión.
const CITY := {
	&"acechador": &"alabardero_laton", &"acechador_vacio": &"alabardero_laton",
	&"bandolero": &"esbirro_oseo_laton", &"bandolera": &"saboteador_faro",
	&"bruto_camino": &"guardian_laton", &"esbirro_oseo": &"esbirro_oseo_laton",
	&"guardian": &"guardian_laton", &"guardian_musgo": &"guardian_laton", &"guardian_vacio": &"guardian_laton",
	&"hechicero": &"bobinador", &"hechicero_vacio": &"bobinador", &"invocador": &"invocador_laton",
	&"espectro": &"espectro_laton", &"espectro_vacio": &"espectro_laton",
	&"fiera_monte": &"saboteador_faro", &"toro_ceniza": &"alabardero_laton"
}

static func regional_id(region: StringName, id: StringName) -> StringName:
	if region == &"ciudad":
		return CITY.get(id, id)
	if SUFFIX.has(region):
		var variant := StringName("%s_%s" % [id, SUFFIX[region]])
		if Database.get_def(&"enemy", variant) != null:
			return variant
	return id

func _ready() -> void:
	# El radar, los contratos y las reposiciones leen la misma lista que el generador.
	if String(spawner_id).begins_with("ciudad/"):
		enemy_ids = enemy_ids.duplicate()
		for i in enemy_ids.size():
			enemy_ids[i] = regional_id(&"ciudad",enemy_ids[i])
	if _wild() and count < 5 and hash(spawner_id) % 4 == 0:
		count += 1
	if spawner_id == &"":
		spawner_id = StringName("%s@%d,%d" % [name, roundi(position.x), roundi(position.z)])
	EventBus.shrine_activated.connect(_on_rest)
	EventBus.player_respawned.connect(func() -> void: _on_rest(&""))
	add_to_group(&"spawners")
	if only_quest != &"" and count == 1: # el que tiene nombre muere una sola vez, aunque descanses antes de cobrar
		respawn = "never"
	_wait = randf_range(0.05, 0.5) # no todos en el mismo cuadro
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated]:
		s.connect(func(_id: StringName) -> void: _ensure_quest_targets())
	EventBus.quest_completed.connect(func(_id: StringName) -> void: _quest_step = "") # un contrato repetido vuelve a poblar
	_ensure_quest_targets.call_deferred()

## Un paso "matar" nunca queda sin blancos: si no alcanzan los vivos, el grupo vuelve.
func _ensure_quest_targets() -> void:
	for q: StringName in QuestService.active_quests():
		if q in [&"contrato_vigilia", &"contrato_hierro"]:
			continue # la caza libre respeta las reapariciones normales
		var step := QuestService.current_step(q)
		if step == null or (q == &"v22_costillar" and only_quest != q) or not step.type in [&"kill", &"boss"] or not step.target in enemy_ids:
			continue
		var key := "%s/%s" % [q, step.id]
		if key == _quest_step:
			return
		_quest_step = key
		if range(count).filter(func(i: int) -> bool: return not is_dead_slot(i) and _pick(i, _slot_rng(i)) == step.target).size() < step.count - QuestService.progress(q):
			for i in count:
				GameSession.world.killed_unique.erase(enemy_uid(i))
		return

func enemy_uid(i: int) -> StringName:
	return StringName("%s/%d" % [spawner_id, i])

func _slot_rng(i: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([spawner_id, GameSession.world.day, i])
	return rng

## El primero de la lista siempre está: un grupo mixto no puede salir todo de lo mismo.
func _pick(i: int, rng: RandomNumberGenerator) -> StringName:
	return enemy_ids[i] if i < enemy_ids.size() else enemy_ids[rng.randi() % enemy_ids.size()]

func is_dead_slot(i: int) -> bool:
	var killed: Dictionary = GameSession.world.killed_unique
	var key := enemy_uid(i)
	if not killed.has(key):
		return false
	return respawn == "never" or GameSession.world.day <= int(killed[key])

func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.4
	var p := GameSession.player
	if not is_instance_valid(p):
		return
	alive = alive.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not (e as Enemy).is_dead())
	var night := Lantern.is_night(GameSession.world.hour)
	if not night:
		for foe in alive:
			if foe.def.id == &"espectro_nocturno" and foe.state in [&"patrulla",&"aparicion"]:
				foe.queue_free()
	var far: float = Coop.nearest(global_position, global_position.distance_to(p.global_position))
	if far < NEAR and wanted() and (far < CLOSE or get_tree().get_node_count_in_group(&"enemies") < CROWD):
		# De a uno por vuelta: armar varios juntos se nota como un tirón.
		var lunar := night and not String(spawner_id).begins_with("ciudad/") and count > 0 and _wild() and hash(spawner_id)%5 == 2 and get_tree().get_node_count_in_group(&"enemies") < CROWD
		for i in (count+int(lunar)):
			if _spawn_one(i, true):
				_wait = 0.03
				return
	elif far > FAR or far > NEAR and get_tree().get_node_count_in_group(&"enemies") >= CROWD: # si no entran más, los de atrás dejan el lugar
		for e: Enemy in alive:
			if Coop.nearest(e.global_position, e.global_position.distance_to(p.global_position)) > NEAR:
				e.queue_free()

## Hoy, a esta hora y con estas misiones, ¿tiene que haber grupo?
func wanted() -> bool:
	if (only_quest == &"v22_costillar" and &"guardian_musgo" in enemy_ids) or only_quest == &"a22_faro":
		var step := QuestService.current_step(only_quest)
		if step == null or step.type != &"kill" or step.target not in enemy_ids:
			return false
	if until_flag != &"" and GameSession.flag(until_flag, false):
		return false
	return only_quest == &"" or QuestService.state(only_quest) == &"activa"

func spawn_group() -> void:
	if is_inside_tree() and wanted():
		for i in count:
			_spawn_one(i)

## Crea el enemigo del puesto `i` si falta. Lo que toca en cada puesto sale siempre igual en el día.
func _spawn_one(i: int, wait := false) -> bool:
	var uid := enemy_uid(i)
	if enemy_ids.is_empty() or is_dead_slot(i) or alive.any(func(e: Variant) -> bool: return is_instance_valid(e) and (e as Enemy).uid == uid and not (e as Enemy).is_queued_for_deletion()):
		return false
	var rng := _slot_rng(i)
	var id := _pick(i, rng)
	var level := EnemyFactory.level_for(rng.randi_range(level_min, maxi(level_min, level_max)), rng.randi_range(-1, 1))
	var elite := rng.randf() < elite_chance
	var variant := StringName("%s_%s" % [id, SUFFIX.get(region_tag, region_tag)])
	if region_tag != &"" and Database.get_def(&"enemy", variant):
		id = variant
	var wild := _wild()
	if i == count:
		if not wild or not Lantern.is_night(GameSession.world.hour):
			return false
		id = &"espectro_nocturno"
	var zone := StringName(String(spawner_id).get_slice("/", 0))
	id = regional_id(zone, id)
	if wait and not EnemyFactory.ready_for(id):
		return false
	var solo := wild and (i >= 2 or hash(spawner_id) % 5 != 0)
	var angle := TAU * i / count + rng.randf()
	var distance := rng.randf_range(radius * 0.3, radius)
	if solo and i > 0:
		distance = rng.randf_range(18.0, 25.0)
	var pos := _free_place(angle, distance, solo)
	var e := EnemyFactory.spawn(id, level, pos, {"parent": get_parent(), "group": uid if solo else spawner_id, "uid": uid, "elite": elite})
	if e == null:
		return false
	e.solitary = solo
	if not solo and count >= 2 and only_quest == &"" and respawn != "never" and e.def.archetype in [&"humano", &"hechicero"]:
		e.set_meta(&"camp", global_position)
		e.set_meta(&"watch", i % 2)
	alive.append(e)
	e.combatant.died.connect(_on_enemy_died.bind(uid, e))
	return true

## Con piso y sin nada encima (roca, tronco, casa). Si todo está tapado, el centro del grupo.
func _free_place(angle: float, dist: float, solo := false) -> Vector3:
	var region := Region.of(self) if solo else null
	var others: Array[Node] = []
	if solo:
		others = get_tree().get_nodes_in_group(&"enemies")
	var space := get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	ball.radius = 0.45
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = ball
	q.collision_mask = 1
	for i in (16 if solo else 8):
		if i == 8:
			dist *= 0.65
		var a := angle + i * TAU / 8.0
		var pos := EnemyFx.ground_point(get_world_3d(), global_position + Vector3(cos(a) * dist, 0, sin(a) * dist))
		if region != null:
			if not region.contains(pos.x, pos.z) or region.surface_at(pos.x, pos.z) == &"agua":
				continue
			if region.normal_at(pos.x, pos.z).y < 0.8 or absf(region.height_at(pos.x, pos.z) - pos.y) > 1.2:
				continue
		if solo and others.any(func(other: Node3D) -> bool: return other.global_position.distance_squared_to(pos) < (144.0 if i < 8 else 64.0)):
			continue
		q.transform.origin = pos + Vector3.UP * 1.1
		if space.intersect_shape(q, 1).is_empty():
			return pos
	return EnemyFx.ground_point(get_world_3d(), global_position)

func _on_enemy_died(_hit: HitInfo, uid: StringName, e: Enemy) -> void:
	GameSession.world.killed_unique[uid] = GameSession.world.day
	alive.erase(e)
	if alive.is_empty():
		cleared.emit()

func _on_rest(_shrine: StringName) -> void:
	if respawn != "rest":
		return
	for i in count:
		GameSession.world.killed_unique.erase(enemy_uid(i))
	# Los vivos vuelven a su puesto con la vida llena.
	for e: Variant in alive:
		if is_instance_valid(e) and not (e as Enemy).is_dead():
			(e as Enemy).queue_free()
	alive.clear()
