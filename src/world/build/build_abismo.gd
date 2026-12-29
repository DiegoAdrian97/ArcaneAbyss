extends RegionAssembler
## Arma scenes/regions/abismo.tscn (+ scenes/poi/abismo_*) con tools/mundo/out/abismo. Se puede repetir.
##   python3 tools/mundo/abismo.py && tools/gd run -s res://src/world/build/region_builder.gd -- abismo

const LAYERS: Array[int] = [0, 1, 2, 3, 4, 5, 7, 11]
const SOLID := 30.0 ## por debajo de esto no hay plataforma: es vacío


func build() -> void:
	begin("abismo", LAYERS, 33)
	# Sin mallas de terreno: las plataformas las dibuja poi_abismo y el resto es vacío.
	kit.data.meshes.clear()
	var places := (load("res://src/world/build/poi_abismo.gd") as GDScript).new() as PoiBase
	places.kit = kit
	places.spots = spots
	var pois: Array[Node3D] = []
	pois.assign(places.call(&"todo", info))
	var rules := (load("res://src/world/build/poi_abismo_reglas.gd") as GDScript).new() as Node3D
	rules.name = "Reglas"
	root.add_child(rules)
	entry("inicio", 0, 9, 0, -20)
	entry("ciudad", 0, 9, 0, -20)
	entry("pozo", 0, -3, 0, 30)
	finish(pois)


## Solo lo pisable: el fondo del vacío no se camina. Una sola baldosa, son pocas plataformas.
func _bake_nav(pois: Array[Node3D], vdata: VegData) -> Array[NavigationMesh]:
	var source := NavigationMeshSourceGeometryData3D.new()
	var faces := PackedVector3Array()
	var d := kit.data
	var half := (d.size - 1) / 2
	for z in range(-half, half):
		for x in range(-half, half):
			var a := Vector3(x, d.height_at(x, z), z)
			var b := Vector3(x + 1, d.height_at(x + 1, z), z)
			var c := Vector3(x, d.height_at(x, z + 1), z + 1)
			var e := Vector3(x + 1, d.height_at(x + 1, z + 1), z + 1)
			if minf(minf(a.y, b.y), minf(c.y, e.y)) > SOLID:
				faces.append_array(PackedVector3Array([a, b, c, b, e, c]))
	for poi in pois:
		_collect(poi, Transform3D.IDENTITY, faces)
	for species: String in vdata.instances:
		var m := Vegetation.model(species)
		if m.is_empty():
			continue
		var list: PackedFloat32Array = vdata.instances[species]
		for i in range(0, list.size(), 5):
			var xf := Vegetation.transform_of(list, i, m["scale"])
			for s: Array in m["shapes"]:
				_shape_faces(s[0], xf * (s[1] as Transform3D), faces)
	source.add_faces(faces, Transform3D.IDENTITY)
	return [_bake_tile(source, AABB(Vector3(-half + 8, 20, -half + 8), Vector3(half * 2 - 16, 70, half * 2 - 16)).grow(SEAM))]
