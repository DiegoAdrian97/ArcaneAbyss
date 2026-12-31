class_name FlagSwitch
extends Node
## Muestra `shown_when_true` y/o `hidden_when_true` según un flag del mundo (show/hide/swap).

@export var flag: StringName
## Valor que cuenta como verdadero (vacío = cualquier valor "encendido").
@export var equals: String = ""
@export var shown_when_true: Array[NodePath] = []
@export var hidden_when_true: Array[NodePath] = []

func _ready() -> void:
	EventBus.world_flag_changed.connect(func(key: StringName, _v: Variant) -> void:
		if key == flag:
			apply())
	Coop.story.changed.connect(apply) # de visita mandan las marcas del anfitrión, que llegan sin world_flag_changed
	apply.call_deferred()

func is_true() -> bool:
	var v: Variant = GameSession.flag(flag, false)
	if equals != "":
		return str(v) == equals
	if v is bool:
		return v
	return v != null and str(v) not in ["", "0"]

func apply() -> void:
	var on := is_true()
	for p in shown_when_true:
		_set_node(get_node_or_null(p), on)
	for p in hidden_when_true:
		_set_node(get_node_or_null(p), not on)

## Ocultar también saca la colisión.
func _set_node(n: Node, on: bool) -> void:
	if n == null:
		return
	n.set(&"visible", on)
	n.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
