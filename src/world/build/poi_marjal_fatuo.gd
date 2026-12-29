extends Node3D
## Fuego fatuo: se deja alcanzar y sigue. El verdadero termina en un cofre; el que se ríe, en el gas.

const NEAR := 7.0
const SPEED := 5.0

@export var path := PackedVector3Array() ## puntos relativos al padre
@export var falso := false
@export var reveals: NodePath

var index := 0
var _rest := 0.0
var _t := 0.0

## El punto que sigue: avanza solo si ya llegó y lo tenés cerca.
static func next_index(i: int, count: int, arrived: bool, dist: float) -> int:
	return i + 1 if arrived and dist < NEAR and i < count - 1 else i


func _ready() -> void:
	var look := (load("res://assets/regions/marjal/models/%s.glb" % ("fatuo_risueno" if falso else "fatuo")) as PackedScene).instantiate() as Node3D
	MaterialLibrary.apply(look)
	for mi: GeometryInstance3D in look.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 90.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(look)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.75, 0.3) if falso else Color(0.45, 1.0, 0.85)
	l.light_energy = 1.4
	l.omni_range = 6.0
	l.distance_fade_enabled = true
	l.distance_fade_begin = 35.0
	add_child(l)
	if not path.is_empty():
		position = path[0]


func _process(delta: float) -> void:
	var p := GameSession.player as Node3D
	if path.is_empty() or not is_instance_valid(p):
		return
	if _rest > 0.0:
		_rest -= delta
		if _rest <= 0.0:
			index = 0
			position = path[0]
			visible = true
		return
	var flat := p.global_position - global_position
	flat.y = 0.0
	var dist := flat.length()
	if dist > 80.0:
		return
	_t += delta
	var goal := path[index] + Vector3.UP * sin(_t * 2.3) * 0.25
	position = position.move_toward(goal, SPEED * delta)
	var arrived := Vector2(position.x - goal.x, position.z - goal.z).length() < 0.3
	index = next_index(index, path.size(), arrived, dist)
	if arrived and index == path.size() - 1 and dist < 4.0:
		_end()


func _end() -> void:
	visible = false
	_rest = 90.0
	if falso:
		AudioService.play(&"aviso_area", global_position)
		EventBus.toast.emit("El fuego se ríe y se apaga.", &"mal")
		return
	var prize := get_node_or_null(reveals)
	if prize != null:
		prize.call(&"reveal")
