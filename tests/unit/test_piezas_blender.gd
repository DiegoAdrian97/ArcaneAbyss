extends "res://tests/test_case.gd"
## Piezas de jefes, roturas y mallas de efectos hechas en Blender.

func _tris(m: Mesh) -> int:
	var n := 0
	for i in m.get_surface_count():
		var a := m.surface_get_arrays(i)
		n += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return n

func test_efectos() -> void:
	for kind: StringName in [&"tongue", &"shard", &"shard_b", &"rock", &"ico", &"craneo", &"hueso", &"cabeza_dragon", &"mano"]:
		var t := _tris(VfxLib.mesh(kind))
		ok(t > 0 and t <= 600, "%s: %d triángulos" % [kind, t]) # las UV y normales partidas no suman triángulos
	var shard := VfxLib.mesh(&"shard").get_aabb()
	ok(absf(shard.position.y + 0.06) < 0.02 and absf(shard.end.y - 1.0) < 0.02, "la estaca va de la base a 1: %s" % shard)
	var unit := Piezas.efecto(&"ult_punta").get_aabb()
	ok(unit.size.is_equal_approx(Vector3.ONE), "las piezas de definitiva miden 1: %s" % unit.size)

func test_roturas() -> void:
	for kind: StringName in [&"placa", &"pilar", &"cristal", &"hielo", &"piedra", &"hueso", &"planta"]:
		var n := Rotos.trozos(kind).size()
		ok(n >= 6 and n <= 14, "%s: %d trozos" % [kind, n])
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var mat := StandardMaterial3D.new()
	for i in 6:
		Rotos.soltar(holder, &"pilar", Transform3D.IDENTITY, mat, mat, 0.0)
	var alive := tree.get_nodes_in_group(&"escombros").size()
	ok(alive <= EnemyFx.CHUNKS_MAX, "tope global: %d" % alive)
	holder.free()

func test_huesos_y_clips() -> void:
	for spec: Array in [["ala", ["abrir", "aleteo"]], ["brazo", ["abrir", "reposo"]], ["fauces", ["reposo", "morder"]], ["costilla", ["latir"]]]:
		var n := (load("res://assets/models/bosses/%s.glb" % spec[0]) as PackedScene).instantiate()
		var player := n.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		for clip: String in spec[1]:
			ok(player.has_animation(clip) and player.get_animation(clip).get_track_count() > 0, "%s tiene %s" % [spec[0], clip])
		var mi := n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var bad := 0
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := w.size() / (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			for v in range(0, w.size(), per):
				var sum := 0.0
				for k in per:
					sum += w[v + k]
				bad += 1 if absf(sum - 1.0) > 0.01 else 0
		eq(bad, 0, "%s: pesos que suman 1" % spec[0])
		n.free()

func test_jefes_usan_piezas() -> void:
	for kind: StringName in [&"palanca", &"brasero", &"pilar", &"cristal"]:
		var d := BossKit.device(kind, Color.RED)
		ok(d.has_meta(&"rotura") and d.get_child_count() == 1, "%s se parte" % kind)
		d.free()
	var body := DevoradorBody.new()
	tree.root.add_child(body)
	eq(body.ribs.size(), 8, "ocho costillas")
	body.set_phase(3)
	body.free()
