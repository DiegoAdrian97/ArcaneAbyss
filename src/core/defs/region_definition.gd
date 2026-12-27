class_name RegionDefinition
extends Def
## Región de superficie.

## Escena de la región.
@export_file("*.tscn") var scene_path: String
## Lugar en el continente: metros desde el centro del Valle (x este, z sur). 
@export var origin := Vector3.ZERO
## Medio lado: la región es un cuadrado de `half` × 2 metros.
@export var half: float = 256.0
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

## Las pruebas de la historia recorren la campaña entera aunque falten escenas.
static var story_test := false

## La región existe en esta versión. Sin escena declarada (el Abismo) se arma sola.
static func playable(id: StringName) -> bool:
	if story_test:
		return true
	var r := Database.get_def(&"region", id) as RegionDefinition
	return r == null or r.scene_path == "" or ResourceLoader.exists(r.scene_path)
