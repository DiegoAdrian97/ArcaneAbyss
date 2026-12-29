extends "res://tests/test_case.gd"
## Cordillera de Cristal: lugares, caminata, nada flotando, caminos, costura con la Ciudad y sus misiones de punta a punta.

const SCENE := "res://scenes/regions/cordillera.tscn"
const INTERACTS: Array[String] = ["cristal_1", "cristal_2", "cristal_3", "cristal_cantor_1", "cristal_cantor_2",
	"cristal_cantor_3", "diario_nieve", "nota_14", "nota_15", "nota_16", "gruta_pared", "secreto_lago", "secreto_mirador",
	"secreto_cuencos", "secreto_gruta", "secreto_caravana", "secreto_afinadores", "secreto_cairns", "secreto_arco"]
const REACH: Array[String] = ["paso_cordillera", "refugio_escarcha", "lago_espejo", "cristal_grave", "cristal_medio",
	"cristal_agudo", "campo_ingravido", "expedicion_perdida", "corona_prismatica", "mirador_aurora", "los_cuencos",
	"gruta_azul", "caravana_enterrada", "casa_afinadores", "campanas_viento", "cairns", "arco_helado"]
const ALTOS: Array[String] = ["ingravido_cofre"] ## van sobre las rocas flotantes


func _region() -> Region:
	var region := (load(SCENE) as PackedScene).instantiate() as Region
	region.piecemeal = true
	return region


func _collect(node: Node, xf: Transform3D, out: Dictionary) -> void:
	if node is Node3D:
		xf = xf * (node as Node3D).transform
	if node is Interactable:
		var uid := String((node as Interactable).uid).trim_prefix("cordillera/")
		out.uids[uid] = xf.origin
		if uid.begins_with("santuario_"):
			out.shrines.append(xf.origin)
	if node is TriggerZone:
		out.reach[String((node as TriggerZone).reach_id)] = xf.origin + Vector3(0, 2, 0)
	if node is EnemySpawner:
		out.spawners[String((node as EnemySpawner).spawner_id)] = [xf.origin, node]
	if node is Npc:
		out.npcs[String((node as Npc).npc_id)] = xf.origin
	if node is Marker3D and node.is_in_group(&"spots"):
		out.spots[String(node.name)] = xf.origin
	for c in node.get_children():
		_collect(c, xf, out)


func test_lugares_y_caminata() -> void:
	ok(ResourceLoader.exists(SCENE), "falta la escena")
	var region := _region()
	var found := {"uids": {}, "reach": {}, "spawners": {}, "npcs": {}, "spots": {}, "shrines": []}
	_collect(region, Transform3D.IDENTITY, found)
	for id in INTERACTS:
		ok(found.uids.has(id), "falta interactuable " + id)
	for id in REACH:
		ok(found.reach.has(id), "falta zona " + id)
	for id in ["refugio_escarcha_hogar", "refugio_escarcha_puerta", "refugio_escarcha_catre"]:
		ok(found.spots.has(id), "falta spot " + id)
	ok(found.npcs.has("tadeo"), "falta Tadeo")
	ok((found.shrines as Array).size() >= 8, "pocos santuarios")

	var data := (region.get_node(^"Terrain") as Terrain).data
	for id: String in found.uids:
		if id in ALTOS:
			continue
		var at: Vector3 = found.uids[id]
		var gap := at.y - data.height_at(at.x, at.z)
		ok(absf(gap) < 0.8, "%s a %.1f m del piso" % [id, gap])

	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_cell_size(map, 0.4)
	NavigationServer3D.map_set_cell_height(map, 0.2)
	NavigationServer3D.map_set_active(map, true)
	var navs: Array[RID] = []
	for piece: NavigationRegion3D in region.find_children("Navegacion*", "NavigationRegion3D", false, false):
		var nav := NavigationServer3D.region_create()
		NavigationServer3D.region_set_use_async_iterations(nav, false)
		NavigationServer3D.region_set_map(nav, map)
		NavigationServer3D.region_set_navigation_mesh(nav, piece.navigation_mesh)
		navs.append(nav)
	ok(not navs.is_empty(), "sin navegación")
	NavigationServer3D.map_force_update(map)
	var start := NavigationServer3D.map_get_closest_point(map, region.entry(&"inicio").origin)
	var targets: Dictionary = found.reach.duplicate()
	targets.merge(found.spots)
	for id: String in found.spawners:
		targets[id] = found.spawners[id][0]
	for id in INTERACTS:
		if found.uids.has(id):
			targets[id] = found.uids[id]
	targets["entrada_ciudad"] = region.entry(&"ciudad").origin
	for id: String in targets:
		var goal: Vector3 = targets[id]
		var query := NavigationPathQueryParameters3D.new()
		query.map = map
		query.start_position = start
		query.target_position = goal
		query.path_search_max_polygons = 0
		var result := NavigationPathQueryResult3D.new()
		NavigationServer3D.query_path(query, result)
		var path := result.path
		var flat := INF if path.is_empty() else Vector2(path[-1].x - goal.x, path[-1].z - goal.z).length()
		ok(flat < 4.0, "sin camino a %s (queda a %.1f m, corta en %s)" % [id, flat, "-" if path.is_empty() else str(path[-1].round())])
	for nav in navs:
		NavigationServer3D.free_rid(nav)
	NavigationServer3D.free_rid(map)

	# Caminos: se miran cada 3 m sobre el terreno horneado.
	var file := "res://tools/mundo/out/cordillera/senderos.json"
	if FileAccess.file_exists(file):
		var roads: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
		var worst := 0.0
		for name: String in roads:
			var pts: Array = roads[name]["points"]
			var last := Vector2(pts[0][0], pts[0][2])
			for q: Array in pts:
				var at := Vector2(q[0], q[2])
				if at.distance_to(last) < 3.0:
					continue
				if absf(at.x) < 250.0 and absf(last.x) < 250.0:
					var slope := absf(data.height_at(at.x, at.y) - data.height_at(last.x, last.y)) / at.distance_to(last)
					worst = maxf(worst, slope)
				last = at
		ok(worst <= 0.24, "camino al %.0f %%" % (worst * 100.0))
		print("    pendiente máxima de los caminos: %.0f %%" % (worst * 100.0))

	# Costura: la columna oeste es la columna este de la Ciudad. La boca del paso, solo si la Ciudad ya la abrió.
	var city := load("res://assets/regions/ciudad/altura.res") as TerrainData
	var worst_seam := 0.0
	var open := city.height_at(544.0, -14.0) < 22.0
	for z in range(-256, 257):
		if not open and absi(z + 14) < 18:
			continue
		worst_seam = maxf(worst_seam, absf(city.height_at(544.0, z) - data.height_at(-256.0, z)))
	ok(worst_seam < 0.05, "costura de %.2f m" % worst_seam)
	print("    costura %.3f m; paso de la Ciudad %s" % [worst_seam, "abierto" if open else "TODAVÍA CERRADO (falta rehornear ciudad.py)"])

	# Carga de dibujo por celda de 64 m (lugares y vegetación; el terreno suma 4 trozos de 2k triángulos).
	var cells := {}
	for mi: MeshInstance3D in region.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var at := Vector3.ZERO
		var n: Node = mi
		while n != region:
			at = (n as Node3D).transform * at if n is Node3D else at
			n = n.get_parent()
		var c: Array = cells.get_or_add(Vector2i(floori(at.x / 64.0), floori(at.z / 64.0)), [0, 0])
		c[0] += mi.mesh.get_surface_count()
		c[1] += mi.mesh.get_faces().size() / 3
	var draws := 0
	var tris := 0
	for c: Array in cells.values():
		draws = maxi(draws, c[0])
		tris = maxi(tris, c[1])
	print("    peor celda de 64 m: %d dibujos, %d triángulos en lugares" % [draws, tris])
	ok(draws < 220 and tris < 120000, "celda cargada: %d dibujos, %d tris" % [draws, tris])
	region.free()


func test_misiones_y_suelo() -> void:
	var c: CharacterState = GameSession.character
	c.level = 40
	c.quests[&"m7_ecos"] = {&"state": &"completada", &"step": 0, &"progress": 0}
	GameSession.set_flag(&"tutorial_pendiente", false)
	var region := _region()
	tree.root.add_child(region)
	_nodes.append(region)
	var find := func(uid: String) -> Interactable:
		for n: Node in region.find_children("*", "Area3D", true, false):
			if n is Interactable and String((n as Interactable).uid) == "cordillera/" + uid:
				return n as Interactable
		return null
	var walls := region.find_children("Muro*", "Node3D", true, false)
	eq(walls.size(), 2, "dos muros")

	# m8: los cristales abren la cumbre y después el jefe.
	QuestService.start(&"m8_cristal")
	QuestService.notify(&"reach", &"cordillera")
	eq(String(QuestService.current_step(&"m8_cristal").id), "cristales", "m8 llega")
	var summit: Node = walls.filter(func(w: Node) -> bool: return w.get(&"mision") == &"m8_cristal")[0]
	ok(not summit.call(&"abierto"), "la cumbre empieza cerrada")
	for i in 3:
		var crystal := find.call("cristal_%d" % (i + 1)) as Interactable
		ok(crystal.enabled, "cristal %d activo" % (i + 1))
		for k in 5:
			crystal.interact(null)
		ok(crystal.is_done(), "cristal %d afinado" % (i + 1))
	eq(String(QuestService.current_step(&"m8_cristal").id), "jefe", "m8 pide el jefe")
	ok(summit.call(&"abierto"), "la cumbre se abre")
	var boss := region.find_children("Spawner_coloso", "Node3D", true, false)
	ok(not boss.is_empty() and (boss[0] as EnemySpawner).wanted(), "está el Coloso")
	QuestService.notify(&"boss", &"coloso_prismatico")
	QuestService.notify(&"interact", &"charla_vera_m8")
	eq(String(QuestService.state(&"m8_cristal")), "completada", "m8 terminada")

	# s8: errar el orden no suma; en orden, sí.
	QuestService.start(&"s8_eco_cristal")
	var cantor := {}
	for i in 3:
		var n := find.call("cristal_cantor_%d" % (i + 1)) as Interactable
		cantor[n.get(&"orden")] = n
	(cantor[2] as Interactable).interact(null)
	eq(QuestService.progress(&"s8_eco_cristal"), 0, "desafinado no cuenta")
	for i in 3:
		(cantor[i] as Interactable).interact(null)
	eq(String(QuestService.current_step(&"s8_eco_cristal").id), "volver", "coro")
	QuestService.notify(&"interact", &"charla_tadeo_cristal")
	eq(String(QuestService.state(&"s8_eco_cristal")), "completada", "s8 terminada")

	# s9: campamento, fieras, diario, elección.
	QuestService.start(&"s9_expedicion")
	QuestService.notify(&"reach", &"expedicion_perdida")
	QuestService.notify(&"kill", &"acechador_hielo", 3)
	(find.call("diario_nieve") as Interactable).interact(null)
	ok(QuestService.choose(&"s9_expedicion", &"tadeo"), "se entrega el diario")
	eq(String(QuestService.state(&"s9_expedicion")), "completada", "s9 terminada")

	# contrato: alcanzan los guardianes que hay.
	var guards := 0
	for s: EnemySpawner in region.find_children("Spawner_*", "Node3D", true, false):
		if &"guardian_hielo" in s.enemy_ids:
			guards += 1
	ok(guards >= 4, "pocos guardianes de escarcha")

	# Gravedad baja: en el aire, se descuentan dos tercios de la caída.
	var low: Node
	for n: Node in region.find_children("Suelo*", "Node3D", true, false):
		if float(n.get(&"gravedad")) < 1.0:
			low = n
	ok(low != null, "campo ingrávido")
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	p.velocity = Vector3.ZERO
	low.call(&"aplicar", p, 0.1)
	ok(absf(p.velocity.y + p.get_gravity().y * 0.065) < 0.01, "gravedad 0,35: %s" % p.velocity.y)
