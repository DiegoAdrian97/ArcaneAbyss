class_name Stash
extends Interactable
## Baúl personal (CharacterState.stash).

func _setup() -> void:
	prompt = "Abrir el baúl"
	use_sound = &"cofre_abrir"
	add_child(Props.solid(Vector3(1.0, 0.7, 0.6)))
	add_child(Props.model("baul", Vector3(1.0, 0.7, 0.6), Color(0.32, 0.18, 0.1)))

func _use(_player: Node) -> bool:
	UiManager.open(&"baul")
	vfx(Color(0.8, 0.6, 0.3), 6, 0.8)
	return true
