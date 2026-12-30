class_name PlayerInput
extends Node
## InputMap -> PlayerCommand cada tick; el mouse mueve la mirada en cada frame.

const PITCH_LIMIT := 1.53
## Grados por píxel con sensibilidad 1.0.
const MOUSE_DEG := 0.4
const TAP_SECONDS := 0.2
static var SKILLS := {&"habilidad_q": PlayerCommand.SKILL_Q, &"habilidad_e": PlayerCommand.SKILL_E,
	&"rapido_1": PlayerCommand.SLOT_1, &"rapido_2": PlayerCommand.SLOT_2,
	&"rapido_3": PlayerCommand.SLOT_3, &"rapido_4": PlayerCommand.SLOT_4}
const PLAIN := {&"saltar": PlayerCommand.JUMP, &"atacar": PlayerCommand.ATTACK,
	&"definitiva": PlayerCommand.ULTIMATE, &"interactuar": PlayerCommand.INTERACT, &"luz": PlayerCommand.LIGHT,
	&"consumible_1": PlayerCommand.ITEM_1, &"consumible_2": PlayerCommand.ITEM_2, &"consumible_3": PlayerCommand.ITEM_3,
	&"montura": PlayerCommand.MOUNT}

@onready var player: Player = get_parent() as Player

var _tick: int = 0
var _sprint_toggle := false
var _secondary_toggle := false
var _skill_toggles: int = 0
var _shift_held: float = 0.0
## Acciones que venían apretadas al cerrarse una pantalla: se ignoran hasta soltarlas.
var _stale: Dictionary = {}

func _ready() -> void:
	for i in 24:
		SKILLS[CharacterState.action_at(6 + i)] = 1 << (18 + i)
	# Si los ajustes todavía no traen la acción, queda en la N.
	if not InputMap.has_action(&"guardar_arma"):
		InputMap.add_action(&"guardar_arma")
		var key := InputEventKey.new()
		key.physical_keycode = KEY_N
		InputMap.action_add_event(&"guardar_arma", key)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var ui := get_node_or_null(^"/root/UiManager")
	if ui:
		ui.connect(&"screen_closed", _on_screen_closed)
		ui.connect(&"screen_opened", func(_id: StringName) -> void: player.combat.drop_charge())

## La tecla que cerró el diálogo (1-4, F, clic) no tiene que gastar una poción ni volver a hablar.
func _on_screen_closed(_id: StringName) -> void:
	for action: StringName in PLAIN.keys() + SKILLS.keys():
		if Input.is_action_pressed(action) or Input.is_action_just_pressed(action):
			_stale[action] = true

func _ui_open() -> bool:
	var ui := get_node_or_null(^"/root/UiManager")
	return ui != null and ui.call(&"is_open")

var _shift_combo := false

## ¿Ese atajo tiene una técnica puesta? Si no, corriendo con Shift el 1 sigue siendo el 1.
func _equipped(action: StringName) -> bool:
	if not action.begins_with("tecnica_"):
		return true
	var c := GameSession.character
	return c.can_use_bars() and StringName(c.loadout.get(CharacterState.slot_at(int(action.trim_prefix("tecnica_")) - 1), &"")) != &""

## ¿Hay alguna técnica puesta en un lugar con Shift? Si no, la esquiva sale al apretar, sin esperar a que sueltes.
func _shift_skills() -> bool:
	var c := GameSession.character
	if not c.can_use_bars():
		return false
	for i in range(CharacterState.BAR_SIZE, CharacterState.BAR_SIZE * CharacterState.BAR_COUNT):
		if c.loadout.has(CharacterState.slot_at(i)) and SettingsService.binding(CharacterState.action_at(i)).begins_with("k:Shift+"):
			return true
	return false

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or _ui_open() or player.dead:
		return
	var skill := SettingsService.skill_for(event)
	if skill == &"":
		return
	if event.shift_pressed:
		if not _equipped(skill):
			return
		_shift_combo = true
		_shift_held = 0.0
		# Godot también marca pulsada la tecla simple. Ignorarla hasta soltarla.
		var plain := SettingsService.event_to_string(event)
		for action: StringName in SettingsService.ACTIONS:
			if SettingsService.binding(action) == plain:
				_stale[action] = true
	get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if _ui_open() or player.combatant.benchmark_protected:
		return
	if not player.dead and player.discipline and (event.is_action_pressed(&"accion_clase") or event.is_action_pressed(&"elegir_forma")):
		if event.is_action_pressed(&"accion_clase"):
			player.discipline.requested = true
		else:
			player.discipline.cycle()
		get_viewport().set_input_as_handled()
		return
	if player.head.third_person and event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			player.head.zoom_distance = clampf(player.head.zoom_distance + (-0.5 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.5),1.6,9.0)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed(&"hombro") and player.head.third_person:
		var side := player.head.shoulder
		player.head.shoulder = 0.62 if side == 0 else (-0.62 if side > 0 else 0.0)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"cambiar_config") and not player.dead:
		ConfigService.next()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"guardar_arma") and not player.dead:
		player.viewmodel.toggle_sheath()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"cambiar_camara") and not player.dead:
		player.head.third_person = not player.head.third_person
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not player.dead:
		var k := deg_to_rad(MOUSE_DEG * float(SettingsService.get_value(&"controls", &"sensitivity")))
		var inv := -1.0 if SettingsService.get_value(&"controls", &"invert_y") else 1.0
		var rel: Vector2 = (event as InputEventMouseMotion).screen_relative
		player.look_yaw = wrapf(player.look_yaw - rel.x * k, -PI, PI)
		player.look_pitch = clampf(player.look_pitch - rel.y * k * inv, player.riding.lowest(), PITCH_LIMIT)

func _physics_process(delta: float) -> void:
	_tick += 1
	player.apply_command(build_command(delta), delta)

func build_command(delta: float) -> PlayerCommand:
	var cmd := PlayerCommand.new()
	cmd.tick = _tick
	cmd.yaw = player.look_yaw
	cmd.pitch = player.look_pitch
	if _ui_open() or player.combatant.benchmark_protected:
		_secondary_toggle = false
		_skill_toggles = 0
		_shift_held = 0.0
		return cmd
	var v := Input.get_vector(&"mover_izquierda", &"mover_derecha", &"mover_atras", &"mover_adelante")
	cmd.move = v
	for action: StringName in PLAIN:
		if _down(action):
			cmd.buttons |= PLAIN[action]
	_dodge_and_sprint(cmd, delta)
	_secondary(cmd)
	_skills(cmd)
	return cmd

## just_pressed cubre toques más cortos que un tick.
func _down(action: StringName) -> bool:
	if _stale.has(action):
		if not Input.is_action_pressed(action):
			_stale.erase(action)
		return false
	return Input.is_action_pressed(action) or Input.is_action_just_pressed(action)

func _dodge_and_sprint(cmd: PlayerCommand, delta: float) -> void:
	var hold: bool = SettingsService.get_value(&"controls", &"hold_sprint")
	var sprint := false
	var shift_dodge := SettingsService.binding(&"esquivar") == "k:Shift"
	if _shift_combo:
		_shift_held = 0.0
		if not Input.is_key_pressed(KEY_SHIFT):
			_shift_combo = false
		if shift_dodge:
			if _down(&"correr"):
				cmd.buttons |= PlayerCommand.SPRINT
			return
	if SettingsService.get_value(&"controls", &"shift_mode") == "ambas":
		# Un toque esquiva (al soltar); mantener corre.
		if Input.is_action_pressed(&"esquivar"):
			_shift_held += delta
		elif _shift_held > 0.0 or Input.is_action_just_pressed(&"esquivar"):
			if _shift_held <= TAP_SECONDS:
				cmd.buttons |= PlayerCommand.DODGE
			_shift_held = 0.0
		sprint = _shift_held > TAP_SECONDS
	elif shift_dodge and _shift_skills():
		# Al soltar se distingue el toque de esquiva de un acorde Shift + tecla.
		if Input.is_action_just_released(&"esquivar"):
			cmd.buttons |= PlayerCommand.DODGE
	elif _down(&"esquivar"):
		cmd.buttons |= PlayerCommand.DODGE
	if hold:
		sprint = sprint or _down(&"correr")
	else:
		if Input.is_action_just_pressed(&"correr"):
			_sprint_toggle = not _sprint_toggle
		if cmd.move.y <= 0.0:
			_sprint_toggle = false
		sprint = sprint or _sprint_toggle
	if sprint:
		cmd.buttons |= PlayerCommand.SPRINT

func _secondary(cmd: PlayerCommand) -> void:
	var key: StringName = &"hold_cast" if player.combat.weapon_kind() in [&"baston", &"arco"] else &"hold_block"
	if SettingsService.get_value(&"controls", key):
		_secondary_toggle = _down(&"secundario")
	elif Input.is_action_just_pressed(&"secundario"):
		_secondary_toggle = not _secondary_toggle
	if _secondary_toggle:
		cmd.buttons |= PlayerCommand.SECONDARY

## Sin "mantener": un toque carga y otro lanza.
func _skills(cmd: PlayerCommand) -> void:
	var toggle: bool = not SettingsService.get_value(&"controls", &"hold_cast")
	# Lo que no se carga ni se sostiene (o no salió) no queda "apretado" para el toque siguiente.
	if toggle and _skill_toggles != 0 and player.combat.action != &"spell_charge" and not is_instance_valid(player.caster.channel if player.caster else null) \
			and player.combat.action != &"cast":
		_skill_toggles = 0
	for action: StringName in SKILLS:
		var bit: int = SKILLS[action]
		if not toggle:
			if _down(action):
				cmd.buttons |= bit
			continue
		if _stale.has(action):
			if not Input.is_action_pressed(action):
				_stale.erase(action)
			continue
		if Input.is_action_just_pressed(action):
			_skill_toggles ^= bit
		cmd.buttons |= _skill_toggles & bit
