class_name TalentDefinition
extends Def
## Talento. 1 punto por rango.

## Árbol; qué clase ve cada uno está en TalentService.CLASS_TREES.
@export var school: StringName
## Escalón 0..4; puntos requeridos en TalentService.TIER_POINTS.
@export var tier: int = 0
## Rangos máximos.
@export var max_rank: int = 1
## IDs de talentos previos (con al menos 1 rango).
@export var requires: Array[StringName] = []
## Talentos con el mismo grupo se excluyen.
@export var exclusive_group: StringName
## {stat: valor por rango} (suma plana).
@export var stats_per_rank: Dictionary[StringName, float] = {}
## {stat: % por rango} (modo PCT).
@export var pct_per_rank: Dictionary[StringName, float] = {}
## Flags que activa con ≥1 rango.
@export var flags: Array[StringName] = []
## Icono.
@export_file var icon_path: String
## Dibujo de UiGlyphs.MOTIFS que cuenta qué hace.
@export var motif: StringName

func def_kind() -> StringName:
	return &"talent"
