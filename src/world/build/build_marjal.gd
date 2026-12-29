extends RegionAssembler
## Assembles scenes/regions/marjal.tscn (+ scenes/poi/marjal_*) from tools/mundo/out/marjal. Re-runnable.

const PoiMarjal := preload("res://src/world/build/poi_marjal.gd")
## suelo_bosque pasto_tierra sendero barro ceniza roca adoquin musgo
const LAYERS: Array[int] = [0, 1, 2, 3, 4, 5, 7, 11]
const WATER := 8.0
const BLOCK := 8 ## lado del cuadro de agua, en metros
const CHUNK := 16 ## cuadros por pieza: 128 m, para que la cámara descarte lo que no mira


func build() -> void:
	begin("marjal", LAYERS, 51)
	_quiet_water()
	var places := PoiMarjal.new()
	places.kit = kit
	places.spots = spots
	places.info = info
	var pois: Array[Node3D] = places.lugares()
	var far := PoiConfines.new()
	far.kit = kit
	far.spots = spots
	far.info = info
	far.roads = roads
	pois.append(far.puentes())
	root.add_child(far.fauna([{"at": Vector2(60, 40), "kind": "ciervo", "n": 4, "r": 12.0}, {"at": Vector2(-60, -10), "kind": "ciervo", "n": 3, "r": 12.0},
		{"at": Vector2(-90, 90), "kind": "ciervo", "n": 4, "r": 12.0}, {"at": Vector2(40, -140), "kind": "ciervo", "n": 3, "r": 10.0}] as Array[Dictionary]))
	entry("inicio", 214, 14, 100, 10)
	entry("ciudad", 214, 14, 100, 10)
	finish(pois)


## Una sola lámina quieta a WATER, solo donde el suelo queda abajo, partida en piezas.
func _quiet_water() -> void:
	var group := kit.group(root, "Agua")
	var mat := kit.material("agua_pantano")
	var side := BLOCK * CHUNK
	for cz in range(-256, 256, side):
		for cx in range(-256, 256, side):
			var verts := PackedVector3Array()
			for z in range(cz, cz + side, BLOCK):
				for x in range(cx, cx + side, BLOCK):
					if not _wet(x, z):
						continue
					var a := Vector3(x, WATER, z)
					var b := Vector3(x + BLOCK, WATER, z)
					var c := Vector3(x, WATER, z + BLOCK)
					var d := Vector3(x + BLOCK, WATER, z + BLOCK)
					verts.append_array(PackedVector3Array([a, b, c, b, d, c]))
			if verts.is_empty():
				continue
			var normals := PackedVector3Array()
			normals.resize(verts.size())
			normals.fill(Vector3.UP)
			var arrays: Array = []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = verts
			arrays[Mesh.ARRAY_NORMAL] = normals
			var mesh := ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			mesh.surface_set_material(0, mat)
			var mi := MeshInstance3D.new()
			mi.name = "Agua_%d_%d" % [cx, cz]
			mi.mesh = mesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			group.add_child(mi)


func _wet(x: int, z: int) -> bool:
	for dz in range(0, BLOCK + 1, 2):
		for dx in range(0, BLOCK + 1, 2):
			if kit.y(x + dx, z + dz) < WATER:
				return true
	return false
