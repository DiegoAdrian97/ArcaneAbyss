class_name SpellDefinition
extends Def
## Nombre propio de una clave elemento.forma.modificador (el id ES la clave). -1 = sin override.

@export_group("Overrides numéricos")
## Daño base (antes de poder mágico y bonos).
@export var damage: float = -1.0
## Costo de maná base.
@export var cost: float = -1.0
## Recarga en segundos.
@export var cooldown: float = -1.0
## Alcance en metros.
@export var cast_range: float = -1.0
## Radio en metros.
@export var radius: float = -1.0
## Duración en segundos.
@export var duration: float = -1.0
## Velocidad del proyectil (m/s).
@export var speed: float = -1.0
## Intervalo entre impactos (s).
@export var tick: float = -1.0
## Objetivos máximos.
@export var max_targets: int = -1
## Saltos de cadena.
@export var jumps: int = -1
## Fracción de daño perdida por salto.
@export var jump_falloff: float = -1.0

func def_kind() -> StringName:
	return &"spell"
