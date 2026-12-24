class_name AffixDefinition
extends Def
## Afijo aleatorio de objeto. display_name es el sufijo ("de la brasa").

## Stat de StatBlock que modifica.
@export var stat: StringName
## Valor mínimo a nivel 1.
@export var min_value: float = 1.0
## Valor máximo a nivel 1.
@export var max_value: float = 1.0
## Incremento del rango por nivel del objeto (fracción: 0.03 = +3 %/nivel).
@export var per_level: float = 0.0
## Ranuras válidas (vacío = todas).
@export var slots: Array[StringName] = []
## Peso en el sorteo.
@export var weight: float = 1.0
## Nivel de objeto mínimo.
@export var min_level: int = 1

func def_kind() -> StringName:
	return &"affix"
