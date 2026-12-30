extends SceneTree
## tools/mundo/out/mundo/*.bin -> assets/mundo/mundo.res y assets/mundo/lejos.res (después de mundo.py).
##   godot --headless --path . -s res://tools/mundo/mundo.gd

const SRC := "res://tools/mundo/out/mundo/"
const LEJOS := 32 ## metros por vértice de lo que se ve a la distancia
const TROZO := 32 ## cuadros por lado de cada pieza lejana

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/mundo")
	var d := MundoData.new()
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/mundo.json"))
	d.zonas = PackedStringArray(info.zonas)
	for k: String in ["alto", "suelo", "mezcla", "pasto", "bosque", "agua"]:
		d.set(k, FileAccess.get_file_as_bytes(SRC + k + ".bin"))
	d.zona = FileAccess.get_file_as_bytes(SRC + "bioma.bin")
	for id: String in ["valle", "ciudad", "marjal", "cordillera"]:
		# De la región ya armada: norte, sur, oeste y este, una muestra por metro.
		var land := load("res://assets/regions/%s/altura.res" % id) as TerrainData
		var half := (land.size - 1) / 2
		var line := PackedFloat32Array()
		for side: Array in [[1, -half], [1, half], [0, -half], [0, half]]:
			for i in range(-half, half + 1):
				line.append(land.height_at(i, side[1]) if side[0] == 1 else land.height_at(side[1], i))
		d.orillas[id] = line
	print("mundo ", ResourceSaver.save(d, "res://assets/mundo/mundo.res", ResourceSaver.FLAG_COMPRESS))
	_lejos()
	quit()


## malla lejana ya calculada por lejos.py: [n, m, vértices (x y z nx ny nz r g b agua), índices]...
func _lejos() -> void:
	var root := Node3D.new()
	root.name = "Lejos"
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/lejos.gdshader")
	var f := FileAccess.open(SRC + "lejos.bin", FileAccess.READ)
	for k in f.get_32():
		var n := f.get_32()
		var m := f.get_32()
		var raw := f.get_buffer(n * 40).to_float32_array()
		var verts := PackedVector3Array()
		var normals := PackedVector3Array()
		var colors := PackedColorArray()
		for i in range(0, raw.size(), 10):
			verts.append(Vector3(raw[i], raw[i + 1], raw[i + 2]))
			normals.append(Vector3(raw[i + 3], raw[i + 4], raw[i + 5]))
			colors.append(Color(raw[i + 6], raw[i + 7], raw[i + 8], raw[i + 9]))
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = f.get_buffer(m * 4).to_int32_array()
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(0, mat)
		var mi := MeshInstance3D.new()
		mi.name = "Trozo%d" % k
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		mi.owner = root
	var packed := PackedScene.new()
	packed.pack(root)
	print("lejos ", ResourceSaver.save(packed, "res://assets/regions/continente/lejos.scn", ResourceSaver.FLAG_COMPRESS))
	root.free()
