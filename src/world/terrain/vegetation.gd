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
	"arbol_otono": ["arbol"], "arbol_dorado": ["arbol"], "sauce": ["arbol"], "cerezo": ["arbol"], "pino_a": ["arbol"], "pino_b": ["arbol"],
	"girasol": ["chico"], "trigo": ["chico"], "lavanda": ["chico"], "juncos": ["chico"], "nenufar": ["chico"], "hierba_medicinal": ["chico"], "hongo_c": ["chico"],
	"roca_c": ["medio"], "roca_d": ["medio"], "roca_e": ["chico"], "roca_f": ["roca"], "hongo_gigante": ["medio"],
	"cristal_a": ["medio"], "cristal_b": ["medio"], "cristal_c": ["chico"],
	"tronco_caido": ["medio"], "tocon": ["medio"], "raiz_a": ["medio"],
}
## class -> [lod0 end, lod1 end, lod2 end, near cell size, shadows]
const CLASSES: Dictionary = {
	"arbol": [32.0, 90.0, 650.0, 32.0, true], "roca": [70.0, 160.0, 520.0, 64.0, true],
	"medio": [45.0, 100.0, 0.0, 32.0, true], "chico": [30.0, 55.0, 0.0, 16.0, false],
}
const BODY_CELL := 32.0
const REACH := 56.0

## Golpes para voltear un árbol y madera que da.
const CHOPS := 3
const WOOD := [3, 6]
const FELLED := "arbol@" ## prefijo en WorldState.opened: uid -> día en que se taló

## Lo que Interactor ve al apuntar a un tronco.
class ChopTarget:
	extends Node
	var prompt := "Talar"
	var enabled := true
	var tree: Dictionary
	func interact(player: Node) -> void:
		(get_parent() as Vegetation).chop(tree, (player as Node3D).global_position)

@export var data: VegData

static var _models: Dictionary = {}

var missing: PackedStringArray = []
var _solids: Dictionary = {} ## Vector2i -> [[shape, transform]...]
var _bodies: Dictionary = {}
## Vector2i (BODY_CELL) -> [{uid, xf, mesh, falls, hits, slots: [[MultiMesh, índice, transform]], stump}]
var _trees: Dictionary = {}
var _felled: Array[Dictionary] = []
var _target: ChopTarget
var _day := 0
var _tick := 0.0
var _home := Vector2.ZERO ## dónde está la región en el continente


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


var _built := false


func _ready() -> void:
	build()
	if data == null:
		return
	_restore_felled()
	EventBus.hour_changed.connect(func(_h: float) -> void: _regrow())
	if not missing.is_empty():
		print("vegetación sin modelo: ", ", ".join(missing))


## Sin tocar el árbol: Continent lo llama desde un hilo.
func build() -> void:
	if data == null or _built:
		return
	_built = true
	var home := (get_parent() as Node3D).position if get_parent() is Region else Vector3.ZERO
	_home = Vector2(home.x, home.z)
	for species: String in data.instances:
		var m := model(species)
		if m.is_empty():
			missing.append(species)
			continue
		_add_species(m, data.instances[species], species)


func _add_species(m: Dictionary, list: PackedFloat32Array, species: String) -> void:
	var gives_wood: bool = m["class"] == "arbol" or species == "tronco_caido"
	var mine: Array[Dictionary] = []
	var cls: Array = CLASSES[m["class"]].duplicate()
	# Mantener la silueta lejana, acortar el tramo de geometría densa.
	if m["class"] == "arbol":
		cls[0] = 24.0
		cls[1] = 68.0
	elif m["class"] == "medio":
		cls[0] = 30.0
		cls[1] = 78.0
	elif m["class"] == "chico":
		cls[0] = 21.0
		cls[1] = 42.0
	var near: Dictionary = {}
	var far: Dictionary = {}
	for i in range(0, list.size(), 5):
		var xf := transform_of(list, i, m["scale"])
		var flat := Vector2(xf.origin.x, xf.origin.z)
		(near.get_or_add(Vector2i((flat / float(cls[3])).floor()), []) as Array).append(xf)
		(far.get_or_add(Vector2i((flat / 64.0).floor()), []) as Array).append(xf)
		var tree := {}
		if gives_wood:
			var near_cell := Vector2i((flat / float(cls[3])).floor())
			var far_cell := Vector2i((flat / 64.0).floor())
			tree = {"uid": StringName("%s%d,%d" % [FELLED, roundi(flat.x + _home.x), roundi(flat.y + _home.y)]), "xf": xf, "mesh": m["lods"][0], "falls": m["class"] == "arbol",
				"hits": 0, "slots": [], "near": [near_cell, near[near_cell].size() - 1], "far": [far_cell, far[far_cell].size() - 1]}
			mine.append(tree)
			(_trees.get_or_add(Vector2i((flat / BODY_CELL).floor()), []) as Array).append(tree)
		if not (m["shapes"] as Array).is_empty():
			var solids: Array = _solids.get_or_add(Vector2i((flat / BODY_CELL).floor()), [])
			for s: Array in m["shapes"]:
				solids.append([s[0], xf * (s[1] as Transform3D), tree])
	var near_mm := {}
	var far_mm := {}
	var lods: Array = m["lods"]
	# La sombra de un árbol sale de su silueta (4 triángulos): dibujar cada hoja en el mapa de sombras
	# costaba más de la mitad del cuadro en el bosque.
	var proxy := m["shadow"] as Mesh
	for cell: Vector2i in near:
		near_mm[cell] = [_batch(lods[0], near[cell], 0.0, cls[0], cls[4] and proxy == null),
			_batch(lods[1] if lods[1] != null else lods[0], near[cell], cls[0], cls[1], cls[4] and m["class"] != "medio" and proxy == null)]
		if proxy != null:
			var shade := _batch(proxy, near[cell], 0.0, 48.0, true)
			shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			near_mm[cell].append(shade)
	if float(cls[2]) > 0.0 and lods[2] != null:
		for cell: Vector2i in far:
			# La LOD lejana original conserva la silueta vertical durante el vuelo.
			# El proxy horizontal queda reservado para sombras y producía árboles
			# deformados al mirarlos desde arriba.
			far_mm[cell] = [_batch(lods[2], far[cell], cls[1], cls[2], false)]
	for t in mine:
		for part: Array in [[near_mm, t["near"]], [far_mm, t["far"]]]:
			for mmi: MultiMeshInstance3D in (part[0] as Dictionary).get(part[1][0], []):
				t["slots"].append([mmi.multimesh, part[1][1], mmi.multimesh.get_instance_transform(part[1][1])])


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
	# Solapar los límites y fundir el cambio evita parpadeos cuando la cámara
	# se mueve rápido o cambia de altura sobre el bosque.
	mmi.visibility_range_begin_margin = 10.0 if begin > 0.0 else 0.0
	mmi.visibility_range_end_margin = 42.0 if end > 0.0 else 0.0
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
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
		points.append(Vector2(cam.global_position.x, cam.global_position.z) - _home)
	for n: Node in get_tree().get_nodes_in_group(&"enemies") + get_tree().get_nodes_in_group(&"npcs"):
		var p := (n as Node3D).global_position
		if cam and p.distance_squared_to(cam.global_position) > 115.0 * 115.0:
			continue
		points.append(Vector2(p.x, p.z) - _home)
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
				if not s[2].is_empty() and is_felled(s[2]):
					continue
				var cs := CollisionShape3D.new()
				cs.shape = s[0]
				cs.transform = s[1]
				if not s[2].is_empty():
					cs.set_meta(&"tree", s[2])
				body.add_child(cs)
			add_child(body)
			_bodies[cell] = body


# --- Tala: cualquier árbol o tronco caído da madera y vuelve al día siguiente ---

func is_felled(tree: Dictionary) -> bool:
	return int(GameSession.world.opened.get(tree["uid"], 0)) >= GameSession.world.day


## Árbol del tronco que tocó un rayo ({} = roca, raíz, pared… o ya talado).
static func tree_of(hit: Dictionary) -> Dictionary:
	var body := hit.get("collider") as StaticBody3D
	if body == null or not body.get_parent() is Vegetation:
		return {}
	var tree: Dictionary = (body.shape_owner_get_owner(body.shape_find_owner(hit["shape"])) as Node).get_meta(&"tree", {})
	return {} if tree.is_empty() or (body.get_parent() as Vegetation).is_felled(tree) else tree


## Para Interactor: lo que hay que mostrar al apuntar a ese árbol.
func target_for(tree: Dictionary) -> Node:
	if not is_instance_valid(_target) or _target.tree["uid"] != tree["uid"]:
		if is_instance_valid(_target):
			_target.queue_free()
		_target = ChopTarget.new()
		_target.tree = tree
		add_child(_target)
	_label()
	return _target


func _label() -> void:
	var hits: int = _target.tree["hits"]
	_target.prompt = "Talar" + ("  %d/%d" % [hits, CHOPS] if hits > 0 else "")


## Un golpe de arma o una F. `from` = quien pega: el árbol cae para el otro lado.
func chop(tree: Dictionary, from: Vector3) -> void:
	if tree.is_empty() or is_felled(tree):
		return
	var xf: Transform3D = tree["xf"]
	var at := to_global(xf.origin)
	var side := (from - at).slide(Vector3.UP).normalized()
	tree["hits"] += 1
	EnemyFx.burst(self, at + side * 0.5 + Vector3.UP * 1.1, Color(0.55, 0.4, 0.24), 14)
	AudioService.play(&"talar", at + Vector3.UP)
	if tree["hits"] < CHOPS:
		if is_instance_valid(_target) and _target.tree["uid"] == tree["uid"]:
			_label()
			EventBus.interaction_focus.emit(_target)
		return
	tree["hits"] = 0
	GameSession.world.opened[tree["uid"]] = GameSession.world.day
	_set_felled(tree, true)
	if tree["falls"]:
		_fall(tree, -side if side != Vector3.ZERO else Vector3.FORWARD)
	var rng := LootService.seeded(hash([tree["uid"], GameSession.world.day]))
	World.spill(self, xf.origin + side * 1.3 + Vector3.UP * 0.9, {"items": [], "resources": {&"madera": rng.randi_range(WOOD[0], WOOD[1])}})


func _set_felled(tree: Dictionary, down: bool) -> void:
	for slot: Array in tree["slots"]:
		var xf: Transform3D = slot[2]
		(slot[0] as MultiMesh).set_instance_transform(slot[1], Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), xf.origin) if down else xf)
	var at: Vector3 = (tree["xf"] as Transform3D).origin
	var cell := Vector2i((Vector2(at.x, at.z) / BODY_CELL).floor())
	if _bodies.has(cell): # se rearma sin ese tronco
		(_bodies[cell] as Node).queue_free()
		_bodies.erase(cell)
		_tick = 0.0
	if down:
		_felled.append(tree)
		var stump := model("tocon")
		if tree["falls"] and not stump.is_empty():
			var mi := MeshInstance3D.new()
			mi.mesh = stump["lods"][1] if stump["lods"][1] != null else stump["lods"][0]
			mi.transform = Transform3D((tree["xf"] as Transform3D).basis * 0.7, at)
			mi.visibility_range_end = 60.0
			add_child(mi)
			tree["stump"] = mi
	elif is_instance_valid(tree.get("stump")):
		(tree["stump"] as Node).queue_free()


func _fall(tree: Dictionary, away: Vector3) -> void:
	var xf: Transform3D = tree["xf"]
	var mi := MeshInstance3D.new()
	mi.mesh = tree["mesh"]
	mi.transform = xf
	add_child(mi)
	var axis := Vector3.UP.cross(away).normalized()
	var tw := mi.create_tween()
	tw.tween_method(func(a: float) -> void: mi.basis = Basis(axis, a) * xf.basis, 0.0, 1.45, 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		AudioService.play(&"talar", to_global(xf.origin) + away * 3.0, 0.02, 4.0)
		EnemyFx.burst(self, to_global(xf.origin) + away * 3.0 + Vector3.UP * 0.4, Color(0.4, 0.36, 0.26), 26))
	tw.tween_interval(1.2)
	tw.tween_property(mi, ^"position:y", xf.origin.y - 2.5, 1.4)
	tw.tween_callback(mi.queue_free)


func _restore_felled() -> void:
	_day = GameSession.world.day
	var opened: Dictionary = GameSession.world.opened
	var any := false
	for key: Variant in opened.keys():
		if String(key).begins_with(FELLED):
			if int(opened[key]) < _day:
				opened.erase(key)
			else:
				any = true
	if any:
		for cell: Vector2i in _trees:
			for t: Dictionary in _trees[cell]:
				if is_felled(t):
					_set_felled(t, true)


func _regrow() -> void:
	if _day == GameSession.world.day:
		return
	_day = GameSession.world.day
	for t in _felled:
		GameSession.world.opened.erase(t["uid"])
		_set_felled(t, false)
	_felled.clear()
