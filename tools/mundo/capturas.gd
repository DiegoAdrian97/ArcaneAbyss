extends SceneTree
## Loads the region once and shoots several viewpoints, printing draw calls and triangles.
## tools/mundo/capturas.sh [frames] [name ...]

## name: [x, z, height above ground, yaw, pitch, hour]
const VIEWS := {
	"inicio": [-34.0, 158.0, 1.7, -57.0, -3.0, 17.8],
	"inicio_dia": [-34.0, 158.0, 1.7, -57.0, -3.0, 13.0],
	"calle": [-20.0, 143.0, 1.7, 0.0, -3.0, 9.5],
	"puerta_norte": [-20.0, 112.0, 1.7, -5.6, 1.0, 18.0],
	"plaza": [-9.0, 172.0, 3.5, 22.0, -6.0, 17.5],
	"plaza_noche": [-30.0, 133.0, 2.5, 200.0, -4.0, 21.5],
	"cruce": [22.0, 32.0, 2.0, 5.0, 3.0, 16.5],
	"puente": [-13.0, 88.0, 3.0, 12.0, -6.0, 8.5],
	"bosque": [-42.0, -8.0, 1.7, 55.0, -2.0, 11.0],
	"fractura": [-74.0, -22.0, 2.2, 58.0, 6.0, 19.0],
	"atalaya": [108.0, -4.0, 2.0, -125.0, 12.0, 17.0],
	"cripta": [7.0, -170.0, 1.8, -5.0, 12.0, 18.5],
	"campamento": [-137.0, -122.0, 2.0, 55.0, -5.0, 20.0],
	"mina": [88.0, 80.0, 2.0, -100.0, 0.0, 14.0],
	"mudo": [153.0, -138.0, 2.5, -52.0, 2.0, 7.5],
	"ermita": [164.0, 104.0, 4.0, -102.0, -8.0, 12.0],
	"salida": [-4.0, 205.0, 3.0, 185.0, 0.0, 15.0],
	"aerea": [-20.0, 215.0, 45.0, 0.0, -24.0, 15.0],
	"casa": [-48.0, 118.0, 3.0, 118.0, -10.0, 10.0],
}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var frames := int(args[0]) if args.size() > 0 else 8
	var wanted := args.slice(1)
	# calidad=<preset> measures a quality level.
	if wanted.size() > 0 and wanted[0].begins_with("calidad="):
		var quality := root.get_node(^"GfxQuality")
		quality.set(&"dynamic", false)
		quality.call(&"apply", wanted[0].get_slice("=", 1))
		wanted = wanted.slice(1)
	var region := (load("res://scenes/regions/valle.tscn") as PackedScene).instantiate() as Node3D
	region.set(&"hora", 16.0)
	var camera := Camera3D.new()
	camera.fov = 75.0
	camera.far = 900.0
	var first: Array = VIEWS[wanted[0] if not wanted.is_empty() else "puerta_norte"]
	root.add_child(camera)
	camera.position = Vector3(first[0], 30.0, first[1])
	camera.make_current()
	root.add_child(region)
	var atmosphere: Node = region.find_children("*", "Atmosphere", true, false)[0]
	var game := root.get_node(^"GameSession")
	for view: String in VIEWS:
		if not wanted.is_empty() and not wanted.has(view):
			continue
		var v: Array = VIEWS[view]
		camera.position = Vector3(v[0], float(region.call(&"height_at", v[0], v[1])) + float(v[2]), v[1])
		camera.rotation_degrees = Vector3(v[4], v[3], 0)
		atmosphere.set(&"avanzar_hora", false)
		atmosphere.set(&"hora", v[5])
		(game.get(&"world") as Object).set(&"hour", v[5])
		(root.get_node(^"EventBus") as Node).emit_signal(&"hour_changed", float(v[5]))
		for i in frames:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/home/claude/prev/valle/%s.png" % view)
		print("%s  draws=%d  tris=%d  vram=%dMB" % [view,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576])
	quit()
