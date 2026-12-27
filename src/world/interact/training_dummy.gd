class_name TrainingDummy
extends Interactable
## Muñeco de práctica: recibe armas y hechizos, nunca muere y muestra el daño.

var last_damage := 0.0
var _label: Label3D
var _combatant: Combatant
var _swing := 1.0

func _setup() -> void:
	prompt = "Mirar el muñeco"
	use_size = Vector3.ZERO
	enabled = false
	# Bando enemigo para que los hechizos lo alcancen.
	var c := add_hittable(Vector3(0.5, 1.7, 0.5), Combatant.Faction.ENEMY, 1000000.0)
	_combatant = c
	c.set_meta(&"practica", true) # practicar no es pelear
	c.body().add_child(Props.model("muneco", Vector3(0.45, 1.6, 0.35), Color(0.6, 0.48, 0.25)))
	_label = Props.label("", Color.WHITE, Vector3(0, 2.1, 0))
	add_child(_label)
	c.damaged.connect(func(h: HitInfo, r: HitResult) -> void:
		c.health = c.max_health()
		last_damage = r.final
		_label.text = str(roundi(r.final))
		sound(&"impacto_piedra")
		vfx(Color(0.8, 0.7, 0.4), 6, 1.2)
		if h.element == &"gravedad" and is_instance_valid(h.source):
			_tug(c.body(), h.source.world_position())
		if String(uid).ends_with("muneco_practica") and not h.tags.has(&"dot"):
			QuestService.notify(&"tutorial_action", &"golpear_muneco"))

## La gravedad lo arrastra hacia quien la tiró; está atado, así que vuelve.
func _tug(what: Node3D, to: Vector3) -> void:
	var way := (to - global_position).slide(Vector3.UP).normalized() * 0.9
	var t := create_tween()
	t.tween_property(what, ^"global_position", global_position + way, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(what, ^"global_position", global_position, 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

## Paso "bloquear" del tutorial: el muñeco del patio devuelve golpes para poder cubrirse.
func _physics_process(delta: float) -> void:
	if not String(uid).ends_with("muneco_practica"):
		return
	var step := QuestService.current_step(&"m1_despertar")
	var p := GameSession.player as Player
	if step == null or step.id != &"bloquear" or not is_instance_valid(p) \
			or p.global_position.distance_to(global_position) > 3.2:
		_swing = 1.0
		return
	_swing -= delta
	if _swing > 0.0:
		return
	_swing = 2.0
	sound(&"espada_swing_1")
	vfx(Color(1.0, 0.3, 0.2), 10, 1.5)
	if p.combatant.health > 12.0:
		var hit := HitInfo.make(_combatant, 4.0, &"fisico", [&"melee"])
		hit.can_crit = false
		hit.position = global_position + Vector3.UP
		hit.direction = (p.global_position - global_position).slide(Vector3.UP).normalized()
		p.combatant.receive(hit)
