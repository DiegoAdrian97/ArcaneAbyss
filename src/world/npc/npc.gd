class_name Npc
extends CharacterBody3D
## Personaje: rutina por hora, mira al jugador, saluda, marca misiones, habla y comercia.

const MODEL := "res://assets/models/chars/%s.tscn"
const WALK := 1.6
const LOOK_RANGE := 5.0
const ARRIVE := 0.7 ## Más cerca que esto no hace falta ponerse a caminar.
const STOP := 0.3
const ELBOW := 1.1 ## Distancia a la que un vecino se corre de otro.
const STUCK_AFTER := 1.2 ## Segundos sin avanzar para buscar otra vuelta.
const BARK_RANGE := 4.0
const BARK_COOLDOWN := 45.0
const FEAR_RANGE := 18.0
const ASLEEP := 95.0 ## Más lejos que esto nadie lo ve: ni camina ni se anima.
const SEAT_REACH := 1.6 ## Desde acá se acomoda en su silla.
const DEFAULT_GREETINGS := {
	1: ["¿Otra vez vos? Comé algo, estás pálido.", "Cuidado por ahí, que no sos de fierro."],
	10: ["Buenas. Se habla bien de vos.", "Me alegra verte entero."],
	25: ["Dicen cosas increíbles de vos. ¿Son ciertas?", "Es un honor, en serio."],
	50: ["No… no quiero problemas.", "Perdón, ya me corro."],
	75: ["Por favor, pasá. No te detengo.", "Que las runas nos cuiden… sos vos."],
}
## Servicios que no son un taller: qué pantalla abre cada uno.
const DESKS := {&"banco": &"baul", &"monturas": &"monturas", &"barberia": &"aspecto"}
const WEATHER_LINES := {&"lluvia": "Con esta lluvia no se seca nada.", &"tormenta": "¡Metete adentro, que caen rayos!",
	&"ceniza": "Otra vez ceniza. Cubrite la boca.", &"niebla": "No se ve ni la torre con esta niebla.", &"nieve": "Frío como para quedarse junto al fuego."}

@export var npc_id: StringName

var def: NpcDefinition
var model: Node3D
var anim: AnimationPlayer
var face: Rostro ## null: el modelo trae su cabeza
var talk_area: TalkArea
var routine_anim: StringName = &"idle"
var goal := Vector3.ZERO
var walking := false
## &"" | &"ofrece" | &"entrega": lo dibuja el HUD (marcadores, radar, brújula).
var marker_kind: StringName = &""
var _nav: NavigationAgent3D
var _home := Transform3D.IDENTITY
var _bark_cd := 0.0
var _talk_left := 0.0
var _greeting_left := 0.0
var _attentive := false
var _danger_until := 0
var _danger_count := -1
var _danger := false
var _post := Vector3.ZERO ## Centro del paseo cuando la rutina es caminar.
var _pause := 0.0
var _retry_left := 0.0
var _pace := 0.0
var _still := 0.0 ## Segundos caminando sin avanzar.
var _mark := Vector3.ZERO ## Dónde estaba hace un segundo: temblar en el lugar tampoco es avanzar.
var _mark_left := 1.0
var _tries := 0
var _detour := Vector3.ZERO
var _detour_left := 0.0
var _seats: Dictionary = {} ## punto -> NpcSeat
var _seat: NpcSeat ## La silla que le toca a esta hora.
var _seated := false
var _tool: NpcTool ## la herramienta de su oficio: solo mientras trabaja
var _facing := NAN ## hacia dónde mira en su puesto (la marca lo dice)
var _late := false ## Cambió la hora en medio de una charla: la rutina nueva espera.
var _demo_left := 0.0 ## Mostrando una técnica: ni reposo ni mirar al jugador.
var _said: Dictionary = {} ## frase -> milisegundos en que la dijo
const REPEAT_MS := 60000

class TalkArea:
	extends Interactable
	func _use(player: Node) -> bool:
		return (get_parent() as Npc).talk(player)

func _ready() -> void:
	# Entre vecinos no se chocan: se esquivan al caminar (_elbow) y cada uno tiene su lugar (_place_at).
	for other: Node in get_tree().get_nodes_in_group(&"npcs"):
		add_collision_exception_with(other)
		(other as Npc).add_collision_exception_with(self)
	add_to_group(&"npcs")
	def = Database.get_def(&"npc", npc_id) as NpcDefinition
	if def == null:
		def = NpcDefinition.new()
		def.id = npc_id
		def.display_name = String(npc_id).capitalize()
	_home = global_transform
	goal = global_position
	collision_layer = 1
	collision_mask = 1
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.75
	var cs := CollisionShape3D.new()
	cs.shape = cap
	cs.position.y = 0.875
	cs.name = "Cuerpo"
	add_child(cs)
	_build_model()
	_nav = NavigationAgent3D.new()
	_nav.path_desired_distance = 0.6
	_nav.target_desired_distance = 0.6
	add_child(_nav)
	talk_area = TalkArea.new()
	talk_area.uid = StringName("npc/" + npc_id)
	talk_area.quest_id = npc_id
	talk_area.prompt = "Hablar con " + def.display_name
	talk_area.use_size = Vector3(1.1, 2.0, 1.1)
	add_child(talk_area)
	EventBus.hour_changed.connect(func(h: float) -> void: apply_routine(h))
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated, EventBus.quest_completed]:
		s.connect(func(_id: StringName) -> void: update_marker())
	EventBus.level_up.connect(func(_level: int) -> void: update_marker()) # hay encargos que se abren por nivel
	if npc_id == &"ysra":
		EventBus.quest_started.connect(func(id: StringName) -> void:
			if id == &"m1_despertar":
				apply_routine(GameSession.world.hour, true))
		EventBus.quest_updated.connect(func(id: StringName) -> void:
			if id == &"m1_despertar":
				apply_routine(GameSession.world.hour))
	for e: Dictionary in def.routine:
		var point := StringName(e.get("point", ""))
		if e.get("anim", "") == "sit" and not _seats.has(point):
			_seats[point] = NpcSeat.take(spot(point))
	for seat: Node in get_tree().get_nodes_in_group(&"asientos"):
		(seat as NpcSeat).ignore(self)
	apply_routine(GameSession.world.hour, true)
	update_marker()

static func model_path(id: StringName) -> String:
	var d := Database.get_def(&"npc", id) as NpcDefinition
	for path: String in [d.scene_path if d else "", MODEL % id]:
		if path != "" and ResourceLoader.exists(path):
			return path
	return ""

func _build_model() -> void:
	var path := model_path(npc_id)
	if path != "":
		model = (load(path) as PackedScene).instantiate() as Node3D
		face = Rostro.dress_npc(model, StringName(path.get_file().get_basename()), def.aspecto)
	else:
		model = Node3D.new()
		var tint := Color.from_hsv(float(absi(hash(npc_id)) % 100) / 100.0, 0.45, 0.45)
		model.add_child(Props.box(Vector3(0.5, 1.4, 0.32), tint, Vector3(0, 0.7, 0)))
		model.add_child(Props.box(Vector3(0.32, 0.32, 0.32), Color(0.75, 0.58, 0.46), Vector3(0, 1.6, 0)))
		model.add_child(Props.box(Vector3(0.08, 0.05, 0.05), Color(0.1, 0.08, 0.08), Vector3(0, 1.62, -0.17)))
	add_child(model)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	anim = players[0] as AnimationPlayer if not players.is_empty() else null

# Conservar el apoyo de pies y la respiración del reposo. Del clip de charla
# sólo tomamos el gesto superior y lo soltamos entre frases.
static func prepare_speech(player_anim: AnimationPlayer) -> void:
	if not player_anim or not player_anim.has_animation(&"talk") or not player_anim.has_animation(&"idle") or player_anim.has_animation(&"conversar"):
		return
	var speech := player_anim.get_animation(&"talk")
	var library := player_anim.get_animation_library(&"")
	var kind := library.resource_path.get_file().trim_suffix("_anims.res")
	var relaxed := player_anim.get_animation(&"idle")
	if kind in ["aldeana", "tabernera_lio", "erudito"] and player_anim.has_animation(&"idle_b"):
		relaxed = player_anim.get_animation(&"idle_b")
		library.add_animation(&"escuchar", relaxed)
	elif kind == "maga_circulo":
		# Los dos reposos de la maga incluyen una reverencia. Tomar solamente
		# las rotaciones del torso erguido del mismo esqueleto, sin cambiar la altura.
		relaxed = relaxed.duplicate() as Animation
		var upright := (load("res://assets/models/chars/tabernera_lio_anims.res") as AnimationLibrary).get_animation(&"idle_b")
		for i in relaxed.get_track_count():
			var path := relaxed.track_get_path(i)
			if relaxed.track_get_type(i) != Animation.TYPE_ROTATION_3D or String(path.get_concatenated_subnames()) not in ["hips", "spine", "chest", "head"]:
				continue
			var track := upright.find_track(path, Animation.TYPE_ROTATION_3D)
			if track >= 0:
				for key in relaxed.track_get_key_count(i):
					var fraction := relaxed.track_get_key_time(i, key) / relaxed.length
					relaxed.track_set_key_value(i, key, upright.rotation_track_interpolate(track, fraction * upright.length))
		library.add_animation(&"escuchar", relaxed)
	var clip := relaxed.duplicate() as Animation
	for i in clip.get_track_count():
		if clip.track_get_type(i) != Animation.TYPE_ROTATION_3D:
			continue
		var path := clip.track_get_path(i)
		var bone := String(path.get_concatenated_subnames()).replace("_", ".")
		var source := speech.find_track(path, Animation.TYPE_ROTATION_3D)
		if source < 0 or not (bone == "head" or "arm." in bone or "hand." in bone or "wrist." in bone):
			continue
		for k in range(clip.track_get_key_count(i) - 1, -1, -1):
			clip.track_remove_key(i, k)
		for frame in 49:
			var t := frame / 48.0
			var neutral := relaxed.rotation_track_interpolate(i, t * relaxed.length)
			var pose := speech.rotation_track_interpolate(source, t * speech.length)
			var beat := sin(PI * t) * sin(PI * t)
			var weight := 0.56 if bone == "head" else (0.38 if bone.ends_with(".l") else 0.78)
			clip.rotation_track_insert_key(i, t * clip.length, neutral.slerp(pose, beat * weight))
	player_anim.get_animation_library(&"").add_animation(&"conversar", clip)

func _work_cycle() -> StringName:
	var job := Oficio.of(npc_id)
	return Oficio.clip(anim, model, job) if job != &"" else &"work"

var _hit_at := 0.0 ## posición anterior del ciclo, para sonar justo en el golpe

## El golpe del oficio se oye (y solo de cerca).
func _work_sound(dist: float) -> void:
	var job := Oficio.of(npc_id)
	if job == &"" or dist > 18.0 or anim == null or anim.current_animation != StringName("oficio_" + job):
		return
	var move: Dictionary = Oficio.MOVES[job]
	var now := anim.current_animation_position
	var hit := float(move.hit) * float(move.len)
	if hit >= 0.0 and _hit_at < hit and now >= hit:
		AudioService.play(move.sound, global_position + Vector3.UP, 0.12, -6.0)
	_hit_at = now

func play(name_: StringName) -> void:
	# el guardia hace su ronda de ojos aun sin rutina de trabajo
	var working := name_ == &"work" or (name_ == &"idle" and routine_anim != &"sit" and Oficio.of(npc_id) == &"guardia")
	if working and anim:
		name_ = _work_cycle()
	if name_ in [&"talk", &"idle"] and anim:
		prepare_speech(anim)
		var social := &"conversar" if name_ == &"talk" else &"escuchar"
		if anim.has_animation(social):
			name_ = social
	if anim and anim.has_animation(name_) and anim.current_animation != name_:
		anim.speed_scale = 1.0
		ClipMatch.play(anim, name_, 0.38 if name_ in [&"talk", &"escuchar", &"conversar", &"idle", &"work"] else 0.22)
		if working and _tool == null:
			_tool = NpcTool.give(model, StringName(model_path(npc_id).get_file().get_basename()), Oficio.of(npc_id))
		if _tool:
			_tool.visible = working

## Última entrada con hora <= hour (o la última del día anterior).
static func routine_entry(routine: Array, hour: float) -> Dictionary:
	var best := {}
	var latest := {}
	for e: Dictionary in routine:
		var h := float(e.get("hour", 0))
		if latest.is_empty() or h > float(latest.get("hour", 0)):
			latest = e
		if h <= hour and (best.is_empty() or h > float(best.get("hour", 0))):
			best = e
	return latest if best.is_empty() else best

## Los puntos son Marker3D (u otro Node3D) del grupo "spots" con ese nombre.
func spot(point: StringName) -> Node3D:
	for n: Node in get_tree().get_nodes_in_group(&"spots"):
		if n.name == point and Region.of(n) == Region.of(self): # dos ciudades pueden tener una "plaza" cada una
			return n as Node3D
	return null

func apply_routine(hour: float, teleport: bool = false) -> void:
	if has_meta("coop_remote"):
		return
	_late = _talk_left > 0.0 and _in_talk()
	if _late:
		return
	var e := routine_entry(def.routine, hour)
	routine_anim = StringName(e.get("anim", "idle"))
	var point := _story_point(StringName(e.get("point", "")))
	var at := spot(point)
	if at and npc_id == &"ysra" and point == &"casa_ysra_cama":
		var b := PoiRescoldo.ysra_point(PoiRescoldo.BEDSIDE.x, PoiRescoldo.BEDSIDE.y)
		at.global_position = Vector3(b.x, at.global_position.y, b.y) # el punto horneado queda pegado a la cama
	var seat := _seats.get(point) as NpcSeat if routine_anim == &"sit" else null
	if _seated and seat != _seat:
		_stand()
	_seat = seat
	if routine_anim == &"sit" and _seat == null:
		routine_anim = &"idle"
	_facing = at.global_rotation.y if at else NAN
	var new_goal := _seat.stand() if _seat else (at.global_position if at else _home.origin)
	# shortcut: la navmesh no entra a lo de Ysra (puerta angosta); entra y sale sin caminar.
	if _indoors(goal) or _indoors(new_goal):
		teleport = teleport or new_goal.distance_to(global_position) > 0.7
	goal = new_goal if _seat else _place_at(new_goal)
	_post = goal
	_still = 0.0
	_tries = 0
	_detour_left = 0.0
	_retry_left = 0.0
	if teleport:
		global_position = goal
		walking = false
		if not is_nan(_facing) and model:
			model.rotation.y = _facing - global_rotation.y
	else:
		walking = global_position.distance_to(goal) > ARRIVE
		if walking:
			_start_walk()
	update_marker()

## Varios vecinos comparten punto (la taberna, los puestos): el que llega después se para al lado.
func _place_at(at: Vector3) -> Vector3:
	var taken: Array[Vector3] = []
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		if n != self and (n as Npc).goal.distance_to(at) < 3.0:
			taken.append((n as Npc).goal)
	for i in 17:
		var p := at if i == 0 else _on_mesh(at + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0 + 0.4) * (1.4 if i < 9 else 2.4))
		if taken.all(func(t: Vector3) -> bool: return t.distance_to(p) >= 1.2) and (i == 0 or _free(at, p)):
			return p
	return at

## El punto caminable más cercano (sin navmesh, el mismo).
func _on_mesh(p: Vector3) -> Vector3:
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0: # recién cargado: todavía no hay malla que consultar
		return p
	var near := NavTiles.closest(map, p)
	return Vector3(near.x, p.y, near.z) if near.distance_to(p) < 3.0 else p

## Se puede ir de `from` a `to` en línea recta y entra parado ahí.
func _free(from: Vector3, to: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(from + Vector3.UP * 0.6, to + Vector3.UP * 0.6, 1, [get_rid()])
	if not space.intersect_ray(ray).is_empty():
		return false
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.35
	q.shape = ball
	q.transform.origin = to + Vector3.UP * 0.8
	q.exclude = [get_rid()]
	return space.intersect_shape(q, 1).is_empty()

## Durante el despertar Ysra no sigue su rutina: se queda a un costado, adentro.
func _story_point(point: StringName) -> StringName:
	var step := QuestService.current_step(&"m1_despertar") if npc_id == &"ysra" else null
	if step == null:
		return point
	return &"casa_ysra_cama" # adentro y de costado: nunca en la puerta

func _indoors(at: Vector3) -> bool:
	return [&"casa_ysra_cama", &"casa_ysra_cocina"].any(func(n: StringName) -> bool:
		var s := spot(n)
		return s != null and s.global_position.distance_to(at) < 0.5)

## normal | miedo (combate cerca) | reverencia (jugador temible)
func mood() -> StringName:
	if npc_id != &"eco_arcanista" and GameSession.in_combat and _enemy_near(): # el eco ya está muerto: no se asusta
		return &"miedo"
	return &"reverencia" if GameSession.character.level >= 75 else &"normal"

## Solo asusta lo que pelea cerca: que vengas de una pelea lejos no corta la charla.
func _enemy_near() -> bool:
	var now := Time.get_ticks_msec()
	var count := get_tree().get_node_count_in_group(&"enemies")
	if now < _danger_until and count == _danger_count:
		return _danger
	_danger_count = count
	_danger_until = now + 180 + get_instance_id() % 80
	_danger = get_tree().get_nodes_in_group(&"enemies").any(func(n: Node) -> bool:
		var e := n as Enemy
		return e != null and not e.is_dead() and e.state in [&"persecucion", &"ataque", &"recuperacion"] \
			and e.global_position.distance_to(global_position) < FEAR_RANGE)
	return _danger

static func band(level: int) -> int:
	for b: int in [75, 50, 25, 10]:
		if level >= b:
			return b
	return 1

## Saludo: decisión > clima > reputación > nivel. Estable durante el día.
func greeting() -> String:
	var c := GameSession.character
	var pick := absi(hash([npc_id, GameSession.world.day]))
	var chosen := String(c.decisions.get(&"m9_ruptura", ""))
	var relation := Factions.greeting(npc_id)
	if relation != "" and pick % 3 != 0:
		return relation
	if def.faction != &"" and chosen != "" and def.faction != &"liga_artesanos":
		return "Sé a quién le entregaste los fragmentos. " + ("Bienvenido." if chosen == String(def.faction) else "No me olvido.")
	if WEATHER_LINES.has(GameSession.world.weather) and pick % 2 == 0 and not String(npc_id).begins_with("instructor_"):
		return WEATHER_LINES[GameSession.world.weather]
	if def.faction != &"":
		var rep := int(c.reputation.get(def.faction, 0))
		if rep >= 20:
			return "Los nuestros hablan de vos como de un aliado."
		if rep <= -20:
			return "Acá no sos bienvenido."
	var target := band(c.level)
	var lines: Array = []
	for k: Variant in def.greetings:
		if int(k) == target:
			lines = def.greetings[k]
	if lines.is_empty():
		lines = DEFAULT_GREETINGS[target]
	return lines[pick % lines.size()]

## "" | "!" hay misión | "?" para entregar o hablar
func quest_marker() -> String:
	if not Coop.story.following() and String(npc_id).begins_with("instructor_") and ClassTrial.pending():
		return "!"
	for id: StringName in QuestService.active_quests():
		var s := QuestService.current_step(id)
		# Las entregas son pasos interact/choice con marker = NPC; en el tutorial, solo "hablar".
		if s and ((s.type == &"talk" and s.target == npc_id) or (s.marker == npc_id \
				and (s.type in [&"talk", &"interact", &"choice"] or s.target == &"hablar"))):
			return "?"
		if s and QuestPlaces.still_to_talk(s, npc_id):
			return "?"
		var q := Database.get_def(&"quest", id) as QuestDefinition
		if QuestService.state(id) == &"eleccion" and q and q.giver == npc_id:
			return "?"
	for q: QuestDefinition in Database.all(&"quest"):
		if q.giver == npc_id and not q.auto_start and QuestService.can_start(q.id):
			return "!"
	return ""

func update_marker() -> void:
	marker_kind = {"!": &"ofrece", "?": &"entrega"}.get(quest_marker(), &"")

func talk(player: Node) -> bool:
	if Coop.story.following():
		Coop.story.command("open_dialogue",{"npc":String(npc_id)})
		return true
	if mood() == &"miedo":
		EventBus.subtitle.emit(def.display_name, "¡Ahora no!", 2.0)
		return false
	_late = _late or walking
	walking = false
	_retry_left = 0.0
	_talk_left = 4.0
	if not _seated:
		play(&"talk")
	AudioService.play(&"ui_abrir")
	if def.dialogue != &"":
		EventBus.dialogue_requested.emit(npc_id, def.dialogue)
	else:
		EventBus.subtitle.emit(def.display_name, greeting(), 4.0)
		QuestService.notify(&"talk", npc_id)
		if def.services.any(func(s: StringName) -> bool: return DESKS.has(s)):
			for s: StringName in def.services:
				if DESKS.has(s):
					UiManager.open(DESKS[s], {"npc": npc_id})
					break
		elif def.merchant:
			UiManager.open(&"comercio", {"npc": npc_id})
		elif not def.services.is_empty():
			UiManager.open(&"artesania", {"npc": npc_id, "servicios": def.services})
	update_marker()
	return true

func _face(point: Vector3, weight: float) -> void:
	var to := point - global_position
	if Vector2(to.x, to.z).length_squared() > 0.01:
		model.rotation.y = rotate_toward(model.rotation.y, atan2(-to.x, -to.z) - global_rotation.y, weight * 0.8)

var _far_elapsed := 0.0
var _pose_left := 0.0
var _far_rest := false

func _physics_process(delta: float) -> void:
	if has_meta("coop_remote"):
		return
	if _far_rest:
		_far_elapsed += delta
		if (Engine.get_physics_frames()+get_instance_id()) % 8 != 0:
			return
		delta = _far_elapsed
		_far_elapsed = 0.0
	if anim and anim.active:
		_pose_left = Encuadre.animar(anim, Encuadre.ve(self, global_position), _pose_left, delta)
	_bark_cd = maxf(0.0, _bark_cd - delta)
	_talk_left = maxf(0.0, _talk_left - delta)
	_greeting_left = maxf(0.0, _greeting_left - delta)
	_retry_left = maxf(0.0, _retry_left - delta)
	if _demo_left > 0.0:
		_demo_left -= delta
		return
	var p := GameSession.player
	var dist := p.global_position.distance_to(global_position) if is_instance_valid(p) else INF
	_far_rest = _sleeping(dist)
	if _far_rest:
		return
	var feeling := mood()
	if model and dist < 35:
		var storm := GameSession.world.weather in [&"lluvia",&"tormenta",&"nieve",&"ventisca"] and not _seated
		var beat := float(Time.get_ticks_msec())*0.001 + float(get_instance_id()%91)
		var rest := not walking and not _seated and _talk_left <= 0 and routine_anim != &"work"
		model.rotation.x = lerpf(model.rotation.x,-0.048 if storm else 0.0,1.0-exp(-4*delta))
		model.rotation.z = lerpf(model.rotation.z,0.012*sin(beat*0.91) if rest else 0.0,1.0-exp(-5*delta))
		if face:
			face.shelter = 0.24 if storm else (0.1 if feeling == &"miedo" else 0.0)
	_talking(dist)
	_work_sound(dist)
	if not walking or feeling == &"miedo" or _talk_left > 0.0 or _retry_left > 0.0:
		_pace = 0.0
	_bark(dist, feeling)
	if _seat and feeling != &"miedo" and _flat(_seat.stand() - global_position) < SEAT_REACH and (_seated or _talk_left <= 0.0):
		_sit(delta)
		return
	if _seated:
		_stand()
	velocity = Vector3(0, velocity.y - 16.0 * delta if not is_on_floor() else 0.0, 0)
	if feeling == &"miedo":
		play(&"afraid")
		if is_instance_valid(p):
			_face(global_position * 2.0 - p.global_position, delta * 6.0)
	elif _retry_left > 0.0:
		play(&"idle")
	elif walking and _talk_left <= 0.0:
		var next := _nav.get_next_path_position()
		# shortcut: sin navmesh camina en línea recta; alcanza para pruebas y claros.
		var to := next - global_position
		if Vector2(to.x, to.z).length() < 0.05:
			to = goal - global_position
		to.y = 0.0
		var remaining := _flat(goal - global_position) - STOP
		if remaining <= 0.0:
			walking = false
			_pace = 0.0
			play(&"idle")
		else:
			if _detour_left > 0.0:
				_detour_left -= delta
				to = _detour
			to = (to.normalized() + _elbow(to)).normalized()
			var target_speed := WALK * lerpf(0.4, 1.0, smoothstep(0.0, 0.65, remaining))
			# Apoyar el pie al cambiar de dirección en vez de resbalar de espalda.
			var alignment := (-model.global_basis.z).normalized().dot(to)
			target_speed *= lerpf(0.32, 1.0, smoothstep(-0.65, 0.72, alignment))
			_pace = move_toward(_pace, target_speed, 5.0 * delta)
			velocity += to * _pace
			_face(global_position + to, delta * 8.0)
	else:
		_attentive = dist < (3.5 if _attentive else 2.6)
		if _talk_left > 0.0 or _greeting_left > 0.0:
			play(&"talk")
		elif _attentive and routine_anim == &"work":
			play(&"idle")
		else:
			_idle_at_post(delta)
		if dist < LOOK_RANGE and (_attentive or _talk_left > 0.0 or _greeting_left > 0.0 or routine_anim != &"work"):
			_face(p.global_position, delta * 4.0)
		elif not is_nan(_facing) and _flat(goal - global_position) < 1.0:
			model.rotation.y = lerp_angle(model.rotation.y, _facing - global_rotation.y, delta * 3.0)
	var before := global_position
	move_and_slide()
	if walking and _retry_left <= 0.0 and _talk_left <= 0.0 and feeling != &"miedo":
		_watch_progress(_flat(global_position - before) / delta, delta)
	else: # parado a propósito: al retomar cuenta desde acá
		_mark = global_position
		_mark_left = 1.0

## Una ciudad entera de vecinos no puede costar siempre: el que está lejos aparece en su puesto y se queda quieto.
func _sleeping(dist: float) -> bool:
	var far := dist > ASLEEP and dist < INF
	if anim and anim.active == far:
		anim.active = not far
	if far and walking:
		global_position = goal
		walking = false
	return far

func _bark(dist: float, feeling: StringName) -> void:
	if dist < BARK_RANGE and _bark_cd <= 0.0 and feeling != &"miedo" and _talk_left <= 0.0 and not UiManager.is_open():
		var line := fresh_line(Time.get_ticks_msec())
		if line == "":
			return
		_bark_cd = BARK_COOLDOWN
		_greeting_left = 3.5
		EventBus.subtitle.emit(def.display_name, line, 3.5)

## Saludo al pasar: nunca durante el despertar ni una prueba, y nunca la misma frase antes de un minuto.
func fresh_line(now: int) -> String:
	if QuestService.state(&"m1_despertar") == &"activa" or GameSession.flag(&"prueba_activa", false):
		return ""
	var pool: Array = [greeting()]
	for k: Variant in def.greetings:
		if k is int and int(k) == band(GameSession.character.level):
			pool.append_array(def.greetings[k])
	for line: String in pool:
		if now - int(_said.get(line, -REPEAT_MS)) >= REPEAT_MS:
			_said[line] = now
			return line
	return ""

## Anima `clip` mirando hacia `yaw` durante `seconds`.
func demo(clip: StringName, yaw: float, seconds: float) -> void:
	if not anim or not anim.has_animation(clip):
		return
	_demo_left = seconds
	walking = false
	model.rotation.y = yaw - global_rotation.y
	anim.speed_scale = 1.0
	anim.stop()
	anim.play(clip, 0.15)

## El mundo sigue mientras charlan o comercian: no se va hasta que se cierra la pantalla.
func _talking(dist: float) -> void:
	if face:
		face.talking = (_talk_left > 0.0 or _greeting_left > 0.0) and dist < LOOK_RANGE
	if _talk_left > 0.0 and dist < LOOK_RANGE and _in_talk():
		_talk_left = maxf(_talk_left, 1.0)
	elif _late and _talk_left <= 0.0:
		apply_routine(GameSession.world.hour)

func _in_talk() -> bool:
	return UiManager.current in [&"dialogo", &"comercio", &"artesania"] or UiManager.current in DESKS.values()

## Se acomoda en la silla, mirando para donde mira la silla.
func _sit(delta: float) -> void:
	_seated = true
	walking = false
	velocity = Vector3.ZERO
	global_position = global_position.move_toward(_seat.stand(), delta * 2.5)
	model.rotation.y = lerp_angle(model.rotation.y, _seat.global_rotation.y - global_rotation.y, minf(1.0, delta * 8.0))
	play(&"sit")
	_lean(_seat.global_position - global_position)

## Sentado, el cuerpo queda detrás de los pies: ahí tienen que estar el choque y la charla.
func _lean(offset: Vector3) -> void:
	talk_area.position = offset
	(get_node(^"Cuerpo") as Node3D).position = offset + Vector3.UP * 0.875

func _stand() -> void:
	_seated = false
	_lean(Vector3.ZERO)
	if is_instance_valid(_seat):
		global_position = _on_mesh(global_position) # si quedó metido en la mesa, al borde

static func _flat(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()

## Corrimiento para no llevarse puesto a otro vecino: lejos de él y siempre un poco a la derecha, así de frente no se traban.
func _elbow(heading: Vector3) -> Vector3:
	var push := Vector3.ZERO
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		var away := global_position - (n as Node3D).global_position
		if absf(away.y) > 1.6:
			continue
		away.y = 0.0
		var d := away.length()
		if n == self or d > ELBOW or d < 0.01:
			continue
		push += (away / d + heading.normalized().cross(Vector3.UP)) * (1.0 - d / ELBOW)
	return push

## Camina solo si se mueve. Trabado: prueba por un costado; si no hay caso, se queda ahí o aparece en su lugar si nadie mira.
func _watch_progress(speed: float, delta: float) -> void:
	_mark_left -= delta
	if _mark_left <= 0.0:
		var moved := _flat(global_position - _mark)
		_mark = global_position
		_mark_left = 1.0
		if moved < 0.35:
			play(&"idle")
			_unstick()
			return
	if speed > WALK * 0.35:
		_still = maxf(0.0, _still - delta)
		play(&"walk")
		if anim and anim.current_animation == &"walk":
			var cadence := minf(speed, WALK) * anim.current_animation_length / Passerby.STRIDE
			anim.speed_scale = move_toward(anim.speed_scale, cadence, 5.0 * delta)
		return
	_still += delta
	if _still > 0.25:
		play(&"idle")
	if _still >= STUCK_AFTER:
		_unstick()

func _unstick() -> void:
	_still = 0.0
	# El camino terminó y el punto exacto no se pisa: hasta acá llega.
	if _nav.is_navigation_finished() and _flat(goal - global_position) < 3.0:
		walking = false
		goal = global_position
		return
	_tries += 1
	if _tries > 3:
		_tries = 0
		if _flat(goal - global_position) < 3.0:
			walking = false
			goal = global_position
		elif not _watched(global_position) and not _watched(goal):
			global_position = goal
			walking = false
		else:
			_retry_left = 6.0 # descansa y vuelve a probar
			play(&"idle")
		return
	var side := (goal - global_position).cross(Vector3.UP).normalized()
	_detour = side * (1.0 if _tries % 2 == 1 else -1.0) - (goal - global_position).normalized() * 0.3
	_detour.y = 0.0
	_detour_left = 0.9
	_nav.navigation_layers = NavTiles.layers(global_position, goal, 128.0)
	_nav.target_position = goal

## El jugador podría verlo aparecer o desaparecer ahí.
func _watched(at: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d()
	return cam != null and (cam.global_position.distance_to(at) < 6.0 \
			or (cam.global_position.distance_to(at) < 45.0 and cam.is_position_in_frustum(at + Vector3.UP)))

## Rutina "walk": da vueltas por la zona con pausas, en vez de marcar el paso parado.
func _idle_at_post(delta: float) -> void:
	if routine_anim != &"walk":
		play(&"idle" if routine_anim == &"sit" else routine_anim) # lejos de su silla no se sienta
		return
	play(&"idle")
	_pause -= delta
	if _pause > 0.0:
		return
	_pause = randf_range(2.5, 6.0)
	var p := _on_mesh(_post + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(1.5, 5.0))
	if _flat(p - global_position) > 1.5 and _free(global_position, p):
		goal = p
		walking = true
		_start_walk()

func _start_walk() -> void:
	_nav.navigation_layers = NavTiles.layers(global_position, goal, 128.0)
	_nav.target_position = goal
	_mark = global_position + Vector3.FORWARD # el primer segundo no cuenta
	_mark_left = 1.0
