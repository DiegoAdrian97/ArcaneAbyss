extends "res://tests/test_case.gd"

func test_tree_depth_and_lod() -> void:
	var v := Vegetation.new()
	v.data = VegData.new()
	for species in ["arbol_bosque_a", "arbol_otono", "sauce"]:
		v.data.instances[species] = PackedFloat32Array([2,0,3,0,1, 34,0,3,0,1, 50,0,3,0,1])
	v.build()
	v._detail()
	eq(v._forest.size(), 6, "dos celdas por especie")
	for group in v._forest:
		var near: MultiMeshInstance3D = group[0][0]
		var mid: MultiMeshInstance3D = group[0][1]
		var far: MultiMeshInstance3D = group[3]
		var transforms := near.multimesh.instance_count
		eq(mid.multimesh.instance_count, transforms, "misma población media")
		eq(far.multimesh.instance_count, transforms, "misma población lejana")
		eq(transforms, 2 if near.position.x < 44 else 1, "agrupación sin perder instancias")
		eq(near.visibility_range_fade_mode, GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED, "tronco opaco")
		var holes := 0
		for step in 801:
			var d := step * 0.25
			# En frío (oculta), una LOD aparece solo dentro de sus márgenes.
			if not [near, mid, far].any(func(l: GeometryInstance3D) -> bool:
					return d >= l.visibility_range_begin + l.visibility_range_begin_margin and (l.visibility_range_end == 0.0 or d <= l.visibility_range_end - l.visibility_range_end_margin)):
				holes += 1
		eq(holes, 0, "sin huecos en frío")
		ok(group[0][2].multimesh == far.multimesh,"sombra comparte buffer")
		eq(near.custom_aabb, far.custom_aabb, "centro de dibujo común")
		ok(group[0][2].visibility_range_end > GfxQuality.get_value("sombra_dist"), "sombra hasta el límite")
	v.free()

func test_lots_and_patrols() -> void:
	var blocks := (load("res://scenes/poi/barrios_agujas.tscn") as PackedScene).instantiate()
	var bodies := blocks.find_children("*", "StaticBody3D", true, false).size()
	Region.split_lots(blocks)
	var added := 0
	for lot in blocks.get_children():
		if lot.has_node("PareadaA") and lot.has_node("PareadaB"):
			added += 1
	print("Lotes pareados ", added)
	ok(added > 0, "casas pareadas")
	eq(blocks.find_children("*", "StaticBody3D", true, false).size(), bodies, "mismas colisiones")
	blocks.free()
	var patrol := EnemySpawner.new()
	patrol.spawner_id = &"valle/bosque_cruce"
	ok(patrol._wild(), "patrulla dispersa")
	patrol.only_quest = &"prueba"
	ok(not patrol._wild(), "misión protegida")
	patrol.free()

func test_leaves_and_migration() -> void:
	var atmosphere := Atmosphere.new()
	var leaves := atmosphere._leaf_cloud()
	eq(leaves.amount, 54, "presupuesto de hojas")
	eq(leaves.draw_pass_1.get_surface_count(), 1, "una superficie")
	atmosphere.free()
	var fauna := Fauna.new()
	fauna._data = TerrainData.new()
	fauna._data.size = 3
	fauna._data.heights.resize(9)
	GameSession.world.hour = 12.0
	GameSession.world.weather = &"despejado"
	fauna.meadows.append(Vector3.ZERO)
	fauna._tick = 0.5
	fauna._soar(Vector2.ZERO, 1.0)
	eq(fauna._raptors.multimesh.instance_count, 2, "pareja sobre el claro")
	fauna._overflight(Vector2.ZERO, 1.0)
	eq(fauna._sky.multimesh.instance_count, 7, "bandada")
	fauna._overflight(Vector2.ZERO, 24.0)
	ok(not fauna._sky.visible, "fin del vuelo")
	GameSession.world.hour = 0.0
	fauna._overflight(Vector2.ZERO, 90.0)
	ok(not fauna._sky.visible, "sin bandadas nocturnas")
	fauna.free()

## Sin tiempos de GPU (Metal) la resolución baja si no llega a 60, y no vuelve a subir cada dos segundos.
func test_blind_governor() -> void:
	var q: Node = (load("res://src/gfx/gfx_quality.gd") as GDScript).new()
	tree.root.add_child(q)
	_nodes.append(q)
	q.set_process(false)
	q.call(&"apply", "mac")
	q.set(&"_blind", true)
	var limit := 1000.0 / 60.0 * 1.06
	for i in 8: # primero partículas, sombras lejanas y detalle chico; después la resolución
		q.call(&"_judge", 22.0, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "baja hasta el mínimo")
	for i in 15:
		q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "espera antes de subir")
	q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.65, "prueba subir")
	q.call(&"_judge", 18.5, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "no aguantó: vuelve")
	for i in 31:
		q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "ahora espera el doble")
	q.call(&"_judge", 16.7, limit)
	eq(snappedf(q.get(&"scale"), 0.01), 0.65, "y vuelve a probar")

func test_bridge_surfaces_and_pass() -> void:
	for scene: String in ["puente", "puentes_ciudad", "puentes_valle"]:
		var bridge := (load("res://scenes/poi/" + scene + ".tscn") as PackedScene).instantiate()
		var checked := 0
		for deck: Node3D in bridge.get_children():
			if not String(deck.name).begins_with("Tablon"):
				continue
			var floor_mesh := deck.get_child(0) as MeshInstance3D
			var collider := deck.get_child(1).get_child(0) as CollisionShape3D
			var box := collider.shape as BoxShape3D
			var bounds := floor_mesh.get_aabb()
			var top := (deck.get_child(1) as Node3D).position.y + collider.position.y + box.size.y * 0.5
			ok(is_equal_approx(floor_mesh.position.y + bounds.end.y, top) or absf(floor_mesh.position.y + bounds.end.y - top) < 0.001, "piso y colisión")
			var v: PackedVector3Array = floor_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for i in range(0, v.size(), 3):
				var normal := (v[i+2]-v[i]).cross(v[i+1]-v[i])
				ok(normal.dot(v[i]-bounds.get_center()) > 0, "cara exterior " + scene)
			checked += 1
		print(scene, " tramos ", checked)
		ok(checked > 0, "hay tablero")
		bridge.free()
	var valley := (load("res://scenes/regions/valle.tscn") as PackedScene).instantiate()
	var exit_poi := valley.get_node("SalidaSur") as Node3D
	var rubble := exit_poi.get_node("Derrumbe") as Node3D
	var terrain := (valley.get_node("Terrain") as Terrain).data
	for child: Node3D in rubble.get_children():
		var at := exit_poi.transform * rubble.transform * child.position
		ok(absf(at.z - 367.0) < 7.0 and absf(at.y - terrain.height_at(at.x, at.z)) < 3.0, "derrumbe en el paso " + str(child.name))
	valley.free()

func test_speech_balance() -> void:
	for kind: StringName in Passerby.BODIES:
		var m := (load("res://assets/models/chars/%s.tscn" % kind) as PackedScene).instantiate() as Node3D
		tree.root.add_child(m)
		var a := m.get_node("AnimationPlayer") as AnimationPlayer
		Npc.prepare_speech(a)
		ok(a.has_animation(&"conversar"), "gestos " + kind)
		var sk := m.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var hips := sk.find_bone("hips")
		var head := sk.find_bone("head")
		a.play(&"conversar", 0.0)
		a.advance(0.0)
		var worst := 0.0
		for i in 32:
			a.seek(i * a.current_animation_length / 32.0, true)
			var lean := sk.global_basis * (sk.get_bone_global_pose(head).origin - sk.get_bone_global_pose(hips).origin)
			worst = maxf(worst, absf(lean.z))
		ok(worst < 0.16, "inclinación %s %.3f" % [kind,worst])
		m.free()

func test_build_in_thread() -> void:
	var v := Vegetation.new()
	v.data = VegData.new()
	for species in ["arbol_bosque_a", "roca_a", "helecho"]:
		Vegetation.model(species)
		v.data.instances[species] = PackedFloat32Array([2,0,3,0,1, 34,0,3,0,1])
	var worker := Thread.new()
	worker.start(v.build)
	var end := Time.get_ticks_msec() + 5000
	while worker.is_alive() and Time.get_ticks_msec() < end:
		OS.delay_msec(5)
	ok(not worker.is_alive(), "no espera al dibujo")
	while worker.is_alive():
		RenderingServer.force_sync()
		OS.delay_msec(1)
	worker.wait_to_finish()
	v.free()

func test_nav_tiles() -> void:
	var region := Region.new()
	for x: float in [0.0, 200.0]:
		var nav := NavigationRegion3D.new()
		nav.navigation_mesh = NavigationMesh.new()
		nav.navigation_mesh.vertices = PackedVector3Array([Vector3.ZERO, Vector3(20, 0, 0), Vector3(0, 0, 20)])
		nav.position.x = x
		region.add_child(nav)
	var tiles := NavTiles.survey(region)
	NavTiles.publish(tiles)
	var a := int(tiles[0].bit)
	var b := int(tiles[1].bit)
	eq(NavTiles.layers(Vector3(5, 0, 5), Vector3(10, 0, 5)), a, "solo la cercana")
	eq(NavTiles.layers(Vector3(5, 0, 5), Vector3(210, 0, 5)), a | b, "las dos que cruza")
	eq(NavTiles.layers(Vector3(900, 0, 900), Vector3(910, 0, 900)), 1, "lejos de todas")
	NavTiles.forget(region)
	eq(NavTiles.layers(Vector3(5, 0, 5), Vector3(10, 0, 5)), 1, "olvidada")
	region.free()

func test_audio_setting_keeps_quality() -> void:
	var q: Node = (load("res://src/gfx/gfx_quality.gd") as GDScript).new()
	tree.root.add_child(q)
	_nodes.append(q)
	q.set_process(false)
	q.set(&"scale", 0.65)
	var emitted := [0]
	q.connect(&"changed", func() -> void: emitted[0] += 1)
	var settings := tree.root.get_node(^"SettingsService")
	settings.emit_signal(&"changed", &"audio", &"master")
	eq(snappedf(q.get(&"scale"), 0.01), 0.65, "la escala queda")
	eq(emitted[0], 0, "sin changed")

