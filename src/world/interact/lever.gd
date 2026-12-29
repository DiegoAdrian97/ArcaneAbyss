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
	Props.add_mesh(self, "palanca_base")
	_handle = Node3D.new()
	_handle.position = Vector3(0, 0.7, 0)
	Props.add_mesh(_handle, "palanca_mango")
	_handle.rotation.x = 0.7 if is_done() else -0.7
	add_child(_handle)
	enabled = not is_done()

func _use(_player: Node) -> bool:
	if is_done():
		return false
	mark_done()
	enabled = false
	if is_inside_tree():
		Props.play_clip(self, &"palanca", func(k: float) -> void: _handle.rotation.x = lerpf(-0.7, 0.7, k))
	else:
		_handle.rotation.x = 0.7
	var door := get_node_or_null(target) as ShortcutDoor
	if door:
		door.open()
	for p in reveals:
		var n := get_node_or_null(p)
		if n and n.has_method(&"reveal"):
			n.call(&"reveal")
	return true
