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

## Hasta que la historia mande más abajo, el ascensor llega solo al primer estrato.
static func open_strata() -> Array:
	return Database.all(&"stratum").filter(func(s: StratumDefinition) -> bool: return s.index <= 1 or QuestService.state(&"m10_descenso") != &"")

func _use(_player: Node) -> bool:
	# La historia principal no puede quedar esperando la misión secundaria que lo repara.
	if unlock_flag != &"" and not GameSession.flag(unlock_flag, false) and QuestService.state(&"m10_descenso") == &"":
		say(locked_text, &"mal")
		return false
	if bare and Region.id_of(self) == &"ciudad":
		SaveService.autosave()
		Portal.router.call(&"region", &"abismo", &"ciudad")
		return true
	UiManager.open(&"expedicion", {"portal": self, "estratos": open_strata(),
		"modificadores": Database.all(&"modifier"), "profundidad_max": GameSession.world.max_depth + 1})
	return true

func begin(stratum: StringName, depth: int, modifiers: Array, rank := 0, ritual := 0, tower := false) -> void:
	if tower:
		if GameSession.character.level < 100:
			return
		rank = 3
		ritual = 0
	if ritual < 0 or ritual >= Expedition.RITUALS.size():
		return
	if ritual > 0 and not GameSession.spend_resources({&"fragmento_runa": 3} if ritual == 1 else {&"esencia": 8}):
		say("Necesitás tres fragmentos de runa." if ritual == 1 else "Necesitás ocho esencias.", &"mal")
		return
	UiManager.close()
	var params := Expedition.start(stratum, depth, modifiers, -1, &"", rank, ritual > 0, tower)
	GameSession.world.expedition[&"ritual"] = Expedition.RITUALS[ritual]
	params[&"ritual"] = Expedition.RITUALS[ritual]
	Portal.router.call(&"dungeon", params, &"inicio")
