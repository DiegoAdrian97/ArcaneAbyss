extends Node
## Streaming de las texturas de arquitectura (PBR 1024 y 2048): cerca se usa la grande, cargada en un hilo; lejos,
## una de un cuarto de lado. Tope de VRAM por calidad (`tex_mb`). Solo toca lo que sabe dónde se usa.

const PARAMS: Array[StringName] = [&"albedo_tex", &"normal_tex", &"orm_tex", &"teja_albedo", &"teja_normal", &"teja_orm"]
const DIR := "res://assets/textures/pbr/"
const TICK := 0.5
const NEAR := 60.0 ## entra la grande
const KEEP := 100.0 ## recién acá se suelta
const CELL := 32.0
const SLICE := 1500 ## microsegundos por cuadro
const HEADER := 52 ## bytes antes de los píxeles en un .ctex

var small: Dictionary[String, ImageTexture] = {} ## la chica queda siempre
var low: Dictionary[String, bool] = {} ## rutas que hoy usan la chica
var bytes: Dictionary[String, int] = {}
var _usage: Dictionary[StringName, Dictionary] = {} ## región -> {ruta: {celda XZ: true}}
var _turns: Dictionary[StringName, int] = {} ## región -> pedido vigente
var _asked := ""
var _tick := 0.0


## Anota dónde se usa cada textura en esta región, de a poco: recorrerla entera de una frenaba el juego un cuarto de segundo.
func note(region: Node3D, id: StringName) -> void:
	var turn := int(_turns.get(id, 0)) + 1
	_turns[id] = turn
	var found := {}
	var left: Array = [[region, Transform3D(Basis.IDENTITY, region.position)]]
	var start := Time.get_ticks_usec()
	while not left.is_empty():
		var next: Array = left.pop_back()
		if is_instance_valid(next[0]):
			_visit(next[0], next[1], found, left)
		if Time.get_ticks_usec() - start > SLICE and is_inside_tree():
			await get_tree().process_frame
			if not is_inside_tree() or _turns.get(id) != turn or not is_instance_valid(region):
				return
			start = Time.get_ticks_usec()
	_usage[id] = found


func forget(id: StringName) -> void:
	_turns[id] = int(_turns.get(id, 0)) + 1
	_usage.erase(id)


func _visit(node: Node, xf: Transform3D, found: Dictionary, left: Array) -> void:
	if node is Node3D and node.get_parent() is Node3D and not node is Region:
		xf = xf * (node as Node3D).transform
	var mats: Array[Material] = []
	var mi := node as MeshInstance3D
	if mi != null and mi.mesh != null:
		for i in mi.mesh.get_surface_count():
			mats.append(mi.get_active_material(i))
	var mmi := node as MultiMeshInstance3D
	if mmi != null and mmi.multimesh != null and mmi.multimesh.mesh != null:
		for i in mmi.multimesh.mesh.get_surface_count():
			mats.append(mmi.material_override if mmi.material_override else mmi.multimesh.mesh.surface_get_material(i))
	var cell := Vector2(floorf(xf.origin.x / CELL), floorf(xf.origin.z / CELL)) * CELL + Vector2.ONE * CELL * 0.5
	for m in mats:
		var sm := m as ShaderMaterial
		if sm == null:
			continue
		for p in PARAMS:
			var path := path_of(sm.get_shader_parameter(p))
			if path != "":
				(found.get_or_add(path, {}) as Dictionary)[cell] = true
	for c in node.get_children():
		left.append([c, xf])


## La ruta de la textura grande que representa `value`; "" si no es de las que se manejan.
static func path_of(value: Variant) -> String:
	var tex := value as Texture2D
	if tex == null:
		return ""
	if tex.has_meta(&"grande"):
		return tex.get_meta(&"grande")
	return tex.resource_path if tex.resource_path.begins_with(DIR) and tex.get_width() >= 1024 else ""


## Qué rutas van en grande: las más cercanas hasta llenar el tope.
static func pick(distance: Dictionary, size: Dictionary, lowered: Dictionary, budget: int) -> Dictionary:
	var order := distance.keys()
	order.sort_custom(func(a: String, b: String) -> bool: return distance[a] < distance[b])
	var out := {}
	var used := 0
	for path: String in order:
		var limit := NEAR if lowered.has(path) else KEEP
		if distance[path] <= limit and used + int(size.get(path, 0)) <= budget:
			used += int(size.get(path, 0))
			out[path] = true
	return out


func _process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = TICK
	var p := GameSession.player as Node3D
	if is_instance_valid(p) and p.is_inside_tree():
		# Volando se pide la de donde vas a estar: la de abajo ya quedó atrás cuando llega.
		var at := Continent.ahead(p) if Continent.rushing() else p.global_position
		update(Vector2(at.x, at.z))


## Un cambio por vuelta: nunca dos subidas o bajadas juntas.
func update(here: Vector2) -> void:
	if _asked != "":
		var status := ResourceLoader.load_threaded_get_status(_asked)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_put(_asked, ResourceLoader.load_threaded_get(_asked) as Texture2D)
			low.erase(_asked)
		_asked = ""
		return
	var distance := {}
	for region: Dictionary in _usage.values():
		for path: String in region:
			var best: float = distance.get(path, INF)
			for cell: Vector2 in region[path]:
				best = minf(best, maxf(0.0, cell.distance_to(here) - CELL * 0.71))
			distance[path] = best
	for path: String in distance:
		if not bytes.has(path):
			var tex := load(path) as Texture2D
			bytes[path] = int(tex.get_width() * tex.get_height() * 4 / 3) if tex else 0
	var mb: Variant = GfxQuality.get_value("tex_mb")
	var full := pick(distance, bytes, low, (256 if mb == null else int(mb)) * 1048576)
	for path: String in full:
		if low.has(path):
			if ResourceLoader.load_threaded_request(path) == OK:
				_asked = path
			return
	for path: String in distance:
		if not full.has(path) and not low.has(path):
			lower(path)
			return


func lower(path: String) -> void:
	if not small.has(path):
		var little := quarter(load(path) as CompressedTexture2D)
		if little == null:
			return
		small[path] = ImageTexture.create_from_image(little)
		small[path].set_meta(&"grande", path)
	low[path] = true
	_put(path, small[path])


## La versión de un cuarto de lado, leída del archivo importado: pedírsela a la placa (get_image) frena el juego entero.
static func quarter(tex: CompressedTexture2D) -> Image:
	var f := FileAccess.open(tex.load_path, FileAccess.READ) if tex else null
	if f == null or f.get_buffer(4).get_string_from_ascii() != "GST2":
		return null
	f.seek(HEADER - 16)
	var kind := f.get_32() # 0: los píxeles tal cual
	var w := f.get_16()
	var h := f.get_16()
	var mips := f.get_32()
	var format := f.get_32() as Image.Format
	if kind != 0 or mips < 3:
		return null
	var size := Image.create_empty(w / 4, h / 4, true, format).get_data_size()
	f.seek(f.get_length() - size)
	return Image.create_from_data(w / 4, h / 4, true, format, f.get_buffer(size))


## Cambia la textura en todos los materiales compartidos; sin referencias, la grande se descarga sola.
func _put(path: String, tex: Texture2D) -> void:
	if tex == null:
		return
	for m: Variant in MaterialLibrary._cache.values():
		var sm := m as ShaderMaterial
		if sm == null:
			continue
		for p in PARAMS:
			if path_of(sm.get_shader_parameter(p)) == path:
				sm.set_shader_parameter(p, tex)


## Al salir a una mazmorra vuelve todo a grande: ahí no hay quien las suba.
func _exit_tree() -> void:
	for path: String in low.keys():
		_put(path, load(path) as Texture2D)
	low.clear()
