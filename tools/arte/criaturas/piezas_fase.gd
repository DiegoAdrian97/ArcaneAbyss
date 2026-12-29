extends SceneTree
## Vuelca a /tmp/criaturas/piezas_<id>.json el cuerpo del jefe (en la pose idle) y las piezas por fase y puntos débiles en el
## mismo espacio, para que piezas_fase.py mida si quedan encima o enterradas.
## Uso: tools/gd run -s res://tools/arte/criaturas/piezas_fase.gd -- <id>...

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/criaturas")
	for id: String in OS.get_cmdline_user_args():
		var model := (load("res://assets/models/chars/%s.tscn" % id) as PackedScene).instantiate() as Node3D
		root.add_child(model)
		var sk := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var player := model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		player.play(&"idle")
		player.seek(0.0, true)
		var to_model := model.global_transform.affine_inverse() * sk.global_transform
		var out := {"cuerpo": [], "piezas": {}, "debiles": {}}
		for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			if not mi.visible or mi.mesh == null or mi.skin == null:
				continue
			for p in _skinned(mi, sk, to_model):
				out.cuerpo.append_array([p.x, p.y, p.z])
		var dims: Array = load("res://src/enemies/enemy_factory.gd").SIZES[id.get_slice("_", 0)]
		var body: Variant = load("res://src/enemies/bosses/boss_body.gd").new(StringName(id), model, dims[1])
		_dump(out, body.armor, sk, to_model, model)
		body._grow(body._style[2], 1.0)
		var third: int = body.growths.size()
		_dump(out, body.growths, sk, to_model, model, "3 ")
		body._grow(body._style[3], 1.2)
		_dump(out, body.growths.slice(third), sk, to_model, model, "4 ")
		for info: Array in load("res://src/enemies/bosses/boss_kit.gd").of(StringName(id)).parts:
			var off: Vector3 = info[1]
			out.debiles[info[0]] = [off.x * dims[0], off.y * dims[1], off.z * dims[0]]
		FileAccess.open("/tmp/criaturas/piezas_%s.json" % id, FileAccess.WRITE).store_string(JSON.stringify(out))
		model.free()
	quit()

## Las piezas cuelgan de un BoneAttachment: su lugar se calcula con la pose del hueso, sin esperar un cuadro.
func _dump(out: Dictionary, holders: Array, sk: Skeleton3D, to_model: Transform3D, model: Node3D, prefix: String = "1 ") -> void:
	var n := 0
	for holder: Node3D in holders:
		var follow := holder.get_parent() as BoneAttachment3D
		var base := to_model * sk.get_bone_global_pose(sk.find_bone(follow.bone_name)) * holder.transform
		for mi: MeshInstance3D in holder.find_children("*", "MeshInstance3D", true, false) + ([holder] if holder is MeshInstance3D else []):
			var own := mi.get_node_or_null(mi.skeleton) as Skeleton3D
			var from: Node = own if mi.skin and own else mi
			var xf := Transform3D.IDENTITY
			var up := from
			while up != holder:
				xf = (up as Node3D).transform * xf
				up = up.get_parent()
			var pts: Array = []
			var local: PackedVector3Array
			if from == own:     # alas y brazos con huesos: como quedan abiertos, no como vienen plegados
				var player := holder.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
				player.play(player.autoplay)
				player.seek(0.0, true)
				local = _skinned(mi, own, Transform3D.IDENTITY)
			else:
				local = mi.mesh.get_faces()
			for p: Vector3 in local:
				var q := base * xf * p
				pts.append_array([q.x, q.y, q.z])
			out.piezas["%s%s %s #%d" % [prefix, follow.bone_name, mi.name.left(12), n]] = pts
			n += 1

## Los triángulos de una malla con piel en la pose actual del esqueleto.
func _skinned(mi: MeshInstance3D, sk: Skeleton3D, to: Transform3D) -> PackedVector3Array:
	var out: PackedVector3Array = []
	var joint: Array[Transform3D] = []
	for b in mi.skin.get_bind_count():
		var name := mi.skin.get_bind_name(b)
		var bone := sk.find_bone(name) if name != &"" else mi.skin.get_bind_bone(b)
		joint.append(to * sk.get_bone_global_pose(bone) * mi.skin.get_bind_pose(b))
	for s in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / verts.size()
		var moved: PackedVector3Array = []
		for i in verts.size():
			var p := Vector3.ZERO
			for k in per:
				var w := weights[i * per + k]
				if w > 0.0:
					p += joint[bones[i * per + k]] * verts[i] * w
			moved.append(p)
		for i: int in (a[Mesh.ARRAY_INDEX] as PackedInt32Array):
			out.append(moved[i])
	return out
