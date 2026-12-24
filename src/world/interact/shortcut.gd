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
		platform.add_child(Props.shape(size, Vector3(0, size.y * 0.5, 0)))
		_body = platform
	else:
		_body = Props.solid(size)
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
		up = not up
		if is_inside_tree():
			create_tween().tween_property(_mover, ^"position:y", travel if up else 0.0, travel / 2.5)
		else:
			_apply(1.0)
		return true
	return open()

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
