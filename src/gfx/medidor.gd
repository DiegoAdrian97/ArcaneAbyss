class_name Medidor
extends Node
## Medición en la PC real: ArcaneAbyss.exe -- --medir[=ruta.txt]. Recorre valle, cripta y combate con cada preset
## y escribe FPS, ms de GPU/CPU, RAM y VRAM. No toca partidas (ranura 0 no se guarda).

const VISTAS := {"plaza": [-9.0, 172.0, 22.0, 17.5], "aldea_noche": [-30.0, 133.0, 200.0, 21.5], "cruce": [22.0, 32.0, 5.0, 16.5],
	"bosque": [-42.0, -8.0, 55.0, 11.0], "fractura": [-74.0, -22.0, 58.0, 19.0], "cripta_ext": [7.0, -165.0, -5.0, 18.5]}
## Zonas jugables por región: [nombre, x, z (de la región), giro en grados]. Las que no figuran se miden en su entrada.
const ZONAS := {
	"valle": [["aldea", -24.0, 154.0, 90.0], ["bosque", -42.0, -8.0, 55.0], ["fractura", -74.0, -22.0, 58.0]],
	"ciudad": [["plaza", 0.0, -28.0, 180.0], ["comercios", 45.0, 0.0, -90.0], ["vidrieras", -45.0, 0.0, 90.0],
		["puerta_norte", 0.0, -98.0, 0.0], ["puerta_oeste", -98.0, 0.0, 90.0], ["puerta_este", 98.0, 0.0, -90.0]],
}
const UMBRAL := 0.05 ## menos que esto es ruido de la medición
const HECHIZOS := [[&"fuego", &"proyectil", &"explosion"], [&"hielo", &"area", &"encadenamiento"],
	[&"electricidad", &"rayo", &"encadenamiento"], [&"gravedad", &"area", &"explosion"], [&"fuego", &"area", &"persistencia"]]
var salida := "user://rendimiento.txt"
var texto := PackedStringArray()
var cartel := Label.new()

static func pedido() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--medir"):
			return a.get_slice("=", 1) if "=" in a else "user://rendimiento.txt"
	return ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var capa := CanvasLayer.new()
	capa.layer = 120
	cartel.position = Vector2(24, 24)
	cartel.add_theme_font_size_override(&"font_size", 26)
	cartel.add_theme_color_override(&"font_outline_color", Color.BLACK)
	cartel.add_theme_constant_override(&"outline_size", 8)
	capa.add_child(cartel)
	add_child(capa)
	_correr()

func _anotar(s: String) -> void:
	texto.append(s)
	print(s)
	var f := FileAccess.open(salida, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(texto) + "\n")

func _correr() -> void:
	GameSession.new_game(0, "Medición", &"normal")
	_anotar("Arcane: Abyss %s · Godot %s · %s" % [ProjectSettings.get_setting("application/config/version"), Engine.get_version_info().string, Time.get_datetime_string_from_system(false, true)])
	_anotar("GPU: %s (%s) · CPU: %s ×%d · RAM %d MB · pantalla %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(),
		OS.get_processor_name(), OS.get_processor_count(), OS.get_memory_info().physical / 1048576, DisplayServer.screen_get_size()])
	_anotar("Calidad elegida sola: %s" % GfxQuality.detect())
	var t := Time.get_ticks_msec()
	await SceneRouter.start_game(0)
	World.current.player.combatant.benchmark_protected = true
	_anotar("Carga del valle: %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	EventBus.combat_state_changed.emit(false)
	await _settle_world()
	if OS.get_cmdline_user_args().has("--vuelo"):
		await _flight()
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--solo-cruce"):
		await _cruce()
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--solo-desglose"):
		await _desglose(1.0)
		get_tree().quit()
		return
	for q: String in (["mac", "bajo", "medio"] if OS.get_name() == "macOS" else ["alto", "ultra", "medio", "bajo"]):
		await _pasada(q, false)
	await _pasada("auto", true)
	_anotar("\n== regiones (automática)")
	for region: RegionDefinition in Continent.built():
		if not World.current.continent.regions.has(region.id):
			_anotar("Sin cargar " + region.id)
			continue
		World.current.level_root = World.current.continent.regions[region.id]
		World.current.enter_region(region.id)
		var land := World.current.level_root as Region
		var hero := World.current.player
		var zonas: Array = ZONAS.get(String(region.id), [])
		for zona: Array in zonas if not zonas.is_empty() else [["inicio"]]:
			if zona.size() > 1:
				var at := land.global_position + Vector3(zona[1], 0, zona[2])
				at.y = land.height_at(at.x, at.z) + 0.1
				hero.global_position = at
				hero.look_yaw = deg_to_rad(zona[3])
			else:
				hero.global_position = land.entry(&"inicio").origin + Vector3.UP * 0.1
				hero.look_yaw = 0
			hero.velocity = Vector3.ZERO
			hero.reset_physics_interpolation()
			GameSession.world.hour = 13
			cartel.text = "Midiendo %s · %s" % [region.display_name, zona[0]]
			await _quieto()
			create_tween().tween_property(hero, "look_yaw", hero.look_yaw + TAU, 6.0)
			_fila("%s %s" % [region.id, zona[0]], await GfxQuality.benchmark(6.0))
	for id: StringName in Mundo.centros():
		if Sector.MANO.has(id):
			continue
		var gate := Mundo.puerta(id)
		World.current.level_root = await World.current.continent.mundo.alrededor(gate)
		World.current.enter_region(id)
		World.current.player.place(Transform3D(Basis.IDENTITY, gate + Vector3.UP * 0.2))
		cartel.text = "Midiendo %s" % id
		await _quieto()
		create_tween().tween_property(World.current.player, "look_yaw", World.current.player.look_yaw + TAU, 6.0)
		_fila("%s mundo abierto" % id, await GfxQuality.benchmark(6.0))
	World.current.level_root = World.current.continent.regions[&"valle"]
	World.current.enter_region(&"valle")
	_ubicar("bosque")
	await _cripta()
	await _estratos()
	await _desglose(3.0)
	await _cruce()
	_comparar()
	_anotar("FIN")
	cartel.text = "Listo. Informe: " + ProjectSettings.globalize_path(salida)
	await get_tree().create_timer(4.0).timeout
	get_tree().quit()

func _libre(q: String, dinamica: bool) -> void:
	GfxQuality.dynamic = dinamica
	GfxQuality.apply(q)
	Engine.max_fps = 60 if dinamica else 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

func _ubicar(v: String) -> void:
	var d: Array = VISTAS[v]
	GameSession.world.hour = d[3]
	var p := World.current.player
	p.global_position = Vector3(d[0], World.current.level_root.call(&"height_at", d[0], d[1]) + 0.1, d[1])
	p.velocity = Vector3.ZERO
	p.reset_physics_interpolation()
	p.look_yaw = deg_to_rad(d[2])
	p.look_pitch = 0.0

## Separar la carga inicial y el armado de la región vecina de los FPS sostenidos.
func _settle_world() -> void:
	var continent := World.current.continent
	if not is_instance_valid(continent):
		return
	var expected := Continent.built().size()
	var start := Time.get_ticks_msec()
	cartel.text = "Estabilizando el mundo abierto"
	while continent.regions.size() < expected and Time.get_ticks_msec() - start < 180000:
		await get_tree().process_frame
	_anotar("Regiones listas %d/%d en %.1f s adicionales" % [continent.regions.size(), expected, (Time.get_ticks_msec() - start) / 1000.0])

	if continent.regions.size() < expected:
		_anotar("AVISO: carga incompleta. No comparar estos FPS con una prueba estabilizada.")

## Hasta que no quede nada por llegar ni por irse: si no, se miden los FPS de la carga y no los de la zona.
func _quieto() -> void:
	var land := World.current.continent
	var start := Time.get_ticks_msec()
	var calm := Time.get_ticks_msec()
	while Time.get_ticks_msec() - calm < 2000 and Time.get_ticks_msec() - start < 60000:
		await get_tree().process_frame
		if land._busy or land.mundo._ocupado:
			calm = Time.get_ticks_msec()

## Corriendo por el mundo mientras zonas y sectores entran y salen, como al jugar: acá se ven los tirones.
const RUTA: Array[Vector2] = [Vector2(0, 340), Vector2(-900, -300), Vector2(-1500, 200)]
const PASO := 14.0 ## m/s
const TIRON := 50.0 ## ms

func _cruce() -> void:
	_anotar("\n== cruce de zonas (corriendo)")
	var land := World.current.continent
	land.release_far = true
	_libre("alto", false)
	var hero := World.current.player
	World.current.level_root = land.regions[&"valle"]
	World.current.enter_region(&"valle")
	hero.global_position = Vector3(RUTA[0].x, World.ground_y(Vector3(RUTA[0].x, 0, RUTA[0].y)) + 0.1, RUTA[0].y)
	await _quieto()
	cartel.text = "Midiendo cruce de zonas"
	var hitches := PackedStringArray()
	var last := [Time.get_ticks_usec(), _pipelines()]
	var watch := func() -> void:
		var now := Time.get_ticks_usec()
		var ms: float = (now - last[0]) / 1000.0
		var made := _pipelines()
		if ms > TIRON:
			hitches.append("%.0f ms en (%d, %d) · zona %s · sector %s · shaders nuevos %d" % [ms, hero.global_position.x, hero.global_position.z,
				"entrando o saliendo" if land._busy else "quieta", "entrando o saliendo" if land.mundo._ocupado else "quieto", made - int(last[1])])
		last[0] = now
		last[1] = made
	get_tree().process_frame.connect(watch)
	for i in range(1, RUTA.size()):
		var from := RUTA[i - 1]
		var to := RUTA[i]
		var way := (to - from).normalized() * PASO
		hero.look_yaw = atan2(-way.x, -way.y)
		var time := from.distance_to(to) / PASO
		create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_method(func(k: float) -> void:
			var q := from.lerp(to, k)
			hero.global_position = Vector3(q.x, World.ground_y(Vector3(q.x, 0, q.y)) + 0.05, q.y)
			hero.velocity = Vector3(way.x, 0, way.y), 0.0, 1.0, time)
		_fila("tramo %d" % i, await GfxQuality.benchmark(time))
	get_tree().process_frame.disconnect(watch)
	_anotar("Tirones de más de %d ms: %d" % [TIRON, hitches.size()])
	for h in hitches:
		_anotar("  " + h)

static func _pipelines() -> int:
	var n := 0
	for m in [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE,
			Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]:
		n += int(Performance.get_monitor(m))
	return n

func _desglose(segundos: float) -> void:
	if World.current.level_root == null or not World.current.level_root.has_method(&"height_at"):
		await SceneRouter.goto_region(&"valle")
	World.current.player.combatant.benchmark_protected = true
	await _settle_world()
	_libre("alto", false)
	var raiz := World.current.level_root
	var aire := raiz.find_children("*", "Atmosphere", true, false)[0] as Atmosphere
	var arboles := raiz.find_children("*", "Vegetation", true, false)
	var pasto := raiz.find_children("*", "GrassField", true, false)
	var ver := func(lista: Array, on: bool) -> void:
		for n: Node3D in lista:
			n.visible = on
	var sombra := func(on: bool) -> void:
		aire.sun.shadow_enabled = on
		aire.moon.shadow_enabled = on
	# Aislar el costo de simular enemigos manteniendo visibles sus modelos.
	var saved: Dictionary = {}
	var simulation := func(on: bool) -> void:
		if on:
			for unit: Variant in saved:
				if is_instance_valid(unit):
					unit.process_mode = saved[unit][0]
					if unit.nav:
						unit.nav.avoidance_enabled = saved[unit][1]
			saved.clear()
			return
		for n: Node in get_tree().get_nodes_in_group(&"enemies"):
			var unit := n as Enemy
			if unit == null:
				continue
			saved[unit] = [unit.process_mode, unit.nav != null and unit.nav.avoidance_enabled]
			unit.process_mode = Node.PROCESS_MODE_DISABLED
			if unit.nav:
				unit.nav.avoidance_enabled = false
	var pruebas := {
		"todo": [func() -> void: pass, func() -> void: pass],
		"sin simulación enemiga": [simulation.bind(false), simulation.bind(true)],
		"sin sombras": [sombra.bind(false), sombra.bind(true)],
		"sin arboles": [ver.bind(arboles, false), ver.bind(arboles, true)],
		"sin impostores": [func() -> void: get_tree().call_group(TreeImpostor.GROUP, &"use_impostors", false),
			func() -> void: get_tree().call_group(TreeImpostor.GROUP, &"use_impostors", true)],
		"sin pasto": [ver.bind(pasto, false), ver.bind(pasto, true)],
		"sin ssao": [func() -> void: aire.env.ssao_enabled = false, func() -> void: aire.env.ssao_enabled = true],
		"sin volumetrica": [func() -> void: aire.env.volumetric_fog_enabled = false, func() -> void: aire.env.volumetric_fog_enabled = true],
		"sin rayos de sol": [func() -> void: aire._rayos.layers = 0, func() -> void: aire._rayos.layers = RayosSol.CAPA],
		"sin reflejos en pantalla": [func() -> void: aire.env.ssr_enabled = false, func() -> void: aire.env.ssr_enabled = true],
		"sin espejo del agua": [func() -> void: GfxQuality._values["reflejo"] = 0.0, func() -> void: GfxQuality._values["reflejo"] = GfxQuality.PRESETS["alto"]["reflejo"]],
		"sin fsr2": [func() -> void: get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR, func() -> void: get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2],
	}
	for v: String in ["bosque", "fractura"]:
		_anotar("\n== desglose %s (alto)" % v)
		var listas := Vegetation.SPECIES.keys().filter(func(s: String) -> bool: return TreeImpostor.mesh_of(s) != null)
		_anotar("Impostores listos: %d especies" % listas.size())
		_ubicar(v)
		await get_tree().create_timer(4.0).timeout
		aire.set_process(false) # si no, vuelve a prender la sombra de la luna en cada cuadro
		for k: String in pruebas:
			cartel.text = "Desglose %s · %s" % [v, k]
			(pruebas[k][0] as Callable).call()
			await get_tree().create_timer(1.6).timeout
			_fila(k, await GfxQuality.benchmark(segundos))
			(pruebas[k][1] as Callable).call()
		aire.set_process(true)
	# Ultra enciende lo más caro: cuánto cuesta cada cosa.
	_anotar("\n== desglose ultra (bosque)")
	_ubicar("bosque")
	_libre("ultra", false)
	await get_tree().create_timer(4.0).timeout
	for k: String in ["todo", "sdfgi", "ssil", "ssr", "volumetric_fog", "ssao", "sol blando", "espejo"]:
		cartel.text = "Desglose ultra · " + k
		match k:
			"todo": pass
			"sol blando": aire.sun.light_angular_distance = 0.0
			"espejo": GfxQuality._values["reflejo"] = 0.0
			_: aire.env.set(k + "_enabled", false)
		await get_tree().create_timer(1.6).timeout
		_fila(k if k == "todo" else "sin " + k, await GfxQuality.benchmark(segundos))
		GfxQuality.apply("ultra")

func _pasada(q: String, dinamica: bool) -> void:
	_anotar("\n== %s%s" % [q, " (resolución dinámica, tope 60)" if dinamica else " (sin tope)"])
	_libre(q, dinamica)
	for v: String in VISTAS:
		cartel.text = "Midiendo %s · %s" % [q, v]
		_ubicar(v)
		var p := World.current.player
		await get_tree().create_timer(4.0).timeout
		create_tween().tween_method(func(a: float) -> void: p.look_yaw = a, p.look_yaw, p.look_yaw + PI * 0.6, 4.0)
		_fila(v, await GfxQuality.benchmark(4.0))

func _cripta() -> void:
	cartel.text = "Midiendo cripta y combate"
	await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": 7, &"stratum": 0, &"depth": 1, &"modifiers": []})
	World.current.player.combatant.benchmark_protected = true
	_anotar("\n== cripta y combate")
	for q: String in ["alto", "auto"]:
		_libre(q, q == "auto")
		await get_tree().create_timer(2.0).timeout
		_fila("cripta " + q, await GfxQuality.benchmark(4.0))
		var p := World.current.player
		var frente: Vector3 = -Basis(Vector3.UP, p.look_yaw).z
		p.combatant.refill()
		for i in 5:
			EnemyFactory.spawn([&"acechador", &"esbirro_oseo", &"hechicero", &"guardian", &"espectro"][i], 1,
				p.global_position + frente * (5.0 + i) + Vector3(i - 2.0, 0.2, 0), {})
		p.caster.free_mode = true
		var fin := Time.get_ticks_msec() + 8000
		_lanzar(p, fin)
		_fila("combate " + q, await GfxQuality.benchmark(8.0))

## Una sala (la de entrada) por estrato del Abismo.
func _estratos() -> void:
	_anotar("\n== mazmorras por estrato")
	for def: StratumDefinition in Database.all(&"stratum"):
		cartel.text = "Midiendo estrato %d" % def.index
		await SceneRouter.goto_dungeon({&"id": &"abismo", &"active": true, &"seed": 7, &"stratum": def.index,
			&"stratum_id": def.id, &"depth": 1, &"modifiers": []})
		World.current.player.combatant.benchmark_protected = true
		_libre("alto", false)
		await get_tree().create_timer(3.0).timeout
		var hero := World.current.player
		create_tween().tween_property(hero, "look_yaw", hero.look_yaw + TAU, 4.0)
		_fila("estrato %d" % def.index, await GfxQuality.benchmark(4.0))

func _comparar() -> void:
	var version: String = ProjectSettings.get_setting("application/config/version")
	var old := anterior(salida.get_base_dir(), version)
	_anotar("\n== comparación con la versión anterior")
	if old == "":
		_anotar("Sin informe de una versión anterior en " + ProjectSettings.globalize_path(salida.get_base_dir()))
		return
	var antes := FileAccess.get_file_as_string(old)
	_anotar("Contra %s (versión %s). SUBIÓ o BAJÓ: cambio de más del %d %%." % [old.get_file(), version_de(antes), roundi(UMBRAL * 100)])
	for line in comparar(antes, "\n".join(texto)):
		_anotar(line)

static func version_de(informe: String) -> String:
	var found := RegEx.create_from_string("Arcane: Abyss ([0-9.]+)").search(informe)
	return found.get_string(1) if found else ""

static func _numero(version: String) -> int:
	var n := 0
	for i in 3:
		n = n * 1000 + (int(version.get_slice(".", i)) if i < version.get_slice_count(".") else 0)
	return n

## El informe completo más nuevo de la mayor versión menor que `version`. "" si no hay.
static func anterior(dir: String, version: String) -> String:
	var best := ""
	var best_key := Vector2i(-1, -1)
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() != "txt":
			continue
		var path := dir.path_join(file)
		var data := FileAccess.get_file_as_string(path)
		var v := version_de(data)
		if v == "" or _numero(v) >= _numero(version) or not data.strip_edges().ends_with("FIN"):
			continue
		var key := Vector2i(_numero(v), FileAccess.get_modified_time(path))
		if key > best_key:
			best = path
			best_key = key
	return best

## {"sección / escena": {fps, bajo, vram, ram}}. Los informes viejos no traen RAM por fila (-1).
static func leer(informe: String) -> Dictionary:
	var row := RegEx.create_from_string("^(.+?)\\s+([0-9.]+) fps.*?peor 1%\\s+([0-9.]+)")
	var vram := RegEx.create_from_string("VRAM (\\d+) MB")
	var ram := RegEx.create_from_string("RAM usada (\\d+) MB")
	var out := {}
	var section := ""
	for line in informe.split("\n"):
		if line.begins_with("== "):
			section = line.substr(3).get_slice(" (", 0).strip_edges()
			continue
		var m := row.search(line)
		if m == null or section == "":
			continue
		var v := vram.search(line)
		var r := ram.search(line)
		out["%s / %s" % [section, m.get_string(1).strip_edges()]] = {"fps": float(m.get_string(2)), "bajo": float(m.get_string(3)),
			"vram": float(v.get_string(1)) if v else -1.0, "ram": float(r.get_string(1)) if r else -1.0}
	return out

static func marca(antes: float, ahora: float) -> String:
	if antes <= 0.0 or ahora < 0.0:
		return "s/d"
	var change := (ahora - antes) / antes
	return "SUBIÓ" if change > UMBRAL else ("BAJÓ" if change < -UMBRAL else "igual")

static func comparar(antes: String, ahora: String) -> PackedStringArray:
	var old := leer(antes)
	var new := leer(ahora)
	var out := PackedStringArray(["%-34s | %-22s | %-22s | %-24s | %-24s" % ["escena", "fps", "1 % bajo", "RAM MB", "VRAM MB"]])
	for key: String in new:
		if not old.has(key):
			continue
		var cells: Array = [key]
		for what: String in ["fps", "bajo", "ram", "vram"]:
			var a: float = old[key][what]
			var b: float = new[key][what]
			cells.append("%s → %s %s" % [str(roundi(a)) if a >= 0.0 else "-", str(roundi(b)) if b >= 0.0 else "-", marca(a, b)])
		out.append("%-34s | %-22s | %-22s | %-24s | %-24s" % cells)
	if out.size() == 1:
		out.append("Ninguna escena en común.")
	return out

func _lanzar(p: Player, fin: int) -> void:
	var i := 0
	while Time.get_ticks_msec() < fin:
		var h: Array = HECHIZOS[i % HECHIZOS.size()]
		var dir := -(Basis.from_euler(Vector3(p.look_pitch, p.look_yaw, 0)).z)
		p.caster.cast(SpellFactory.build(h[0], h[1], h[2], p.combatant), p.global_position + Vector3.UP * 1.5 + dir * 0.6, dir)
		i += 1
		await get_tree().create_timer(0.45).timeout

func _fila(nombre: String, r: Dictionary) -> void:
	if World.current.player.dead:
		_anotar("MEDICIÓN INVÁLIDA por muerte en " + nombre)
		get_tree().quit(1)
		return
	var asleep := 0
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := n as Enemy
		if enemy and enemy.sleep_since >= 0.0:
			asleep += 1
	_anotar("Patrullas suspendidas %d · proyectiles activos %d" % [asleep,get_tree().get_node_count_in_group(&"spell_projectiles")])
	_anotar("Enemigos cargados %d · límite de shader %d" % [get_tree().get_node_count_in_group(&"enemies"), ProjectSettings.get_setting("rendering/limits/global_shader_variables/buffer_size")])
	_anotar("%-16s %6.1f fps · peor 1%% %6.1f · GPU %5.1f ms · CPU %4.1f ms · escala %.2f · dibujos %d · %.2f M tris · VRAM %d MB · RAM usada %d MB · mínimo %.1f fps · %s" % [nombre,
		r.avg_fps, r.low_1_fps, r.gpu_ms, r.cpu_ms, r.escala, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, ram_usada(), r.min_fps, memoria()])

## En Windows `available` cuenta también el archivo de paginación y daba memoria usada negativa.
static func ram_usada() -> int:
	var ram := OS.get_memory_info()
	return (int(ram.physical) - int(ram.free if OS.get_name() == "Windows" else ram.available)) / 1048576

## El contador del motor solo existe en builds de depuración; en el juego instalado, lo que sí informa.
static func memoria() -> String:
	var motor := OS.get_static_memory_usage()
	if motor > 0:
		return "memoria motor %.1f MB" % (motor / 1048576.0)
	var ram := OS.get_memory_info()
	return "texturas %d MB · buffers %d MB · RAM libre %d MB" % [
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576,
		int(ram.available) / 1048576]

func _flight() -> void:
	var p := World.current.player
	_libre("medio",false)
	_ubicar("bosque")
	p.global_position.y += 65.0
	GameSession.set_in_combat(false)
	p.riding.mount(&"grifo")
	p.riding.flying = true
	p.look_pitch = -0.62
	p.reset_physics_interpolation()
	cartel.text = "Validando vuelo"
	for hour in [12,23]:
		GameSession.world.hour = hour
		for sky: Atmosphere in get_tree().get_nodes_in_group(&"atmosfera"):
			sky.hora = hour
			sky.avanzar_hora = false
		await get_tree().create_timer(5.0).timeout
		if not p.riding.active() or not p.riding.flying:
			_anotar("ERROR: grifo sin vuelo")
			return
		_anotar("Grifo a %.1f m sobre terreno · %s"%[p.global_position.y-World.ground_y(p.global_position),get_viewport().get_visible_rect().size])
		get_viewport().get_texture().get_image().save_png(salida+"-%d.png"%hour)
		create_tween().tween_property(p,"look_yaw",p.look_yaw+TAU,6.0)
		_fila("grifo %d h"%hour,await GfxQuality.benchmark(6.0))
	_anotar("FIN")
