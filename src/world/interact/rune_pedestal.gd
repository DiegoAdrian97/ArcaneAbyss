class_name RunePedestal
extends Interactable
## Entrega una runa una sola vez.

@export var rune: StringName = &"hielo"
@export var required_flag: StringName
var _gem: Node3D

func _setup() -> void:
	prompt = "Tomar la runa"
	use_sound = &"runa_nueva"
	add_child(Props.solid(Vector3(0.6, 0.9, 0.6)))
	add_child(Props.model("pedestal", Vector3(0.6, 0.9, 0.6), Color(0.4, 0.4, 0.44)))
	_gem = Props.box(Vector3(0.22, 0.3, 0.22), EnemyFx.color(rune), Vector3(0, 1.15, 0), 3.0)
	add_child(_gem)
	enabled = not is_done()
	if is_done():
		_gem.visible = false

func _use(_player: Node) -> bool:
	if is_done():
		return false
	if required_flag != &"" and not GameSession.flag(required_flag, false):
		say("Un sello protege la runa.", &"mal")
		return false
	mark_done()
	enabled = false
	_gem.visible = false
	GameSession.unlock_rune(rune)
	vfx(EnemyFx.color(rune), 40, 1.2)
	return true
