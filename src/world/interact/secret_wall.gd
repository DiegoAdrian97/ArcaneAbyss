class_name SecretWall
extends Interactable
## Pared ilusoria: tocarla la disuelve y revela lo que esconde.

@export var reveals: Array[NodePath] = []
@export var size: Vector3 = Vector3(2.0, 2.6, 0.3)

func _setup() -> void:
	prompt = "Tocar la pared"
	use_sound = &"puerta_piedra"
	use_size = size + Vector3(0.1, 0.0, 0.2)
	enabled = not is_done()
	if is_done():
		return
	add_child(Props.solid(size))
	add_child(Props.model("muro", size, Color(0.32, 0.31, 0.33)))

func _use(_player: Node) -> bool:
	if is_done():
		return false
	mark_done()
	enabled = false
	for c in get_children():
		if not c is CollisionShape3D:
			c.queue_free()
	GameSession.world.pois[uid] = true
	vfx(Color(0.5, 0.4, 0.8), 40, 1.2)
	say("Descubriste un secreto.", &"bien")
	for p in reveals:
		var n := get_node_or_null(p)
		if n and n.has_method(&"reveal"):
			n.call(&"reveal")
	return true
