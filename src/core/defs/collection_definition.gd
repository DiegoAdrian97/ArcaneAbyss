class_name CollectionDefinition
extends Def
## Conjunto de reliquias con bonus por cantidad equipada.

## IDs de ItemDefinition o LegendaryDefinition del conjunto.
@export var pieces: Array[StringName] = []
## {cantidad: {stat: valor}}.
@export var bonuses: Dictionary = {}
## {cantidad: flag}.
@export var flag_bonuses: Dictionary = {}

func def_kind() -> StringName:
	return &"collection"
