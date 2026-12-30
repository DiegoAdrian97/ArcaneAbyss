extends "res://tests/test_case.gd"
## Motor: soltar y volver a armar regiones (K22), HLOD (K15), texturas (K19), atlas (K20) y dormidos (K37).

const Hlod := preload("res://src/world/lod/hlod.gd")
const Atlas := preload("res://src/world/lod/atlas.gd")
const Stream := preload("res://src/world/lod/texture_stream.gd")
const Batcher := preload("res://src/world/build/batcher.gd")


func _def(id: StringName) -> RegionDefinition:
	return Database.get_def(&"region", id) as RegionDefinition


func test_plan_con_histeresis() -> void:
	var defs: Array[RegionDefinition] = [_def(&"valle"), _def(&"ciudad")]
	var view := 420.0
	eq(Continent.plan(defs, [&"valle"], &"valle", Vector3(0, 0, 150), view)[0], &"ciudad", "cerca se arma")
	eq(Continent.plan(defs, [&"valle"], &"valle", Vector3(0, 0, -300), view)[0], &"", "lejos no")
	eq(Continent.plan(defs, [&"valle", &"ciudad"], &"valle", Vector3(0, 0, -150), view)[1], &"", "en el medio se queda")
	eq(Continent.plan(defs, [&"valle", &"ciudad"], &"valle", Vector3(0, 0, -300), view)[1], &"ciudad", "lejos se suelta")
	eq(Continent.plan(defs, [&"valle"], &"valle", Vector3(0, 0, -9000), view)[1], &"", "la que pisás nunca")


func test_ir_y_volver_no_acumula() -> void:
	var land := Continent.new()
	tree.root.add_child(land)
	_nodes.append(land)
	var nodes: Array[int] = []
	var objects: Array[int] = []
	var opened := &"ciudad/prueba_cofre"
	GameSession.world.opened[opened] = true
	for i in 3:
		await land._bring(_def(&"ciudad"))
		ok(land.regions.has(&"ciudad"), "arma la ciudad, vuelta %d" % i)
		var region: Region = land.regions.get(&"ciudad")
		ok(not region.find_children("Lejano*", "MeshInstance3D", true, false).is_empty(), "trae sus edificios lejanos")
		await land.release(&"ciudad")
		ok(land.regions.is_empty() and not land._held.has(_def(&"ciudad").scene_path), "la suelta entera")
		for f in 4:
			await tree.process_frame
		nodes.append(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		objects.append(int(Performance.get_monitor(Performance.OBJECT_COUNT)))
		print("vuelta %d: nodos %d, objetos %d, recursos %d, memoria %.1f MB" % [i, nodes[i], objects[i],
			int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), OS.get_static_memory_usage() / 1048576.0])
	ok(nodes[2] <= nodes[1], "nodos no crecen: %s" % [nodes])
	ok(objects[2] <= objects[1] + 20, "objetos no crecen: %s" % [objects])
	ok(GameSession.world.opened.has(opened), "lo abierto sigue abierto")


func test_soltar_no_se_lleva_el_cielo() -> void:
	var land := Continent.new()
	tree.root.add_child(land)
	_nodes.append(land)
	var region := Region.new()
	region.piecemeal = true
	region.region_id = &"valle"
	var sky := Atmosphere.new()
	region.add_child(sky)
	land.add_child(region)
	land.regions[&"valle"] = region
	await land.release(&"valle")
	ok(is_instance_valid(sky) and sky.get_parent() == land, "el cielo pasa al continente")


func test_hlod_funde_y_conserva_originales() -> void:
	var poi := (load("res://scenes/poi/barrios_agujas.tscn") as PackedScene).instantiate() as Node3D
	tree.root.add_child(poi)
	_nodes.append(poi)
	MaterialLibrary.apply(poi)
	Batcher.batch(poi)
	var made := Hlod.build(poi)
	ok(made > 0, "arma celdas")
	var proxies := poi.find_children("Lejano*", "MeshInstance3D", true, false)
	eq(proxies.size(), made, "una copia por celda")
	var covered := 0
	var draws := 0
	for g: GeometryInstance3D in poi.find_children("*", "GeometryInstance3D", true, false):
		if g.visibility_parent != NodePath():
			covered += 1
			ok(g.get_node(g.visibility_parent) in proxies, "apunta a su copia")
			var mesh: Mesh = (g as MultiMeshInstance3D).multimesh.mesh if g is MultiMeshInstance3D else (g as MeshInstance3D).mesh
			draws += mesh.get_surface_count()
	for p: MeshInstance3D in proxies:
		eq(p.mesh.get_surface_count(), 1, "una superficie")
		ok(p.mesh.surface_get_material(0) == Hlod.material() and p.visibility_range_begin > 100.0, "un material, de lejos")
		ok((p.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() > 0, "con geometría")
	ok(covered > made, "reemplaza varias piezas")
	print("HLOD barrios: %d dibujos lejanos -> %d" % [draws, made])


func test_color_parecido() -> void:
	var stone := Hlod.color_of(MaterialLibrary.get_material(&"piedra_sillar"))
	var wood := Hlod.color_of(MaterialLibrary.get_material(&"madera_tabla"))
	ok(stone.a == 1.0 and wood.r > wood.b and stone != wood, "cada material su color: %s %s" % [stone, wood])
	eq(Hlod.color_of(MaterialLibrary.get_material(&"vidrio_luz")).a, 0.0, "las ventanas brillan")


func _draws(root: Node) -> int:
	var n := 0
	for g: Node in root.find_children("*", "GeometryInstance3D", true, false):
		if g is MultiMeshInstance3D:
			n += (g as MultiMeshInstance3D).multimesh.mesh.get_surface_count()
		elif g is MeshInstance3D and (g as MeshInstance3D).mesh:
			n += (g as MeshInstance3D).mesh.get_surface_count()
	return n


func test_atlas_junta_dibujos() -> void:
	ok(Atlas.material() != null, "arma el arreglo de texturas")
	var barrel := (load("res://assets/models/env/aldea/barril.glb") as PackedScene).instantiate() as Node3D
	_nodes.append(barrel)
	MaterialLibrary.apply(barrel)
	var mi := barrel.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var from := Batcher._mesh_of(mi)
	var one := Atlas.merged(from)
	ok(one.get_surface_count() == 1 and from.get_surface_count() > 1, "barril: %d -> %d" % [from.get_surface_count(), one.get_surface_count()])
	var total := [0, 0]
	for scene: String in ["rescoldo", "comercios_agujas", "gremios"]:
		var counts := []
		for use_atlas in [false, true]:
			Atlas._made.clear()
			Batcher._ready_made.clear()
			Atlas._failed = not use_atlas
			var saved: ShaderMaterial = Atlas._material
			if not use_atlas:
				Atlas._material = null
			var poi := (load("res://scenes/poi/%s.tscn" % scene) as PackedScene).instantiate() as Node3D
			MaterialLibrary.apply(poi)
			Batcher.batch(poi)
			counts.append(_draws(poi))
			poi.free()
			Atlas._material = saved
			Atlas._failed = false
		total[0] += counts[0]
		total[1] += counts[1]
		print("dibujos %s: %d -> %d" % [scene, counts[0], counts[1]])
	Atlas._made.clear()
	Batcher._ready_made.clear()
	ok(total[1] < total[0], "menos dibujos: %s" % [total])


func test_texturas_por_cercania_y_tope() -> void:
	var near := {"a": 0.0, "b": 30.0, "c": 80.0, "d": 500.0}
	var size := {"a": 10, "b": 10, "c": 10, "d": 10}
	eq(Stream.pick(near, size, {}, 100).keys(), ["a", "b", "c"], "lejos va la chica")
	eq(Stream.pick(near, size, {"c": true}, 100).keys(), ["a", "b"], "para subir hay que acercarse más")
	eq(Stream.pick(near, size, {}, 15).keys(), ["a"], "respeta el tope")
	var s := Stream.new()
	_nodes.append(s)
	var path := MaterialLibrary.PBR % ["piedra_sillar", "albedo"]
	var mat := MaterialLibrary.get_material(&"piedra_sillar") as ShaderMaterial
	var full := (mat.get_shader_parameter(&"albedo_tex") as Texture2D).get_width()
	s.lower(path)
	var little := mat.get_shader_parameter(&"albedo_tex") as Texture2D
	ok(little.get_width() == full / 4 and Stream.path_of(little) == path, "baja a un cuarto: %d -> %d" % [full, little.get_width()])
	s._exit_tree()
	eq((mat.get_shader_parameter(&"albedo_tex") as Texture2D).get_width(), full, "vuelve la grande")


func test_dormidos_a_la_espalda() -> void:
	var world := (load("res://src/world/world.gd") as GDScript).new() as World
	for n: String in ["actors", "effects", "drops"]:
		var holder := Node3D.new()
		holder.name = n
		world.add_child(holder)
	tree.root.add_child(world)
	_nodes.append(world)
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.current = true
	ok(world._behind(Vector3(0, 0, 60)), "atrás y lejos")
	ok(not world._behind(Vector3(0, 0, -60)), "de frente no")
	ok(not world._behind(Vector3(0, 0, 20)), "cerca no")
	var foe := EnemyFactory.spawn(&"guardian", 1, Vector3(0, 0, 60), {"parent": world.actors})
	foe.flying = true
	world._park_unseen()
	ok(foe.sleep_since >= 0.0 and not foe.is_physics_processing(), "la patrulla de atrás se duerme")
	cam.rotation.y = PI
	for i in 6:
		world._poll_sleepers(0.02)
	ok(foe.sleep_since < 0.0 and foe.is_physics_processing(), "al darte vuelta despierta")
