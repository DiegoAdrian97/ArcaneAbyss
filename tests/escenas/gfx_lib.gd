extends RefCounted
## Placeholder geometry for the rendering test scenes.

static func mesh_node(parent: Node, mesh: Mesh, material: StringName, pos: Vector3, rot_y: float = 0.0, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = MaterialLibrary.get_material(material)
	mi.position = pos
	mi.rotation.y = rot_y
	mi.scale = scale
	parent.add_child(mi)
	return mi


static func quad(st: SurfaceTool, p: Array[Vector3], uv: Array[Vector2], n: Vector3, c: Color) -> void:
	for i: int in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(uv[i])
		st.set_color(c)
		st.add_vertex(p[i])


## Box centred on its base, box-projected UVs (1 UV = 2 m), edge wear and AO in vertex colours.
static func box(size: Vector3, bevel: float = 0.06) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := size * 0.5
	var mid := Vector3(0, half.y, 0)
	for axis in 3:
		for s: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = s
			var u := Vector3.ZERO
			var v := Vector3.ZERO
			u[(axis + 1) % 3] = 1.0
			v[(axis + 2) % 3] = 1.0
			if s < 0.0:
				var t := u
				u = v
				v = t
			var hu := absf(u.dot(half))
			var hv := absf(v.dot(half))
			var c := mid + n * absf(n.dot(half))
			var p: Array[Vector3] = [c - u * hu - v * hv, c - u * hu + v * hv, c + u * hu + v * hv, c + u * hu - v * hv]
			var uv: Array[Vector2] = []
			for q in p:
				uv.append(Vector2(q.dot(u), q.dot(v)) / 2.0)
			quad(st, p, uv, n, Color(1, 1, minf(bevel * 4.0, 1.0) * 0.2, 0))
	st.generate_tangents()
	return st.commit()


static func rock(radius: float, seed_value: int) -> ArrayMesh:
	var fn := FastNoiseLite.new()
	fn.seed = seed_value
	fn.frequency = 0.7 / radius
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 1.6
	sphere.radial_segments = 14
	sphere.rings = 8
	var arr := sphere.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i] *= 1.0 + fn.get_noise_3dv(verts[i]) * 0.8
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in arr[Mesh.ARRAY_INDEX]:
		var p := verts[i]
		st.set_smooth_group(-1)
		st.set_uv(Vector2(p.x + p.z, p.y) / 3.0)
		st.set_color(Color(clampf(0.6 + p.y / radius, 0.3, 1.0), 1, 0, 0))
		st.add_vertex(p)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


## Six-sided crystal prism with a pointed tip.
static func crystal(radius: float, height: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3(0, height, 0)
	for i in 6:
		var a := Vector3(cos(i * TAU / 6.0), 0, sin(i * TAU / 6.0))
		var b := Vector3(cos((i + 1) * TAU / 6.0), 0, sin((i + 1) * TAU / 6.0))
		var p0 := a * radius * 0.75
		var p1 := b * radius * 0.75
		var p2 := b * radius + Vector3(0, height * 0.72, 0)
		var p3 := a * radius + Vector3(0, height * 0.72, 0)
		for v: Vector3 in [p0, p1, p2, p0, p2, p3, p3, p2, top]:
			st.set_smooth_group(-1)
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Canopy of crossed leaf cards inside an ellipsoid.
static func canopy(center_y: float, radius: float, cards: int, card: float, seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in cards:
		var dir := Vector3(rng.randfn(), rng.randfn() * 0.7, rng.randfn()).normalized()
		var c := Vector3(0, center_y, 0) + dir * radius * rng.randf_range(0.45, 1.0)
		var u := dir.cross(Vector3.UP).normalized().rotated(dir, rng.randf_range(-0.8, 0.8)) * card * 0.5
		var v := u.cross(dir).normalized() * card * 0.5
		var p: Array[Vector3] = [c - u + v, c + u + v, c + u - v, c - u - v]
		var uv: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
		quad(st, p, uv, dir, Color(1, 1, 0, 0.8))
	return st.commit()


static func grass_clump(seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 11:
		var base := Vector3(rng.randf_range(-0.22, 0.22), 0, rng.randf_range(-0.22, 0.22))
		var yaw := rng.randf() * TAU
		var side := Vector3(cos(yaw), 0, sin(yaw)) * 0.022
		var lean := Vector3(rng.randf_range(-0.14, 0.14), 0, rng.randf_range(-0.14, 0.14))
		var h := rng.randf_range(0.28, 0.58)
		var mid := base + lean * 0.35 + Vector3(0, h * 0.6, 0)
		for v: Vector3 in [base - side, base + side, mid + side * 0.7, base - side, mid + side * 0.7, mid - side * 0.7,
				mid - side * 0.7, mid + side * 0.7, base + lean + Vector3(0, h, 0)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()


static func camera(parent: Node, pos: Vector3, look: Vector3, fov: float = 75.0) -> Camera3D:
	var c := Camera3D.new()
	c.fov = fov
	parent.add_child(c)
	c.look_at_from_position(pos, look)
	c.make_current()
	return c


static func atmosphere(parent: Node, region: StringName, hora: float, clima: StringName) -> Node3D:
	var quality := parent.get_node_or_null(^"/root/GfxQuality")
	if quality != null:
		quality.call(&"apply", "alto")
		quality.set(&"dynamic", false)
	# Atmosphere follows GameSession.world when it exists: write the requested moment there.
	var gs := parent.get_node_or_null(^"/root/GameSession")
	var world: Object = gs.get("world") if gs != null else null
	if world != null:
		world.set("hour", hora)
		world.set("weather", clima)
		world.set("region", region)
	var a: Node3D = (load("res://scenes/gfx/atmosphere.tscn") as PackedScene).instantiate()
	a.set(&"region_id", region)
	a.set(&"hora", hora)
	a.set(&"avanzar_hora", false)
	a.set(&"clima_inicial", clima)
	parent.add_child(a)
	return a
