class_name ExpeditionGate
extends Interactable
## Umbral del Abismo: la UI "expedicion" elige estrato, profundidad y modificadores y llama a begin().

func _setup() -> void:
	prompt = "Preparar expedición"
	use_sound = &"portal_abrir"
	use_size = Vector3(2.0, 1.8, 2.0)
	add_child(Props.model("umbral", Vector3(1.4, 0.3, 1.4), Color(0.3, 0.2, 0.4)))
	add_child(Props.light(Color(0.7, 0.3, 0.9), 2.0, 8.0, Vector3(0, 1.5, 0)))

func _use(_player: Node) -> bool:
	UiManager.open(&"expedicion", {"portal": self, "estratos": Database.all(&"stratum"),
		"modificadores": Database.all(&"modifier"), "profundidad_max": GameSession.world.max_depth + 1})
	return true

func begin(stratum: StringName, depth: int, modifiers: Array) -> void:
	UiManager.close()
	Portal.router.call(&"dungeon", Expedition.start(stratum, depth, modifiers), &"inicio")
