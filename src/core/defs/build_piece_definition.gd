class_name BuildPieceDefinition
extends Def
## Pieza de construcción (grilla 1 m).

## estructura mueble decoracion.
@export var category: StringName
## Escena o modelo.
@export_file var scene_path: String
## Celdas que ocupa.
@export var size: Vector3i = Vector3i.ONE
## {recurso: cantidad}.
@export var cost: Dictionary[StringName, int] = {}
## Puede rotar de a 90°.
@export var rotatable: bool = true
## Necesita apoyo debajo.
@export var needs_support: bool = true
## Nivel de oficio construcción.
@export var level_req: int = 1

func def_kind() -> StringName:
	return &"piece"
