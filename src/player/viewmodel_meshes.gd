class_name ViewmodelMeshes
extends RefCounted
## Materiales de primera persona y mallas provisorias (manos y armas sin GLB).

const FOV := 62.0
const Z_CLIP := 0.3
## Cuánto metal conservan las armas en la mano: todo si hay sondas, poco si no (se verían negras).
static func hand_metal() -> float:
	return 0.95 if GfxQuality.metal_real() else 0.4

## Sin atravesar paredes ni deformarse con el FOV del mundo.
static func first_person(m: BaseMaterial3D) -> BaseMaterial3D:
	m.use_fov_override = true
	m.fov_override = FOV
	m.use_z_clip_scale = true
	m.z_clip_scale = Z_CLIP
	return m

static func mat(color: Color, rough: float = 0.8, metal: float = 0.0, glow: float = 0.0, fp: bool = true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	MaterialLibrary.relieve(m, "hierro" if metal > 0.0 else "cuero")
	if fp:
		first_person(m)
	return m

static func part(parent: Node3D, mesh: PrimitiveMesh, m: Material, pos: Vector3, basis := Basis.IDENTITY) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mesh.material = m
	mi.mesh = mesh
	mi.transform = Transform3D(basis, pos)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b

static func cylinder(top: float, bottom: float, height: float, sides: int = 12) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = sides
	c.rings = 1
	return c

static func capsule(radius: float, length: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = radius
	c.height = length + radius * 2.0
	c.radial_segments = 8
	c.rings = 3
	return c

static func sphere(radius: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = 12
	s.rings = 6
	return s

## Cilindro/cápsula orientada de a hacia b.
static func along(a: Vector3, b: Vector3) -> Basis:
	var y := (b - a).normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.95 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))

static func bar(parent: Node3D, a: Vector3, b: Vector3, radius: float, m: Material) -> MeshInstance3D:
	return part(parent, capsule(radius, a.distance_to(b)), m, (a + b) * 0.5, along(a, b))

## Mano enguantada alrededor del eje Y; side +1 derecha, -1 izquierda. Devuelve [raíz, articulaciones].
static func hand(side: float) -> Array:
	var root := Node3D.new()
	var glove := mat(Color("4a3526"), 0.75)
	var dark := mat(Color("2e2018"), 0.85)
	bar(root, Vector3(0.026 * side, 0.026, 0.004), Vector3(0.026 * side, -0.038, 0.008), 0.021, glove)
	bar(root, Vector3(0.020 * side, 0.010, 0.010), Vector3(0.022 * side, -0.006, 0.072), 0.026, glove)
	var joints: Array = []
	for f in 4:
		var y := 0.030 - f * 0.0215
		var lengths: Array = [[0.032, 0.025, 0.020], [0.035, 0.027, 0.021], [0.033, 0.026, 0.020], [0.027, 0.021, 0.018]][f]
		var parent := root
		var chain: Array[Node3D] = []
		for s in 3:
			var joint := Node3D.new()
			joint.position = Vector3(0.026 * side, y, -0.012) if s == 0 else Vector3(0, 0, -float(lengths[s - 1]))
			parent.add_child(joint)
			bar(joint, Vector3.ZERO, Vector3(0, 0, -float(lengths[s])), 0.0112 - s * 0.0008, glove if s < 2 else dark)
			chain.append(joint)
			parent = joint
		joints.append(chain)
	var parent := root
	var thumb: Array[Node3D] = []
	for s in 3:
		var joint := Node3D.new()
		joint.position = Vector3(0.004 * side, 0.036, 0.030) if s == 0 else Vector3(0, 0, -0.026)
		parent.add_child(joint)
		bar(joint, Vector3.ZERO, Vector3(0, 0, -0.026), 0.0135 - s * 0.0016, glove)
		thumb.append(joint)
		parent = joint
	joints.append(thumb)
	return [root, joints]

static func pose_fingers(joints: Array, side: float, curls: Array, blend: float) -> void:
	for f in 5:
		for s in 3:
			var joint: Node3D = joints[f][s]
			joint.rotation.y = lerp_angle(joint.rotation.y, deg_to_rad(float(curls[f][s])) * side, blend)

## Antebrazo con brazal y runa. Origen en la muñeca, se extiende por +Y hacia el codo.
static func forearm() -> Node3D:
	var root := Node3D.new()
	var glove := mat(Color("3b2a1e"), 0.8)
	var iron := mat(Color("4a4e56"), 0.42, 0.75)
	var bronze := mat(Color("7a5c34"), 0.45, 0.7)
	part(root, cylinder(0.050, 0.029, 0.34), glove, Vector3(0, 0.17, 0))
	part(root, cylinder(0.052, 0.038, 0.19), iron, Vector3(0, 0.165, 0))
	for y: float in [0.072, 0.262]:
		part(root, cylinder(0.055 if y > 0.1 else 0.041, 0.053 if y > 0.1 else 0.039, 0.014), bronze, Vector3(0, y, 0))
	part(root, box(Vector3(0.008, 0.10, 0.004)), mat(Color("ff2fb3"), 0.5, 0.0, 2.5), Vector3(0, 0.165, 0.047), Basis(Vector3.RIGHT, 0.072))
	part(root, cylinder(0.085, 0.060, 0.30), mat(Color("2b2a33"), 0.95), Vector3(0, 0.47, 0))
	return root

static func weapon(kind: StringName, element: StringName, id: StringName = &"") -> Node3D:
	var root := Node3D.new()
	var wood := mat(Color("4a3a2c"), 0.8)
	var wood_light := mat(Color("6a5440"), 0.75)
	var leather := mat(Color("55343a"), 0.85)
	var iron := mat(Color("6b7078"), 0.38, 0.8)
	var steel := mat(Color("a9aeb5"), 0.28, 0.85)
	var bronze := mat(Color("7a5c34"), 0.4, 0.75)
	var glow := mat(SpellVfx.color_of(element if element != &"" else &"arcano"), 0.2, 0.0, 3.0)
	match kind:
		&"espada":
			part(root, cylinder(0.016, 0.017, 0.15, 8), leather, Vector3(0, -0.01, 0))
			part(root, sphere(0.027), bronze, Vector3(0, -0.10, 0))
			part(root, box(Vector3(0.028, 0.028, 0.20)), bronze, Vector3(0, 0.078, 0))
			part(root, box(Vector3(0.011, 0.66, 0.056)), steel, Vector3(0, 0.42, 0))
			part(root, box(Vector3(0.015, 0.56, 0.012)), iron, Vector3(0, 0.38, 0))
			var tip := PrismMesh.new()
			tip.size = Vector3(0.056, 0.11, 0.011)
			part(root, tip, steel, Vector3(0, 0.805, 0), Basis(Vector3.UP, PI / 2.0))
		&"baston":
			part(root, cylinder(0.019, 0.024, 1.25, 8), wood, Vector3(0, -0.02, 0))
			part(root, cylinder(0.024, 0.024, 0.13, 8), leather, Vector3(0, 0.0, 0))
			part(root, cylinder(0.034, 0.022, 0.05, 8), bronze, Vector3(0, 0.60, 0))
			for k in 3:
				var out := Basis(Vector3.UP, k * TAU / 3.0) * Vector3(0.062, 0, 0)
				bar(root, Vector3(0, 0.61, 0), out + Vector3(0, 0.68, 0), 0.008, bronze)
				bar(root, out + Vector3(0, 0.68, 0), out * 0.45 + Vector3(0, 0.76, 0), 0.006, bronze)
			part(root, sphere(0.040), glow, Vector3(0, 0.69, 0)).name = "foco"
		&"varita":
			part(root, cylinder(0.008, 0.015, 0.34, 8), wood_light, Vector3(0, 0.08, 0))
			part(root, cylinder(0.017, 0.017, 0.05, 8), leather, Vector3(0, -0.04, 0))
			part(root, sphere(0.014), glow, Vector3(0, 0.26, 0)).name = "foco"
		&"arco":
			var pts: Array[Vector3] = []
			for k in 11:
				var u := k / 5.0 - 1.0
				pts.append(Vector3(0, u * 0.56, -0.02 + u * u * 0.17 - maxf(0.0, absf(u) - 0.8) * 0.3))
			for k in 10:
				bar(root, pts[k], pts[k + 1], 0.016 - absf(k - 4.5) * 0.0018, wood_light)
			part(root, cylinder(0.021, 0.021, 0.12, 8), leather, Vector3(0, 0, -0.02))
			bar(root, pts[0], pts[10], 0.0016, mat(Color("b8ab8e"), 0.9))
		&"escudo":
			var face := Basis(Vector3.RIGHT, PI / 2.0)
			part(root, cylinder(0.215, 0.215, 0.025, 24), wood_light, Vector3(0, 0.03, -0.045), face)
			var rim := TorusMesh.new()
			rim.inner_radius = 0.200
			rim.outer_radius = 0.232
			part(root, rim, iron, Vector3(0, 0.03, -0.047), face)
			for x: float in [-0.107, 0.0, 0.107]:
				part(root, box(Vector3(0.006, 0.37, 0.004)), wood, Vector3(x, 0.03, -0.031))
			part(root, box(Vector3(0.40, 0.05, 0.008)), iron, Vector3(0, 0.03, -0.062))
			part(root, sphere(0.062), bronze, Vector3(0, 0.03, -0.055))
			part(root, cylinder(0.014, 0.014, 0.12, 8), leather, Vector3.ZERO)
		&"frasco":
			part(root, sphere(0.038), mat(Color("c02840"), 0.15, 0.1, 0.8), Vector3(0, 0.035, 0))
			part(root, cylinder(0.014, 0.018, 0.045, 8), mat(Color("9fb8b0"), 0.1, 0.2), Vector3(0, 0.082, 0))
			part(root, cylinder(0.017, 0.015, 0.022, 8), wood, Vector3(0, 0.112, 0))
	root.set_meta(&"id", id)
	return root

## Flecha a lo largo de +Y (material de mundo).
static func arrow(fp: bool = false) -> Node3D:
	var root := Node3D.new()
	part(root, cylinder(0.008, 0.008, 0.7, 6), mat(Color("6a5440"), 0.8, 0.0, 0.0, fp), Vector3.ZERO)
	part(root, cylinder(0.0, 0.018, 0.06, 6), mat(Color("a9aeb5"), 0.3, 0.8, 0.0, fp), Vector3(0, 0.38, 0))
	for k in 3:
		part(root, box(Vector3(0.002, 0.09, 0.028)), mat(Color("b8ab8e"), 0.9, 0.0, 0.0, fp),
			Basis(Vector3.UP, k * TAU / 3.0) * Vector3(0, -0.29, 0.02), Basis(Vector3.UP, k * TAU / 3.0))
	return root

## Adapta un GLB de arma: sus materiales vacíos se reemplazan por StandardMaterial3D de primera persona.
static func adapt(root: Node) -> void:
	var mi := root as MeshInstance3D
	if mi and mi.mesh:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, _shared(mi.mesh.surface_get_material(i)))
	for child in root.get_children():
		adapt(child)

static func _shared(source: Material) -> Material:
	var name := source.resource_name if source else ""
	var m: BaseMaterial3D
	var own := source as BaseMaterial3D
	if own and own.albedo_texture:
		m = first_person(own.duplicate() as BaseMaterial3D)
		# Bajo techo no hay cielo que reflejar: un metal puro se ve negro. Con menos metal responde a las antorchas.
		m.metallic *= hand_metal()
	elif MaterialLibrary.SETS.has(name):
		m = mat(Color.WHITE, 1.0, hand_metal() if name in MaterialLibrary.METALS else 0.0)
		m.roughness = 1.0
		var albedo := MaterialLibrary.PBR % [name, "albedo"]
		if ResourceLoader.exists(albedo):
			m.albedo_texture = load(albedo)
			m.normal_enabled = true
			m.normal_texture = load(MaterialLibrary.PBR % [name, "normal"])
			m.roughness_texture = load(MaterialLibrary.PBR % [name, "orm"])
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			if name in MaterialLibrary.METALS and GfxQuality.metal_real():
				var f0: Vector3 = MaterialLibrary.METAL_F0[name]
				var mean: Vector3 = MaterialLibrary.METAL_MEDIO[name]
				m.albedo_color = Color(f0.x / mean.x, f0.y / mean.y, f0.z / mean.z).linear_to_srgb()
		else:
			m.albedo_color = Color(String(MaterialLibrary.SETS[name]))
	elif name.begins_with("runa") or name.begins_with("cristal"):
		var el := StringName(name.get_slice("_", 1))
		m = mat(SpellVfx.color_of(el if el in SpellFactory.ELEMENTS else &"arcano"), 0.3, 0.0, 3.0)
	elif source is BaseMaterial3D:
		m = first_person(source.duplicate() as BaseMaterial3D)
	else:
		m = mat(Color("77726c"))
	return m
