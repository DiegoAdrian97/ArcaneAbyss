@tool
class_name Terrain
extends Node3D
## Chunked heightfield: 2 LODs per 32 m chunk; farther away, 64 m and 128 m blocks take over in one draw each
## (`visibility_parent`: either the block or its parts, never a gap). HeightMapShape3D and a coarse occluder.

const CHUNK := 32
const NEAR := 70.0 ## end of LOD 0
## [chunks per side, metres per vertex, distance from which the block replaces its parts]
const BLOCKS: Array = [[4, 8, 290.0], [2, 4, 160.0]]
const SURFACES: Array[StringName] = [&"tierra", &"piedra", &"madera", &"nieve", &"agua"]

@export var data: TerrainData


var _built := false


func _ready() -> void:
	build()


## Sin tocar el árbol: Continent lo llama desde un hilo.
func build() -> void:
	if data == null or _built:
		return
	_built = true
	var home := (get_parent() as Node3D).position if get_parent() is Region else Vector3.ZERO
	var mat := MaterialLibrary.terrain_material(data.control_a, data.control_b, data.layers,
		Vector2(home.x, home.z) - Vector2.ONE * ((data.size - 1) * 0.5 + 0.5), Vector2.ONE * data.size)
	var n := (data.size - 1) / CHUNK
	if not data.meshes.is_empty():
		for level: Array in BLOCKS: # de mayor a menor: cada nodo cuelga del bloque que lo contiene
			for z in range(0, n, level[0]):
				for x in range(0, n, level[0]):
					_piece(TerrainBaker.block(data, x * CHUNK, z * CHUNK, level[0] * CHUNK, level[1]), mat, x, z, level[0], level[2], 0.0)
	for i in data.meshes.size():
		if i % 4 < 2:
			_piece(data.meshes[i], mat, (i / 4) % n, i / 4 / n, 1, NEAR if i % 4 == 1 else 0.0, NEAR if i % 4 == 0 else 0.0)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := HeightMapShape3D.new()
	shape.map_width = data.size
	shape.map_depth = data.size
	shape.map_data = data.heights
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	add_child(body)
	add_child(_occluder())


func _piece(mesh: Mesh, mat: Material, x: int, z: int, side: int, begin: float, end: float) -> void:
	var half := (data.size - 1) * 0.5
	var mi := MeshInstance3D.new()
	mi.name = "T%d_%d_%d%s" % [side, x, z, "b" if side == 1 and begin > 0.0 else ""]
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = Vector3((x + side * 0.5) * CHUNK - half, 0, (z + side * 0.5) * CHUNK - half)
	mi.visibility_range_begin = begin
	mi.visibility_range_end = end
	if side > 1:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var up := side * 2
	if up <= int(BLOCKS[0][0]):
		mi.visibility_parent = NodePath("../T%d_%d_%d" % [up, x / up * up, z / up * up])
	add_child(mi)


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
