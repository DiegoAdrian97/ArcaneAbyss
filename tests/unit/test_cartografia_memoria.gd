extends "res://tests/test_case.gd"

const Tiles = preload("res://src/ui/map_tiles.gd")


func test_limite_y_desalojo() -> void:
	var tiles := Tiles.new()
	var keep: Dictionary[String, Texture2D] = {}
	var tex := GradientTexture1D.new()
	for i in 26:
		tiles._visible[Tiles.SECTORS % [i % 16, i / 16]] = tex
	tiles._retain(keep)
	eq(tiles._recent.size(), 24, "Conservar como máximo 24 detalles")
	ok(not tiles._recent.has(Tiles.SECTORS % [0, 0]), "Desalojar la más antigua")
	tiles._pending[Tiles.REGIONS % [0, 0]] = true
	tiles._trim()
	eq(tiles._recent.size(), 23, "Reservar lugar para las peticiones")
	tiles._clear()
	eq(tiles._recent_bytes, 0, "Liberar caché")
	eq(tiles._pending.size(), 1, "Drenar incluso al cerrar")


func test_presupuesto_regional() -> void:
	var tiles := Tiles.new()
	var keep: Dictionary[String, Texture2D] = {}
	for i in 16:
		tiles._visible[Tiles.REGIONS % [i % 4, i / 4]] = GradientTexture1D.new()
	tiles._retain(keep)
	ok(tiles._recent_bytes <= tiles.DETAIL_BUDGET, "Respetar presupuesto por bytes")
	ok(tiles._recent.size() > 0 and tiles._recent.size() < 16, "Recortar mapas grandes")


func test_cierre_con_carga_pendiente() -> void:
	var tiles := Tiles.new()
	var canvas := Control.new()
	tree.root.add_child(canvas)
	canvas.size = Vector2(1920, 1080)
	tiles.paint(canvas, Rect2(0, 0, 8192, 8192), Vector2(4096, 4096), 2.0)
	ok(tiles._pending.size() > 0 and tiles._pending.size() <= 3, "Limitar peticiones")
	canvas.hide()
	eq(tiles._waiting.size(), 0, "Descartar solicitudes al ocultar")
	canvas.free()
	var deadline := Time.get_ticks_msec() + 15000
	while tiles._polling and Time.get_ticks_msec() < deadline:
		await tree.process_frame
	ok(tiles._pending.is_empty(), "Cada petición se recoge una vez")
	ok(tiles._visible.is_empty() and tiles._recent.is_empty(), "Sin texturas retenidas")


func test_continente_asincrono() -> void:
	var tiles := Tiles.new()
	var loaded: Array[Texture2D] = []
	tiles.background_loaded.connect(func(tex: Texture2D) -> void: loaded.append(tex))
	await tiles.request_background(tree)
	eq(loaded.size(), 1, "Una entrega por solicitud")
	ok(loaded[0] != null and loaded[0].get_size() == Vector2(4096, 4096), "Continente real")
