extends RefCounted
## HLOD de edificios: de lejos, cada celda de un lugar se dibuja como una sola malla simplificada con un solo
## material. El cambio lo hace el motor (`visibility_parent`): o los originales o la copia, nunca un hueco.

const CELL := 64.0
const FAR := 110.0 ## además de lo que mide la celda
const MARGIN := 8.0
const MIN_SIZE := 3.0 ## una pieza más chica no es edificio
const MIN_SURFACES := 3 ## con menos dibujos no vale la pena
const GRID := 0.4 ## vértices más juntos que esto se funden
const CACHE := "user://cache/hlod/"
const SHADER := "res://src/world/lod/hlod.gdshader"
const BAKED := "res://assets/regions/lejanos/%s_%s.res" ## lo escribe tools/mundo/fundir.gd: leer mallas de la placa en plena partida traba el juego
const Batcher := preload("res://src/world/build/batcher.gd")

static var _material: ShaderMaterial
static var _simple: Dictionary = {} ## [malla, materiales] -> [vértices, normales, colores]
static var _colors: Dictionary = {} ## Material -> Color sRGB


static func path(region: StringName, poi: Node) -> String:
	return BAKED % [region, poi.name]


## Las mallas lejanas de un lugar ya en lotes, para guardarlas.
static func bake(poi: Node3D) -> FusionData:
	var out := FusionData.new()
	var cells := {}
	_collect(poi, Transform3D.IDENTITY, cells, true)
	for key: Vector2i in cells:
		var sum := _sum(cells[key])
		var far := _far(cells[key], sum[1]) if sum[0] >= MIN_SURFACES else []
		if not far.is_empty():
			out.celdas.append({"centro": sum[1], "malla": far[0], "alcance": far[1],
				"nodos": (cells[key] as Array).map(func(e: Array) -> NodePath: return poi.get_path_to(e[0]))})
	return out


## [dibujos, centro] de una celda.
static func _sum(parts: Array) -> Array:
	var surfaces := 0
	var centre := Vector3.ZERO
	var count := 0
	for e: Array in parts:
		surfaces += (e[1] as Mesh).get_surface_count()
		for xf: Transform3D in e[3]:
			centre += xf.origin
			count += 1
	return [surfaces, centre / maxi(count, 1)]


## [malla, alcance] o [] si no queda nada.
static func _far(parts: Array, centre: Vector3) -> Array:
	var reach := 0.0
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	for e: Array in parts:
		var data := _simplified(e[1], e[2])
		for xf: Transform3D in e[3]:
			reach = maxf(reach, xf.origin.distance_to(centre))
			xf.origin -= centre
			verts.append_array(xf * (data[0] as PackedVector3Array))
			normals.append_array(Transform3D(xf.basis.orthonormalized(), Vector3.ZERO) * (data[1] as PackedVector3Array))
			colors.append_array(data[2])
	if verts.is_empty():
		return []
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return [mesh, reach]


## Devuelve cuántas copias lejanas armó.
static func build(poi: Node3D, region := &"") -> int:
	if poi.has_meta(&"hlod"):
		return 0
	poi.set_meta(&"hlod", true)
	var made := _put(poi, region)
	if made >= 0:
		return made
	made = 0
	var cells := {} # Vector2i -> Array de [nodo, malla, materiales, transforms]
	_collect(poi, Transform3D.IDENTITY, cells, true)
	for key: Vector2i in cells:
		var sum := _sum(cells[key])
		var far := _far(cells[key], sum[1]) if sum[0] >= MIN_SURFACES else []
		if not far.is_empty():
			_hang(poi, sum[1], far[0], far[1], (cells[key] as Array).map(func(e: Array) -> Node: return e[0]))
			made += 1
	return made


## Las copias horneadas; -1 si no hay o si falta alguna pieza (la escena cambió): entonces se arman acá.
static func _put(poi: Node3D, region: StringName) -> int:
	if region == &"" or not ResourceLoader.exists(path(region, poi)):
		return -1
	var data := load(path(region, poi)) as FusionData
	var nodes: Array[Array] = []
	for c in data.celdas:
		var mine: Array = (c.nodos as Array).map(func(p: NodePath) -> Node: return poi.get_node_or_null(p))
		if mine.any(func(n: Node) -> bool: return not n is GeometryInstance3D):
			return -1
		nodes.append(mine)
	for i in nodes.size():
		_hang(poi, data.celdas[i].centro, data.celdas[i].malla, data.celdas[i].alcance, nodes[i])
	return nodes.size()


static func _hang(poi: Node3D, centre: Vector3, mesh: ArrayMesh, reach: float, nodes: Array) -> void:
	mesh.surface_set_material(0, material())
	var far := MeshInstance3D.new()
	far.name = "Lejano"
	far.mesh = mesh
	far.position = centre
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.visibility_range_begin = FAR + reach
	far.visibility_range_begin_margin = MARGIN
	far.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DEPENDENCIES
	poi.add_child(far, true)
	for n: GeometryInstance3D in nodes:
		n.visibility_parent = n.get_path_to(far)


static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load(SHADER)
	return _material


static func _collect(node: Node, xf: Transform3D, cells: Dictionary, root: bool) -> void:
	var script := node.get_script() as Script
	if script != null and not Batcher.PLAIN_SCRIPTS.has(script.resource_path):
		return
	if node is Area3D or node is Skeleton3D or node is CollisionObject3D and not node is StaticBody3D:
		return
	if not root:
		var n := node as Node3D
		if n != null:
			if not n.visible or String(n.name).begins_with("puerta") or not n.get_groups().is_empty():
				return
			xf = xf * n.transform
	if node.get_children().any(func(c: Node) -> bool: return c is AnimationPlayer):
		return
	var mesh: Mesh = null
	var places: Array[Transform3D] = []
	var mats: Array = []
	var mi := node as MeshInstance3D
	var mmi := node as MultiMeshInstance3D
	if mi != null and String(mi.name).begins_with("Fundido"):
		return # piezas chicas juntas: no son un edificio
	if mi != null and mi.mesh != null and mi.skin == null and mi.transparency == 0.0 and mi.visibility_range_begin == 0.0:
		mesh = mi.mesh
		places = [xf]
		for i in mesh.get_surface_count():
			mats.append(mi.get_active_material(i))
	elif mmi != null and mmi.multimesh != null and mmi.multimesh.mesh != null:
		mesh = mmi.multimesh.mesh
		for i in mmi.multimesh.instance_count:
			places.append(xf * mmi.multimesh.get_instance_transform(i))
		for i in mesh.get_surface_count():
			mats.append(mmi.material_override if mmi.material_override else mesh.surface_get_material(i))
	if mesh != null and not places.is_empty() and not mesh.resource_name.begins_with("adorno_"): # de lejos no se ven
		var size := mesh.get_aabb().size * xf.basis.get_scale().abs()
		if maxf(size.x, maxf(size.y, size.z)) >= MIN_SIZE:
			var at: Vector3 = xf.origin if mi != null else xf * mmi.get_aabb().get_center()
			(cells.get_or_add(Vector2i(floori(at.x / CELL), floori(at.z / CELL)), []) as Array).append([node, mesh, mats, places])
	for c in node.get_children():
		_collect(c, xf, cells, false)


## Triángulos sueltos (sin índice) con los vértices pegados a una grilla: se pierde la molduras, queda la silueta.
static func _simplified(mesh: Mesh, mats: Array) -> Array:
	var names := mats.map(func(m: Material) -> String: return m.resource_name if m else "")
	var key: Array = [mesh, names]
	if _simple.has(key):
		return _simple[key]
	var file := ""
	if mesh.resource_path != "":
		file = CACHE + str(hash([mesh.resource_path, names, mesh.get_aabb(), ProjectSettings.get_setting("application/config/version")])) + ".dat"
		if FileAccess.file_exists(file):
			var saved: Variant = FileAccess.open(file, FileAccess.READ).get_var()
			if saved is Array and (saved as Array).size() == 3:
				_simple[key] = saved
				return saved
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var index := PackedInt32Array()
		if a[Mesh.ARRAY_INDEX] != null:
			index = a[Mesh.ARRAY_INDEX]
		if index.is_empty():
			index = PackedInt32Array(range(v.size()))
		var m := mats[s] as Material
		var tone := color_of(m)
		var slate: Variant = (m as ShaderMaterial).get_shader_parameter(&"pizarra") if m is ShaderMaterial else null
		var eaves: Variant = (m as ShaderMaterial).get_shader_parameter(&"alero") if slate != null else null
		var roof_y := 10.0 if eaves == null else float(eaves) - 0.2
		var seen := {}
		for t in range(0, index.size() - 2, 3):
			var p := v[index[t]].snappedf(GRID)
			var q := v[index[t + 1]].snappedf(GRID)
			var r := v[index[t + 2]].snappedf(GRID)
			var n := (r - p).cross(q - p)
			if n.length_squared() < 0.0001 or seen.has([p, q, r]):
				continue
			seen[[p, q, r]] = true
			n = n.normalized()
			var c := tone
			if slate != null and p.y >= roof_y:
				c = (slate as Color) * 0.55
				c.a = 1.0
			for point: Vector3 in [p, q, r]:
				verts.append(point)
				normals.append(n)
				colors.append(c)
	var out := [verts, normals, colors]
	_simple[key] = out
	if file != "":
		DirAccess.make_dir_recursive_absolute(CACHE)
		var f := FileAccess.open(file, FileAccess.WRITE)
		if f:
			f.store_var(out)
	return out


## Color medio del material (sRGB). Alfa 0 = emite luz.
static func color_of(m: Material) -> Color:
	if _colors.has(m):
		return _colors[m]
	var out := Color(0.35, 0.34, 0.33)
	var sm := m as ShaderMaterial
	if sm != null:
		var name := sm.resource_name
		if name.begins_with("vidrio") or name.begins_with("cristal") or name in ["vela", "llama", "emisivo_fuego", "brasa", "lava", "runa"]:
			out = Color(1.0, 0.68, 0.32, 0.0)
			if name.begins_with("cristal"):
				var el: Variant = sm.get_shader_parameter(&"color")
				if el != null:
					out = Color((el as Color).r, (el as Color).g, (el as Color).b, 0.0)
		else:
			if MaterialLibrary.SETS.has(name):
				out = Color(String(MaterialLibrary.SETS[name]))
			var tex := sm.get_shader_parameter(&"albedo_tex") as Texture2D
			# Copia: sin placa get_image devuelve la imagen guardada, no una lectura.
			var img := tex.get_image().duplicate() as Image if tex != null and tex.get_image() != null else null
			if img != null and not img.is_empty():
				if img.is_compressed():
					img.decompress()
				img.clear_mipmaps()
				img.resize(16, 16)
				img.convert(Image.FORMAT_RGBA8)
				var mean := TreeImpostor.mean_albedo(img)
				if mean.a > 0.0:
					out = Color(mean.r, mean.g, mean.b).linear_to_srgb()
	elif m is BaseMaterial3D:
		out = (m as BaseMaterial3D).albedo_color
		out.a = 1.0
	_colors[m] = out
	return out
