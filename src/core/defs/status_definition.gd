class_name StatusDefinition
extends Def
## Estado alterado. La potencia la trae cada aplicación.

## Color.
@export var color: Color = Color.WHITE
## Duración por defecto (s).
@export var duration: float = 4.0
## Intervalo de daño/curación (0 = sin tick).
@export var tick: float = 0.0
## Elemento del daño por tick (potency = daño por segundo).
@export var dot_element: StringName
## Es control (rendimientos decrecientes).
@export var is_control: bool = false
## Beneficio (no lo resiste res_control).
@export var beneficial: bool = false
## Multiplicador de daño recibido.
@export var damage_taken_mult: float = 1.0
## Multiplicador de daño causado.
@export var damage_dealt_mult: float = 1.0
## Multiplicador de velocidad.
@export var speed_mult: float = 1.0

func def_kind() -> StringName:
	return &"status"
