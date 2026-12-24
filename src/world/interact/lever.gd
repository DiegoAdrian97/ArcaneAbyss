class_name Lever
extends Interactable
## Abre un atajo y/o revela nodos con reveal().

@export var target: NodePath
@export var reveals: Array[NodePath] = []
var _handle: Node3D

func _setup() -> void:
	use_sound = &"palanca"
	prompt = "Accionar palanca"
	use_size = Vector3(0.8, 1.4, 0.8)
	add_child(Props.box(Vector3(0.4, 0.3, 0.3), Color(0.3, 0.3, 0.32), Vector3(0, 0.6, 0)))
	_handle = Node3D.new()
	_handle.position = Vector3(0, 0.7, 0)
	_handle.add_child(Props.box(Vector3(0.08, 0.6, 0.08), Color(0.5, 0.35, 0.2), Vector3(0, 0.3, 0)))
	_handle.rotation.x = 0.7 if is_done() else -0.7
	add_child(_handle)
	enabled = not is_done()

func _use(_player: Node) -> bool:
	if is_done():
		return false
	mark_done()
	enabled = false
	_handle.rotation.x = 0.7
	var door := get_node_or_null(target) as ShortcutDoor
	if door:
		door.open()
	for p in reveals:
		var n := get_node_or_null(p)
		if n and n.has_method(&"reveal"):
			n.call(&"reveal")
	return true
