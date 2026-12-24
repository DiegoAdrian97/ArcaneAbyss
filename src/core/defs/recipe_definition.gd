class_name RecipeDefinition
extends Def
## Receta de oficio.

## herreria encantamiento alquimia construccion.
@export var profession: StringName
## Nivel de oficio requerido.
@export var level_req: int = 1
## {recurso: cantidad}.
@export var cost: Dictionary[StringName, int] = {}
## Objeto que se consume como base (ej. el bastón que se mejora).
@export var input_item: StringName
## Objeto producido.
@export var output_item: StringName
## Cantidad producida.
@export var output_count: int = 1
## Rareza del producto.
@export var output_rarity: StringName = &"comun"
## Runa que otorga (ej. absorcion).
@export var output_rune: StringName
## XP de oficio.
@export var xp: int = 20
## Estación necesaria (yunque, mesa_encantamiento, mesa_alquimia…); vacío = cualquiera.
@export var station: StringName
## World flag que la desbloquea (vacío = siempre).
@export var unlock_flag: StringName

func def_kind() -> StringName:
	return &"recipe"
