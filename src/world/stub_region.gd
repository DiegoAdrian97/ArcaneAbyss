class_name StubRegion
extends Node3D
## Región provisoria (piso plano) mientras no exista scenes/regions/<id>.tscn.

var region_id: StringName = &"valle"

func _ready() -> void:
	var floor_body := Props.solid(Vector3(120, 1, 120))
	floor_body.position.y = -1.0
	floor_body.add_child(Props.box(Vector3(120, 1, 120), Color(0.18, 0.17, 0.15), Vector3(0, 0.5, 0)))
	add_child(floor_body)

func entry(_id: StringName) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(0, 0.1, 0))

func height_at(_x: float, _z: float) -> float:
	return 0.0
