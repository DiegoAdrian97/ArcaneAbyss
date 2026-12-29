extends BossCustodio

var pulse := 0.0
var core: Destructible
var plates: Array[StaticBody3D] = []
var orbit: Node3D

func _ready() -> void:
	super()
	intro_line = "La última luz también se apaga."
	phase_lines = {2: "Rompé el núcleo violeta antes de la descarga.", 3: "Las plataformas ceden. Bajá al suelo.", 4: "Último eclipse. Buscá cobertura."}
	orbit = Node3D.new()
	model.add_child(orbit)
	orbit.position.y = 2.7
	for i in 9:
		var star := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.13
		mesh.height = 0.26
		mesh.radial_segments = 8
		mesh.rings = 4
		mesh.material = EnemyFx.glow_material(Color("ad6bff"), 4.0, 1.0)
		star.mesh = mesh
		star.position = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 9.0) * 1.6
		orbit.add_child(star)

func _block(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	body.add_child(Props.box(size, color, Vector3.ZERO))
	get_parent().add_child(body)
	body.global_position = pos + Vector3.UP * size.y * 0.5
	keep(body)
	return body

func start_fight(c: Combatant) -> void:
	if fighting or is_dead():
		return
	super(c)
	for i in 4:
		var a := i * PI * 0.5
		_block(arena_point(a, 4.5), Vector3(1.6, 4, 1.6), Color("3c3459"))
		plates.append(_block(arena_point(a + PI * 0.25, 5.0), Vector3(3.0, 0.55, 3.0), Color("675497")))
	pulse = 12.0

func on_phase(p: int) -> void:
	orbit.scale = Vector3.ONE * (1.0 + 0.15 * p)
	pulse = 5.0
	if p == 2:
		var crystal := Props.box(Vector3(1,1,1), Color("b835ff"), Vector3.UP)
		crystal.add_child(Props.light(Color("bf59ff"), 3, 4, Vector3.ZERO))
		core = Destructible.create(get_parent(), arena_point(PI * 0.25, 2.4), 60, level, 0.7, 1.8, crystal)
		core.destroyed.connect(_break_core)
		keep(core)
	if p == 3:
		for plate in plates:
			EnemyFx.burst(self, plate.global_position, Color("f86c36"), 20, 2.0)
			keep(Hazard.spawn(self, combatant, plate.global_position, {"radius": 2.1, "delay": 2.0, "damage": attack_damage({}), "element": &"arcano"}))
			var fall := plate.create_tween()
			fall.tween_interval(2.0)
			fall.tween_property(plate, "position:y", plate.position.y - 3.0, 0.45)
			fall.tween_callback(plate.queue_free)
		plates.clear()

func _break_core(_part: Destructible) -> void:
	core = null
	pulse = 13.0
	open_window(4.0)

func boss_tick(delta: float) -> void:
	orbit.rotate_y(delta * phase)
	orbit.rotation.z = sin(combatant.clock) * 0.24
	var before := pulse
	pulse -= delta
	if before > 4.0 and pulse <= 4.0:
		EventBus.subtitle.emit(display_name, "¡Pulso estelar! Ocultate detrás de un pilar.", 4.0)
		EnemyFx.burst(self, combatant.aim_point(), Color("ad6bff"), 45, 4.0)
	if pulse <= 0.0:
		pulse = 15.0 - phase
		if EnemyFx.clear_line(get_world_3d(), combatant.aim_point(), target.aim_point()):
			target.receive(HitInfo.make(combatant, attack_damage({}) * (3.0 if is_instance_valid(core) else 2.0), &"arcano", [&"hechizo"]))
		else:
			open_window(2.5)

func cleanup() -> void:
	plates.clear()
	core = null
	orbit.scale = Vector3.ONE
	super()
