class_name RuneDefinition
extends Def
## Runa: elemento, forma o modificador. SpellFactory lee todos los números de acá.

## &"elemento", &"forma" o &"modificador".
@export var kind: StringName
## Color de magia.
@export var color: Color = Color.WHITE
## Multiplicador de daño.
@export var damage_mult: float = 1.0
## Multiplicador de costo.
@export var cost_mult: float = 1.0
## Multiplicador de recarga (modificadores).
@export var cooldown_mult: float = 1.0
## Multiplicador de duración.
@export var duration_mult: float = 1.0

@export_group("Forma")
## Recarga base en segundos.
@export var cooldown: float = 0.0
## Alcance en metros.
@export var cast_range: float = 0.0
## Radio en metros (en modificador: radio propio si es mayor).
@export var radius: float = 0.0
## Duración en segundos (en modificador: se suma a la de la forma).
@export var duration: float = 0.0
## Velocidad en m/s.
@export var speed: float = 0.0
## Intervalo entre impactos.
@export var tick: float = 0.0
## Objetivos máximos (0 = sin límite de la forma).
@export var max_targets: int = 1
## Capacidad de escudo como múltiplo de la potencia base.
@export var shield_mult: float = 0.0

@export_group("Modificador")
## Saltos de cadena.
@export var jumps: int = 0
## Fracción de daño perdida por salto.
@export var jump_falloff: float = 0.0
## Fracción del daño convertida en vida/maná.
@export var absorb: float = 0.0

@export_group("Elemento")
## [{id, seconds, potency, scales}]; scales = potency es fracción del daño del hechizo.
@export var statuses: Array[Dictionary] = []
## Fracción de resistencia ignorada.
@export var resist_ignore: float = 0.0

func def_kind() -> StringName:
	return &"rune"
