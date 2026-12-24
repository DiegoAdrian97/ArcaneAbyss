extends UiScreen
## Help grimoire: controls, systems and bestiary.

const TABS := [["controles", "Controles"], ["sistemas", "Sistemas"], ["bestiario", "Bestiario"]]
const SYSTEMS := [
	["Recursos", "La vida no se regenera sola. El maná y la resistencia vuelven un segundo después de gastarlos. Sin maná, el bastón lanza una chispa débil gratis."],
	["Combate", "Los ataques fuertes avisan antes de caer. Esquivar cuesta 20 de resistencia. Bloquear justo a tiempo es una parada y aturde al atacante."],
	["Hechizos", "Cada hechizo es elemento, forma y modificador. Probá combinaciones en el banco de hechizos; las que descubrís quedan en el grimorio."],
	["Elementos", "Fuego quema y contagia. Hielo enfría hasta congelar. Electricidad aumenta el daño recibido. Oscuridad maldice. Arcano atraviesa resistencias. Gravedad atrae y frena."],
	["Botín", "La forma del marco dice la rareza, además del color. Desmontar da materiales. Lo marcado como basura se desmonta todo junto."],
	["Santuarios", "Descansar guarda la partida, asegura los recursos de la expedición y fija dónde reaparecés."],
]
const ARCHETYPES := {&"bestia": "Bestia veloz", &"guardian": "Guardián pesado", &"hechicero": "Hechicero", &"invocador": "Invocador",
	&"espectro": "Espectro", &"esbirro": "Esbirro", &"humano": "Humano", &"jefe": "Jefe"}

var tab := "controles"

func _init() -> void:
	title = "Grimorio de ayuda"

func setup(d: Dictionary) -> void:
	super(d)
	tab = String(d.get("tab", tab))

func _first_focus() -> Control:
	return body.find_child("tab_" + tab, true, false) as Control

func _fill() -> void:
	var bar := UiKit.hbox(8)
	for t: Array in TABS:
		var id: String = t[0]
		var b := UiKit.button(t[1], func() -> void:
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
	call("_tab_" + tab, col)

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

func _tab_controles(col: VBoxContainer) -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override(&"h_separation", 28)
	grid.add_theme_constant_override(&"v_separation", 14)
	for a: StringName in SettingsService.ACTIONS:
		var n := UiKit.label(UiKit.ACTION_NAMES.get(a, a), UiKit.BODY, UiKit.ASH)
		n.size_flags_horizontal = SIZE_EXPAND_FILL
		grid.add_child(n)
		var k := UiKit.label(UiKit.key_label(a), UiKit.BODY, UiKit.BONE, UiKit.bold())
		k.custom_minimum_size.x = 220
		grid.add_child(k)
	col.add_child(grid)
	col.add_child(UiKit.label("Las teclas se cambian en Opciones, Controles.", UiKit.SMALL, UiKit.ASH))

func _tab_sistemas(col: VBoxContainer) -> void:
	for s: Array in SYSTEMS:
		_entry(col, s[0], s[1])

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
