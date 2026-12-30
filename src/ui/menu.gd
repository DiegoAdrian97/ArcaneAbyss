extends UiScreen
## Main menu over the animated Fracture: continue, new game, load, options, credits, quit.
## Partida nueva: "nueva" (clase, seis figuras) → "datos" (nombre, dificultad, ranura) → "aspecto".

const Arbol := preload("res://src/ui/arbol_tecnicas.gd")
const U := preload("res://src/ui/ui2.gd")
const Kit := preload("res://src/magic/class_kit.gd")
## Con qué se presenta cada clase: equipo por ranura y tres técnicas que la pintan.
const SHOWCASE := {
	"Guerrero": {"family": "placas", "variant": 2, "main": &"espada_acero", "off": &"escudo_hierro", "skills": [0, 4, 6], "face": [&"teo", &"pelo_corto"]},
	"Asesino": {"family": "cuero", "variant": 4, "main": &"daga_acero", "off": &"daga_acero", "skills": [0, 4, 6], "face": [&"", &""]},
	"Ninja": {"family": "cuero", "variant": 0, "main": &"katana", "off": &"", "skills": [0, 1, 3], "face": [&"", &""]},
	"Arcano": {"family": "tunica", "variant": 4, "main": &"baston_vacio", "off": &"", "skills": [0, 1, 4], "face": [&"", &""]},
	"Mentalista": {"family": "tunica", "variant": 2, "main": &"varita_cristal", "off": &"grimorio", "skills": [1, 2, 4], "face": [&"", &""]},
	"Druida": {"family": "cuero", "variant": 2, "main": &"baston_aprendiz", "off": &"", "skills": [1, 3, 4], "face": [&"", &""]},
}

const DIFF := [["historia", "Historia", "Para recorrer Veyra sin apuro. Recibís menos daño."],
	["normal", "Normal", "La experiencia pensada para el juego."],
	["dificil", "Difícil", "Enemigos más agresivos y en mejores grupos."],
	["pesadilla", "Pesadilla", "Cada error se paga. Recibís mucho más daño."]]

## "", "nueva", "aspecto", "cargar" or "creditos".
var panel := ""
var _diff := "normal"
var _role := "Guerrero"
var _slot := 0
var _name := ""
var _look := Rostro.complete({})
var _bodies: Array[PlayerBody] = []
var _lamps: Array[Light3D] = []
var _stage: UiFigure
var _info: HBoxContainer
var _small := false ## interfaz agrandada: columnas y letras menores
const DIST := 8.0
const FOV := 18.0
const FORWARD := 0.7

## Antes que la interfaz: con un cartel de ayuda a la vista, Godot se queda con el primer Esc.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_unhandled_input(event)

func _init() -> void:
	closable = false

func _ready() -> void:
	super()
	AudioService.music(&"menu")
	_diff = String(SettingsService.get_value(&"gameplay", &"difficulty"))
	_slot = first_empty()

## La primera ranura vacía; 0 si están todas ocupadas (entonces no se preselecciona ninguna).
static func first_empty() -> int:
	for s: Dictionary in SaveService.list_slots():
		if not s.exists:
			return s.slot
	return 0

func _backdrop() -> void:
	var bg := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = preload("res://assets/ui/fondo.gdshader")
	m.set_shader_parameter(&"fracture_x", 0.72 if panel == "" else 0.88)
	bg.material = m
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)

func _latest() -> int:
	var best := 0
	var when := -1
	for s: Dictionary in SaveService.list_slots():
		if s.exists and s.saved_at > when:
			when = s.saved_at
			best = s.slot
	return best

func _fill() -> void:
	_bodies.clear()
	_lamps.clear()
	_stage = null
	_small = U.compact(self)
	if panel == "nueva":
		_class_screen()
		hint("Esc", "Volver")
		return
	var row := UiKit.hbox(64)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var left := UiKit.vbox(6)
	left.custom_minimum_size.x = 380 if _small else 520
	row.add_child(left)
	left.add_child(UiKit.spacer(Vector2(1, 0 if _small else 40)))
	left.add_child(UiKit.label("Arcane", 88 if _small else 132, UiKit.BONE, UiKit.display()))
	var sub := UiKit.label("Abyss", 64 if _small else 96, Color("d9bd85"), UiKit.display())
	left.add_child(sub)
	left.add_child(UiKit.rule(UiKit.BRASS))
	left.add_child(UiKit.spacer())
	var latest := _latest()
	var items := [["Continuar", "continuar"], ["Nueva partida", "nueva"], ["Cargar", "cargar"], ["Opciones", "opciones"], ["Créditos", "creditos"], ["Salir", "salir"]]
	for it: Array in items:
		var id: String = it[1]
		if id == "continuar" and latest == 0:
			continue
		var b := UiKit.button(it[0], _choose.bind(id), true)
		b.name = "menu_" + id
		b.add_theme_font_override(&"font", UiKit.display())
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H3 + 6))
		b.custom_minimum_size.x = 340 if _small else 420
		b.size_flags_horizontal = SIZE_SHRINK_BEGIN
		left.add_child(b)
	var version := String(ProjectSettings.get_setting("application/config/version", ""))
	left.add_child(UiKit.label("v" + version, 16, UiKit.BRASS))
	if panel in ["datos", "aspecto"]:
		left.visible = false
		row.alignment = BoxContainer.ALIGNMENT_CENTER
	if panel != "":
		if panel not in ["datos", "aspecto"]:
			row.add_child(UiKit.spacer())
		var frame := UiFrame.new(36.0, 0.0)
		frame.custom_minimum_size.x = 1160 if panel == "aspecto" else (720 if _small else 860)
		frame.size_flags_vertical = SIZE_SHRINK_CENTER
		var col := UiKit.vbox(16)
		var sc := UiKit.scroll(col)
		sc.custom_minimum_size.y = minf(820.0, get_viewport_rect().size.y - 134.0)
		frame.add_child(sc)
		row.add_child(frame)
		call("_panel_" + panel, col)
		hint("Esc", "Volver")

func _first_focus() -> Control:
	if panel == "nueva":
		return body.find_child("clase_" + _role, true, false) as Control
	if panel == "aspecto":
		return body.find_child("cara_" + _look[&"cara"], true, false) as Control
	if panel == "":
		return body.find_child("menu_continuar" if _latest() else "menu_nueva", true, false) as Control
	var found := body.find_child("primero", true, false) as Control
	return found if found else body.find_child("menu_" + panel, true, false) as Control

func _choose(id: String) -> void:
	match id:
		"continuar":
			SceneRouter.start_game(_latest())
		"opciones":
			UiManager.open(&"opciones")
		"salir":
			get_tree().quit()
		_:
			panel = id
			rebuild()
			(func() -> void:
				var f := _first_focus()
				if f:
					f.grab_focus()).call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if panel != "" and not UiManager.is_open() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		var veil := get_node_or_null(^"Confirmar")
		if veil:
			veil.queue_free()
		elif panel == "aspecto":
			panel = "datos"
		elif panel == "datos":
			panel = "nueva"
		else:
			panel = ""
			UiKit.sound(&"cerrar")
		rebuild()

func _slot_text(s: Dictionary) -> String:
	if not s.exists:
		return "Ranura %d: vacía" % s.slot
	return "Ranura %d: %s, nivel %d\n%s, %s jugadas" % [s.slot, s.name, s.level,
		UiKit.REGION_NAMES.get(StringName(s.region), s.region), UiKit.time_text(s.time)]

static func showcase_equipment(role: String) -> Dictionary:
	var look: Dictionary = SHOWCASE[role]
	var ids := {}
	for slot_id: String in ["torso", "manos", "piernas", "botas"]:
		var id := "%s_%s_%d" % [look.family, slot_id, look.variant]
		if Database.get_def(&"item", StringName(id)) == null: # manos, piernas y botas solo tienen tallas pares
			id = "%s_%s_0" % [look.family, slot_id]
		ids[StringName(slot_id)] = StringName(id)
	ids[&"arma_principal"] = look.main
	ids[&"arma_secundaria"] = look.off
	var out := {}
	for slot_id: StringName in ids:
		if ids[slot_id] != &"" and Database.get_def(&"item", ids[slot_id]) != null:
			var it := ItemInstance.new()
			it.base_id = ids[slot_id]
			it.rarity = &"raro"
			out[slot_id] = it
	return out

## Pantalla completa: las seis figuras en fila, la elegida adelante y con su luz.
func _class_screen() -> void:
	var head := UiKit.title("¿Quién vas a ser?", UiKit.H2, UiKit.BONE)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(head)
	var area := Control.new()
	area.size_flags_vertical = SIZE_EXPAND_FILL
	area.custom_minimum_size.y = 260 if _small else 500
	body.add_child(area)
	_stage = UiFigure.new(Vector2(1792, 600))
	_stage.name = "figuras"
	_stage.mouse_filter = MOUSE_FILTER_IGNORE
	_stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_stage.custom_minimum_size = Vector2.ZERO # se ajusta al hueco que haya
	area.add_child(_stage)
	_lamps = _stage.stage(DIST, 1.05, FOV)
	var roles: Array = Kit.ROLES.keys()
	roles.sort_custom(func(x: String, y: String) -> bool: return SHOWCASE.keys().find(x) < SHOWCASE.keys().find(y))
	var strip := UiKit.hbox(0)
	strip.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	area.add_child(strip)
	for i in roles.size():
		var role: String = roles[i]
		var who: PlayerBody = _stage.body if i == 0 else _stage.add_body()
		who.dress(showcase_equipment(role))
		var look := Rostro.complete({})
		look[&"cara"] = Rostro.DEL_JUGADOR[i % Rostro.DEL_JUGADOR.size()]
		look[&"pelo"] = Rostro.PELOS.keys()[(i * 2 + 1) % Rostro.PELOS.size()]
		who.set_look(look)
		who.manual_animation()
		who.rotation.y = PI
		_bodies.append(who)
		# Toda la columna de la figura se puede tocar; con el foco (flechas) también se elige.
		var pick := UiKit.button(role, _confirm_role.bind(role), true)
		pick.name = "clase_" + role
		pick.alignment = HORIZONTAL_ALIGNMENT_CENTER
		pick.size_flags_horizontal = SIZE_EXPAND_FILL
		pick.size_flags_vertical = SIZE_EXPAND_FILL
		pick.add_theme_font_override(&"font", UiKit.display())
		for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
			var box := StyleBoxEmpty.new()
			box.content_margin_top = 0
			pick.add_theme_stylebox_override(state, box)
		pick.vertical_icon_alignment = VERTICAL_ALIGNMENT_BOTTOM
		pick.focus_entered.connect(_show_role.bind(role))
		strip.add_child(pick)
	var bottom := UiKit.hbox(12 if _small else 20)
	bottom.custom_minimum_size.y = 200 if _small else 240
	var prev := UiKit.button("‹", _step_role.bind(-1))
	prev.name = "anterior"
	var next := UiKit.button("›", _step_role.bind(1))
	next.name = "siguiente"
	for b: Button in [prev, next]:
		b.custom_minimum_size = Vector2(52 if _small else 70, 110)
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H2))
	bottom.add_child(prev)
	_info = UiKit.hbox(20 if _small else 48)
	_info.name = "ficha"
	_info.size_flags_horizontal = SIZE_EXPAND_FILL
	bottom.add_child(_info)
	bottom.add_child(next)
	body.add_child(bottom)
	_show_role(_role)
	set_process(true)
	hint("Flechas", "Cambiar")
	hint("Enter", "Elegir")

func _step_role(by: int) -> void:
	var roles: Array = SHOWCASE.keys()
	_show_role(roles[posmod(roles.find(_role) + by, roles.size())])

func _confirm_role(role: String) -> void:
	_show_role(role)
	_choose("datos")

func _show_role(role: String) -> void:
	_role = role
	if _info == null or not is_instance_valid(_info):
		return
	var color := Arbol.color_of(role)
	for i in _lamps.size():
		_lamps[i].light_color = [color.lerp(Color.WHITE, 0.65), color, color][i]
	for node: Node in _info.get_parent().get_parent().find_children("clase_*", "Button", true, false):
		var on := node.name == "clase_" + role
		var pick := node as Button
		pick.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H3 + 6 if on else UiKit.BODY))
		for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color", &"font_pressed_color"]:
			pick.add_theme_color_override(state, color.lightened(0.3) if on else UiKit.ASH)
	UiKit.sound(&"mover")
	for c: Node in _info.get_children():
		_info.remove_child(c)
		c.queue_free()
	var who := UiKit.vbox(2)
	who.custom_minimum_size.x = 420 if _small else 620
	who.add_child(UiKit.label(role, 56 if _small else 84, color.lightened(0.25), UiKit.display()))
	who.add_child(UiKit.wrap_label(Arbol.CLASES[role].frase, UiKit.BODY + 2, UiKit.BONE, 0.0, UiKit.italic()))
	who.add_child(UiKit.wrap_label(Kit.ROLES[role], UiKit.SMALL, UiKit.ASH))
	_info.add_child(who)
	var stats := UiKit.vbox(8)
	stats.custom_minimum_size.x = 260 if _small else 300
	stats.add_child(UiKit.label("Recurso: " + Kit.RESOURCES[role], UiKit.BODY, color.lightened(0.3), UiKit.bold()))
	stats.add_child(UiKit.wrap_label(Kit.SOURCES[role], UiKit.SMALL, UiKit.ASH))
	var level: int = Arbol.CLASES[role].dificultad
	var marks := UiKit.hbox(8)
	marks.add_child(UiKit.label("Dificultad", UiKit.SMALL + 1))
	var dots := UiKit.spacer(Vector2(96, 26))
	dots.name = "dificultad_%d" % level
	dots.draw.connect(func() -> void:
		for n in 3:
			UiGlyphs.diamond(dots, Vector2(16 + n * 30, 15), 10, color if n < level else UiKit.BRASS_DIM, n < level))
	marks.add_child(dots)
	stats.add_child(marks)
	stats.add_child(UiKit.label("Especializaciones", UiKit.SMALL, UiKit.BRASS))
	stats.add_child(UiKit.wrap_label(" o ".join(Kit.PATHS[role]), UiKit.BODY, UiKit.BONE, 0.0, UiKit.display()))
	_info.add_child(stats)
	var trio := UiKit.hbox(14)
	trio.size_flags_horizontal = SIZE_EXPAND_FILL
	for i: int in SHOWCASE[role].skills:
		var one := UiKit.vbox(6)
		one.custom_minimum_size.x = 112 if _small else 150
		var icon := UiIcon.spell(Kit.key(role, i), 64.0 if _small else 96.0)
		icon.size_flags_horizontal = SIZE_SHRINK_CENTER
		one.add_child(icon)
		var n := UiKit.wrap_label(Kit.title(role, i), UiKit.SMALL, UiKit.BONE)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		one.add_child(n)
		trio.add_child(one)
	_info.add_child(trio)

func _process(delta: float) -> void:
	if _bodies.is_empty() or not is_instance_valid(_stage):
		set_process(false)
		return
	var roles: Array = SHOWCASE.keys()
	var ease_ := 1.0 - exp(-7.0 * delta)
	# Cada figura queda justo sobre su columna, sea cual sea el ancho.
	var distance := _stage.fit_lineup(DIST, FORWARD, FOV, _bodies.size())
	var meter := _stage.size.y / (2.0 * distance * tan(deg_to_rad(FOV / 2.0)))
	var spacing := _stage.size.x / 6.0 / maxf(1.0, meter)
	for i in _bodies.size():
		var who := _bodies[i]
		var on: bool = roles[i] == _role
		who.position.z = lerpf(who.position.z, FORWARD if on else 0.0, ease_)
		# Mantener la figura sobre su columna al acercarla a la cámara.
		who.position.x = (i - 2.5) * spacing * (distance - who.position.z) / distance
		who.rotation.y = lerp_angle(who.rotation.y, PI + (0.28 if on else 0.0), ease_)
		who.advance(delta)
		UiFigure.pose(who, roles[i], on)
		if on:
			for lamp in _lamps:
				lamp.position = lamp.position.lerp(Vector3(who.position.x, 0, 0) + (lamp.get_meta(&"offset") as Vector3) + Vector3(0, 0, FORWARD), ease_)

func _panel_datos(col: VBoxContainer) -> void:
	col.add_child(UiKit.title("Tu %s" % _role.to_lower(), UiKit.H2))
	col.add_child(UiKit.label("¿Cómo te llamás?", UiKit.BODY, UiKit.ASH))
	var edit := LineEdit.new()
	edit.name = "primero"
	edit.max_length = 20
	edit.placeholder_text = "Tu nombre"
	edit.text = _name
	edit.text_changed.connect(func(t: String) -> void: _name = t)
	col.add_child(edit)
	col.add_child(UiKit.label("Dificultad", UiKit.BODY, UiKit.ASH))
	var diffs := UiKit.hbox(10)
	var help := ""
	for d: Array in DIFF:
		var id: String = d[0]
		if id == _diff:
			help = d[2]
		var b := UiKit.button(d[1], func() -> void:
			_diff = id
			rebuild())
		b.name = "dif_" + id
		b.toggle_mode = true
		b.button_pressed = id == _diff
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		diffs.add_child(b)
	col.add_child(diffs)
	col.add_child(UiKit.wrap_label(help + " Se puede cambiar después, fuera de combate.", UiKit.SMALL, UiKit.ASH))
	col.add_child(UiKit.label("Dónde guardar", UiKit.BODY, UiKit.ASH))
	for s: Dictionary in SaveService.list_slots():
		var n: int = s.slot
		var b := UiKit.button(_slot_text(s), func() -> void:
			_slot = n
			rebuild())
		b.name = "ranura_%d" % n
		b.toggle_mode = true
		b.button_pressed = n == _slot
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		col.add_child(b)
	var next := UiKit.button("Elegir aspecto" if _slot > 0 else "Elegí dónde guardar", _choose.bind("aspecto"))
	next.name = "elegir_aspecto"
	next.disabled = _slot <= 0
	col.add_child(UiKit.spacer(Vector2(1, 6)))
	col.add_child(next)

func _panel_aspecto(col: VBoxContainer) -> void:
	col.add_child(UiKit.title("Tu aspecto", UiKit.H2))
	var pick := UiLook.new(_look, {}, 540.0)
	pick.changed.connect(func(l: Dictionary) -> void: _look = l.duplicate())
	col.add_child(pick)
	col.add_child(UiKit.wrap_label("Se puede cambiar después, desde el inventario.", UiKit.SMALL, UiKit.ASH))
	var used: bool = SaveService.list_slots().any(func(s: Dictionary) -> bool: return s.slot == _slot and s.exists)
	var go := UiKit.button("Comenzar", func() -> void:
		if used:
			UiKit.confirm(self, "La ranura %d ya tiene una partida. Si seguís, se borra." % _slot, "Borrar y comenzar", _start)
		else:
			_start())
	go.name = "comenzar"
	col.add_child(go)

func _start() -> void:
	SettingsService.set_value(&"gameplay", &"difficulty", _diff)
	SaveService.delete(_slot)
	GameSession.new_game(_slot, _name.strip_edges() if _name.strip_edges() != "" else "Sin nombre", StringName(_diff))
	GameSession.character.look = _look
	GameSession.character.hero_class = _role
	SceneRouter.start_game(_slot)

func _panel_cargar(col: VBoxContainer) -> void:
	col.add_child(UiKit.title("Cargar partida", UiKit.H2))
	var first := true
	for s: Dictionary in SaveService.list_slots():
		var n: int = s.slot
		var row := UiKit.hbox(12)
		var b := UiKit.button(_slot_text(s), func() -> void: SceneRouter.start_game(n))
		b.name = "primero" if first and s.exists else "carga_%d" % n
		first = first and not s.exists
		b.disabled = not s.exists
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 110
		row.add_child(b)
		var del := UiKit.button("Borrar", func() -> void:
			UiKit.confirm(self, "¿Borrar la partida de la ranura %d? No se puede deshacer." % n, "Borrar", func() -> void:
				SaveService.delete(n)
				rebuild()))
		del.name = "borrar_%d" % n
		del.disabled = not s.exists
		row.add_child(del)
		col.add_child(row)

func _panel_creditos(col: VBoxContainer) -> void:
	col.add_child(UiKit.title("Créditos", UiKit.H2))
	for c: Array in [["Arcane: Abyss", "Diseño, código, arte, sonido y música del proyecto, generados con herramientas propias."],
			["Motor", "Godot Engine, licencia MIT. Física: Jolt."],
			["Tipografías", "IM Fell English, de Igino Marini. Alegreya Sans, de The Alegreya Sans Project Authors. Ambas bajo SIL Open Font License 1.1."],
			["Detalle completo", "Las licencias están en docs/CREDITOS.md."]]:
		col.add_child(UiKit.title(c[0]))
		col.add_child(UiKit.wrap_label(c[1], UiKit.BODY))
	var back_b := UiKit.button("Volver", func() -> void:
		panel = ""
		rebuild())
	back_b.name = "primero"
	back_b.size_flags_horizontal = SIZE_SHRINK_BEGIN
	col.add_child(back_b)
