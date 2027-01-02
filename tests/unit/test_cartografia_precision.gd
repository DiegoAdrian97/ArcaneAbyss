extends "res://tests/test_case.gd"

const Baker = preload("res://tools/mapa/map_baker.gd")


func test_cursor_y_marcadores_en_tres_escalas() -> void:
	var map := RegionMap.new()
	map.size = Vector2(1200, 800)
	var pixel := Vector2(713, 315)
	for point in [Vector2(-1648, 4044), Vector2(235, 3160), Vector2(0, 768)]:
		map.center_on(point)
		map.set_zoom(0.25)
		var target := map._target_at(pixel)
		for zoom in [0.25, 0.5, 1.0, 4.0, 0.25]:
			map.zoom_at(pixel, zoom)
			ok(map._target_at(pixel).distance_to(target) < 0.01, "Destino fijo bajo el cursor")
			ok(map._to_px(target).distance_to(pixel) < 0.05, "Marcador sin desplazamiento")
			map.marks.clear()
			map.marks.append({"quest": &"prueba", "pos": target})
			var selected: Array[StringName] = []
			map.quest_clicked.connect(func(id: StringName) -> void: selected.append(id), Object.CONNECT_ONE_SHOT)
			map.click(pixel)
			ok(selected.has(&"prueba"), "Misión bajo el cursor")
	map.free()


func test_bordes_y_capa_aerea() -> void:
	var map := RegionMap.new()
	map.size = Vector2(1024, 1024)
	map.center_on(Vector2.ZERO)
	eq(map._target_at(Vector2(-1, 10)), Vector2.INF, "Fuera del lienzo")
	map.center_on(RegionMap.LAND.end)
	eq(map._target_at(map.size * 0.5), Vector2.INF, "Fuera del continente")
	map._aloft = true
	map.center_on(Vector2.ZERO)
	map._sheets.append([null, Rect2(-32, -32, 64, 64)])
	eq(map._target_at(map.size * 0.5), Vector2.ZERO, "Dentro del Abismo")
	eq(map._target_at(Vector2(700, 512)), Vector2.INF, "No caer al continente")
	map.free()


func test_continente_encaja_en_256_capturas() -> void:
	var baker := Baker.new()
	var map := RegionMap.new()
	map.size = Vector2(1024, 1024)
	map.center_on(RegionMap.LAND.get_center())
	map.set_zoom(RegionMap.FAR)
	for z in 16:
		for x in 16:
			var area: Rect2 = baker.tile_area(x, z)
			eq(map._to_px(area.position), Vector2(x, z) * 64, "Origen de mosaico")
			eq(map._target_at(Vector2(x, z) * 64 + Vector2(32, 32)), area.get_center(), "Centro de mosaico")
	map.free()
	baker.free()


func test_captura_sin_preparar_y_entorno() -> void:
	var baker := Baker.new()
	eq(await baker.capture_tile(0, 0), ERR_UNCONFIGURED, "Captura sin escena")
	baker.setup(null)
	eq(baker.viewport.size, Vector2i(1024, 1024), "Resolución de captura")
	eq(baker.camera.projection, Camera3D.PROJECTION_ORTHOGONAL, "Proyección sin perspectiva")
	eq(baker.camera.size, Baker.TILE_METERS, "Cobertura")
	ok(baker.camera.far > Baker.CAMERA_HEIGHT, "Alcance del terreno")
	ok(not baker.camera.environment.fog_enabled and not baker.camera.environment.volumetric_fog_enabled, "Sin niebla")
	ok(not baker.camera.environment.glow_enabled, "Sin resplandor")
	baker.free()
