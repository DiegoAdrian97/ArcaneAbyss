class_name Riding
extends Node
## Llamar, montar, andar y volar. Mientras hay montura, `drive` reemplaza el movimiento a pie de Player.
## Tecla `montura`: un toque llama, sube o baja; mantenida abre la lista.

signal mounted(id: StringName)
signal dismounted()

const EYE := 0.74 ## ojos por encima del asiento
const BEHIND := 0.2 ## la silla queda un poco detrás del ojo, como la cadera de quien se sienta derecho
const CANTLE := 0.13 ## hacia el respaldo de la silla
const HIPS := 0.90 ## altura de la cola del jinete en su pose: lo que apoya en la silla
const NAPE := 0.31 ## cuánto queda la cabeza por detrás de los ojos
const HOLD := 0.35
const FIGHT := PlayerCommand.ATTACK | PlayerCommand.SECONDARY | PlayerCommand.SKILL_Q | PlayerCommand.SKILL_E | PlayerCommand.ULTIMATE \
	| PlayerCommand.SLOT_1 | PlayerCommand.SLOT_2 | PlayerCommand.SLOT_3 | PlayerCommand.SLOT_4 | CharacterState.BAR_BITS
const REACH := 4.0 ## a esta distancia un toque ya sube
const LOST := 60.0
const STEP := 0.75
const WIND := 26.0 ## metros antes del borde en que el viento empieza a empujar
const HOVER_SINK := 5.0
const PILLION := 0.5 ## el acompañante va esto más atrás que el dueño

var id: StringName = &""
var flying := false
var heading := 0.0 ## hacia dónde va el animal; la mirada es libre
var pace := 0.0 ## m/s para adelante
var look: MountLook
var _driver := 0 ## cooperativo: en la montura de quién voy de acompañante (0 = de nadie)
var _driver_mount: StringName = &""
## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var actor: MountActor: ## suelto en el mundo
	get:
		return actor if is_instance_valid(actor) else null

var _held := -1.0
var _cd := 0.0
var _burst := 0.0
var _veer := 0.0 ## cuánto se corre para esquivar
var _snap := 0.0
var _rise := 0.0 ## la silla sube o baja con la cuesta
var _lean := 0.0
var _dip := 0.0 ## cuánto subió o bajó el lomo en este cuadro
var _bank := 0.0
var _old_speed := 0.0
var _old_heading := 0.0
var _ground_pitch := 0.0
var _glide := false
var _air := 0.0 ## 0 en tierra, 1 volando: el cuerpo gira alrededor de las patas o de los ojos del jinete
var _slope := Vector3.UP
var _was_floor := true
var _jumped := false ## en el aire por un salto y no por una loma
var _glued := false ## este paso va pegado al piso
var _left := Vector3.ZERO ## de dónde despegó
var _warned := 0.0
var _eye := Player.EYE_HEIGHT
var _foot_shape: Shape3D
var _foot_angle := 0.0
var _hoof := 0.0
var _skid := 0.0 ## frenada en seco: patas adelante y polvo
var _recover := 0.0 ## juntando las patas tras caer
var _hang := 0.0 ## segundos en el aire
var _drop := 0.0 ## velocidad de caída del salto en curso
var _thud := 0.0 ## cuánto se hunde la silla por el golpe

@onready var player: Player = get_parent() as Player

func _ready() -> void:
	player.combatant.damaged.connect(_on_hurt)
	EventBus.combat_state_changed.connect(_combat_changed)
	EventBus.player_died.connect(func() -> void:
		step_off()
		dismount(true))
	EventBus.equipment_changed.connect(func(_s: StringName) -> void: _chip())

func _exit_tree() -> void:
	if is_instance_valid(look):
		look.queue_free()

func active() -> bool:
	return id != &""

## De acompañante: no maneja, solo mira.
func carried() -> bool:
	return _driver != 0

## Arriba de un animal, propio o ajeno.
func seated() -> bool:
	return active() or carried()

## Altura de los ojos sobre el piso; sube y baja de a poco.
func eye_height() -> float:
	return _eye

## Hasta dónde se puede mirar para abajo. Girado hacia la grupa el cuello no da para verse la propia espalda: se ven el anca y el camino.
func lowest() -> float:
	if not seated():
		return -PlayerInput.PITCH_LIMIT
	return lerpf(-PlayerInput.PITCH_LIMIT, -0.5, smoothstep(0.6, 1.3, absf(angle_difference(heading, player.look_yaw))))

func radius() -> float:
	return float(Mounts.DEFS[id].radius) if active() else 0.35

# ---------------- Tecla ----------------

func key(pressed: bool, released: bool, held: bool, delta: float) -> void:
	if pressed:
		_held = 0.0
	elif held and _held >= 0.0:
		_held += delta
		if _held >= HOLD:
			_held = -1.0
			if Mounts.any_owned():
				UiManager.open(&"monturas")
	elif released and _held >= 0.0:
		_held = -1.0
		tap()

func tap() -> void:
	if carried():
		_ask_off()
	elif active():
		dismount()
	elif _join() != 0:
		Coop.net.ask_ride(_join())
	elif is_instance_valid(actor) and actor.global_position.distance_to(player.global_position) < REACH + actor.reach() and _in_sight(actor):
		mount(actor.id)
	else:
		whistle()

## Del otro lado de una pared no se sube.
func _in_sight(a: MountActor) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(player.eye_position(), a.global_position + Vector3.UP * 1.2, 1, [player.get_rid()])
	return player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

var _roof_timer := 0.0

# Muestrear desde la altura de un peatón para detectar también puertas bajas.
func _under_roof() -> bool:
	var space := player.get_world_3d().direct_space_state
	var at := player.global_position + Vector3.UP * 1.35
	for offset: Vector3 in [Vector3.ZERO, Vector3.RIGHT * 0.52, Vector3.LEFT * 0.52]:
		var q := PhysicsRayQueryParameters3D.create(at + offset, at + offset + Vector3.UP * 6.5, 1, [player.get_rid()])
		if space.intersect_ray(q).is_empty():
			return false
	return true

func _combat_changed(on: bool) -> void:
	if on and not active() and is_instance_valid(actor):
		actor.hide()
		actor.queue_free()
		actor = null

func check_shelter(delta: float) -> void:
	if carried():
		return
	if GameSession.in_combat and not active():
		_combat_changed(true)
		return
	if flying or (not active() and not is_instance_valid(actor)):
		return
	_roof_timer -= delta
	# La alerta de un enemigo no es un impacto. El daño se procesa en _on_hurt.
	if _roof_timer > 0.0:
		return
	_roof_timer = 0.16
	if not _under_roof():
		return
	if active():
		dismount(false, true)
	if is_instance_valid(actor):
		actor.queue_free()
		actor = null

func why_not() -> String:
	if not Mounts.any_owned():
		return "Todavía no tenés montura."
	if not is_instance_valid(World.current) or World.current.continent == null:
		return "Acá abajo no entra ningún animal."
	if GameSession.in_combat:
		return "En plena pelea no viene nadie."
	if player.combatant.stats.has_flag(&"vuelo"):
		return "Volando no."
	var up := PhysicsRayQueryParameters3D.create(player.eye_position(), player.global_position + Vector3.UP * 5.0, 1, [player.get_rid()])
	if _under_roof() or not player.get_world_3d().direct_space_state.intersect_ray(up).is_empty():
		return "Hace falta estar a cielo abierto."
	return ""

func whistle(which: StringName = &"") -> void:
	var why := why_not()
	if why != "":
		EventBus.toast.emit(why, &"mal")
		return
	if which == &"":
		which = Mounts.chosen()
	GameSession.character.mount = which
	AudioService.play(&"silbido")
	if is_instance_valid(actor):
		if actor.id == which and not actor.is_queued_for_deletion():
			actor.come()
			return
		actor.leave()
	actor = MountActor.call_from_afar(which, player)

## Un animal que se acaba de ganar: queda ahí parado, listo para subir.
func adopt(which: StringName, with: MountLook, at: Vector3, yaw: float) -> void:
	dismount()
	if is_instance_valid(actor):
		actor.leave()
	GameSession.set_flag(Mounts.flag(which), true)
	GameSession.character.mount = which
	actor = MountActor.stand(which, with, at, yaw)
	AudioService.play(StringName("montura_%s" % which), at)
	EventBus.toast.emit("%s es tu montura. %s lo llama; mantenida, elegís otra." % [Mounts.DEFS[which].name, UiKit.key_label(&"montura")], &"botin")

# ---------------- Subir y bajar ----------------

func mount(which: StringName, from: MountActor = null) -> void:
	if seated() or player.dead or _under_roof():
		return
	if GameSession.in_combat:
		EventBus.toast.emit("En plena pelea no se monta.", &"mal")
		return
	if from != null and from != actor:
		if is_instance_valid(actor):
			actor.leave()
		actor = from
	id = which
	var def: Dictionary = Mounts.DEFS[id]
	heading = player.look_yaw
	if is_instance_valid(actor) and actor.id == which:
		heading = actor.rotation.y
		var at := actor.global_transform.origin
		look = actor.give_look()
		actor.queue_free()
		if player.global_position.distance_to(at) < REACH * 2.5:
			var destination := Vector3(at.x, maxf(at.y, player.global_position.y) + 0.1, at.z)
			if not player.test_move(player.global_transform, destination - player.global_position):
				player.global_position = destination
	else:
		look = MountLook.make(which)
	actor = null
	look.top_level = true
	look.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF # se ubica cuadro a cuadro, como la cámara
	player.add_child(look)
	pace = 0.0
	_cd = 0.0
	_burst = 0.0
	_slope = Vector3.UP
	player.sprinting = false
	player.combat.cancel()
	_foot_shape = (player.get_node(^"Shape") as CollisionShape3D).shape
	_foot_angle = player.floor_max_angle
	_snap = player.floor_snap_length
	player.floor_snap_length = 0.9 # al galope una bajada no lo despega
	_veer = 0.0
	var body := CapsuleShape3D.new()
	body.radius = def.radius
	body.height = 2.3
	_set_body(body)
	player.floor_max_angle = deg_to_rad(def.slope)
	AudioService.play(StringName("montura_%s" % id), player.global_position)
	QuestService.notify(&"tutorial_action", &"montar")
	_chip()
	mounted.emit(id)

func dismount(thrown := false, store_mount := false) -> void:
	if not active():
		return
	if flying and not thrown:
		EventBus.toast.emit("Bajá a tierra primero.", &"mal")
		return
	var was := id
	var side := Basis(Vector3.UP, heading).x * (float(Mounts.DEFS[was].radius) + 0.75)
	id = &""
	flying = false
	_dip = 0.0
	_rise = 0.0
	player.body.reins = false
	player.body.looking_back = false
	_set_body(_foot_shape)
	player.floor_max_angle = _foot_angle
	player.floor_snap_length = _snap
	player.velocity = Vector3.ZERO if not thrown else -Basis(Vector3.UP, heading).z * -2.5 + Vector3.UP * 3.0
	GameSession.buffs.erase(&"montura")
	if is_instance_valid(look):
		if store_mount or thrown or GameSession.in_combat or player.dead or not is_instance_valid(World.current) or World.current.continent == null:
			look.queue_free()
		else:
			look.drop_reins()
			player.remove_child(look)
			actor = MountActor.stand(was, look, player.global_position, heading)
	look = null
	for sky: Node in get_tree().get_nodes_in_group(&"atmosfera"):
		(sky as Atmosphere).altitude = 0.0
		(sky as Atmosphere).flight_height = 0.0
	if not thrown and not store_mount: # al costado que esté libre
		for s: float in [-1.0, 1.0]:
			if not player.test_move(player.global_transform, side * s):
				player.global_position += side * s
				break
	dismounted.emit()

func _set_body(shape: Shape3D) -> void:
	var cs := player.get_node(^"Shape") as CollisionShape3D
	cs.shape = shape
	cs.position.y = (shape as CapsuleShape3D).height * 0.5

## Cualquier daño te baja, sea cual sea el animal. En el aire no: se aguanta hasta tocar tierra. La caída propia no cuenta.
func _on_hurt(hit: HitInfo, r: HitResult) -> void:
	if carried() and not _high() and r.final > 0.0 and not hit.tags.has(&"caida"):
		step_off()
		EventBus.toast.emit("Te bajaron de la montura.", &"mal")
	if active() and not flying and r.final > 0.0 and not hit.tags.has(&"caida"):
		dismount(true)
		EventBus.toast.emit("Te bajaron de la montura.", &"mal")

# ---------------- Acompañante (cooperativo) ----------------

## El animal en el que va montado otro jugador, como se ve en esta PC.
static func look_of(who: int) -> MountLook:
	var other := Coop.actors.get(who) as PlayerBody
	if not is_instance_valid(other) or not other.reins or not other.has_meta("mount"):
		return null
	return other.get_meta("mount") as MountLook

## El compañero montado que está cerca, a la vista y con el asiento libre; 0 si no hay.
func _join() -> int:
	if not Coop.net.local_id or player.dead:
		return 0
	var ahead := -Basis(Vector3.UP, player.look_yaw).z
	for who: int in Coop.actors:
		var beast := look_of(who)
		if beast == null or who in Coop.net.rides.values() or Coop.net.rides.has(who):
			continue
		var to := (beast.global_position - player.global_position).slide(Vector3.UP)
		if to.length() > REACH or ahead.dot(to.normalized()) < 0.5:
			continue
		var ray := PhysicsRayQueryParameters3D.create(player.eye_position(), beast.global_position + Vector3.UP * 1.2, 1, [player.get_rid()])
		if player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			return who
	return 0

func _high() -> bool:
	var ground := World.ground_y(player.global_position)
	return is_finite(ground) and player.global_position.y - ground > 2.5

func _ask_off() -> void:
	if _high():
		EventBus.toast.emit("Bajá a tierra primero.", &"mal")
		return
	Coop.net.ask_ride(0)

## Sigue lo que dice el anfitrión: sube o baja cuando cambia el reparto de asientos.
func sync_seat() -> void:
	var want: int = Coop.net.rides.get(Coop.net.local_id, 0) if Coop.net.local_id else 0
	if want != 0 and (active() or player.dead or look_of(want) == null):
		Coop.net.ask_ride(0)
		want = 0
	if want == _driver:
		return
	if carried():
		_step_down()
	if want != 0:
		_board(want)

func _board(who: int) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
		actor = null
	_driver = who
	_driver_mount = look_of(who).id
	_left = player.global_position
	_dip = 0.0
	_rise = 0.0
	player.sprinting = false
	player.velocity = Vector3.ZERO
	player.combat.cancel()
	EventBus.toast.emit("Vas atrás. %s te baja." % UiKit.key_label(&"montura"), &"info")
	mounted.emit(_driver_mount)

## Bajarse por una causa propia (golpe, caída, viaje): se avisa al anfitrión.
func step_off() -> void:
	if carried():
		Coop.net.ask_ride(0)
		Coop.net.rides.erase(Coop.net.local_id)
		_step_down()

func _step_down() -> void:
	_driver = 0
	player.body.reins = false
	player.body.looking_back = false
	player.body.rotation = Vector3(0, player.body.rotation.y, 0)
	player.velocity = Vector3.ZERO
	if _high(): # el dueño se fue en pleno vuelo: se cae sin lastimarse
		player.combatant.procs[&"pluma"] = player.combatant.clock + 60.0
	else:
		var side := Basis(Vector3.UP, heading).x * (float(Mounts.DEFS[_driver_mount].radius) + 0.75)
		for s: float in [-1.0, 1.0]:
			if not player.test_move(player.global_transform, side * s):
				player.global_position += side * s
				break
	dismounted.emit()

func ride_along() -> void:
	var beast := look_of(_driver)
	if beast == null:
		step_off()
		return
	heading = beast.global_rotation.y
	player.global_position = beast.global_position + beast.global_basis.z.slide(Vector3.UP).normalized() * PILLION
	player.velocity = Vector3.ZERO

## Sienta a un acompañante detrás de la silla; vale para el propio y para los que se ven.
static func sit_behind(body: PlayerBody, beast: MountLook) -> void:
	var saddle := beast.global_transform * beast.saddle()
	var lean := beast.global_basis.orthonormalized().slerp(saddle.basis.orthonormalized(), 0.6)
	body.ride(beast.id, beast.clip() == &"run", beast.cycle() if beast.clip() == &"run" else -1.0)
	body.reins = true
	body.global_transform = Transform3D(lean, saddle.origin + lean.z * PILLION - lean * Vector3(0, HIPS, PlayerBody.ATRAS - CANTLE))

# ---------------- Andar ----------------

func drive(cmd: PlayerCommand, pressed: int, delta: float) -> void:
	var def: Dictionary = Mounts.DEFS[id]
	_cd = maxf(0.0, _cd - delta)
	_burst = maxf(0.0, _burst - delta)
	_warned = maxf(0.0, _warned - delta)
	var control := player.combatant.speed_mult()
	if pressed & PlayerCommand.DODGE and _cd <= 0.0 and control > 0.0:
		_special(def)
	if flying:
		_fly(cmd, def, delta, control)
	else:
		_run(cmd, pressed, def, delta, control)

func _run(cmd: PlayerCommand, pressed: int, def: Dictionary, delta: float, control: float) -> void:
	var on_floor := player.is_on_floor()
	player.sprinting = false # una sola marcha: siempre al galope
	var top: float = Mounts.DASH if _burst > 0.0 else float(def.speed)
	top *= player.combatant.stats.get_stat(&"vel_mov") / 100.0 * control * player.combat.move_mult()
	if player._water > 0:
		top *= 0.7
	var want := 0.0
	var steer := cmd.move
	if _burst > 0.0:
		want = top
		steer = Vector2.ZERO
	elif steer.y < -0.1 and absf(steer.x) < 0.5:
		want = -2.4 * control
		steer = Vector2.ZERO
	elif steer.length() > 0.1:
		want = top * minf(1.0, steer.length())
	if steer.length() > 0.1:
		var goal := cmd.yaw + atan2(-steer.x, maxf(steer.y, 0.0) if absf(steer.x) < 0.5 else steer.y)
		var rate := deg_to_rad(float(def.turn) * lerpf(1.6, 1.0, clampf(absf(pace) / float(def.speed), 0.0, 1.0)))
		heading = rotate_toward(heading, goal, rate * delta)
	elif want < 0.0:
		heading = rotate_toward(heading, cmd.yaw, deg_to_rad(60.0) * delta)
	_skid = maxf(0.0, _skid - delta)
	_recover = maxf(0.0, _recover - delta)
	# El peso: arranca de a poco y, soltando a la carrera, clava las patas y patina.
	var speeding := want >= absf(pace)
	if on_floor and _skid <= 0.0 and _burst <= 0.0 and brakes_hard(pace, want, float(def.speed)):
		_skid = 0.6
		look.act(&"brake", 0.55)
		EnemyFx.impact(player, player.global_position - Basis(Vector3.UP, heading).z * 0.7 + Vector3.UP * 0.1, Vector3.UP, &"tierra", true)
		AudioService.play(&"aterrizaje", player.global_position, 0.1, -9.0)
	if _recover > 0.0:
		want *= 0.5
	var grip: float = def.accel * (lerpf(0.6, 1.0, clampf(absf(pace) / float(def.speed), 0.0, 1.0)) if speeding else 1.25)
	if _burst > 0.0 or pace > float(def.speed) * 1.05: # la embestida arranca y se corta de golpe
		grip = 60.0
	pace = move_toward(pace, want, grip * delta * (1.0 if on_floor else 0.35))
	_veer = move_toward(_veer, _way_round() if pace > 3.0 else 0.0, delta * 2.6)
	var dir := -Basis(Vector3.UP, heading + _veer).z
	player.velocity.x = dir.x * pace
	player.velocity.z = dir.z * pace
	player.velocity += player.get_gravity() * delta
	if on_floor and player.velocity.y <= 0.0:
		_jumped = false
	if pressed & PlayerCommand.JUMP and control > 0.0:
		_jumped = _jumped or on_floor or id == &"grifo"
		if id == &"grifo":
			_take_off()
		elif on_floor:
			player.velocity.y = def.jump
			look.once(&"jump")
			AudioService.play(&"salto")
	_glued = on_floor and not _jumped
	if _glued: # en cada paso: subiendo la velocidad también va para arriba, y eso no es un salto
		player._step_up(delta, STEP)
		_climb(dir)
	_slope = _slope.lerp(player.get_floor_normal() if on_floor else Vector3.UP, 1.0 - exp(-7.0 * delta)).normalized()

static func brakes_hard(speed: float, want: float, top: float) -> bool:
	return speed > top * 0.75 and want < top * 0.25

## En una cuesta la velocidad va pegada al piso: si no, cada lomada le come el paso y se siente a los tirones.
func _climb(dir: Vector3) -> void:
	var n := player.get_floor_normal()
	if n.y < 0.6 or pace <= 0.0:
		return
	var rise := -(n.x * dir.x + n.z * dir.z) / n.y
	var here := player.global_position
	var ground := World.ground_y(here)
	if absf(ground - here.y) < 0.5: # la cuesta que viene, no la que ya pasó
		for ahead: float in [0.25, 0.5, 0.75]:
			rise = maxf(rise, (World.ground_y(here + dir * ahead) - ground) / ahead)
	player.velocity.y = clampf(rise, -1.2, 1.2) * pace - (2.0 if rise <= 0.0 else 0.0)

## Mira adelante como un animal: si hay un tronco o una piedra en el camino, lo rodea por el lado más libre.
func _way_round() -> float:
	var from := player.global_transform.translated(Vector3.UP * STEP)
	var ahead := clampf(pace * 0.42, 1.6, 6.0)
	for turn: float in [0.0, signf(_veer) * 0.2, 0.2, -0.2, 0.42, -0.42, 0.68, -0.68]:
		var dir := -Basis(Vector3.UP, heading + turn).z
		var rise := clampf(-(_slope.x * dir.x + _slope.z * dir.z) / maxf(_slope.y, 0.5), -0.9, 0.9)
		if not player.test_move(from, (dir + Vector3.UP * maxf(rise, 0.0)) * ahead):
			return turn
	return 0.0

## Después de mover: contra una pared no se sigue corriendo en el lugar.
func moved(delta: float) -> void:
	if _glued and not flying and not player.is_on_floor(): # al coronar una loma no sale volando
		player.apply_floor_snap()
	var flat := Vector2(player.velocity.x, player.velocity.z)
	if not flying and absf(pace) > 1.0 and player.is_on_wall():
		var head_on := maxf(0.0, player.get_wall_normal().dot(Basis(Vector3.UP, heading).z)) # de refilón no frena
		pace = lerpf(pace, signf(pace) * minf(absf(pace), flat.length() + 1.5), clampf(head_on * 1.4 - 0.3, 0.0, 1.0))
	var on_floor := player.is_on_floor()
	if flying and on_floor and player.velocity.y <= 0.5:
		_touch_down()
	elif on_floor and not _was_floor and not flying:
		look.once(&"land")
		if _hang > 0.25:
			_land(_drop)
	_was_floor = on_floor
	_hang = 0.0 if on_floor or flying else _hang + delta
	_drop = 0.0 if on_floor or flying else maxf(_drop, -player.velocity.y)
	_thud = move_toward(_thud, 0.0, delta * 0.55)
	_hoof += absf(pace) * delta
	if on_floor and _hoof > beat():
		_hoof = 0.0
		_step_sound()
	_chip()

## Cae con todo el peso: dobla las patas, levanta polvo y tarda un instante en retomar.
func _land(speed: float) -> void:
	var hard := clampf(speed / 9.0, 0.35, 1.0)
	_recover = 0.45 * hard
	_thud = 0.16 * hard
	pace *= 1.0 - 0.4 * hard
	look.act(&"land", 0.2 + 0.15 * hard)
	EnemyFx.impact(player, player.global_position + Vector3.UP * 0.1, Vector3.UP, &"tierra", true)
	AudioService.play(&"aterrizaje", player.global_position, 0.08, linear_to_db(hard))
	EventBus.screen_shake.emit(0.2 * hard, 0.2)

## Metros entre un golpe de lomo y el siguiente: el compás de la cámara y de los cascos.
func beat() -> float:
	var gait: StringName = look.clip() if is_instance_valid(look) else &"walk"
	return Mounts.stride(id, gait if gait in [&"walk", &"trot", &"run"] else &"run") * (1.0 if gait == &"run" else 0.5)

func _step_sound() -> void:
	var def: Dictionary = Mounts.DEFS[id]
	AudioService.play(StringName("paso_%s" % player.surface_type()), null, 0.1, -12.0 if id == &"pantera" else 0.0)
	EventBus.noise_made.emit(player.global_position, float(def.noise), player)

# ---------------- Volar ----------------

func _take_off() -> void:
	_left = player.global_position
	flying = true
	look.once(&"takeoff", 1.4)
	player.velocity.y = 7.5
	pace = maxf(pace, 5.0)
	AudioService.play(&"aleteo", player.global_position)
	QuestService.notify(&"tutorial_action", &"volar")

func _touch_down() -> void:
	flying = false
	pace = minf(pace, float(Mounts.DEFS[id].speed))
	look.once(&"land")
	AudioService.play(&"aterrizaje")

func _fly(cmd: PlayerCommand, def: Dictionary, delta: float, control: float) -> void:
	player.sprinting = false # en el aire tampoco se corre
	var top := (Mounts.FLY + 9.0 if _burst > 0.0 else Mounts.FLY) * control
	var dive := cmd.move.y > 0.1 and cmd.pitch < -0.48 and not cmd.has(PlayerCommand.JUMP)
	_glide = cmd.move.y > 0.1 and not dive and not cmd.has(PlayerCommand.JUMP) and (cmd.has(PlayerCommand.SPRINT) or player.stamina_ratio() < 0.04)
	if dive:
		top *= 1.85
	elif not _glide and (cmd.move.y > 0.1 or cmd.has(PlayerCommand.JUMP)):
		if not player.combatant.spend_stamina(delta * (8.0 if cmd.has(PlayerCommand.JUMP) else 3.0)):
			_glide = true
	var aim := Basis.from_euler(Vector3(cmd.pitch, cmd.yaw, 0.0))
	var want := 0.0
	var climb := 0.0
	if cmd.move.y > 0.1 or _burst > 0.0:
		want = top
		climb = -aim.z.y * top
	if cmd.has(PlayerCommand.JUMP):
		climb = maxf(climb, 0.0) + Mounts.FLY_CLIMB
	elif cmd.move.y < -0.1:
		climb = -HOVER_SINK
	if _glide:
		climb = -1.6
		want *= 0.95
	pace = move_toward(pace, want * maxf(0.25, cos(cmd.pitch)), (45.0 if _burst > 0.0 else 9.0 if want > pace else 22.0 if pace > Mounts.FLY else 7.0) * delta)
	var goal := cmd.yaw - cmd.move.x * 0.7
	var turn := angle_difference(heading, goal)
	heading = rotate_toward(heading, goal, deg_to_rad(lerpf(130.0, 80.0, clampf(pace / Mounts.FLY, 0.0, 1.0))) * delta)
	_bank = lerpf(_bank, clampf(turn * 0.9, -0.6, 0.6) * clampf(pace / 10.0, 0.0, 1.0), 1.0 - exp(-3.0 * delta))
	var dir := -Basis(Vector3.UP, heading).z
	var v := Vector3(dir.x * pace, move_toward(player.velocity.y, climb, 16.0 * delta), dir.z * pace)
	# El techo y los bordes del mapa: el grifo no los cruza.
	var high := player.global_position.y - _ceiling()
	if high > -12.0:
		v.y = minf(v.y, -high * 0.6)
	var edge := World.current.continent.edge(player.global_position) if World.current.continent else {"left": INF, "back": Vector3.ZERO}
	if edge.left < WIND:
		var back: Vector3 = edge.back
		var out := maxf(0.0, -v.dot(back))
		var push := clampf(1.0 - float(edge.left) / WIND, 0.0, 1.0)
		v += back * (out * push + push * push * 14.0)
		if _warned <= 0.0 and push > 0.25:
			_warned = 12.0
			EventBus.toast.emit("El viento de la fractura los devuelve. Más allá no se vuela.", &"info")
	player.velocity = v

## Sobre tierra alta el techo sube con ella, mirando lo que viene: si no, una montaña lo cruzaría.
func _ceiling() -> float:
	var top := Mounts.CEILING
	var here := player.global_position
	if here.y < Continent.SKY:
		for ahead: float in [0.0, 90.0, 200.0]:
			var at := here - Basis(Vector3.UP, heading).z * ahead
			top = maxf(top, World.ground_y(at) + 90.0)
	return top

# ---------------- Lo propio de cada una ----------------

## Embestida: un envión corto y nada más. Sale al tocar la tecla; mantenerla no hace nada.
func _special(def: Dictionary) -> void:
	_cd = def.special_cd
	_burst = Mounts.DASH_TIME
	if flying:
		AudioService.play(&"aleteo", player.global_position)
		SpellVfx.gear_burst(&"arcano", player.global_position + Vector3.UP, 5.0)
	else:
		AudioService.play(StringName("montura_%s" % id), player.global_position)

# ---------------- Lo que se ve ----------------

func _process(delta: float) -> void:
	var goal := Player.EYE_HEIGHT
	if active():
		goal = Mounts.seat(id).y + EYE
	elif carried():
		goal = Mounts.seat(_driver_mount).y + EYE
	_eye = lerpf(_eye, goal, 1.0 - exp(-7.0 * delta))
	if carried() and look_of(_driver) != null:
		sit_behind(player.body, look_of(_driver))
	if not active() or not is_instance_valid(look):
		return
	var at := player.head.body_position()
	_haze(delta)
	var tilt := Basis(Vector3.UP, heading + _veer * 0.8)
	_air = move_toward(_air, 1.0 if flying else 0.0, delta * 2.5)
	if flying:
		# Nunca más empinado que la mirada: si no, el cuello tapa todo.
		var pitch := clampf(atan2(player.velocity.y, maxf(pace, 6.0)), -0.7, maxf(player.look_pitch, 0.0) + 0.15)
		tilt = tilt * Basis(Vector3.RIGHT, pitch * 0.75) * Basis(Vector3.BACK, _bank)
		var gliding := look.clip() == &"glide"
		var descent := player.velocity.y < (-1.5 if gliding else -3.0)
		if _glide or (descent and pace > (6.0 if gliding else 8.0) and _burst <= 0.0):
			look.loop(&"glide")
		else:
			look.loop(&"fly", 1.35 if player.velocity.y > 3.0 or _burst > 0.0 else 0.9)
	else:
		_bank = lerpf(_bank, 0.0, 1.0 - exp(-6.0 * delta))
		var fwd := (-tilt.z).slide(_slope).normalized()
		tilt = Basis.looking_at(fwd, _slope.lerp(Vector3.UP, 0.4).normalized())
		var turn_rate := angle_difference(_old_heading, heading) / maxf(delta, 0.001)
		_bank = lerpf(_bank, clampf(turn_rate * 0.12, -0.22, 0.22) * clampf(absf(pace) / 6.0, 0, 1), 1.0 - exp(-10 * delta))
		var accel := (absf(pace) - _old_speed) / maxf(delta, 0.001)
		_ground_pitch = lerpf(_ground_pitch, clampf(accel * 0.008, -0.11, 0.11), 1.0 - exp(-8 * delta))
		tilt = tilt * Basis(Vector3.RIGHT, _ground_pitch) * Basis(Vector3.BACK, _bank)
		look.gait(pace, delta, _burst > 0.0)
	_old_speed = absf(pace)
	_old_heading = heading
	var seat := Mounts.seat(id)
	var origin := at + tilt.z * (BEHIND - seat.z) + (Vector3.UP - tilt.y) * (seat.y + EYE) * _air
	# En una cuesta el lomo se va para atrás o para adelante: el animal se corre hasta que la silla quede bajo los ojos, sin despegar las patas.
	var off := -tilt.y * seat.y * (1.0 - _air)
	off.y = -(_slope.x * off.x + _slope.z * off.z) / maxf(_slope.y, 0.5)
	look.global_transform = Transform3D(tilt, origin + off)
	_rise = lerpf(_rise, clampf(off.y + (tilt.y.y - 1.0) * seat.y * (1.0 - _air), -0.6, 0.6), 1.0 - exp(-8.0 * delta))
	_sit(delta)

## El jinete va pegado a la silla: sube, baja y se inclina con el lomo, y galopa cuando el animal galopa.
func _sit(delta: float) -> void:
	var saddle := look.global_transform * look.saddle()
	var lean := look.global_basis.orthonormalized().slerp(saddle.basis.orthonormalized(), 0.6)
	var still := look.global_transform * Mounts.seat(id)
	_dip = lerpf(_dip, clampf(saddle.origin.y - still.y, -0.25, 0.25), 1.0 - exp(-18.0 * delta))
	var body := player.body
	var run := look.clip() in [&"run", &"charge", &"jump", &"pounce", &"call"] and not flying and absf(pace) > 1.0
	body.ride(id, run, look.cycle() if look.clip() == &"run" else -1.0)
	body.reins = true
	body.looking_back = absf(angle_difference(heading, player.look_yaw)) > 1.1
	# La cabeza siempre detrás de los ojos: si el jinete se inclina de más, mirando abajo se ve por el cuello de la ropa.
	var ahead := (body.head_position() - player.head.global_position).dot(-Basis(Vector3.UP, heading).z)
	_lean = clampf(_lean + clampf(ahead + NAPE, -0.4, 0.4) * delta * 9.0, 0.0, 0.7)
	lean = lean * Basis(Vector3.RIGHT, _lean)
	body.global_transform = Transform3D(lean, saddle.origin - lean * Vector3(0, HIPS, PlayerBody.ATRAS - CANTLE))
	look.reins(body.grip(1), body.grip(0))

## Cuánto mueve el lomo a los ojos.
func dip() -> float:
	return _dip * 0.4 + _rise - _thud if active() else 0.0

## Alto se abre la niebla y se ve el continente.
func _haze(delta: float) -> void:
	var sky := get_tree().get_first_node_in_group(&"atmosfera") as Atmosphere
	if sky:
		var high := 0.0
		sky.flight_height = 0.0
		if flying:
			var ground := World.ground_y(player.global_position)
			ground = maxf(ground, 0.0) if is_finite(ground) else 0.0
			high = maxf(player.global_position.y - ground, 0.0)
			var cam := get_viewport().get_camera_3d()
			sky.flight_height = maxf(high, cam.global_position.y - ground) if cam else high
		sky.altitude = lerpf(sky.altitude, high, 1.0 - exp(-0.8 * delta))

func bank() -> float:
	return _bank if active() else 0.0

func _chip() -> void:
	if not active():
		return
	var text: String = Mounts.DEFS[id].name
	if _cd > 0.0:
		text += " · %d s" % ceili(_cd)
	GameSession.add_buff(&"montura", {}, 1.0, text)

## Dónde guardar la partida: en el aire, el piso de abajo si se puede estar parado ahí; si no, donde despegó.
func save_position() -> Vector3:
	var p := player.global_position
	if carried():
		var floor_y := World.ground_y(p)
		return Vector3(p.x, floor_y + 0.1, p.z) if is_finite(floor_y) and floor_y >= 0.0 else _left
	if not flying:
		return p
	var ground := World.ground_y(p)
	var hit := player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * 400.0, 1, [player.get_rid()]))
	if hit.is_empty() or hit.normal.y < 0.8 or absf(hit.position.y - ground) > 0.5 or ground < 0.0:
		return _left
	return hit.position + Vector3.UP * 0.1

## Montado las manos van en las riendas. Si se pide pelear, baja y pelea en el mismo movimiento; en el aire no, que es una caída.
func hands(cmd: PlayerCommand) -> PlayerCommand:
	if carried():
		var still := PlayerCommand.from_dict(cmd.to_dict())
		still.buttons &= ~FIGHT
		return still
	if not active():
		return cmd
	if cmd.buttons & FIGHT and not flying:
		dismount(false, true)
		return cmd
	if cmd.buttons & FIGHT and _warned <= 0.0:
		_warned = 4.0
		EventBus.toast.emit("Volando no se pelea: bajá a tierra.", &"info")
	var c := PlayerCommand.from_dict(cmd.to_dict())
	c.buttons &= ~FIGHT
	return c

## Desde la silla se habla con la gente; para lo demás, el que interactúa baja solo.
static func from_saddle(target: Node) -> bool:
	return target is Npc.TalkArea
