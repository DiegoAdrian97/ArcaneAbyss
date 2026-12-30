class_name TerrainBaker
extends RefCounted
## Turns the raw output of tools/mundo/terreno.py into TerrainData (meshes included).

const CHUNK := 32
const SKIRT := 2.5


static func bake(src: String, layers: PackedInt32Array) -> TerrainData:
	var d := TerrainData.new()
	d.heights = FileAccess.get_file_as_bytes(src + "altura.bin").to_float32_array()
	d.size = roundi(sqrt(d.heights.size()))
	d.shade = FileAccess.get_file_as_bytes(src + "ao.bin")
	d.grass = FileAccess.get_file_as_bytes(src + "pasto.bin")
	d.surface = FileAccess.get_file_as_bytes(src + "superficie.bin")
	d.tint = FileAccess.get_file_as_bytes(src + "tinte.bin")
	d.layers = layers
	for key in ["a", "b"]:
		var img := Image.create_from_data(d.size, d.size, false, Image.FORMAT_RGBA8,
			FileAccess.get_file_as_bytes(src + "control_%s.bin" % key))
		d.set("control_" + key, ImageTexture.create_from_image(img))
	var n := (d.size - 1) / CHUNK
	for cz in n:
		for cx in n:
			for lod in 2: # lo lejano son los bloques de Terrain, que se arman al cargar
				d.meshes.append(block(d, cx * CHUNK, cz * CHUNK, CHUNK, 1 << lod))
	return d


static func _normal(d: TerrainData, x: int, z: int) -> Vector3:
	var h := d.heights
	var i := z * d.size + x
	return Vector3(h[i - 1 if x > 0 else i] - h[i + 1 if x < d.size - 1 else i], 2.0,
		h[i - d.size if z > 0 else i] - h[i + d.size if z < d.size - 1 else i]).normalized()


## `span` metres of ground from sample (ox, oz), one vertex every `step`. What falls off the map folds onto its edge.
static func block(d: TerrainData, ox: int, oz: int, span: int, step: int) -> ArrayMesh:
	var side := span / step + 1
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for z in side:
		for x in side:
			var gx := mini(ox + x * step, d.size - 1)
			var gz := mini(oz + z * step, d.size - 1)
			var i := gz * d.size + gx
			verts.append(Vector3(gx - ox - span * 0.5, d.heights[i], gz - oz - span * 0.5))
			norms.append(_normal(d, gx, gz))
			var s := d.shade[i] / 255.0
			colors.append(Color(s, s, s, 1.0))
	for z in side - 1:
		for x in side - 1:
			var a := z * side + x
			indices.append_array(PackedInt32Array([a, a + 1, a + side, a + 1, a + side + 1, a + side]))
	# Skirts hide the cracks between neighbouring LODs.
	for edge in 4:
		var start := verts.size()
		for k in side:
			var a: int = [k, (side - 1) * side + k, k * side, k * side + side - 1][edge]
			verts.append(verts[a] - Vector3(0, SKIRT, 0))
			norms.append(norms[a])
			colors.append(colors[a])
			if k > 0:
				var prev: int = [k - 1, (side - 1) * side + k - 1, (k - 1) * side, (k - 1) * side + side - 1][edge]
				var p := start + k - 1
				var q := start + k
				if edge == 0 or edge == 3:
					indices.append_array(PackedInt32Array([prev, p, a, a, p, q]))
				else:
					indices.append_array(PackedInt32Array([prev, a, p, a, q, p]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return mesh
