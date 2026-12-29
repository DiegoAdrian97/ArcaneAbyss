extends BossCustodio
## El Devorador de Estrellas: cuerpo propio por código, núcleo que hay que romper y plataformas que ceden.

var core: Destructible
var plates: Array[StaticBody3D] = []
var form: DevoradorBody

func _ready() -> void:
	super()
	intro_line = "La última luz también se apaga."
	phase_lines = {2: "Rompé el núcleo violeta antes de la descarga.", 3: "Las plataformas ceden. Bajá al suelo.", 4: "Último eclipse."}
	for m in EnemyFx.meshes(model):
		m.visible = false # el modelo prestado solo aporta los tiempos de animación
	form = DevoradorBody.new()
	add_child(form)
	form.set_overlay(overlay)

func make_body() -> BossBody:
	return null

## Plataforma de piedra facetada, sólida: se puede subir.
func _platform(pos: Vector3) -> StaticBody3D:
	var block := StaticBody3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 1.6
	shape.height = 0.55
	var collider := CollisionShape3D.new()
	collider.shape = shape
	block.add_child(collider)
	block.add_child(BossKit.taper(1.85, 1.6, 0.55, BossKit.stone()))
	get_parent().add_child(block)
	block.global_position = pos + Vector3.UP * 0.275
	keep(block)
	return block

func start_fight(c: Combatant) -> void:
	if fighting or is_dead():
		return
	super(c)
	form.enter()
	for i in 4:
		plates.append(_platform(arena_point(i * PI * 0.5 + PI * 0.25, 5.0)))

func on_phase(p: int) -> void:
	form.set_phase(p)
	if p == 2:
		start_ritual()
		core = devices[0]
		_move_left = MOVE_EVERY
		_move_turn = 1
	if p == 3:
		for plate in plates:
			EnemyFx.burst(self, plate.global_position, Color("f86c36"), 20, 2.0)
			add_strike(plate.global_position, 2.1, 2.0)
			var fall := plate.create_tween()
			fall.tween_interval(2.0)
			fall.tween_property(plate, "position:y", plate.position.y - 3.0, 0.45)
			fall.tween_callback(plate.queue_free)
		plates.clear()

func cleanup() -> void:
	plates.clear()
	core = null
	super()

func reset_fight() -> void:
	var was := fighting and not is_dead()
	super()
	if was:
		form.set_phase(1)

func _on_died(hit: HitInfo) -> void:
	super(hit)
	form.die()
