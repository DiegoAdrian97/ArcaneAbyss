extends RefCounted
## Draw call batching de lo chico: tablones, postes, herrajes y telas DISTINTOS de una celda, en una sola malla con
## una superficie por material (o una sola para todos los del atlas). Batcher solo junta piezas iguales.
## La malla viene hecha de tools/mundo/fundir.gd: leer vértices de la placa en plena partida traba el cuadro.

const DIR := "res://assets/regions/fusion/%s_%s.res"
const Atlas := preload("res://src/world/lod/atlas.gd")
const Batcher := preload("res://src/world/build/batcher.gd")
const MAX_SIZE := 3.0 ## más grande lo maneja Hlod
const MAX_VERTS := 1200 ## copias × vértices: lo pesado y repetido rinde más como lote
const ENTORNO := "/entorno.gdshader"

static var _tinted: Dictionary = {} ## propiedades -> material que toma el color del vértice


static func path(region: StringName, poi: Node) -> String:
	return DIR % [region, poi.name]


## Llamar antes de Batcher. Devuelve cuántas piezas dejaron de dibujarse sueltas.
## Si la escena cambió y no se volvió a fundir, esa celda queda como estaba.
static func put(region: StringName, poi: Node3D) -> int:
	var file := path(region, poi)
	if poi.has_meta(&"fundido") or not ResourceLoader.exists(file):
		return 0
	poi.set_meta(&"fundido", true)
	var moved := 0
	for cell: Dictionary in (load(file) as FusionData).celdas:
		moved += _put_cell(poi, cell)
	return moved


static func _put_cell(poi: Node3D, cell: Dictionary) -> int:
	var pieces: Array[MeshInstance3D] = []
	for i: int in cell.piezas.size():
		var mi := poi.get_node_or_null(cell.piezas[i]) as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible or vertices(mi.mesh) != cell.vertices[i] or not pose(poi, mi).is_equal_approx(cell.poses[i]):
			return 0
		pieces.append(mi)
	var first := pieces[0]
	var mesh := cell.malla as ArrayMesh
	var one := MeshInstance3D.new()
	one.name = "Fundido"
	one.mesh = mesh
	one.position = cell.en
	for s: int in cell.materiales.size():
		var from: Array = cell.materiales[s]
		var m := Atlas.material() as Material if from[0] == "atlas" else material_of(pieces[from[1]], from[2])
		if m == null:
			one.free()
			return 0
		one.set_surface_override_material(s, tinted(m) if from[0] == "color" else m)
	one.cast_shadow = first.cast_shadow
	one.gi_mode = first.gi_mode
	one.layers = first.layers
	one.lod_bias = first.lod_bias
	one.extra_cull_margin = first.extra_cull_margin
	one.ignore_occlusion_culling = first.ignore_occlusion_culling
	one.visibility_range_fade_mode = first.visibility_range_fade_mode
	# La distancia se mide al centro de la malla: nada desaparece antes que suelto.
	if first.visibility_range_end > 0.0:
		one.visibility_range_end = first.visibility_range_end + float(cell.alcance)
		one.visibility_range_end_margin = first.visibility_range_end_margin
	poi.add_child(one, true)
	for mi in pieces: # el nodo queda: alguien puede buscarlo por nombre, y su colisión cuelga de él
		mi.mesh = null
	return pieces.size()


static func vertices(mesh: Mesh) -> int:
	var am := mesh as ArrayMesh
	if am == null:
		return -1
	var n := 0
	for i in am.get_surface_count():
		n += am.surface_get_array_len(i)
	return n


static func pose(poi: Node3D, node: Node3D) -> Transform3D:
	var xf := node.transform
	var up := node.get_parent()
	while up != poi:
		if up is Node3D:
			xf = (up as Node3D).transform * xf
		up = up.get_parent()
	return xf


static func material_of(mi: MeshInstance3D, i: int) -> Material:
	return mi.material_override if mi.material_override else mi.get_active_material(i)


## El mismo material con el color en el vértice: las telas de todos los colores son un dibujo.
static func tinted(m: Material) -> Material:
	var key := tint_key(m as StandardMaterial3D)
	if not _tinted.has(key):
		var own := m.duplicate() as StandardMaterial3D
		own.albedo_color = Color.WHITE
		own.vertex_color_use_as_albedo = true
		own.vertex_color_is_srgb = true
		own.resource_name = ""
		_tinted[key] = own
	return _tinted[key]


## Todo lo que distingue a un material opaco, menos su color.
static func tint_key(m: StandardMaterial3D) -> Array:
	return [m.albedo_texture, m.cull_mode, m.roughness, m.roughness_texture, m.metallic, m.metallic_texture, m.metallic_specular,
		m.normal_enabled, m.normal_scale, m.normal_texture, m.ao_enabled, m.ao_texture, m.uv1_triplanar, m.uv1_scale, m.uv1_offset, m.shading_mode]


# --- Lo que sigue solo lo usa la herramienta ---

## ["atlas", capa] | ["color", clave] | ["", material]; vacío si no se puede fundir.
static func bucket(mi: MeshInstance3D, i: int) -> Array:
	var m := material_of(mi, i)
	if m is ShaderMaterial and (m as ShaderMaterial).shader.resource_path.ends_with(ENTORNO):
		var sm := m as ShaderMaterial
		if sm.get_shader_parameter(&"pizarra") != null: # mira la altura propia de la pieza
			return []
		if sm.get_shader_parameter(&"emision_energia") == null and sm.get_shader_parameter(&"tinte") == null and Atlas.LAYERS.has(m.resource_name):
			return ["atlas", Atlas.LAYERS.find(m.resource_name)]
		return ["", m]
	var std := m as StandardMaterial3D
	if std != null and std.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not std.emission_enabled and not std.vertex_color_use_as_albedo \
			and std.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED and not std.grow and std.next_pass == null \
			and (not std.uv1_triplanar or std.uv1_world_triplanar):
		return ["color", tint_key(std)]
	return []


static func bake(poi: Node3D) -> FusionData:
	var groups := {}
	Batcher._collect(poi, Transform3D.IDENTITY, groups, true)
	var cells := {}
	for key: Array in groups:
		var mi: MeshInstance3D = groups[key][0][0]
		var am := mi.mesh as ArrayMesh
		if am == null or key[13] or vertices(am) * (groups[key] as Array).size() > MAX_VERTS:
			continue
		var buckets: Array = range(am.get_surface_count()).map(func(i: int) -> Array: return bucket(mi, i))
		if buckets.any(func(b: Array) -> bool: return b.is_empty()):
			continue
		for e: Array in groups[key]:
			var size := ((e[1] as Transform3D) * am.get_aabb()).size
			if maxf(size.x, maxf(size.y, size.z)) < MAX_SIZE and not String(poi.get_path_to(e[0])).contains("@"):
				(cells.get_or_add(key.slice(2, 13), []) as Array).append([e[0], e[1], buckets])
	var out := FusionData.new()
	for key: Array in cells:
		var cell := _cell(poi, cells[key])
		if not cell.is_empty():
			out.celdas.append(cell)
	return out


static func _cell(poi: Node3D, pieces: Array) -> Dictionary:
	pieces.sort_custom(func(a: Array, b: Array) -> bool: return String(poi.get_path_to(a[0])) < String(poi.get_path_to(b[0])))
	var box := AABB()
	var distinct := {} # lo que hoy dibuja la placa: las copias de una malla ya salen juntas
	var parts := {} # clave de superficie -> [[pieza, superficie]...]
	var layers := {}
	for k in pieces.size():
		var mi: MeshInstance3D = pieces[k][0]
		var own := (pieces[k][1] as Transform3D) * mi.mesh.get_aabb()
		box = own if k == 0 else box.merge(own)
		for i in mi.mesh.get_surface_count():
			var b: Array = pieces[k][2][i]
			distinct[[mi.mesh, i, material_of(mi, i)]] = true
			if b[0] == "atlas":
				layers[b[1]] = true
			(parts.get_or_add(["atlas"] if b[0] == "atlas" else b, []) as Array).append([k, i])
	if distinct.size() <= parts.size():
		return {}
	var centre := box.get_center()
	var mesh := ArrayMesh.new()
	var mats: Array = []
	for key: Array in parts:
		var list: Array = parts[key]
		var kind: String = key[0]
		if kind == "atlas" and layers.size() == 1:
			kind = "" # un solo material: se queda con el suyo, a resolución entera
		var st := _join(pieces, list, centre, kind)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, st, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		mats.append([kind] if kind == "atlas" else [kind, list[0][0], list[0][1]])
	var reach := 0.0
	for p: Array in pieces:
		reach = maxf(reach, ((p[1] as Transform3D) * (p[0] as MeshInstance3D).mesh.get_aabb()).get_center().distance_to(centre))
	return {"malla": mesh, "en": centre, "alcance": reach, "materiales": mats,
		"piezas": pieces.map(func(p: Array) -> NodePath: return poi.get_path_to(p[0])),
		"vertices": pieces.map(func(p: Array) -> int: return vertices((p[0] as MeshInstance3D).mesh)),
		"poses": pieces.map(func(p: Array) -> Transform3D: return p[1])}


static func _join(pieces: Array, list: Array, centre: Vector3, kind: String) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var layers := PackedVector2Array()
	var index := PackedInt32Array()
	for e: Array in list:
		var mi: MeshInstance3D = pieces[e[0]][0]
		var xf: Transform3D = pieces[e[0]][1]
		xf.origin -= centre
		var a := mi.mesh.surface_get_arrays(e[1])
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var base := verts.size()
		verts.append_array(xf * v)
		var turn := xf.basis.inverse().transposed()
		for n: Vector3 in a[Mesh.ARRAY_NORMAL]:
			normals.append((turn * n).normalized())
		var t: Variant = a[Mesh.ARRAY_TANGENT]
		var has_t: bool = t != null and not (t as PackedFloat32Array).is_empty()
		for k in v.size():
			var d := (xf.basis * (Vector3(t[k * 4], t[k * 4 + 1], t[k * 4 + 2]) if has_t else Vector3.RIGHT)).normalized()
			tangents.append_array(PackedFloat32Array([d.x, d.y, d.z, t[k * 4 + 3] if has_t else 1.0]))
		var c := PackedColorArray()
		if kind != "color" and a[Mesh.ARRAY_COLOR] != null:
			c = a[Mesh.ARRAY_COLOR]
		if c.is_empty():
			c.resize(v.size())
			c.fill((material_of(mi, e[1]) as StandardMaterial3D).albedo_color if kind == "color" else Color.WHITE)
		colors.append_array(c)
		var uv := PackedVector2Array()
		if a[Mesh.ARRAY_TEX_UV] != null:
			uv = a[Mesh.ARRAY_TEX_UV]
		uv.resize(v.size())
		uvs.append_array(uv)
		if kind == "atlas":
			var layer := PackedVector2Array()
			layer.resize(v.size())
			layer.fill(Vector2(pieces[e[0]][2][e[1]][1], 0))
			layers.append_array(layer)
		var own: Variant = a[Mesh.ARRAY_INDEX]
		if own == null or (own as PackedInt32Array).is_empty():
			own = range(v.size())
		for k: int in own:
			index.append(base + k)
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TANGENT] = tangents
	out[Mesh.ARRAY_COLOR] = colors
	out[Mesh.ARRAY_TEX_UV] = uvs
	if kind == "atlas":
		out[Mesh.ARRAY_TEX_UV2] = layers
	out[Mesh.ARRAY_INDEX] = index
	return out
