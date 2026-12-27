extends "res://tests/test_case.gd"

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
	for i in 3:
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
