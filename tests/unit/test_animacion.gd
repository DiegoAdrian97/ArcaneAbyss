extends "res://tests/test_case.gd"

const CLASSES := ["Guerrero", "Asesino", "Ninja", "Arcano", "Mentalista", "Druida"]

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

func test_each_class_has_stance_and_style() -> void:
	var seen := {}
	for role: String in CLASSES:
		ok(ViewmodelPoses.STANCE.has(role), "guardia de " + role)
		ok(PlayerBody.ESTILO.has(role), "estilo de cuerpo de " + role)
		seen[str(ViewmodelPoses.STANCE[role])] = true
	eq(seen.size(), 6, "las seis guardias son distintas")

func test_clips_exist_and_are_called() -> void:
	var source := ""
	for path: String in ["viewmodel", "interactor", "combat_controller"]:
		source += FileAccess.get_file_as_string("res://src/player/%s.gd" % path)
	for clip: String in ["pickup", "unequip", "equip", "door", "chest_open", "vault", "land", "drink"]:
		ok(not ViewmodelPoses.lookup(StringName(clip)).is_empty(), "existe " + clip)
		ok(source.contains("&\"%s\"" % clip), "alguien llama a " + clip)

func test_hit_pause_is_only_visual() -> void:
	var p := _player("Guerrero")
	var vm := p.viewmodel
	vm.play(&"slash_1", 0.5)
	vm._process(0.05)
	var t := vm.arms[0].t
	EventBus.hit_stop.emit(85)
	vm._process(0.04)
	eq(vm.arms[0].t, t, "la animación queda clavada")
	eq(Engine.time_scale, 1.0, "el juego no se frena")
	vm._process(0.06)
	vm._process(0.05)
	ok(vm.arms[0].t > t, "y después sigue")
	ok(p.combat.impact_ms(false) >= 40 and p.combat.impact_ms(true) <= 90, "40 a 90 ms")

func test_dodge_cancel_leaves_clean() -> void:
	var p := _player("Guerrero")
	p.combat._start_swing(0)
	p.viewmodel.hit_stop(90)
	p.combat.cancel()
	eq(p.combat.action, &"", "sin acción")
	eq(p.viewmodel._freeze, 0.0, "sin pausa pendiente")
	for arm in p.viewmodel.arms:
		eq(arm.clip, &"", "brazo libre")

func test_empty_hands_rest_low() -> void:
	var p := _player("Guerrero")
	var vm := p.viewmodel
	vm._kind = &""
	var low: float = vm._base(vm.arms[0])[0].y
	vm._ready_up = 1.0
	ok(vm._base(vm.arms[0])[0].y - low > 0.2, "en calma las manos casi no se ven")

func test_nothing_opaque_close_to_the_eye() -> void:
	for name: String in ["particle.gdshaderinc", "flare.gdshader", "ribbon.gdshader", "flame.gdshader", "orb.gdshader"]:
		ok(FileAccess.get_file_as_string("res://assets/shaders/vfx/" + name).contains("near_fade(-VERTEX.z)"), name + " se desvanece")
	var m := EnemyFx.fade_near(StandardMaterial3D.new())
	ok(m.distance_fade_min_distance >= 0.6, "partículas sueltas: desde 0,6 m")
	# El Q del Guerrero no junta orbe en la palma ni tira esferas desde la mano del cuerpo.
	var p := _player("Guerrero")
	p.body.first_person = true
	var spec := SpellSpec.new()
	spec.role = "Guerrero"
	spec.physical = true
	ok(SpellVfx.overcharge_glow(spec, p) == null, "sin orbe blanco")
	var before := tree.root.find_children("*", "CPUParticles3D", true, false).size()
	p.body.technique(spec)
	eq(tree.root.find_children("*", "CPUParticles3D", true, false).size(), before, "sin esferas pegadas a la cámara")

func test_surfaces_and_debris() -> void:
	for pair: Array in [["esbirro_oseo", &"hueso"], ["coloso_prismatico", &"cristal"], ["guardian", &"piedra"], ["guardian_musgo", &"planta"], ["bandolero", &"carne"]]:
		eq(EnemyFx.surface_of_def(Database.get_def(&"enemy", StringName(pair[0])) as EnemyDefinition), pair[1], pair[0])
	var at := Node3D.new()
	tree.root.add_child(at)
	_nodes.append(at)
	for i in 8:
		EnemyFx.shatter(at, &"hueso", Vector3.FORWARD)
	var chunks := tree.get_nodes_in_group(&"escombros")
	ok(chunks.size() > 0 and chunks.size() <= EnemyFx.CHUNKS_MAX, "hay trozos y con tope: %d" % chunks.size())
	for c: Node in chunks:
		c.free()
	eq(EnemyFx.shatter(at, &"carne", Vector3.FORWARD), 0, "la carne no se desarma")

func test_remains_per_element() -> void:
	for element: StringName in [&"fuego", &"hielo", &"electricidad", &"veneno", &"gravedad", &"oscuridad", &"zarza", &"sangre"]:
		var n := SpellVfx.Art.remains(element, Vector3.ZERO, 1.0)
		ok(n != null and n.get_child_count() > 0, "restos de " + element)
		if n:
			for i in 30:
				n.advance(0.08)
			_nodes.append(n)
