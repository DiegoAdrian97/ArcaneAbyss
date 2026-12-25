class_name Continent
extends Node3D
## La superficie es un solo mapa: cada región va en su lugar (`RegionDefinition.origin`). La que pisás llega con la
## pantalla de carga; las demás se arman detrás, de a pedazos, sin frenar el juego. Lo que falta del continente se ve a lo lejos.
## shortcut: las dos regiones quedan cargadas siempre; cuando haya más de tres, soltar las que quedaron lejos.

signal region_ready(id: StringName)

const FAR_LAND := "res://assets/regions/continente/lejos.scn"
const TICK := 0.2
const BUDGET := 3.0 ## ms por cuadro para sumar pedazos de la vecina
const SIDES := {&"N": Vector3(0, 0, -1), &"S": Vector3(0, 0, 1), &"O": Vector3(-1, 0, 0), &"E": Vector3(1, 0, 0)}
const MARGIN := 4.0 ## metros adentro de la otra región para que cuente como haber cruzado
const EDGE := 7.0 ## Hasta dónde se puede volar antes del borde de tierra.

const LOOT := "res://assets/models/env/botin/"

var regions: Dictionary[StringName, Region] = {}
var _held: Dictionary[String, Resource] = {}
var _tick := 0.0
## Arma la región que viene. Hilo propio: en los del motor, esperando al dibujo, dejaba sin lugar al pasto y se trababa todo.
var _worker: Thread
var _coming: Array[Region] = []
static var _orphans: Dictionary[Thread, Array] = {} ## hilo -> regiones que nadie espera
var _loose: Array[Array] = [] ## [nodo, padre] que todavía no entraron
var _walls: Dictionary[String, StaticBody3D] = {}

static func origin_of(id: StringName) -> Vector3:
	var def := Database.get_def(&"region", id) as RegionDefinition
	return def.origin if def else Vector3.ZERO

## Las que existen en esta versión, con su lugar en el mapa.
static func built() -> Array[RegionDefinition]:
	var out: Array[RegionDefinition] = []
	for def: RegionDefinition in Database.all(&"region"):
		if def.scene_path != "" and ResourceLoader.exists(def.scene_path):
			out.append(def)
	return out

## Región que contiene ese punto ("" = tierra de nadie).
static func at(pos: Vector3) -> StringName:
	for def in built():
		if absf(pos.x - def.origin.x) <= Region.HALF and absf(pos.z - def.origin.z) <= Region.HALF:
			return def.id
	return &""

func add(region: Region) -> void:
	regions[region.region_id] = region
	_fence()
	QuestPlaces.forget()
	region_ready.emit(region.region_id)

func _ready() -> void:
	if ResourceLoader.exists(FAR_LAND):
		add_child((load(FAR_LAND) as PackedScene).instantiate())

## Si se entra a una mazmorra con la vecina a medio armar, lo que quedó suelto se borra acá.
func _exit_tree() -> void:
	if _worker:
		_discard(_worker, _coming)
		_coming = []
	for left in _loose:
		(left[0] as Node).free()
	_loose.clear()
	for r in _coming:
		r.free()
	_coming.clear()

## Sin esperar: el hilo necesita al cuadro principal para crear mallas, y esperarlo acá los traba a los dos.
static func _discard(worker: Thread, box: Array[Region]) -> void:
	_orphans[worker] = box
	while _orphans.has(worker) and worker.is_alive():
		await (Engine.get_main_loop() as SceneTree).process_frame
	_bury(worker)

static func _bury(worker: Thread) -> void:
	if _orphans.has(worker):
		worker.wait_to_finish()
		for r: Region in _orphans[worker]:
			r.free()
		_orphans.erase(worker)

## Al cerrar el juego ya no hay cuadros: se atiende al dibujo a mano para que el hilo pueda terminar.
static func finish() -> void:
	for worker: Thread in _orphans.keys():
		while worker.is_alive():
			RenderingServer.force_sync()
			OS.delay_msec(1)
		_bury(worker)

func height_at(x: float, z: float) -> float:
	for r: Region in regions.values():
		if r.contains(x, z):
			return r.height_at(x, z)
	return -INF

## Trae las regiones que faltan, una por vez.
func bring_neighbours() -> void:
	for def in built():
		if not regions.has(def.id):
			await _bring(def)
			if not is_inside_tree():
				return

func _bring(def: RegionDefinition) -> void:
	await _load(def.scene_path)
	var scene := _held.get(def.scene_path) as PackedScene
	if scene == null or not is_inside_tree():
		return
	# Lo que comparten las regiones se carga acá: los hilos no pueden pelearse por esas cachés.
	for species: String in Vegetation.SPECIES:
		Vegetation.model(species)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	var box := _coming
	_worker = Thread.new()
	_worker.start(func() -> void:
		var r := scene.instantiate() as Region
		r.position = def.origin
		r.prepare()
		box.append(r))
	while _worker.is_alive():
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_worker.wait_to_finish()
	_worker = null
	var region := _coming[0]
	# La atmósfera es una sola y ya está puesta.
	for a: Node in region.find_children("*", "Atmosphere", true, false):
		a.free()
	# La gente entra de a una y al final: cada persona trae su modelo.
	var people: Array[Node] = []
	var homes: Dictionary[Node, Node] = {}
	var paths: Array[String] = []
	for n: Node in region.find_children("*", "Npc", true, false):
		people.append(n)
		homes[n] = n.get_parent()
		paths.append(Npc.model_path((n as Npc).npc_id))
	for file in ResourceLoader.list_directory(LOOT):
		if file.ends_with(".glb"):
			paths.append(LOOT + file)
	for path in paths:
		await _load(path)
		if not is_inside_tree():
			return
	for n in people:
		homes[n].remove_child(n)
	var parts := _loose # en orden: los barrios, casa por casa
	for p in region.get_children():
		region.remove_child(p)
		parts.append([p, region])
		if p.get_script() == null:
			for piece in p.get_children():
				p.remove_child(piece)
				parts.append([piece, p])
	for n in people:
		parts.append([n, homes[n]])
	region.piecemeal = true
	add_child(region)
	_coming.clear()
	parts.reverse()
	while not parts.is_empty():
		var start := Time.get_ticks_usec()
		while not parts.is_empty() and Time.get_ticks_usec() - start < BUDGET * 1000.0:
			var next: Array = parts.pop_back()
			var node: Node = next[0]
			node.owner = null
			(next[1] as Node).add_child(node)
			MaterialLibrary.apply(node)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	region.settle()
	add(region)

## Del disco a la memoria sin frenar el cuadro; queda guardado mientras viva el continente.
func _load(path: String) -> void:
	if path == "" or _held.has(path) or not ResourceLoader.exists(path):
		return
	ResourceLoader.load_threaded_request(path)
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_held[path] = ResourceLoader.load_threaded_get(path)

func _physics_process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = TICK
	var p := GameSession.player
	if not is_instance_valid(p):
		return
	var here := at(p.global_position)
	var off := (p.global_position - origin_of(GameSession.world.region)).abs()
	if here != &"" and here != GameSession.world.region and regions.has(here) and maxf(off.x, off.z) > Region.HALF + MARGIN:
		World.current.enter_region(here)

## Pared invisible en cada costado que no da a otra región ya cargada.
func _fence() -> void:
	for id: StringName in regions:
		for side: StringName in SIDES:
			var key := "%s/%s" % [id, side]
			var beyond := at(origin_of(id) + SIDES[side] * (Region.HALF + 10.0))
			var open := regions.has(beyond)
			if open and _walls.has(key):
				_walls[key].queue_free()
				_walls.erase(key)
			elif not open and not _walls.has(key):
				var body := StaticBody3D.new()
				body.collision_layer = 1
				body.collision_mask = 0
				var cs := CollisionShape3D.new()
				var shape := BoxShape3D.new()
				var along: bool = SIDES[side].x == 0.0
				shape.size = Vector3(Region.HALF * 2.0 if along else 4.0, 700.0, 4.0 if along else Region.HALF * 2.0)
				cs.shape = shape
				body.add_child(cs)
				body.position = origin_of(id) + SIDES[side] * (Region.HALF - 3.0) + Vector3.UP * 100.0
				add_child(body)
				_walls[key] = body

## Cuánto falta para el borde del mapa en la dirección más cercana, y hacia dónde queda el centro.
func edge(pos: Vector3) -> Dictionary:
	var best := {"left": -INF, "back": Vector3.ZERO}
	for id: StringName in regions:
		var o := origin_of(id)
		var left := INF
		var back := Vector3.ZERO
		for side: StringName in SIDES:
			if regions.has(at(o + SIDES[side] * (Region.HALF + 10.0))):
				continue
			var d := Region.HALF - EDGE - (pos - o).dot(SIDES[side])
			if d < left:
				left = d
				back = -SIDES[side]
		var inside := absf(pos.x - o.x) <= Region.HALF and absf(pos.z - o.z) <= Region.HALF
		if inside:
			return {"left": left, "back": back}
		if left > best.left:
			best = {"left": left, "back": back}
	return best
