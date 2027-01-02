@tool
class_name Terrain
extends Node3D
## Chunked heightfield: 2 LODs per 32 m chunk (the near one only exists around the player: it is built on a worker
## and dropped when left behind); farther away, 64 m and 128 m blocks take over in one draw each
## (`visibility_parent`: either the block or its parts, never a gap). HeightMapShape3D and a coarse occluder.

const CHUNK := 32
const NEAR := 70.0 ## end of LOD 0
## [chunks per side, metres per vertex, distance from which the block replaces its parts]
const BLOCKS: Array = [[4, 8, 290.0], [2, 4, 160.0]]
const SURFACES: Array[StringName] = [&"tierra", &"piedra", &"madera", &"nieve", &"agua"]

@export var data: TerrainData


const FINE_IN := NEAR + 50.0 ## a esta distancia del centro del sector se arma su malla de cerca
const FINE_OUT := FINE_IN + 60.0
const BATCH := 4
const TILE := 128 ## metros por cuadro de piso sólido en las regiones grandes

var _built := false
var _side := 0 ## sectores por lado
var _coarse: Array[MeshInstance3D] = []
var _fine: Dictionary[int, MeshInstance3D] = {} ## sector -> malla de cerca puesta
var _task := -1
var _cooking: Array[int] = []
var _cooked: Array[ArrayMesh] = []
var _mat: Material


func _ready() -> void:
	build()


## Sin tocar el árbol: Continent lo llama desde un hilo.
func build() -> void:
	if data == null or _built:
		return
	_built = true
	var home := (get_parent() as Node3D).position if get_parent() is Region else Vector3.ZERO
	var mat := MaterialLibrary.terrain_material(data.control_a, data.control_b, data.layers,
		Vector2(home.x, home.z) - Vector2.ONE * ((data.size - 1) * 0.5 + 0.5), Vector2.ONE * data.size) if data.control_rect.size == Vector2.ZERO \
		else MaterialLibrary.terrain_material(data.control_a, data.control_b, data.layers, data.control_rect.position, data.control_rect.size, data.cliff)
	if not data.extra_controls.is_empty():
		mat.set_shader_parameter(&"capas_extra", data.extra_layers)
		mat.set_shader_parameter(&"control2", data.extra_controls[0])
		mat.set_shader_parameter(&"control3", data.extra_controls[1])
		mat.set_shader_parameter(&"usar_extra", true)
	if data.cliff_blend != null:
		mat.set_shader_parameter(&"mezclar_roca", true)
		mat.set_shader_parameter(&"pesos_roca", data.cliff_blend)
		mat.set_shader_parameter(&"centro_roca", Vector2(home.x, home.z))
	var n := (data.size - 1) / CHUNK
	if not data.meshes.is_empty():
		for level: Array in BLOCKS: # de mayor a menor: cada nodo cuelga del bloque que lo contiene
			for z in range(0, n, level[0]):
				for x in range(0, n, level[0]):
					if _holed(x, z, level[0], n):
						continue
					_piece(TerrainBaker.block(data, x * CHUNK, z * CHUNK, level[0] * CHUNK, level[1]), mat, x, z, level[0], level[2])
	_side = n
	_mat = mat
	for i in data.meshes.size():
		_coarse.append(null if data.meshes[i] == null else _piece(data.meshes[i], mat, i % n, i / n, 1, 0.0))
	var tile := data.size - 1 if data.size <= 2 * TILE + 1 else TILE
	for z in range(0, data.size - 1, tile):
		for x in range(0, data.size - 1, tile):
			add_child(_solid(x, z, mini(tile + 1, data.size - x), mini(tile + 1, data.size - z)))
	if data.solid.is_empty():
		add_child(_occluder())


## Piso sólido, de a cuadros: entero, el de la ciudad (1089 × 1089) frenaba el juego 100 ms al entrar.
func _solid(x: int, z: int, wide: int, deep: int) -> StaticBody3D:
	var from := data.heights if data.solid.is_empty() else data.solid
	var body := StaticBody3D.new()
	body.name = "Piso_%d_%d" % [x, z]
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := HeightMapShape3D.new()
	shape.map_width = wide
	shape.map_depth = deep
	if wide == data.size and deep == data.size:
		shape.map_data = from
	else:
		var part := PackedFloat32Array()
		for row in deep:
			var at := (z + row) * data.size + x
			part.append_array(from.slice(at, at + wide))
		shape.map_data = part
		body.position = Vector3(x + wide / 2, 0, z + deep / 2) - Vector3(data.size / 2, 0, data.size / 2)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	return body


## ¿Ese bloque pisa una zona hecha a mano? Entonces no va, y sus trozos se dibujan sueltos.
func _holed(x: int, z: int, side: int, n: int) -> bool:
	# En bordes parciales quedan activas las piezas menores.
	if x + side > n or z + side > n:
		return true
	if data.holes.is_empty():
		return false
	for dz in side:
		for dx in side:
			if data.holes[(z + dz) * n + x + dx]:
				return true
	return false


func _piece(mesh: Mesh, mat: Material, x: int, z: int, side: int, begin: float, fine := false) -> MeshInstance3D:
	var half := (data.size - 1) * 0.5
	var mi := MeshInstance3D.new()
	mi.name = "T%d_%d_%d%s" % [side, x, z, "b" if fine else ""]
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = Vector3((x + side * 0.5) * CHUNK - half, 0, (z + side * 0.5) * CHUNK - half)
	mi.visibility_range_begin = begin
	if side > 1:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var up := side * 2
	if fine:
		# Usar una sola decisión de distancia para las dos mallas de 32 m.
		mi.visibility_parent = NodePath("../T1_%d_%d" % [x, z])
	elif up <= int(BLOCKS[0][0]) and not _holed(x / up * up, z / up * up, up, (data.size - 1) / CHUNK):
		mi.visibility_parent = NodePath("../T%d_%d_%d" % [up, x / up * up, z / up * up])
	add_child(mi)
	return mi


## Centro del sector, relativo a la región.
func _centre(i: int) -> Vector2:
	return (Vector2(i % _side, i / _side) + Vector2.ONE * 0.5) * CHUNK - Vector2.ONE * (data.size - 1) * 0.5


## Mallas de cerca: las que entran, de la más cercana a la más lejana; las que quedaron atrás se sueltan.
func _process(_delta: float) -> void:
	if _coarse.is_empty() or Engine.is_editor_hint():
		return
	if _task >= 0:
		if WorkerThreadPool.is_task_completed(_task):
			_serve()
		return
	var p := GameSession.player as Node3D
	if not is_instance_valid(p) or not p.is_inside_tree():
		return
	refine(p.global_position, Continent.ahead(p))


## `next`: dónde va a estar en unos segundos; volando se arma por adelantado.
func refine(at: Vector3, next: Vector3) -> void:
	var home := Vector2(global_position.x, global_position.z)
	var here := Vector2(at.x, at.z) - home
	var there := Vector2(next.x, next.z) - home
	for i: int in _fine.keys():
		var c := _centre(i)
		if minf(c.distance_to(here), c.distance_to(there)) > FINE_OUT:
			_fine[i].queue_free()
			_fine.erase(i)
			_coarse[i].visibility_range_begin = 0.0
	var reach := maxf(here.length_squared(), 1.0) # solo para saltear regiones enteras
	if reach > pow(data.size * 0.75 + FINE_IN, 2.0) and there.length_squared() > pow(data.size * 0.75 + FINE_IN, 2.0):
		return
	var want: Array = []
	var way := Geometry2D.get_closest_point_to_segment
	var half := (data.size - 1) * 0.5
	var box := Rect2(here, Vector2.ZERO).expand(there).grow(FINE_IN)
	var from := Vector2i(((box.position + Vector2.ONE * half) / CHUNK).floor()).clampi(0, _side - 1)
	var to := Vector2i(((box.end + Vector2.ONE * half) / CHUNK).floor()).clampi(0, _side - 1)
	for z in range(from.y, to.y + 1):
		for x in range(from.x, to.x + 1):
			var i := z * _side + x
			if _fine.has(i) or _coarse[i] == null:
				continue
			var d := _centre(i).distance_to(way.call(_centre(i), here, there))
			if d < FINE_IN:
				want.append([d + _centre(i).distance_to(here) * 0.5, i])
	if want.is_empty():
		return
	want.sort()
	_cooking.assign(want.slice(0, BATCH).map(func(e: Array) -> int: return e[1]))
	_cooked.clear()
	_task = WorkerThreadPool.add_task(_cook, false, "terreno cercano")


func _cook() -> void:
	for i in _cooking:
		_cooked.append(TerrainBaker.block(data, i % _side * CHUNK, i / _side * CHUNK, CHUNK, 1))


func _serve() -> void:
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	for k in _cooking.size():
		var i := _cooking[k]
		_fine[i] = _piece(_cooked[k], _mat, i % _side, i / _side, 1, 0.0, true)
		_coarse[i].visibility_range_begin = NEAR
	_cooked.clear()


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


## 8 m grid lowered to the minimum of its neighbourhood: hills and cliffs hide what is behind them.
func _occluder() -> OccluderInstance3D:
	const STEP := 8
	var n := (data.size - 1) / STEP + 1
	var half := (data.size - 1) * 0.5
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	for z in n:
		for x in n:
			var low := INF
			for dz in range(-8, 9, 4):
				for dx in range(-8, 9, 4):
					low = minf(low, data.height_at(x * STEP - half + dx, z * STEP - half + dz))
			verts.append(Vector3(x * STEP - half, low - 0.5, z * STEP - half))
			if x < n - 1 and z < n - 1:
				var a := z * n + x
				indices.append_array(PackedInt32Array([a, a + 1, a + n, a + 1, a + n + 1, a + n]))
	var occ := ArrayOccluder3D.new()
	occ.set_arrays(verts, indices)
	var inst := OccluderInstance3D.new()
	inst.occluder = occ
	return inst


func height_at(x: float, z: float) -> float:
	return data.height_at(x, z)


func normal_at(x: float, z: float) -> Vector3:
	return data.normal_at(x, z)


## Footstep surface: tierra, piedra, madera, nieve, agua.
func surface_at(x: float, z: float) -> StringName:
	return SURFACES[data.surface[data.index_at(x, z)]]
