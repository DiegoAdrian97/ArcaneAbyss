class_name Bed
extends Interactable
## Dormir: pasa a la próxima mañana (8 h) o al anochecer (20 h), cura y guarda.

func _setup() -> void:
	prompt = "Dormir"
	use_sound = &"santuario_descanso"
	use_size = Vector3(1.4, 1.0, 2.2)
	add_child(Props.solid(Vector3(1.0, 0.5, 2.0)))
	add_child(Props.model("cama", Vector3(1.0, 0.5, 2.0), Color(0.45, 0.14, 0.14)))

func _use(_player: Node) -> bool:
	if GameSession.in_combat:
		return false
	var w := GameSession.world
	var target := 20.0 if w.hour >= 6.0 and w.hour < 18.0 else 8.0
	if target <= w.hour:
		w.day += 1
	w.hour = target
	EventBus.hour_changed.emit(w.hour)
	var c := GameSession.player_combatant()
	if c:
		c.refill()
	EventBus.screen_flash.emit(Color.BLACK, 1.0)
	vfx(Color(0.6, 0.7, 1.0), 8, 0.8)
	SaveService.autosave()
	return true
