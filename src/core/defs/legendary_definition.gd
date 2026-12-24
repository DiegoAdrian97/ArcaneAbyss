class_name LegendaryDefinition
extends Def
## Legendario/mítico: un objeto base + efecto que cambia una habilidad.

## ID del ItemDefinition base.
@export var item_base: StringName
## Flags que activa (ver CombatResolver.FLAGS y los de magia).
@export var flags: Array[StringName] = []
## Stats extra {stat: valor}.
@export var stats: Dictionary[StringName, float] = {}
## Rareza mítica (máx. 1 equipado).
@export var mythic: bool = false
## Míticos: "", sin_arma_secundaria, un_solo_anillo, sin_amuleto.
@export var restriction: StringName
## Nivel mínimo para que caiga.
@export var min_level: int = 1
## Peso en el sorteo.
@export var weight: float = 1.0
## IDs de enemigos/jefes que pueden soltarlo (vacío = cualquiera).
@export var sources: Array[StringName] = []

func def_kind() -> StringName:
	return &"legendary"
