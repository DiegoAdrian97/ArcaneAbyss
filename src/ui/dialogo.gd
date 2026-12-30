extends UiScreen
## Conversation: speaker, short line revealed fast (skippable), up to 4 options on keys 1-4. The world stays visible.

const SPEED := 90.0
const BAR := 0.035 ## Cada franja: entre las dos, 7 % de la pantalla.
## Oficio de quienes no lo llevan en el nombre.
const JOBS := {&"ysra": "curandera", &"bram": "herrero", &"lio": "posadera", &"nara": "exploradora", &"ona": "médium",
	&"mara": "boticaria", &"tadeo": "guardarrefugio", &"tobias": "mercader", &"vera": "Liga de Artesanos", &"voss": "Orden del Sello",
	&"ines": "guarnición de las Agujas", &"aurelio": "Orden del Sello", &"selene": "Círculo del Vacío", &"remedios": "viñatera",
	&"aldeana": "vecina de Rescoldo", &"aldeano": "huertero", &"beno": "pescador de siete años", &"erudito": "estudioso de las grietas",
	&"guardia": "guardia de Rescoldo", &"eco_arcanista": "voz del Abismo"}

var _def: DialogueDefinition
var _npc: StringName
var _node: Dictionary
var _greeting := ""
var _text: Label
var _options: VBoxContainer
var _speaker_face: Rostro
var _shown := 0.0
var _refresh_pending := false

func _release_face() -> void:
	if is_instance_valid(_speaker_face):
		_speaker_face.dialogue_open = -1
	_speaker_face = null

func _articulate() -> void:
	if not is_instance_valid(_speaker_face):
		return
	var pos := _text.visible_characters
	var ch := _text.text.substr(pos,1).to_lower() if pos >= 0 and pos < _text.text.length() else ""
	_speaker_face.dialogue_open = 0.0 if ch == "" or ch in " ,.?!¡¿;:mpb" else (0.86 if ch in "aáoó" else (0.52 if ch in "eéiíuú" else 0.24))

func _init() -> void:
	dim = 0.0

func setup(d: Dictionary) -> void:
	super(d)
	_npc = StringName(d.get("npc", ""))
	_def = Database.get_def(&"dialogue", StringName(d.get("dialogue", ""))) as DialogueDefinition
	if _def:
		_node = _def.node(StringName(d.get("node", "")))
		if d.get("shared_node") is Dictionary:
			_node = d.shared_node.duplicate(true)

func _backdrop() -> void:
	# Letterbox only: the NPC stays in view.
	var bars := UiKit.spacer(Vector2.ONE)
	bars.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bars.draw.connect(func() -> void:
		var w := bars.size.x
		var h := bars.size.y
		bars.draw_rect(Rect2(0, 0, w, h * BAR), UiKit.OBSIDIAN)
		bars.draw_rect(Rect2(0, h * (1.0 - BAR), w, h * BAR), UiKit.OBSIDIAN)
		bars.draw_polygon([Vector2(0, h * 0.55), Vector2(w, h * 0.55), Vector2(w, h * (1.0 - BAR)), Vector2(0, h * (1.0 - BAR))],
			[Color(UiKit.OBSIDIAN, 0.0), Color(UiKit.OBSIDIAN, 0.0), Color(UiKit.OBSIDIAN, 0.92), Color(UiKit.OBSIDIAN, 0.92)]))
	add_child(bars)

func _fill() -> void:
	for event: Signal in [EventBus.quest_updated,EventBus.quest_started,EventBus.quest_completed]:
		if not event.is_connected(_queue_refresh):
			event.connect(_queue_refresh)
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
		var who := speaker_of(speaker, _npc)
		var name_row := UiKit.hbox(16)
		name_row.add_child(UiKit.title(who[0], UiKit.H2))
		if who[1] != "":
			var job := UiKit.label(who[1], UiKit.SMALL, UiKit.ASH, UiKit.italic())
			job.size_flags_vertical = SIZE_SHRINK_END
			name_row.add_child(job)
		col.add_child(name_row)
		col.add_child(UiKit.rule(UiKit.BRASS))
	if _greeting == "" and npc and StringName(_node.get("id", "")) == &"inicio":
		_greeting = greet(npc)
	var said: String = str(data.get("shared_text",_greeting if StringName(_node.get("id", "")) == &"inicio" and _greeting != "" else String(_node.get("text", ""))))
	_release_face()
	if not tree_exiting.is_connected(_release_face):
		tree_exiting.connect(_release_face)
	if npc and speaker == npc.display_name:
		for actor in get_tree().get_nodes_in_group(&"npcs"):
			if actor is Npc and actor.npc_id == _npc and actor.face:
				_speaker_face = actor.face
				break
	_text = UiKit.wrap_label(said, UiKit.H3, UiKit.BONE, 1100.0)
	_text.custom_minimum_size.y = UiKit.fs(UiKit.H3) * 3
	_text.visible_characters = int(_shown)
	_articulate()
	col.add_child(_text)
	_options = UiKit.vbox(2)
	col.add_child(_options)
	var i := 0
	for o: Dictionary in options():
		i += 1
		var mark := mark_of(o)
		var b := UiKit.button("%d.  %s" % [i, o.get("text", "")], pick.bind(o), true)
		b.name = "opcion_%d" % i
		if mark != "":
			_tag(b, mark)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_options.add_child(b)
	if i == 0:
		var b := UiKit.button("1.  Seguir.", close, true)
		b.name = "opcion_1"
		i = 1
		_options.add_child(b)
	# La nota del tutorial sale solo si preguntás por más trabajo.
	if StringName(_node.get("id", "")) == _def.start and not waiting_on_tutorial().is_empty():
		var b := UiKit.button("%d.  ¿Tenés algo más para mí?" % (i + 1), _ask_more, true)
		b.name = "opcion_%d" % (i + 1)
		_options.add_child(b)
	_options.modulate.a = 1.0 if _text.visible_characters < 0 else 0.0
	hint("1–4", "Responder")
	hint("Espacio", "Apurar")

## [nombre, oficio]: "Aldo, arquero" se parte solo.
static func speaker_of(speaker: String, npc: StringName) -> Array:
	var cut := speaker.find(", ")
	if cut >= 0:
		return [speaker.left(cut), speaker.substr(cut + 2)]
	var def := Database.get_def(&"npc", npc) as NpcDefinition
	return [speaker, JOBS.get(npc, "") if def and speaker == def.display_name else ""]

## Ícono y color propios: dorado con "!" es un pedido nuevo, magenta es avanzar algo que ya tenés.
func _tag(b: Button, mark: String) -> void:
	var offer := mark == "!"
	var color := UiGlyphs.QUEST_GOLD if offer else UiKit.FRACTURE.lightened(0.45)
	for c: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
		b.add_theme_color_override(c, color)
	b.tooltip_text = "Misión nueva" if offer else "Avanza tu misión"
	b.draw.connect(func() -> void:
		UiGlyphs.mark(b, &"ofrece" if offer else &"mision", Vector2(b.size.x - 30.0, b.size.y / 2.0), 9.0))

func _ask_more() -> void:
	var first := Database.get_def(&"quest", &"m1_despertar") as QuestDefinition
	_node = {"id": "mas_trabajo", "text": "Primero terminá «%s». Después hablamos." % first.display_name,
		"options": [{"text": "Volver.", "next": String(_def.start)}]}
	_shown = 0.0
	rebuild()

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
	# Nunca con quien te está guiando en el tutorial.
	var step := QuestService.current_step(&"m1_despertar")
	var teacher := Database.get_def(&"quest", &"m1_despertar") as QuestDefinition
	if step and teacher and (_npc == teacher.giver or _npc == step.marker):
		return []
	return Database.all(&"quest").filter(func(q: QuestDefinition) -> bool:
		return q.giver == _npc and not q.auto_start and QuestService.state(q.id) == &"" \
			and QuestService.state(&"m1_despertar") != &"completada" and q.prerequisites.has(&"m1_despertar") \
			and q.prerequisites.all(func(p: StringName) -> bool: return p == &"m1_despertar" or QuestService.state(p) == &"completada"))

func pick(o: Dictionary) -> void:
	var was := UiManager.current
	var next := StringName(o.get("next", ""))
	if Coop.story.following():
		Coop.story.dialogue(_npc,_def.id,StringName(_node.get("id","")),o)
		return
	else:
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
		_articulate()
		_options.modulate.a = 1.0

func _process(delta: float) -> void:
	if not revealing():
		return
	_shown += SPEED * delta
	_text.visible_characters = int(_shown)
	_articulate()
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
		if x.has("weather") and not (x.weather as Array).has(String(GameSession.world.forecast)):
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

func _queue_refresh(_id: StringName) -> void:
	if not _refresh_pending:
		_refresh_pending = true
		_refresh_options.call_deferred()

func _refresh_options() -> void:
	_refresh_pending = false
	if is_inside_tree():
		rebuild()

func close() -> void:
	if Coop.story.following() and not Coop.story.displaying:
		Coop.story.command("close_dialogue",{})
		return
	super()
