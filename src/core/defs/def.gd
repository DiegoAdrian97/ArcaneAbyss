class_name Def
extends Resource
## Base de toda definición de contenido (inmutable).

## ID estable en snake_case español.
@export var id: StringName
## Nombre visible.
@export var display_name: String
## Texto visible corto.
@export_multiline var description: String

## Kind de Database (&"item", &"enemy"…).
func def_kind() -> StringName:
	return &""
