extends Node3D
## Terrain patch with path, pond, cliffs, trees, grass, ruins and a crystal.

const Lib := preload("res://tests/escenas/gfx_lib.gd")
const SIZE := 160.0
const POND := Vector2(11.0, -14.0)

@export var hora := 13.0
@export var clima: StringName = &"despejado"
@export var region: StringName = &"valle"

var _noise := FastNoiseLite.new()


func height(x: float, z: float) -> float:
	var h := _noise.get_noise_2d(x, z) * 3.0
	var far := smoothstep(34.0, 66.0, Vector2(x * 1.3, z).length())
	h += far * (9.0 + _noise.get_noise_2d(x * 3.0, z * 3.0) * 7.0)
	h += smoothstep(9.0, 3.0, Vector2(x + 17.0, z + 24.0).length()) * 7.0
	h -= smoothstep(10.0, 3.0, Vector2(x, z).distance_to(POND)) * 2.6
	return h


func _path_dist(x: float, z: float) -> float:
	return absf(x - sin(z * 0.11) * 3.5 + 1.0)


func _ready() -> void:
	_noise.seed = 7
	_noise.frequency = 0.028
	Lib.atmosphere(self, region, hora, clima)
	_build_terrain()
	_build_props()
	_build_grass()
	Lib.camera(self, Vector3(0.5, height(0.5, 13.0) + 2.0, 13.0), Vector3(-1.0, 2.2, -12.0))


func _build_terrain() -> void:
	var n := 161
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c0 := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var c1 := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	for j in n:
		for i in n:
			var x := i - SIZE * 0.5
			var z := j - SIZE * 0.5
			var trunk := 1.0
			for t: Vector2 in _trees():
				trunk = minf(trunk, smoothstep(0.3, 3.2, Vector2(x, z).distance_to(t)) * 0.55 + 0.45)
			st.set_color(Color(trunk, 0, 0, 0))
			st.add_vertex(Vector3(x, height(x, z), z))
			var path := smoothstep(2.4, 0.9, _path_dist(x, z) + _noise.get_noise_2d(x * 6.0, z * 6.0) * 0.9)
			var shore := smoothstep(11.0, 7.0, Vector2(x, z).distance_to(POND))
			var patch := smoothstep(-0.15, 0.35, _noise.get_noise_2d(x * 2.3 + 40.0, z * 2.3))
			var forest := (1.0 - path) * (1.0 - shore)
			# layers: 0 suelo_bosque 1 pasto_tierra 2 sendero 3 barro | 4 ceniza 5 roca 6 grava 11 musgo
			c0.set_pixel(i, j, Color(forest * (1.0 - patch), forest * patch, path * (1.0 - shore), shore))
			var ash := smoothstep(0.2, 0.55, _noise.get_noise_2d(x * 1.7 - 80.0, z * 1.7))
			c1.set_pixel(i, j, Color(ash * forest * 0.8, 0, path * patch * 0.4, 0))
	for j in n - 1:
		for i in n - 1:
			var a := j * n + i
			for v: int in [a, a + 1, a + n + 1, a, a + n + 1, a + n]:
				st.add_index(v)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = MaterialLibrary.terrain_material(ImageTexture.create_from_image(c0),
		ImageTexture.create_from_image(c1), PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 11]),
		Vector2(-SIZE * 0.5 - 0.5, -SIZE * 0.5 - 0.5), Vector2(SIZE + 1.0, SIZE + 1.0))
	add_child(mi)
	var water := PlaneMesh.new()
	water.size = Vector2(22, 22)
	water.subdivide_width = 4
	water.subdivide_depth = 4
	Lib.mesh_node(self, water, &"agua", Vector3(POND.x, height(POND.x, POND.y) + 1.35, POND.y))


func _trees() -> Array[Vector2]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var out: Array[Vector2] = [Vector2(-7, -1), Vector2(8, -2), Vector2(-9, -13)]
	while out.size() < 40:
		var p := Vector2(rng.randf_range(-48, 48), rng.randf_range(-55, 20))
		if _path_dist(p.x, p.y) > 7.0 and p.distance_to(POND) > 12.0:
			out.append(p)
	return out


func _build_props() -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.36
	trunk.height = 4.4
	trunk.radial_segments = 10
	var crowns: Array[ArrayMesh] = [Lib.canopy(4.8, 2.3, 130, 1.5, 1), Lib.canopy(4.4, 1.9, 100, 1.4, 2)]
	var i := 0
	for p: Vector2 in _trees():
		var base := Vector3(p.x, height(p.x, p.y) - 0.15, p.y)
		Lib.mesh_node(self, trunk, &"corteza", base + Vector3(0, 2.2, 0))
		Lib.mesh_node(self, crowns[i % 2], &"hojas" if i % 3 else &"hojas_oscuras", base, i * 2.4)
		i += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for k in 26:
		var p := Vector2(rng.randf_range(-22, 22), rng.randf_range(-32, 8))
		if _path_dist(p.x, p.y) > 2.5:
			var r := rng.randf_range(0.25, 1.1)
			Lib.mesh_node(self, Lib.rock(r, k), &"roca", Vector3(p.x, height(p.x, p.y) + r * 0.25, p.y), rng.randf() * TAU)
	# Ruined arch over the path: focal point.
	var az := -17.0
	var ax := sin(az * 0.11) * 3.5 - 1.0
	for s: float in [-1.0, 1.0]:
		var x := ax + s * 2.7
		for b in 6:
			Lib.mesh_node(self, Lib.box(Vector3(1.3 - b * 0.03, 0.78, 1.3)), &"piedra_tallada",
				Vector3(x, height(x, az) + b * 0.8 - 0.1, az), rng.randf_range(-0.07, 0.07))
	Lib.mesh_node(self, Lib.box(Vector3(7.2, 0.9, 1.5)), &"piedra_tallada", Vector3(ax, height(ax, az) + 4.7, az))
	Lib.mesh_node(self, Lib.box(Vector3(2.6, 0.6, 1.4)), &"piedra_tallada", Vector3(ax - 1.4, height(ax, az) + 5.6, az), 0.1)
	var y := height(ax + 1.6, az + 1.6)
	for c: Array in [[0.0, 0.26, 1.5, 0.0], [0.34, 0.16, 0.9, -0.35], [-0.3, 0.13, 0.7, 0.45]]:
		var mi := Lib.mesh_node(self, Lib.crystal(c[1], c[2]), &"cristal_arcano", Vector3(ax + 1.6 + float(c[0]), y - 0.1, az + 1.6))
		mi.rotation.z = c[3]
	_light(Vector3(ax + 1.6, y + 1.4, az + 2.1), Color("ff2fb3"), 2.2, 8.0, 0.08)
	var fire := Vector3(-3.6, height(-3.6, 1.0), 1.0)
	Lib.mesh_node(self, Lib.box(Vector3(0.16, 1.5, 0.16)), &"madera_viga", fire)
	Lib.mesh_node(self, Lib.crystal(0.11, 0.36), &"llama", fire + Vector3(0, 1.5, 0))
	_light(fire + Vector3(0, 1.85, 0), Color("ff8a2a"), 3.0, 11.0, 0.2)


func _light(pos: Vector3, color: Color, energy: float, reach: float, flicker: float) -> void:
	var l := DynamicLight.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	l.parpadeo = flicker
	add_child(l)


func _build_grass() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var xforms: Array[Transform3D] = []
	for k in 14000:
		var x := rng.randf_range(-32, 32)
		var z := rng.randf_range(-40, 20)
		if _path_dist(x, z) < 1.8 + rng.randf() or Vector2(x, z).distance_to(POND) < 8.0:
			continue
		if _noise.get_noise_2d(x * 2.3 + 40.0, z * 2.3) < -0.12 and rng.randf() > 0.2:
			continue
		var s := rng.randf_range(0.6, 1.25)
		xforms.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, height(x, z) - 0.03, z)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Lib.grass_clump(1)
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = MaterialLibrary.get_material(&"pasto")
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
