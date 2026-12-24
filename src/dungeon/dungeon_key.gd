class_name DungeonKey
extends Interactable
## Llave de una puerta de la expedición: al tomarla activa el flag que la puerta espera.

var flag: StringName

func _setup() -> void:
	prompt = "Tomar la llave de hierro"
	use_sound = &"recoger"
	use_size = Vector3(0.8, 1.4, 0.8)
	if GameSession.flag(flag, false):
		enabled = false
		return
	for part: Array in [[Vector3(0.06, 0.06, 0.34), Vector3(0, 1.15, 0.05)], [Vector3(0.2, 0.2, 0.05), Vector3(0, 1.15, 0.24)],
			[Vector3(0.14, 0.05, 0.05), Vector3(0.07, 1.15, -0.1)]]:
		add_child(Props.box(part[0], Color(0.85, 0.66, 0.3), part[1], 1.6))
	add_child(Props.light(Color(1.0, 0.75, 0.35), 1.2, 3.0, Vector3(0, 1.4, 0)))

func _use(_player: Node) -> bool:
	GameSession.set_flag(flag, true)
	enabled = false
	for c in get_children():
		if not c is CollisionShape3D:
			c.queue_free()
	say("Tomaste la llave.", &"bien")
	return true
