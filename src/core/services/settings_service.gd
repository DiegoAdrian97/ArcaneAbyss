extends Node
## Autoload SettingsService: user://settings.cfg e InputMap.
## Usar get_value/set_value (get/set son de Object). Los gráficos los aplica src/gfx escuchando `changed`.

signal changed(section: StringName, key: StringName)

const DEFAULTS := {
	&"video": {&"calidad": "auto", &"dynamic_weather": true, &"view_distance": 420, &"skill_particles": 100, &"resolucion_dinamica": true, &"window_mode": "exclusivo", &"vsync": true, &"max_fps": 60, &"fov": 80.0, &"brightness": 1.0},
	&"audio": {&"master": 1.0, &"music": 0.8, &"ambience": 0.8, &"sfx": 1.0, &"ui": 0.9, &"voices": 1.0},
	&"controls": {&"sensitivity": 0.25, &"invert_y": false, &"shift_mode": "esquivar", &"hold_sprint": true,
		&"hold_block": true, &"hold_cast": true},
	&"accessibility": {&"subtitles": true, &"text_size": 1.0, &"shake": 1.0, &"flashes": 1.0, &"ui_scale": 1.0},
	&"gameplay": {&"death_penalty": true, &"difficulty": "normal", &"tutorials": true, &"damage_numbers": true,
		&"quest_markers": true, &"tracker": true, &"radar": true, &"radar_size": 1.0, &"radar_range": 70, &"radar_rotates": true,
		&"radar_enemies": true, &"radar_opacity": 0.9, &"hud_hide": "explorar", &"hud_layout": {}},
}
## Acción -> evento por defecto: "k:<tecla física>" o "m:<botón>".
const ACTIONS := {
	&"mover_adelante": "k:W", &"mover_atras": "k:S", &"mover_izquierda": "k:A", &"mover_derecha": "k:D",
	&"saltar": "k:Space", &"esquivar": "k:Shift", &"correr": "k:Ctrl", &"atacar": "m:1", &"secundario": "m:2",
	&"habilidad_q": "k:Q", &"habilidad_e": "k:E", &"definitiva": "k:R",
	&"rapido_1": "k:1", &"rapido_2": "k:2", &"rapido_3": "k:3", &"rapido_4": "k:4",
	&"tecnica_7": "k:5", &"tecnica_8": "k:6", &"tecnica_9": "k:7", &"tecnica_10": "k:8",
	&"tecnica_11": "k:9", &"tecnica_12": "k:0", &"tecnica_13": "k:F1", &"tecnica_14": "k:F2",
	&"tecnica_15": "k:F3", &"tecnica_16": "k:F4", &"tecnica_17": "k:F5", &"tecnica_18": "k:F6",
	&"tecnica_19": "k:F9", &"tecnica_20": "k:F10", &"tecnica_21": "k:F11", &"tecnica_22": "k:F12",
	&"tecnica_23": "k:Shift+1", &"tecnica_24": "k:Shift+2", &"tecnica_25": "k:Shift+3", &"tecnica_26": "k:Shift+4",
	&"tecnica_27": "k:Shift+5", &"tecnica_28": "k:Shift+6", &"tecnica_29": "k:Shift+7", &"tecnica_30": "k:Shift+8",
	&"consumible_1": "k:Z", &"consumible_2": "k:X", &"consumible_3": "k:C",
	&"interactuar": "k:F", &"luz": "k:V", &"guardar_arma": "k:N", &"inventario": "k:I", &"grimorio": "k:G", &"talentos": "k:T",
	&"mapa": "k:M", &"misiones": "k:L", &"personaje": "k:P", &"construir": "k:B", &"montura": "k:H", &"cambiar_camara": "k:Y", &"accion_clase": "k:J", &"elegir_forma": "k:K", &"hombro": "k:F7", &"pausa": "k:Escape", &"cambiar_config": "k:O",
}

## Tecla libre junto a Shift. En Mac, Ctrl + clic es clic derecho: correr con Ctrl y pegar bloquearía.
static var spare_key: String = "k:" + OS.get_keycode_string(KEY_ALT if OS.get_name() == "macOS" else KEY_CTRL)

## Versión del cfg: sube cuando hay que corregir algo guardado.
const CFG_VERSION := 5

var path := "user://settings.cfg"
var _values: Dictionary = {}
## acción -> evento ("" = sin asignar)
var _binds: Dictionary[StringName, String] = {}

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	_values = DEFAULTS.duplicate(true)
	_binds.assign(ACTIONS)
	_binds[&"correr"] = spare_key
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK:
		for section: StringName in DEFAULTS:
			for key: StringName in DEFAULTS[section]:
				var v: Variant = cfg.get_value(section, key, DEFAULTS[section][key])
				if typeof(v) == typeof(DEFAULTS[section][key]):
					_values[section][key] = v
		for action: StringName in ACTIONS:
			_binds[action] = str(cfg.get_value("binds", action, _binds[action]))
		# v2: la C pasó a los consumibles; Personaje va a la P si nadie la usa.
		if int(cfg.get_value("meta", "version", 1)) < 2 and _binds[&"personaje"] == "k:C" and conflict(&"personaje", "k:P") == &"":
			_binds[&"personaje"] = "k:P"
		# Una tecla que el jugador ya usaba para otra cosa manda: ese consumible queda sin asignar.
		if int(cfg.get_value("meta", "version", 1)) < 3:
			for action: StringName in [&"consumible_1", &"consumible_2", &"consumible_3"]:
				if conflict(action, _binds[action]) != &"":
					_binds[action] = ""
		# v3: el diario pasó de J a L. Solo si seguía en J y la L no está tomada por otra cosa.
		if int(cfg.get_value("meta", "version", 1)) < 3 and _binds[&"misiones"] == "k:J" and conflict(&"misiones", "k:L") == &"":
			_binds[&"misiones"] = "k:L"
		if int(cfg.get_value("meta", "version", 1)) < 4 and conflict(&"montura", _binds[&"montura"]) != &"":
			_binds[&"montura"] = ""
		if int(cfg.get_value("meta", "version", 1)) < 5 and conflict(&"cambiar_camara", _binds[&"cambiar_camara"]) != &"":
			_binds[&"cambiar_camara"] = ""
		if not cfg.has_section_key("binds", "cambiar_config") and conflict(&"cambiar_config", _binds[&"cambiar_config"]) != &"":
			_binds[&"cambiar_config"] = ""
		for index in range(6, 30):
			var action := CharacterState.action_at(index)
			if not cfg.has_section_key("binds", action) and conflict(action, _binds[action]) != &"":
				_binds[action] = ""
	for action: StringName in ACTIONS:
		_apply_bind(action)
	_apply_window()

func save_settings() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", CFG_VERSION)
	for section: StringName in _values:
		for key: StringName in _values[section]:
			cfg.set_value(section, key, _values[section][key])
	for action: StringName in _binds:
		cfg.set_value("binds", action, _binds[action])
	cfg.set_value("meta", "version", CFG_VERSION)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	return cfg.save(path)

## get_value(seccion, clave); con un solo argumento busca la clave en todas las secciones.
func get_value(section: StringName, key: StringName = &"") -> Variant:
	if key == &"":
		for s: StringName in DEFAULTS:
			if DEFAULTS[s].has(section):
				return get_value(s, section)
		return null
	return _values.get(section, {}).get(key, DEFAULTS.get(section, {}).get(key))

func set_value(section: StringName, key: StringName, value: Variant) -> void:
	if get_value(section, key) == value or (key == &"difficulty" and GameSession.in_combat):
		return
	_values[section][key] = value
	if key == &"shift_mode":
		var sprint: bool = value == "correr"
		_binds[&"correr"] = "k:Shift" if sprint else spare_key
		_binds[&"esquivar"] = spare_key if sprint else "k:Shift"
		_apply_bind(&"correr")
		_apply_bind(&"esquivar")
	if key in [&"window_mode", &"vsync", &"max_fps", &"ui_scale"]:
		_apply_window()
	if key == &"difficulty":
		GameSession.set_difficulty(StringName(value))
	save_settings()
	changed.emit(section, key)

func reset_section(section: StringName) -> void:
	for key: StringName in DEFAULTS.get(section, {}):
		set_value(section, key, DEFAULTS[section][key])
	if section == &"controls":
		reset_binds()

# --- Teclas ---

static func is_skill(action: StringName) -> bool:
	return action in CharacterState.FIRST_ACTIONS or action.begins_with("tecnica_") or action == &"definitiva"

func skill_for(event: InputEvent) -> StringName:
	if not event is InputEventKey:
		return &""
	var key := event_to_string(event, true)
	for action: StringName in _binds:
		if _binds[action] == key and is_skill(action):
			return action
	return &""

func binding(action: StringName) -> String:
	return _binds.get(action, "")

## Nombre visible de la tecla asignada.
func binding_label(action: StringName) -> String:
	var b := binding(action)
	if b.begins_with("m:"):
		return {"1": "Clic izq.", "2": "Clic der.", "3": "Clic central", "4": "Rueda ↑", "5": "Rueda ↓",
			"8": "Ratón 4", "9": "Ratón 5"}.get(b.substr(2), "Ratón " + b.substr(2))
	return b.substr(2) if b else "—"

static func event_to_string(event: InputEvent, modifiers := false) -> String:
	if event is InputEventKey:
		var code: int = event.physical_keycode if event.physical_keycode else event.keycode
		return "k:" + ("Shift+" if modifiers and event.shift_pressed and code != KEY_SHIFT else "") + OS.get_keycode_string(code)
	if event is InputEventMouseButton:
		return "m:%d" % event.button_index
	return ""

## Acción que ya usa ese evento ("" = libre).
func conflict(action: StringName, event: String) -> StringName:
	for other: StringName in _binds:
		if other != action and _binds[other] == event:
			return other
	return &""

## Devuelve la acción en conflicto sin cambiar nada; con swap=true las intercambia y devuelve "".
func remap(action: StringName, event: InputEvent, swap: bool = false) -> StringName:
	var text := event_to_string(event, is_skill(action))
	if text == "" or not ACTIONS.has(action):
		return &""
	var other := conflict(action, text)
	if other != &"":
		if not swap:
			return other
		_binds[other] = _binds[action]
		_apply_bind(other)
	_binds[action] = text
	_apply_bind(action)
	save_settings()
	changed.emit(&"controls", action)
	return &""

func reset_binds() -> void:
	_binds.assign(ACTIONS)
	_binds[&"correr"] = spare_key
	for action: StringName in ACTIONS:
		_apply_bind(action)
	save_settings()
	changed.emit(&"controls", &"binds")

func _apply_bind(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)
	InputMap.action_erase_events(action)
	var text := _binds[action]
	if text.begins_with("m:"):
		var m := InputEventMouseButton.new()
		m.button_index = int(text.substr(2)) as MouseButton
		InputMap.action_add_event(action, m)
	elif text.begins_with("k:"):
		var k := InputEventKey.new()
		k.shift_pressed = text.begins_with("k:Shift+")
		k.physical_keycode = OS.find_keycode_from_string(text.substr(2).trim_prefix("Shift+"))
		InputMap.action_add_event(action, k)

func _apply_window() -> void:
	Engine.max_fps = int(get_value(&"video", &"max_fps"))
	# Escala toda la interfaz (no el 3D). Un valor raro en el cfg no la deja inusable.
	var ui := float(get_value(&"accessibility", &"ui_scale"))
	get_tree().root.content_scale_factor = clampf(ui, 0.8, 1.3) if is_finite(ui) else 1.0
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_args().has("-s"):
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if get_value(&"video", &"vsync") else DisplayServer.VSYNC_DISABLED)
	var mode: String = get_value(&"video", &"window_mode")
	DisplayServer.window_set_mode({"exclusivo": DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN,
		"completa": DisplayServer.WINDOW_MODE_FULLSCREEN}.get(mode, DisplayServer.WINDOW_MODE_WINDOWED))
