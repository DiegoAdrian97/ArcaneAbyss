class_name UiKit
extends RefCounted
## ABYSS UI KIT — "an unfinished spell". Layout is authored at 1920x1080 (canvas_items stretch).
## NEW SCREEN: script `extends UiScreen`; set `title` in _init(); fill `body` in _fill(); call
##   `hint("Tecla", "acción")` for the footer; `rebuild()` after data changes (focus is restored by
##   node name, so give focusables a stable `name`). Scene = Control root + script in scenes/ui/<id>.tscn.
## COLORS: OBSIDIAN SLATE SLATE_HI BRASS BRASS_DIM BONE ASH FRACTURE(only loud accent) GOOD BAD
##   HEALTH MANA STAMINA; ELEMENT[id]; RARITY[id] / RARITY_NAMES[id]. Element colors only for magic.
## TYPE: sizes H1 H2 H3 BODY SMALL through fs(n) (applies accessibility text_size). Fonts: display(),
##   italic(), font(), bold() (tabular lining figures). Theme variations: &"Title" &"Heading" &"Muted".
## BUILDERS: label(text, size, color) · title(text, size) · wrap_label(text, size, color, width) · button(text, callback) · flat_button()
##   · vbox(sep) · hbox(sep) · scroll(child) · rule() · spacer() · choice(options, current, callback)
##   · toggle(on, callback) · slider(min, max, step, value, callback, fmt) · confirm(parent, text, ok, cb)
## PANELS: UiFrame.new(padding, crack 0..1) animated brass frame; theme PanelContainer is a quiet box.
## BARS: UiBar.new(color, size).set_value(cur, max). ITEMS: UiSlot. ICONS: UiIcon.spell(key, size),
##   UiIcon.rune(id, size, color), UiIcon.item(def, size). Low level: UiGlyphs.*
## SOUND: sound(&"mover"|"aceptar"|"cancelar"|"abrir"|"cerrar"|"equipar"|"error"|"pagina").
## TEXT: stat_name(id), stat_value(id, v, signed), RESOURCE_NAMES, key_label(action), time_text(s).
## Never decide gameplay here: listen to EventBus, call services.

const OBSIDIAN := Color("0d0e13")
const SLATE := Color("191c25")
const SLATE_HI := Color("272b38")
const BRASS := Color("b0905a")
const BRASS_DIM := Color("62533a")
const BONE := Color("e8e0cc")
const ASH := Color("a8a296")
const FRACTURE := Color("ff2fb3")
const GOOD := Color("93c46c")
const BAD := Color("ea6a55")
const HEALTH := Color("b3363b")
const MANA := Color("4a7fc4")
const STAMINA := Color("8a9a50")
const ELEMENT := {&"fuego": Color("ff7a1a"), &"hielo": Color("4fe3ff"), &"electricidad": Color("a56bff"),
	&"oscuridad": Color("8a3fd6"), &"arcano": Color("ff2fb3"), &"gravedad": Color("5a5cff"), &"fisico": Color("e8e0cc"),
	&"veneno": Color("8fd14a"), &"fisico_dot": Color("e0503f")}
const RARITY := {&"comun": Color("b9b4a8"), &"magico": Color("5a8dff"), &"raro": Color("f2d04e"), &"conjunto": Color("3fd98a"),
	&"legendario": Color("ff8a2a"), &"mitico": Color("e0335a")}
const RARITY_NAMES := {&"comun": "Común", &"magico": "Mágico", &"raro": "Raro", &"conjunto": "Conjunto", &"legendario": "Legendario", &"mitico": "Mítico"}
const SLOT_NAMES := {&"arma_principal": "Arma principal", &"arma_secundaria": "Mano secundaria", &"cabeza": "Cabeza",
	&"torso": "Torso", &"manos": "Manos", &"piernas": "Piernas", &"botas": "Botas", &"amuleto": "Amuleto",
	&"anillo": "Anillo", &"anillo_1": "Anillo izquierdo", &"anillo_2": "Anillo derecho"}
const RESOURCE_NAMES := {&"oro": "Oro", &"madera": "Madera", &"mineral": "Mineral", &"esencia": "Esencia",
	&"fragmento_runa": "Fragmento de runa", &"hierba": "Hierba", &"fragmento_fuego": "Fragmento ígneo",
	&"fragmento_hielo": "Fragmento glacial", &"fragmento_electricidad": "Fragmento voltaico",
	&"fragmento_oscuridad": "Fragmento sombrío", &"fragmento_arcano": "Fragmento arcano", &"fragmento_gravedad": "Fragmento gravítico"}
const REGION_NAMES := {&"desierto_cristal":"Desierto de Cristal", &"cumbres_eternas":"Cumbres Eternas",
	&"pantano_almas":"Pantano de las Almas", &"archipielago":"Archipiélago Celestial", &"calcinadas":"Tierras Calcinadas",
	&"sumergido":"Reino Sumergido", &"dimension_vacio":"Dimensión del Vacío",
	&"valle": "Valle de Ceniza", &"ciudad": "Ciudad de las Agujas", &"agujas": "Ciudad de las Agujas",
	&"pantano": "Marjal de los Ecos", &"marjal": "Marjal de los Ecos", &"montana": "Cordillera de Cristal", &"cordillera": "Cordillera de Cristal", &"cripta": "Cripta de la Fractura", &"abismo": "El Abismo"}
const ACTION_NAMES := {&"cambiar_config": "Siguiente configuración", &"accion_clase":"Acción de clase", &"elegir_forma":"Elegir forma", &"hombro":"Cambiar hombro", &"mover_adelante": "Avanzar", &"mover_atras": "Retroceder", &"mover_izquierda": "Izquierda",
	&"mover_derecha": "Derecha", &"saltar": "Saltar", &"esquivar": "Esquivar", &"correr": "Correr", &"atacar": "Atacar",
	&"secundario": "Bloquear / secundario", &"habilidad_q": "Habilidad 1", &"habilidad_e": "Habilidad 2",
	&"definitiva": "Definitiva", &"rapido_1": "Acceso rápido 1", &"rapido_2": "Acceso rápido 2",
	&"rapido_3": "Acceso rápido 3", &"rapido_4": "Acceso rápido 4",
	&"interactuar": "Interactuar", &"luz": "Luz", &"guardar_arma": "Guardar arma", &"montura": "Montura", &"cambiar_camara": "Cambiar cámara",
	&"consumible_1": "Consumible 1", &"consumible_2": "Consumible 2", &"consumible_3": "Consumible 3",
	&"inventario": "Inventario", &"grimorio": "Grimorio", &"talentos": "Talentos", &"mapa": "Mapa",
	&"misiones": "Misiones", &"personaje": "Personaje", &"construir": "Construir", &"pausa": "Pausa"}
const STAT_NAMES := {&"vida_max": "Vida", &"mana_max": "Maná", &"resistencia_max": "Resistencia", &"vida_regen": "Vida por segundo",
	&"mana_regen": "Regeneración de maná", &"resistencia_regen": "Resistencia por segundo", &"armadura": "Armadura",
	&"poder_magico": "Poder mágico", &"dano_arma": "Daño de arma", &"dano_arma_pct": "Daño con armas",
	&"critico_prob": "Probabilidad de crítico", &"critico_dano": "Daño crítico", &"vel_mov": "Velocidad de movimiento",
	&"vel_ataque": "Velocidad de ataque", &"vel_lanzamiento": "Velocidad de lanzamiento",
	&"reduccion_enfriamiento": "Reducción de recarga", &"reduccion_costo": "Reducción de costo",
	&"radio_area_pct": "Radio de área", &"duracion_pct": "Duración de efectos", &"vel_proyectil_pct": "Velocidad de proyectil",
	&"saltos_extra": "Saltos de cadena", &"proyectiles_extra": "Proyectiles extra", &"robo_vida": "Robo de vida",
	&"mana_al_matar": "Maná al matar", &"vida_al_matar": "Vida al matar", &"dano_congelados_pct": "Daño a congelados",
	&"dano_quemados_pct": "Daño a quemados", &"dano_electrizados_pct": "Daño a electrizados", &"dano_malditos_pct": "Daño a malditos",
	&"hallazgo_magico": "Hallazgo mágico", &"oro_pct": "Oro encontrado", &"xp_pct": "Experiencia", &"bloqueo_pct": "Daño bloqueado",
	&"costo_esquiva_pct": "Costo de esquiva", &"poder_invocacion_pct": "Poder de invocación", &"espinas": "Espinas",
	&"res_control": "Resistencia a control", &"dano_total_pct": "Todo el daño", &"dano_hechizo_pct": "Daño de hechizos", &"golpe_fuego": "Fuego por golpe",
	&"golpe_hielo": "Hielo por golpe", &"golpe_electricidad": "Electricidad por golpe", &"golpe_veneno": "Veneno por golpe",
	&"golpe_sangrado": "Sangrado por golpe", &"animas_max": "Ánimas a la vez"}
## Stats expressed in percentage points.
const PERCENT := [&"critico_prob", &"critico_dano", &"vel_mov", &"vel_ataque", &"vel_lanzamiento", &"reduccion_enfriamiento",
	&"reduccion_costo", &"robo_vida", &"hallazgo_magico", &"bloqueo_pct", &"mana_regen", &"res_control"]

const H1 := 68
const H2 := 40
const H3 := 30
const BODY := 25
const SMALL := 21
const FONTS := "res://assets/fonts/"

static var _fonts: Dictionary = {}
static var _theme: Theme
static var _theme_scale := 0.0

static func ts() -> float:
	return clampf(float(SettingsService.get_value(&"accessibility", &"text_size")), 0.8, 1.5)

static func fs(base: int) -> int:
	return roundi(base * ts())

static func _font(file: String, tabular := false) -> Font:
	var key := file + str(tabular)
	if not _fonts.has(key):
		var f := FontVariation.new()
		f.base_font = load(FONTS + file + ".ttf")
		if tabular:
			var ts_ := TextServerManager.get_primary_interface()
			f.opentype_features = {ts_.name_to_tag("tnum"): 1, ts_.name_to_tag("lnum"): 1}
		_fonts[key] = f
	return _fonts[key]

static func display() -> Font: return _font("IMFellEnglishSC-400-normal")
static func italic() -> Font: return _font("IMFellEnglish-400-italic")
static func font() -> Font: return _font("AlegreyaSans-400-normal", true)
static func bold() -> Font: return _font("AlegreyaSans-700-normal", true)

static func theme() -> Theme:
	if _theme and is_equal_approx(_theme_scale, ts()):
		return _theme
	var t := Theme.new()
	_theme = t
	_theme_scale = ts()
	t.default_font = font()
	t.default_font_size = fs(BODY)
	var none := Color(0, 0, 0, 0)
	t.set_color(&"font_color", &"Label", BONE)
	for v: Array in [[&"Title", display(), H1, BONE], [&"Heading", display(), H3, BRASS.lightened(0.2)], [&"Muted", font(), SMALL, ASH]]:
		t.set_type_variation(v[0], &"Label")
		t.set_font(&"font", v[0], v[1])
		t.set_font_size(&"font_size", v[0], fs(v[2]))
		t.set_color(&"font_color", v[0], v[3])
	var normal := UiInkBox.make(SLATE, BRASS_DIM, 20.0)
	var hover := UiInkBox.make(SLATE_HI, BRASS, 20.0)
	var pressed := UiInkBox.make(Color("332c22"), BRASS, 20.0)
	var focus := UiInkBox.make(none, BONE, 20.0)
	focus.shard = true
	var off := UiInkBox.make(Color(SLATE, 0.5), Color(BRASS_DIM, 0.35), 20.0)
	for type: StringName in [&"Button", &"OptionButton"]:
		t.set_stylebox(&"normal", type, normal)
		t.set_stylebox(&"hover", type, hover)
		t.set_stylebox(&"pressed", type, pressed)
		t.set_stylebox(&"hover_pressed", type, pressed)
		t.set_stylebox(&"focus", type, focus)
		t.set_stylebox(&"disabled", type, off)
		t.set_color(&"font_color", type, BONE)
		t.set_color(&"font_hover_color", type, Color.WHITE)
		t.set_color(&"font_focus_color", type, Color.WHITE)
		t.set_color(&"font_pressed_color", type, Color("f4dfae"))
		t.set_color(&"font_hover_pressed_color", type, Color("f4dfae"))
		t.set_color(&"font_disabled_color", type, Color(ASH, 0.55))
	# Borderless variation for menus and tabs: only an underline, drawn short.
	t.set_type_variation(&"Flat", &"Button")
	var flat := UiInkBox.make(none, none, 16.0)
	var flat_hover := UiInkBox.make(Color(SLATE_HI, 0.55), BRASS, 16.0)
	flat_hover.underline_only = true
	var flat_focus := flat_hover.duplicate() as UiInkBox
	flat_focus.line = BONE
	flat_focus.shard = true
	var flat_on := flat_hover.duplicate() as UiInkBox
	flat_on.fill = Color("2c271f")
	t.set_stylebox(&"normal", &"Flat", flat)
	t.set_stylebox(&"hover", &"Flat", flat_hover)
	t.set_stylebox(&"focus", &"Flat", flat_focus)
	t.set_stylebox(&"pressed", &"Flat", flat_on)
	t.set_stylebox(&"hover_pressed", &"Flat", flat_on)
	t.set_stylebox(&"disabled", &"Flat", flat)
	t.set_stylebox(&"panel", &"PanelContainer", UiInkBox.make(Color(SLATE, 0.92), BRASS_DIM, 22.0, 30.0))
	t.set_stylebox(&"panel", &"PopupMenu", UiInkBox.make(SLATE, BRASS, 14.0))
	t.set_stylebox(&"hover", &"PopupMenu", UiInkBox.make(SLATE_HI, BRASS_DIM, 8.0))
	t.set_color(&"font_color", &"PopupMenu", BONE)
	t.set_constant(&"v_separation", &"PopupMenu", 12)
	t.set_stylebox(&"panel", &"TooltipPanel", UiInkBox.make(OBSIDIAN, BRASS, 14.0))
	t.set_color(&"font_color", &"TooltipLabel", BONE)
	t.set_stylebox(&"normal", &"LineEdit", UiInkBox.make(OBSIDIAN, BRASS_DIM, 16.0))
	t.set_stylebox(&"focus", &"LineEdit", focus)
	t.set_color(&"font_color", &"LineEdit", BONE)
	t.set_color(&"font_placeholder_color", &"LineEdit", Color(ASH, 0.8))
	t.set_color(&"caret_color", &"LineEdit", FRACTURE)
	var track := StyleBoxFlat.new()
	track.bg_color = BRASS_DIM
	track.content_margin_top = 2
	track.content_margin_bottom = 2
	var area := track.duplicate() as StyleBoxFlat
	area.bg_color = BRASS
	t.set_stylebox(&"slider", &"HSlider", track)
	t.set_stylebox(&"grabber_area", &"HSlider", area)
	t.set_stylebox(&"grabber_area_highlight", &"HSlider", area)
	t.set_icon(&"grabber", &"HSlider", _diamond_icon(BONE, 11))
	t.set_icon(&"grabber_highlight", &"HSlider", _diamond_icon(FRACTURE, 13))
	var bar := StyleBoxFlat.new()
	bar.bg_color = Color(BRASS_DIM, 0.8)
	bar.content_margin_left = 3
	bar.content_margin_right = 3
	for s: StringName in [&"grabber", &"grabber_highlight", &"grabber_pressed"]:
		t.set_stylebox(s, &"VScrollBar", bar)
	var groove := bar.duplicate() as StyleBoxFlat
	groove.bg_color = Color(OBSIDIAN, 0.6)
	t.set_stylebox(&"scroll", &"VScrollBar", groove)
	return t

static func _diamond_icon(c: Color, r: int) -> ImageTexture:
	var img := Image.create_empty(r * 2 + 1, r * 2 + 1, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			img.set_pixel(x, y, Color(c, clampf(r - absi(x - r) - absi(y - r) + 0.5, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)

# --- Sound and text ---

static func sound(id: StringName) -> void:
	AudioService.play(StringName("ui_" + id), null, 0.03)

static func stat_name(id: StringName) -> String:
	if STAT_NAMES.has(id):
		return STAT_NAMES[id]
	var s := String(id)
	if s.begins_with("resist_"):
		return "Resistencia: " + s.substr(7)
	if s.begins_with("dano_"):
		return "Daño de " + s.substr(5).trim_suffix("_pct")
	return s.capitalize()

## Como stat_name, pero con el recurso de la clase: el Guerrero junta Furia, no Maná.
static func class_stat_name(id: StringName) -> String:
	var text := stat_name(id)
	var character: CharacterState = GameSession.character
	var res: String = SpellFactory.Kit.RESOURCES.get(character.hero_class if character else "", "Maná")
	return text.replace("Maná", res).replace("maná", res.to_lower())

static func stat_value(id: StringName, v: float, signed := false) -> String:
	var n := "%.1f" % v if absf(v - roundf(v)) > 0.05 else str(roundi(v))
	var s := String(id)
	var pct := PERCENT.has(id) or s.ends_with("_pct") or s.begins_with("resist_")
	return ("+" if signed and v > 0.0 else "") + n.replace(".", ",") + (" %" if pct else "")

static func key_label(action: StringName) -> String:
	var k := SettingsService.binding_label(action)
	return {"Space": "Espacio", "Escape": "Esc", "Ctrl": "Ctrl", "Shift": "Shift"}.get(k, k)

## 12.340 con punto de miles; de un millón en adelante, "1,2 M".
static func amount(v: float) -> String:
	if v >= 1e6:
		return ("%.1f M" % (v / 1e6)).replace(".", ",")
	var out := str(roundi(v))
	for i in range(out.length() - 3, 0, -3):
		out = out.insert(i, ".")
	return out

static func time_text(seconds: int) -> String:
	return "%d h %02d min" % [seconds / 3600, (seconds % 3600) / 60]

# --- Builders ---

static func label(text: String, size := BODY, color := BONE, f: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override(&"font_size", fs(size))
	l.add_theme_color_override(&"font_color", color)
	if f:
		l.add_theme_font_override(&"font", f)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func wrap_label(text: String, size := BODY, color := BONE, width := 0.0, f: Font = null) -> Label:
	var l := label(text, size, color, f)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func title(text: String, size := H3, color := Color("d9bd85")) -> Label:
	return label(text, size, color, display())

static func button(text: String, cb := Callable(), flat := false) -> Button:
	var b := Button.new()
	b.text = text
	if flat:
		b.theme_type_variation = &"Flat"
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_entered.connect(func() -> void: sound(&"mover"))
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			b.grab_focus())
	b.pressed.connect(func() -> void: sound(&"aceptar"))
	if cb.is_valid():
		b.pressed.connect(cb)
	return b

static func vbox(sep := 12) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override(&"separation", sep)
	return b

static func hbox(sep := 12) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override(&"separation", sep)
	return b

static func spacer(min_size := Vector2.ZERO) -> Control:
	var c := Control.new()
	c.custom_minimum_size = min_size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if min_size == Vector2.ZERO:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

## Tapa de tecla.
static func keycap(key: String, size := SMALL - 2) -> PanelContainer:
	var k := PanelContainer.new()
	k.add_theme_stylebox_override(&"panel", UiInkBox.make(SLATE, BRASS_DIM, 10.0, 8.0))
	k.add_child(label(key, size, BONE, bold()))
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return k

## Frase con {accion} dibujadas como tapas de tecla; corta renglón entre palabras.
static func keyed(template: String, size := BODY, color := BONE, width := 400.0, key_size := 0) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.custom_minimum_size.x = width
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.add_theme_constant_override(&"h_separation", roundi(fs(size) * 0.26))
	flow.add_theme_constant_override(&"v_separation", 4)
	var word := func(text: String) -> Label:
		var l := label(text, size, color)
		l.add_theme_color_override(&"font_outline_color", Color(OBSIDIAN, 0.9))
		l.add_theme_constant_override(&"outline_size", 6)
		return l
	for token: String in template.split(" ", false):
		var a := token.find("{")
		var b := token.find("}")
		if a < 0 or b < a:
			flow.add_child(word.call(token))
			continue
		# La puntuación pegada a la tecla no puede quedar sola en el renglón siguiente.
		var row := hbox(2)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if a > 0:
			row.add_child(word.call(token.left(a)))
		row.add_child(keycap(key_label(StringName(token.substr(a + 1, b - a - 1))), key_size if key_size > 0 else size - 2))
		if b + 1 < token.length():
			row.add_child(word.call(token.substr(b + 1)))
		flow.add_child(row)
	return flow

## Hairline that fades out before reaching the end.
static func rule(color := BRASS_DIM) -> Control:
	var c := spacer(Vector2(40, 10))
	c.draw.connect(func() -> void:
		c.draw_line(Vector2(0, 5), Vector2(c.size.x * 0.84, 5), color, 1.5)
		UiGlyphs.diamond(c, Vector2(c.size.x * 0.84 + 10, 5), 3.5, color))
	return c

static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.follow_focus = true
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_theme_constant_override(&"margin_left", 10)
	m.add_theme_constant_override(&"margin_right", 16)
	m.add_child(child)
	s.add_child(m)
	return s

## options: [[value, text], ...]
static func choice(options: Array, current: Variant, cb: Callable) -> OptionButton:
	var o := OptionButton.new()
	for i in options.size():
		o.add_item(options[i][1], i)
		if options[i][0] == current:
			o.selected = i
	o.focus_entered.connect(func() -> void: sound(&"mover"))
	o.item_selected.connect(func(i: int) -> void:
		sound(&"aceptar")
		cb.call(options[i][0]))
	return o

static func toggle(on: bool, cb: Callable) -> Button:
	var b := button("Sí" if on else "No")
	b.toggle_mode = true
	b.button_pressed = on
	b.icon = _diamond_icon(BRASS if on else Color(BRASS_DIM, 0.45), 9)
	b.add_theme_constant_override(&"h_separation", 14)
	b.toggled.connect(func(v: bool) -> void:
		b.text = "Sí" if v else "No"
		b.icon = _diamond_icon(BRASS if v else Color(BRASS_DIM, 0.45), 9)
		cb.call(v))
	return b

static func slider(lo: float, hi: float, step: float, value: float, cb: Callable, fmt: Callable) -> HBoxContainer:
	var row := hbox(16)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = value
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.custom_minimum_size.x = 260
	var out := label(fmt.call(value), BODY, ASH)
	out.custom_minimum_size.x = fs(BODY) * 4
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	s.focus_entered.connect(func() -> void: sound(&"mover"))
	s.value_changed.connect(func(v: float) -> void:
		out.text = fmt.call(v)
		cb.call(v))
	row.add_child(s)
	row.add_child(out)
	return row

## Modal yes/no over `parent`. Focus returns to where it was.
static func confirm(parent: Control, text: String, ok_text: String, cb: Callable) -> Control:
	var back := parent.get_viewport().gui_get_focus_owner()
	var veil := ColorRect.new()
	veil.name = "Confirmar"
	veil.color = Color(OBSIDIAN, 0.82)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := UiFrame.new(40.0, 1.0)
	var col := vbox(26)
	col.add_child(wrap_label(text, H3, BONE, 620.0))
	var row := hbox(20)
	var close := func() -> void:
		veil.queue_free()
		if is_instance_valid(back):
			back.grab_focus()
	var no := button("Cancelar", close)
	var yes := button(ok_text, func() -> void:
		close.call()
		cb.call())
	no.focus_neighbor_left = no.get_path_to(no)
	row.add_child(spacer())
	row.add_child(no)
	row.add_child(yes)
	col.add_child(row)
	frame.add_child(col)
	center.add_child(frame)
	veil.add_child(center)
	parent.add_child(veil)
	# Trap focus inside the dialog.
	for b: Button in [no, yes]:
		var other: Button = yes if b == no else no
		for side: StringName in [&"focus_next", &"focus_previous", &"focus_neighbor_top", &"focus_neighbor_bottom"]:
			b.set(side, b.get_path_to(other))
	no.focus_neighbor_right = no.get_path_to(yes)
	yes.focus_neighbor_left = yes.get_path_to(no)
	yes.focus_neighbor_right = yes.get_path_to(yes)
	no.grab_focus.call_deferred()
	return veil

# --- Per-effect graphics overrides (on top of the GfxQuality preset) ---

const GFX_FILE := "user://ui_gfx.cfg"
static var _gfx_hooked := false

static func gfx_overrides() -> Dictionary:
	var cfg := ConfigFile.new()
	var out := {}
	if cfg.load(GFX_FILE) == OK and cfg.has_section("gfx"):
		for k: String in cfg.get_section_keys("gfx"):
			out[k] = cfg.get_value("gfx", k)
	return out

static func set_gfx_override(key: String, value: Variant) -> void:
	var cfg := ConfigFile.new()
	cfg.load(GFX_FILE)
	cfg.set_value("gfx", key, value)
	cfg.save(GFX_FILE)
	apply_gfx_overrides()

## Call once from any long-lived UI. A preset change resets GfxQuality, so we re-apply after it.
static func apply_gfx_overrides() -> void:
	if not _gfx_hooked:
		_gfx_hooked = true
		SettingsService.changed.connect(func(_s: StringName, _k: StringName) -> void: apply_gfx_overrides.call_deferred())
	var o := gfx_overrides()
	if o.is_empty():
		return
	# shortcut: writes GfxQuality internals; switch to a public setter when gfx exposes one.
	for k: String in o:
		GfxQuality._values[k] = o[k]
	GfxQuality._apply_values()
