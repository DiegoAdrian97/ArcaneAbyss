extends UiScreen
## Help grimoire: controls, systems and bestiary.

const FILE := "res://data/ayuda.json"
const ARCHETYPES := {&"bestia": "Bestia veloz", &"guardian": "Guardián pesado", &"hechicero": "Hechicero", &"invocador": "Invocador",
	&"espectro": "Espectro", &"esbirro": "Esbirro", &"humano": "Humano", &"jefe": "Jefe"}

var tab := "controles"

## Tabs of data/ayuda.json plus the bestiary.
static func tabs() -> Array:
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return _for_class(json.tabs) + [{"id":"duo","titulo":"Dúo local","entradas":[]},{"id": "bestiario", "titulo": "Bestiario", "entradas": []}]

func _init() -> void:
	title = "Grimorio de ayuda"

## Quien tiene clase no forja runas: sin formas ni modificadores, y solo sus elementos.
static func _for_class(all: Array) -> Array:
	var role: String = GameSession.character.hero_class if GameSession.character else ""
	if not SpellFactory.Kit.SKILLS.has(role):
		return all
	var names: Array = TalentService.elements_of(role).map(func(e: StringName) -> String:
		return (Database.get_def(&"rune", e) as RuneDefinition).display_name)
	var out: Array = []
	for t: Dictionary in all:
		if t.id in ["formas", "modificadores"]:
			continue
		var tab_ := t.duplicate(true)
		if t.id == "elementos":
			tab_.entradas = (t.entradas as Array).filter(func(e: Dictionary) -> bool: return e.titulo in names)
			if tab_.entradas.is_empty():
				continue
		for e: Dictionary in tab_.entradas:
			e.texto = String(e.texto).replace("lanzan hechizos", "lanzan técnicas")
		out.append(tab_)
	return out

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
	if tab == "duo":
		_entry(col,"Un espíritu aliado","A pie y fuera de combate, J2 pulsa Start para entrar y RB para cambiar de clase. Stick izquierdo para moverse, A para atacar al enemigo visible más cercano y Back para salir. Comparten pantalla, partida y botín.")
		_entry(col,"Combinar técnicas","J1 lanza una habilidad y J2 pulsa X durante los siguientes 4 segundos. La combinación se recarga en 18 segundos. Al montar o morir se disuelve el vínculo.")
		_entry(col,"Teclado alternativo","F8 para entrar o cambiar de clase, Mayús + F8 para salir. Teclado numérico 8, 4, 5 y 6 para moverse, 1 para atacar y 2 para combinar.")
		var notes := ["Imbuye el arma y propaga ondas de fuego.","Dos dobles provocan alucinaciones.","Devuelve el 35 % del daño recibido.","Detona veneno inflamable entre enemigos próximos.","Un pozo atrae enemigos y concentra los proyectiles del anfitrión.","La vegetación espiritual oculta a ambos durante seis segundos."]
		var pairs := preload("res://src/player/local_duo.gd").PAIRS
		for i in pairs.size():
			_entry(col,pairs[i][0]+" + "+pairs[i][1],pairs[i][2]+" · "+notes[i])
		return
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
		var affinities := d.affinities()
		for e: StringName in affinities:
			if affinities[e] != 0:
				(weak if affinities[e] < 0.0 else strong).append("%s (%+d%%)" % [e,affinities[e]])
		var text: String = ARCHETYPES.get(d.archetype, String(d.archetype).capitalize()) + "."
		if d.description != "":
			text += " " + d.description
		if not weak.is_empty():
			text += " Débil a " + ", ".join(weak) + "."
		if not strong.is_empty():
			text += " Resiste " + ", ".join(strong) + "."
		text += dossier(d)
		var mark := UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void:
			ci.draw_arc(c, r - 4, -0.3, PI * 1.6, 24, UiKit.BRASS_DIM, 1.5, true)
			UiGlyphs.diamond(ci, c, r * 0.3, UiKit.FRACTURE if d.boss else UiKit.BRASS, d.boss), 68.0)
		mark.size_flags_vertical = SIZE_SHRINK_BEGIN
		_entry(col, d.display_name, text, mark)

static func dossier(d: EnemyDefinition) -> String:
	var moves := PackedStringArray()
	for action: Dictionary in d.attacks:
		var label := String(action.get("id",EnemyAttacks.shape(action))).capitalize()
		if label not in moves:
			moves.append(label)
	var lines := PackedStringArray()
	if not moves.is_empty():
		lines.append("Ataques: "+", ".join(moves))
	if d.archetype == &"guardian":
		lines.append("Coraza frontal. El n\u00facleo de la espalda es vulnerable. Protege aliados heridos.")
	if d.tags.has(&"escudo"):
		lines.append("Escudo frontal. Flanquealo para evitar la protecci\u00f3n.")
	if d.id == &"adepto_circulo":
		lines.append("Cura primero al aliado con menor porcentaje de vida.")
	var drops := PackedStringArray()
	var table := Database.get_def(&"loot",d.loot_table) as LootTable if d.loot_table != &"" else null
	if table:
		for entry: Dictionary in table.entries + table.materials:
			var id := StringName(entry.get("item",entry.get("id","")))
			var item := Database.get_def(&"item",id) as ItemDefinition
			if item and item.display_name not in drops:
				drops.append(item.display_name)
	lines.append("Bot\u00edn posible: "+(", ".join(drops) if not drops.is_empty() else "seg\u00fan la zona y el nivel"))
	return "\n"+"\n".join(lines)+"\n"
