class_name CollectionDefinition
extends Def
## Conjunto con bonus por cantidad de piezas puestas: reliquias legendarias, o ropa y armas que caen como conjunto (gear).

## IDs de ItemDefinition o LegendaryDefinition del conjunto.
@export var pieces: Array[StringName] = []
## {cantidad: {stat: valor}}.
@export var bonuses: Dictionary = {}
## {cantidad: flag}.
@export var flag_bonuses: Dictionary = {}
## {cantidad: qué hace, dicho para el jugador}.
@export var texts: Dictionary = {}
## Sus piezas caen con rareza "conjunto", desde min_level.
@export var gear: bool = false
@export var min_level: int = 1
## Tipo (veneno, sangrado, fuego, espinas, hielo, animas, rayo, mezcla): agrupa en la pantalla Conjuntos.
@export var kind: StringName

## Cantidades que activan algo, de menor a mayor.
func steps() -> Array:
	var out := {}
	for d: Dictionary in [bonuses, flag_bonuses]:
		for n: int in d:
			out[n] = true
	var list := out.keys()
	list.sort()
	return list

func def_kind() -> StringName:
	return &"collection"
