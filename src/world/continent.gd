class_name Continent
extends Node3D
## La superficie es un solo mapa sin cortes: las zonas hechas a mano van en su lugar (`RegionDefinition.origin`) y todo lo de
## alrededor lo arma Mundo, de a sectores. Lo que pisás llega con la pantalla de carga; lo demás se arma detrás, de a pedazos.
## Las que quedan lejos se sueltan de a pedazos y se vuelven a armar al acercarse: lo que importa (cofres, muertes,
## puertas, botín) vive en la partida, no en los nodos.

signal region_ready(id: StringName)

const FAR_LAND := "res://assets/regions/continente/lejos.scn"
const TICK := 0.2
const BUDGET := 0.09 ## parte del cuadro para sumar pedazos de la vecina: a pocos fps no se eterniza
const MARGIN := 4.0 ## metros afuera de un pedazo del mapa para que cuente como haber cruzado
const EDGE := 7.0 ## Hasta dónde se puede volar antes de la pared del fin del mapa.
const SETTLE := 0.6 ## segundos en la zona nueva antes de anunciarla: por la frontera se va y viene
## Metros más allá de la distancia de vista: se arma antes de LOAD y se suelta recién pasado DROP.
const LOAD_MARGIN := 60.0
const DROP_MARGIN := 180.0
const LOOK_AHEAD := 4.0 ## segundos: volando se pide lo que hay donde vas a estar
const FLIGHT := 14.0 ## m/s desde los que se carga con apuro
const RUSH := 2.0
const SKY := 600.0 ## de acá para arriba está el Abismo

const LOOT := "res://assets/models/env/botin/"
const Interiores := preload("res://src/world/build/interiores.gd")
const Batcher := preload("res://src/world/build/batcher.gd")
const Fusion := preload("res://src/world/lod/fusion.gd")
const Hlod := preload("res://src/world/lod/hlod.gd")
const TextureStream := preload("res://src/world/lod/texture_stream.gd")
const Purga := preload("res://src/world/lod/purga.gd")

## El medidor recorre todas: ahí no se suelta ninguna.
var release_far := Medidor.pedido() == ""
var textures := TextureStream.new()
var _streaming := false ## ya se llamó a bring_neighbours
var _busy := false
var map_baking := false
var regions: Dictionary[StringName, Region] = {}
var _held: Dictionary[String, Resource] = {}
var _models: Dictionary[StringName, Array] = {} ## región -> modelos que trajo
var _tick := 0.0
## Arma la región que viene. Hilo propio: en los del motor, esperando al dibujo, dejaba sin lugar al pasto y se trababa todo.
var _worker: Thread
var _coming: Array[Region] = []
static var _built: Array[RegionDefinition] = []
static var _orphans: Dictionary[Thread, Array] = {} ## hilo -> regiones que nadie espera
var _loose: Array[Array] = [] ## [nodo, padre] que todavía no entraron
var mundo: Mundo
var _stay := 0.0

static func origin_of(id: StringName) -> Vector3:
	var def := Database.get_def(&"region", id) as RegionDefinition
	return def.origin if def else Vector3.ZERO

## Las que existen en esta versión, con su lugar en el mapa.
static func built() -> Array[RegionDefinition]:
	if _built.is_empty():
		for def: RegionDefinition in Database.all(&"region"):
			if def.scene_path != "" and ResourceLoader.exists(def.scene_path):
				_built.append(def)
	return _built

## Zona de ese punto.
static func at(pos: Vector3) -> StringName:
	var hand := at_mano(pos)
	return hand if hand != &"" else Mundo.datos().zona_en(pos.x, pos.z)

## Zona hecha a mano que contiene ese punto ("" = la tierra de alrededor). El Abismo flota arriba de las demás.
static func at_mano(pos: Vector3) -> StringName:
	for def in built():
		if absf(pos.x - def.origin.x) <= def.half and absf(pos.z - def.origin.z) <= def.half and _same_height(def, pos):
			return def.id
	return &""

static func _same_height(def: RegionDefinition, pos: Vector3) -> bool:
	return (def.origin.y > SKY) == (pos.y > SKY)

## El pedazo de mapa cargado que contiene ese punto: una zona a mano o un sector. null = todavía no está.
func under(pos: Vector3) -> Region:
	var hand := at_mano(pos)
	return regions.get(hand) if hand != &"" else mundo.sector_en(pos.x, pos.z)

func add(region: Region) -> void:
	if not region.has_meta(&"vestida"):
		Interiores.furnish(region)
		for poi: Node3D in _places(region):
			Oclusores.vestir(poi)
			Fusion.put(region.region_id, poi)
			Batcher.batch(poi)
			Hlod.build(poi, region.region_id)
		region.set_meta(&"vestida", true)
	textures.note(region, region.region_id)
	regions[region.region_id] = region
	mundo.marcar()
	QuestPlaces.forget()
	region_ready.emit(region.region_id)

func _ready() -> void:
	add_child(textures)
	mundo = Mundo.new()
	add_child(mundo)
	if ResourceLoader.exists(FAR_LAND):
		var far := (load(FAR_LAND) as PackedScene).instantiate()
		add_child(far)
		mundo.tapar(far)

## Si se entra a una mazmorra con la vecina a medio armar, lo que quedó suelto se borra acá.
func _exit_tree() -> void:
	if _worker:
		_discard(_worker, _coming)
		_coming = []
	for left in _loose:
		(left[0] as Node).free()
	_loose.clear()
	for r in _coming:
		_scrap(r)
	_coming.clear()

## Sin esperar: el hilo necesita al cuadro principal para crear mallas, y esperarlo acá los traba a los dos.
static func _discard(worker: Thread, box: Array[Region]) -> void:
	_orphans[worker] = box
	while _orphans.has(worker) and worker.is_alive():
		await (Engine.get_main_loop() as SceneTree).process_frame
	_bury(worker)

## Una región que no llegó a entrar, con lo que el hilo ya le había sacado.
static func _scrap(r: Region) -> void:
	for left: Array in r.get_meta(&"piezas", []):
		(left[0] as Node).free()
	r.free()

static func _bury(worker: Thread) -> void:
	if _orphans.has(worker):
		worker.wait_to_finish()
		for r: Region in _orphans[worker]:
			_scrap(r)
		_orphans.erase(worker)

## Al cerrar el juego ya no hay cuadros: se atiende al dibujo a mano para que el hilo pueda terminar.
static func finish() -> void:
	Vegetation.finish()
	for worker: Thread in _orphans.keys():
		while worker.is_alive():
			RenderingServer.force_sync()
			OS.delay_msec(1)
		_bury(worker)

func height_at(x: float, z: float) -> float:
	for r: Region in regions.values():
		if r.contains(x, z):
			return r.height_at(x, z)
	return mundo.height_at(x, z)

## Metros desde `pos` hasta el cuadrado de una región (0 o menos = adentro).
static func gap(def: RegionDefinition, pos: Vector3) -> float:
	return maxf(absf(pos.x - def.origin.x), absf(pos.z - def.origin.z)) - def.half + (0.0 if _same_height(def, pos) else 9000.0)

## Qué conviene hacer: [región a armar, región a soltar] ("" = nada). Histéresis entre los dos márgenes.
## `next`: dónde vas a estar; lo que queda cerca de cualquiera de los dos puntos se trae y no se suelta.
static func plan(defs: Array[RegionDefinition], loaded: Array, keep: StringName, pos: Vector3, view: float, next := Vector3.INF) -> Array[StringName]:
	var out: Array[StringName] = [&"", &""]
	var nearest := view + LOAD_MARGIN
	for def in defs:
		var d := minf(gap(def, pos), gap(def, next)) if next.is_finite() else gap(def, pos)
		if def.id in loaded:
			if def.id != keep and d > view + DROP_MARGIN:
				out[1] = def.id
		elif d < nearest:
			nearest = d
			out[0] = def.id
	return out

## Dónde va a estar el jugador en unos segundos si sigue así.
static func ahead(p: Node3D) -> Vector3:
	var body := p as CharacterBody3D
	return p.global_position + (body.velocity * Vector3(1, 0, 1) * LOOK_AHEAD if body else Vector3.ZERO)

static func rushing() -> bool:
	var p := GameSession.player as CharacterBody3D
	return is_instance_valid(p) and Vector2(p.velocity.x, p.velocity.z).length() > FLIGHT

## Microsegundos por cuadro para sumar o soltar pedazos.
func _slice() -> float:
	return clampf(get_process_delta_time() * 1e6 * BUDGET, 1500.0, 5000.0) * (RUSH if rushing() else 1.0)

static func _view() -> float:
	return clampf(float(SettingsService.get_value(&"video", &"view_distance")), 240, 600)

func prepare_map_area(area: Rect2) -> bool:

	while _busy or _worker != null:
		await get_tree().process_frame

	var wanted: Array[StringName] = []

	# Cargar regiones construidas manualmente.
	for def in built():

		# El Abismo tiene su propio mapa.
		if def.id == &"abismo":
			continue

		var region_area := Rect2(
			Vector2(
				def.origin.x - def.half,
				def.origin.z - def.half
			),
			Vector2.ONE * def.half * 2.0
		)

		if not region_area.intersects(area):
			continue

		wanted.append(def.id)

		if not regions.has(def.id):

			await _stream_in(def.id)

			if not regions.has(def.id):
				return false

	# Liberar regiones fuera de la captura.
	for key in regions.keys():

		var id: StringName = key

		if id in wanted:
			continue

		if is_instance_valid(World.current):
			if World.current.level_root == regions[id]:
				continue

		await release(id)

	# Cargar los sectores procedurales.
	var success := await mundo.prepare_map_area(area)

	if not success:
		return false

	mundo.marcar()

	await get_tree().process_frame

	return true
	
## Trae las regiones cercanas que faltan, una por vez.
func bring_neighbours() -> void:
	_streaming = true
	while _busy:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_busy = true
	for def in built():
		var p := GameSession.player
		if not regions.has(def.id) and (not release_far or not is_instance_valid(p) or gap(def, p.global_position) < _view() + LOAD_MARGIN):
			await _bring(def)
			if not is_inside_tree():
				return
	_busy = false

## Suelta una región de a pedazos, dentro del presupuesto por cuadro.
func release(id: StringName) -> void:
	var region: Region = regions.get(id)
	if region == null:
		return
	_busy = true
	regions.erase(id)
	textures.forget(id)
	NavTiles.forget(region)
	mundo.marcar()
	QuestPlaces.forget()
	# El cielo es uno solo y puede vivir en la región que se va.
	for a: Node in get_tree().get_nodes_in_group(&"atmosfera"):
		if region.is_ancestor_of(a):
			a.reparent(self)
	# El botín sigue anotado en la partida: se recrea al volver.
	if is_instance_valid(World.current) and World.current.continent == self:
		for drop: Node in World.current.drops.get_children():
			if drop is LootDrop and LootDrop.place_of((drop as LootDrop).position) == String(id):
				drop.queue_free()
	region.set_physics_process(false) # sin esconderla: ya está fuera de la vista y avisarle a cada pieza trababa el cuadro
	# Primero las piezas de adentro; el terreno al final, que otros le preguntan la altura.
	var parts: Array[Node] = []
	var ground: Node = region.get_node_or_null(^"Terrain")
	if ground:
		parts.append(ground)
	for child in region.get_children():
		if child != ground:
			parts.append(child)
	var opened := {}
	while not parts.is_empty():
		var start := Time.get_ticks_usec()
		var budget_us := _slice()
		while not parts.is_empty() and Time.get_ticks_usec() - start < budget_us:
			var piece: Variant = parts.pop_back()
			if not is_instance_valid(piece):
				continue
			var node := piece as Node
			if node.get_parent() == region and not opened.has(node):
				opened[node] = true
				parts.append(node)
				# Las copias lejanas se van con su lugar, después de los originales que cuelgan de ellas.
				parts.append_array(node.get_children().filter(func(n: Node) -> bool: return not String(n.name).begins_with("Lejano")))
				continue
			if node is Vegetation:
				(node as Vegetation).empty_out()
			node.free()
		await get_tree().process_frame
		if not is_inside_tree():
			return
	var def := Database.get_def(&"region", id) as RegionDefinition
	region.free()
	_held.erase(def.scene_path) # con la escena se van el relieve y la vegetación
	var shared := {}
	for path: String in _models.get(id, []):
		shared[path] = true
	_models.erase(id)
	for other: Array in _models.values():
		for path: String in other:
			shared.erase(path)
	for path: String in shared:
		_held.erase(path)
	await get_tree().process_frame
	Purga.run()
	_busy = false

func _bring(def: RegionDefinition) -> void:
	await _load(def.scene_path)
	var scene := _held.get(def.scene_path) as PackedScene
	if scene == null or not is_inside_tree():
		return
	# Lo que comparten las regiones se carga acá: los hilos no pueden pelearse por esas cachés.
	for species: String in Vegetation.SPECIES:
		if not Vegetation._models.has(species):
			await _load(Vegetation.DIR + species + ".glb")
			if not is_inside_tree():
				return
		Vegetation.model(species)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	while mundo._hilo != null: # un hilo por vez: comparten las cachés de materiales
		await get_tree().process_frame
		if not is_inside_tree():
			return
	var box := _coming
	Vegetation.cards = TreeImpostor.done()
	_worker = Thread.new()
	_worker.start(func() -> void:
		var r := scene.instantiate() as Region
		r.position = def.origin
		r.prepare()
		r.mark_smoke()
		_split(r)
		box.append(r))
	while _worker.is_alive():
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_worker.wait_to_finish()
	_worker = null
	Vegetation.cards = {}
	var region := _coming[0]
	var paths: Array[String] = []
	paths.assign(region.get_meta(&"modelos"))
	for file in ResourceLoader.list_directory(LOOT):
		if file.ends_with(".glb"):
			paths.append(LOOT + file)
	# Solapar E/S de modelos únicos, con un máximo de tres solicitudes simultáneas.
	var unique := {}
	_models[def.id] = paths.filter(func(path: String) -> bool: return not path.begins_with(LOOT))
	for path in paths:
		if path != "" and not _held.has(path) and ResourceLoader.exists(path):
			unique[path] = true
	paths.assign(unique.keys())
	var asked := 0
	for i in paths.size():
		while asked < mini(paths.size(), i + (6 if rushing() else 3)):
			ResourceLoader.load_threaded_request(paths[asked])
			asked += 1
		await _load(paths[i],true)
		if not is_inside_tree():
			return
	var parts := _loose
	for e: Array in region.get_meta(&"piezas"):
		parts.append(e)
	region.remove_meta(&"piezas")
	region.piecemeal = true
	add_child(region)
	_coming.clear()
	parts.reverse()
	var bare: Array = [] # piezas puestas que todavía no tienen los materiales del juego
	while not parts.is_empty() or not bare.is_empty():
		var start := Time.get_ticks_usec()
		var budget_us := _slice()
		while Time.get_ticks_usec() - start < budget_us:
			if not bare.is_empty():
				MaterialLibrary.apply_some(bare, start + budget_us)
				continue
			if parts.is_empty():
				break
			var next: Array = parts.pop_back()
			var node: Node = next[0]
			node.owner = null
			(next[1] as Node).add_child(node)
			if not next[1] is Vegetation:
				bare.append([node, &""])
		await get_tree().process_frame
		if not is_inside_tree():
			return
	region.settle()
	# Interiores y lotes, un lugar por cuadro para no trabar.
	Interiores.furnish(region)
	for poi: Node3D in _places(region):
		Oclusores.vestir(poi) # antes de juntar en lotes: después ya no se sabe qué modelo era
		var fused := Fusion.path(region.region_id, poi)
		await _load(fused)
		if not is_inside_tree():
			return
		Fusion.put(region.region_id, poi)
		_held.erase(fused)
		Batcher.batch(poi)
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var far := Hlod.path(region.region_id, poi)
		await _load(far)
		if not is_inside_tree():
			return
		Hlod.build(poi, region.region_id)
		_held.erase(far)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	region.set_meta(&"vestida", true)
	add(region)
	_held.erase(def.scene_path) # ya está armada: la escena solo retenía las piezas que se juntaron en lotes

## En el hilo: separa la región en las piezas que después entran de a poco, en orden (los barrios, casa por casa).
static func _split(region: Region) -> void:
	# La atmósfera es una sola y ya está puesta.
	for a: Node in region.find_children("*", "Atmosphere", true, false):
		a.free()
	# La gente entra de a una y al final: cada persona trae su modelo.
	var people: Array = []
	var models: Array[String] = []
	for n: Node in region.find_children("*", "Npc", true, false):
		people.append([n, n.get_parent()])
		models.append(Npc.model_path((n as Npc).npc_id))
	for e: Array in people:
		(e[1] as Node).remove_child(e[0])
	var parts: Array = []
	for p in region.get_children():
		region.remove_child(p)
		parts.append([p, region])
		if p is DetailGroup:
			(p as DetailGroup).limit()
		if p.get_script() == null or p is Terrain or p is Vegetation or p is DetailGroup:
			for piece in p.get_children():
				p.remove_child(piece)
				parts.append([piece, p])
	parts.append_array(people)
	region.set_meta(&"piezas", parts)
	region.set_meta(&"modelos", models)

## Los lugares horneados (scenes/poi), que es lo que se amuebla y se junta en lotes.
static func _places(region: Node) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for c: Node in region.get_children():
		if c is Node3D and c.scene_file_path.begins_with("res://scenes/poi/"):
			out.append(c)
	return out

## Del disco a la memoria sin frenar el cuadro; queda guardado mientras viva el continente.
func _load(path: String, requested := false) -> void:
	if path == "" or _held.has(path) or not ResourceLoader.exists(path):
		return
	if not requested and ResourceLoader.load_threaded_request(path) != OK:
		return
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
		_held[path] = ResourceLoader.load_threaded_get(path)

func _physics_process(delta: float) -> void:
	if map_baking:
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = TICK
	var p := GameSession.player
	if not is_instance_valid(p):
		return
	if release_far and _streaming and not _busy:
		var next := plan(built(), regions.keys(), under_id(), p.global_position, _view(), ahead(p))
		if next[1] != &"":
			release(next[1])
		elif next[0] != &"" and World.stream:
			_stream_in(next[0])
	# La vegetación de regiones fuera del plano lejano conserva sus lotes y deja de actualizarse.
	var view := _view()
	for region: Region in regions.values():
		var offset := (p.global_position - region.global_position).abs()
		var gap := maxf(offset.x, offset.z) - region.half
		var foliage := region.get_node_or_null(^"Vegetation") as Node3D
		if not foliage:
			continue
		if gap > view + 105 and foliage.visible and not foliage.has_meta(&"suspendida"):
			foliage.set_meta(&"suspendida", foliage.process_mode)
			foliage.hide()
			foliage.process_mode = Node.PROCESS_MODE_DISABLED
		elif gap < view + 75 and foliage.has_meta(&"suspendida"):
			foliage.process_mode = int(foliage.get_meta(&"suspendida")) as Node.ProcessMode
			foliage.remove_meta(&"suspendida")
			foliage.show()
	_stand(p.global_position)

## La zona a mano que se está pisando: esa no se suelta nunca.
static func under_id() -> StringName:
	var root := World.current.level_root as Region if is_instance_valid(World.current) else null
	return &"" if root == null or root is Sector else root.region_id

## Viaje al instante: no hay frontera por la que dudar, la zona cambia ya.
func arrive(pos: Vector3) -> void:
	_stay = SETTLE
	_stand(pos)

## Cambia el pedazo de mapa que se pisa y, si se quedó en otra zona, la anuncia.
func _stand(pos: Vector3) -> void:
	var root := under(pos)
	var old := World.current.level_root as Region
	if root != null and root != old:
		var off := (pos - old.global_position).abs()
		if maxf(off.x, off.z) > old.half + MARGIN:
			World.current.level_root = root
	var here := at(pos)
	_stay = _stay + TICK if here != GameSession.world.region else 0.0
	if _stay > SETTLE:
		_stay = 0.0
		World.current.enter_region(here)

func _stream_in(id: StringName) -> void:
	_busy = true
	await _bring(Database.get_def(&"region", id) as RegionDefinition)
	if is_inside_tree():
		_busy = false

## Cuánto falta para el borde del mapa en la dirección más cercana, y hacia dónde queda el centro.
func edge(pos: Vector3) -> Dictionary:
	var lo := Vector2(MundoData.X0, MundoData.Z0) + Vector2.ONE * (Mundo.BORDE + EDGE)
	var hi := lo + Vector2.ONE * (MundoData.LADO - 2.0 * (Mundo.BORDE + EDGE))
	var aloft := at_mano(pos) == &"abismo" # flota sola: su borde es el de la isla
	if aloft:
		var o := origin_of(&"abismo")
		lo = Vector2(o.x, o.z) - Vector2.ONE * (Region.half_of(&"abismo") - EDGE)
		hi = Vector2(o.x, o.z) * 2.0 - lo
	var best := {"left": INF, "back": Vector3.ZERO}
	for side: Array in [[pos.x - lo.x, Vector3.RIGHT], [hi.x - pos.x, Vector3.LEFT], [pos.z - lo.y, Vector3.BACK], [hi.y - pos.z, Vector3.FORWARD]]:
		if side[0] < best.left:
			best = {"left": side[0], "back": side[1]}
	return best
