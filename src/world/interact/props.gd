class_name Props
extends RefCounted
## Visuales y colisiones de utilería: modelo del kit de arte si existe, caja si no.

const KITS: Array[String] = ["res://assets/models/env/aldea/", "res://assets/models/env/cripta/", "res://assets/models/nat/"]

static func material(color: Color, emission: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

static func box(size: Vector3, color: Color, at: Vector3 = Vector3.ZERO, emission: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material(color, emission)
	mi.mesh = mesh
	mi.position = at
	return mi

## Origen en la base. model: nombre en los kits o ruta res://.
static func model(name: String, size: Vector3, color: Color) -> Node3D:
	var paths: Array[String] = [name]
	if not name.begins_with("res://"):
		paths.clear()
		for k in KITS:
			paths.append(k + name + ".glb")
	for p in paths:
		if p != "" and ResourceLoader.exists(p):
			return (load(p) as PackedScene).instantiate() as Node3D
	var root := Node3D.new()
	root.add_child(box(size, color, Vector3(0, size.y * 0.5, 0)))
	return root

static func shape(size: Vector3, at: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	cs.shape = b
	cs.position = at
	return cs

static func solid(size: Vector3, layer: int = 1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = layer
	body.collision_mask = 0
	body.add_child(shape(size, Vector3(0, size.y * 0.5, 0)))
	return body

static func light(color: Color, energy: float, radius: float, at: Vector3) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.position = at
	l.add_to_group(&"antorchas")
	return l

static func label(text: String, color: Color, at: Vector3) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.modulate = color
	l.position = at
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.004
	l.font_size = 40
	l.outline_size = 10
	return l
