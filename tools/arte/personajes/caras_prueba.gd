extends SceneTree
## Hoja de prueba de las caras, con el mismo Rostro que usa el juego:
##   caras_prueba.sh salida.png cuerpo:cara:pelo:barba:color[:canas][:sin] ...
## Una fila por persona: frente, tres cuartos, perfil, espalda y de cerca.

const CELDA := Vector2i(380, 440)
const VISTAS := [[0.0, false], [38.0, false], [90.0, false], [180.0, false], [18.0, true]]

var env := Environment.new()
var sol := DirectionalLight3D.new()
var cam := Camera3D.new()

func _foto(at: Vector3, cerca: bool) -> Image:
	cam.fov = 34.0 if cerca else 40.0
	cam.position = at + Vector3(0, 0.0, -0.55 if cerca else -1.15)
	cam.rotation_degrees = Vector3(0, 180, 0)
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = CELDA
	root.msaa_3d = Viewport.MSAA_4X
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.47, 0.52)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.72)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 8.0
	sol.shadow_normal_bias = 1.0
	sol.shadow_bias = 0.03
	sol.rotation_degrees = Vector3(-42, 180 - 32, 0)
	sol.light_color = Color(1.0, 0.95, 0.88)
	sol.light_energy = 1.25
	root.add_child(sol)
	cam.near = 0.02
	root.add_child(cam)
	cam.make_current()
	var gente := a.slice(1)
	var hoja := Image.create(CELDA.x * VISTAS.size(), CELDA.y * gente.size(), false, Image.FORMAT_RGB8)
	for f in gente.size():
		var d := gente[f].split(":")
		var aspecto := {&"cara": StringName(d[1]), &"pelo": StringName(d[2]), &"barba": StringName(d[3]), &"color": StringName(d[4])}
		aspecto[&"canas"] = float(d[5]) if d.size() > 5 else 0.0
		aspecto[&"sombrero"] = d.size() < 7
		var p: Node3D
		if d[0] == "jugador":
			p = PlayerBody.new()
			(p as PlayerBody).set_look(aspecto)
			root.add_child(p)
		else:
			p = (load("res://assets/models/chars/%s.tscn" % d[0]) as PackedScene).instantiate() as Node3D
			root.add_child(p)
			Rostro.dress_npc(p, StringName(d[0]), aspecto)
			(p.get_node("AnimationPlayer") as AnimationPlayer).play("idle")
		for i in 3:
			await process_frame
		var sk := p.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var at := (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head"))).origin + Vector3(0, 0.09, 0)
		at.x = 0.0
		for v in VISTAS.size():
			p.rotation_degrees.y = VISTAS[v][0]
			hoja.blit_rect(await _foto(at, VISTAS[v][1]), Rect2i(Vector2i.ZERO, CELDA), Vector2i(v * CELDA.x, f * CELDA.y))
		p.free()
	hoja.save_png(a[0])
	print("hoja ", a[0])
	quit()
