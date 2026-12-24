extends UiScreen
## Conversation: speaker, short line revealed fast (skippable), up to 4 options on keys 1-4. The world stays visible.

const SPEED := 90.0

var _def: DialogueDefinition
var _npc: StringName
var _node: Dictionary
var _greeting := ""
var _text: Label
var _options: VBoxContainer
var _shown := 0.0

func _init() -> void:
	dim = 0.0

func setup(d: Dictionary) -> void:
	super(d)
	_npc = StringName(d.get("npc", ""))
	_def = Database.get_def(&"dialogue", StringName(d.get("dialogue", ""))) as DialogueDefinition
	if _def:
		_node = _def.node(StringName(d.get("node", "")))

func _backdrop() -> void:
	# Letterbox only: the NPC stays in view.
	var bars := UiKit.spacer(Vector2.ONE)
	bars.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bars.draw.connect(func() -> void:
		var w := bars.size.x
		var h := bars.size.y
		bars.draw_rect(Rect2(0, 0, w, h * 0.08), UiKit.OBSIDIAN)
		bars.draw_rect(Rect2(0, h * 0.92, w, h * 0.08), UiKit.OBSIDIAN)
		bars.draw_polygon([Vector2(0, h * 0.48), Vector2(w, h * 0.48), Vector2(w, h * 0.92), Vector2(0, h * 0.92)],
			[Color(UiKit.OBSIDIAN, 0.0), Color(UiKit.OBSIDIAN, 0.0), Color(UiKit.OBSIDIAN, 0.92), Color(UiKit.OBSIDIAN, 0.92)]))
	add_child(bars)

func _fill() -> void:
	body.alignment = BoxContainer.ALIGNMENT_END
	if _node.is_empty():
		body.add_child(UiKit.label("No hay nada que decir.", UiKit.BODY, UiKit.ASH, UiKit.italic()))
		return
	var col := UiKit.vbox(6)
	col.custom_minimum_size.x = 1100
	col.size_flags_horizontal = SIZE_SHRINK_CENTER
	body.add_child(col)
	var npc := Database.get_def(&"npc", _npc) as NpcDefinition
	var speaker := String(_node.get("speaker", npc.display_name if npc else ""))
	if speaker != "":
		col.add_child(UiKit.title(speaker, UiKit.H2))
		col.add_child(UiKit.rule(UiKit.BRASS))
	if _greeting == "" and npc and StringName(_node.get("id", "")) == &"inicio":
		_greeting = greet(npc)
	var said := _greeting if StringName(_node.get("id", "")) == &"inicio" and _greeting != "" else String(_node.get("text", ""))
	_text = UiKit.wrap_label(said, UiKit.H3, UiKit.BONE, 1100.0)
	_text.custom_minimum_size.y = UiKit.fs(UiKit.H3) * 3
	_text.visible_characters = int(_shown)
	col.add_child(_text)
	_options = UiKit.vbox(2)
	col.add_child(_options)
	var i := 0
	for o: Dictionary in options():
		i += 1
		var mark := mark_of(o)
		var b := UiKit.button("%d.  %s%s" % [i, mark + "  " if mark != "" else "", o.get("text", "")], pick.bind(o), true)
		b.name = "opcion_%d" % i
		if mark != "":
			for c: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
				b.add_theme_color_override(c, UiKit.BRASS)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_options.add_child(b)
	if i == 0:
		var b := UiKit.button("1.  Seguir.", close, true)
		b.name = "opcion_1"
		_options.add_child(b)
	for q in waiting_on_tutorial():
		var first := Database.get_def(&"quest", &"m1_despertar") as QuestDefinition
		_options.add_child(UiKit.label("(Primero terminá «%s».)" % first.display_name, UiKit.BODY, UiKit.ASH, UiKit.italic()))
		break
	_options.modulate.a = 1.0 if _text.visible_characters < 0 else 0.0
	hint("1–4", "Responder")
	hint("Espacio", "Apurar")

## Options of the current node whose conditions pass; the ones leading to a quest go first.
func options() -> Array:
	var offered := _offered(_node)
	var marked := offered.filter(func(o: Dictionary) -> bool: return mark_of(o) != "")
	return marked + offered.filter(func(o: Dictionary) -> bool: return not marked.has(o))

static func _offered(node: Dictionary) -> Array:
	return node.get("options", []).filter(func(o: Dictionary) -> bool:
		# Una misión que todavía no se puede tomar no se ofrece: elegirla no haría nada.
		return QuestService.check_conditions(o.get("conditions", [])) and o.get("effects", []).all(func(e: Dictionary) -> bool:
			return e.type != "quest_start" or QuestService.can_start(StringName(e.id))))

## "!" lleva (quizá varios menús adentro) a tomar una misión, "?" a avanzar una activa.
func mark_of(option: Dictionary) -> String:
	# Volver al menú actual o al inicial no cuenta como camino.
	var seen := {StringName(_node.get("id", "")): true, _def.start: true}
	var stack: Array = [option]
	var out := ""
	while not stack.is_empty():
		var o: Dictionary = stack.pop_back()
		for e: Dictionary in o.get("effects", []):
			var id := StringName(e.get("id", ""))
			match String(e.type):
				"quest_start":
					return "!"
				"choice":
					var s := QuestService.current_step(id)
					if s and s.type == &"choice":
						out = "?"
				"notify":
					for q: StringName in QuestService.active_quests():
						var s := QuestService.current_step(q)
						if s and s.type == StringName(e.get("value", "")) and s.target == id:
							out = "?"
		var next := StringName(o.get("next", ""))
		if next != &"" and not seen.has(next):
			seen[next] = true
			stack.append_array(_offered(_def.node(next)))
	return out

## Misiones de este NPC a las que solo les falta terminar el tutorial.
func waiting_on_tutorial() -> Array:
	return Database.all(&"quest").filter(func(q: QuestDefinition) -> bool:
		return q.giver == _npc and not q.auto_start and QuestService.state(q.id) == &"" \
			and QuestService.state(&"m1_despertar") != &"completada" and q.prerequisites.has(&"m1_despertar") \
			and q.prerequisites.all(func(p: StringName) -> bool: return p == &"m1_despertar" or QuestService.state(p) == &"completada"))

func pick(o: Dictionary) -> void:
	var was := UiManager.current
	var next := StringName(o.get("next", ""))
	QuestService.apply_effects(o.get("effects", []))
	if UiManager.current != was:
		return # an effect opened another screen; it replaced us
	if next == &"":
		close()
		return
	_node = _def.node(next)
	_shown = 0.0
	rebuild()

func revealing() -> bool:
	return is_instance_valid(_text) and _text.visible_characters >= 0

func skip_reveal() -> void:
	if revealing():
		_shown = -1.0
		_text.visible_characters = -1
		_options.modulate.a = 1.0

func _process(delta: float) -> void:
	if not revealing():
		return
	_shown += SPEED * delta
	_text.visible_characters = int(_shown)
	if _shown >= _text.text.length():
		skip_reveal()

func _input(event: InputEvent) -> void:
	if not revealing():
		var k := event as InputEventKey
		if k and k.pressed and not k.echo and k.keycode >= KEY_1 and k.keycode <= KEY_9:
			var b := _options.get_node_or_null("opcion_%d" % (k.keycode - KEY_0)) as Button if is_instance_valid(_options) else null
			if b:
				get_viewport().set_input_as_handled()
				b.pressed.emit()
		return
	var click: bool = event is InputEventMouseButton and event.pressed
	if click or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interactuar") \
			or (event is InputEventKey and event.pressed and event.keycode >= KEY_1 and event.keycode <= KEY_9):
		get_viewport().set_input_as_handled()
		skip_reveal()

## Greeting by level band, sometimes replaced by a contextual "extra" line (docs/arq/07).
static func greet(npc: NpcDefinition, rng: RandomNumberGenerator = null) -> String:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var pool: Array = []
	for x: Dictionary in npc.greetings.get(&"extra", npc.greetings.get("extra", [])):
		if not QuestService.check_conditions(x.get("conditions", [])):
			continue
		if x.has("hours"):
			var a := float(x.hours[0])
			var b := float(x.hours[1])
			var h := GameSession.world.hour
			if not (h >= a and h < b if a <= b else h >= a or h < b):
				continue
		if x.has("weather") and not (x.weather as Array).has(String(GameSession.world.weather)):
			continue
		pool.append_array(x.get("lines", []))
	if pool.is_empty() or rng.randf() >= 0.7:
		var best := 0
		for k: Variant in npc.greetings:
			if typeof(k) == TYPE_INT and int(k) <= GameSession.character.level and int(k) > best:
				best = int(k)
		if best > 0:
			pool = npc.greetings[best]
	return String(pool[rng.randi() % pool.size()]) if not pool.is_empty() else ""
