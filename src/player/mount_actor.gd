class_name MountActor
extends CharacterBody3D
## La montura suelta: viene corriendo (el grifo, volando) cuando la llaman, espera al lado y se va si la dejan sola.

const FAR := 22.0
const NEAR := 2.6
const STUCK := 2.0
const GIVE_UP := 55.0
const HEEL := 4.5 ## más lejos que esto, te sigue
const HEEL_FAR := 18.0 ## y más lejos que esto, se queda donde está
const SCARE := 14.0 ## un enemigo a esta distancia lo asusta
const REST_EVERY := 7.0
const RESTS: Array[StringName] = [&"shake", &"scratch", &"lie"]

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
var _head: Interactable
var _rests := 0
var _fed := false
var _sense := 0.0
var _threat := Vector3.INF
var _following := false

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
	_use.local = true
	_use.uid = StringName("montura/%s" % id)
	_use.prompt = "Montar a %s" % Mounts.DEFS[id].name
	_use.use_size = Vector3(1.6, 2.0, 1.9)
	_use.position = Vector3(0, 0.2, -0.3)
	add_child(_use)
	_use.used.connect(func(_p: Node) -> void: player.riding.mount(id, self))
	_head = Interactable.new()
	_head.local = true
	_head.uid = StringName("montura/%s/cabeza" % id)
	_head.prompt = "Acariciar a %s" % Mounts.DEFS[id].name
	_head.use_size = Vector3(0.8, 0.9, 0.8)
	_head.position = Vector3(0, 1.1, -1.55)
	add_child(_head)
	_head.used.connect(func(_p: Node) -> void: tend())
	if id == &"buey": # las alforjas: el baúl de siempre, a mano
		var bags := Stash.new()
		bags.bags = true
		bags.local = true
		bags.uid = &"montura/alforjas"
		bags.position = Vector3(0, 0.2, 1.35)
		add_child(bags)

## En la cabeza: primero una caricia, después un bocado del forraje de las alforjas.
func tend() -> void:
	_rest_clock = 0.0
	_turn = 1.2
	var who: String = Mounts.DEFS[id].name
	if _fed:
		look.act(&"eat", 2.6)
		EventBus.toast.emit("%s come de tu mano." % who, &"bien")
	else:
		look.act(&"nuzzle", 1.8)
		EventBus.toast.emit("%s apoya la cabeza en tu mano." % who, &"bien")
	AudioService.play(StringName("montura_%s" % id), global_position, 0.05, -8.0)
	_fed = not _fed
	_head.prompt = ("Darle de comer a %s" if _fed else "Acariciar a %s") % who

## Qué hace un animal que espera: cada tanto se sacude, se rasca o se echa.
static func rest_after(times: int) -> StringName:
	return RESTS[times % RESTS.size()]

func reach() -> float:
	return 1.0 if id == &"buey" else 0.5

func give_look() -> MountLook:
	look.act(&"")
	look.gaze = 0.0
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
	_head.enabled = false
	AudioService.play(&"aleteo", global_position)

func leave() -> void:
	_leaving = true
	_life = 0.0
	look.act(&"")
	look.gaze = 0.0
	if is_instance_valid(_use):
		_use.enabled = false
	if is_instance_valid(_head):
		_head.enabled = false

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if _coming and not _leaving:
		_approach_time += delta
		if _approach_time > 7.0:
			_flight = null
			_use.enabled = true
			_head.enabled = true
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
		_wait(flat, delta)
		return
	look.act(&"")
	look.gaze = 0.0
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

## Suelto y sin apuro: te mira, te sigue de cerca, descansa y se asusta si hay pelea.
func _wait(flat: Vector3, delta: float) -> void:
	_sense -= delta
	if _sense <= 0.0:
		_sense = 0.5
		_threat = _nearest_foe()
	var away := flat.length()
	var ahead := -global_basis.z
	var side := atan2(ahead.cross(flat).y, ahead.dot(flat))
	look.gaze = move_toward(look.gaze, clampf(side, -1.0, 1.0) if away < 9.0 and absf(side) < 2.3 and look.acting() != &"lie" else 0.0, delta * 2.0)
	if _threat != Vector3.INF:
		var flee := (global_position - _threat).slide(Vector3.UP)
		if look.acting() != &"rear" and _rest_clock >= 0.0:
			look.act(&"rear", 0.8)
			look.once(&"call")
			AudioService.play(StringName("montura_%s" % id), global_position)
			_rest_clock = -6.0
		_rest_clock = minf(-0.1, _rest_clock + delta)
		_go(flee.normalized() if flee.length() < SCARE * 0.8 and _rest_clock > -5.0 else Vector3.ZERO, 2.6, delta)
		return
	_rest_clock = maxf(0.0, _rest_clock) + delta
	if look.acting() == &"lie":
		_rest_clock = 0.0
	_following = heels(away, _following)
	if _following:
		_rest_clock = 0.0
		look.act(&"")
		_go(flat.normalized(), minf(float(Mounts.DEFS[id].speed), 1.4 + (away - HEEL * 0.6)), delta)
		return
	_go(Vector3.ZERO, 0.0, delta)
	if away < 1.7 and not _greeted and _turn <= 0.0:
		_greeted = true
		look.once(&"call")
	elif away > 3:
		_greeted = false
	if _turn > 0.0: # se pone de costado, para que subas
		_turn -= delta
		var goal := atan2(-flat.x, -flat.z) + PI * 0.5
		rotation.y = rotate_toward(rotation.y, goal if absf(angle_difference(rotation.y, goal)) < PI * 0.5 else goal + PI, 3.5 * delta)
	elif _rest_clock > REST_EVERY:
		var rest := rest_after(_rests)
		_rests += 1
		look.act(rest, 14.0 if rest == &"lie" else 2.2)
		_rest_clock = 0.0

## Empieza a seguirte si te alejás y para cuando llegó; muy lejos, se queda.
static func heels(away: float, already: bool) -> bool:
	return away < HEEL_FAR and away > (HEEL * 0.65 if already else HEEL)

func _nearest_foe() -> Vector3:
	if not is_instance_valid(player.combatant):
		return Vector3.INF
	var best := Vector3.INF
	for foe in MagicUtil.hostiles(player.combatant.faction, global_position, SCARE):
		if best == Vector3.INF or foe.world_position().distance_squared_to(global_position) < best.distance_squared_to(global_position):
			best = foe.world_position()
	return best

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
		_head.enabled = true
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
