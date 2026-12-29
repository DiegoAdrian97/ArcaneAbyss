class_name RuneVane
extends Interactable
## Secret: the tower weathervane hands out the lightning rune, but only during a storm.


func _setup() -> void:
	prompt = "Tocar la veleta"
	use_sound = &"runa_nueva"
	use_size = Vector3(0.9, 2.6, 0.9)
	add_child(Props.box(Vector3(0.08, 2.4, 0.08), Color(0.2, 0.2, 0.23), Vector3(0, 1.2, 0)))
	add_child(Props.box(Vector3(0.9, 0.16, 0.04), Color(0.45, 0.33, 0.18), Vector3(0.1, 2.3, 0)))
	EventBus.weather_changed.connect(func(_id: StringName) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	enabled = GameSession.world.forecast == &"tormenta" and not is_done()


func _use(_player: Node) -> bool:
	if is_done():
		return false
	mark_done()
	enabled = false
	GameSession.unlock_rune(&"electricidad")
	vfx(Color(0.65, 0.4, 1.0), 50, 2.2)
	return true
