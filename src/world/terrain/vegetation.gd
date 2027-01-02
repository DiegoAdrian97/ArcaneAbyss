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
	"arbol_otono": ["arbol"], "arbol_dorado": ["arbol"], "sauce": ["arbol"], "cerezo": ["arbol"], "pino_a": ["arbol"], "arbol_pantano_a": ["arbol"], "arbol_pantano_b": ["arbol"], "pino_b": ["arbol"],
	"arbol_abedul": ["arbol"], "arbol_alamo": ["arbol"], "arbol_haya": ["arbol"], "arbol_roble_viejo": ["arbol"], "arbol_fresno": ["arbol"],
	"arbol_joven": ["arbol"], "arbol_arce": ["arbol"], "arbol_muerto_c": ["arbol"], "arbol_mangle": ["arbol"], "pino_tejo": ["arbol"],
	"pino_alerce": ["arbol"], "pino_cipres": ["arbol"], "pino_torcido": ["arbol"], "pino_cedro": ["arbol"], "pino_nevado_a": ["arbol"],
	"pino_nevado_b": ["arbol"], "acantilado_b": ["roca"], "acantilado_helado": ["roca"],
	"roca_g": ["medio"], "roca_h": ["medio"], "roca_musgo_a": ["medio"], "roca_musgo_b": ["medio"], "roca_musgo_c": ["roca"],
	"roca_helada_a": ["medio"], "roca_helada_b": ["roca"], "roca_helada_c": ["medio"],
	"girasol": ["chico"], "trigo": ["chico"], "lavanda": ["chico"], "juncos": ["chico"], "nenufar": ["chico"], "hierba_medicinal": ["chico"], "hongo_c": ["chico"],
	"roca_c": ["medio"], "roca_d": ["medio"], "roca_e": ["chico"], "roca_f": ["roca"], "hongo_gigante": ["medio"],
	"cristal_a": ["medio"], "cristal_b": ["medio"], "cristal_c": ["chico"],
	"tronco_caido": ["medio"], "tocon": ["medio"], "raiz_a": ["medio"],
}
## class -> [lod0 end, lod1 end, lod2 end, near cell size, shadows]
const CLASSES: Dictionary = {
	"arbol": [32.0, 90.0, 650.0, 44.0, true], "roca": [70.0, 160.0, 520.0, 64.0, true],
	"medio": [45.0, 100.0, 0.0, 32.0, true], "chico": [30.0, 55.0, 0.0, 22.0, false],
}
const BODY_CELL := 32.0
const REACH := 56.0
const BLOCK := 3 ## celdas por lado que de lejos se dibujan juntas, en un solo lote
## Desde acá el árbol es un cartel (TreeImpostor): la malla media termina antes.
const IMPOSTOR_FROM := {"bajo": 48.0, "mac": 48.0, "medio": 55.0, "alto": 60.0, "ultra": 80.0}

## Matas que de lejos también son un cartel (el que hornea TreeImpostor) y así se ven hasta más allá.
const BUSHES: Array[String] = ["arbusto_a", "arbusto_b"]
const BUSH_CARD := 44.0 ## metros a los que la mata pasa a cartel
const BUSH_REACH := 1.5 ## cuánto más lejos llega que la malla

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
			for mesh: Mesh in lods:
				if mesh != null:
					MaterialLibrary.apply_mesh(mesh)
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


## Pies de los árboles en pie a `ring` celdas de `here`, en el mundo (sonido y rayos de sol).
static func trees_near(scene: SceneTree, here: Vector3, ring: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for n: Node in scene.get_nodes_in_group(TreeImpostor.GROUP):
		var veg := n as Vegetation
		var cell := Vector2i(((Vector2(here.x, here.z) - veg._home) / BODY_CELL).floor())
		for dz in range(-ring, ring + 1):
			for dx in range(-ring, ring + 1):
				for t: Dictionary in veg._trees.get(cell + Vector2i(dx, dz), []):
					if t.falls and not veg.is_felled(t):
						out.append(veg.to_global((t.xf as Transform3D).origin))
	return out


static var _shrunk: Dictionary = {} ## Mesh -> materiales propios de matas y arbustos


## Las matas y arbustos se achican contra el suelo antes del corte, en vez de desaparecer de golpe.
static func _fade_out(mesh: Mesh, end: float) -> void:
	if not _shrunk.has(mesh):
		var own: Array[ShaderMaterial] = []
		for i in mesh.get_surface_count():
			var m := mesh.surface_get_material(i) as ShaderMaterial
			if m and m.shader.resource_path.ends_with("follaje.gdshader"):
				m = m.duplicate() as ShaderMaterial
				mesh.surface_set_material(i, m)
				own.append(m)
		_shrunk[mesh] = own
	for m: ShaderMaterial in _shrunk[mesh]:
		m.set_shader_parameter(&"fin", end)


static func transform_of(list: PackedFloat32Array, i: int, factor: float) -> Transform3D:
	var s := list[i + 4] * factor
	return Transform3D(Basis(Vector3.UP, list[i + 3]).scaled(Vector3.ONE * s), Vector3(list[i], list[i + 1], list[i + 2]))


var _built := false
var _forest: Array[Array] = []
var _detail_key := Vector2.ZERO
var _detail_preset := ""
var _distant: Array[MultiMeshInstance3D] = [] ## siluetas lejanas de árboles, una por celda y una por bloque
var _blocks: Array[Array] = [] ## [bloque, celdas que reemplaza, de su centro al de la celda más corrida]
var _impostors_on := true
var _quiet := false ## armando, quizá en un hilo: las distancias se calculan una vez, al final, y no se toca nada compartido
var _fades: Dictionary = {} ## Mesh -> dónde se achica; los materiales son de todos, se cambian en el hilo principal
static var cards: Dictionary = {} ## copia de TreeImpostor para el hilo que está armando

func _detail() -> void:
	var view := clampf(float(SettingsService.get_value(&"video", &"view_distance")), 240.0, 600.0)
	var shadow := float(GfxQuality.get_value("sombra_dist"))
	var key := Vector2(view,shadow)
	if _detail_key == key and _detail_preset == GfxQuality.preset:
		return
	_detail_key = key
	_detail_preset = GfxQuality.preset
	var ranges: Vector4 = {
		"bajo": Vector4(32, 90, 76, 44), "mac": Vector4(32, 90, 76, 44),
		"medio": Vector4(36, 115, 94, 54), "alto": Vector4(41, 134, 120, 66),
		"ultra": Vector4(52, minf(view * 0.78, 255.0), 180, 96)
	}.get(GfxQuality.preset, Vector4(36, 115, 94, 54))
	for group in _forest:
		var items: Array = group[0]
		var last := items.back() as MultiMeshInstance3D
		var mid := items[1] as MultiMeshInstance3D
		var tree: bool = group[1] == "arbol"
		# Escalonar las celdas sin volver transparentes los troncos.
		var cell := (items[0] as MultiMeshInstance3D).position
		var stagger := 1.0 + 0.06 * sin(cell.x * 1.7 + cell.z * 0.71)
		var split := (ranges.x if tree else float(group[2])) * stagger
		# Reservar los planos cruzados solo para el banco de niebla.
		var limit := view * 0.9 if GfxQuality.preset == "ultra" else (minf(view * 0.68, ranges.y * 1.15) if GfxQuality.preset == "alto" else ranges.y)
		var card: bool = _impostors_on and group[3] != null and (group[3] as Node).has_meta(&"impostor")
		var crown: float = (float(IMPOSTOR_FROM.get(GfxQuality.preset, 55.0)) if card else maxf(ranges.y, limit)) * stagger
		# Sin fundido, algo oculto aparece recién a `margen` del corte: hay que solaparlos o queda un anillo vacío.
		var m := split * 0.0275
		items[0].visibility_range_end_margin = m
		mid.visibility_range_begin_margin = m
		items[0].visibility_range_end = split + m
		mid.visibility_range_begin = split - m
		if tree:
			mid.visibility_range_end = crown if group[3] else 650.0
			if group[3]:
				var k := clampf(crown * 0.03, 1.5, 4.5)
				mid.visibility_range_end = crown + k
				group[3].visibility_range_begin = crown - k
				mid.visibility_range_end_margin = k
				group[3].visibility_range_begin_margin = k
				group[3].visibility_range_end = view * 0.93 + 36.0
			if last != mid:
				last.visibility_range_end = Atmosphere.max_shadow_reach(shadow) + 32.0
		else:
			mid.visibility_range_end = (ranges.z if group[1] == "medio" else ranges.w) * stagger
			if group[3]:
				mid.visibility_range_end = maxf(BUSH_CARD, split + 4.0) * stagger
				group[3].visibility_range_begin = mid.visibility_range_end
				group[3].visibility_range_end = ranges.z * BUSH_REACH * stagger
			# La celda se corta por su centro: la planta tiene que irse media celda antes.
			var end: float = (ranges.z if group[1] == "medio" else ranges.w) - (16.0 if group[1] == "medio" else 11.0)
			for mmi: MultiMeshInstance3D in [items[0], mid]:
				_fades[mmi.multimesh.mesh] = 0.0 if group[3] else end
	# Un bloque entra recién cuando todas sus celdas ya son siluetas.
	for b in _blocks:
		var block := b[0] as MultiMeshInstance3D
		var begin := 0.0
		var end := 0.0
		for cell: MultiMeshInstance3D in b[1]:
			begin = maxf(begin, cell.visibility_range_begin + cell.visibility_range_begin_margin)
			end = maxf(end, cell.visibility_range_end)
		block.visibility_range_begin = begin + float(b[2])
		block.visibility_range_end = maxf(end, begin + 1.0) + float(b[2])
	if not _quiet:
		_fade()


func _fade() -> void:
	for mesh: Mesh in _fades:
		_fade_out(mesh, _fades[mesh])
	_fades.clear()


func _ready() -> void:
	build()
	if data == null:
		return
	_restore_felled()
	GfxQuality.changed.connect(_detail)
	_detail()
	_fade()
	add_to_group(TreeImpostor.GROUP)
	for d in _distant:
		TreeImpostor.request(d.get_meta(&"especie"), d.get_meta(&"fuente"))
		apply_impostor(d.get_meta(&"especie"))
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
	_quiet = true
	for species: String in data.instances:
		apply_impostor(species)
	_detail()
	_quiet = false


func _add_species(m: Dictionary, list: PackedFloat32Array, species: String) -> void:
	var gives_wood: bool = m["class"] == "arbol" or species == "tronco_caido"
	var mine: Array[Dictionary] = []
	var cls: Array = CLASSES[m["class"]].duplicate()
	var holder := Node3D.new() # uno por especie: Continent los suma de a uno
	holder.name = species
	add_child(holder)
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
	var far := near
	for i in range(0, list.size(), 5):
		var xf := transform_of(list, i, m["scale"])
		var flat := Vector2(xf.origin.x, xf.origin.z)
		(near.get_or_add(Vector2i((flat / float(cls[3])).floor()), []) as Array).append(xf)
		var tree := {}
		if gives_wood:
			var near_cell := Vector2i((flat / float(cls[3])).floor())
			var far_cell := near_cell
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
	var boxes: Dictionary[Vector2i, AABB] = {}
	var lods: Array = m["lods"]
	# La sombra de un árbol sale de su silueta (4 triángulos): dibujar cada hoja en el mapa de sombras
	# costaba más de la mitad del cuadro en el bosque.
	var proxy := m["shadow"] as Mesh
	# Caja común de todas las representaciones, en CPU: preguntarle el AABB al MultiMesh desde el hilo
	# de Continent espera un cuadro entero por llamada.
	var whole := (lods[0] as Mesh).get_aabb()
	for shape: Mesh in [lods[1], lods[2], proxy]:
		if shape != null:
			whole = whole.merge(shape.get_aabb())
	for cell: Vector2i in near:
		var packed := _pack_cell(near[cell], whole)
		boxes[cell] = packed[3]
		near_mm[cell] = [_batch(holder, lods[0], packed, 0.0, cls[0], cls[4] and proxy == null),
			_batch(holder, lods[1] if lods[1] != null else lods[0], packed, cls[0], cls[1], cls[4] and m["class"] != "medio" and proxy == null)]
		# Una sola representación 3D por celda, también para rocas y acantilados.
		near_mm[cell][1].set_meta(&"map_baker_middle", true)
		if proxy != null:
			var shade := _batch(holder, proxy, packed, 0.0, 48.0, true)
			shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			near_mm[cell].append(shade)
		if float(cls[2]) > 0.0 and lods[2] != null:
			if proxy:
				# La silueta lejana y la sombra usan las mismas transformaciones, incluso al talar.
				var shade_instance: MultiMeshInstance3D = near_mm[cell][2]
				var distant_instance := MultiMeshInstance3D.new()
				distant_instance.multimesh = shade_instance.multimesh
				distant_instance.position = shade_instance.position
				distant_instance.visibility_range_begin = cls[1]
				distant_instance.visibility_range_end = cls[2]
				distant_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				holder.add_child(distant_instance)
				far_mm[cell] = [distant_instance]
				distant_instance.set_meta(&"especie", species)
				distant_instance.set_meta(&"fuente", lods[1] if lods[1] != null else lods[0])
				distant_instance.set_meta(&"datos", packed)
				distant_instance.set_meta(&"arboles", mine.filter(func(t: Dictionary) -> bool: return t["near"][0] == cell).map(func(t: Dictionary) -> Array: return [t, t["near"][1]]))
				_distant.append(distant_instance)
			else:
				far_mm[cell] = [_batch(holder, lods[2], packed, cls[1], cls[2], false)]
		elif species in BUSHES and lods[2] != null:
			var bush := _batch(holder, lods[2], packed, BUSH_CARD, cls[1], false)
			bush.set_meta(&"especie", species)
			bush.set_meta(&"fuente", lods[1] if lods[1] != null else lods[0])
			bush.set_meta(&"datos", packed)
			bush.set_meta(&"arboles", [])
			far_mm[cell] = [bush]
			_distant.append(bush)
	for cell: Vector2i in near_mm:
		var items: Array = near_mm[cell]
		var distant := far_mm[cell][0] as MultiMeshInstance3D if far_mm.has(cell) else null
		# Godot mide desde el centro del AABB. Todas las representaciones de
		# una celda deben usar exactamente el mismo centro y los mismos límites.
		var parts := items.duplicate()
		if distant:
			parts.append(distant)
		for part: MultiMeshInstance3D in parts:
			part.custom_aabb = boxes[cell]
		if m["class"] != "roca":
			_forest.append([items, m["class"], cls[0], distant])
	for t in mine:
		var layers := [[near_mm,t["near"]]]
		if proxy == null:
			layers.append([far_mm,t["far"]])
		for part: Array in layers:
			for mmi: MultiMeshInstance3D in (part[0] as Dictionary).get(part[1][0], []):
				t["slots"].append([mmi.multimesh, part[1][1], Transform3D(t["xf"].basis, t["xf"].origin - mmi.position)])
	if not far_mm.is_empty():
		_add_blocks(holder, near, far_mm, mine, whole, species)


## De lejos, BLOCK×BLOCK celdas son un solo lote. Lo cambia el motor (`visibility_parent`): o el bloque o sus celdas.
func _add_blocks(holder: Node3D, near: Dictionary, far_mm: Dictionary, mine: Array[Dictionary], whole: AABB, species: String) -> void:
	var groups: Dictionary[Vector2i, Array] = {}
	for cell: Vector2i in far_mm:
		(groups.get_or_add(Vector2i((Vector2(cell) / BLOCK).floor()), []) as Array).append(cell)
	for key in groups:
		var cells: Array = groups[key]
		if cells.size() < 2:
			continue
		var list: Array = []
		var first: Dictionary[Vector2i, int] = {}
		for cell: Vector2i in cells:
			first[cell] = list.size()
			list.append_array(near[cell])
		var packed := _pack_cell(list, whole)
		var sample := far_mm[cells[0]][0] as MultiMeshInstance3D
		var block := _batch(holder, sample.multimesh.mesh, packed, sample.visibility_range_begin, sample.visibility_range_end, false)
		block.name = "Bloque%d_%d" % [key.x, key.y]
		block.custom_aabb = packed[3]
		var centre := block.position + block.custom_aabb.get_center()
		var spread := 0.0
		var parts: Array[MultiMeshInstance3D] = []
		for cell: Vector2i in cells:
			var part := far_mm[cell][0] as MultiMeshInstance3D
			spread = maxf(spread, centre.distance_to(part.position + part.custom_aabb.get_center()))
			part.visibility_parent = NodePath("../" + block.name)
			parts.append(part)
		_blocks.append([block, parts, spread])
		var trees: Array = []
		for t in mine:
			if first.has(t["near"][0]):
				var i: int = first[t["near"][0]] + int(t["near"][1])
				trees.append([t, i])
				t["slots"].append([block.multimesh, i, Transform3D(t["xf"].basis, t["xf"].origin - block.position)])
		if sample.has_meta(&"especie"):
			block.set_meta(&"especie", species)
			block.set_meta(&"fuente", sample.get_meta(&"fuente"))
			block.set_meta(&"datos", packed)
			block.set_meta(&"arboles", trees)
			_distant.append(block)


## Sustituye juntos el árbol lejano y el recorte que proyecta su sombra.
func apply_impostor(species: String) -> void:
	var card: ArrayMesh = cards.get(species) if _quiet else TreeImpostor.mesh_of(species)
	if card == null:
		return
	var changed := false
	for d in _distant:
		if d.get_meta(&"especie") != species or d.has_meta(&"impostor"):
			continue
		var packed: Array = d.get_meta(&"datos")
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = card
		mm.instance_count = packed[2]
		mm.buffer = packed[1]
		for entry: Array in d.get_meta(&"arboles"):
			var tree: Dictionary = entry[0]
			var xf := Transform3D((tree["xf"] as Transform3D).basis, (tree["xf"] as Transform3D).origin - d.position)
			tree["slots"].append([mm, entry[1], xf])
			if not _quiet and is_felled(tree): # armando se deja para _restore_felled
				mm.set_instance_transform(entry[1], Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), xf.origin))
		d.set_meta(&"silueta", d.multimesh)
		d.set_meta(&"impostor", mm)
		if card.has_meta(&"sombra_copa"):
			d.set_meta(&"sombra_original", d.multimesh.mesh)
			d.set_meta(&"sombra_copa", card.get_meta(&"sombra_copa"))
		# El cartel es más ancho que la silueta: agrandar parejo, sin mover el centro que mide Godot.
		d.custom_aabb = d.custom_aabb.grow(card.custom_aabb.size.x * 0.5)
		_set_card(d, _impostors_on)
		changed = true
	if changed:
		_redetail()


## Se conserva el MultiMesh que ya recibe las transformaciones de tala y rebrote.
func _set_card(d: MultiMeshInstance3D, on: bool) -> void:
	var silhouette := d.get_meta(&"silueta") as MultiMesh
	var target := (d.get_meta(&"impostor") if on else silhouette) as MultiMesh

	var parent_path := d.visibility_parent
	var dependents: Array[MultiMeshInstance3D] = []
	var paths: Array[NodePath] = []

	if d.is_inside_tree():
		for b in _blocks:
			if b[0] != d:
				continue
			for part: MultiMeshInstance3D in b[1]:
				dependents.append(part)
				paths.append(part.visibility_parent)
				part.visibility_parent = NodePath("")
			break

		d.visibility_parent = NodePath("")

	if d.has_meta(&"sombra_copa"):
		var shadow := d.get_meta(&"sombra_copa" if on else &"sombra_original") as Mesh
		if silhouette.mesh != shadow:
			silhouette.mesh = shadow

	if d.multimesh != target:
		d.multimesh = target

	if d.is_inside_tree():
		d.visibility_parent = parent_path
		for i in dependents.size():
			dependents[i].visibility_parent = paths[i]

## Para medir: vuelve a la silueta y a las distancias de antes.
func use_impostors(on: bool) -> void:
	_impostors_on = on
	for d in _distant:
		if d.has_meta(&"impostor"):
			_set_card(d, on)
	_redetail()


## Antes de borrarla: las tablas de árboles de una región grande tardan 100 ms en soltarse; que lo haga un hilo.
func empty_out() -> void:
	for old in _emptying.duplicate():
		if WorkerThreadPool.is_task_completed(old):
			WorkerThreadPool.wait_for_task_completion(old)
			_emptying.erase(old)
	var bag: Array = [_trees, _solids, _forest, _distant, _blocks, _felled, data]
	_trees = {}
	_solids = {}
	_forest = []
	_distant = []
	_blocks = []
	_felled = []
	data = null
	set_physics_process(false)
	_emptying.append(WorkerThreadPool.add_task(func() -> void: bag.clear()))


static var _emptying: Array[int] = []


static func finish() -> void:
	for task in _emptying:
		WorkerThreadPool.wait_for_task_completion(task)
	_emptying.clear()


func _redetail() -> void:
	if _quiet:
		return
	_detail_preset = ""
	_detail()


# Las tres distancias y la sombra comparten el cálculo de las transformaciones.
func _pack_cell(list: Array, whole: AABB) -> Array:
	var center := Vector3.ZERO
	for xf: Transform3D in list:
		center += xf.origin
	center /= list.size()
	# Un envío contiguo por lote, incluso cuando se prepara otra región.
	var buffer := PackedFloat32Array()
	buffer.resize(list.size() * 12)
	var bounds := AABB()
	for i in list.size():
		var xf: Transform3D = list[i]
		var b := xf.basis
		var origin := xf.origin - center
		var box := Transform3D(b, origin) * whole
		bounds = box if i == 0 else bounds.merge(box)
		for row in 3:
			var offset := i * 12 + row * 4
			buffer[offset] = b.x[row]
			buffer[offset + 1] = b.y[row]
			buffer[offset + 2] = b.z[row]
			buffer[offset + 3] = origin[row]
	return [center, buffer, list.size(), bounds.grow(0.6)]

func _batch(holder: Node3D, mesh: Mesh, packed: Array, begin: float, end: float, shadows: bool) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = packed[2]
	mm.buffer = packed[1]
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.position = packed[0]
	mmi.visibility_range_begin = begin
	mmi.visibility_range_end = end
	# El fundido alfa ordenaba troncos y copas por lote, incluso a corta distancia.
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	if not shadows:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mmi)
	return mmi


func _physics_process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.3
	var cam := get_viewport().get_camera_3d()
	var points: Array[Vector2] = []
	if cam and get_parent() is Region and _bodies.is_empty():
		var dist := (Vector2(cam.global_position.x, cam.global_position.z) - _home).abs()
		if maxf(dist.x,dist.y) > (get_parent() as Region).half + 160.0:
			return
	if cam != null:
		points.append(Vector2(cam.global_position.x, cam.global_position.z) - _home)
	var occupied := {}
	for n: Node in get_tree().get_nodes_in_group(&"enemies") + get_tree().get_nodes_in_group(&"npcs"):
		var p := (n as Node3D).global_position
		if cam and p.distance_squared_to(cam.global_position) > 115.0 * 115.0:
			continue
		var local := Vector2(p.x,p.z)-_home
		var slot := Vector2i((local/8.0).floor())
		if not occupied.has(slot):
			occupied[slot] = true
			points.append((Vector2(slot)+Vector2(0.5,0.5))*8.0)
	var wanted: Dictionary = {}
	for k in points.size():
		var reach := REACH if k == 0 else 12.0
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
