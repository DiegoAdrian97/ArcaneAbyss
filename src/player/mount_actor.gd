class_name MountActor
extends CharacterBody3D
## La montura suelta: viene corriendo (el grifo, volando) cuando la llaman, espera al lado y se va si la dejan sola.

const FAR := 22.0
const NEAR := 2.6
const STUCK := 2.0
const GIVE_UP := 55.0

var id: StringName
var look: MountLook
var player: Player
var _coming := false
var _rest_clock := 0.0
var _greeted := false
var _leaving := false
var _pace := 0.0
var _stuck := 0.0
var _approach_time := 0.0
var _life := 0.0
var _turn := 0.0
var _use: Interactable
var _flight: FlightIn ## el grifo, viniendo por el aire

## Aparece donde no se la ve y corre hasta el jugador.
static func call_from_afar(which: StringName, who: Player) -> MountActor:
	var back := Basis(Vector3.UP, who.look_yaw)
	var from := who.global_position + back.z * FAR + back.x * 5.0
	if World.ground_y(from) == -INF: # fuera del mapa, o la vecina todavía no llegó
		from = who.global_position - back.z * FAR
	if World.ground_y(from) == -INF:
		from = World.current.beside(who.global_position)
	from.y = World.ground_y(from) + 0.2
	if which == &"grifo":
		from = FlightIn.start_for(who.global_position, who.look_yaw)
	var a := _make(which, MountLook.make(which), who, from, who.look_yaw)
	a._coming = true
	if which == &"grifo":
		a._fly_in()
	return a

static func stand(which: StringName, with: MountLook, at: Vector3, yaw: float) -> MountActor:
	return _make(which, with, GameSession.player, at, yaw)

static func _make(which: StringName, with: MountLook, who: Player, at: Vector3, yaw: float) -> MountActor:
	var a := MountActor.new()
	a.id = which
	a.player = who
	a.look = with
	a.collision_layer = 1 << 10 # no traba ni a la gente ni a los enemigos
	a.collision_mask = 1
	a.floor_max_angle = deg_to_rad(60.0)
	a.floor_snap_length = 0.6
	var cs := CollisionShape3D.new()
	var body := CapsuleShape3D.new()
	body.radius = 0.55
	body.height = 1.7
	cs.shape = body
	cs.position.y = 0.86
	a.add_child(cs)
	with.top_level = false
	with.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	with.transform = Transform3D.IDENTITY
	a.add_child(with)
	a.position = at
	a.rotation.y = yaw
	World.current.actors.add_child(a)
	a._handles()
	return a

func _handles() -> void:
	_use = Interactable.new()
	_use.uid = StringName("montura/%s" % id)
	_use.prompt = "Montar a %s" % Mounts.DEFS[id].name
	_use.use_size = Vector3(1.6, 2.0, 1.9)
	_use.position = Vector3(0, 0.2, -0.3)
	add_child(_use)
	_use.used.connect(func(_p: Node) -> void: player.riding.mount(id, self))
	if id == &"buey": # las alforjas: el baúl de siempre, a mano
		var bags := Stash.new()
		bags.bags = true
		bags.uid = &"montura/alforjas"
		bags.position = Vector3(0, 0.2, 1.35)
		add_child(bags)

func reach() -> float:
	return 1.0 if id == &"buey" else 0.5

func give_look() -> MountLook:
	remove_child(look)
	return look

func come() -> void:
	if not _coming:
		_stuck = 0.0
		_approach_time = 0.0
	_coming = true
	if id == &"grifo" and _flight == null and player.global_position.distance_to(global_position) > 9.0:
		look.once(&"takeoff", 1.4)
		_fly_in()

## Se posa al lado, de costado, para que subas.
func _fly_in() -> void:
	var spot := World.current.beside(player.global_position)
	spot.y = World.ground_y(spot) if World.ground_y(spot) > -INF and absf(World.ground_y(spot) - player.global_position.y) < 2.5 else player.global_position.y
	var away := (player.global_position - spot).slide(Vector3.UP)
	_flight = FlightIn.new(global_position, spot, atan2(-away.x, -away.z) + PI * 0.5)
	_use.enabled = false
	AudioService.play(&"aleteo", global_position)

func leave() -> void:
	_leaving = true
	_life = 0.0
	if is_instance_valid(_use):
		_use.enabled = false

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if _coming and not _leaving:
		_approach_time += delta
		if _approach_time > 7.0:
			_flight = null
			_use.enabled = true
			rotation = Vector3(0, rotation.y, 0)
			_recover()
	if _flight != null:
		_fly(delta)
		return
	var to := player.global_position - global_position
	var flat := to.slide(Vector3.UP)
	if _leaving:
		_life += delta
		if id == &"grifo": # se va como vino
			look.loop(&"fly", 1.3)
			rotation.y = rotate_toward(rotation.y, atan2(flat.x, flat.z), 2.0 * delta)
			global_position += (-global_basis.z * minf(12.0, 3.0 + _life * 5.0) + Vector3.UP * minf(8.0, 2.0 + _life * 4.0)) * delta
			if _life > 5.0:
				queue_free()
			return
		_go(-flat.normalized(), float(Mounts.DEFS[id].speed) * 0.5, delta)
		if _life > 2.5:
			queue_free()
		return
	if to.length() > GIVE_UP and not _coming:
		queue_free()
		return
	if not _coming:
		_go(Vector3.ZERO, 0.0, delta)
		_rest_clock += delta
		if flat.length() < 1.7 and not _greeted and _turn <= 0.0:
			_greeted = true
			look.once(&"call")
		elif flat.length() > 3:
			_greeted = false
		look.rotation.x = 0.025 * sin(_rest_clock * 1.7) * smoothstep(1.0, 3.0, _rest_clock)
		if _turn > 0.0: # se pone de costado, para que subas
			_turn -= delta
			var side := atan2(-flat.x, -flat.z) + PI * 0.5
			rotation.y = rotate_toward(rotation.y, side if absf(angle_difference(rotation.y, side)) < PI * 0.5 else side + PI, 3.5 * delta)
		return
	var close := NEAR + 0.4
	if flat.length() < close and absf(to.y) < 1.8 and player.riding._in_sight(self):
		_coming = false
		_turn = 1.2
		look.once(&"call")
		AudioService.play(StringName("montura_%s" % id), global_position)
		return
	var before := global_position
	_go(flat.normalized() if flat.length() > close else Vector3.ZERO, minf(float(Mounts.DEFS[id].speed), 2.0 + (flat.length() - close) * 1.5), delta)
	_stuck = _stuck + delta if before.distance_to(player.global_position) - global_position.distance_to(player.global_position) < 0.45 * delta else 0.0
	if _stuck > STUCK: # quedó detrás de algo: aparece al lado
		_recover()

func _recover() -> void:
	_stuck = 0.0
	_approach_time = 0.0
	_pace = 0.0
	velocity = Vector3.ZERO
	global_position = World.current.beside(player.global_position)
	reset_physics_interpolation()

func _fly(delta: float) -> void:
	if _flight.t < 0.55 and _flight.to.distance_to(player.global_position) > 7.0: # te moviste: se posa donde estés
		var spot := World.current.beside(player.global_position)
		_flight.to = _flight.to.lerp(spot, 1.0 - exp(-3.0 * delta))
	var beat := int(_flight.t * 7.0)
	global_transform = _flight.step(delta)
	look.loop(_flight.clip(), _flight.clip_speed())
	if int(_flight.t * 7.0) != beat and _flight.clip() == &"fly":
		AudioService.play(&"aleteo", global_position)
	if _flight.done():
		_flight = null
		rotation = Vector3(0, rotation.y, 0)
		velocity = Vector3.ZERO
		_coming = global_position.distance_to(player.global_position) > 3.0 or not player.riding._in_sight(self)
		_turn = 0.0
		_use.enabled = true
		look.once(&"land")
		AudioService.play(&"aterrizaje", global_position)

func _go(dir: Vector3, speed: float, delta: float) -> void:
	_pace = move_toward(_pace, speed if dir != Vector3.ZERO else 0.0, 14.0 * delta)
	if dir != Vector3.ZERO:
		rotation.y = rotate_toward(rotation.y, atan2(-dir.x, -dir.z), 5.0 * delta)
	var v := -global_basis.z * _pace
	v.y = velocity.y + get_gravity().y * delta
	velocity = v
	move_and_slide()
	look.gait(_pace, delta)
