class_name Riding
extends Node
## Llamar, montar, andar y volar. Mientras hay montura, `drive` reemplaza el movimiento a pie de Player.
## Tecla `montura`: un toque llama, sube o baja; mantenida abre la lista.

signal mounted(id: StringName)
signal dismounted()

const EYE := 0.6 ## ojos por encima del asiento
const AHEAD := 0.35 ## el animal se dibuja un poco adelante: así se le ven la cabeza y las orejas
const HIPS := 1.0 ## altura de la cadera del jinete en su pose
const HOLD := 0.35
const FIGHT := PlayerCommand.ATTACK | PlayerCommand.SECONDARY | PlayerCommand.SKILL_Q | PlayerCommand.SKILL_E | PlayerCommand.ULTIMATE \
	| PlayerCommand.SLOT_1 | PlayerCommand.SLOT_2 | PlayerCommand.SLOT_3 | PlayerCommand.SLOT_4
const REACH := 4.0 ## a esta distancia un toque ya sube
const LOST := 60.0
const THROW := 0.14 ## parte de la vida máxima que tira al jinete de un golpe
const STEP := 0.75
const WIND := 26.0 ## metros antes del borde en que el viento empieza a empujar
const HOVER_SINK := 5.0

var id: StringName = &""
var flying := false
var heading := 0.0 ## hacia dónde va el animal; la mirada es libre
var pace := 0.0 ## m/s para adelante
var breath := 1.0
var look: MountLook
var actor: MountActor ## suelto en el mundo

var _held := -1.0
var _cd := 0.0
var _burst := 0.0
var _hit: Dictionary[int, bool] = {}
var _bank := 0.0
var _air := 0.0 ## 0 en tierra, 1 volando: el cuerpo gira alrededor de las patas o de los ojos del jinete
var _slope := Vector3.UP
var _was_floor := true
var _left := Vector3.ZERO ## de dónde despegó
var _warned := 0.0
var _eye := Player.EYE_HEIGHT
var _foot_shape: Shape3D
var _foot_angle := 0.0
var _hoof := 0.0

@onready var player: Player = get_parent() as Player

func _ready() -> void:
	player.combatant.damaged.connect(_on_hurt)
	EventBus.player_died.connect(func() -> void: dismount(true))
	EventBus.equipment_changed.connect(func(_s: StringName) -> void: _chip())

func _exit_tree() -> void:
	if is_instance_valid(look):
		look.queue_free()

func active() -> bool:
	return id != &""

## Altura de los ojos sobre el piso; sube y baja de a poco.
func eye_height() -> float:
	return _eye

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
	if active():
		dismount()
	elif is_instance_valid(actor) and actor.global_position.distance_to(player.global_position) < REACH + actor.reach() and _in_sight(actor):
		mount(actor.id)
	else:
		whistle()

## Del otro lado de una pared no se sube.
func _in_sight(a: MountActor) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(player.eye_position(), a.global_position + Vector3.UP * 1.2, 1, [player.get_rid()])
	return player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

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
	if not player.get_world_3d().direct_space_state.intersect_ray(up).is_empty():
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
		if actor.id == which:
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
	if active() or player.dead:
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
			player.global_position = Vector3(at.x, maxf(at.y, player.global_position.y) + 0.1, at.z)
	else:
		look = MountLook.make(which)
	actor = null
	look.top_level = true
	look.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF # se ubica cuadro a cuadro, como la cámara
	player.add_child(look)
	pace = 0.0
	breath = 1.0
	_cd = 0.0
	_burst = 0.0
	_slope = Vector3.UP
	player.sprinting = false
	player.combat.cancel()
	_foot_shape = (player.get_node(^"Shape") as CollisionShape3D).shape
	_foot_angle = player.floor_max_angle
	var body := CapsuleShape3D.new()
	body.radius = def.radius
	body.height = 2.3
	_set_body(body)
	player.floor_max_angle = deg_to_rad(def.slope)
	AudioService.play(StringName("montura_%s" % id), player.global_position)
	QuestService.notify(&"tutorial_action", &"montar")
	_chip()
	mounted.emit(id)

func dismount(thrown := false) -> void:
	if not active():
		return
	if flying and not thrown:
		EventBus.toast.emit("Bajá a tierra primero.", &"mal")
		return
	var was := id
	var side := Basis(Vector3.UP, heading).x * (float(Mounts.DEFS[was].radius) + 0.75)
	id = &""
	flying = false
	_set_body(_foot_shape)
	player.floor_max_angle = _foot_angle
	player.velocity = Vector3.ZERO if not thrown else -Basis(Vector3.UP, heading).z * -2.5 + Vector3.UP * 3.0
	GameSession.buffs.erase(&"montura")
	if is_instance_valid(look):
		if player.dead or not is_instance_valid(World.current) or World.current.continent == null:
			look.queue_free()
		else:
			player.remove_child(look)
			actor = MountActor.stand(was, look, player.global_position, heading)
	look = null
	for sky: Node in get_tree().get_nodes_in_group(&"atmosfera"):
		(sky as Atmosphere).altitude = 0.0
	if not thrown: # al costado que esté libre
		for s: float in [-1.0, 1.0]:
			if not player.test_move(player.global_transform, side * s):
				player.global_position += side * s
				break
	dismounted.emit()

func _set_body(shape: Shape3D) -> void:
	var cs := player.get_node(^"Shape") as CollisionShape3D
	cs.shape = shape
	cs.position.y = (shape as CapsuleShape3D).height * 0.5

## Un golpe fuerte te baja, salvo del buey.
func _on_hurt(hit: HitInfo, r: HitResult) -> void:
	if active() and id != &"buey" and not flying and not hit.tags.has(&"dot") and r.final > player.combatant.max_health() * THROW:
		dismount(true)
		EventBus.toast.emit("Te bajaron de un golpe.", &"mal")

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
	if _burst > 0.0 and def.special != &"arranque":
		_trample()

func _run(cmd: PlayerCommand, pressed: int, def: Dictionary, delta: float, control: float) -> void:
	var on_floor := player.is_on_floor()
	var fast := cmd.has(PlayerCommand.SPRINT) and cmd.move.y > 0.1 and breath > 0.0
	var free_run: bool = _burst > 0.0 and def.special == &"arranque"
	if fast and not free_run:
		breath = maxf(0.0, breath - delta / float(def.breath))
	else:
		breath = minf(1.0, breath + delta / 9.0)
	if breath <= 0.0 and fast:
		fast = false
	player.sprinting = fast or free_run
	var top: float = def.gallop if fast else def.trot
	if free_run:
		top = def.gallop * 1.3
	elif _burst > 0.0:
		top = def.gallop * 1.5
	top *= player.combatant.stats.get_stat(&"vel_mov") / 100.0 * control * player.combat.move_mult()
	if player._water > 0:
		top *= 0.7
	var want := 0.0
	var steer := cmd.move
	if _burst > 0.0 and not free_run:
		want = top
		steer = Vector2.ZERO
	elif steer.y < -0.1 and absf(steer.x) < 0.5:
		want = -2.4 * control
		steer = Vector2.ZERO
	elif steer.length() > 0.1:
		want = top * minf(1.0, steer.length())
	if steer.length() > 0.1:
		var goal := cmd.yaw + atan2(-steer.x, maxf(steer.y, 0.0) if absf(steer.x) < 0.5 else steer.y)
		var rate := deg_to_rad(lerpf(def.turn, def.turn_fast, clampf(absf(pace) / float(def.gallop), 0.0, 1.0)))
		heading = rotate_toward(heading, goal, rate * delta)
	elif want < 0.0:
		heading = rotate_toward(heading, cmd.yaw, deg_to_rad(60.0) * delta)
	var grip: float = def.accel * (1.0 if want >= absf(pace) else 1.7)
	pace = move_toward(pace, want, grip * delta * (1.0 if on_floor else 0.35))
	var dir := -Basis(Vector3.UP, heading).z
	player.velocity.x = dir.x * pace
	player.velocity.z = dir.z * pace
	player.velocity += player.get_gravity() * delta
	if pressed & PlayerCommand.JUMP and control > 0.0:
		if id == &"grifo":
			_take_off()
		elif on_floor:
			player.velocity.y = def.jump
			look.once(&"jump")
			AudioService.play(&"salto")
	if on_floor and player.velocity.y <= 0.0:
		player._step_up(delta, STEP)
	_slope = _slope.lerp(player.get_floor_normal() if on_floor else Vector3.UP, 1.0 - exp(-7.0 * delta)).normalized()

## Después de mover: contra una pared no se sigue corriendo en el lugar.
func moved(delta: float) -> void:
	var flat := Vector2(player.velocity.x, player.velocity.z)
	if not flying and absf(pace) > 1.0 and player.is_on_wall():
		pace = signf(pace) * minf(absf(pace), flat.length() + 1.5)
	if flying and player.is_on_floor() and player.velocity.y <= 0.5:
		_touch_down()
	var on_floor := player.is_on_floor()
	if on_floor and not _was_floor and not flying:
		look.once(&"land")
	_was_floor = on_floor
	_hoof += absf(pace) * delta
	if on_floor and _hoof > Mounts.stride(id, &"run" if absf(pace) > 9.0 else &"trot") * 0.5:
		_hoof = 0.0
		_step_sound()
	_chip()

func _step_sound() -> void:
	var def: Dictionary = Mounts.DEFS[id]
	AudioService.play(StringName("paso_%s" % player.surface_type()), null, 0.1, -12.0 if id == &"pantera" else 0.0)
	EventBus.noise_made.emit(player.global_position, float(def.noise), player)

# ---------------- Volar ----------------

func _take_off() -> void:
	_left = player.global_position
	flying = true
	player.velocity.y = 7.5
	pace = maxf(pace, 5.0)
	AudioService.play(&"aleteo", player.global_position)
	QuestService.notify(&"tutorial_action", &"volar")

func _touch_down() -> void:
	flying = false
	pace = minf(pace, float(Mounts.DEFS[id].gallop))
	look.once(&"land")
	AudioService.play(&"aterrizaje")

func _fly(cmd: PlayerCommand, def: Dictionary, delta: float, control: float) -> void:
	player.sprinting = cmd.has(PlayerCommand.SPRINT) and cmd.move.y > 0.1
	breath = minf(1.0, breath + delta / 9.0)
	var top := (Mounts.FLY_FAST if player.sprinting else Mounts.FLY) * control
	if _burst > 0.0:
		top = Mounts.FLY_FAST * 1.35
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
	pace = move_toward(pace, want * maxf(0.25, cos(cmd.pitch)), (9.0 if want > pace else 7.0) * delta)
	var goal := cmd.yaw - cmd.move.x * 0.7
	var turn := angle_difference(heading, goal)
	heading = rotate_toward(heading, goal, deg_to_rad(lerpf(130.0, 80.0, clampf(pace / Mounts.FLY_FAST, 0.0, 1.0))) * delta)
	_bank = lerpf(_bank, clampf(turn * 0.9, -0.6, 0.6) * clampf(pace / 10.0, 0.0, 1.0), 1.0 - exp(-3.0 * delta))
	var dir := -Basis(Vector3.UP, heading).z
	var v := Vector3(dir.x * pace, move_toward(player.velocity.y, climb, 16.0 * delta), dir.z * pace)
	# El techo y los bordes del mapa: el grifo no los cruza.
	var high := player.global_position.y - Mounts.CEILING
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

# ---------------- Lo propio de cada una ----------------

func _special(def: Dictionary) -> void:
	_cd = def.special_cd
	_hit.clear()
	match def.special:
		&"arranque":
			_burst = 3.0
			look.once(&"call", 1.6)
			AudioService.play(&"montura_caballo", player.global_position)
		&"embestida":
			_burst = 1.5
			AudioService.play(&"montura_buey", player.global_position)
		&"zarpazo":
			_burst = 0.55
			var foe := _prey()
			if foe:
				var to := foe.world_position() - player.global_position
				heading = atan2(-to.x, -to.z)
			else:
				heading = player.look_yaw
			pace = float(def.gallop) * 1.4
			player.velocity.y = 4.5
			look.once(&"pounce")
			AudioService.play(&"montura_pantera", player.global_position)
		&"rafaga":
			_burst = 0.7
			AudioService.play(&"aleteo", player.global_position)
			SpellVfx.gear_burst(&"arcano", player.global_position + Vector3.UP, 5.0)
			for f in MagicUtil.hostiles(player.combatant.faction, player.global_position, 6.0):
				_strike(f, 0.8, 9.0)

func _prey() -> Combatant:
	var best: Combatant = null
	var score := 0.8
	for f in MagicUtil.hostiles(player.combatant.faction, player.global_position, 13.0):
		var s := player.aim_dir().slide(Vector3.UP).normalized().dot((f.world_position() - player.global_position).slide(Vector3.UP).normalized())
		if s > score:
			score = s
			best = f
	return best

## Lo que se lleva por delante embistiendo o saltando: a cada uno una sola vez.
func _trample() -> void:
	var front := player.global_position - Basis(Vector3.UP, heading).z * 1.4
	for f in MagicUtil.hostiles(player.combatant.faction, front, 2.2):
		if not _hit.has(f.uid):
			_hit[f.uid] = true
			_strike(f, 2.6 if id == &"pantera" else 2.0, 5.0 if id == &"pantera" else 11.0)
			if id == &"pantera":
				look.once(&"attack")

func _strike(f: Combatant, times: float, push: float) -> void:
	var c := player.combatant
	var power := maxf(MagicUtil.power(c), c.stats.get_stat(&"dano_arma") * (1.0 + c.stats.get_stat(&"dano_arma_pct") / 100.0))
	var h := HitInfo.make(player.combatant, power * times, &"fisico", [&"montura"])
	h.direction = (f.world_position() - player.global_position).slide(Vector3.UP).normalized()
	h.knockback = push
	h.blockable = false
	f.receive(h)
	EventBus.screen_shake.emit(0.35, 0.25)

# ---------------- Lo que se ve ----------------

func _process(delta: float) -> void:
	var goal := Player.EYE_HEIGHT
	if active():
		goal = Mounts.seat(id).y + EYE
	_eye = lerpf(_eye, goal, 1.0 - exp(-7.0 * delta))
	if not active() or not is_instance_valid(look):
		return
	var at := player.head.body_position()
	_haze(delta)
	var tilt := Basis(Vector3.UP, heading)
	_air = move_toward(_air, 1.0 if flying else 0.0, delta * 2.5)
	if flying:
		# Nunca más empinado que la mirada: si no, el cuello tapa todo.
		var pitch := clampf(atan2(player.velocity.y, maxf(pace, 6.0)), -0.7, maxf(player.look_pitch, 0.0) + 0.15)
		tilt = tilt * Basis(Vector3.RIGHT, pitch * 0.75) * Basis(Vector3.BACK, _bank)
		if player.velocity.y < -3.0 and pace > 9.0:
			look.loop(&"glide")
		else:
			look.loop(&"fly", 1.35 if player.sprinting or player.velocity.y > 3.0 or _burst > 0.0 else 0.9)
	else:
		_bank = lerpf(_bank, 0.0, 1.0 - exp(-6.0 * delta))
		var fwd := (-tilt.z).slide(_slope).normalized()
		tilt = Basis.looking_at(fwd, _slope.lerp(Vector3.UP, 0.4).normalized())
		look.gait(pace, delta, _burst > 0.0 and id == &"buey")
	look.global_transform = Transform3D(tilt, at - tilt.z * AHEAD + (Vector3.UP - tilt.y) * (Mounts.seat(id).y + EYE) * _air)
	player.body.global_transform = Transform3D(tilt, look.global_transform * Vector3(0, Mounts.seat(id).y - HIPS, 0) + tilt.z * AHEAD)
	player.body.play(&"montado")
	player.body.looking_back = absf(angle_difference(heading, player.look_yaw)) > 0.8

## Alto se abre la niebla y se ve el continente.
func _haze(delta: float) -> void:
	var sky := get_tree().get_first_node_in_group(&"atmosfera") as Atmosphere
	if sky:
		var high := player.global_position.y - maxf(World.ground_y(player.global_position), 0.0) if flying else 0.0
		sky.altitude = lerpf(sky.altitude, high, 1.0 - exp(-0.8 * delta))

func bank() -> float:
	return _bank if active() else 0.0

func _chip() -> void:
	if not active():
		return
	var text: String = Mounts.DEFS[id].name
	if breath < 0.99:
		text += " · aliento %d %%" % (roundi(breath * 20.0) * 5)
	if _cd > 0.0:
		text += " · %d s" % ceili(_cd)
	GameSession.add_buff(&"montura", {}, 1.0, text)

## Dónde guardar la partida: en el aire, el piso de abajo si se puede estar parado ahí; si no, donde despegó.
func save_position() -> Vector3:
	var p := player.global_position
	if not flying:
		return p
	var ground := World.ground_y(p)
	var hit := player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * 400.0, 1, [player.get_rid()]))
	if hit.is_empty() or hit.normal.y < 0.8 or absf(hit.position.y - ground) > 0.5 or ground < 0.0:
		return _left
	return hit.position + Vector3.UP * 0.1

## En el aire las manos van en las riendas: pelear desde arriba dejaría a todos sin respuesta.
func hands(cmd: PlayerCommand) -> PlayerCommand:
	if not flying:
		return cmd
	if cmd.buttons & FIGHT and _warned <= 0.0:
		_warned = 6.0
		EventBus.toast.emit("En el aire no se pelea: %s para la ráfaga, o bajá a tierra." % UiKit.key_label(&"esquivar"), &"info")
	var c := PlayerCommand.from_dict(cmd.to_dict())
	c.buttons &= ~FIGHT
	return c
