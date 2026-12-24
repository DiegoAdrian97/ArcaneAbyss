extends SceneTree
## Captura: gd shot <escena> <salida.png> [frames] [WxH] [cam=x,y,z,yaw,pitch[,fov]] [nombre=valor …]
## Los pares nombre=valor se asignan a propiedades de la raíz antes de entrar al árbol.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var node: Node = (load(a[0]) as PackedScene).instantiate()
	var cam := PackedFloat64Array()
	for s: String in a.slice(3):
		var kv := s.split("=", true, 1)
		if kv[0] == "cam":
			cam = kv[1].split_floats(",")
		else:
			node.set(kv[0], str_to_var(kv[1]) if str_to_var(kv[1]) != null else kv[1])
	root.add_child(node)
	if cam.size() >= 5:
		var c := Camera3D.new()
		c.fov = cam[5] if cam.size() > 5 else 75.0
		root.add_child(c)
		c.global_position = Vector3(cam[0], cam[1], cam[2])
		c.rotation_degrees = Vector3(cam[4], cam[3], 0)
		c.make_current()
	for i in int(a[2]):
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[1])
	print("captura ", a[1])
	quit()
