extends Interactable
## Cristales chicos del refugio (s8): se golpean del más grave (el más grande) al más agudo. Uno errado y se vuelve a empezar.

const MODELO := "res://assets/regions/cordillera/cristal_cantor.glb"
const MISION := &"s8_eco_cristal"
const OBJETIVO := &"cristal_cantor"
const PASO := &"coro_cordillera" ## cuántos van bien; flag en la partida
const NOTAS: Array[float] = [261.6, 329.6, 440.0]

@export_range(0, 2) var orden := 0 ## 0 = el más grave

var _voz: AudioStreamPlayer3D


func _setup() -> void:
	prompt = "Golpear el cristal"
	use_size = Vector3(1.0, 2.4, 1.0)
	add_to_group(&"coro_cordillera")
	var cuerpo := (load(MODELO) as PackedScene).instantiate() as Node3D
	cuerpo.scale = Vector3.ONE * [1.5, 1.15, 0.8][orden]
	MaterialLibrary.apply(cuerpo)
	add_child(cuerpo)
	add_child(Props.light(Color(0.35, 0.85, 1.0), 0.9, 4.0, Vector3(0, 2.0, 0)))
	_voz = AudioStreamPlayer3D.new()
	_voz.bus = &"Mundo"
	add_child(_voz)
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated, EventBus.quest_completed]:
		s.connect(func(_id: StringName) -> void: _habilitar())
	_habilitar()


func _habilitar() -> void:
	var step := QuestService.current_step(MISION)
	enabled = not is_done() and step != null and step.target == OBJETIVO


func interact(player: Node) -> void:
	if not enabled:
		return
	if _voz.is_inside_tree():
		_voz.stream = CrystalTuner.note(NOTAS[orden])
		_voz.play()
	vfx(Color(0.4, 0.85, 1.0), 16, 1.2)
	var van := int(GameSession.flag(PASO, 0))
	if orden != van:
		GameSession.set_flag(PASO, 1 if orden == 0 else 0)
		say("Desafinó. Empezá por el más grave, que es el más grande.", &"mal")
		return
	GameSession.set_flag(PASO, van + 1)
	if van + 1 < NOTAS.size():
		say("Afinado %d de %d." % [van + 1, NOTAS.size()], &"bien")
		return
	say("Los tres cantan juntos. El alud va a esperar.", &"bien")
	for n: Node in get_tree().get_nodes_in_group(&"coro_cordillera"):
		(n as Interactable).mark_done()
		(n as Interactable).enabled = false
	for i in NOTAS.size():
		QuestService.notify(&"interact", OBJETIVO)
	used.emit(player)
