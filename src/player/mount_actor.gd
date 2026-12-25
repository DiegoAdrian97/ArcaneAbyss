class_name MountActor
extends CharacterBody3D
## La montura suelta: viene corriendo (o bajando del cielo) cuando la llaman, espera al lado y se va si la dejan sola.

const FAR := 22.0
const NEAR := 2.6
const STUCK := 2.0
const GIVE_UP := 55.0

var id: StringName
var look: MountLook
var player: Player
var _coming := false
var _leaving := false
var _pace := 0.0
var _stuck := 0.0
var _life := 0.0
var _turn := 0.0
var _use: Interactable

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
		from.y = who.global_position.y + 26.0
	var a := _make(which, MountLook.make(which), who, from, who.look_yaw)
	a._coming = true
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
	_coming = true
	_stuck = 0.0

func leave() -> void:
	_leaving = true
	_life = 0.0
	if is_instance_valid(_use):
		_use.enabled = false

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var to := player.global_position - global_position
	var flat := to.slide(Vector3.UP)
	if _leaving:
		_life += delta
		_go(-flat.normalized(), 9.0, delta)
		if _life > 2.5:
			queue_free()
		return
	if to.length() > GIVE_UP and not _coming:
		queue_free()
		return
	if not _coming:
		_go(Vector3.ZERO, 0.0, delta)
		if _turn > 0.0: # se pone de costado, para que subas
			_turn -= delta
			var side := atan2(-flat.x, -flat.z) + PI * 0.5
			rotation.y = rotate_toward(rotation.y, side if absf(angle_difference(rotation.y, side)) < PI * 0.5 else side + PI, 3.5 * delta)
		return
	var close := NEAR + 0.4
	if flat.length() < close and absf(to.y) < 1.8 and (id != &"grifo" or is_on_floor()):
		_coming = false
		_turn = 1.2
		look.once(&"call")
		AudioService.play(StringName("montura_%s" % id), global_position)
		return
	var before := global_position
	_go(flat.normalized() if flat.length() > close else Vector3.ZERO, minf(14.0, 2.5 + (flat.length() - close) * 1.5), delta)
	_stuck = _stuck + delta if before.distance_to(global_position) < 1.2 * delta else 0.0
	if _stuck > STUCK: # quedó detrás de algo: aparece al lado
		_stuck = 0.0
		global_position = World.current.beside(player.global_position)
		reset_physics_interpolation()

func _go(dir: Vector3, speed: float, delta: float) -> void:
	var flies := id == &"grifo" and _coming and not is_on_floor()
	_pace = move_toward(_pace, speed if dir != Vector3.ZERO else 0.0, 14.0 * delta)
	if dir != Vector3.ZERO:
		rotation.y = rotate_toward(rotation.y, atan2(-dir.x, -dir.z), 5.0 * delta)
	var v := -global_basis.z * _pace
	if flies:
		var ground := maxf(World.ground_y(global_position), -100.0)
		var left := (player.global_position - global_position).slide(Vector3.UP).length()
		v.y = clampf((ground + maxf(0.0, left - 4.0) * 0.9 - global_position.y) * 2.0, -9.0, 3.0)
		look.loop(&"glide" if v.y < -4.0 else &"fly")
	else:
		v.y = velocity.y + get_gravity().y * delta
	velocity = v
	move_and_slide()
	if not flies:
		look.gait(_pace, delta)
