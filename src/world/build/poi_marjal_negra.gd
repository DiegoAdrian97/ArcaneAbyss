extends Area3D
## Agua negra: en las pozas hondas se avanza todavía más lento que en el resto del agua.

const SLOW := -25.0
const LEVEL := 8.0

@export var radius := 14.0

var _inside := false
var _on := false


## Cuánto frena (en %): solo adentro de la poza y con los pies bajo el agua.
static func penalty(inside: bool, feet_y: float) -> float:
	return SLOW if inside and feet_y < LEVEL + 0.02 else 0.0


func _ready() -> void:
	collision_layer = 1 << 7
	collision_mask = 1 << 1
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 3.0
	var cs := CollisionShape3D.new()
	cs.shape = shape
	add_child(cs)
	body_entered.connect(func(b: Node3D) -> void:
		if b is Player:
			_inside = true)
	body_exited.connect(func(b: Node3D) -> void:
		if b is Player:
			_inside = false)


func _physics_process(_delta: float) -> void:
	var p := GameSession.player
	var on := is_instance_valid(p) and penalty(_inside, p.global_position.y) != 0.0
	if on == _on:
		return
	_on = on
	if on:
		GameSession.stats.add_mod(&"agua_negra", &"vel_mov", SLOW, StatBlock.PCT)
		EventBus.toast.emit("El agua negra te agarra las piernas.", &"mal")
	else:
		GameSession.stats.remove_source(&"agua_negra")


func _exit_tree() -> void:
	if _on:
		GameSession.stats.remove_source(&"agua_negra")
