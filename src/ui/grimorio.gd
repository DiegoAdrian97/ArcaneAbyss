extends UiScreen
## Discovered spells (element tabs, form × modifier grid), ultimates, collected notes.

const U := preload("res://src/ui/ui2.gd")
const Bank := preload("res://src/ui/banco_hechizos.gd")
const FORM_NAMES := ["Proyectil", "Rayo", "Área", "Escudo"]
const MOD_NAMES := ["Simple", "Explosión", "Cadena", "Persiste", "Absorbe"]
const ULTIMATES: Array[StringName] = [&"lluvia_meteoritos", &"forma_elemental", &"dragon", &"tormenta_devastadora"]
const ULT_FLAGS := {&"lluvia_meteoritos": &"def_meteoritos", &"forma_elemental": &"def_elemental", &"dragon": &"def_dragon",
	&"tormenta_devastadora": &"def_tormenta"}

var tab := &"hechizos"
var element := &"fuego"
var selected: StringName
var _note := ""
var _detail: VBoxContainer

func _init() -> void:
	title = "Grimorio"

func setup(d: Dictionary) -> void:
	super(d)
	tab = StringName(d.get("tab", tab))
	selected = StringName(d.get("key", GameSession.character.loadout.get(&"q", &"fuego.proyectil.ninguno")))
	element = StringName(String(selected).get_slice(".", 0))

func _fill() -> void:
	body.add_child(U.tabs([[&"hechizos", "Hechizos"], [&"definitivas", "Definitivas"], [&"cronicas", "Crónicas"], [&"ayuda", "Ayuda"]], tab,
		func(id: StringName) -> void:
			if id == &"ayuda":
				UiManager.open(&"ayuda", {"back": "grimorio"})
				return
			tab = id
			rebuild()))
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	match tab:
		&"definitivas": _ultimates(row)
		&"cronicas": _lore(row)
		_: _spells(row)

func _spells(row: HBoxContainer) -> void:
	var c := GameSession.character
	var left := UiKit.vbox(12)
	row.add_child(left)
	var elements: Array = SpellFactory.ELEMENTS.map(func(e: StringName) -> Array: return [e, U.ELEMENT_NAMES[e] if c.runes.has(e) else ""])
	var bar := U.tabs(elements, element, func(e: StringName) -> void:
		element = e
		selected = SpellFactory.make_key(e, &"proyectil")
		rebuild())
	for e: StringName in SpellFactory.ELEMENTS:
		if not c.runes.has(e):
			_unknown_element(bar.get_node("tab_" + e) as Button, e)
	left.add_child(bar)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", 10)
	grid.add_child(UiKit.label("", UiKit.SMALL))
	for f: String in FORM_NAMES:
		var h := UiKit.label(f, UiKit.SMALL, UiKit.BRASS)
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(h)
	for m in SpellFactory.MODIFIERS.size():
		grid.add_child(UiKit.label(MOD_NAMES[m], UiKit.SMALL, UiKit.BRASS))
		for form in SpellFactory.FORMS:
			grid.add_child(_cell(SpellFactory.make_key(element, form, SpellFactory.MODIFIERS[m])))
	left.add_child(UiKit.scroll(grid))
	(left.get_child(1) as Control).custom_minimum_size.x = 640
	left.size_flags_horizontal = SIZE_FILL
	var total := SpellFactory.all_keys().size()
	left.add_child(UiKit.label("%d de %d frases escritas" % [c.grimoire.size(), total], UiKit.SMALL, UiKit.ASH))
	var p := U.panel()
	_detail = p[1]
	row.add_child(p[0])
	_show(selected)

## Undiscovered element: only its rune, barely there.
func _unknown_element(b: Button, e: StringName) -> void:
	b.custom_minimum_size = Vector2(58, 44)
	b.tooltip_text = "Runa sin encontrar"
	var icon := UiIcon.rune(e, 34.0, Color(UiKit.ASH, 0.35))
	icon.position = Vector2(12, 5)
	icon.size = Vector2(34, 34)
	b.add_child(icon)

func _cell(k: StringName) -> Button:
	var known := GameSession.character.grimoire.has(k)
	var b := UiKit.button("", func() -> void:
		selected = k
		_show(k))
	b.name = "h_" + String(k).replace(".", "_")
	b.custom_minimum_size = Vector2(112, 96)
	b.focus_entered.connect(func() -> void:
		selected = k
		_show(k))
	b.draw.connect(func() -> void:
		var at := b.size / 2.0
		if known:
			UiGlyphs.spell(b, k, at, 38.0)
			if GameSession.character.loadout.values().has(k):
				UiGlyphs.diamond(b, Vector2(b.size.x - 12, 12), 6.0, UiKit.BONE)
		else:
			# Unfinished glyph: a broken circle and one stroke.
			b.draw_arc(at, 30, -0.6, PI * 0.9, 24, Color(UiKit.BRASS_DIM, 0.8), 2.0, true)
			b.draw_arc(at, 30, PI * 1.25, PI * 1.45, 8, Color(UiKit.BRASS_DIM, 0.5), 2.0, true)
			b.draw_line(at + Vector2(-8, 8), at + Vector2(4, -6), Color(UiKit.BRASS_DIM, 0.8), 2.0, true))
	return b

func _first_focus() -> Control:
	var b := body.find_child("h_" + String(selected).replace(".", "_"), true, false) as Control
	return b if b else super()

func _show(k: StringName) -> void:
	U.clear(_detail)
	var s := U.spec(k)
	if s == null:
		return
	var c := GameSession.character
	if not c.grimoire.has(k):
		_detail.add_child(UiKit.wrap_label("Glifo sin terminar", UiKit.H3, UiKit.ASH, 0.0, UiKit.display()))
		var missing := PackedStringArray()
		for id in [s.element, s.form, s.modifier]:
			if id != &"ninguno" and not c.runes.has(id):
				missing.append(String(Bank.HINTS.get(id, "")))
		if missing.is_empty():
			_detail.add_child(U.empty("Tenés las runas. Falta decirlo: andá a un banco de hechizos."))
		else:
			_detail.add_child(U.empty("Te faltan runas."))
			for m in missing:
				_detail.add_child(UiKit.wrap_label(m, UiKit.SMALL, UiKit.ASH))
		return
	_detail.add_child(UiKit.wrap_label(s.name, UiKit.H2, s.color.lightened(0.25), 0.0, UiKit.display()))
	_detail.add_child(UiKit.wrap_label(s.description, UiKit.SMALL + 1, UiKit.ASH, 0.0, UiKit.italic()))
	_detail.add_child(UiKit.rule())
	for e: Array in U.spell_numbers(s):
		_detail.add_child(U.line(e[0], e[1]))
	var g: Dictionary = c.grimoire[k]
	_detail.add_child(U.line("Veces lanzado", str(int(g.get(&"casts", 0)))))
	_detail.add_child(U.line("Muertes", str(int(g.get(&"kills", 0)))))
	_detail.add_child(UiKit.title("Asignar a", UiKit.BODY + 2))
	var row := HFlowContainer.new()
	row.add_theme_constant_override(&"h_separation", 8)
	row.add_theme_constant_override(&"v_separation", 8)
	for slot: Array in Bank.SLOTS:
		var b := UiKit.button(Bank._slot_text(slot[0]), assign.bind(slot[0], k))
		b.name = "slot_" + slot[0]
		b.toggle_mode = true
		b.button_pressed = c.loadout.get(slot[0], &"") == k
		b.disabled = slot[2] != &"" and not GameSession.stats.has_flag(slot[2])
		row.add_child(b)
	_detail.add_child(row)

func assign(slot: StringName, k: StringName) -> void:
	GameSession.character.loadout[slot] = k
	EventBus.loadout_changed.emit()
	QuestService.notify(&"tutorial_action", &"crear_hechizo")
	UiKit.sound(&"equipar")
	rebuild()

func _ultimates(row: HBoxContainer) -> void:
	var p := U.panel()
	row.add_child(p[0])
	var col: VBoxContainer = p[1]
	col.add_child(UiKit.wrap_label("Se cargan haciendo daño y toman el color de tu elemento dominante. Tecla %s." % UiKit.key_label(&"definitiva"), UiKit.SMALL, UiKit.ASH))
	var current := StringName(GameSession.character.loadout.get(&"definitiva", &""))
	for id in ULTIMATES:
		var m := Database.get_def(&"milestone", ULT_FLAGS[id]) as MilestoneDefinition
		var open := GameSession.stats.has_flag(ULT_FLAGS[id])
		var b := UiKit.button("", assign_ultimate.bind(id), true)
		b.name = "ult_" + id
		b.disabled = not open
		b.toggle_mode = true
		b.button_pressed = current == id
		b.text = "%s%s" % [m.display_name if m else String(id), "" if open else "   (nivel %d)" % (m.level if m else 0)]
		b.add_theme_font_override(&"font", UiKit.display())
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H3))
		col.add_child(b)
		col.add_child(UiKit.wrap_label(m.description if m and open else "Todavía es un rumor.", UiKit.SMALL, UiKit.ASH))

func assign_ultimate(id: StringName) -> void:
	GameSession.character.loadout[&"definitiva"] = id
	EventBus.loadout_changed.emit()
	rebuild()

## Notes and hints already read (flag leida_<id>).
func notes() -> Array[DialogueDefinition]:
	var out: Array[DialogueDefinition] = []
	for d: DialogueDefinition in Database.all(&"dialogue"):
		if (String(d.id).begins_with("nota_") or String(d.id).begins_with("pista_")) and GameSession.flag(StringName("leida_" + d.id), false):
			out.append(d)
	out.sort_custom(func(a: DialogueDefinition, b: DialogueDefinition) -> bool: return String(a.id) < String(b.id))
	return out

static func note_title(d: DialogueDefinition) -> String:
	if d.display_name != "":
		return d.display_name
	var t := String(d.node().get("speaker", ""))
	return t if t != "" else String(d.id).replace("_", " ").capitalize()

func _lore(row: HBoxContainer) -> void:
	var list := notes()
	var left := U.panel(0.7)
	row.add_child(left[0])
	var right := U.panel(1.3, 40.0)
	row.add_child(right[0])
	if list.is_empty():
		left[1].add_child(U.empty("Ni un papel. La gente de Veyra escribe en los lugares más raros."))
		return
	if _note == "":
		_note = list[0].id
	for d in list:
		var b := UiKit.button(note_title(d), func() -> void:
			_note = d.id
			rebuild(), true)
		b.name = d.id
		b.toggle_mode = true
		b.button_pressed = d.id == _note
		left[1].add_child(b)
		if d.id == _note:
			right[1].add_child(UiKit.wrap_label(note_title(d), UiKit.H3, UiKit.BRASS, 0.0, UiKit.display()))
			for n: Dictionary in d.nodes:
				right[1].add_child(UiKit.wrap_label(String(n.get("text", "")), UiKit.BODY + 2, UiKit.BONE, 0.0, UiKit.italic()))
