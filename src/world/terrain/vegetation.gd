class_name Vegetation
extends Node3D
## Trees, rocks and undergrowth as MultiMeshes per cell and LOD; collision only near the camera.
## Models are resolved at run time, so new art shows up without re-baking. Missing species are skipped.

const DIR := "res://assets/models/nat/"
## species -> [class, [fallback model, scale factor]...] used while the real model does not exist.
const SPECIES: Dictionary = {
	"arbol_bosque_a": ["arbol"], "arbol_bosque_b": ["arbol", ["arbol_bosque_a", 0.92]],
	"arbol_bosque_c": ["arbol", ["arbol_bosque_a", 1.1]], "arbol_muerto_a": ["arbol"],
	"arbol_muerto_b": ["arbol", ["arbol_muerto_a", 0.9]], "roca_a": ["medio"], "roca_b": ["roca", ["roca_a", 1.0]],
	"acantilado": ["roca", ["acantilado_a", 1.0], ["acantilado_b", 1.0], ["roca_a", 3.0]],
	"helecho": ["chico"], "arbusto_a": ["medio", ["helecho", 1.7]], "arbusto_b": ["medio", ["helecho", 1.4]],
	"flor_a": ["chico"], "flor_b": ["chico"], "hongo_a": ["chico"], "hongo_b": ["chico"],
	"tronco_caido": ["medio"], "tocon": ["medio"], "raiz_a": ["medio"],
}
## class -> [lod0 end, lod1 end, lod2 end, near cell size, shadows]
const CLASSES: Dictionary = {
	"arbol": [32.0, 90.0, 420.0, 32.0, true], "roca": [70.0, 160.0, 420.0, 64.0, true],
	"medio": [45.0, 100.0, 0.0, 32.0, true], "chico": [30.0, 55.0, 0.0, 16.0, false],
}
const BODY_CELL := 32.0
const REACH := 56.0

@export var data: VegData

static var _models: Dictionary = {}

var missing: PackedStringArray = []
var _solids: Dictionary = {} ## Vector2i -> [[shape, transform]...]
var _bodies: Dictionary = {}
var _tick := 0.0


## {lods: [Mesh|null x3], shapes: [[Shape3D, Transform3D]...], scale: float, class: String} or {}.
static func model(species: String) -> Dictionary:
	if _models.has(species):
		return _models[species]
	var out: Dictionary = {}
	var spec: Array = SPECIES.get(species, ["medio"])
	var options: Array = [[species, 1.0]] + spec.slice(1)
	for o: Array in options:
		var path: String = DIR + String(o[0]) + ".glb"
		if not ResourceLoader.exists(path):
			continue
		var root := (load(path) as PackedScene).instantiate() as Node3D
		var lods: Array = [null, null, null]
		for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			var lod := String(mi.name).get_slice("_lod", 1)
			if String(mi.name).contains("_lod"):
				lods[clampi(int(lod), 0, 2)] = mi.mesh
				var far_mat := mi.mesh.surface_get_material(0) as BaseMaterial3D
				if lod == "2" and far_mat != null and far_mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					# El color de vértice trae alfa 0 (máscara de viento): multiplicado, borraba la silueta entera.
					far_mat.vertex_color_use_as_albedo = false
			elif lods[0] == null:
				lods[0] = mi.mesh
		var shapes: Array = []
		for cs: CollisionShape3D in root.find_children("*", "CollisionShape3D", true, false):
			var xf := cs.transform
			var p := cs.get_parent() as Node3D
			while p != null and p != root:
				xf = p.transform * xf
				p = p.get_parent() as Node3D
			shapes.append([cs.shape, xf])
		root.free()
		if lods[0] != null:
			out = {"lods": lods, "shapes": shapes, "scale": float(o[1]), "class": spec[0],
				"shadow": _shadow_mesh(lods[2], species) if spec[0] == "arbol" and lods[2] != null else null}
			break
	_models[species] = out
	return out


## Silueta que proyecta la sombra de un árbol: los dos planos cruzados de la LOD2 más la copa acostada.
static func _shadow_mesh(silhouette: Mesh, species: String) -> Mesh:
	if species.begins_with("arbol_muerto"):
		return silhouette
	var box := silhouette.get_aabb()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(silhouette, 0, Transform3D.IDENTITY)
	# La mitad de arriba de la textura (0..0.5 en U = primer plano) es solo copa.
	var r := box.size.x * 0.46
	var y := box.position.y + box.size.y * 0.55
	var base := (silhouette as ArrayMesh).surface_get_array_len(0)
	for c: Array in [[-r, -r, 0.0, 0.0], [r, -r, 0.5, 0.0], [r, r, 0.5, 0.55], [-r, r, 0.0, 0.55]]:
		st.set_uv(Vector2(c[2], c[3]))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(c[0], y, c[1]))
	for i: int in [0, 1, 2, 0, 2, 3]:
		st.add_index(base + i)
	var mesh := st.commit()
	mesh.surface_set_material(0, silhouette.surface_get_material(0))
	return mesh


static func transform_of(list: PackedFloat32Array, i: int, factor: float) -> Transform3D:
	var s := list[i + 4] * factor
	return Transform3D(Basis(Vector3.UP, list[i + 3]).scaled(Vector3.ONE * s), Vector3(list[i], list[i + 1], list[i + 2]))


func _ready() -> void:
	if data == null:
		return
	for species: String in data.instances:
		var m := model(species)
		if m.is_empty():
			missing.append(species)
			continue
		_add_species(m, data.instances[species])
	if not missing.is_empty():
		print("vegetación sin modelo: ", ", ".join(missing))


func _add_species(m: Dictionary, list: PackedFloat32Array) -> void:
	var cls: Array = CLASSES[m["class"]]
	var near: Dictionary = {}
	var far: Dictionary = {}
	for i in range(0, list.size(), 5):
		var xf := transform_of(list, i, m["scale"])
		var flat := Vector2(xf.origin.x, xf.origin.z)
		(near.get_or_add(Vector2i((flat / float(cls[3])).floor()), []) as Array).append(xf)
		(far.get_or_add(Vector2i((flat / 64.0).floor()), []) as Array).append(xf)
		if not (m["shapes"] as Array).is_empty():
			var solids: Array = _solids.get_or_add(Vector2i((flat / BODY_CELL).floor()), [])
			for s: Array in m["shapes"]:
				solids.append([s[0], xf * (s[1] as Transform3D)])
	var lods: Array = m["lods"]
	# La sombra de un árbol sale de su silueta (4 triángulos): dibujar cada hoja en el mapa de sombras
	# costaba más de la mitad del cuadro en el bosque.
	var proxy := m["shadow"] as Mesh
	for cell: Vector2i in near:
		_batch(lods[0], near[cell], 0.0, cls[0], cls[4] and proxy == null)
		_batch(lods[1] if lods[1] != null else lods[0], near[cell], cls[0], cls[1], cls[4] and m["class"] != "medio" and proxy == null)
		if proxy != null:
			_batch(proxy, near[cell], 0.0, cls[1], true).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	if float(cls[2]) > 0.0 and lods[2] != null:
		for cell: Vector2i in far:
			_batch(lods[2], far[cell], cls[1], cls[2], false)


func _batch(mesh: Mesh, list: Array, begin: float, end: float, shadows: bool) -> MultiMeshInstance3D:
	var center := Vector3.ZERO
	for xf: Transform3D in list:
		center += xf.origin
	center /= list.size()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		var xf: Transform3D = list[i]
		xf.origin -= center
		mm.set_instance_transform(i, xf)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.position = center
	mmi.visibility_range_begin = begin
	mmi.visibility_range_end = end
	if not shadows:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi


func _physics_process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.3
	var cam := get_viewport().get_camera_3d()
	var points: Array[Vector2] = []
	if cam != null:
		points.append(Vector2(cam.global_position.x, cam.global_position.z))
	for n: Node in get_tree().get_nodes_in_group(&"enemies") + get_tree().get_nodes_in_group(&"npcs"):
		var p := (n as Node3D).global_position
		points.append(Vector2(p.x, p.z))
	var wanted: Dictionary = {}
	for k in points.size():
		var reach := REACH if k == 0 else 8.0
		var lo := Vector2i(((points[k] - Vector2.ONE * reach) / BODY_CELL).floor())
		var hi := Vector2i(((points[k] + Vector2.ONE * reach) / BODY_CELL).floor())
		for z in range(lo.y, hi.y + 1):
			for x in range(lo.x, hi.x + 1):
				wanted[Vector2i(x, z)] = true
	for cell: Vector2i in _bodies.keys():
		if not wanted.has(cell):
			(_bodies[cell] as Node).queue_free()
			_bodies.erase(cell)
	for cell: Vector2i in wanted:
		if not _bodies.has(cell) and _solids.has(cell):
			var body := StaticBody3D.new()
			body.collision_layer = 1
			body.collision_mask = 0
			for s: Array in _solids[cell]:
				var cs := CollisionShape3D.new()
				cs.shape = s[0]
				cs.transform = s[1]
				body.add_child(cs)
			add_child(body)
			_bodies[cell] = body
