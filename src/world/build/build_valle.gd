extends RefCounted
## Assembles scenes/regions/valle.tscn (+ scenes/poi/*) from tools/mundo/out/valle. Re-runnable.

const ID := "valle"
const SRC := "res://tools/mundo/out/valle/"
const OUT := "res://assets/regions/valle/"
const POI_DIR := "res://scenes/poi/"
## suelo_bosque pasto_tierra sendero barro ceniza roca adoquin musgo
const LAYERS: Array[int] = [0, 1, 2, 3, 4, 5, 7, 11]

var kit := RegionKit.new()
var root: Region
var info: Dictionary
var roads: Dictionary


func build() -> void:
	var t0 := Time.get_ticks_msec()
	for dir: String in [OUT, POI_DIR, "res://scenes/regions/"]:
		DirAccess.make_dir_recursive_absolute(dir)
	kit.rng.seed = 7
	kit.data = TerrainBaker.bake(SRC, PackedInt32Array(LAYERS))
	info = JSON.parse_string(FileAccess.get_file_as_string(SRC + "poi.json"))
	roads = JSON.parse_string(FileAccess.get_file_as_string(SRC + "senderos.json"))
	var scatter: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SRC + "dispersion.json"))
	for species: String in scatter:
		var flat: Array = []
		for e: Array in scatter[species]:
			flat.append_array(e)
		kit.veg[species] = flat

	root = Region.new()
	root.name = "Valle"
	root.region_id = &"valle"
	var spots := kit.group(root, "Spots")
	var entries := kit.group(root, "Entradas")
	var terrain := Terrain.new()
	terrain.name = "Terrain"
	root.add_child(terrain)
	var vegetation := Vegetation.new()
	vegetation.name = "Vegetation"
	root.add_child(vegetation)
	var grass := GrassField.new()
	grass.name = "GrassField"
	root.add_child(grass)
	root.add_child((load("res://scenes/gfx/atmosphere.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE))
	_water()

	var village := PoiRescoldo.new()
	village.kit = kit
	village.spots = spots
	var places := PoiValle.new()
	places.kit = kit
	places.spots = spots
	places.info = info
	places.roads = roads
	var pois: Array[Node3D] = [village.rescoldo(), village.casa_jugador(), places.puente(), places.cruce(),
		places.fractura(), places.atalaya(), places.cripta(), places.campamento(), places.mina(),
		places.santuario_mudo(), places.cueva(), places.ermita(), places.salida_sur(), places.caminos(),
		places.secretos(), places.encuentros(), places.guarida(), places.claro_rayo(), places.camposanto(),
		places.caravana(), places.rastros()]

	var wake := PoiRescoldo.ysra_point(1.7, 1.2) # beside the bed, inside Ysra's house
	var ysra := PoiRescoldo.ysra_point(0.6, 1.0)
	_entry(entries, "inicio", wake.x, wake.y, ysra.x, ysra.y)
	_entry(entries, "cripta", 9, -181, 4, -150)
	_entry(entries, "sur", 0, 222, -10, 180)
	_entry(entries, "ciudad", 0, 222, -10, 180)
	_entry(entries, "cruce", 19, 25, 12, -30)

	# Navigation needs the POI collision, so bake before they become instances.
	var vdata := VegData.new()
	for species: String in kit.veg:
		vdata.instances[species] = PackedFloat32Array(kit.veg[species])
	var nav := _bake_nav(pois, vdata)
	ResourceSaver.save(nav, OUT + "navmesh.res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(vdata, OUT + "dispersion.res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(kit.data, OUT + "altura.res", ResourceSaver.FLAG_COMPRESS)
	terrain.data = load(OUT + "altura.res")
	vegetation.data = load(OUT + "dispersion.res")
	var region_nav := NavigationRegion3D.new()
	region_nav.name = "Navegacion"
	region_nav.navigation_mesh = load(OUT + "navmesh.res")
	root.add_child(region_nav)

	for poi in pois:
		var file := POI_DIR + String(poi.name).to_snake_case() + ".tscn"
		_own(poi, poi)
		var at := poi.position
		poi.position = Vector3.ZERO
		_save(poi, file)
		var instance := (load(file) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
		instance.position = at
		root.add_child(instance)
		poi.free()
	_own(root, root)
	_save(root, "res://scenes/regions/%s.tscn" % ID)
	root.free()

	var absent: Array = kit.missing.keys()
	for species: String in vdata.instances:
		if not ResourceLoader.exists(Vegetation.DIR + species + ".glb"):
			absent.append(species)
	absent.sort()
	FileAccess.open(SRC + "faltan.txt", FileAccess.WRITE).store_string("\n".join(PackedStringArray(absent)))
	print("modelos faltantes (sustituidos u omitidos): ", ", ".join(PackedStringArray(absent)))
	print("navmesh: %d polígonos · %.1f s" % [nav.get_polygon_count(), (Time.get_ticks_msec() - t0) / 1000.0])


func _save(node: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(node)
	assert(err == OK)
	ResourceSaver.save(packed, path)


static func _own(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		if c.scene_file_path == "":
			_own(c, owner)


func _entry(parent: Node3D, name: String, x: float, z: float, tx: float, tz: float) -> void:
	kit.add(parent, Marker3D.new(), x, z, RegionKit.face(x, z, tx, tz), 0.15, name)


# ------------------------------------------------------------------ water

func _water() -> void:
	var water := kit.group(root, "Agua")
	var river: Array = info["river"]
	var half: float = info["river_half"] + 2.8
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in river.size():
		var here := Vector2(river[i][0], river[i][1])
		var next := Vector2(river[mini(i + 1, river.size() - 1)][0], river[mini(i + 1, river.size() - 1)][1])
		var prev := Vector2(river[maxi(i - 1, 0)][0], river[maxi(i - 1, 0)][1])
		var side := (next - prev).normalized().orthogonal() * half
		for p: Vector2 in [here + side, here - side]:
			verts.append(Vector3(p.x, float(river[i][2]) - 0.05, p.y))
			normals.append(Vector3.UP)
		if i > 0:
			var a := (i - 1) * 2
			indices.append_array(PackedInt32Array([a, a + 2, a + 1, a + 1, a + 2, a + 3]))
	water.add_child(_surface("Rio", verts, normals, indices, "agua_rio"))
	for pool: Array in [["Laguna", info["pond"], "agua_rio", 3.0], ["AguaErmita", info["ermita"], "agua_pantano", 3.0]]:
		var p: Array = pool[1]
		verts = PackedVector3Array([Vector3(p[0], p[3], p[1])])
		normals = PackedVector3Array([Vector3.UP])
		indices = PackedInt32Array()
		var r: float = p[2] + pool[3]
		for i in 33:
			verts.append(Vector3(p[0] + cos(TAU * i / 32) * r, p[3], p[1] + sin(TAU * i / 32) * r))
			normals.append(Vector3.UP)
			if i > 0:
				indices.append_array(PackedInt32Array([0, i, i + 1]))
		water.add_child(_surface(pool[0], verts, normals, indices, pool[2]))


func _surface(name: String, verts: PackedVector3Array, normals: PackedVector3Array, indices: PackedInt32Array,
		mat: String) -> MeshInstance3D:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, kit.material(mat))
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# ------------------------------------------------------------------ navigation

func _bake_nav(pois: Array[Node3D], vdata: VegData) -> NavigationMesh:
	var source := NavigationMeshSourceGeometryData3D.new()
	var faces := PackedVector3Array()
	var d := kit.data
	for z in range(-250, 252, 2):
		for x in range(-250, 252, 2):
			var a := Vector3(x, d.height_at(x, z), z)
			var b := Vector3(x + 2, d.height_at(x + 2, z), z)
			var c := Vector3(x, d.height_at(x, z + 2), z + 2)
			var e := Vector3(x + 2, d.height_at(x + 2, z + 2), z + 2)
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
	var nav := NavigationMesh.new()
	nav.cell_size = 0.4
	nav.cell_height = 0.2
	nav.agent_radius = 0.4
	nav.agent_height = 2.0
	nav.agent_max_climb = 0.4
	nav.agent_max_slope = 45.0
	nav.region_min_size = 12.0
	nav.edge_max_error = 1.6
	nav.detail_sample_distance = 8.0
	nav.filter_baking_aabb = AABB(Vector3(-236, -5, -232), Vector3(472, 90, 482))
	NavigationServer3D.bake_from_source_geometry_data(nav, source)
	return nav


func _collect(node: Node, xf: Transform3D, faces: PackedVector3Array) -> void:
	if node is Area3D:
		return
	if node is Node3D:
		xf = xf * (node as Node3D).transform
	if node is CollisionShape3D and (node as CollisionShape3D).shape != null:
		_shape_faces((node as CollisionShape3D).shape, xf, faces)
	for c in node.get_children():
		_collect(c, xf, faces)


## Boxes and hulls are approximated by their bounds: enough for Recast.
func _shape_faces(shape: Shape3D, xf: Transform3D, faces: PackedVector3Array) -> void:
	var box := AABB()
	if shape is ConcavePolygonShape3D:
		for p in (shape as ConcavePolygonShape3D).get_faces():
			faces.append(xf * p)
		return
	if shape is BoxShape3D:
		var s := (shape as BoxShape3D).size
		box = AABB(-s * 0.5, s)
	elif shape is ConvexPolygonShape3D:
		var pts := (shape as ConvexPolygonShape3D).points
		box = AABB(pts[0], Vector3.ZERO)
		for p in pts:
			box = box.expand(p)
	elif shape is CylinderShape3D:
		var c := shape as CylinderShape3D
		box = AABB(Vector3(-c.radius, -c.height * 0.5, -c.radius), Vector3(c.radius * 2, c.height, c.radius * 2))
	else:
		return
	var v: Array[Vector3] = []
	for i in 8:
		v.append(xf * box.get_endpoint(i))
	# AABB.get_endpoint: bit 0 = z, bit 1 = y, bit 2 = x.
	for q: Array in [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]:
		faces.append_array(PackedVector3Array([v[q[0]], v[q[2]], v[q[1]], v[q[0]], v[q[3]], v[q[2]]]))
