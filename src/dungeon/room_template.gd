class_name RoomTemplate
extends Node3D
## Sala armada a mano (scenes/rooms/**). assemble() fusiona las piezas en MultiMesh y una sola colisión.

const CELL := 4.0
const Atlas := preload("res://src/world/lod/atlas.gd")

@export var template_id: StringName
## Huella en celdas.
@export var size: Vector2i = Vector2i.ONE
@export var height: float = 5.0

static var _shape_cache: Dictionary = {}

## Marcadores de juego: nombre de grupo lógico en meta "role".
func markers(role: StringName) -> Array[Marker3D]:
	var out: Array[Marker3D] = []
	for c in get_children():
		if c is Marker3D and c.get_meta(&"role", &"") == role:
			out.append(c)
	return out

func sockets() -> Array[DoorSocket]:
	var out: Array[DoorSocket] = []
	for c in get_children():
		if c is DoorSocket:
			out.append(c)
	return out

## used: índices de socket con puerta.
func assemble(used: Array) -> void:
	var transforms: Dictionary = {}
	var body := StaticBody3D.new()
	body.name = "colision"
	body.collision_layer = 1
	body.collision_mask = 0
	# Cierre continuo incluso entre bóvedas y en las uniones con los pasillos.
	var lid := CollisionShape3D.new()
	var slab := BoxShape3D.new()
	slab.size = Vector3(size.x * CELL, 0.4, size.y * CELL)
	lid.shape = slab
	lid.position = slab.size * 0.5 + Vector3.UP * height
	body.add_child(lid)
	var pieces: Array[KitPiece] = []
	for c in get_children():
		if c is KitPiece:
			pieces.append(c)
	var occluder_v := PackedVector3Array()
	var occluder_i := PackedInt32Array()
	for p in pieces:
		if p.socket >= 0 and p.closed == used.has(p.socket):
			continue
		var parts := KitLib.parts(p.piece)
		for i in parts.meshes.size():
			var key := [p.piece, i]
			if not transforms.has(key):
				transforms[key] = []
			transforms[key].append(p.transform * (parts.meshes[i][1] as Transform3D))
		var sc := p.transform.basis.get_scale()
		var rigid := Transform3D(p.transform.basis.orthonormalized(), p.transform.origin)
		for i in parts.shapes.size():
			var cs := CollisionShape3D.new()
			cs.shape = _shape(p.piece, i, parts.shapes[i], sc)
			cs.transform = rigid
			body.add_child(cs)
		# Los muros enteros ocluyen.
		if p.piece in [&"muro", &"muro_arco_ciego"]:
			var base := occluder_v.size()
			for v: Vector3 in [Vector3(-1.9, 0.1, 0), Vector3(1.9, 0.1, 0), Vector3(1.9, 4.9, 0), Vector3(-1.9, 4.9, 0)]:
				occluder_v.append(p.transform * v)
			occluder_i.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	for p in pieces:
		remove_child(p)
		p.free()
	for key: Array in transforms:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		# Conservar las piezas interactivas y las colisiones. Sólo unir superficies PBR compatibles.
		var original: Mesh = KitLib.parts(key[0]).meshes[key[1]][0]
		mm.mesh = Atlas.merged(original)
		mm.instance_count = transforms[key].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, transforms[key][i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_%d" % key
		mmi.multimesh = mm
		if key[0] in [&"piso_a", &"piso_b", &"piso_roto", &"piso_runas", &"grieta", &"techo_boveda", &"techo_plano"]:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
	add_child(body)
	if not occluder_v.is_empty():
		var occ := ArrayOccluder3D.new()
		occ.set_arrays(occluder_v, occluder_i)
		var oi := OccluderInstance3D.new()
		oi.occluder = occ
		add_child(oi)

static func _shape(piece: StringName, i: int, data: Array, sc: Vector3) -> Shape3D:
	var key := [piece, i, sc.snappedf(0.001)]
	if not _shape_cache.has(key):
		var pts: PackedVector3Array = Transform3D(Basis.from_scale(sc), Vector3.ZERO) * (data[0] as PackedVector3Array)
		if data[1]:
			var concave := ConcavePolygonShape3D.new()
			concave.backface_collision = true
			concave.set_faces(pts)
			_shape_cache[key] = concave
		else:
			var convex := ConvexPolygonShape3D.new()
			convex.points = pts
			_shape_cache[key] = convex
	return _shape_cache[key]
