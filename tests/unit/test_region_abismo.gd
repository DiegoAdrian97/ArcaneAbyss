extends "res://tests/test_case.gd"
## El Umbral: todo pisable y conectado, nada sobre el vacío, secretos con cómo llegar, caída que devuelve.

const SCENE := "res://scenes/regions/abismo.tscn"
const SOLID := 30.0
const REACH: Array[String] = ["umbral", "abismo_mirador", "abismo_archivo", "abismo_jardin", "abismo_bajadores",
	"abismo_cantera", "abismo_anfiteatro", "abismo_nombres", "abismo_frase", "abismo_reloj", "abismo_biblioteca",
	"abismo_pozo", "abismo_faro"]


func _walk(node: Node, xf: Transform3D, out: Array) -> void:
	if node is Node3D:
		xf = xf * (node as Node3D).transform
	out.append([node, xf.origin])
	for c in node.get_children():
		_walk(c, xf, out)


func _local(region: Region, at: Vector3) -> Vector3:
	return at - region.position


func test_abismo_lugares_y_caminos() -> void:
	var def := Database.get_def(&"region", &"abismo") as RegionDefinition
	for other: RegionDefinition in Database.all(&"region"):
		if other.id != &"abismo":
			ok(maxf(absf(def.origin.x - other.origin.x), absf(def.origin.z - other.origin.z)) > def.half + other.half + 100.0,
				"el Umbral se pisa con %s en el plano" % other.id)
	var region := (load(SCENE) as PackedScene).instantiate() as Region
	region.position = def.origin
	var data := (region.get_node(^"Terrain") as Terrain).data
	ok(data.meshes.is_empty(), "el vacío no se dibuja")
	var nodes: Array = []
	_walk(region, Transform3D.IDENTITY, nodes)
	var targets := {}
	var reach := {}
	var secrets := {}
	var shrines: Array[Vector2] = []
	var spawners := 0
	var lifts := 0
	var walks := 0
	for pair: Array in nodes:
		var n: Node = pair[0]
		var at: Vector3 = pair[1] # ya en el mundo: la región está en su origen
		var here := _local(region, at)
		var ground := data.height_at(here.x, here.z)
		if n is Interactable:
			var id := String((n as Interactable).uid).trim_prefix("abismo/")
			ok(ground > SOLID and absf(here.y - ground) < 0.6, "sobre el vacío, flotando o enterrado: " + id)
			# Los islotes secretos no tienen malla de caminar hasta ellos: se llega saltando o con la sílaba.
			if id.begins_with("cofre_s_"):
				secrets[id] = true
			elif not id.begins_with("nota_s_") and not id.ends_with("_baja"):
				targets[id] = at
			if n is Shrine:
				shrines.append(Vector2(here.x, here.z))
			if n is Portal:
				eq((n as Portal).target, &"ciudad", "la salida sube a las Agujas")
			if (n as Object).get(&"destino") != null:
				lifts += 1
				var to: Vector3 = (n as Object).get(&"destino")
				ok(data.height_at(to.x, to.z) > SOLID and absf(to.y - data.height_at(to.x, to.z)) < 0.6, "sílaba que deja en el aire: " + id)
		elif n is TriggerZone:
			var id := String((n as TriggerZone).reach_id)
			reach[id] = true
			if not id.begins_with("abismo_s_"):
				targets["zona " + id] = at + Vector3(0, 2, 0)
		elif n is EnemySpawner:
			spawners += 1
			ok(ground > SOLID, "enemigos sobre el vacío: " + String((n as EnemySpawner).spawner_id))
			targets[String((n as EnemySpawner).spawner_id)] = at
		elif (n as Object).get(&"desde") != null:
			walks += 1
			var a: Vector3 = n.get(&"desde")
			var b: Vector3 = n.get(&"hasta")
			for end: Vector3 in [a, b]:
				ok(data.height_at(end.x, end.z) > SOLID and absf(end.y - data.height_at(end.x, end.z)) < 0.25, "pasarela fantasma sin apoyo en " + str(end.round()))
			ok(absf(b.y - a.y) / Vector2(b.x - a.x, b.z - a.z).length() <= 0.3, "pasarela fantasma muy empinada")
	for id in REACH:
		ok(reach.has(id), "falta el lugar " + id)
	for id: String in ["ascensor_portal", "subir_ciudad", "santuario_umbral", "santuario_frase", "santuario_cantera"]:
		ok(targets.has(id), "falta " + id)
	eq(secrets.size(), 8, "secretos")
	eq(walks, 4, "pasarelas que aparecen")
	eq(lifts, 4, "sílabas")
	ok(spawners >= 8, "pocos campamentos: %d" % spawners)
	for a: Vector2 in shrines:
		ok(shrines.any(func(b: Vector2) -> bool: return b != a and b.distance_to(a) <= 135.0), "santuario aislado en " + str(a))

	# Caminos: ningún metro pisable sube más de 24 %.
	var worst := 0.0
	var half := (data.size - 1) / 2
	for z in range(-half, half):
		for x in range(-half, half):
			var h := data.height_at(x, z)
			if h <= SOLID:
				continue
			for step: Vector2 in [Vector2(1, 0), Vector2(0, 1)]:
				var next := data.height_at(x + step.x, z + step.y)
				if next > SOLID:
					worst = maxf(worst, absf(next - h))
	ok(worst <= 0.245, "camino empinado: %.3f" % worst)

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
		NavigationServer3D.region_set_transform(nav, Transform3D(Basis.IDENTITY, region.position))
		NavigationServer3D.region_set_navigation_mesh(nav, piece.navigation_mesh)
		navs.append(nav)
	ok(not navs.is_empty(), "sin navegación")
	NavigationServer3D.map_force_update(map)
	var entry := region.get_node(^"Entradas/inicio") as Node3D
	var start := NavigationServer3D.map_get_closest_point(map, entry.position + region.position)
	for id: String in targets:
		var goal: Vector3 = targets[id]
		var path := NavigationServer3D.map_get_path(map, start, goal, true)
		var flat := INF if path.is_empty() else Vector2(path[-1].x - goal.x, path[-1].z - goal.z).length()
		ok(flat < 3.5, "sin camino a %s (queda a %.1f m)" % [id, flat])
	for nav in navs:
		NavigationServer3D.free_rid(nav)
	NavigationServer3D.free_rid(map)

	# Dibujos y triángulos por celda de 64 m (mallas guardadas, sin contar el juntado en lotes).
	var cells := {}
	var triangles := 0
	for pair: Array in nodes:
		var mi := pair[0] as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var here := _local(region, pair[1])
		var cell := Vector2i(floori(here.x / 64.0), floori(here.z / 64.0))
		var count: Array = cells.get_or_add(cell, [0, 0])
		for s in mi.mesh.get_surface_count():
			var arrays := mi.mesh.surface_get_arrays(s)
			var index: Variant = arrays[Mesh.ARRAY_INDEX]
			var t: int = (index.size() if index != null and index.size() > 0 else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
			count[0] += 1
			count[1] += t
			triangles += t
	var peak := [0, 0]
	for count: Array in cells.values():
		peak = [maxi(peak[0], count[0]), maxi(peak[1], count[1])]
	print("abismo: %d celdas, pico %d dibujos / %d triángulos, total %d" % [cells.size(), peak[0], peak[1], triangles])
	ok(triangles < 1500000, "demasiados triángulos")
	region.free()


## En el árbol y con física: se para en el Umbral, el vacío lo devuelve y en el Pozo pesa menos.
func test_abismo_jugando() -> void:
	var def := Database.get_def(&"region", &"abismo") as RegionDefinition
	var region := (load(SCENE) as PackedScene).instantiate() as Region
	region.position = def.origin
	tree.root.add_child(region)
	_nodes.append(region)
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	GameSession.player = p
	p.place(region.entry(&"inicio"))
	await _frames(40)
	ok(p.is_on_floor() and absf(p.global_position.y - (def.origin.y + 40.0)) < 0.5, "no se para en el Umbral: %s" % p.global_position)
	var safe := p.global_position
	var health := p.combatant.health
	p.place(Transform3D(Basis.IDENTITY, def.origin + Vector3(-45, 41, 30))) # aire sobre el vacío
	await _frames(150)
	ok(p.global_position.distance_to(safe) < 2.0, "el vacío no lo devuelve: %s" % p.global_position)
	ok(p.combatant.health < health and p.combatant.health > 0.0, "la caída cuesta, no mata")
	p.place(Transform3D(Basis.IDENTITY, def.origin + Vector3(-60, 37, 62)))
	await _frames(30)
	ok(absf(p.get_gravity().length() - 4.8) < 0.1, "el Pozo sin Peso no pesa menos: %f" % p.get_gravity().length())
	var walk := region.find_child("Fantasma0", true, false)
	ok(not walk.get(&"solid"), "la pasarela fantasma arranca sólida")
	var from: Vector3 = walk.get(&"desde")
	p.place(Transform3D(Basis.IDENTITY, def.origin + from + Vector3.UP * 0.2))
	await _frames(30)
	ok(walk.get(&"solid"), "la pasarela no aparece al acercarse")
	p.place(Transform3D(Basis.IDENTITY, def.origin + from.lerp(walk.get(&"hasta"), 0.5) + Vector3.UP * 0.3))
	await _frames(40)
	ok(p.is_on_floor(), "no se puede pisar la pasarela que apareció: %s" % p.global_position)
	GameSession.player = null


func _frames(n: int) -> void:
	for i in n:
		await tree.physics_frame
