class_name Fracture
extends Interactable
## Grieta de misión: tocarla entrega runas. No se puede con enemigos cerca.

@export var runes: Array[StringName] = [&"fuego", &"proyectil"]
@export var essence: int = 3
@export var clear_radius: float = 12.0

var _rift: Node3D

func _setup() -> void:
	prompt = "Tocar la fractura"
	use_sound = &"runa_nueva"
	use_size = Vector3(1.4, 2.6, 1.4)
	_rift = Node3D.new()
	for i in 4:
		var s := Props.box(Vector3(0.1, 0.9 - i * 0.12, 0.1), Color(0.95, 0.2, 0.8), Vector3((i % 2) * 0.22 - 0.1, 0.9 + i * 0.35, 0), 4.0)
		s.rotation.z = 0.5 if i % 2 == 0 else -0.6
		_rift.add_child(s)
	add_child(_rift)
	add_child(Props.light(Color(0.9, 0.2, 0.8), 2.0, 8.0, Vector3(0, 1.5, 0)))
	enabled = not is_done()
	if is_done():
		_rift.scale = Vector3.ONE * 0.4

func _use(_player: Node) -> bool:
	if is_done():
		return false
	if is_inside_tree() and not MagicUtil.hostiles(Combatant.Faction.PLAYER, global_position, clear_radius) \
			.filter(func(c: Combatant) -> bool: return c.body() is Enemy).is_empty():
		say("La fractura se resiste: todavía hay algo cerca.", &"mal")
		return false
	mark_done()
	enabled = false
	for r in runes:
		GameSession.unlock_rune(r)
	GameSession.add_resource(&"esencia", essence)
	EventBus.screen_flash.emit(Color(0.9, 0.2, 0.8), 0.6)
	EventBus.screen_shake.emit(0.5, 0.6)
	vfx(Color(0.95, 0.3, 0.85), 60, 1.5)
	_rift.scale = Vector3.ONE * 0.4
	return true
