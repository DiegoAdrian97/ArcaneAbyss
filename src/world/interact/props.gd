class_name Props
extends RefCounted
## Visuales y colisiones de utilería: modelo del kit de arte si existe, caja si no.

## Lo de tools/arte/objetos.py: utilería, herramientas y plantillas modeladas en Blender.
const OBJ := "res://assets/models/env/objetos/%s.glb"
const Batcher := preload("res://src/world/build/batcher.gd")
static var _meshes: Dictionary[String, Mesh] = {}
static var _clips: Dictionary[StringName, Animation] = {}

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
	if color.a >= 1.0 and emission < 1.0:
		MaterialLibrary.relieve(m, "piedra_partida", true)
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
static func model(name: String, size: Vector3, color: Color, scenes: Dictionary = {}) -> Node3D:
	var paths: Array[String] = [name]
	if not name.begins_with("res://"):
		paths.clear()
		for k in KITS:
			paths.append(k + name + ".glb")
	for p in paths:
		if p != "" and ResourceLoader.exists(p):
			# Mantener viva la escena del lote para compartir sus mallas entre copias.
			if not scenes.has(p):
				scenes[p] = load(p)
			var n := (scenes[p] as PackedScene).instantiate() as Node3D
			# También cubre los modelos instanciados después de vestir la región.
			MaterialLibrary.apply(n)
			for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
				if mi.skin == null and mi.mesh != null:
					Batcher._atlas(mi) # sus maderas y hierros, en un solo dibujo
			for far: Node in n.find_children("*_lod?", "MeshInstance3D", true, false):
				(far as MeshInstance3D).visible = far.name.ends_with("0") # suelto se ve siempre de cerca
			return n
	var root := Node3D.new()
	if not _made(name, root):
		root.add_child(box(size, color, Vector3(0, size.y * 0.5, 0)))
	return root

## Los que solo tienen modelo en objetos/ (con los materiales del mundo puestos).
static func _made(name: String, root: Node3D) -> bool:
	if not ResourceLoader.exists(OBJ % name):
		return false
	add_mesh(root, name)
	return true

## Malla compartida de un modelo (una por GLB). `path` admite otra carpeta.
static func mesh(name: String, path: String = OBJ) -> Mesh:
	var file := path % name
	if not _meshes.has(file):
		var scene := (load(file) as PackedScene).instantiate()
		var found := scene.find_children("*", "MeshInstance3D", true, false)
		var out := (scene as MeshInstance3D).mesh if scene is MeshInstance3D else (found[0] as MeshInstance3D).mesh
		MaterialLibrary.apply_mesh(out)
		scene.free()
		_meshes[file] = out
	return _meshes[file]

static func add_mesh(root: Node, name: String, at := Vector3.ZERO, turn := Vector3.ZERO, size := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(name)
	mi.position = at
	mi.rotation = turn
	mi.scale = size
	root.add_child(mi, true)
	return mi

## Curva de avance de un clip de objeto: track de posición, X = 0 cerrado, 1 abierto.
static func clip(name: StringName) -> Animation:
	if _clips.is_empty():
		var scene := (load(OBJ % "animaciones_objetos") as PackedScene).instantiate()
		var player := scene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		for id in player.get_animation_list():
			_clips[StringName(id)] = player.get_animation(id)
		scene.free()
	return _clips[name]

static func progress(anim: Animation, time: float) -> float:
	for i in anim.get_track_count():
		if anim.track_get_type(i) == Animation.TYPE_POSITION_3D:
			return anim.position_track_interpolate(i, time).x
	return 1.0

## Reproduce el clip en `node`: `apply` recibe el avance.
static func play_clip(node: Node, name: StringName, apply: Callable) -> Tween:
	var anim := clip(name)
	var t := node.create_tween()
	t.tween_method(func(s: float) -> void: apply.call(progress(anim, s)), 0.0, anim.length, anim.length)
	return t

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
