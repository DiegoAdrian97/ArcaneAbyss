class_name RegionDefinition
extends Def
## Región de superficie.

## Escena de la región.
@export_file("*.tscn") var scene_path: String
## Nivel mínimo.
@export var level_min: int = 1
## Nivel máximo.
@export var level_max: int = 10
## Prefijo de música (valle -> valle_explora / valle_combate).
@export var music: StringName
## Ambientes de día.
@export var ambience_day: Array[StringName] = []
## Ambientes de noche.
@export var ambience_night: Array[StringName] = []
## [{id, weight}] enemigos.
@export var enemies: Array[Dictionary] = []
## {clima: peso}.
@export var weather: Dictionary = {}
## Reverb: exterior cueva cripta.
@export var reverb: StringName = &"exterior"

func def_kind() -> StringName:
	return &"region"
