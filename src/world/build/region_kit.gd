class_name RegionKit
extends RefCounted
## Placement helpers for region builders. All coordinates are world space; parents are POI roots at the origin of
## their POI (translation only), so local = world - parent.position.

const MODEL_DIRS: Array[String] = ["res://assets/models/env/aldea/", "res://assets/models/env/ruinas/",
	"res://assets/models/env/cripta/", "res://assets/models/env/ciudad/"]

var data: TerrainData
var region := "valle" ## prefix of every persistent id
var veg: Dictionary = {}
var missing: Dictionary = {}
var rng := RandomNumberGenerator.new()

var _materials: Dictionary = {}
var _meshes: Dictionary = {}


func y(x: float, z: float) -> float:
	return data.height_at(x, z)


func group(parent: Node, name: String, x: float = 0.0, z: float = 0.0) -> Node3D:
	var g := Node3D.new()
	g.name = name
	if x != 0.0 or z != 0.0:
		g.position = Vector3(x, y(x, z), z)
	parent.add_child(g, true)
	return g


## Adds `node` at world (x, ground + dy, z).
func add(parent: Node3D, node: Node3D, x: float, z: float, yaw: float = 0.0, dy: float = 0.0, name: String = "") -> Node3D:
	node.position = Vector3(x, y(x, z) + dy, z) - parent.position
	node.rotation.y = yaw
	if name != "":
		node.name = name
	parent.add_child(node, true)
	return node


## Yaw so that the node's front (-Z) looks from (x,z) towards (tx,tz).
static func face(x: float, z: float, tx: float, tz: float) -> float:
	return atan2(x - tx, z - tz)


## Art-kit model: first existing name. Otherwise `fallback` builds a stand-in and the name is reported.
func piece(parent: Node3D, names: Array, x: float, z: float, yaw: float = 0.0, fallback := Callable(),
		scale: float = 1.0, dy: float = 0.0) -> Node3D:
	var node: Node3D = null
	for i in names.size():
		for dir in MODEL_DIRS:
			var path: String = dir + String(names[i]) + ".glb"
			if ResourceLoader.exists(path):
				node = (load(path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
				break
		if node != null:
			break
		missing[names[i]] = true
	if node == null:
		if not fallback.is_valid():
			return null
		node = fallback.call()
		node.scale = Vector3.ONE * scale
	else:
		node.scale = Vector3.ONE * scale
	return add(parent, node, x, z, yaw, dy, String(names[0]))


## Instanced scatter model (nat kit), drawn and collided by Vegetation.
func scatter(species: String, x: float, z: float, scale: float = 1.0, yaw: float = -1.0, dy: float = 0.0) -> void:
	var list: Array = veg.get_or_add(species, [])
	list.append_array([x, y(x, z) + dy, z, rng.randf() * TAU if yaw < 0.0 else yaw, scale])


# ------------------------------------------------------------------ primitives (named materials, baked UV and AO)

func material(name: String) -> StandardMaterial3D:
	if not _materials.has(name):
		var m := StandardMaterial3D.new()
		m.resource_name = name
		_materials[name] = m
	return _materials[name]


func _commit(verts: PackedVector3Array, mat: String) -> ArrayMesh:
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	for i in range(0, verts.size(), 3):
		var n := (verts[i + 2] - verts[i]).cross(verts[i + 1] - verts[i]).normalized()
		for k in 3:
			var p := verts[i + k]
			normals.append(n)
			var a := n.abs()
			uvs.append((Vector2(p.x, p.z) if a.y > maxf(a.x, a.z) else (Vector2(p.z, -p.y) if a.x > a.z else Vector2(p.x, -p.y))) / 2.0)
			colors.append(Color(clampf(0.55 + p.y * 0.3, 0.55, 1.0), 0.0, 0.0, 0.0))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays)
	st.generate_tangents()
	var mesh := st.commit()
	mesh.surface_set_material(0, material(mat))
	mesh.surface_set_name(0, mat)
	return mesh


static func _quad(v: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	v.append_array(PackedVector3Array([a, b, c, a, c, d])) # clockwise seen from outside


func _mesh_node(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	return mi


## Box with its base at `at`.
func box(size: Vector3, mat: String, at := Vector3.ZERO) -> MeshInstance3D:
	var key := "box%s%s" % [size, mat]
	if not _meshes.has(key):
		var h := size * Vector3(0.5, 1.0, 0.5)
		var p: Array[Vector3] = []
		for i in 8:
			p.append(Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else 0.0, h.z if i & 4 else -h.z))
		var v := PackedVector3Array()
		_quad(v, p[2], p[0], p[1], p[3]) # -z
		_quad(v, p[7], p[5], p[4], p[6]) # +z
		_quad(v, p[6], p[4], p[0], p[2]) # -x
		_quad(v, p[3], p[1], p[5], p[7]) # +x
		_quad(v, p[6], p[2], p[3], p[7]) # top
		_quad(v, p[0], p[4], p[5], p[1]) # bottom
		_meshes[key] = _commit(v, mat)
	return _mesh_node(_meshes[key], at)


## Gable roof, ridge along X, base at `at`.
func gable(width: float, depth: float, height: float, mat: String, at := Vector3.ZERO) -> MeshInstance3D:
	var key := "gable%s,%s,%s%s" % [width, depth, height, mat]
	if not _meshes.has(key):
		var w := width * 0.5
		var d := depth * 0.5
		var a := Vector3(-w, 0, -d)
		var b := Vector3(w, 0, -d)
		var c := Vector3(w, 0, d)
		var e := Vector3(-w, 0, d)
		var r := Vector3(-w, height, 0)
		var s := Vector3(w, height, 0)
		var v := PackedVector3Array()
		_quad(v, r, s, b, a)
		_quad(v, s, r, e, c)
		v.append_array(PackedVector3Array([a, e, r, b, s, c]))
		_quad(v, a, b, c, e)
		_meshes[key] = _commit(v, mat)
	return _mesh_node(_meshes[key], at)


## Tapered cylinder, base at `at`.
func cylinder(r0: float, r1: float, height: float, mat: String, at := Vector3.ZERO, seg: int = 10) -> MeshInstance3D:
	var key := "cyl%s,%s,%s%s%s" % [r0, r1, height, mat, seg]
	if not _meshes.has(key):
		var v := PackedVector3Array()
		for i in seg:
			var a := Vector3(cos(TAU * i / seg), 0, sin(TAU * i / seg))
			var b := Vector3(cos(TAU * (i + 1) / seg), 0, sin(TAU * (i + 1) / seg))
			var up := Vector3.UP * height
			_quad(v, a * r0, b * r0, b * r1 + up, a * r1 + up)
			v.append_array(PackedVector3Array([up, a * r1 + up, b * r1 + up]))
		_meshes[key] = _commit(v, mat)
	return _mesh_node(_meshes[key], at)


## Craggy boulder centred on `at`.
func boulder(size: Vector3, mat: String, seed_value: int, at := Vector3.ZERO) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 12
	sphere.rings = 7
	var arrays := sphere.get_mesh_arrays()
	var src: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.9
	var v := PackedVector3Array()
	for i in index:
		var p := src[i]
		v.append(p * (1.0 + noise.get_noise_3dv(p.snappedf(0.001) * 1.7) * 0.7) * size * 0.5)
	return _mesh_node(_commit(v, mat), at)


## Static collision box with its base at `at` (local to the returned body).
func solid(size: Vector3, at := Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = at
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position.y = size.y * 0.5
	body.add_child(cs, true)
	return body


## Visible box that also blocks.
func block(size: Vector3, mat: String, at := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = at
	n.add_child(box(size, mat), true)
	n.add_child(solid(size), true)
	return n


func light(parent: Node3D, color: Color, energy: float, radius: float, x: float, z: float, dy: float,
		shadows: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.shadow_enabled = shadows
	l.distance_fade_enabled = true
	l.distance_fade_begin = 55.0
	l.distance_fade_length = 20.0
	l.add_to_group(&"antorchas", true)
	add(parent, l, x, z, 0.0, dy, "Luz")
	return l


## Flickering light for open flames. Shadows stay under DynamicLight's nearest-N budget.
func fire_light(parent: Node3D, color: Color, energy: float, radius: float, x: float, z: float, dy: float,
		shadows: bool = false) -> void:
	var l := DynamicLight.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.parpadeo = 0.14
	l.puede_sombra = shadows
	add(parent, l, x, z, 0.0, dy, "Luz")


## Pillar of light that ignores fog: the far landmarks.
func beam(parent: Node3D, color: Color, x: float, z: float, dy: float, height: float, width: float) -> void:
	var m := MaterialLibrary.shader_material("haz")
	m.set_shader_parameter(&"color", color)
	var quad := QuadMesh.new()
	quad.size = Vector2(width * 1.8, height)
	quad.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add(parent, mi, x, z, 0.0, dy + height * 0.5, "Resplandor")


func smoke(parent: Node3D, x: float, z: float, dy: float, amount: int = 28, size: float = 1.4) -> void:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = 11.0
	p.preprocess = 11.0
	p.visibility_aabb = AABB(Vector3(-12, -2, -12), Vector3(24, 34, 24))
	p.visibility_range_end = 320.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.25, 1, 0.1)
	pm.spread = 8.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 2.0
	pm.gravity = Vector3(0.12, 0.05, 0.04)
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	var curve := Curve.new()
	curve.max_value = 4.0
	curve.add_point(Vector2(0, 0.4))
	curve.add_point(Vector2(1, 3.5))
	var ct := CurveTexture.new()
	ct.curve = curve
	pm.scale_curve = ct
	p.process_material = pm
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.9))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 64
	t.height = 64
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.particles_anim_h_frames = 1
	m.particles_anim_v_frames = 1
	m.albedo_texture = t
	m.albedo_color = Color(0.36, 0.33, 0.32, 0.4)
	m.roughness = 1.0
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	q.material = m
	p.draw_pass_1 = q
	add(parent, p, x, z, 0.0, dy, "Humo")


## Invisible box that hides whatever is behind it: what lets a whole town run on a modest card.
func occluder(parent: Node3D, size: Vector3, x: float, z: float, yaw: float, dy: float = 0.0) -> void:
	var o := OccluderInstance3D.new()
	var shape := BoxOccluder3D.new()
	shape.size = size
	o.occluder = shape
	add(parent, o, x, z, yaw, dy + size.y * 0.5, "Tapa")


## Position of a named marker inside an art model already placed, in the space of the model's parent.
static func mark(piece_node: Node3D, name: String) -> Vector3:
	var m := piece_node.find_child(name, true, false) as Node3D
	var xf := Transform3D.IDENTITY
	var n: Node3D = m
	while n != null and n != piece_node.get_parent():
		xf = n.transform * xf
		n = n.get_parent() as Node3D
	return xf.origin


# ------------------------------------------------------------------ gameplay nodes

func interact(parent: Node3D, node: Interactable, uid: String, x: float, z: float, yaw: float = 0.0, dy: float = 0.0) -> Interactable:
	node.uid = StringName(region + "/" + uid)
	add(parent, node, x, z, yaw, dy, uid)
	return node


func quest(parent: Node3D, id: String, look: String, x: float, z: float, dy: float = 0.0, tutorial: String = "",
		quest_id: String = "") -> QuestSpot:
	var q := QuestSpot.new()
	q.look = look
	q.tutorial = StringName(tutorial)
	q.quest_id = StringName(quest_id if quest_id != "" else id)
	interact(parent, q, id, x, z, 0.0, dy)
	return q


func note(parent: Node3D, id: String, x: float, z: float, dy: float = 0.0) -> void:
	var n := Note.new()
	n.dialogue_id = StringName(id)
	interact(parent, n, id, x, z, rng.randf() * TAU, dy)


func chest(parent: Node3D, uid: String, x: float, z: float, yaw: float, tier: String, level: int, dy: float = 0.0,
		hidden: bool = false) -> Chest:
	var c := Chest.new()
	c.tier = tier
	c.level = level
	c.hidden = hidden
	interact(parent, c, uid, x, z, yaw, dy)
	return c


func shrine(parent: Node3D, id: String, label: String, x: float, z: float) -> void:
	var s := Shrine.new()
	s.shrine_name = label
	interact(parent, s, "santuario_" + id, x, z)


func resource(parent: Node3D, kind: String, x: float, z: float) -> void:
	var r := ResourceNode.new()
	r.kind = kind
	interact(parent, r, "recurso_%s_%d_%d" % [kind, x, z], x, z, rng.randf() * TAU)


func trigger(parent: Node3D, id: String, x: float, z: float, size: Vector3, title: String = "") -> TriggerZone:
	var t := TriggerZone.new()
	t.reach_id = StringName(id)
	t.size = size
	t.title = title
	add(parent, t, x, z, 0.0, -2.0, "Zona_" + id)
	return t


func spawner(parent: Node3D, id: String, x: float, z: float, enemies: Array, count: int, lo: int, hi: int,
		radius: float = 6.0, night: bool = false) -> EnemySpawner:
	var s: EnemySpawner = NightSpawner.new() if night else EnemySpawner.new()
	s.spawner_id = StringName(region + "/" + id)
	var ids: Array[StringName] = []
	for e: String in enemies:
		ids.append(StringName(e))
	s.enemy_ids = ids
	s.count = count
	s.level_min = lo
	s.level_max = hi
	s.radius = radius
	add(parent, s, x, z, 0.0, 0.0, "Spawner_" + id)
	return s


## Group that is there only while its quest is active.
func quest_spawner(parent: Node3D, quest_id: String, id: String, x: float, z: float, enemies: Array, count: int, level: int,
		radius: float = 6.0, elite: float = 0.0) -> void:
	var s := spawner(parent, id, x, z, enemies, count, level, level, radius)
	s.only_quest = StringName(quest_id)
	s.elite_chance = elite


func siege(parent: Node3D, id: String, look: String, x: float, z: float, waves: Array, level: int, from := Vector3.ZERO, ring: float = 10.0) -> void:
	var q := Siege.new()
	q.look = look
	q.quest_id = StringName(id)
	q.waves = waves
	q.level = level
	q.from = from
	q.ring = ring
	interact(parent, q, id, x, z)
