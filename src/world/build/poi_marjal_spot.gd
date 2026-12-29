extends QuestSpot
## Objetivo de misión del Marjal: el mismo QuestSpot con su propio cartel y, si tiene, lo que se oye al usarlo.

@export var label: String = ""
@export_multiline var echo: String = ""


func _setup() -> void:
	super()
	if label != "":
		prompt = label


func _use(player: Node) -> bool:
	if not super(player):
		return false
	if echo != "":
		EventBus.subtitle.emit("Eco", echo, 7.0)
		AudioService.play(&"hechizo_descubierto", global_position)
	return true
