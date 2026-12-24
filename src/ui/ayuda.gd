extends UiScreen
## Help grimoire: controls, systems and bestiary.

const FILE := "res://data/ayuda.json"
const ARCHETYPES := {&"bestia": "Bestia veloz", &"guardian": "Guardián pesado", &"hechicero": "Hechicero", &"invocador": "Invocador",
	&"espectro": "Espectro", &"esbirro": "Esbirro", &"humano": "Humano", &"jefe": "Jefe"}

var tab := "controles"

## Tabs of data/ayuda.json plus the bestiary.
static func tabs() -> Array:
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return json.tabs + [{"id": "bestiario", "titulo": "Bestiario", "entradas": []}]

func _init() -> void:
	title = "Grimorio de ayuda"

func setup(d: Dictionary) -> void:
	super(d)
	tab = String(d.get("tab", tab))

func _first_focus() -> Control:
	return body.find_child("tab_" + tab, true, false) as Control

func _fill() -> void:
	var bar := HFlowContainer.new()
	bar.add_theme_constant_override(&"h_separation", 8)
	var all := tabs()
	for t: Dictionary in all:
		var id: String = t.id
		var b := UiKit.button(t.titulo, func() -> void:
			tab = id
			rebuild(), true)
		b.name = "tab_" + id
		b.toggle_mode = true
		b.button_pressed = id == tab
		b.add_theme_font_override(&"font", UiKit.display())
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H3))
		bar.add_child(b)
	body.add_child(bar)
	var col := UiKit.vbox(12)
	var sc := UiKit.scroll(col)
	body.add_child(sc)
	if tab == "bestiario":
		_tab_bestiario(col)
		return
	for t: Dictionary in all:
		if t.id != tab:
			continue
		for e: Dictionary in t.entradas:
			var text := String(e.texto)
			for action: StringName in SettingsService.ACTIONS:
				text = text.replace("{%s}" % action, UiKit.key_label(action))
			_entry(col, e.titulo, text)

## Entries are focusable so the page scrolls with the keyboard.
func _entry(col: Container, heading: String, text: String, extra: Control = null) -> void:
	var b := PanelContainer.new()
	b.name = "e_" + heading.validate_node_name()
	b.focus_mode = FOCUS_ALL
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	var quiet := UiInkBox.make(Color(UiKit.SLATE, 0.8), UiKit.BRASS_DIM, 20.0, 34.0)
	var lit := UiInkBox.make(UiKit.SLATE_HI, UiKit.BONE, 20.0, 34.0)
	lit.shard = true
	b.add_theme_stylebox_override(&"panel", quiet)
	b.focus_entered.connect(func() -> void: b.add_theme_stylebox_override(&"panel", lit))
	b.focus_exited.connect(func() -> void: b.add_theme_stylebox_override(&"panel", quiet))
	var row := UiKit.hbox(18)
	if extra:
		row.add_child(extra)
	var v := UiKit.vbox(4)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(UiKit.title(heading))
	v.add_child(UiKit.wrap_label(text, UiKit.BODY - 1))
	row.add_child(v)
	b.add_child(row)
	col.add_child(b)

func _tab_bestiario(col: VBoxContainer) -> void:
	var all := Database.all(&"enemy")
	if all.is_empty():
		col.add_child(UiKit.wrap_label("Todavía no anotaste ninguna criatura.", UiKit.BODY, UiKit.ASH))
	for d: EnemyDefinition in all:
		var weak := PackedStringArray()
		var strong := PackedStringArray()
		for e: StringName in d.resists:
			(weak if d.resists[e] < 0.0 else strong).append(String(e))
		var text: String = ARCHETYPES.get(d.archetype, String(d.archetype).capitalize()) + "."
		if d.description != "":
			text += " " + d.description
		if not weak.is_empty():
			text += " Débil a " + ", ".join(weak) + "."
		if not strong.is_empty():
			text += " Resiste " + ", ".join(strong) + "."
		var mark := UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void:
			ci.draw_arc(c, r - 4, -0.3, PI * 1.6, 24, UiKit.BRASS_DIM, 1.5, true)
			UiGlyphs.diamond(ci, c, r * 0.3, UiKit.FRACTURE if d.boss else UiKit.BRASS, d.boss), 68.0)
		mark.size_flags_vertical = SIZE_SHRINK_BEGIN
		_entry(col, d.display_name, text, mark)
