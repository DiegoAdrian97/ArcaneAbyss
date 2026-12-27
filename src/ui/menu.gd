extends UiScreen
## Main menu over the animated Fracture: continue, new game, load, options, credits, quit.

const DIFF := [["historia", "Historia", "Para recorrer Veyra sin apuro. Recibís menos daño."],
	["normal", "Normal", "La experiencia pensada para el juego."],
	["dificil", "Difícil", "Enemigos más agresivos y en mejores grupos."],
	["pesadilla", "Pesadilla", "Cada error se paga. Recibís mucho más daño."]]

## "", "nueva", "aspecto", "cargar" or "creditos".
var panel := ""
var _diff := "normal"
var _slot := 1
var _name := ""
var _look := Rostro.complete({})

func _init() -> void:
	closable = false

func _ready() -> void:
	super()
	AudioService.music(&"menu")
	_diff = String(SettingsService.get_value(&"gameplay", &"difficulty"))
	for s: Dictionary in SaveService.list_slots():
		if not s.exists:
			_slot = s.slot
			break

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
	var row := UiKit.hbox(64)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var left := UiKit.vbox(6)
	left.custom_minimum_size.x = 520
	row.add_child(left)
	left.add_child(UiKit.spacer(Vector2(1, 40)))
	left.add_child(UiKit.label("Arcane", 132, UiKit.BONE, UiKit.display()))
	var sub := UiKit.label("Abyss", 96, Color("d9bd85"), UiKit.display())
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
		b.custom_minimum_size.x = 420
		b.size_flags_horizontal = SIZE_SHRINK_BEGIN
		left.add_child(b)
	var version := String(ProjectSettings.get_setting("application/config/version", ""))
	left.add_child(UiKit.label("v" + version, 16, UiKit.BRASS))
	if panel != "":
		row.add_child(UiKit.spacer())
		var frame := UiFrame.new(36.0, 0.0)
		frame.custom_minimum_size.x = 1160 if panel == "aspecto" else 860
		frame.size_flags_vertical = SIZE_SHRINK_CENTER
		var col := UiKit.vbox(16)
		var sc := UiKit.scroll(col)
		sc.custom_minimum_size.y = 820
		frame.add_child(sc)
		row.add_child(frame)
		call("_panel_" + panel, col)
		hint("Esc", "Volver")

func _first_focus() -> Control:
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

func _panel_nueva(col: VBoxContainer) -> void:
	col.add_child(UiKit.title("Nueva partida", UiKit.H2))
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
	var next := UiKit.button("Elegir aspecto", _choose.bind("aspecto"))
	next.name = "elegir_aspecto"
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
