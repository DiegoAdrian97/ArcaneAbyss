class_name Breakable
extends Interactable
## Urna o caja: se rompe de un golpe (o con F) y suelta algo a veces.

@export_enum("urna", "caja") var kind: String = "urna"
@export var level: int = 1

func _setup() -> void:
	prompt = "Romper"
	use_sound = &"romper_urna"
	use_size = Vector3(0.8, 0.9, 0.8)
	enabled = not is_done()
	visible = not is_done()
	if is_done():
		use_size = Vector3.ZERO
		return
	var c := add_hittable(Vector3(0.55, 0.75, 0.55), Combatant.Faction.NEUTRAL, 1.0)
	c.died.connect(func(_h: HitInfo) -> void:
		sound(use_sound)
		_break.call_deferred())
	c.body().add_child(Props.model("barril" if kind == "caja" else "urna", Vector3(0.55, 0.75, 0.55), Color(0.5, 0.32, 0.22)))

func _use(_player: Node) -> bool:
	if is_done():
		return false
	_break()
	return true

func _break() -> void:
	if is_done():
		return
	mark_done()
	enabled = false
	vfx(Color(0.6, 0.45, 0.3), 30, 0.4)
	for child in get_children():
		if child is StaticBody3D:
			child.queue_free()
	visible = false
	var rng := LootService.seeded(hash([uid, GameSession.world.day]))
	if rng.randf() < 0.55:
		var res := {&"oro": roundi(rng.randi_range(1, 4) * Formulas.price_level_mult(level))}
		if rng.randf() < 0.25:
			res[&"hierba"] = 1
		World.spill(get_parent(), position + Vector3(0, 0.4, 0), {"items": [], "resources": res})
