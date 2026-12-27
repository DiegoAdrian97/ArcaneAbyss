class_name LootTable
extends Def
## Tabla de botín por enemigo, región y nivel.

## Región a la que aplica por defecto (si el enemigo no tiene tabla).
@export var region: StringName
## Nivel mínimo.
@export var min_level: int = 1
## Nivel máximo.
@export var max_level: int = 100
## [{item, weight}]; vacío = todos los objetos droppable.
@export var entries: Array[Dictionary] = []
## En las tablas de zona: entre qué niveles está lo que cae ahí (0 = sin techo).
@export var loot_min: int = 1
@export var loot_max: int = 0
## En las tablas de zona: los conjuntos que se encuentran más seguido ahí.
@export var sets: Array[StringName] = []
## Probabilidad de que un enemigo común suelte objeto.
@export var drop_chance: float = 0.12
## Oro mínimo (nivel 1).
@export var gold_min: int = 1
## Oro máximo (nivel 1).
@export var gold_max: int = 6
## [{id, chance, min, max}] recursos extra.
@export var materials: Array[Dictionary] = []

func def_kind() -> StringName:
	return &"loot"
