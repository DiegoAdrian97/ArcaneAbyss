extends "res://tests/test_case.gd"
## Cuerpo, animación y monturas: la lógica de lo que se agregó.

func _player(role: String) -> Player:
	GameSession.character.hero_class = role
	var floor_body := StaticBody3D.new()
	floor_body.add_child(Props.shape(Vector3(20, 1, 20), Vector3(0, -0.5, 0)))
	tree.root.add_child(floor_body)
	_nodes.append(floor_body)
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	p.process_mode = Node.PROCESS_MODE_DISABLED
	return p

func test_thresholds() -> void:
	ok(not Player.turning(0.5, false) and Player.turning(0.9, false), "los pies giran pasado el límite")
	ok(Player.turning(0.3, true) and not Player.turning(0.01, true), "y siguen hasta quedar de frente")
	ok(Riding.brakes_hard(6.0, 0.0, 6.6) and not Riding.brakes_hard(2.0, 0.0, 6.6), "patina solo si venía a la carrera")
	ok(Viewmodel.wall_fold(2.0) == 0.0 and Viewmodel.wall_fold(0.4) == 1.0, "el arma se repliega contra la pared")
	ok(MountActor.heels(8.0, false) and not MountActor.heels(3.5, false) and not MountActor.heels(30.0, true), "te sigue de cerca")
	eq(MountActor.rest_after(2), &"lie", "se sacude, se rasca y se echa")

func test_each_class_runs_and_steps_its_own_way() -> void:
	var seen := {}
	for role: String in ["Guerrero", "Asesino", "Ninja", "Arcano", "Mentalista", "Druida"]:
		ok(Viewmodel.CARRERA.has(role) and PlayerBody.BRAZOS_AL_CORRER.has(role) and Player.PESO.has(role), role)
		seen[str(Viewmodel.CARRERA[role])] = true
	eq(seen.size(), 6, "seis carreras distintas")

func test_sheathe_and_draw() -> void:
	var p := _player("Guerrero")
	var vm := p.viewmodel
	var blade := Node3D.new()
	vm.arms[0].hand.add_child(blade)
	vm.arms[0].weapon = blade
	vm.sheathe()
	for i in 12:
		vm._process(0.05)
	ok(vm.sheathed and p.body.sheathed and not blade.visible, "guardada")
	var cmd := PlayerCommand.new()
	cmd.buttons = PlayerCommand.ATTACK
	p.apply_command(cmd, 0.016)
	ok(not vm.sheathed and not p.body.sheathed, "atacar la saca")

func test_calm_sheathes_by_itself() -> void:
	var p := _player("Guerrero")
	var vm := p.viewmodel
	var blade := Node3D.new()
	vm.arms[0].hand.add_child(blade)
	vm.arms[0].weapon = blade
	vm.visible = true
	vm._calm = Viewmodel.SHEATHE_AFTER
	for i in 12:
		vm._process(0.05)
	ok(vm.sheathed, "en calma se guarda sola")

func test_flask_is_put_away_and_power_leaves_you_spent() -> void:
	var p := _player("Arcano")
	var vm := p.viewmodel
	vm.play(&"drink", 0.4)
	ok(vm._prop != null, "frasco en la mano")
	for i in 14:
		vm._process(0.05)
	ok(vm._prop == null, "y después se guarda")
	vm.play(&"ultimate", 0.2)
	for i in 14:
		vm._process(0.05)
	ok(vm.spent() > 0.5, "queda agitado")

func test_mount_poses_move_bones_and_let_go() -> void:
	for id: StringName in Mounts.IDS:
		var look := MountLook.make(id)
		tree.root.add_child(look)
		_nodes.append(look)
		look.anim.play(&"idle")
		look.anim.seek(0.0, true)
		look.anim.pause()
		var s := look._bones()
		var paw := s.find_bone("paw_fl")
		var rest := s.get_bone_global_pose(paw).origin
		look.act(&"lie", 5.0)
		for i in 30:
			look._process(0.05)
		var down := s.get_bone_global_pose(paw).origin.y + (look.get_child(0) as Node3D).position.y
		var sunk := -(look.get_child(0) as Node3D).position.y
		ok(down > -0.3 and down < 0.55 and sunk > 0.3, "%s echado apoya las patas (%.2f, baja %.2f)" % [id, down, sunk])
		look.act(&"")
		for i in 30:
			look._process(0.05)
		ok(s.get_bone_global_pose(paw).origin.distance_to(rest) < 0.02, "vuelve a pararse")

func test_petting_alternates_with_food() -> void:
	var p := _player("Druida")
	var a := MountActor.new()
	a.id = &"caballo"
	a.player = p
	a.look = MountLook.make(&"caballo")
	a.add_child(a.look)
	tree.root.add_child(a)
	_nodes.append(a)
	a._handles()
	a.tend()
	eq(a.look.acting(), &"nuzzle", "caricia")
	ok(a._head.prompt.begins_with("Darle"), "después se le da de comer")
	eq(Interactor.gesture_for(a._head), &"door", "la mano se estira")
	a.tend()
	eq(a.look.acting(), &"eat", "come")
