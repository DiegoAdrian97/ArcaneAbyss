extends "res://tests/test_case.gd"
const Atlas = preload("res://src/ui/map3d/atlas.gd")


func test_bordes() -> void:
	for spacing: int in Atlas.STEPS:
		var mesh := Atlas.grid(spacing)
		var n := 512 / spacing
		eq(mesh.surface_get_array_len(0), (n+1)*(n+1), "Cuadrícula completa")
		var v: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for z in n + 1:
			eq(v[z*(n+1)+n], v[z*(n+1)] + Vector3(512,0,0), "Bordes iguales")


func test_camara() -> void:
	var a := Atlas.new()
	var d := MundoData.new()
	d.alto.resize(2048*2048*2)
	var img := Image.create_empty(8,8,false,Image.FORMAT_RGB8)
	a.setup(d, ImageTexture.create_from_image(img))
	a.size = Vector2(1200,800)
	for angle in [20,55,90]:
		a.pitch = deg_to_rad(angle)
		a.yaw = 1.15
		a.sync(Vector2(20,30), 2.0)
		var p := Vector2(-25,82)
		ok(a.pick(a.project(p)).distance_to(p) < 0.02, "Cursor sobre el terreno")
		ok(a.patches.size() * 2 * (512 / a.step) ** 2 <= 500000, "Presupuesto")
	ok(a.ground.shader.get_shader_uniform_list().size() >= 3, "Shader de terreno")
	a.free()


func test_capas() -> void:
	var a := Atlas.new()
	var d := MundoData.new()
	d.alto.resize(2048 * 2048 * 2)
	d.agua.resize(1025 * 1025 * 2)
	d.agua.fill(20)
	var tex := ImageTexture.create_from_image(Image.create_empty(8,8,false,Image.FORMAT_R8))
	a.setup(d, tex)
	a.set_survey(tex, false)
	ok(not a.ground.get_shader_parameter("show_all"), "Sin revelar")
	var water := a.height(Vector2.ZERO)
	ok(is_equal_approx(water, d.agua_en(0,0)*1.5), "Solo superficie del agua")
	var sky := TerrainData.new()
	sky.size = 9
	sky.heights.resize(81)
	sky.heights.fill(12)
	a.set_sky(sky, Rect2(-4,-4,8,8))
	eq(a.height(Vector2.ZERO), 18.0, "Relieve propio del Abismo")
	a.free()


func test_escenario() -> void:
	var d := MundoData.new()
	d.alto.resize(2048*2048*2)
	d.agua.resize(1025*1025*2)
	var scene := Atlas.Scenery.new()
	scene.configure(d, {}, [["ruta", [[0,0],[12,12],[20,30]]]], func(_p: Vector2) -> bool: return false)
	scene.update_view(Vector2.ZERO,500.0,false)
	ok(scene.queue.is_empty(), "Sin detalle en lo desconocido")
	ok(scene.detail.shader.get_shader_uniform_list().size() >= 3, "Niebla también en edificios")
	ok(scene.get_child(-1) is MultiMeshInstance3D,"Senderos agrupados")
	scene.free()
