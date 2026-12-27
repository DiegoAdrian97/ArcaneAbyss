class_name ElementTable
extends Interactable
## Los frascos de la abuela de Ysra: un elemento en cada uno. Se presta para tirarlo contra el muñeco y se devuelve solo.
## La pantalla `elementos` explica cada uno; acá está lo que pasa en el mundo.

const REACH := 16.0 ## más lejos que esto, lo prestado se devuelve
const PAUSE := 2.2 ## se ve el efecto en el muñeco antes de que vuelva el cartel
const HITS := {&"hielo": 3} ## el frío se junta: al tercero, congela
const QUEST := &"m2_fractura"

var lent: StringName = &""
var _hits := 0
var _left := 0.0
var _shown: StringName = &""

static func flag(element: StringName) -> StringName:
	return StringName("probado_" + element)

static func tried(element: StringName) -> bool:
	return bool(GameSession.flag(flag(element), false))

## El primero sin probar; &"" si ya están todos.
static func next() -> StringName:
	for e in SpellFactory.ELEMENTS:
		if not tried(e):
			return e
	return &""

static func hits(element: StringName) -> int:
	return int(HITS.get(element, 1))

func _setup() -> void:
	prompt = "Probar los elementos"
	use_size = Vector3(1.5, 1.4, 0.9)
	add_child(Props.model("mesa", Vector3(1.4, 0.8, 0.7), Color(0.42, 0.3, 0.2)))
	add_child(Props.solid(Vector3(1.4, 0.85, 0.7)))
	for i in SpellFactory.ELEMENTS.size():
		var rune := Database.get_def(&"rune", SpellFactory.ELEMENTS[i]) as RuneDefinition
		var x := -0.5 + i * 0.2
		var flask := MeshInstance3D.new()
		flask.mesh = Props.drum(0.028, 0.055, 0.15)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = rune.color.darkened(0.35)
		glass.roughness = 0.12
		glass.emission_enabled = true
		glass.emission = rune.color
		glass.emission_energy_multiplier = 0.7
		flask.material_override = glass
		flask.position = Vector3(x, 0.93, 0.06 * (1 if i % 2 else -1))
		add_child(flask)
		Props.part(self, Props.drum(0.017, 0.02, 0.04), "madera_viga", flask.position + Vector3.UP * 0.09)
	EventBus.quest_updated.connect(func(_i: StringName) -> void: _refresh())
	EventBus.quest_completed.connect(func(_i: StringName) -> void: _refresh())
	EventBus.actor_damaged.connect(_on_damaged)
	_refresh()

## Antes de tener el primer hechizo son frascos y nada más.
func _refresh() -> void:
	var step := QuestService.current_step(QUEST)
	enabled = QuestService.state(QUEST) == &"completada" or (step != null and step.id in [&"elementos", &"informar"])

func _use(_player: Node) -> bool:
	give_back()
	UiManager.open(&"elementos", {"mesa": self})
	return true

func lend(element: StringName) -> void:
	var p := GameSession.player as Player
	if not is_instance_valid(p):
		return
	lent = element
	_hits = 0
	_left = 0.0
	p.combat.loan = element
	EventBus.loadout_changed.emit()
	var n := hits(element)
	say("%s prestado: tiralo contra el muñeco con %s%s." % [(Database.get_def(&"rune", element) as RuneDefinition).display_name,
		UiKit.key_label(&"habilidad_q"), "" if n == 1 else ", %d veces seguidas" % n], &"bien")

func give_back() -> void:
	lent = &""
	_left = 0.0
	var p := GameSession.player as Player
	if is_instance_valid(p) and p.combat.loan != &"":
		p.combat.loan = &""
		EventBus.loadout_changed.emit()

func _exit_tree() -> void:
	give_back()

func _on_damaged(target: Combatant, hit: HitInfo, _r: HitResult) -> void:
	if lent == &"" or _left > 0.0 or not target.has_meta(&"practica") or hit.element != lent or hit.tags.has(&"dot"):
		return
	_hits += 1
	if _hits < hits(lent):
		return
	_shown = lent
	_left = PAUSE
	var fresh := not tried(lent)
	GameSession.set_flag(flag(lent), true)
	if fresh:
		QuestService.notify(&"tutorial_action", &"elemento")

## Ya los conoce todos, o no tiene ganas.
func skip() -> void:
	give_back()
	for e in SpellFactory.ELEMENTS:
		if not tried(e):
			GameSession.set_flag(flag(e), true)
			QuestService.notify(&"tutorial_action", &"elemento")

func _process(delta: float) -> void:
	if lent == &"":
		return
	var p := GameSession.player as Player
	if not is_instance_valid(p) or p.global_position.distance_to(global_position) > REACH:
		give_back()
		say("El frasco queda en la mesa de Ysra.")
		return
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			give_back()
			if not UiManager.is_open():
				UiManager.open(&"elementos", {"mesa": self, "probado": _shown})
