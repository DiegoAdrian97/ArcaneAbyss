class_name MilestoneDefinition
extends Def
## Hito de poder por nivel.

## Nivel en que se desbloquea.
@export var level: int = 1
## Flags que activa.
@export var flags: Array[StringName] = []
## Stats que suma.
@export var stats: Dictionary[StringName, float] = {}

func def_kind() -> StringName:
	return &"milestone"
