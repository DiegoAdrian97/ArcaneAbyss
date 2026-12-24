class_name QuestSpot
extends Interactable
## Quest "interact" target: usable only while some active quest waits for it (07_ids_mundo rule 2).

@export_enum("fractura", "runa", "herramientas", "luz", "altar", "espada") var look: String = "runa"
@export var tutorial: StringName ## notifies this tutorial_action too

var _visual: Node3D


func _setup() -> void:
	prompt = {"fractura": "Tocar la fractura", "runa": "Tomar la runa", "herramientas": "Recoger las herramientas",
		"luz": "Apagar la luz", "altar": "Tocar el altar", "espada": "Agarrar la espada"}[look]
	use_sound = {"fractura": &"runa_nueva", "runa": &"runa_nueva", "herramientas": &"recoger", "luz": &"runa_nueva",
		"altar": &"runa_nueva", "espada": &"recoger"}[look]
	use_size = Vector3(1.4, 1.8, 1.4)
	_visual = Node3D.new()
	add_child(_visual)
	match look:
		"fractura":
			for i in 5:
				var s := Props.box(Vector3(0.09, 1.0 - i * 0.12, 0.09), Color(0.95, 0.2, 0.8), Vector3((i % 2) * 0.22 - 0.1, 0.7 + i * 0.38, 0), 5.0)
				s.rotation.z = 0.5 if i % 2 == 0 else -0.6
				_visual.add_child(s)
			_visual.add_child(Props.light(Color(0.9, 0.2, 0.8), 2.5, 10.0, Vector3(0, 1.6, 0)))
		"herramientas":
			_visual.add_child(Props.box(Vector3(0.9, 0.3, 0.5), Color(0.3, 0.2, 0.12), Vector3(0, 0.15, 0)))
			_visual.add_child(Props.box(Vector3(0.7, 0.07, 0.07), Color(0.4, 0.42, 0.45), Vector3(0, 0.34, 0)))
			_visual.add_child(Props.light(Color(1.0, 0.75, 0.4), 0.8, 4.0, Vector3(0, 1.0, 0)))
		"espada":
			_visual.add_child(Props.box(Vector3(0.9, 0.8, 0.6), Color(0.28, 0.2, 0.13), Vector3(0, 0.4, 0)))
			_visual.add_child(Props.box(Vector3(0.75, 0.04, 0.09), Color(0.55, 0.57, 0.6), Vector3(0.05, 0.84, 0)))
			_visual.add_child(Props.box(Vector3(0.05, 0.06, 0.3), Color(0.4, 0.3, 0.18), Vector3(-0.25, 0.85, 0)))
		_:
			var color := Color(0.4, 0.8, 1.0) if look != "luz" else Color(0.45, 1.0, 0.75)
			var gem := Props.box(Vector3(0.2, 0.28, 0.2), color, Vector3(0, 1.1, 0), 3.0)
			gem.rotation_degrees = Vector3(35, 45, 0)
			_visual.add_child(gem)
			_visual.add_child(Props.light(color, 1.2, 6.0, Vector3(0, 1.3, 0)))
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated, EventBus.quest_completed]:
		s.connect(func(_id: StringName) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	var target := quest_id if quest_id != &"" else uid
	var wanted := false
	for q: StringName in QuestService.active_quests():
		var step := QuestService.current_step(q)
		if step != null and (step.target == target or (tutorial != &"" and step.target == tutorial)):
			wanted = true
	enabled = wanted and not is_done()
	# Sword, tools and lights disappear once taken; rift and runes stay, dimmed.
	_visual.visible = not (is_done() and look in ["espada", "herramientas", "luz", "runa"])


func _use(_player: Node) -> bool:
	if is_done():
		return false
	mark_done()
	if tutorial != &"":
		QuestService.notify(&"tutorial_action", tutorial)
	vfx(Color(0.7, 0.6, 1.0), 30, 1.1)
	_refresh.call_deferred()
	return true
