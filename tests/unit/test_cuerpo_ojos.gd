extends "res://tests/test_case.gd"
## El cuerpo sigue al ojo con cualquier clip, y la muñeca no se quiebra en ninguna pose.

func _player() -> Player:
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	return p

func test_camera_switch() -> void:
	var p := _player()
	p.process_mode = Node.PROCESS_MODE_DISABLED
	p.head.snap()
	p.head.third_person = true
	p.head._update_view(1.0)
	ok(not p.body.first_person and not p.viewmodel.visible, "cuerpo completo")
	ok(p.head.camera.position.z > 3.9, "cámara detrás")
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	wall.add_child(shape)
	tree.root.add_child(wall)
	_nodes.append(wall)
	wall.global_position = p.head.global_position + Vector3.BACK * 1.1
	await tree.physics_frame
	await tree.physics_frame
	p.head._update_view(0.1)
	ok(p.body.first_person and p.head.camera.position == Vector3.ZERO, "pared detrás")
	wall.global_position += Vector3.RIGHT * 20.0
	await tree.physics_frame
	await tree.physics_frame
	p.head._update_view(1.0)
	ok(not p.body.first_person, "recupera distancia")
	p.head.third_person = false
	p.head._update_view(1.0)
	ok(p.body.first_person and p.viewmodel.visible and p.head.camera.position == Vector3.ZERO, "vuelta al ojo")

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

func test_charge_orientation() -> void:
	var vm := _player().viewmodel
	var arm := vm.arms[1]
	for element: StringName in ViewmodelPoses.TEMBLOR:
		vm.stop()
		vm._process(0.12)
		vm.play(StringName("spell_charge_%s" % element), 0.8)
		var previous := arm.grip.get_rotation_quaternion()
		var peak := 0.0
		for frame in 72:
			vm._process(1.0 / 60.0)
			var current := arm.grip.get_rotation_quaternion()
			peak = maxf(peak, previous.angle_to(current))
			previous = current
		ok(peak < deg_to_rad(12.0), "carga sin saltos de %s: %.2f grados" % [element, rad_to_deg(peak)])
		ok(arm.grip.x.y > 0.0 and arm.grip.y.y > 0.0, "palma y pulgar de %s" % element)
		vm.play(StringName("cast_%s_proyectil" % element), 0.3)
		# Con clip horneado se mezcla desde la pose soltada; con tabla, la primera clave es esa pose.
		ok((arm.from_pos if arm.lib != &"" else arm.keys[0][2] as Vector3) == arm.pos, "lanza desde la carga de %s" % element)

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
						var a := rad_to_deg(arm.forearm.basis.y.angle_to(arm.grip.z))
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

func test_automatic_storage() -> void:
	var p := _player()
	p.process_mode = Node.PROCESS_MODE_DISABLED
	p.riding.mount(&"caballo")
	ok(p.riding.active(), "montado al aire libre")
	var roof := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(6, 0.3, 6)
	shape.shape = box
	roof.add_child(shape)
	roof.position.y = 3.4
	tree.root.add_child(roof)
	_nodes.append(roof)
	await tree.physics_frame
	await tree.physics_frame
	p.riding.check_shelter(0.2)
	ok(not p.riding.active() and not is_instance_valid(p.riding.actor), "desmonta y guarda bajo techo")
	roof.position.x = 20
	await tree.physics_frame
	await tree.physics_frame
	p.riding.mount(&"caballo")
	ok(p.riding.active(), "monta otra vez afuera")
	GameSession.set_in_combat(true)
	p.riding.check_shelter(0.2)
	ok(p.riding.active(), "ser detectado no desmonta")
	var h := HitInfo.make(null, 1.0, &"arcano", [])
	h.dodgeable = false
	h.can_crit = false
	p.combatant.add_shield(1.0)
	p.combatant.receive(h)
	ok(p.riding.active(), "un golpe absorbido no desmonta")
	p.combatant.receive(h)
	ok(not p.riding.active() and not is_instance_valid(p.riding.actor), "daño real desmonta y guarda")
	GameSession.set_in_combat(false)

func test_river_does_not_accelerate() -> void:
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20, 1, 20)
	shape.shape = box
	ground.add_child(shape)
	ground.position.y = -0.5
	tree.root.add_child(ground)
	_nodes.append(ground)
	var p := _player()
	p.current_drift = Vector3.RIGHT * 1.2
	for i in 60:
		await tree.physics_frame
	ok(p.is_on_floor(), "apoyado")
	ok(p.position.x > 0.5, "la corriente lo lleva")
	ok(Vector2(p.velocity.x, p.velocity.z).length() <= 0.1, "sin acelerar: %s" % p.velocity)
