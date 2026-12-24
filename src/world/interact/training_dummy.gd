class_name TrainingDummy
extends Interactable
## Muñeco de práctica: recibe armas y hechizos, nunca muere y muestra el daño.

var last_damage := 0.0
var _label: Label3D

func _setup() -> void:
	prompt = "Mirar el muñeco"
	use_size = Vector3.ZERO
	enabled = false
	# Bando enemigo para que los hechizos lo alcancen.
	var c := add_hittable(Vector3(0.5, 1.7, 0.5), Combatant.Faction.ENEMY, 1000000.0)
	c.body().add_child(Props.model("muneco", Vector3(0.45, 1.6, 0.35), Color(0.6, 0.48, 0.25)))
	_label = Props.label("", Color.WHITE, Vector3(0, 2.1, 0))
	add_child(_label)
	c.damaged.connect(func(h: HitInfo, r: HitResult) -> void:
		c.health = c.max_health()
		last_damage = r.final
		_label.text = str(roundi(r.final))
		sound(&"impacto_piedra")
		vfx(Color(0.8, 0.7, 0.4), 6, 1.2)
		if not h.tags.has(&"dot"):
			QuestService.notify(&"tutorial_action", &"golpear_muneco"))
