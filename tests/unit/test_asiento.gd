extends "res://tests/test_case.gd"
## Lo horneado por tools/mundo/fundir.gd da lo mismo que calcularlo en el momento. Si falla, correr esa herramienta.

const Asiento := preload("res://src/world/build/asiento.gd")
const Batcher := preload("res://src/world/build/batcher.gd")
const Hlod := preload("res://src/world/lod/hlod.gd")


func test_horneado_con_las_escenas_de_hoy() -> void:
	var tool := load("res://tools/mundo/fundir.gd") as GDScript
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(tool.get_script_constant_map().SOURCES))
	eq(saved, tool.call(&"sources"), "escenas de scenes/poi y scenes/regions")


func test_apoyos_y_adornos() -> void:
	for id: String in ["valle", "ciudad", "marjal", "cordillera", "abismo"]:
		var seen: Array[Array] = []
		for fresh in [true, false]:
			Region.fresh = fresh
			var region := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate() as Region
			tree.root.add_child(region)
			await tree.process_frame
			await tree.process_frame
			var trims: Array = region.find_children("Adorno", "MeshInstance3D", true, false).map(func(n: Node) -> String: return String(region.get_path_to(n)))
			trims.sort()
			seen.append([region.get_meta(&"corregidos"), region.get_meta(&"apoyados"), trims])
			region.free()
		Region.fresh = false
		eq(seen[1][0].size(), seen[0][0].size(), id + ": objetos corridos")
		for i in mini(seen[0][0].size(), seen[1][0].size()):
			ok(seen[0][0][i][0] == seen[1][0][i][0] and absf(seen[0][0][i][1] - seen[1][0][i][1]) < 0.01, "%s: %s" % [id, seen[0][0][i]])
		eq(seen[1][1].size(), seen[0][1].size(), id + ": sombras de contacto")
		eq(seen[1][2], seen[0][2], id + ": adornos")


func test_malla_unida_guardada() -> void:
	var scene := load("res://assets/models/env/aldea/barril.glb") as PackedScene
	var out: Array[Mesh] = []
	for how in 2:
		var barrel := scene.instantiate() as Node3D
		MaterialLibrary.apply(barrel)
		var mi := barrel.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var mats: Array = range(mi.mesh.get_surface_count()).map(func(i: int) -> Material: return mi.get_active_material(i))
		ok(ResourceLoader.exists(Batcher._file_of(mi, mats)), "está guardada")
		out.append(Batcher._find(mi, mats, true) if how == 0 else Batcher.Atlas.merged(Batcher._mesh_of(mi)))
		barrel.free()
	eq(out[0].get_surface_count(), out[1].get_surface_count(), "mismos dibujos")
	for s in out[0].get_surface_count():
		eq((out[0] as ArrayMesh).surface_get_array_len(s), (out[1] as ArrayMesh).surface_get_array_len(s), "mismos vértices")
		eq(out[0].surface_get_material(s), out[1].surface_get_material(s), "mismo material")


func test_ram_del_medidor() -> void:
	ok(Medidor.ram_usada() > 0, "RAM usada %d MB" % Medidor.ram_usada())


## El relieve de la ciudad (1089) no es múltiplo del cuadro: el último tiene que quedar recortado, no afuera.
func test_piso_solido_entero() -> void:
	for id: String in ["valle", "ciudad"]:
		var land := Terrain.new()
		land.data = load("res://assets/regions/%s/altura.res" % id) as TerrainData
		land.build()
		var side := land.data.size
		var half := (side - 1) * 0.5
		var covered := 0
		for body: Node in land.get_children():
			if not body is StaticBody3D:
				continue
			var shape := (body.get_child(0) as CollisionShape3D).shape as HeightMapShape3D
			eq(shape.map_data.size(), shape.map_width * shape.map_depth, "%s %s: completo" % [id, body.name])
			var at := (body as Node3D).position
			covered += (shape.map_width - 1) * (shape.map_depth - 1)
			ok(at.x + (shape.map_width - 1) * 0.5 <= half and at.z + (shape.map_depth - 1) * 0.5 <= half, "%s %s: adentro" % [id, body.name])
			var last := shape.map_data[-1]
			var h := land.data.height_at(at.x + (shape.map_width - 1) * 0.5, at.z + (shape.map_depth - 1) * 0.5)
			ok(absf(last - h) < 0.01, "%s %s: a su altura" % [id, body.name])
		eq(covered, (side - 1) * (side - 1), id + ": tapa todo")
		land.free()
