extends UiScreen
## Discovered spells (element tabs, form × modifier grid), ultimates, collected notes.

const U := preload("res://src/ui/ui2.gd")
const Bank := preload("res://src/ui/banco_hechizos.gd")
const Arbol := preload("res://src/ui/arbol_tecnicas.gd")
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
var arbol: Arbol
var search := ""
var filters: Array = []
var _cam := {}
var _fresh: Array = []
var _fresh_time := 0.0

## Antes que la interfaz: con un cartel de ayuda a la vista, Godot se queda con el primer Esc.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_unhandled_input(event)

func _init() -> void:
	title = "Grimorio"

func setup(d: Dictionary) -> void:
	super(d)
	if GameSession.character.hero_class != "":
		title = "Técnicas · " + GameSession.character.hero_class
	tab = StringName(d.get("tab", tab))
	selected = StringName(d.get("key", GameSession.character.loadout.get(GameSession.character.bar_slot(&"q"), &"fuego.proyectil.ninguno")))
	element = StringName(String(selected).get_slice(".", 0))
	var c := GameSession.character
	if c.hero_class != "":
		# Lo que se abrió desde la última visita se enciende una sola vez.
		var flag := StringName("arbol_visto_" + c.hero_class)
		var seen := int(GameSession.flag(flag, 0))
		for i in SpellFactory.Kit.LEVELS.size():
			if SpellFactory.Kit.LEVELS[i] > seen and SpellFactory.Kit.LEVELS[i] <= c.level:
				_fresh.append(i)
		GameSession.set_flag(flag, c.level)

func _fill() -> void:
	U.compact(self)
	var tabs := [[&"hechizos", "Técnicas" if GameSession.character.hero_class != "" else "Hechizos"], [&"definitivas", "Definitivas"], [&"cronicas", "Crónicas"], [&"ayuda", "Ayuda"]]
	if GameSession.character.hero_class != "":
		tabs.insert(1,[&"escuela","Escuela"])
		tabs.insert(1, [&"ramas", "Especialización"])
	tabs.insert(tabs.size() - 2, [&"configuraciones", "Configuraciones"])
	tabs.insert(tabs.size() - 2, [&"estadisticas", "Estadísticas"])
	body.add_child(U.tabs(tabs, tab,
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
		&"escuela": _school(row)
		&"ramas": _paths(row)
		&"definitivas": _ultimates(row)
		&"cronicas": _lore(row)
		&"configuraciones": _configs(row)
		&"estadisticas": _stats(row)
		_: _spells(row)

const PATH_ART := {"Berserker": &"espada", "Centinela": &"muralla", "Destripador": &"garra", "Alquimista oscuro": &"gota",
	"Sombra": &"luna", "Maestro de ilusiones": &"mascara", "Piromante": &"llama", "Criomante": &"copo",
	"Dominador": &"ojo", "Gravitatorio": &"espiral", "Curación y Soporte": &"hoja", "Tanque": &"raiz"}

## Dos caminos enfrentados: cada uno con su emblema, y una grieta en el medio.
func _paths(row: HBoxContainer) -> void:
	var c := GameSession.character
	var list: Array = SpellFactory.Kit.PATHS.get(c.hero_class, [])
	row.add_theme_constant_override(&"separation", 8)
	for side in list.size():
		if side == 1:
			row.add_child(_divider())
		var path: String = list[side]
		var guide: Array = SpellFactory.Kit.GUIDE[path]
		var active := SpellFactory.Kit.path_for(c) == path
		var tint := Arbol.color_of(c.hero_class) if side == 0 else Arbol.color_of(c.hero_class).lerp(UiKit.BONE, 0.45)
		var panel := U.panel()
		row.add_child(panel[0])
		var col: VBoxContainer = panel[1]
		col.add_child(_emblem(path, tint, active, side))
		for l: Label in [UiKit.title(path + ("  (activa)" if active else ""), UiKit.H2, tint),
				UiKit.wrap_label(guide[0], UiKit.BODY, UiKit.BRASS, 0.0, UiKit.italic()), UiKit.wrap_label(guide[1], UiKit.SMALL + 1)]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			col.add_child(l)
		var preview := CharacterState.new()
		preview.hero_class = c.hero_class
		preview.level = maxi(c.level, SpellFactory.Kit.PATH_LEVEL)
		preview.combat_path = path
		var trio := UiKit.hbox(10)
		for i: int in guide[2]:
			var k := SpellFactory.Kit.key(c.hero_class, i)
			var parts := String(k).split(".")
			var spec := SpellFactory.build(parts[0], parts[1], parts[2], null, preview)
			var one := UiKit.vbox(4)
			one.size_flags_horizontal = SIZE_EXPAND_FILL
			one.tooltip_text = spec.description
			var icon := UiIcon.spell(k, 76.0)
			icon.size_flags_horizontal = SIZE_SHRINK_CENTER
			icon.mouse_filter = MOUSE_FILTER_PASS
			icon.tooltip_text = spec.description
			one.add_child(icon)
			var n := UiKit.wrap_label("%s\nNivel %d" % [spec.name, SpellFactory.Kit.LEVELS[i]], UiKit.SMALL - 2, UiKit.BONE)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			one.add_child(n)
			trio.add_child(one)
		col.add_child(trio)
		var locked := c.level < SpellFactory.Kit.PATH_LEVEL
		var label := "Disponible al nivel 20" if locked else ("Activa" if active else ("En combate" if GameSession.in_combat else "Elegir " + path))
		var button := UiKit.button(label, func() -> void:
			if SpellFactory.Kit.select_path(path):
				rebuild())
		button.name = "rama_%d" % side
		button.disabled = locked or active or GameSession.in_combat
		col.add_child(button)
		var note := UiKit.wrap_label("Cambiás gratis fuera de combate. Conservás tus técnicas.", UiKit.SMALL, UiKit.ASH)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(note)

func _emblem(path: String, tint: Color, active: bool, side: int) -> Control:
	var art := UiKit.spacer(Vector2(1, 250))
	art.draw.connect(func() -> void:
		var at := Vector2(art.size.x / 2.0, 125.0)
		var flip := -1.0 if side else 1.0
		for k in 4:
			art.draw_circle(at, 118.0 - k * 22.0, Color(tint, 0.035 + (0.02 if active else 0.0)))
		art.draw_arc(at, 112, 0, TAU, 72, Color(tint, 0.9 if active else 0.45), 3.0 if active else 1.5, true)
		art.draw_arc(at, 100, 0, TAU, 72, Color(tint, 0.25), 1.0, true)
		for k in 24:
			var d := Vector2.from_angle(TAU * k / 24.0)
			art.draw_line(at + d * 100, at + d * 112, Color(tint, 0.35), 1.5, true)
		# Filos que apuntan al rival.
		for k in 3:
			var y := (k - 1) * 46.0
			art.draw_colored_polygon(PackedVector2Array([at + Vector2(flip * 130, y - 9), at + Vector2(flip * (200 - absf(y)), y), at + Vector2(flip * 130, y + 9)]), Color(tint, 0.3))
		UiGlyphs.motif(art, PATH_ART.get(path, &"estrella"), at, 70.0, tint.lightened(0.2), 6.0))
	art.mouse_filter = MOUSE_FILTER_IGNORE
	art.resized.connect(art.queue_redraw)
	return art

func _divider() -> Control:
	var d := UiKit.spacer(Vector2(46, 1))
	d.size_flags_vertical = SIZE_EXPAND_FILL
	d.draw.connect(func() -> void:
		var pts := PackedVector2Array()
		for k in 17:
			pts.append(Vector2(23 + (sin(k * 2.7) * 13.0 if k % 16 else 0.0), d.size.y * k / 16.0))
		d.draw_polyline(pts, Color(UiKit.FRACTURE, 0.18), 12.0, true)
		d.draw_polyline(pts, UiKit.FRACTURE, 2.0, true))
	return d

func _spells(row: HBoxContainer) -> void:
	var c := GameSession.character
	if c.hero_class != "":
		_techniques(row, c)
		return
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

func _techniques(row: HBoxContainer, c: CharacterState) -> void:
	row.add_theme_constant_override(&"separation", 20)
	if SpellFactory.Kit.index(c.hero_class, selected) < 0:
		selected = SpellFactory.Kit.key(c.hero_class, 0)
	var left := UiKit.vbox(10)
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(left)

	var bar := U.flow(8)
	var box := LineEdit.new()
	box.name = "buscar"
	box.placeholder_text = "Buscar técnica"
	box.text = search
	box.clear_button_enabled = true
	box.custom_minimum_size.x = 250
	box.text_changed.connect(func(t: String) -> void:
		search = t
		arbol.apply_filter(search, filters))
	bar.add_child(box)
	for cat: Array in Arbol.CATS:
		var id: StringName = cat[0]
		var b := UiKit.button(cat[1])
		b.name = "filtro_" + id
		b.toggle_mode = true
		b.button_pressed = id in filters
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.SMALL - 1))
		b.toggled.connect(func(on: bool) -> void:
			if on:
				filters.append(id)
			else:
				filters.erase(id)
			arbol.apply_filter(search, filters))
		bar.add_child(b)
	var centre := UiKit.button("Centrar", func() -> void: arbol.center())
	centre.name = "centrar"
	centre.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.SMALL - 1))
	bar.add_child(centre)
	left.add_child(bar)

	arbol = Arbol.new(c, _fresh)
	arbol._fresh_time = _fresh_time
	arbol.selected = SpellFactory.Kit.index(c.hero_class, selected)
	if not _cam.is_empty():
		arbol.set_camera(_cam.pan, _cam.zoom)
	arbol.picked.connect(func(i: int) -> void:
		selected = SpellFactory.Kit.key(c.hero_class, i)
		_show(selected))
	arbol.tree_exiting.connect(func() -> void:
		_fresh_time = arbol._fresh_time
		if not arbol._need_center:
			_cam = {"pan": arbol.pan, "zoom": arbol.zoom})
	left.add_child(arbol)
	if get_viewport_rect().size.y < 1000.0:
		arbol.custom_minimum_size.y = 240
	arbol.apply_filter(search, filters)
	if c.can_use_bars():
		var tabs := UiKit.hbox(6)
		tabs.alignment = BoxContainer.ALIGNMENT_CENTER
		for i in CharacterState.BAR_COUNT:
			var tab_button := UiKit.button("Barra %d" % (i + 1), _switch_bar.bind(i))
			tab_button.add_theme_font_size_override(&"font_size", UiKit.fs(15))
			tab_button.toggle_mode = true
			tab_button.button_pressed = c.skill_bar == i
			tab_button.tooltip_text = "Barra %d · Clic derecho sobre una técnica equipada para quitarla" % (i + 1)
			tabs.add_child(tab_button)
		left.add_child(tabs)
	left.add_child(_hotbar(c))

	var panel := UiFrame.new(22.0, 0.0, false)
	panel.custom_minimum_size.x = 500
	row.add_child(panel)
	_detail = UiKit.vbox(9)
	panel.add_child(UiKit.scroll(_detail))
	_show(selected)
	hint("Arrastrar", "Mover")
	hint("Rueda", "Zoom")
	hint("C", "Centrar")
	hint("Atajo", "Asignar")
	if c.can_use_bars():
		hint("Clic derecho", "Quitar")

## Los seis lugares de la barra: se les arrastra una técnica o se toca para poner la elegida.
func _switch_bar(index: int) -> void:
	GameSession.character.select_bar(index)
	rebuild()

func _clear_slot(base: StringName) -> void:
	var c := GameSession.character
	if c.can_use_bars() and c.loadout.erase(c.bar_slot(base)):
		EventBus.loadout_changed.emit()
		rebuild()

func _hotbar(c: CharacterState) -> Control:
	var row := UiKit.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for slot: Array in Bank.SLOTS:
		var b := BarSlot.new()
		b.book = self
		b.slot = slot[0]
		b.name = "barra_" + slot[0]
		b.key_text = Bank._slot_text(slot[0])
		b.spell = c.loadout.get(c.bar_slot(slot[0]), &"")
		b.blocked = slot[2] != &"" and not GameSession.stats.has_flag(slot[2])
		b.tooltip_text = "Todavía no abriste este lugar." if b.blocked else (
			SpellFactory.Kit.title(c.hero_class, SpellFactory.Kit.index(c.hero_class, b.spell)) if SpellFactory.Kit.index(c.hero_class, b.spell) >= 0 else "Vacío")
		b.pressed.connect(func() -> void: assign(slot[0], selected))
		if c.can_use_bars() and b.spell != &"":
			b.tooltip_text += "\nClic derecho para quitar"
			b.gui_input.connect(func(ev: InputEvent) -> void:
				if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
					_clear_slot(b.slot))
		row.add_child(b)
	return row

func slot_open(slot: StringName) -> bool:
	for s: Array in Bank.SLOTS:
		if s[0] == slot:
			return s[2] == &"" or GameSession.stats.has_flag(s[2])
	return false

func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if arbol == null or not is_instance_valid(arbol) or not k.pressed or k.echo:
		return
	var action := SettingsService.skill_for(event)
	var c := GameSession.character
	for i in (30 if c.can_use_bars() else 6):
		if action == CharacterState.action_at(i):
			get_viewport().set_input_as_handled()
			c.select_bar(floori(i / 6.0))
			assign(CharacterState.LOADOUT_KEYS[i % 6], selected)
			return
	match k.keycode:
		KEY_C: arbol.center()
		KEY_PLUS, KEY_KP_ADD, KEY_EQUAL: arbol.zoom_at(arbol.size / 2.0, 1.15)
		KEY_MINUS, KEY_KP_SUBTRACT: arbol.zoom_at(arbol.size / 2.0, 1.0 / 1.15)
		_: return
	get_viewport().set_input_as_handled()

class BarSlot:
	extends Button
	var book: Control
	var slot: StringName
	var key_text := ""
	var spell: StringName
	var blocked := false

	func _init() -> void:
		custom_minimum_size = Vector2(78, 92)
		focus_entered.connect(func() -> void: UiKit.sound(&"mover"))

	func _draw() -> void:
		var c := Vector2(size.x / 2.0, 36)
		draw_circle(c, 32, Color(UiKit.OBSIDIAN, 0.9))
		draw_arc(c, 32, 0, TAU, 40, UiKit.BONE if has_focus() or is_hovered() else (UiKit.BRASS if not blocked else UiKit.BRASS_DIM), 2.0, true)
		if blocked:
			draw_arc(c + Vector2(0, -5), 8, PI, TAU, 12, UiKit.ASH, 2.0, true)
			draw_rect(Rect2(c + Vector2(-12, -5), Vector2(24, 17)), UiKit.ASH, false, 2.0)
		elif spell != &"":
			UiGlyphs.spell(self, spell, c, 29.0)
		draw_string(UiKit.bold(), Vector2(0, size.y - 6), key_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, UiKit.fs(18), UiKit.BONE)

	func _can_drop_data(_at: Vector2, d: Variant) -> bool:
		return not blocked and d is Dictionary and d.has("tech")

	func _drop_data(_at: Vector2, d: Variant) -> void:
		book.assign(slot, d.tech)

func _first_focus() -> Control:
	var b := body.find_child("h_" + String(selected).replace(".", "_"), true, false) as Control
	return b if b else super()

func _show(k: StringName) -> void:
	U.clear(_detail)
	var s := U.spec(k)
	if s == null:
		return
	var c := GameSession.character
	if c.hero_class == "" and not c.grimoire.has(k):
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
	if c.hero_class != "" and s.technique != "":
		_show_technique(k, s, c)
		return
	_detail.add_child(UiKit.wrap_label(s.name, UiKit.H2, s.color.lightened(0.25), 0.0, UiKit.display()))
	_detail.add_child(UiKit.wrap_label(s.description, UiKit.SMALL + 1, UiKit.ASH, 0.0, UiKit.italic()))
	_detail.add_child(UiKit.rule())
	if s.technique != "":
		_detail.add_child(U.line("Tipo", String(k).get_slice(".", 0).capitalize()))
	for e: Array in U.spell_numbers(s):
		_detail.add_child(U.line(e[0], e[1]))
	_usage(k, c)

func _usage(k: StringName, c: CharacterState) -> void:
	var g: Dictionary = c.grimoire.get(k, {})
	_detail.add_child(U.line("Veces lanzado", str(int(g.get(&"casts", 0)))))
	_detail.add_child(U.line("Muertes", str(int(g.get(&"kills", 0)))))
	_assign_row(k, c)

func _assign_row(k: StringName, c: CharacterState) -> void:
	_detail.add_child(UiKit.title("Asignar a barra %d" % (c.skill_bar + 1), UiKit.BODY + 2))
	var row := HFlowContainer.new()
	row.add_theme_constant_override(&"h_separation", 8)
	row.add_theme_constant_override(&"v_separation", 8)
	for slot: Array in Bank.SLOTS:
		var b := UiKit.button(Bank._slot_text(slot[0]), assign.bind(slot[0], k))
		b.name = "slot_" + slot[0]
		b.toggle_mode = true
		b.button_pressed = c.loadout.get(c.bar_slot(slot[0]), &"") == k
		b.disabled = slot[2] != &"" and not GameSession.stats.has_flag(slot[2])
		row.add_child(b)
	_detail.add_child(row)

const CAT_NAMES := {&"dano": "Daño", &"movilidad": "Movilidad", &"defensa": "Defensa", &"curacion": "Curación", &"control": "Control"}

## Cadenas en las que participa la técnica: [texto del premio, índices].
static func chains(role: String, i: int) -> Array:
	var out: Array = []
	if i < 6:
		var start := 0 if i < 3 else 3
		out.append(["Cadencia: +15 % de daño por 5 s" if start == 0 else "Impulso: +15 de movimiento y +20 de velocidad por 6 s",
			[start, start + 1, start + 2], "6 s por paso"])
	for path: String in SpellFactory.Kit.PATHS[role]:
		var seq: Array = SpellFactory.Kit.GUIDE[path][2]
		if i in seq:
			var flow: Array = SpellFactory.Kit.FLOW[path]
			out.append(["%s: +%d de %s por 6 s" % [path, roundi(SpellFactory.Kit.flow_value(path)), flow[2]], seq, "con la rama activa"])
	return out

func _show_technique(k: StringName, s: SpellSpec, c: CharacterState) -> void:
	var kit := SpellFactory.Kit
	var i := kit.index(c.hero_class, k)
	var open := kit.allowed(c, k)
	var tint := Arbol.color_of(c.hero_class).lightened(0.2)
	var head := UiKit.hbox(14)
	head.add_child(UiIcon.spell(k, 72.0))
	var names := UiKit.vbox(0)
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	names.add_child(UiKit.wrap_label(s.name, UiKit.H3 + 4, tint, 0.0, UiKit.display()))
	var tags := PackedStringArray(Arbol.categories(c.hero_class, i).map(func(t: StringName) -> String: return CAT_NAMES[t]))
	names.add_child(UiKit.wrap_label(", ".join(tags) + ". " + ("Desbloqueada" if open else "Se abre en el nivel %d" % kit.LEVELS[i]), UiKit.SMALL, UiKit.GOOD if open else UiKit.ASH))
	head.add_child(names)
	_detail.add_child(head)
	var preview := Preview.new(s, c, tint)
	preview.name = "vista"
	_detail.add_child(preview)
	_detail.add_child(UiKit.wrap_label(s.description, UiKit.SMALL, UiKit.BONE, 0.0, UiKit.italic()))
	if open:
		_assign_row(k, c)
	_detail.add_child(UiKit.rule())
	var resource: String = kit.RESOURCES[c.hero_class]
	for e: Array in U.spell_numbers(s):
		var costs: bool = e[0] == "Maná"
		_detail.add_child(U.line("Cuesta " + resource.to_lower() if costs else e[0], e[1]))

	_detail.add_child(UiKit.title("Cómo evoluciona", UiKit.BODY + 2))
	for rank in range(1, 4):
		var at: int = kit.LEVELS[i] + rank * 10
		_detail.add_child(U.line("Nivel %d, maestría %d" % [at, rank], "+%d %% daño y barrera, −%d %% recarga" % [rank * 6, rank * 3],
			UiKit.GOOD if c.level >= at else UiKit.ASH, UiKit.SMALL))

	var links := chains(c.hero_class, i)
	if not links.is_empty():
		_detail.add_child(UiKit.title("Combos", UiKit.BODY + 2))
	for n in links.size():
		var link: Array = links[n]
		var steps := PackedStringArray((link[1] as Array).map(func(j: int) -> String: return kit.title(c.hero_class, j)))
		var b := UiKit.button(" → ".join(steps), func() -> void: arbol.highlight = link[1])
		b.name = "combo_%d" % n
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.SMALL - 1))
		_detail.add_child(b)
		_detail.add_child(UiKit.wrap_label(link[0] + ", " + link[2], UiKit.SMALL - 2, UiKit.BRASS))
	if arbol and is_instance_valid(arbol):
		arbol.highlight = links[0][1] if not links.is_empty() else []
	var g: Dictionary = c.grimoire.get(k, {})
	var hurt: Dictionary = c.damage_log.get(k, {})
	if not hurt.is_empty():
		_detail.add_child(U.line("Daño hecho", UiKit.amount(hurt[&"dano"]), UiKit.BONE, UiKit.SMALL))
		_detail.add_child(U.line("Golpe más fuerte", UiKit.amount(hurt[&"mayor"]), UiKit.BONE, UiKit.SMALL))
	if open:
		_detail.add_child(U.line("Veces lanzado", str(int(g.get(&"casts", 0))), UiKit.BONE, UiKit.SMALL))

## El cuerpo haciendo la técnica y, al lado, su forma y alcance vistos desde arriba.
class Preview:
	extends Control
	var spec: SpellSpec
	var tint: Color
	var _figure: UiFigure
	var _t := 0.0
	const LOOP := 1.8
	const FIG := 150.0

	func _init(s: SpellSpec, c: CharacterState, color: Color) -> void:
		spec = s
		tint = color
		custom_minimum_size = Vector2(440, 210)
		clip_contents = true
		mouse_filter = MOUSE_FILTER_IGNORE
		process_mode = Node.PROCESS_MODE_ALWAYS
		_figure = UiFigure.new(Vector2(FIG, 210))
		_figure.mouse_filter = MOUSE_FILTER_IGNORE
		_figure.body.set_look(c.look)
		_figure.dress(c.equipment)
		_figure.set_stance(c.hero_class)
		add_child(_figure)

	func _process(delta: float) -> void:
		_t = fmod(_t + delta, LOOP)
		# Carga, golpe y vuelta.
		_figure.strike = smoothstep(0.25, 0.45, _t) - smoothstep(0.9, 1.4, _t)
		_figure.wind = smoothstep(0.0, 0.25, _t) - smoothstep(0.25, 0.4, _t)
		_figure.magic = not spec.physical
		queue_redraw()

	func _draw() -> void:
		var area := Rect2(FIG + 8, 0, size.x - FIG - 8, size.y)
		draw_rect(area, Color(UiKit.OBSIDIAN, 0.85))
		draw_rect(area, Color(UiKit.BRASS_DIM, 0.7), false, 1.0)
		var reach := maxf(maxf(spec.range, spec.radius + (spec.range if spec.form == &"area" else 0.0)), maxf(spec.dash.length(), 4.0))
		var around := spec.range <= 0.0
		var k := (minf(area.size.x, area.size.y) * 0.44 if around else area.size.x - 62.0) / reach
		if around:
			k = minf(area.size.x, area.size.y) * 0.44 / maxf(spec.radius, reach if spec.radius <= 0.0 else spec.radius)
		var me := area.position + (area.size / 2.0 if around else Vector2(26, area.size.y / 2.0))
		var target := me + Vector2(maxf(spec.range, spec.dash.length()) * k, 0)
		var go := clampf((_t - 0.4) / 0.5, 0.0, 1.0)
		var after := clampf((_t - 0.9) / 0.6, 0.0, 1.0)
		var alive := _t > 0.4 and _t < 1.5
		# Metros de referencia.
		for m in range(1, int(reach) + 1, maxi(1, int(reach / 6.0))):
			draw_line(me + Vector2(m * k, -3), me + Vector2(m * k, 3), Color(UiKit.ASH, 0.35), 1.0)
		if spec.dash != Vector2.ZERO:
			var to := me + Vector2(spec.dash.y, spec.dash.x) * k
			draw_dashed_line(me, to, Color(tint, 0.6), 2.0, 7.0)
			draw_circle(me.lerp(to, go), 9, tint)
		elif spec.stealth > 0.0:
			draw_circle(me, 10, Color(UiKit.BONE, 1.0 - 0.85 * go))
			for n in 7:
				draw_circle(me + Vector2.from_angle(n * 0.9 + _t) * (12 + 26 * go), 14 * go, Color(tint, 0.14 * (1.0 - after)))
		elif spec.form == &"escudo":
			if _t > 0.35:
				for n in 2:
					draw_arc(me, 24 + n * 9 + sin(_t * 9.0) * 2.0, -PI * 0.55, PI * 0.55, 30, Color(tint, 0.9 - n * 0.45), 5.0 - n * 2, true)
		elif spec.form == &"area":
			var at := me if around else target
			var r := maxf(spec.radius, 1.0) * k
			draw_arc(at, r, 0, TAU, 56, Color(tint, 0.45), 1.5, true)
			if alive:
				draw_circle(at, r * go, Color(tint, 0.3 * (1.0 - after)))
				draw_arc(at, r * go, 0, TAU, 56, Color(tint, 1.0 - after), 4.0, true)
		elif spec.form == &"rayo":
			draw_dashed_line(me, target, Color(tint, 0.3), 1.0, 5.0)
			if alive:
				draw_line(me, me.lerp(target, minf(1.0, go * 2.5)), Color(tint, 1.0 - after), 7.0, true)
				draw_line(me, me.lerp(target, minf(1.0, go * 2.5)), Color(UiKit.BONE, 1.0 - after), 2.0, true)
		else:
			var shots := clampi(spec.count, 1, 7)
			for n in shots:
				var off := Vector2(0, (n - (shots - 1) / 2.0) * 22.0)
				draw_dashed_line(me, target + off, Color(tint, 0.25), 1.0, 5.0)
				if alive and go < 1.0:
					var head := me.lerp(target + off, go)
					draw_line(head.lerp(me, 0.18), head, Color(tint, 0.6), 3.0, true)
					draw_circle(head, 6, tint.lightened(0.3))
		if alive and go >= 1.0 and spec.damage > 0.0 and spec.form != &"area":
			var burst := spec.radius * k if spec.radius > 0.0 else 18.0
			draw_arc(target, burst * (0.3 + after), 0, TAU, 40, Color(UiKit.BONE, 1.0 - after), 3.0, true)
		if not around:
			draw_circle(target, 8, Color(UiKit.BAD, 0.85))
		if spec.stealth <= 0.0 and spec.dash == Vector2.ZERO:
			draw_circle(me, 10, UiKit.BONE)
		var text := ""
		if spec.range > 0.0:
			text = "Alcance %s m" % U._num(spec.range)
		if spec.radius > 0.0:
			text += ("   " if text else "") + "Radio %s m" % U._num(spec.radius)
		if text == "":
			text = "Sobre vos" if spec.dash == Vector2.ZERO else "Desplazamiento %s m" % U._num(spec.dash.length())
		draw_string(UiKit.bold(), area.position + Vector2(10, area.size.y - 10), text, HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 16, UiKit.fs(17), UiKit.ASH)

func assign(slot: StringName, k: StringName) -> void:
	if GameSession.character.hero_class != "" and not SpellFactory.Kit.allowed(GameSession.character, k):
		return
	if not slot_open(slot):
		return
	GameSession.character.loadout[GameSession.character.bar_slot(slot)] = k
	EventBus.loadout_changed.emit()
	QuestService.notify(&"tutorial_action", &"crear_hechizo")
	UiKit.sound(&"equipar")
	rebuild()

func _ultimates(row: HBoxContainer) -> void:
	var p := U.panel()
	row.add_child(p[0])
	var col: VBoxContainer = p[1]
	var role := GameSession.character.hero_class
	if SpellCaster.ClassUlt.KIT.has(role):
		var skill: Array = SpellCaster.ClassUlt.KIT[role]
		var unlocked := GameSession.stats.has_flag(&"def_meteoritos")
		col.add_child(UiKit.wrap_label(skill[1], UiKit.H3, Arbol.color_of(role)))
		col.add_child(UiKit.wrap_label("Equipada automáticamente · %s" % UiKit.key_label(&"definitiva") if unlocked else "Se desbloquea al nivel 35", UiKit.SMALL, UiKit.BRASS))
		col.add_child(UiKit.wrap_label(skill[3], UiKit.SMALL, UiKit.BONE))
		col.add_child(UiKit.wrap_label("Infligí daño para llenar el medidor. Cada hito de definitiva posterior suma un 15 % de daño.", UiKit.SMALL, UiKit.ASH))
		return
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
	if SpellCaster.ClassUlt.KIT.has(GameSession.character.hero_class):
		return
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

const TRIALS := "res://src/world/tutorial/trials.gd"

## Los pasos de la prueba de clase según la tabla de trials.gd; vacío si no existe o no tiene esa clase.
static func trial_steps(role: String) -> Array:
	if not ResourceLoader.exists(TRIALS):
		return []
	var table: Dictionary = (load(TRIALS) as Script).get_script_constant_map().get("TRIALS", {})
	return table.get(role, {}).get("steps", [])

## El motor de la prueba, solo si estás cerca del instructor (ahí aparecen los rivales).
func _trial_here() -> ClassTrial:
	var trial := get_tree().get_first_node_in_group(&"class_trial") as ClassTrial
	if trial == null or not is_instance_valid(trial.instructor) or not is_instance_valid(GameSession.player):
		return null
	var near := (GameSession.player as Node3D).global_position.distance_to(trial.instructor.global_position) < 40.0
	return trial if near and not GameSession.in_combat else null

func _trials(row: HBoxContainer, role: String, steps: Array) -> void:
	var p := U.panel()
	row.add_child(p[0])
	var col: VBoxContainer = p[1]
	col.add_child(UiKit.title("Lecciones de " + role, UiKit.H2))
	var trial := _trial_here()
	col.add_child(UiKit.wrap_label("Repetí la que quieras." if trial else "Para repetir una lección, acercate a tu instructor.", UiKit.SMALL, UiKit.BRASS))
	col.add_child(UiKit.wrap_label("Al elegir especialización, tu instructor te da una lección corta de la rama.", UiKit.SMALL, UiKit.ASH))
	var done := bool(GameSession.flag(&"prueba_hecha", false))
	var reached := int(GameSession.flag(&"prueba_paso", 0))
	for i in steps.size():
		var step: Dictionary = steps[i]
		var line := UiKit.hbox(14)
		var text := UiKit.vbox(0)
		text.size_flags_horizontal = SIZE_EXPAND_FILL
		text.add_child(UiKit.wrap_label("%d. %s" % [i + 1, step.get("text", "")], UiKit.BODY, UiKit.BONE if done or i <= reached else UiKit.ASH))
		text.add_child(UiKit.keyed(String(step.get("hint", "")), UiKit.SMALL - 2, UiKit.ASH, 700.0))
		line.add_child(text)
		var b := UiKit.button("Repetir", func() -> void:
			UiManager.close()
			trial.repetir(i))
		b.name = "repetir_%d" % i
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		b.disabled = trial == null or not (done or i <= reached)
		line.add_child(b)
		col.add_child(line)

func _school(row: HBoxContainer) -> void:
	var role := GameSession.character.hero_class
	var steps := trial_steps(role)
	if not steps.is_empty():
		_trials(row, role, steps)

# --- Configuraciones ---

const CONFIG_ERRORS := {&"en_combate": "No se puede cambiar en combate.", &"lleno": "Ya tenés las diez. Borrá una para guardar otra."}

func _configs(row: HBoxContainer) -> void:
	var c := GameSession.character
	var p := U.panel()
	row.add_child(p[0])
	var col: VBoxContainer = p[1]
	col.add_child(UiKit.title("Configuraciones", UiKit.H2))
	col.add_child(UiKit.wrap_label("Cada una guarda tus barras, tu especialización, tus talentos y tus consumibles. Se cambian fuera de combate, acá o con la tecla %s." % UiKit.key_label(&"cambiar_config"), UiKit.SMALL, UiKit.ASH))
	var add := UiKit.button("Guardar lo que tengo puesto", func() -> void:
		var err := ConfigService.save_new()
		if err != &"":
			U.fail(CONFIG_ERRORS.get(err, ""))
		rebuild())
	add.name = "config_nueva"
	add.disabled = c.configs.size() >= ConfigService.MAX
	col.add_child(add)
	if c.configs.is_empty():
		col.add_child(U.empty("Todavía no guardaste ninguna."))
	for i in c.configs.size():
		col.add_child(_config_row(i, c))

func _config_row(i: int, c: CharacterState) -> Control:
	var kept: Dictionary = c.configs[i]
	var box := UiKit.vbox(6)
	var line := UiKit.hbox(10)
	var field := LineEdit.new()
	field.name = "config_nombre_%d" % i
	field.text = kept[&"nombre"]
	field.max_length = ConfigService.NAME_LENGTH
	field.size_flags_horizontal = SIZE_EXPAND_FILL
	field.text_changed.connect(func(t: String) -> void: ConfigService.rename(i, t))
	line.add_child(field)
	var about := PackedStringArray()
	if i == c.config:
		about.append("En uso")
	if String(kept[&"rama"]) != "":
		about.append(kept[&"rama"])
	line.add_child(UiKit.label(". ".join(about), UiKit.SMALL, UiKit.GOOD if i == c.config else UiKit.ASH))
	var use := UiKit.button("Usar", func() -> void:
		var err := ConfigService.use(i)
		if err != &"":
			U.fail(CONFIG_ERRORS.get(err, ""))
		rebuild())
	use.name = "config_usar_%d" % i
	use.disabled = GameSession.in_combat
	var update := UiKit.button("Actualizar", func() -> void:
		ConfigService.update(i)
		UiKit.sound(&"equipar")
		rebuild())
	update.name = "config_actualizar_%d" % i
	var remove := UiKit.button("Borrar", func() -> void:
		ConfigService.remove(i)
		rebuild())
	remove.name = "config_borrar_%d" % i
	for b: Button in [use, update, remove]:
		line.add_child(b)
	box.add_child(line)
	var icons := UiKit.hbox(4)
	for n in CharacterState.BAR_COUNT * CharacterState.BAR_SIZE:
		var k := StringName(kept[&"barra"].get(CharacterState.slot_at(n), &""))
		if "." in k:
			icons.add_child(UiIcon.spell(k, 34.0))
	box.add_child(icons)
	box.add_child(UiKit.rule())
	return box


# --- Estadísticas ---

var _whole := false

func _stats(row: HBoxContainer) -> void:
	var c := GameSession.character
	var p := U.panel()
	row.add_child(p[0])
	var col: VBoxContainer = p[1]
	var log := GameSession.damage
	col.add_child(U.tabs([[&"pelea", "Última pelea"], [&"total", "Total"]], &"total" if _whole else &"pelea", func(id: StringName) -> void:
		_whole = id == &"total"
		rebuild()))
	var book: Dictionary = c.damage_log if _whole else log.fight
	var list := DamageLog.ranking(book)
	if list.is_empty():
		col.add_child(U.empty("Peleá con algo y volvé: acá vas a ver cuánto daño hizo cada técnica."))
		return
	var sum := 0.0
	for e: Array in list:
		sum += float(e[1][&"dano"])
	col.add_child(UiKit.wrap_label("%s de daño" % UiKit.amount(sum) if _whole else "%s de daño en %d s. %s por segundo." % [UiKit.amount(sum), roundi(log.seconds()), UiKit.amount(sum / log.seconds())], UiKit.BODY, UiKit.BRASS))
	var grid := GridContainer.new()
	grid.name = "tabla_dano"
	var heads := ["Técnica", "Daño", "Parte", "Golpes", "Críticos", "Promedio", "Mayor", "Bajas"]
	if not _whole:
		heads.append("Por segundo")
	grid.columns = heads.size()
	grid.add_theme_constant_override(&"h_separation", 26)
	grid.add_theme_constant_override(&"v_separation", 8)
	for h: String in heads:
		grid.add_child(UiKit.label(h, UiKit.SMALL, UiKit.BRASS, UiKit.bold()))
	for e: Array in list:
		var d: Dictionary = e[1]
		var hits := maxi(1, int(d[&"golpes"]))
		var name_box := UiKit.hbox(10)
		name_box.size_flags_horizontal = SIZE_EXPAND_FILL
		if "." in e[0]:
			name_box.add_child(UiIcon.spell(e[0], 32.0))
		name_box.add_child(UiKit.label(DamageLog.title(e[0], c.hero_class), UiKit.BODY))
		grid.add_child(name_box)
		var cells := [UiKit.amount(d[&"dano"]), "%d %%" % roundi(e[2] * 100.0), UiKit.amount(hits), "%d %%" % roundi(100.0 * int(d[&"criticos"]) / hits),
			UiKit.amount(float(d[&"dano"]) / hits), UiKit.amount(d[&"mayor"]), str(int(d[&"bajas"]))]
		if not _whole:
			cells.append(UiKit.amount(float(d[&"dano"]) / log.seconds()))
		for t: String in cells:
			var l := UiKit.label(t, UiKit.BODY)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			grid.add_child(l)
	col.add_child(grid)
	if _whole:
		var wipe := UiKit.button("Empezar de cero", func() -> void:
			c.damage_log.clear()
			rebuild())
		wipe.name = "borrar_dano"
		col.add_child(wipe)
