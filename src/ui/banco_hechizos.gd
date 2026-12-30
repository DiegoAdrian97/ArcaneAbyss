extends UiScreen
## The incantation ring: element × form × modifier. The ring closes when the combination is valid.

const U := preload("res://src/ui/ui2.gd")
const KINDS: Array = [[&"elemento", "Elemento"], [&"forma", "Forma"], [&"modificador", "Modificador"]]
const HINTS := {&"fuego": "Duerme en la primera fractura del bosque.", &"proyectil": "Duerme en la primera fractura del bosque.",
	&"hielo": "En la cima de la Atalaya Rota, bajo guardia.", &"electricidad": "Nara vio caer rayos en un claro sin nubes. También baja a la Atalaya cuando truena.",
	&"oscuridad": "Dina cuenta tumbas en el camposanto. Preguntale.", &"arcano": "Ysra sabe quién escribió en la Ermita Hundida.",
	&"gravedad": "Las luces del bosque llevan a una cueva.", &"rayo": "La exploradora Nara encontró una. Tobías también vende.",
	&"area": "En la sala más dura de la Cripta.", &"escudo": "Ysra pide coser lo que dejó abierto la cripta. También la da la Ermita: cuervo, ojo y agua.",
	&"explosion": "La lleva el Custodio de Ceniza.", &"encadenamiento": "En la bifurcación de la Cripta.",
	&"persistencia": "Un santuario mudo, al este del valle.", &"absorcion": "La guarda Colmillo en su guarida. También se graba en la mesa de encantamiento: cinco fragmentos."}
const SLOTS: Array = [[&"q", "Q", &""], [&"e", "E", &"ranura_e"], [&"rapido_1", "1", &"ranuras_rapidas"], [&"rapido_2", "2", &"ranuras_rapidas"],
	[&"rapido_3", "3", &"ranuras_rapidas"], [&"rapido_4", "4", &"ranuras_rapidas"]]

## Chosen runes: elemento, forma, modificador (&"" = empty socket; an empty modifier is a plain spell).
var picked: Array[StringName] = [&"", &"", &""]
var _compare := &"q"

func _init() -> void:
	title = "Banco de hechizos"

func setup(d: Dictionary) -> void:
	super(d)
	var p := String(d.get("key", GameSession.character.loadout.get(GameSession.character.bar_slot(&"q"), &""))).split(".")
	if p.size() == 3:
		picked = [StringName(p[0]), StringName(p[1]), &"" if p[2] == "ninguno" else StringName(p[2])]

func _ready() -> void:
	ProbeBench.stop(get_tree())
	super()

func key() -> StringName:
	if picked[0] == &"" or picked[1] == &"":
		return &""
	return SpellFactory.make_key(picked[0], picked[1], picked[2] if picked[2] != &"" else &"ninguno")

func invalid_reason() -> String:
	if picked[0] == &"":
		return "Falta un elemento: de qué está hecho."
	if picked[1] == &"":
		return "Falta una forma: cómo sale de vos."
	var r := SpellFactory.validate(picked[0], picked[1], picked[2] if picked[2] != &"" else &"ninguno", GameSession.character)
	return "" if r == &"" else "Esa frase no se sostiene todavía."

func put(kind_index: int, id: StringName) -> void:
	picked[kind_index] = &"" if picked[kind_index] == id else id
	UiKit.sound(&"equipar")
	rebuild()

func inscribe(slot: StringName) -> void:
	if invalid_reason() != "":
		U.fail(invalid_reason())
		return
	var k := key()
	var fresh := not GameSession.character.grimoire.has(k)
	GameSession.discover_spell(k)
	GameSession.character.loadout[GameSession.character.bar_slot(slot)] = k
	EventBus.loadout_changed.emit()
	QuestService.notify(&"tutorial_action", &"crear_hechizo")
	UiKit.sound(&"equipar")
	rebuild()
	if fresh:
		_ceremony(k)
	else:
		EventBus.toast.emit("Inscrito", &"bien")

func _fill() -> void:
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	row.add_child(_runes())
	row.add_child(_ring())
	row.add_child(_detail())
	hint("Enter", "Poner o quitar runa")

func _runes() -> Control:
	var col := UiKit.vbox(8)
	for k in 3:
		col.add_child(UiKit.title(KINDS[k][1], UiKit.BODY + 2))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override(&"h_separation", 8)
		flow.add_theme_constant_override(&"v_separation", 8)
		var list: Array = Database.all(&"rune").filter(func(r: RuneDefinition) -> bool: return r.kind == KINDS[k][0])
		var order: Array[StringName] = [SpellFactory.ELEMENTS, SpellFactory.FORMS, SpellFactory.MODIFIERS][k]
		list.sort_custom(func(a: RuneDefinition, b: RuneDefinition) -> bool: return order.find(a.id) < order.find(b.id))
		for r: RuneDefinition in list:
			flow.add_child(_rune_button(k, r))
		col.add_child(flow)
	var s := UiKit.scroll(col)
	s.custom_minimum_size.x = 470
	s.size_flags_horizontal = SIZE_FILL
	return s

func _rune_button(k: int, r: RuneDefinition) -> Button:
	var known: bool = GameSession.character.runes.has(r.id)
	var b := UiKit.button("", put.bind(k, r.id) if known else func() -> void: U.fail(HINTS.get(r.id, "Todavía no la encontraste.")))
	b.name = "runa_" + r.id
	b.custom_minimum_size = Vector2(108, 84 + UiKit.fs(UiKit.SMALL - 3) * 1.6)
	b.toggle_mode = true
	b.button_pressed = picked[k] == r.id
	b.tooltip_text = "%s\n%s" % [r.display_name, r.description] if known else "Runa sin encontrar\n" + HINTS.get(r.id, "")
	var color: Color = (r.color if k == 0 else UiKit.BONE) if known else Color(UiKit.ASH, 0.25)
	var icon := UiIcon.rune(r.id, 62.0, color)
	icon.position = Vector2(23, 8)
	icon.size = Vector2(62, 62)
	b.add_child(icon)
	var n := UiKit.label(r.display_name if known else "¿?", UiKit.SMALL - (4 if r.display_name.length() < 12 else 7), UiKit.BONE if known else UiKit.ASH)
	n.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE, PRESET_MODE_MINSIZE, 6)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.clip_text = true
	b.add_child(n)
	return b

func _ring() -> Control:
	var ring := Control.new()
	ring.custom_minimum_size = Vector2(540, 600)
	ring.size_flags_horizontal = SIZE_FILL
	var valid := invalid_reason() == ""
	var k := key()
	var color: Color = UiKit.ELEMENT.get(picked[0], UiKit.BRASS)
	var center := Vector2(270, 300)
	var angles: Array[float] = [-PI / 2.0, PI / 6.0, PI * 5.0 / 6.0]
	ring.draw.connect(func() -> void:
		ring.draw_arc(center, 240, 0, TAU, 96, Color(UiKit.BRASS_DIM, 0.35), 1.0, true)
		for i in 3:
			# Each third of the ring lights up when both of its ends are filled.
			var a: float = angles[i] + 0.3
			var b: float = angles[i] + TAU / 3.0 - 0.3
			var j := (i + 1) % 3
			var lit: bool = picked[i] != &"" and picked[j] != &""
			if valid:
				lit = true
				a = angles[i]
				b = angles[i] + TAU / 3.0
			if lit:
				ring.draw_arc(center, 200, a, b, 48, color if valid else UiKit.BRASS, 4.0, true)
				if valid:
					ring.draw_arc(center, 200, a, b, 48, Color(color, 0.18), 18.0, true)
			else:
				for n in 9:
					ring.draw_arc(center, 200, lerpf(a, b, n / 9.0), lerpf(a, b, (n + 0.45) / 9.0), 4, Color(UiKit.BRASS_DIM, 0.8), 2.0, true)
			ring.draw_line(center + Vector2.from_angle(angles[i]) * 130, center + Vector2.from_angle(angles[i]) * 150,
				color if picked[i] != &"" else UiKit.BRASS_DIM, 2.0, true)
		if k != &"":
			UiGlyphs.spell(ring, k, center, 104.0, 1.0 if valid else 0.45)
		else:
			ring.draw_arc(center, 104, -0.4, PI * 1.5, 48, Color(UiKit.BRASS_DIM, 0.9), 2.0, true))
	for i in 3:
		var b := UiKit.button("", func() -> void:
			if picked[i] != &"":
				put(i, picked[i]))
		b.name = "hueco_%d" % i
		b.size = Vector2(112, 112)
		b.position = center + Vector2.from_angle(angles[i]) * 200.0 - b.size / 2.0
		b.tooltip_text = "Hueco de %s. Enter para vaciarlo." % String(KINDS[i][1]).to_lower()
		if picked[i] != &"":
			var icon := UiIcon.rune(picked[i], 84.0, color if i == 0 else UiKit.BONE)
			icon.position = Vector2(14, 14)
			icon.size = Vector2(84, 84)
			b.add_child(icon)
		ring.add_child(b)
		var t := UiKit.label(KINDS[i][1], UiKit.SMALL - 2, UiKit.ASH)
		t.position = b.position + Vector2(0, 114 if i > 0 else -UiKit.fs(UiKit.SMALL) * 1.4)
		t.size.x = 112
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ring.add_child(t)
	return ring

func _detail() -> Control:
	var p := U.panel(1.0, 26.0)
	var col: VBoxContainer = p[1]
	var reason := invalid_reason()
	if reason != "":
		col.add_child(UiKit.wrap_label("Frase incompleta", UiKit.H3, UiKit.ASH, 0.0, UiKit.display()))
		col.add_child(U.empty(reason))
		col.add_child(UiKit.wrap_label("Elegí runas a la izquierda. Las apagadas dicen dónde buscarlas.", UiKit.SMALL, UiKit.ASH))
		return p[0]
	var s := U.spec(key())
	col.add_child(UiKit.wrap_label(s.name, UiKit.H2, s.color.lightened(0.25), 0.0, UiKit.display()))
	col.add_child(UiKit.wrap_label(s.description, UiKit.SMALL + 1, UiKit.ASH, 0.0, UiKit.italic()))
	col.add_child(UiKit.rule())
	var other := U.spec(StringName(GameSession.character.loadout.get(GameSession.character.bar_slot(_compare), &"")))
	var old := {}
	if other and other.valid:
		for e: Array in U.spell_numbers(other):
			old[e[0]] = e[1]
		var name_of := UiKit.wrap_label("Al lado, lo que tenés en %s: %s" % [_slot_text(_compare), other.name], UiKit.SMALL - 1, UiKit.BRASS)
		col.add_child(name_of)
	for e: Array in U.spell_numbers(s):
		var shown: String = e[1]
		if old.has(e[0]) and old[e[0]] != e[1]:
			shown = "%s   (%s)" % [e[1], old[e[0]]]
		col.add_child(U.line(e[0], shown))
	col.add_child(UiKit.spacer(Vector2(1, 6)))
	var probe := UiKit.button("Probar en el banco de pruebas", try_out)
	probe.name = "probar"
	col.add_child(probe)
	col.add_child(UiKit.title("Inscribir en", UiKit.BODY + 2))
	var row := HFlowContainer.new()
	row.add_theme_constant_override(&"h_separation", 8)
	row.add_theme_constant_override(&"v_separation", 8)
	for slot: Array in SLOTS:
		var locked: bool = slot[2] != &"" and not GameSession.stats.has_flag(slot[2])
		var b := UiKit.button(_slot_text(slot[0]), inscribe.bind(slot[0]))
		b.name = "slot_" + slot[0]
		b.disabled = locked
		var held := U.spec(StringName(GameSession.character.loadout.get(GameSession.character.bar_slot(slot[0]), &"")))
		b.tooltip_text = "Se abre con más nivel." if locked else ("Ahora: " + held.name if held else "Vacía")
		b.focus_entered.connect(_set_compare.bind(slot[0]))
		row.add_child(b)
	col.add_child(row)
	return p[0]

func _set_compare(slot: StringName) -> void:
	if slot != _compare:
		_compare = slot
		rebuild.call_deferred()

static func _slot_text(slot: StringName) -> String:
	for s: Array in SLOTS:
		if s[0] == slot:
			return UiKit.key_label(CharacterState.action_at(GameSession.character.skill_bar * 6 + CharacterState.LOADOUT_KEYS.find(slot)))
	return String(slot)

func _ceremony(k: StringName) -> void:
	var s := U.spec(k)
	var veil := ColorRect.new()
	veil.name = "Confirmar"
	veil.color = Color(UiKit.OBSIDIAN, 0.97)
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var col := UiKit.vbox(18)
	var sigil := UiIcon.spell(k, 300.0)
	sigil.size_flags_horizontal = SIZE_SHRINK_CENTER
	col.add_child(sigil)
	for l: Label in [UiKit.label("Una frase que nadie había dicho", UiKit.BODY, UiKit.ASH, UiKit.italic()),
			UiKit.label(s.name, UiKit.H1, s.color.lightened(0.25), UiKit.display()),
			UiKit.wrap_label(s.description, UiKit.BODY, UiKit.BONE, 800.0)]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(l)
	var ok := UiKit.button("Anotada en el grimorio", func() -> void:
		veil.queue_free()
		_restore_focus.call_deferred(""))
	ok.name = "ceremonia_ok"
	ok.size_flags_horizontal = SIZE_SHRINK_CENTER
	col.add_child(ok)
	center.add_child(col)
	veil.add_child(center)
	add_child(veil)
	sigil.pivot_offset = Vector2(150, 150)
	sigil.scale = Vector2(0.3, 0.3)
	sigil.rotation = -1.2
	var t := veil.create_tween().set_parallel()
	t.tween_property(sigil, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(sigil, "rotation", 0.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	AudioService.play(&"hito")
	ok.grab_focus.call_deferred()

## Spawns training dummies in front of the player with this spell on the first slot, free of cost.
func try_out() -> void:
	if invalid_reason() != "":
		return
	var world := World.current
	if world == null or not is_instance_valid(GameSession.player):
		U.fail("Acá no hay dónde probar.")
		return
	var bench := ProbeBench.new()
	bench.spell = key()
	world.effects.add_child(bench)
	close()

class ProbeBench extends Node3D:
	## Lives in the world until the bench screen is reopened or the player walks away.
	const GROUP := &"banco_prueba"
	var spell: StringName
	# shortcut: borrows the Q slot (an autosave meanwhile keeps the borrowed spell); add a lab slot to SpellCaster if it matters.
	var _old: StringName
	var _borrowed: StringName
	var _label: Label

	static func stop(tree: SceneTree) -> void:
		for n: Node in tree.get_nodes_in_group(GROUP):
			(n as ProbeBench).finish()

	func _ready() -> void:
		add_to_group(GROUP)
		var player := GameSession.player
		global_position = player.global_position
		global_rotation.y = player.global_rotation.y
		add_child(SpellLab.new())
		_borrowed = GameSession.character.bar_slot(&"q")
		_old = StringName(GameSession.character.loadout.get(_borrowed, &""))
		GameSession.character.loadout[_borrowed] = spell
		EventBus.loadout_changed.emit()
		var layer := CanvasLayer.new()
		_label = UiKit.label("", UiKit.BODY, UiKit.BONE, UiKit.bold())
		_label.position = Vector2(48, 220)
		layer.add_child(_label)
		add_child(layer)

	func _process(_delta: float) -> void:
		var lab := get_child(0) as SpellLab
		_label.text = "Banco de pruebas\n%s lanza sin costo\nDaño por segundo: %d\nObjetivos: %d\nAlejate para terminar" % [
			UiKit.key_label(&"habilidad_q"), roundi(lab.dps()), lab.targets_hit()]
		if not is_instance_valid(GameSession.player) or GameSession.player.global_position.distance_to(global_position) > SpellLab.RADIUS:
			finish()

	func finish() -> void:
		if is_queued_for_deletion():
			return
		if _old == &"":
			GameSession.character.loadout.erase(_borrowed)
		else:
			GameSession.character.loadout[_borrowed] = _old
		EventBus.loadout_changed.emit()
		remove_from_group(GROUP)
		queue_free()
