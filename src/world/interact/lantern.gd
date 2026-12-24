class_name Lantern
extends Node3D
## Farol que se enciende al anochecer.

var light: OmniLight3D
var _glass: MeshInstance3D

static func is_night(hour: float) -> bool:
	return hour >= 18.0 or hour < 7.0

func _ready() -> void:
	add_child(Props.box(Vector3(0.1, 2.4, 0.1), Color(0.15, 0.13, 0.12), Vector3(0, 1.2, 0)))
	_glass = Props.box(Vector3(0.24, 0.3, 0.24), Color(1.0, 0.7, 0.35), Vector3(0, 2.5, 0), 2.0)
	add_child(_glass)
	light = Props.light(Color(1.0, 0.68, 0.32), 2.2, 9.0, Vector3(0, 2.5, 0))
	add_child(light)
	EventBus.hour_changed.connect(update)
	update(GameSession.world.hour)

func update(hour: float) -> void:
	light.visible = is_night(hour)
	(_glass.mesh as BoxMesh).material = Props.material(Color(1.0, 0.7, 0.35), 2.0 if light.visible else 0.0)
