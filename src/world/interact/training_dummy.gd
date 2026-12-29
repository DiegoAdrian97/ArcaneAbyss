class_name TrainingDummy
extends Interactable
## Muñeco de práctica: recibe armas y hechizos, nunca muere y muestra el daño.

var last_damage := 0.0
var _label: Label3D
var _combatant: Combatant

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
			_tug(c.body(), h.source.world_position()))

## La gravedad lo arrastra hacia quien la tiró; está atado, así que vuelve.
func _tug(what: Node3D, to: Vector3) -> void:
	var way := (to - global_position).slide(Vector3.UP).normalized() * 0.9
	var t := create_tween()
	t.tween_property(what, ^"global_position", global_position + way, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(what, ^"global_position", global_position, 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
