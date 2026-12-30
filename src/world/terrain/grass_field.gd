class_name GrassField
extends Node3D
## Grass in 8 m cells around the camera: buffers built on a worker thread, MultiMeshes pooled.
## The grass shader shrinks clumps at g_pasto_dist, so cells are loaded a bit beyond it and never pop.

const CELL := 8.0
const PER_M2 := 4.2
const MESH := "res://assets/models/nat/pasto_a.glb"

@export var terrain_path: NodePath = ^"../Terrain"

var _data: TerrainData
static var _mesh: Mesh
var _cells: Dictionary = {} ## Vector2i -> MultiMeshInstance3D
var _pool: Array[MultiMeshInstance3D] = []
var _queue: Array[Vector2i] = []
var _wanted := {}
var _task := -1
var _generation := 0
var _job_generation := 0
var _results: Array[PackedFloat32Array] = []
var _spans: Array[Vector2] = []
var _pending: Array[Vector2i] = []
var _center := Vector2i(99999, 99999)
var _dist := 45.0
var _density := 0.85


func _ready() -> void:
	var terrain := get_node_or_null(terrain_path) as Terrain
	if terrain == null or not ResourceLoader.exists(MESH):
		set_process(false)
		return
	_data = terrain.data
	if _mesh == null:
		var model := (load(MESH) as PackedScene).instantiate()
		var found := model.find_children("*_lod0", "MeshInstance3D", true, false)
		if not found.is_empty():
			_mesh = (found[0] as MeshInstance3D).mesh.duplicate()
			var mat := MaterialLibrary.get_material(&"pasto")
			for i in _mesh.get_surface_count():
				_mesh.surface_set_material(i, mat)
		model.free()
	if _mesh == null:
		set_process(false)
		return
	var quality := get_node_or_null(^"/root/GfxQuality")
	if quality != null:
		quality.connect(&"changed", _apply_quality)
		_apply_quality()


func _apply_quality() -> void:
	var quality := get_node(^"/root/GfxQuality")
	var dist := float(quality.call(&"get_value", "pasto_dist"))
	var density := float(quality.call(&"get_value", "pasto_densidad"))
	if dist == _dist and density == _density and _center.x != 99999:
		return
	_generation += 1
	_dist = dist
	_density = density
	for key: Vector2i in _cells.keys():
		_release(key)
	_center = Vector2i(99999, 99999)


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var eye := to_local(cam.global_position)
	var at := Vector2(eye.x, eye.z)
	var half := (_data.size - 1) * 0.5 + _dist + CELL
	if absf(at.x) > half or absf(at.y) > half: # el jugador anda por otra región
		return
	# El shader ya ha ocultado las briznas a esta distancia. Conservar los lotes para el descenso.
	var above := eye.y - _data.height_at(eye.x,eye.z)
	if above > _dist + 18.0:
		if visible:
			visible = false
		return
	visible = true
	var here := Vector2i((at / CELL).floor())
	var first := _center.x == 99999
	if here != _center:
		_center = here
		_refresh(at)
	if first:
		# Solo el entorno inmediato requiere trabajo síncrono; el resto entra en lotes.
		while not _queue.is_empty() and float(_wanted[_queue[0]]) <= CELL*2.0:
			var nearby: Vector2i = _queue.pop_front()
			var blades := _build(nearby)
			_apply(nearby, blades, _span(blades))
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		if _job_generation == _generation:
			for i in _pending.size():
				if _wanted.has(_pending[i]):
					_apply(_pending[i], _results[i], _spans[i])
		_pending.clear()
		_results.clear()
		_spans.clear()
	if _task < 0 and not _queue.is_empty():
		for i in mini(6,_queue.size()):
			_pending.append(_queue.pop_front())
		var density := _density
		_job_generation = _generation
		var batch := _pending.duplicate()
		_task = WorkerThreadPool.add_task(func() -> void:
			for cell in batch:
				var blades := _build(cell, density)
				_results.append(blades)
				_spans.append(_span(blades)))


func _refresh(at: Vector2) -> void:
	var reach := _dist + CELL
	var r := int(ceil(reach / CELL))
	var wanted: Dictionary = {}
	_wanted = wanted
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var cell := _center + Vector2i(dx, dz)
			var d := ((Vector2(cell) + Vector2(0.5, 0.5)) * CELL).distance_to(at)
			if d <= reach:
				wanted[cell] = d
	for key: Vector2i in _cells.keys():
		if not wanted.has(key):
			_release(key)
	_queue.clear()
	for key: Vector2i in wanted:
		if not _cells.has(key) and not (_task >= 0 and _generation == _job_generation and _pending.has(key)):
			_queue.append(key)
	_queue.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return wanted[a] < wanted[b])


## Thread safe: reads only the baked arrays.
func _build(cell: Vector2i, density: float = -1.0) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(cell)
	var out := PackedFloat32Array()
	var limit := (_data.size - 1) * 0.5 - 2.0
	for i in int(CELL * CELL * PER_M2 * (density if density >= 0.0 else _density)):
		var x := (cell.x + rng.randf()) * CELL
		var z := (cell.y + rng.randf()) * CELL
		var roll := rng.randf()
		var yaw := rng.randf() * TAU
		var scale := rng.randf_range(0.7, 1.35)
		if absf(x) > limit or absf(z) > limit:
			continue
		var at := _data.index_at(x, z)
		var weight := _data.grass[at] / 255.0
		if roll > weight:
			continue
		var s := scale * (0.55 + weight * 0.6)
		var c := cos(yaw) * s
		var n := sin(yaw) * s
		out.append_array(PackedFloat32Array([c, 0, n, x, 0, s, 0, _data.height_at(x, z) - 0.03, -n, 0, c, z,
			_data.tint[at * 3] / 255.0, _data.tint[at * 3 + 1] / 255.0, _data.tint[at * 3 + 2] / 255.0, 1.0]))
	return out


## Alturas mínima y máxima de los pies: en una ladera la celda sube mucho más que en el llano.
static func _span(buffer: PackedFloat32Array) -> Vector2:
	var out := Vector2(INF, -INF)
	for i in range(7, buffer.size(), 16):
		out.x = minf(out.x, buffer[i])
		out.y = maxf(out.y, buffer[i])
	return out


func _apply(cell: Vector2i, buffer: PackedFloat32Array, span: Vector2) -> void:
	if _cells.has(cell):
		return
	if buffer.is_empty():
		_cells[cell] = null
		return
	var mmi: MultiMeshInstance3D
	if _pool.is_empty():
		mmi = MultiMeshInstance3D.new()
		mmi.layers = ReflejoPlano.SIN_REFLEJO
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _mesh
		mmi.multimesh = mm
		add_child(mmi)
	else:
		mmi = _pool.pop_back()
	var count := buffer.size() / 16
	mmi.multimesh.instance_count = count
	if count > 0:
		mmi.multimesh.buffer = buffer
		mmi.custom_aabb = AABB(Vector3(cell.x * CELL, span.x, cell.y * CELL), Vector3(CELL, span.y - span.x + 1.2, CELL)).grow(0.6)
	mmi.visibility_range_end = _dist + CELL * 1.5
	mmi.visible = count > 0
	_cells[cell] = mmi


func _release(cell: Vector2i) -> void:
	var mmi: MultiMeshInstance3D = _cells[cell]
	if mmi:
		mmi.visible = false
		_pool.append(mmi)
	_cells.erase(cell)
