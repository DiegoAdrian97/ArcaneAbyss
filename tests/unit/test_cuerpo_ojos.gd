extends "res://tests/test_case.gd"
## El cuerpo sigue al ojo con cualquier clip, y la muñeca no se quiebra en ninguna pose.

func _player() -> Player:
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	return p

func test_head_stays_under_eye() -> void:
	var p := _player()
	var flat := 0.0
	var high := 0.0
	var clips: Array[StringName] = [&"idle", &"walk", &"run", &"jump", &"idle", &"run", &"walk", &"jump", &"run", &"idle"]
	for i in clips.size():
		p.look_yaw = i * 0.7
		p.look_pitch = -1.5
		p.body.play(clips[i], 1.3)
		# 50 ms por cuadro: los primeros caen en plena mezcla de 0,2 s.
		for f in 30:
			p.head._process(0.05)
			var eye := p.head.global_position
			var off := p.body.head_position() - eye - Basis(Vector3.UP, p.look_yaw).z * PlayerBody.ATRAS
			flat = maxf(flat, Vector2(off.x, off.z).length())
			high = maxf(high, absf(off.y + Player.EYE_HEIGHT - PlayerBody.CABEZA))
	print("cabeza-ojo: desvío máx. horizontal %.4f m, vertical %.4f m" % [flat, high])
	ok(flat <= 0.02, "horizontal %.3f" % flat)
	ok(high <= 0.03, "vertical %.3f" % high)

func test_wrists() -> void:
	var vm := _player().viewmodel
	var worst := 0.0
	var where := ""
	var bone_worst := 0.0
	var sk := vm._skeleton
	ok(sk != null, "faltan los brazos")
	for kind: StringName in ViewmodelPoses.BASE:
		for shield: bool in [false, true]:
			vm._kind = kind
			vm._shield = shield
			for clip: StringName in [&""] + ViewmodelPoses.CLIPS.keys():
				for i in 21:
					if clip == &"":
						vm.stop()
					else:
						vm.pose(clip, i / 20.0)
					vm._process(0.1)
					for arm in vm.arms:
						var a := rad_to_deg(arm.forearm.basis.y.angle_to(arm.hand.basis.z))
						if a > worst:
							worst = a
							where = "%s %s %.2f %s" % [kind, clip, i / 20.0, arm.key]
						# Los huesos: la mano respecto del antebrazo no se aparta del reposo (ni quiebre ni torsión).
						var hand := sk.find_bone("mano." + arm.key)
						var fore := sk.find_bone("antebrazo." + arm.key)
						var rel := sk.get_bone_global_pose(fore).basis.inverse() * sk.get_bone_global_pose(hand).basis
						var off := sk.get_bone_rest(hand).basis.get_rotation_quaternion().angle_to(rel.get_rotation_quaternion())
						bone_worst = maxf(bone_worst, rad_to_deg(off))
	print("muñeca: máx. %.2f° (%s); huesos, máx. %.2f° del reposo" % [worst, where, bone_worst])
	ok(bone_worst <= rad_to_deg(Viewmodel.WRIST_LIMIT) + 1.0, "hueso de la mano a %.1f° del reposo" % bone_worst)
	ok(worst <= rad_to_deg(Viewmodel.WRIST_LIMIT) + 0.1, "muñeca a %.1f° en %s" % [worst, where])
