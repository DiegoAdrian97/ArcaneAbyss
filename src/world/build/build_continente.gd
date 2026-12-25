extends RefCounted
## assets/regions/continente/lejos.scn: the land beyond the playable regions, from tools/mundo/continente.py.
##   python3 tools/mundo/continente.py && tools/gd run -s res://src/world/build/region_builder.gd -- continente

const SRC := "res://tools/mundo/out/continente/"
const OUT := "res://assets/regions/continente/lejos.scn"

func build() -> void:
	var root := Node3D.new()
	root.name = "Lejos"
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/lejos.gdshader")
	var f := FileAccess.open(SRC + "malla.bin", FileAccess.READ)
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
		_add(root, mesh, "Trozo%d" % k)
	_trees(root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, OUT, ResourceSaver.FLAG_COMPRESS)
	root.free()
	print("continente listo")

func _add(root: Node3D, mesh: Mesh, name: String) -> void:
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	mi.owner = root

## Same silhouettes the regions use for their distant trees, so the forest does not stop at the rim.
func _trees(root: Node3D) -> void:
	var list := FileAccess.get_file_as_bytes(SRC + "arboles.bin").to_float32_array()
	var cells := {}
	for i in range(0, list.size(), 5):
		var kind: int = (i / 5) % 3
		(cells.get_or_add(Vector3i(floori(list[i] / 128.0), floori(list[i + 2] / 128.0), kind), []) as Array).append(
			Transform3D(Basis(Vector3.UP, list[i + 3]).scaled(Vector3.ONE * list[i + 4]), Vector3(list[i], list[i + 1], list[i + 2])))
	for cell: Vector3i in cells:
		var lods: Array = Vegetation.model(["arbol_bosque_a", "arbol_bosque_b", "arbol_bosque_c"][cell.z]).lods
		var all: Array = cells[cell]
		var center: Vector3 = (all[0] as Transform3D).origin
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = lods[2]
		mm.instance_count = all.size()
		for i in all.size():
			var xf: Transform3D = all[i]
			xf.origin -= center
			mm.set_instance_transform(i, xf)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Arboles_%d_%d_%d" % [cell.x, cell.y, cell.z]
		mmi.multimesh = mm
		mmi.position = center
		mmi.visibility_range_end = 480.0
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mmi)
		mmi.owner = root
