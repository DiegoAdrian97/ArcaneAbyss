class_name ShortcutDoor
extends Interactable
## Puerta, reja, tronco o elevador (atajo). Abierto queda en world.shortcuts[uid].

signal opened()

@export_enum("puerta", "reja", "arbol", "elevador") var kind: String = "puerta"
## Solo se abre desde el lado +Z local (atajo de una vía).
@export var inside_only: bool = false
## Solo lo abre una palanca u otro mecanismo.
@export var remote_only: bool = false
@export var key_flag: StringName
## Recorrido del elevador en metros.
@export var travel: float = 8.0

var _mover: Node3D
var _body: CollisionObject3D
var up := false
var _moving := false
var _rider: Player
const LIFT := 2.0 ## m/s
const THICK := 0.2 ## alto de la plataforma
const BOARD := 0.7 ## más cerca del centro que esto ya está arriba

var _handle: Handle

## El mando que viaja con la plataforma: sin él, arriba no hay con qué bajar.
class Handle:
	extends Interactable
	func _use(player: Node) -> bool:
		(get_parent().get_parent() as ShortcutDoor).interact(player)
		return false

func _setup() -> void:
	var size: Vector3 = {"puerta": Vector3(1.6, 2.6, 0.2), "reja": Vector3(2.4, 2.8, 0.15),
		"arbol": Vector3(0.7, 6.0, 0.7), "elevador": Vector3(2.4, 0.2, 2.4)}[kind]
	use_size = size + Vector3(0.4, 0.2, 0.4) if kind != "elevador" else Vector3(2.4, 1.6, 2.4)
	use_sound = {"puerta": &"puerta_piedra", "reja": &"reja_sube", "arbol": &"talar", "elevador": &"palanca"}[kind]
	prompt = {"puerta": "Abrir puerta", "reja": "Levantar reja", "arbol": "Derribar el tronco", "elevador": "Usar el elevador"}[kind]
	_mover = Node3D.new()
	add_child(_mover)
	if kind == "elevador":
		var platform := AnimatableBody3D.new()
		platform.sync_to_physics = false
		platform.add_child(Props.shape(size, Vector3(0, size.y * 0.5, 0)))
		_body = platform
		_dress_platform(size)
		_handle = Handle.new()
		_handle.name = "Mando"
		_handle.uid = StringName("%s_mando" % uid)
		_handle.prompt = "Usar el elevador"
		_handle.use_size = Vector3(2.4, 1.6, 2.4)
		_handle.enabled = false # abajo alcanza con la base
		_mover.add_child(_handle)
	else:
		_body = Props.solid(size)
	if kind != "elevador":
		_body.add_child(Props.model("atajo_" + kind, size, Color(0.3, 0.24, 0.18)))
	_mover.add_child(_body)
	enabled = kind == "elevador" or not is_open()
	if is_open():
		_apply(1.0)

func is_open() -> bool:
	return GameSession.world.shortcuts.has(uid)

func _apply(t: float) -> void:
	match kind:
		"puerta": _mover.rotation.y = -1.6 * t
		"reja": _mover.position.y = 2.6 * t
		"arbol": _mover.rotation.x = -PI * 0.5 * t
		"elevador": _mover.position.y = travel * (t if up else 0.0)

func _use(player: Node) -> bool:
	if remote_only and not is_open():
		say("No se mueve. Tiene que haber un mecanismo.")
		return false
	if key_flag != &"" and not GameSession.flag(key_flag, false):
		say("Está trabado.", &"mal")
		return false
	if inside_only and not is_open() and player is Node3D and to_local((player as Node3D).global_position).z < 0.0:
		say("Se abre desde el otro lado.")
		return false
	if kind == "elevador":
		GameSession.world.shortcuts[uid] = true
		if _moving:
			return false
		up = not up
		if is_inside_tree():
			_ride(player as Player)
		else:
			_apply(1.0)
		return true
	return open()

## El que lo usa sube a la plataforma y viaja con ella; si estaba arriba y lo llaman desde abajo, baja solo.
func _ride(player: Player) -> void:
	var here := player != null and absf(player.global_position.y - _mover.global_position.y) < 1.4
	_rider = player if here else null
	_moving = true
	_handle.enabled = false
	sound(use_sound)

func _physics_process(delta: float) -> void:
	if not _moving:
		return
	if is_instance_valid(_rider):
		var center := _mover.global_position
		var flat := Vector3(center.x - _rider.global_position.x, 0.0, center.z - _rider.global_position.z)
		if flat.length() > BOARD: # primero se para encima
			_rider.global_position += flat.limit_length(3.2 * delta)
			_rider.global_position.y = move_toward(_rider.global_position.y, center.y + THICK, 1.5 * delta)
			_rider.velocity = Vector3.ZERO
			return
	var goal := travel if up else 0.0
	_mover.position.y = move_toward(_mover.position.y, goal, LIFT * delta)
	if is_instance_valid(_rider):
		var off := _rider.global_position - _mover.global_position
		if Vector2(off.x, off.z).length() < 2.2 and off.y > -0.8 and off.y < 1.0:
			_rider.global_position.y = _mover.global_position.y + THICK
			_rider.velocity.y = 0.0
		else:
			_rider = null
	if is_equal_approx(_mover.position.y, goal):
		_moving = false
		_rider = null
		_handle.enabled = up
		sound(&"puerta_piedra")

## Tablas, bastidor y las cadenas de donde cuelga.
func _dress_platform(size: Vector3) -> void:
	for i in 6:
		Props.part(_body, Props._slab(Vector3(size.x, 0.09, size.z / 6.0 - 0.02)), "madera_tabla", Vector3(0, size.y - 0.045, (i - 2.5) * size.z / 6.0))
	for s: float in [-1.0, 1.0]:
		Props.part(_body, Props._slab(Vector3(size.x, 0.12, 0.16)), "madera_viga", Vector3(0, 0.06, s * (size.z * 0.5 - 0.1)))
		Props.part(_body, Props._slab(Vector3(0.05, 0.05, size.z)), "hierro", Vector3(s * (size.x * 0.5 - 0.02), size.y - 0.02, 0))
		for t: float in [-1.0, 1.0]:
			Props.part(_body, Props.drum(0.022, 0.022, 3.1), "hierro", Vector3(s * 0.56, 1.7, t * 0.56), Vector3(t * 0.36, 0, -s * 0.36))
	Props.part(_body, Props.drum(0.03, 0.03, 0.5), "hierro", Vector3(0, 3.2, 0))

func open() -> bool:
	if is_open():
		return false
	GameSession.world.shortcuts[uid] = true
	enabled = false
	if is_inside_tree():
		create_tween().tween_method(_apply, 0.0, 1.0, 1.2).set_trans(Tween.TRANS_SINE)
		sound(use_sound)
	else:
		_apply(1.0)
	vfx(Color(0.6, 0.55, 0.45))
	opened.emit()
	return true
