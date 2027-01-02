extends "res://tests/test_case.gd"

const Survey := preload("res://src/core/state/exploration.gd")


func test_estados_y_salto() -> void:
	var a := Survey.new()
	var zones := PackedByteArray()
	a.reveal(Vector2.ZERO, 100, zones)
	eq(a.state(Vector2(96, 0)), 2, "Explorado")
	eq(a.state(Vector2(104, 0)), 1, "Avistado")
	eq(a.state(Vector2(352, 0)), 0, "Oculto")
	var n := a.visited
	a.reveal(Vector2.ZERO, 100, zones)
	eq(a.visited, n, "Sin duplicados")
	a.reveal(Vector2(2000, 0), 100, zones)
	eq(a.state(Vector2(1000, 0)), 0, "Sin túnel al viajar")
	eq(a.state(Vector2.ZERO), 2, "Memoria permanente")
	a.reveal(Vector2(104, 0), 100, zones)
	eq(a.state(Vector2(104, 0)), 2, "Avistado pasa a explorado")
	eq(a.bits.size(), 1048576, "Dos bits por celda")


func test_bordes_detalle_y_limites() -> void:
	var a := Survey.new()
	a.reveal(Survey.ORIGIN, 100, PackedByteArray())
	ok(a.detail_at(0, 0, true), "Detalle del sector inicial")
	ok(a.detail_at(0, 0, false), "Detalle regional")
	ok(not a.detail_at(15, 15, true), "Sin detalle remoto")
	eq(a.state(Survey.LAND.end), 0, "Extremo excluido")
	a.reveal(Survey.LAND.end - Vector2.ONE, 120, PackedByteArray())
	ok(a.detail_at(15, 15, true), "Último mosaico")
	var sky := Survey.new()
	sky.reveal(Vector2.ZERO, 180, PackedByteArray(), 0, Rect2(-32, -32, 64, 64))
	eq(sky.visited, 256, "Abismo separado")
	eq(sky.percent(256), 100.0, "Abismo completo")


func test_radios_y_companeros() -> void:
	eq(Survey.radius(false, false, false), 100, "A pie")
	eq(Survey.radius(true, false, false), 120, "Montura")
	eq(Survey.radius(true, true, true), 180, "Volar no activa miradores")
	eq(Survey.radius(false, false, true), 350, "Observatorio")
	ok(Survey.nearby(Vector3.ZERO, Vector3(80, 0, 0), 600), "Compañero cercano")
	ok(not Survey.nearby(Vector3.ZERO, Vector3(81, 0, 0), 600), "Compañero lejano")
	ok(not Survey.nearby(Vector3(0, 590, 0), Vector3(0, 610, 0), 600), "Otra capa")


func test_regiones_y_guardado() -> void:
	var data := MundoData.new()
	data.zonas = PackedStringArray(["valle", "ciudad"])
	data.zona.resize(1024 * 1024)
	data.zona[0] = 1
	var a := Survey.new()
	a.reveal(Survey.ORIGIN, 100, data.zona)
	eq(a.region_percent(&"ciudad", data), 100.0, "Cuatro celdas de la región")
	var legacy := Survey.new()
	legacy.restore(Marshalls.raw_to_base64(a.bits.compress(FileAccess.COMPRESSION_ZSTD)))
	legacy.index_map(data.zona)
	eq(legacy.bits, a.bits, "Leer partidas de la primera versión de la niebla")
	eq(legacy.visited, a.visited, "Reconstruir contadores ausentes")
	var b := Survey.new()
	b.restore(a.encode())
	b.index_map(data.zona)
	eq(b.visited, a.visited, "Reconstruir contadores")
	eq(b.bits, a.bits, "Mapa exacto")
	eq(b.regions, a.regions, "Recuento por región")
	ok(b.detail_at(0, 0, true), "Recuperar detalle")
	ok(b.percent() > 0 and b.percent() < 1, "Progreso del continente")
	var c := Survey.new()
	c.restore(a.encode())
	data.zona.fill(0)
	c.index_map(data.zona)
	eq(c.regions[0], a.visited, "Recontar si cambian los límites del bioma")
	eq(c.regions[1], 0, "Sin porcentajes viejos")
	eq(c.bits, a.bits, "Conservar lo explorado después del rework")


func test_incremental_equivale_a_discos_completos() -> void:
	var a := Survey.new()
	var b := Survey.new()
	var i := 0
	for pos in [Vector2.ZERO, Vector2(4, 8), Vector2(40, -20), Vector2(44, -24), Vector2.ZERO]:
		var r: int = [100, 120, 180, 100, 350][i]
		a.reveal(pos, r, PackedByteArray())
		b.reveal(pos, r, PackedByteArray(), i)
		i += 1
	eq(a.bits, b.bits, "No dejar huecos al cambiar de radio o dirección")
	eq(a.visited, b.visited, "No sumar visitas repetidas")


func test_partidas_independientes_y_compatibilidad() -> void:
	var old := WorldState.from_dict({"shrines": {"activo": true}, "pois": {"mercado": true}})
	eq(old.surface_map.state(Vector2.ZERO), 0, "Sin inventar recorridos")
	ok(old.shrines.has(&"activo") and old.pois.has(&"mercado"), "Conservar hitos antiguos")
	var original := GameSession.world
	original.surface_map.reveal(Vector2.ZERO, 100, PackedByteArray())
	var json: Dictionary = JSON.parse_string(JSON.stringify(SaveService.snapshot()))
	var copy := WorldState.from_dict(json.world)
	eq(copy.surface_map.state(Vector2.ZERO), 2, "Recorrido guardado")
	eq(copy.sky_map.state(Vector2.ZERO), 0, "Sin contaminar el Abismo")
	eq(old.surface_map.state(Vector2.ZERO), 0, "Sin contaminar otra partida")
	copy.surface_map.reveal(Vector2(1000, 0), 100, PackedByteArray())
	eq(original.surface_map.state(Vector2(1000, 0)), 0, "Sin compartir memoria")


func test_herramientas_y_niebla() -> void:
	var world := World.new()
	ok(not world.map_preview(), "Sin herramientas en sesión normal")
	ok(not world.teleport_to_map(Vector2.ZERO), "Sin salto libre")
	world.free()
	var fog: Shader = preload("res://assets/shaders/map_fog.gdshader")
	ok(fog.get_shader_uniform_list().any(func(u: Dictionary) -> bool: return u.name == "survey"), "Máscara en el shader")
