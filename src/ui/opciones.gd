extends UiScreen
## Every option of GDD 12 plus graphics preset, per-effect toggles, live FPS and key remapping.

const TABS := [["video", "Video"], ["audio", "Audio"], ["controles", "Controles"], ["accesibilidad", "Accesibilidad"], ["juego", "Juego"]]
const EFFECTS := {"ssao": "Oclusión ambiental", "ssil": "Luz indirecta en pantalla", "ssr": "Reflejos en pantalla",
	"sdfgi": "Iluminación global", "volumetrica": "Luz volumétrica", "rayos_sol": "Rayos de sol", "glow": "Resplandor", "contacto": "Sombras de contacto"}
const DIFFICULTY := [["historia", "Historia"], ["normal", "Normal"], ["dificil", "Difícil"], ["pesadilla", "Pesadilla"]]

var tab := "video"
var _list: VBoxContainer
var _fps: Label
var _capturing: StringName
## {action, other, event}
var _conflict: Dictionary = {}
var moving_hud := false

func _init() -> void:
	title = "Opciones"

func setup(d: Dictionary) -> void:
	super(d)
	tab = String(d.get("tab", tab))

func _fill() -> void:
	if moving_hud:
		_fill_move()
		return
	var bar := UiKit.hbox(8)
	for t: Array in TABS:
		var id: String = t[0]
		var b := UiKit.button(t[1], func() -> void: _go(id), true)
		b.name = "tab_" + id
		b.toggle_mode = true
		b.button_pressed = id == tab
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_override(&"font", UiKit.display())
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H3))
		bar.add_child(b)
	bar.add_child(UiKit.spacer())
	_fps = UiKit.label("", UiKit.BODY, UiKit.ASH, UiKit.bold())
	bar.add_child(_fps)
	body.add_child(bar)
	_list = UiKit.vbox(10)
	_list.custom_minimum_size.x = 1100
	body.add_child(UiKit.scroll(_list))
	call("_tab_" + tab)
	_list.add_child(UiKit.spacer(Vector2(1, 16)))
	var reset := UiKit.button("Restablecer esta sección", func() -> void:
		UiKit.confirm(self, "¿Volver esta sección a los valores originales?", "Restablecer", _reset))
	reset.name = "restablecer"
	reset.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_list.add_child(reset)
	hint("Re Pág / Av Pág", "Cambiar pestaña")

## Los bloques son del tamaño de la pantalla real: el editor va encima de todo, sin márgenes.
func _fill_move() -> void:
	var editor := HudEditor.new()
	editor.name = "editor_hud"
	add_child(editor)
	move_child(editor, 1) # sobre el velo, debajo del título y los botones
	_let_through.call_deferred(body.get_parent().get_parent()) # diferido: el pie se completa después
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var help := UiKit.label("Arrastrá para mover · Rueda para escalar · Clic derecho para girar barras 2 a 5", UiKit.H3)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(help)
	var row := UiKit.hbox(20)
	row.size_flags_horizontal = SIZE_SHRINK_CENTER
	row.mouse_filter = MOUSE_FILTER_IGNORE
	var back_ := UiKit.button("Restablecer", func() -> void:
		HudLayout.reset()
		editor.queue_redraw())
	back_.name = "hud_restablecer"
	var done := UiKit.button("Listo", close)
	done.name = "hud_listo"
	row.add_child(back_)
	row.add_child(done)
	body.add_child(row)

## Nada salvo los botones puede tapar el arrastre.
func _let_through(n: Control) -> void:
	if not is_instance_valid(n) or n is BaseButton:
		return
	n.mouse_filter = MOUSE_FILTER_IGNORE
	for c in n.get_children():
		if c is Control:
			_let_through(c)

func move_hud(on: bool) -> void:
	moving_hud = on
	title = "Mover HUD" if on else "Opciones"
	dim = 0.6 if on else 0.93
	rebuild()

func close() -> void:
	if moving_hud:
		move_hud(false)
		return
	super()

func _first_focus() -> Control:
	if moving_hud:
		return find_child("hud_listo", true, false) as Control
	return body.find_child("tab_" + tab, true, false) as Control

func _go(id: String) -> void:
	tab = id
	_capturing = &""
	_conflict = {}
	rebuild()

func _reset() -> void:
	var section: StringName = {"video": &"video", "audio": &"audio", "controles": &"controls", "accesibilidad": &"accessibility", "juego": &"gameplay"}[tab]
	SettingsService.reset_section(section)
	if tab == "video":
		DirAccess.remove_absolute(UiKit.GFX_FILE)
		GfxQuality.apply(String(SettingsService.get_value(&"video", &"calidad")))
	rebuild()

func _process(_delta: float) -> void:
	if is_instance_valid(_fps):
		_fps.text = "%d FPS" % Engine.get_frames_per_second()
		_fps.visible = tab == "video"

func _row(text: String, control: Control, help := "") -> void:
	var row := UiKit.hbox(24)
	var names := UiKit.vbox(0)
	names.custom_minimum_size.x = 620
	names.size_flags_vertical = SIZE_SHRINK_CENTER
	names.add_child(UiKit.wrap_label(text, UiKit.BODY))
	if help != "":
		names.add_child(UiKit.wrap_label(help, UiKit.SMALL - 1, UiKit.ASH))
	row.add_child(names)
	control.custom_minimum_size.x = 480
	control.size_flags_vertical = SIZE_SHRINK_CENTER
	var focusable: Control = control if control.focus_mode == FOCUS_ALL else control.get_child(0) as Control
	focusable.name = "opt_" + text.validate_node_name()
	row.add_child(control)
	_list.add_child(row)

func _set_row(text: String, section: StringName, key: StringName, options: Array, help := "") -> void:
	var current: Variant = SettingsService.get_value(section, key)
	_row(text, UiKit.choice(options, current, func(v: Variant) -> void:
		SettingsService.set_value(section, key, v)
		rebuild()), help)

func _bool_row(text: String, section: StringName, key: StringName, help := "") -> void:
	_row(text, UiKit.toggle(SettingsService.get_value(section, key), func(v: bool) -> void: SettingsService.set_value(section, key, v)), help)

func _slider_row(text: String, section: StringName, key: StringName, lo: float, hi: float, step: float, fmt: Callable, help := "") -> void:
	_row(text, UiKit.slider(lo, hi, step, float(SettingsService.get_value(section, key)),
		func(v: float) -> void: SettingsService.set_value(section, key, v), fmt), help)

func _pct(v: float) -> String:
	return "%d %%" % roundi(v * 100.0)

func _tab_video() -> void:
	_set_row("Calidad gráfica", &"video", &"calidad", [["auto", "Automática (%s)" % GfxQuality.preset], ["bajo", "Baja"]] + ([["mac", "MacBook"]] if OS.get_name() == "macOS" else []) + [["medio", "Media"], ["alto", "Alta"], ["ultra", "Ultra"]])
	_bool_row("Resolución dinámica", &"video", &"resolucion_dinamica", "Baja la resolución 3D para sostener los cuadros.")
	_set_row("Modo de ventana", &"video", &"window_mode", [["exclusivo", "Pantalla completa exclusiva"], ["completa", "Pantalla completa"], ["ventana", "Ventana"]])
	_set_row("Partículas de habilidades", &"video", &"skill_particles", [[35,"35 %"],[65,"65 %"],[100,"100 %"],[125,"125 %"]])
	_bool_row("Cambios climáticos", &"video", &"dynamic_weather", "Desactivado mantiene el cielo despejado tanto de día como de noche.")
	_set_row("Distancia de visión", &"video", &"view_distance", [[240, "240 m"], [420, "420 m"], [600, "600 m"]])
	_bool_row("Sincronización vertical", &"video", &"vsync")
	_set_row("Límite de cuadros", &"video", &"max_fps", [[30, "30"], [60, "60"], [120, "120"], [144, "144"], [0, "Sin límite"]])
	_slider_row("Campo de visión", &"video", &"fov", 65.0, 110.0, 1.0, func(v: float) -> String: return "%d°" % roundi(v))
	_slider_row("Brillo", &"video", &"brightness", 0.6, 1.6, 0.05, _pct)
	_list.add_child(UiKit.title("Efectos"))
	_list.add_child(UiKit.rule())
	for key: String in EFFECTS:
		_row(EFFECTS[key], UiKit.toggle(bool(GfxQuality.get_value(key)), func(v: bool) -> void: UiKit.set_gfx_override(key, v)))

func _tab_audio() -> void:
	for v: Array in [["Volumen general", &"master"], ["Música", &"music"], ["Ambiente", &"ambience"], ["Efectos", &"sfx"], ["Interfaz", &"ui"], ["Voces", &"voices"]]:
		_slider_row(v[0], &"audio", v[1], 0.0, 1.0, 0.05, _pct)

func _tab_accesibilidad() -> void:
	_bool_row("Subtítulos y avisos sonoros", &"accessibility", &"subtitles", "Muestra lo que dicen y de dónde vienen los ataques que no ves.")
	_scale_row()
	_slider_row("Tamaño del texto", &"accessibility", &"text_size", 0.8, 1.5, 0.1, _pct)
	_slider_row("Sacudidas de cámara", &"accessibility", &"shake", 0.0, 1.0, 0.1, _pct)
	_slider_row("Destellos", &"accessibility", &"flashes", 0.0, 1.0, 0.1, _pct)
	_slider_row("Sensibilidad del mouse", &"controls", &"sensitivity", 0.05, 1.0, 0.01, _pct)
	_bool_row("Invertir cámara vertical", &"controls", &"invert_y")
	_holds()

func _holds() -> void:
	_bool_row("Correr manteniendo la tecla", &"controls", &"hold_sprint", "En «No», una pulsación activa y otra desactiva.")
	_bool_row("Bloquear manteniendo el botón", &"controls", &"hold_block")
	_bool_row("Canalizar hechizos manteniendo el botón", &"controls", &"hold_cast")

func _tab_juego() -> void:
	_set_row("Dificultad", &"gameplay", &"difficulty", DIFFICULTY, "No se puede cambiar en medio de un combate.")
	_bool_row("Penalidad al morir", &"gameplay", &"death_penalty", "Perdés la mitad de los recursos sin asegurar.")
	_bool_row("Consejos de tutorial", &"gameplay", &"tutorials")
	_bool_row("Números de daño", &"gameplay", &"damage_numbers")
	_list.add_child(UiKit.title("Interfaz"))
	_list.add_child(UiKit.rule())
	_set_row("Ocultar la interfaz", &"gameplay", &"hud_hide", [["siempre", "Siempre visible"], ["explorar", "Al explorar"], ["minimo", "Mínimo"]],
		"Fuera de combate se apagan la vida, las técnicas y el radar. Vuelven solos.")
	_scale_row()
	var mover := UiKit.button("Mover HUD", move_hud.bind(true))
	_row("Ubicación de la interfaz", mover, "Arrastrá y cambiá el tamaño de cada bloque.")
	_list.add_child(UiKit.title("Marcadores"))
	_list.add_child(UiKit.rule())
	_bool_row("Marcas sobre gente y objetivos", &"gameplay", &"quest_markers")
	_bool_row("Seguimiento de misión", &"gameplay", &"tracker", "El objetivo actual, a la derecha de la pantalla.")
	_list.add_child(UiKit.title("Radar"))
	_list.add_child(UiKit.rule())
	_bool_row("Mostrar radar", &"gameplay", &"radar")
	_slider_row("Tamaño del radar", &"gameplay", &"radar_size", 0.7, 1.5, 0.1, _pct)
	_set_row("Alcance del radar", &"gameplay", &"radar_range", [[40, "40 m"], [70, "70 m"], [120, "120 m"]])
	_bool_row("El radar gira con vos", &"gameplay", &"radar_rotates", "En «No», el norte queda arriba.")
	_bool_row("Enemigos en el radar", &"gameplay", &"radar_enemies")
	_slider_row("Opacidad del radar", &"gameplay", &"radar_opacity", 0.4, 1.0, 0.1, _pct)

## Una lista y no una barra: cambiar la escala mientras arrastrás te mueve la barra de abajo del mouse.
func _scale_row() -> void:
	_set_row("Escala de la interfaz", &"accessibility", &"ui_scale", [[0.8, "80 %"], [0.9, "90 %"], [1.0, "100 %"], [1.1, "110 %"], [1.2, "120 %"], [1.3, "130 %"]])

func _tab_controles() -> void:
	_set_row("Tecla Shift", &"controls", &"shift_mode", [["esquivar", "Esquivar (%s corre)" % SettingsService.spare_key.substr(2)], ["correr", "Correr (%s esquiva)" % SettingsService.spare_key.substr(2)]])
	_slider_row("Sensibilidad del mouse", &"controls", &"sensitivity", 0.05, 1.0, 0.01, _pct)
	_bool_row("Invertir cámara vertical", &"controls", &"invert_y")
	_holds()
	_list.add_child(UiKit.title("Teclas"))
	_list.add_child(UiKit.rule())
	if not _conflict.is_empty():
		var warn := UiFrame.new(20.0, 1.0, false)
		var col := UiKit.vbox(12)
		col.add_child(UiKit.wrap_label("Esa tecla ya la usa «%s». ¿Intercambiar las teclas?" % UiKit.ACTION_NAMES.get(_conflict.other, _conflict.other), UiKit.BODY, UiKit.BAD))
		var btns := UiKit.hbox(14)
		var swap := UiKit.button("Intercambiar", func() -> void:
			SettingsService.remap(_conflict.action, _conflict.event, true)
			_conflict = {}
			rebuild())
		swap.name = "intercambiar"
		var no := UiKit.button("Cancelar", func() -> void:
			_conflict = {}
			rebuild())
		btns.add_child(swap)
		btns.add_child(no)
		col.add_child(btns)
		warn.add_child(col)
		_list.add_child(warn)
		swap.grab_focus.call_deferred()
	for action: StringName in SettingsService.ACTIONS:
		var b := UiKit.button("Presioná una tecla… (Esc cancela)" if _capturing == action else UiKit.key_label(action))
		b.pressed.connect(func() -> void:
			_conflict = {}
			_capturing = action
			b.text = "Presioná una tecla… (Esc cancela)")
		var caption := String(UiKit.ACTION_NAMES.get(action, action))
		if action.begins_with("tecnica_"):
			var index := int(action.trim_prefix("tecnica_")) - 1
			if index == 6:
				_list.add_child(UiKit.wrap_label("Barras adicionales · Pulsá una tecla o mantené Shift y pulsá otra. F8 sustituye al acceso local mientras esté asignada.", UiKit.SMALL, UiKit.ASH))
			caption = "Barra %d · Ranura %d" % [1 + floori(index / 6.0), 1 + index % 6]
		_row(caption, b)

func _input(event: InputEvent) -> void:
	if _capturing != &"":
		var k := event as InputEventKey
		var m := event as InputEventMouseButton
		if not ((k and k.pressed and not k.echo) or (m and m.pressed)):
			return
		get_viewport().set_input_as_handled()
		if k and SettingsService.is_skill(_capturing) and (k.physical_keycode == KEY_SHIFT or k.keycode == KEY_SHIFT):
			return
		var action := _capturing
		_capturing = &""
		if not (k and k.physical_keycode == KEY_ESCAPE and action != &"pausa"):
			var other := SettingsService.remap(action, event)
			if other != &"":
				_conflict = {"action": action, "other": other, "event": event}
				UiKit.sound(&"error")
		rebuild()
		return
	var key := event as InputEventKey
	if key and key.pressed and key.keycode in [KEY_PAGEUP, KEY_PAGEDOWN]:
		var i := 0
		for n in TABS.size():
			if TABS[n][0] == tab:
				i = n
		get_viewport().set_input_as_handled()
		_go(TABS[wrapi(i + (1 if key.keycode == KEY_PAGEDOWN else -1), 0, TABS.size())][0])
		(body.find_child("tab_" + tab, true, false) as Control).grab_focus.call_deferred()
