class_name NpcDefinition
extends Def
## Personaje no jugador.

## Región donde vive.
@export var region: StringName
## orden_sello circulo_vacio liga_artesanos o vacío.
@export var faction: StringName
## Diálogo principal.
@export var dialogue: StringName
## Escena del modelo.
@export_file("*.tscn") var scene_path: String
## Cara, pelo, barba y color propios (ver Rostro): {cara, pelo, barba, color, canas, sombrero}.
@export var aspecto: Dictionary = {}
## Comercia.
@export var merchant: bool = false
## IDs de objetos que puede vender (rotan por día).
@export var stock: Array[StringName] = []
## Cuántos ofrece por día.
@export var stock_size: int = 8
## Servicios: herreria encantamiento alquimia banco reparar respec.
@export var services: Array[StringName] = []
## Rutina [{hour, point, anim}].
@export var routine: Array[Dictionary] = []
## Saludos por nivel: {nivel_minimo: [frases]} (1,10,25,50,75).
@export var greetings: Dictionary = {}

func def_kind() -> StringName:
	return &"npc"
