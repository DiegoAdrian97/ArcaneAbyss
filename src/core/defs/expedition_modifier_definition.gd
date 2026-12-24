class_name ExpeditionModifierDefinition
extends Def
## Modificador de expedición (se muestra antes de entrar; nunca inmunidades).

## Stats planas sumadas a los enemigos.
@export var enemy_stats: Dictionary[StringName, float] = {}
## Multiplicador de recompensa (oro, materiales).
@export var reward_mult: float = 1.0
## Élites adicionales.
@export var extra_elites: int = 0
## Multiplicador de cantidad de enemigos.
@export var enemy_count_mult: float = 1.0
## Multiplicador de gravedad.
@export var gravity_mult: float = 1.0
## Límite de tiempo en segundos (0 = sin).
@export var time_limit: float = 0.0
## Elemento cuyas recompensas aumentan.
@export var reward_element: StringName
## Flags para mundo/mazmorra (niebla, suelo_inestable…).
@export var flags: Array[StringName] = []

func def_kind() -> StringName:
	return &"modifier"
