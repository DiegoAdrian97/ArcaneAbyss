extends "res://tests/partida_bot_pasos.gd"
## El mismo bot, con mouse y teclado de verdad: traduce cada PlayerCommand a eventos de entrada que pasan
## por la ventana, el InputMap y PlayerInput. Lo que un jugador no pueda hacer con las manos, acá falla.

const MOVES := {&"mover_adelante": Vector2(0, 1), &"mover_atras": Vector2(0, -1), &"mover_izquierda": Vector2(-1, 0), &"mover_derecha": Vector2(1, 0)}
var _held := {}

func _physics_process(_delta: float) -> void:
	if player == null or get_tree().paused or UiManager.is_open():
		_release_all()
		return
	var k := deg_to_rad(PlayerInput.MOUSE_DEG * float(SettingsService.get_value(&"controls", &"sensitivity")))
	var turn := Vector2(-wrapf(cmd.yaw - player.look_yaw, -PI, PI), -(cmd.pitch - player.look_pitch)) / k
	if turn.length() > 0.5:
		var m := InputEventMouseMotion.new()
		m.relative = turn
		m.screen_relative = turn
		Input.parse_input_event(m)
	for action: StringName in MOVES:
		_hold(action, cmd.move.dot(MOVES[action]) > 0.5)
	var table: Dictionary = PlayerInput.PLAIN.merged(PlayerInput.SKILLS)
	table[&"esquivar"] = PlayerCommand.DODGE
	table[&"correr"] = PlayerCommand.SPRINT
	table[&"secundario"] = PlayerCommand.SECONDARY
	for action: StringName in table:
		_hold(action, cmd.buttons & int(table[action]) != 0)
	Input.flush_buffered_events()

func _hold(action: StringName, on: bool) -> void:
	if bool(_held.get(action, false)) == on:
		return
	_held[action] = on
	var e := InputMap.action_get_events(action)[0].duplicate() as InputEvent
	e.set(&"pressed", on)
	Input.parse_input_event(e)

func _release_all() -> void:
	for action: StringName in _held:
		_hold(action, false)

func _run() -> void:
	if OS.get_cmdline_user_args().has("todo"):
		await super._run()
		return
	DisplayServer.window_move_to_foreground()
	check(DisplayServer.get_name() != "headless", "hay ventana y mouse capturable")
	GameSession.new_game(SLOT, "Manos", &"normal")
	GameSession.character.hero_class = "Guerrero" # como sale del menú: sin clase no hay instructor
	await SceneRouter.start_game(SLOT)
	await loaded()
	# Un jugador nuevo primero pasea: nada de lo que haga antes de tiempo puede trabar el tutorial.
	cmd.yaw = player.look_yaw
	for i in 40:
		cmd.yaw += 0.12
		await frames(1)
	await passed(&"m1_despertar", "mirar")
	await m1()
	print("MANOS %s: %d bien, %d fallas" % ["OK" if fails.is_empty() else "MAL", passes, fails.size()])
	get_tree().quit(1 if fails else 0)
