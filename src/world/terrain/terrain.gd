@tool
class_name Terrain
extends Node3D
## Chunked heightfield: 4 LODs by visibility range, HeightMapShape3D and a coarse occluder.

const CHUNK := 32
const RANGES: Array[float] = [0.0, 70.0, 140.0, 260.0, 0.0]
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
	var half := (data.size - 1) * 0.5
	for i in data.meshes.size():
		var c := i / 4
		var lod := i % 4
		var mi := MeshInstance3D.new()
		mi.mesh = data.meshes[i]
		mi.material_override = mat
		mi.position = Vector3((c % n) * CHUNK - half + CHUNK * 0.5, 0, (c / n) * CHUNK - half + CHUNK * 0.5)
		mi.visibility_range_begin = RANGES[lod]
		mi.visibility_range_end = RANGES[lod + 1]
		if lod > 1:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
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
