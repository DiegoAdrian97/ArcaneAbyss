class_name Props
extends RefCounted
## Visuales y colisiones de utilería: modelo del kit de arte si existe, caja si no.

const KITS: Array[String] = ["res://assets/models/env/aldea/", "res://assets/models/env/cripta/", "res://assets/models/env/ruinas/", "res://assets/models/nat/"]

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
			var n := (load(p) as PackedScene).instantiate() as Node3D
			for far: Node in n.find_children("*_lod?", "MeshInstance3D", true, false):
				(far as MeshInstance3D).visible = far.name.ends_with("0") # suelto se ve siempre de cerca
			return n
	var root := Node3D.new()
	if not _made(name, root):
		root.add_child(box(size, color, Vector3(0, size.y * 0.5, 0)))
	return root

## Lo que no tiene modelo propio se arma con formas simples y los materiales del mundo.
static func _made(name: String, root: Node3D) -> bool:
	match name:
		"nido":
			for i in 26:
				var a := i * 2.4
				part(root, drum(0.035, 0.05, 1.5), "corteza_muerta", Vector3(cos(a) * 1.5, 0.14 + (i % 4) * 0.13, sin(a) * 1.5),
					Vector3(0, -a + 0.3 * ((i % 3) - 1), PI / 2.0 + sin(a * 3.0) * 0.3))
		"muneco":
			part(root, drum(0.07, 0.08, 1.75), "madera_viga", Vector3(0, 0.87, 0))
			part(root, drum(0.05, 0.05, 1.15), "madera_viga", Vector3(0, 1.32, 0), Vector3(0, 0, PI / 2.0))
			part(root, drum(0.2, 0.25, 0.72), "paja", Vector3(0, 1.08, 0))
			for y: float in [0.82, 1.08, 1.34]:
				part(root, drum(0.252 - (y - 0.82) * 0.07, 0.256 - (y - 0.82) * 0.07, 0.045), "cuero", Vector3(0, y, 0))
			for x: float in [-0.5, 0.5]:
				part(root, drum(0.1, 0.08, 0.24), "paja", Vector3(x, 1.32, 0), Vector3(0, 0, PI / 2.0))
			part(root, ball(0.17), "tela", Vector3(0, 1.66, 0))
			part(root, drum(0.06, 0.13, 0.06), "cuero", Vector3(0, 1.5, 0))
			for a: float in [0.0, PI / 2.0]:
				part(root, _slab(Vector3(0.95, 0.1, 0.12)), "madera_viga", Vector3(0, 0.05, 0), Vector3(0, a, 0))
		"pedestal":
			part(root, _slab(Vector3(0.72, 0.14, 0.72)), "piedra_tallada", Vector3(0, 0.07, 0))
			part(root, drum(0.2, 0.26, 0.62), "piedra_tallada", Vector3(0, 0.45, 0))
			part(root, drum(0.36, 0.24, 0.14), "piedra_tallada", Vector3(0, 0.83, 0))
		"inscripcion":
			part(root, _slab(Vector3(1.05, 0.2, 0.42)), "piedra_tallada", Vector3(0, 0.1, 0))
			part(root, _slab(Vector3(0.8, 1.05, 0.16)), "piedra_tallada", Vector3(0, 0.7, 0), Vector3(-0.06, 0, 0))
			for i in 5:
				part(root, _slab(Vector3([0.52, 0.44, 0.56, 0.38, 0.48][i], 0.035, 0.02)), "obsidiana", Vector3(0, 1.02 - i * 0.14, 0.085 + (0.32 - i * 0.14) * -0.06), Vector3(-0.06, 0, 0))
		"atajo_arbol": # un tronco seco, parado hasta que lo derriban: después es puente
			part(root, drum(0.3, 0.42, 6.0), "corteza_muerta", Vector3(0, 3.0, 0))
			part(root, drum(0.42, 0.62, 0.5), "corteza_muerta", Vector3(0, 0.25, 0))
			for i in 7:
				var a := i * 2.3
				var y := 2.6 + i * 0.5
				part(root, drum(0.03, 0.09, 1.1 - i * 0.08), "corteza_muerta", Vector3(sin(a) * 0.55, y, cos(a) * 0.55), Vector3(cos(a) * 1.0, 0, -sin(a) * 1.0))
		"atajo_reja", "atajo_puerta":
			for i in 7:
				part(root, _slab(Vector3(0.32, 2.7, 0.1)), "madera_tabla", Vector3(-1.02 + i * 0.34, 1.35, 0))
			for y: float in [0.5, 1.4, 2.3]:
				part(root, _slab(Vector3(2.4, 0.14, 0.16)), "hierro", Vector3(0, y, 0))
		"umbral":
			part(root, drum(1.0, 1.1, 0.16), "piedra_tallada", Vector3(0, 0.08, 0))
			part(root, drum(0.78, 0.78, 0.18), "obsidiana", Vector3(0, 0.1, 0))
		"banco_carpintero":
			for x: float in [-0.6, 0.6]:
				for z: float in [-0.25, 0.25]:
					part(root, _slab(Vector3(0.11, 0.82, 0.11)), "madera_viga", Vector3(x, 0.41, z))
			for i in 3:
				part(root, _slab(Vector3(1.5, 0.08, 0.23)), "madera_tabla", Vector3(0, 0.86, -0.24 + i * 0.24))
			part(root, _slab(Vector3(1.2, 0.06, 0.4)), "madera_tabla", Vector3(0, 0.25, 0))
			part(root, _slab(Vector3(0.5, 0.03, 0.12)), "hierro", Vector3(0.2, 0.92, 0.05), Vector3(0, 0.5, 0))
		_:
			return false
	return true

static func part(root: Node3D, mesh: PrimitiveMesh, mat: String, at: Vector3, turn := Vector3.ZERO) -> void:
	mesh.material = MaterialLibrary.get_material(StringName(mat))
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.rotation = turn
	root.add_child(mi)

static func drum(top: float, bottom: float, height: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	m.radial_segments = 14
	return m

static func ball(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 8
	return m

static func _slab(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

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
