class_name TriggerZone
extends Area3D
## Zona: objetivo "reach", POI, música/ambiente/reverb, título y pista de tutorial.

signal entered()

const GROUP := &"zonas"

@export var reach_id: StringName
@export var size: Vector3 = Vector3(10, 4, 10)
@export var music: StringName
@export var ambience: Array[StringName] = []
@export var reverb: StringName
@export var title: String = ""
@export var tutorial_hint: StringName

func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = 1 << 7
	collision_mask = 1 << 1
	add_child(Props.shape(size, Vector3(0, size.y * 0.5, 0)))
	if reverb == &"cueva":
		Sondas.mark(self, AABB(Vector3(-size.x * 0.5, 0, -size.z * 0.5), size))
	body_entered.connect(func(b: Node3D) -> void:
		if b is Player:
			enter())

func enter() -> void:
	if reach_id != &"":
		if GameSession.world.pois.has(reach_id):
			QuestService.notify(&"reach", reach_id)
		else:
			# QuestService cuenta el "reach" al escuchar la señal.
			GameSession.world.pois[reach_id] = true
			EventBus.poi_discovered.emit(reach_id)
			if title != "":
				EventBus.toast.emit(title, &"mision")
				AudioService.play(&"mision_paso")
	if music != &"":
		AudioService.music(music)
	if not ambience.is_empty():
		AudioService.ambience(ambience)
	if reverb != &"":
		AudioService.set_reverb(reverb)
	if tutorial_hint != &"" and SettingsService.get_value(&"gameplay", &"tutorials"):
		EventBus.tutorial_hint.emit(tutorial_hint)
	entered.emit()
