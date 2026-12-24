class_name Portal
extends Interactable
## region: viaja · cripta: entra a la mazmorra · salida: extrae de la expedición.

@export_enum("region", "cripta", "salida") var kind: String = "region"
@export var target: StringName = &"valle"
@export var target_entry: StringName = &"inicio"
@export var unlock_flag: StringName
@export var locked_text: String = "El camino todavía está cerrado."

## Los tests la reemplazan para no cambiar de escena.
static var router: Callable = func(kind_: StringName, id: Variant, entry: StringName) -> void:
	if kind_ == &"dungeon":
		SceneRouter.goto_dungeon(id)
	else:
		SceneRouter.goto_region(id, entry)

func _setup() -> void:
	use_sound = &"portal_abrir"
	use_size = Vector3(2.4, 3.0, 1.2)
	prompt = {"region": "Viajar", "cripta": "Entrar a la cripta", "salida": "Regresar con el botín"}[kind]
	var color := Color(0.75, 0.25, 0.85) if kind != "region" else Color(0.3, 0.7, 1.0)
	for x: float in [-1.0, 1.0]:
		add_child(Props.box(Vector3(0.35, 3.0, 0.35), Color(0.25, 0.23, 0.27), Vector3(x, 1.5, 0)))
	add_child(Props.box(Vector3(1.65, 2.7, 0.04), Color(color, 0.45), Vector3(0, 1.35, 0), 1.6))
	add_child(Props.light(color, 1.5, 6.0, Vector3(0, 1.6, 0.5)))

func is_unlocked() -> bool:
	return unlock_flag == &"" or bool(GameSession.flag(unlock_flag, false))

func _use(_player: Node) -> bool:
	if not is_unlocked():
		say(locked_text, &"mal")
		return false
	if GameSession.in_combat:
		say("No podés cruzar en pleno combate.", &"mal")
		return false
	match kind:
		"region":
			SaveService.autosave()
			router.call(&"region", target, target_entry)
		"cripta":
			router.call(&"dungeon", Expedition.start(&"", 1, [], -1, &"cripta"), &"inicio")
		"salida":
			Expedition.extract()
			router.call(&"region", target, target_entry)
	return true
