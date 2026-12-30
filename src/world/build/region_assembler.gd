class_name RegionAssembler
extends RefCounted
## What every region builder shares: reads the baked terrain, lays water, bakes the navmesh and saves
## scenes/regions/<id>.tscn (+ scenes/poi/*). Each region's build_<id>.gd only says what goes where.

const POI_DIR := "res://scenes/poi/"

var kit := RegionKit.new()
var root: Region
var info: Dictionary
var roads: Dictionary
var spots: Node3D
var entries: Node3D
var _src: String
var _out: String
var _t0: int


## `layers`: ground textures of the eight control channels.
func begin(id: String, layers: Array[int], seed_value: int) -> void:
	_t0 = Time.get_ticks_msec()
	_src = "res://tools/mundo/out/%s/" % id
	_out = "res://assets/regions/%s/" % id
	for dir: String in [_out, POI_DIR, "res://scenes/regions/"]:
		DirAccess.make_dir_recursive_absolute(dir)
	kit.region = id
	kit.rng.seed = seed_value
	kit.data = TerrainBaker.bake(_src, PackedInt32Array(layers))
	info = JSON.parse_string(FileAccess.get_file_as_string(_src + "poi.json"))
	roads = JSON.parse_string(FileAccess.get_file_as_string(_src + "senderos.json"))
	var scatter: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_src + "dispersion.json"))
	for species: String in scatter:
		var flat: Array = []
		for e: Array in scatter[species]:
			flat.append_array(e)
		kit.veg[species] = flat
	root = Region.new()
	root.name = id.capitalize()
	root.region_id = StringName(id)
	spots = kit.group(root, "Spots")
	entries = kit.group(root, "Entradas")
	for piece: Array in [[Terrain.new(), "Terrain"], [Vegetation.new(), "Vegetation"], [GrassField.new(), "GrassField"]]:
		(piece[0] as Node).name = piece[1]
		root.add_child(piece[0])
	root.add_child((load("res://scenes/gfx/atmosphere.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE))


func finish(pois: Array[Node3D]) -> void:
	for poi in pois:
		if not (poi.name as String).begins_with("Puente") and not (poi.name as String).begins_with("Murallas"):
			_free_roads(poi, poi)
	_free_roads_of_trees()
	_calm_shrines(pois)
	# Navigation needs the POI collision, so bake before they become instances.
	var vdata := VegData.new()
	for species: String in kit.veg:
		vdata.instances[species] = PackedFloat32Array(kit.veg[species])
	VegVariar.apply(vdata, kit.region)
	var navs := _bake_nav(pois, vdata)
	for i in navs.size():
		ResourceSaver.save(navs[i], _out + "navmesh_%d.res" % i, ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(vdata, _out + "dispersion.res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(kit.data, _out + "altura.res", ResourceSaver.FLAG_COMPRESS)
	(root.get_node(^"Terrain") as Terrain).data = load(_out + "altura.res")
	(root.get_node(^"Vegetation") as Vegetation).data = load(_out + "dispersion.res")
	for i in navs.size():
		var region_nav := NavigationRegion3D.new()
		region_nav.name = "Navegacion%d" % i
		region_nav.navigation_mesh = load(_out + "navmesh_%d.res" % i)
		region_nav.use_edge_connections = i >= _mouths # las bocas se unen con las de la región vecina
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
	_save(root, "res://scenes/regions/%s.tscn" % kit.region)
	root.free()

	var absent: Array = kit.missing.keys()
	for species: String in vdata.instances:
		if not ResourceLoader.exists(Vegetation.DIR + species + ".glb"):
			absent.append(species)
	absent.sort()
	FileAccess.open(_src + "faltan.txt", FileAccess.WRITE).store_string("\n".join(PackedStringArray(absent)))
	for name: String in kit._materials:
		if MaterialLibrary.get_material(StringName(name)) == null:
			print("MATERIAL SIN DEFINIR: ", name)
	print("modelos faltantes (sustituidos u omitidos): ", ", ".join(PackedStringArray(absent)))
	var polygons := navs.map(func(n: NavigationMesh) -> int: return n.get_polygon_count())
	print("navmesh: %s polígonos · %.1f s" % [polygons, (Time.get_ticks_msec() - _t0) / 1000.0])


## Whoever gallops down a road should not find a cart on it: loose pieces step aside, fences open.
const FIXED := ["casa", "taberna", "arco", "puente", "torre", "edificio", "puerta", "Tienda", "Local", "Derrumbe", "piso", "muralla", "Barricada", "Rampa", "Tablon"]


func _free_roads(poi: Node3D, node: Node3D) -> void:
	for c in node.get_children():
		var n := c as Node3D
		if n == null or FIXED.any(func(f: String) -> bool: return String(n.name).begins_with(f)):
			continue
		var at := Vector2(poi.position.x, poi.position.z) + Vector2(n.position.x, n.position.z)
		if node != poi or n is Area3D and not n is Interactable:
			continue
		var r := _girth(n)
		if r <= 0.0:
			continue
		var from := n.position
		for name: String in roads:
			var half: float = roads[name]["half"]
			var pts: Array = roads[name]["points"]
			for q: Array in pts:
				var road := Vector2(q[0], q[2])
				var gap := road.distance_to(at) - half - 0.35 - r
				if gap >= 0.0 or absf(float(q[1]) - (poi.position.y + n.position.y)) > 3.0:
					continue
				if String(n.name).begins_with("cerca"):
					node.remove_child(n)
					n.free()
					n = null
					break
				if gap < -5.0:
					continue
				var out := (at - road).normalized() if at.distance_to(road) > 0.05 else Vector2.RIGHT
				var to := at - out * gap
				n.position += Vector3(to.x - at.x, kit.y(to.x, to.y) - kit.y(at.x, at.y), to.y - at.y)
				at = to
			if n == null:
				break
		if n != null and n.position != from: # lo encendido se corre con lo que lo sostiene
			for other in node.get_children():
				if (other is FlameFx or other is Light3D or other is GPUParticles3D) and Vector2(other.position.x - from.x, other.position.z - from.z).length() < 0.8:
					other.position += n.position - from


## A shrine is a place to rest and a neighbour is somebody to talk to: no roaming pack waits within sight of either.
func _calm_shrines(pois: Array[Node3D]) -> void:
	const GAP := 30.0
	var shrines: Array[Vector2] = []
	for poi in pois:
		for s: Node in poi.find_children("*", "Node3D", true, false):
			if s is Shrine or s is Npc:
				shrines.append(Vector2(poi.position.x, poi.position.z) + Vector2((s as Node3D).position.x, (s as Node3D).position.z))
	for poi in pois:
		if not (poi.name.begins_with("Encuentros") or poi.name.begins_with("Patrullas")):
			continue
		for n: Node in poi.get_children():
			var sp := n as EnemySpawner
			if sp == null or sp.only_quest != &"":
				continue
			var at := Vector2(poi.position.x + sp.position.x, poi.position.z + sp.position.z)
			if shrines.all(func(q: Vector2) -> bool: return q.distance_to(at) >= GAP):
				continue
			for k in 200:
				var to := at + Vector2.from_angle(k * 2.4) * k * 0.35
				if shrines.any(func(q: Vector2) -> bool: return q.distance_to(to) < GAP) or absf(kit.y(to.x, to.y) - kit.y(at.x, at.y)) > 5.0 \
						or kit.data.normal_at(to.x, to.y).y < 0.9 or kit.data.surface[kit.data.index_at(to.x, to.y)] == 4:
					continue
				sp.position = Vector3(to.x, kit.y(to.x, to.y), to.y) - poi.position
				break


func _free_roads_of_trees() -> void:
	var near := {}
	for name: String in roads:
		for q: Array in roads[name]["points"]:
			var at := Vector3(q[0], q[2], roads[name]["half"])
			(near.get_or_add(Vector2i(floori(at.x / 8.0), floori(at.y / 8.0)), []) as Array).append(at)
	for species: String in kit.veg:
		var m := Vegetation.model(species)
		if m.is_empty() or (m["shapes"] as Array).is_empty():
			continue
		var r := 0.0
		for s: Array in m["shapes"]:
			var box := (s[0] as Shape3D).get_debug_mesh().get_aabb()
			for i in 8:
				var p := (s[1] as Transform3D) * box.get_endpoint(i)
				if p.y < 2.5:
					r = maxf(r, Vector2(p.x, p.z).length() * float(m["scale"]) * 0.8)
		var list: Array = kit.veg[species]
		var out: Array = []
		for i in range(0, list.size(), 5):
			var at := Vector2(list[i], list[i + 2])
			var cell := Vector2i(floori(at.x / 8.0), floori(at.y / 8.0))
			var clear := true
			for k in 9:
				for q: Vector3 in near.get(cell + Vector2i(k % 3 - 1, k / 3 - 1), []):
					if Vector2(q.x, q.y).distance_to(at) < q.z + 0.4 + r * float(list[i + 4]):
						clear = false
			if clear:
				out.append_array(list.slice(i, i + 5))
		kit.veg[species] = out


## How far its collision reaches from its origin, on the plan. 0 = nothing solid.
static func _girth(node: Node3D) -> float:
	var r := 0.0
	var solids: Array = node.find_children("*", "CollisionShape3D", true, false)
	for s: CollisionShape3D in solids:
		if s.shape == null or s.get_parent() is Area3D:
			continue
		var xf := Transform3D(node.basis, Vector3.ZERO)
		var chain: Array[Node3D] = []
		var up: Node = s
		while up != node:
			if up is Node3D:
				chain.push_front(up)
			up = up.get_parent()
		for c in chain:
			xf *= c.transform
		var box := s.shape.get_debug_mesh().get_aabb()
		for i in 8:
			var p := xf * box.get_endpoint(i)
			r = maxf(r, Vector2(p.x, p.z).length())
	if node is Interactable and r == 0.0:
		return 0.6
	return r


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


func entry(name: String, x: float, z: float, tx: float, tz: float) -> void:
	kit.add(entries, Marker3D.new(), x, z, RegionKit.face(x, z, tx, tz), 0.15, name)


# ------------------------------------------------------------------ water

## Every watercourse as a ribbon, its waterfalls, and round pools: [name, index in info.pools, material].
func water(pools: Array = []) -> void:
	var group := kit.group(root, "Agua")
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var courses: Array = [[info["river_half"], info["river"]]]
	courses.append_array(info.get("streams", []))
	var voice := RiverVoice.new()
	voice.name = "Rumor"
	for i in courses.size():
		verts = PackedVector3Array()
		normals = PackedVector3Array()
		indices = PackedInt32Array()
		var line: Array = courses[i][1]
		var half := float(courses[i][0]) + 2.4
		for k in line.size():
			if k % 4 == 0:
				voice.points.append(Vector3(line[k][0], line[k][2], line[k][1]))
			var here := Vector2(line[k][0], line[k][1])
			var next := Vector2(line[mini(k + 1, line.size() - 1)][0], line[mini(k + 1, line.size() - 1)][1])
			var prev := Vector2(line[maxi(k - 1, 0)][0], line[maxi(k - 1, 0)][1])
			var ahead := (next - prev).normalized()
			if k % 4 == 0:
				voice.flow.append(ahead)
			var level := float(line[k][2]) - 0.05
			# At a waterfall the ribbon ends at the lip and starts again below: the falling sheet joins them.
			var broken := k > 0 and float(line[k - 1][2]) - float(line[k][2]) > 1.2
			if broken:
				_across(verts, normals, prev + ahead * 0.4, ahead, half, float(line[k - 1][2]) - 0.05)
				_strip(indices, verts.size())
				_across(verts, normals, prev + ahead * 0.4, ahead, half, level)
			_across(verts, normals, here, ahead, half, level)
			if k > 0:
				_strip(indices, verts.size())
		group.add_child(_surface("Rio" if i == 0 else "Arroyo%d" % i, verts, normals, indices, "agua_rio"))
	for f: Array in info.get("falls", []):
		var fall := Waterfall.new()
		fall.name = "Cascada"
		fall.height = float(f[2]) - float(f[3])
		fall.half = float(f[6]) + 0.5
		fall.reach = clampf(fall.height * 0.24, 0.9, 3.0)
		fall.position = Vector3(f[0], float(f[3]) - 0.05, f[1])
		fall.rotation.y = atan2(-float(f[4]), -float(f[5]))
		group.add_child(fall, true)
	group.add_child(voice)
	for pool: Array in pools:
		var p: Array = info["pools"][pool[1]]
		verts = PackedVector3Array([Vector3(p[0], p[3], p[1])])
		normals = PackedVector3Array([Vector3.UP])
		indices = PackedInt32Array()
		var r: float = p[2] + 3.0
		for i in 33:
			verts.append(Vector3(p[0] + cos(TAU * i / 32) * r, p[3], p[1] + sin(TAU * i / 32) * r))
			normals.append(Vector3.UP)
			if i > 0:
				indices.append_array(PackedInt32Array([0, i, i + 1]))
		group.add_child(_surface(pool[0], verts, normals, indices, pool[2]))


static func _across(verts: PackedVector3Array, normals: PackedVector3Array, at: Vector2, ahead: Vector2, half: float, level: float) -> void:
	var side := ahead.orthogonal() * half
	for p: Vector2 in [at + side, at - side]:
		verts.append(Vector3(p.x, level, p.y))
		normals.append(Vector3.UP)


## Quad between the last two cross sections.
static func _strip(indices: PackedInt32Array, count: int) -> void:
	var a := count - 4
	indices.append_array(PackedInt32Array([a, a + 2, a + 1, a + 1, a + 2, a + 3]))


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

const TILE := 272.0 ## one Recast mesh holds 65k vertices: a big region is baked in tiles that meet edge to edge
const SEAM := 4.0

var _mouths := 0 ## desde este índice, las baldosas de las bocas de los desfiladeros


func _bake_nav(pois: Array[Node3D], vdata: VegData) -> Array[NavigationMesh]:
	var source := NavigationMeshSourceGeometryData3D.new()
	var faces := PackedVector3Array()
	var d := kit.data
	var half := (d.size - 1) / 2
	for z in range(-half + 6, half - 4, 2):
		for x in range(-half + 6, half - 4, 2):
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
	var side := ceilf(half * 2.0 / TILE)
	var out: Array[NavigationMesh] = []
	for i in int(side * side):
		var from := Vector2(-half + (i % int(side)) * TILE, -half + (i / int(side)) * TILE)
		var to := (from + Vector2.ONE * TILE).clamp(Vector2(-half + 20, -half + 24), Vector2(half - 20, half - 6))
		from = from.clamp(Vector2(-half + 20, -half + 24), Vector2(half - 20, half - 6))
		out.append(_bake_tile(source, AABB(Vector3(from.x, -5, from.y), Vector3(to.x - from.x, 95, to.y - from.y)).grow(SEAM)))
	_mouths = out.size()
	_bake_mouths(source, out, half)
	for i in range(1, int(side)):
		_weld(out, 0, -half + i * TILE)
		_weld(out, 2, -half + i * TILE)
	_prune(out)
	return out


## The tiles stop short of the rim; in each gorge that leaves the region one more tile reaches the shared edge,
## so the path goes on into the neighbour. `source` is left as it was for the other tiles.
func _bake_mouths(source: NavigationMeshSourceGeometryData3D, out: Array[NavigationMesh], half: int) -> void:
	var d := kit.data
	for p: Array in info.get("pasos", []):
		for end: Array in [[p[0], p[1], p[2]], [p[3], p[4], p[5]]]:
			var axis := 0 if absf(end[0]) >= half else 2
			var at := Vector2(end[0], end[1])
			if absf(at[axis / 2]) < half:
				continue
			var side := signf(at[axis / 2])
			# Where the main tiles end on that side.
			var line := -half + 20.0 if side < 0 else half - 20.0
			if axis == 2:
				line = -half + 24.0 if side < 0 else half - 6.0
			var wide: float = p[6] + 1.5
			var across: float = at[1 - axis / 2]
			var from := Vector2(minf(line, side * half), across - wide)
			var size := Vector2(absf(side * half - line), wide * 2.0)
			if axis == 2:
				from = Vector2(across - wide, minf(line, side * half))
				size = Vector2(wide * 2.0, absf(side * half - line))
			var faces := PackedVector3Array()
			var grown := Rect2(from, size).grow(SEAM + 2.0)
			for z in range(int(grown.position.y), int(grown.end.y), 2):
				for x in range(int(grown.position.x), int(grown.end.x), 2):
					var a := Vector3(x, d.height_at(x, z), z)
					var b := Vector3(x + 2, d.height_at(x + 2, z), z)
					var c := Vector3(x, d.height_at(x, z + 2), z + 2)
					var e := Vector3(x + 2, d.height_at(x + 2, z + 2), z + 2)
					faces.append_array(PackedVector3Array([a, b, c, b, e, c]))
			var local := NavigationMeshSourceGeometryData3D.new()
			local.merge(source)
			local.add_faces(faces, Transform3D.IDENTITY)
			# Up to a bit over the gorge floor: the tops of the cliffs are not places.
			var box := AABB(Vector3(from.x, -5, from.y), Vector3(size.x, maxf(p[2], p[5]) + 9.0, size.y))
			out.append(_bake_tile(local, box.grow(SEAM)))
			_weld(out, axis, line)


## The engine joins an edge to two polygons at most and leaves any other loose: where three meet, the smallest one goes.
func _prune(navs: Array[NavigationMesh]) -> void:
	var users := {} # edge -> [[tile, polygon]…]
	for t in navs.size():
		var v := navs[t].get_vertices()
		for i in navs[t].get_polygon_count():
			var poly := navs[t].get_polygon(i)
			for j in poly.size():
				var a := v[poly[j]].snappedf(0.01)
				var b := v[poly[(j + 1) % poly.size()]].snappedf(0.01)
				var key := [a, b] if a < b else [b, a]
				if not users.has(key):
					users[key] = []
				users[key].append(Vector2i(t, i))
	var out := {} # tile -> {polygon: true}
	for key: Array in users:
		var left: Array = (users[key] as Array).filter(func(q: Vector2i) -> bool: return not (out.get(q.x, {}) as Dictionary).has(q.y))
		left.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _area(navs[a.x], a.y) < _area(navs[b.x], b.y))
		while left.size() > 2:
			var q: Vector2i = left.pop_front()
			(out.get_or_add(q.x, {}) as Dictionary)[q.y] = true
	for t: int in out:
		var keep: Array[PackedInt32Array] = []
		for i in navs[t].get_polygon_count():
			if not (out[t] as Dictionary).has(i):
				keep.append(navs[t].get_polygon(i))
		navs[t].clear_polygons()
		for poly in keep:
			navs[t].add_polygon(poly)


static func _area(nav: NavigationMesh, i: int) -> float:
	var v := nav.get_vertices()
	var poly := nav.get_polygon(i)
	var sum := Vector3.ZERO
	for j in range(1, poly.size() - 1):
		sum += (v[poly[j]] - v[poly[0]]).cross(v[poly[j + 1]] - v[poly[0]])
	return sum.length() * 0.5


## Sews the tiles along the line `axis` = `at`: both sides get the same vertices there, so their polygons share whole edges.
## The engine can also join loose edges by itself, but it compares each one with every other: half a minute for a city.
func _weld(navs: Array[NavigationMesh], axis: int, at: float) -> void:
	const NEAR := 0.25
	const STOREY := 1.5 # further apart than this it is another floor (a roof over the street), never the same point
	var along := 2 - axis
	var marks: Array[Vector4] = [] # (along, height, tile, vertex)
	for n in navs.size():
		var from := navs[n].vertices
		for i in from.size():
			if absf(from[i][axis] - at) < NEAR:
				marks.append(Vector4(from[i][along], from[i].y, n, i))
	marks.sort()
	var line: Array[float] = []
	var high: Array[float] = []
	var places: Array[Dictionary] = [] # per tile: vertex index -> place in `line`
	for n in navs.size():
		places.append({})
	for m in marks:
		var k := line.size() - 1
		while k >= 0 and m.x - line[k] <= 0.35 and absf(m.y - high[k]) > STOREY:
			k -= 1
		if k < 0 or m.x - line[k] > 0.35:
			k = line.size()
			line.append(m.x)
			high.append(m.y)
		places[int(m.z)][int(m.w)] = k
	for n in navs.size():
		var nav := navs[n]
		var verts := nav.vertices
		var on := places[n]
		for i: int in on:
			verts[i] = _seam_point(axis, at, line[on[i]], high[on[i]])
		if on.is_empty():
			continue
		var extra := {}
		var polygons: Array[PackedInt32Array] = []
		for p in nav.get_polygon_count():
			var poly := nav.get_polygon(p)
			if Array(poly).all(func(i: int) -> bool: return on.has(i)):
				continue # a sliver flattened onto the seam: it would take the edge its neighbours have to share
			var out := PackedInt32Array()
			for j in poly.size():
				var a := poly[j]
				var b := poly[(j + 1) % poly.size()]
				if out.is_empty() or verts[out[-1]] != verts[a]:
					out.append(a)
				if not (on.has(a) and on.has(b)):
					continue
				var step := signi(int(on[b]) - int(on[a]))
				var k: int = int(on[a]) + step
				while step != 0 and k != int(on[b]):
					var part := inverse_lerp(verts[a][along], verts[b][along], line[k])
					if part > 0.0 and part < 1.0 and absf(lerpf(verts[a].y, verts[b].y, part) - high[k]) < STOREY:
						if not extra.has(k):
							extra[k] = verts.size()
							verts.append(_seam_point(axis, at, line[k], high[k]))
						out.append(extra[k])
					k += step
			if out.size() > 1 and verts[out[0]] == verts[out[-1]]:
				out.remove_at(out.size() - 1)
			if out.size() >= 3:
				polygons.append(out)
		nav.clear_polygons()
		nav.vertices = verts
		for p in polygons:
			nav.add_polygon(p)


static func _seam_point(axis: int, at: float, along: float, y: float) -> Vector3:
	var v := Vector3.ZERO
	v[axis] = at
	v[2 - axis] = along
	v.y = y
	return v


func _bake_tile(source: NavigationMeshSourceGeometryData3D, box: AABB) -> NavigationMesh:
	var nav := NavigationMesh.new()
	nav.border_size = SEAM - 0.01 # a hair less: it is rounded up to whole cells
	nav.cell_size = 0.4
	nav.cell_height = 0.2
	nav.agent_radius = 0.4
	nav.agent_height = 2.0
	nav.agent_max_climb = 0.4
	nav.agent_max_slope = 45.0
	nav.region_min_size = 12.0
	nav.edge_max_error = 2.2
	nav.detail_sample_distance = 10.0
	nav.detail_sample_max_error = 2.0
	nav.filter_baking_aabb = box
	NavigationServer3D.bake_from_source_geometry_data(nav, source)
	return nav


func _collect(node: Node, xf: Transform3D, faces: PackedVector3Array) -> void:
	if node is Area3D or node.has_meta(&"sin_navmesh"):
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
