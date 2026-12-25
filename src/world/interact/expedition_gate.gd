class_name ExpeditionGate
extends Interactable
## Umbral del Abismo: la UI "expedicion" elige estrato, profundidad y modificadores y llama a begin().

@export var unlock_flag: StringName
@export var locked_text := "Todavía no baja."
@export var bare := false ## El lugar ya tiene su propia forma (la plataforma del pozo).

func _setup() -> void:
	prompt = "Preparar expedición"
	use_sound = &"portal_abrir"
	use_size = Vector3(2.0, 1.8, 2.0)
	if bare:
		use_size = Vector3(4.0, 2.2, 4.0)
	else:
		add_child(Props.model("umbral", Vector3(1.4, 0.3, 1.4), Color(0.3, 0.2, 0.4)))
	add_child(Props.light(Color(0.7, 0.3, 0.9), 2.0, 8.0, Vector3(0, 1.5, 0)))

## Hasta que la historia abra el Abismo, el ascensor llega solo al primer estrato.
static func open_strata() -> Array:
	return Database.all(&"stratum").filter(func(s: StratumDefinition) -> bool: return s.index <= 1 or bool(GameSession.flag(&"portal_abismo", false)))

func _use(_player: Node) -> bool:
	if unlock_flag != &"" and not GameSession.flag(unlock_flag, false):
		say(locked_text, &"mal")
		return false
	UiManager.open(&"expedicion", {"portal": self, "estratos": open_strata(),
		"modificadores": Database.all(&"modifier"), "profundidad_max": GameSession.world.max_depth + 1})
	return true

func begin(stratum: StringName, depth: int, modifiers: Array) -> void:
	UiManager.close()
	Portal.router.call(&"dungeon", Expedition.start(stratum, depth, modifiers), &"inicio")
