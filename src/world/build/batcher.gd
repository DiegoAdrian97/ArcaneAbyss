extends RefCounted
## Junta en un MultiMesh por celda las piezas quietas y repetidas de cada lugar (paredes, techos, cercos, barriles).
## Las colisiones y las tapas de oclusión quedan donde estaban: solo cambia quién dibuja.

const CELL := 32.0
const MIN := 3 ## con menos copias no vale la pena
const Atlas := preload("res://src/world/lod/atlas.gd")
const PLAIN_SCRIPTS := ["res://src/world/build/detail_group.gd"] ## scripts que no tocan sus mallas después de cargar

## Mallas ya unidas (tools/mundo/fundir.gd). Copiar o unir una malla le pide los vértices a la placa y espera la respuesta:
## una región trae cientos, y cada una frenaba un cuadro.
const LOTES := "res://assets/regions/fusion/lotes.res"
static var recording := false ## el horneado: lo que haya que calcular se guarda
static var _stored: Dictionary = {} ## id de la pieza -> su malla guardada
static var _ready_made: Dictionary = {} ## [malla, para lote] + materiales -> malla con sus materiales, o null si no se une
static var _baked: Dictionary = {} ## malla + materiales -> copia con esos materiales puestos


## Devuelve cuántos MeshInstance3D pasaron a MultiMesh.
static func batch(poi: Node3D) -> int:
	var groups := {}
	_collect(poi, Transform3D.IDENTITY, groups, true)
	return _emit(poi, groups)


## Sólo al cambiar la construcción. Las piezas originales siguen siendo editables y
## conservan su colisión, iluminación y puntos de uso. No se recrean los modelos.
static func rebuild(container: Node3D, pieces: Array[Node3D], hidden: Array[MeshInstance3D]) -> int:
	for mi in hidden:
		if is_instance_valid(mi):
			mi.visible = true
	hidden.clear()
	for child in container.get_children():
		child.free()
	var groups := {}
	for piece in pieces:
		if is_instance_valid(piece) and not piece.is_queued_for_deletion():
			_collect(piece, Transform3D.IDENTITY, groups, false, true)
	return _emit(container, groups, hidden, true)


static func _emit(poi: Node3D, groups: Dictionary, hidden: Array[MeshInstance3D] = [], editable := false) -> int:
	var moved := 0
	for key: Array in groups:
		var found: Array = groups[key]
		if found.size() < MIN:
			if not editable:
				for e: Array in found:
					_atlas(e[0])
			continue
		var first: MeshInstance3D = found[0][0]
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = _mesh_of(first) if first.material_override else _united(first, true)
		many.instance_count = found.size()
		var centre := Vector3.ZERO
		for e: Array in found:
			centre += (e[1] as Transform3D).origin
		centre /= found.size()
		var reach := 0.0
		for i in found.size():
			var at: Transform3D = found[i][1]
			reach = maxf(reach, at.origin.distance_to(centre))
			at.origin -= centre
			many.set_instance_transform(i, at)
		var draw := MultiMeshInstance3D.new()
		draw.name = "Lote"
		draw.multimesh = many
		draw.position = centre
		draw.material_override = first.material_override
		draw.cast_shadow = first.cast_shadow
		draw.gi_mode = first.gi_mode
		draw.layers = first.layers
		draw.lod_bias = first.lod_bias
		draw.extra_cull_margin = first.extra_cull_margin
		draw.ignore_occlusion_culling = first.ignore_occlusion_culling
		draw.visibility_range_fade_mode = first.visibility_range_fade_mode
		# La distancia se mide al centro del lote: se corre lo que mide el grupo para que nada desaparezca antes.
		if first.visibility_range_end > 0.0:
			draw.visibility_range_end = first.visibility_range_end + reach
			draw.visibility_range_end_margin = first.visibility_range_end_margin
		poi.add_child(draw, true)
		for e: Array in found:
			if editable:
				var source := e[0] as MeshInstance3D
				source.visible = false
				hidden.append(source)
			else:
				_drop(e[0])
		moved += found.size()
	return moved


static func _collect(node: Node, xf: Transform3D, groups: Dictionary, root: bool, editable := false) -> void:
	var script := node.get_script() as Script
	if script != null and not PLAIN_SCRIPTS.has(script.resource_path):
		return
	if node is Area3D or node is Skeleton3D or node is CollisionObject3D and not node is StaticBody3D:
		return
	if not root:
		var n := node as Node3D
		if n != null:
			if not n.visible or n.top_level or not n.visibility_parent.is_empty() or String(n.name).begins_with("puerta") or not n.get_groups().is_empty():
				return
			xf = xf * n.transform
	if node.get_children().any(func(c: Node) -> bool: return c is AnimationPlayer):
		return
	var mi := node as MeshInstance3D
	if mi != null and mi.mesh != null and mi.skin == null and mi.transparency == 0.0 and mi.material_overlay == null \
			and mi.visibility_range_begin == 0.0 and mi.get_blend_shape_count() == 0 and mi.custom_aabb == AABB() \
			and (not editable or _solo_colision(mi)):
		var key: Array = [mi.mesh, mi.material_override, mi.cast_shadow, mi.gi_mode, mi.layers, mi.visibility_range_end,
			mi.visibility_range_end_margin, mi.visibility_range_fade_mode, mi.lod_bias, mi.extra_cull_margin, mi.ignore_occlusion_culling,
			floori(xf.origin.x / CELL), floori(xf.origin.z / CELL), xf.basis.determinant() < 0.0]
		for i in mi.mesh.get_surface_count():
			key.append(mi.get_surface_override_material(i))
		(groups.get_or_add(key, []) as Array).append([mi, xf])
	for c in node.get_children():
		_collect(c, xf, groups, false, editable)


## Ocultar una malla editable no cambia la colision de sus cuerpos estaticos.
## No ocultar luces, nodos de uso ni otras piezas visuales dependientes.
static func _solo_colision(mi: MeshInstance3D) -> bool:
	for child in mi.get_children():
		if not child is StaticBody3D or child.get_script() != null:
			return false
		for shape in child.get_children():
			if not shape is CollisionShape3D and not shape is CollisionPolygon3D:
				return false
	return true


## Las piezas sueltas también se unen: el dibujo de menos es por pieza.
static func _atlas(mi: MeshInstance3D) -> void:
	if mi.material_override != null:
		return
	var one := _united(mi, false)
	if one == null:
		return
	for i in mi.mesh.get_surface_count():
		mi.set_surface_override_material(i, null)
	mi.mesh = one


## La malla de una pieza con sus materiales puestos y unida si conviene. `copy` falso: null si no hay nada que unir.
static func _united(mi: MeshInstance3D, copy: bool) -> Mesh:
	var mats: Array = []
	for i in mi.mesh.get_surface_count():
		mats.append(mi.get_active_material(i))
	var key: Array = [mi.mesh, copy] + mats
	if not _ready_made.has(key):
		_ready_made[key] = _find(mi, mats, copy)
	return _ready_made[key]


static func _find(mi: MeshInstance3D, mats: Array, copy: bool) -> Mesh:
	var id := _id_of(mi, mats)
	if not recording and id != "" and Atlas.material() != null and _shelf().has(id):
		var e: Dictionary = _shelf()[id]
		if not e.unida and (not copy or e.propia):
			return mi.mesh if copy else null
		if e.malla != null:
			for s: int in e.fuentes.size():
				(e.malla as Mesh).surface_set_material(s, Atlas.material() if e.fuentes[s] < 0 else mats[e.fuentes[s]])
			return e.malla
	var from := _mesh_of(mi)
	var one := Atlas.merged(from)
	if recording and id != "":
		_record(id, one, mats, one != from, copy, from == mi.mesh)
	return one if copy or one != from else null


## "" si la malla no viene de un archivo o algún material no tiene nombre: no hay cómo reconocerla.
static func _id_of(mi: MeshInstance3D, mats: Array) -> String:
	if mi.mesh.resource_path == "":
		return ""
	var size := mi.mesh.get_aabb().size
	var id: Array = [mi.mesh.resource_path, "%.2f %.2f %.2f" % [size.x, size.y, size.z]]
	if mi.mesh is ArrayMesh: # si el modelo cambió, no es la misma malla: se une en el momento
		for i in mi.mesh.get_surface_count():
			id.append((mi.mesh as ArrayMesh).surface_get_array_len(i))
	for m: Material in mats:
		if m != null and m.resource_name == "":
			return ""
		id.append([m.resource_name if m else "", (m as ShaderMaterial).get_shader_parameter(&"alero") if m is ShaderMaterial else null])
	return String.num_uint64(hash(id), 16)


static func _record(id: String, one: Mesh, mats: Array, merged: bool, copy: bool, own: bool) -> void:
	if _shelf().has(id) and not copy:
		return
	var from: Array[int] = []
	var next := 0
	for s in one.get_surface_count():
		var m := one.surface_get_material(s)
		if merged and m == Atlas.material():
			from.append(-1)
			continue
		while mats[next] != m:
			next += 1
		from.append(next)
		next += 1
	var clean: Mesh = null
	if merged or copy and not own:
		clean = one.duplicate()
		clean.resource_path = ""
		for s in clean.get_surface_count():
			clean.surface_set_material(s, null)
	_shelf()[id] = {"id": id, "unida": merged, "propia": own, "malla": clean, "fuentes": from}


static func save_shelf() -> int:
	var data := FusionData.new()
	data.celdas.assign(_shelf().values())
	ResourceSaver.save(data, LOTES, ResourceSaver.FLAG_COMPRESS)
	return data.celdas.size()


static func _shelf() -> Dictionary:
	if _stored.is_empty() and not recording and ResourceLoader.exists(LOTES):
		for e in (load(LOTES) as FusionData).celdas:
			_stored[e.id] = e
	return _stored


## MultiMesh no admite materiales por superficie: si la pieza tiene, van en una copia compartida de la malla.
static func _mesh_of(mi: MeshInstance3D) -> Mesh:
	var overrides: Array = []
	for i in mi.mesh.get_surface_count():
		overrides.append(mi.get_surface_override_material(i))
	if overrides.all(func(m: Material) -> bool: return m == null):
		return mi.mesh
	var key: Array = [mi.mesh]
	key.append_array(overrides)
	if not _baked.has(key):
		var copy := mi.mesh.duplicate() as Mesh
		for i in overrides.size():
			if overrides[i] != null:
				copy.surface_set_material(i, overrides[i])
		_baked[key] = copy
	return _baked[key]


## Saca la malla. Si tenía hijos (colisión, puertas, marcas) queda un nodo común con el mismo nombre y lugar.
static func _drop(mi: MeshInstance3D) -> void:
	if mi.get_child_count() == 0:
		mi.get_parent().remove_child(mi)
		mi.free()
		return
	var keep := Node3D.new()
	keep.name = mi.name
	keep.transform = mi.transform
	mi.replace_by(keep, true)
	mi.free()
