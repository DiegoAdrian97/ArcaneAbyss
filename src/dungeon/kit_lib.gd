class_name KitLib
## Piezas del kit: el GLB si existe, si no un sustituto procedural con las mismas medidas.
## parts(id) -> {meshes: [[Mesh, Transform3D]], shapes: [[PackedVector3Array, concave: bool]]}

const DIR := "res://assets/models/env/cripta/%s.glb"
## Material del kit que la librería compartida conoce con otro nombre.
const ALIAS := {&"emisivo_arcano": &"runa", &"emisivo_fuego": &"llama"}

static var _cache: Dictionary = {}

static func parts(id: StringName) -> Dictionary:
	if _cache.has(id):
		return _cache[id]
	var out := {"meshes": [], "shapes": []}
	var path := DIR % id
	if ResourceLoader.exists(path):
		var root := (load(path) as PackedScene).instantiate()
		_walk(root, Transform3D.IDENTITY, out)
		root.free()
		for m: Array in out.meshes:
			_materials(m[0])
	else:
		out = KitFallback.make(id)
	# Los huecos de mampostería rota son decorativos. Cerrar el núcleo de
	# cada módulo hasta su borde superior, sin tapar puertas ni pasos secretos.
	if id in [&"muro", &"muro_danado", &"muro_arco_ciego"]:
		out.shapes.append([KitFallback.box_points(Vector3(0, 2.5, 0), Vector3(4, 5, 0.24)), false])
	# Mantener los huecos de las puertas y la curvatura de las bóvedas.
	# La veta es un dibujo: con colisión, la que trepa al lado de una boca la dejaba sin paso.
	if (out.shapes.is_empty() and not id in [&"fuego", &"grieta"]) or id in [&"techo_boveda", &"techo_plano"]:
		for part: Array in out.meshes:
			var faces := (part[0] as Mesh).get_faces()
			if not faces.is_empty():
				out.shapes.append([(part[1] as Transform3D) * faces, true])
	_cache[id] = out
	return out

static func _walk(n: Node, xf: Transform3D, out: Dictionary) -> void:
	if n is Node3D:
		xf = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		out.meshes.append([(n as MeshInstance3D).mesh, xf])
	if n is CollisionShape3D:
		var s := (n as CollisionShape3D).shape
		if s is ConvexPolygonShape3D:
			out.shapes.append([xf * (s as ConvexPolygonShape3D).points, false])
		elif s is ConcavePolygonShape3D:
			out.shapes.append([xf * (s as ConcavePolygonShape3D).get_faces(), true])
		elif s is BoxShape3D:
			out.shapes.append([xf * KitFallback.box_points(Vector3.ZERO, (s as BoxShape3D).size), false])
	for c in n.get_children():
		_walk(c, xf, out)

static func _materials(mesh: Mesh) -> void:
	for i in mesh.get_surface_count():
		var m := mesh.surface_get_material(i)
		var name := StringName(m.resource_name) if m else &""
		if name == &"" and mesh is ArrayMesh:
			name = StringName((mesh as ArrayMesh).surface_get_name(i))
		var shared := MaterialLibrary.get_material(ALIAS.get(name, name))
		if shared:
			mesh.surface_set_material(i, shared)

## Nodo visual suelto (editor, cofres, rejas).
static func visual(id: StringName) -> Node3D:
	var root := Node3D.new()
	for m: Array in parts(id).meshes:
		var mi := MeshInstance3D.new()
		mi.mesh = m[0]
		mi.transform = m[1]
		root.add_child(mi)
	return root
