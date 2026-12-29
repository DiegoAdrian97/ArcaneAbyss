class_name CraftStation
extends Interactable
## Forja, mesas y banco de hechizos: abren su pantalla.

## [prompt, pantalla, station de receta, sonido, color]
const KINDS := {
	&"forja": ["Usar la forja", &"artesania", &"yunque", &"fabricar_martillo", Color(0.35, 0.2, 0.15)],
	&"mesa_encantamiento": ["Encantar", &"artesania", &"mesa_encantamiento", &"fabricar_magia", Color(0.3, 0.2, 0.45)],
	&"mesa_alquimia": ["Preparar pociones", &"artesania", &"mesa_alquimia", &"pocion", Color(0.2, 0.35, 0.25)],
	&"banco_carpintero": ["Usar el banco de carpintero", &"artesania", &"banco_carpintero", &"construir_colocar", Color(0.4, 0.28, 0.15)],
	&"banco_hechizos": ["Forjar hechizos", &"banco_hechizos", &"banco_hechizos", &"ui_abrir", Color(0.2, 0.3, 0.5)],
}

@export_enum("forja", "mesa_encantamiento", "mesa_alquimia", "banco_carpintero", "banco_hechizos") var kind: String = "forja"

func _setup() -> void:
	var info: Array = KINDS[StringName(kind)]
	prompt = info[0]
	if kind == "banco_hechizos" and GameSession.character.hero_class != "":
		prompt = "Configurar técnicas"
	use_sound = info[3]
	use_size = Vector3(1.8, 1.4, 1.2)
	add_child(Props.solid(Vector3(1.4, 0.9, 0.7)))
	add_child(Props.model(kind, Vector3(1.4, 0.9, 0.7), info[4]))

func _use(_player: Node) -> bool:
	var info: Array = KINDS[StringName(kind)]
	UiManager.open(info[1], {"station": info[2]})
	vfx(info[4], 8, 1.1)
	return true
