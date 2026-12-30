extends CanvasLayer
## Autoload UiManager: una pantalla modal a la vez (scenes/ui/<id>.tscn) sobre el HUD.
## El mundo sigue andando detrás: PlayerInput corta los controles mientras hay una abierta. Solo LOCKED lo pausa.
## Si la pantalla define setup(data: Dictionary) se llama antes de agregarla.

signal screen_opened(id: StringName)
signal screen_closed(id: StringName)

const DIR := "res://scenes/ui/"
## No liberan el mouse.
const PASSIVE: Array[StringName] = [&"hud", &"construccion"]
## No se cierran con la tecla de pausa, y son las únicas que detienen el mundo.
const LOCKED: Array[StringName] = [&"menu", &"muerte", &"epilogo", &"carga"]
const HOTKEYS := {&"inventario": &"inventario", &"grimorio": &"grimorio", &"talentos": &"talentos",
	&"mapa": &"mapa", &"misiones": &"misiones", &"personaje": &"personaje", &"construir": &"construccion"}

var current: StringName = &""
var _screen: Node
var _hud: Node
var _loading: Node
var _alarm: TextureRect ## Bordes rojos: con una pantalla abierta no se ve el HUD y te pueden estar pegando.

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.dialogue_requested.connect(func(npc: StringName, dialogue: StringName) -> void:
		open(&"dialogo", {"npc": npc, "dialogue": dialogue}))
	EventBus.actor_damaged.connect(_on_damage)

func is_open() -> bool:
	return current != &""

func _instance(id: StringName) -> Node:
	var path := DIR + id + ".tscn"
	if not ResourceLoader.exists(path):
		push_warning("UiManager: no existe " + path)
		return null
	return (load(path) as PackedScene).instantiate()

func open(screen: StringName, data: Dictionary = {}) -> void:
	if screen == &"banco_hechizos" and GameSession.character.hero_class != "":
		screen = &"grimorio"
	if screen == &"hud":
		show_hud()
		return
	var node := _instance(screen)
	if node == null:
		return
	close()
	current = screen
	_screen = node
	if node.has_method(&"setup"):
		node.call(&"setup", data)
	add_child(node)
	if not PASSIVE.has(screen):
		get_tree().paused = LOCKED.has(screen) and not Coop.net.local_id
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	screen_opened.emit(screen)

func close() -> void:
	if current == &"":
		return
	var id := current
	current = &""
	if is_instance_valid(_screen):
		remove_child(_screen)
		_screen.queue_free()
	_screen = null
	get_tree().paused = false
	if _hud:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	screen_closed.emit(id)

func _on_damage(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if not is_open() or PASSIVE.has(current) or target.faction != Combatant.Faction.PLAYER or r.final <= 0.0:
		return
	if _alarm == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.75, 0.05, 0.03, 0.0), Color(0.75, 0.05, 0.03, 0.0), Color(0.75, 0.05, 0.03, 0.75)])
		g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 1.0)
		_alarm = TextureRect.new()
		_alarm.texture = t
		_alarm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_alarm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_alarm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_alarm)
	move_child(_alarm, -1)
	_alarm.modulate.a = maxf(0.35, float(SettingsService.get_value(&"accessibility", &"flashes")))
	create_tween().tween_property(_alarm, ^"modulate:a", 0.0, 0.7)

func close_all() -> void:
	close()

func show_hud() -> void:
	if _hud == null:
		_hud = _instance(&"hud")
		if _hud:
			add_child(_hud)
			move_child(_hud, 0)
	if not is_open() and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func hide_hud() -> void:
	if _hud:
		_hud.queue_free()
		_hud = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func show_loading(on: bool) -> void:
	if on and _loading == null:
		_loading = _instance(&"carga")
		if _loading:
			add_child(_loading)
	elif not on and _loading:
		_loading.queue_free()
		_loading = null

func _unhandled_input(event: InputEvent) -> void:
	if _hud == null:
		return
	if event.is_action_pressed(&"pausa"):
		if not is_open():
			open(&"pausa")
		elif not LOCKED.has(current):
			close()
		get_viewport().set_input_as_handled()
		return
	for action: StringName in HOTKEYS:
		if event.is_action_pressed(action):
			var screen: StringName = HOTKEYS[action]
			if current == screen:
				close()
			elif not is_open():
				open(screen)
			get_viewport().set_input_as_handled()
			return
