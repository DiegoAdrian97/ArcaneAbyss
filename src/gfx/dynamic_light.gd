class_name DynamicLight
extends OmniLight3D
## Flickering torch/brazier/crystal light. Fades with distance; only the nearest N cast shadows.

@export var parpadeo := 0.18 ## 0 = steady
@export var velocidad := 1.0
@export var puede_sombra := true

static var _next_sort := 0

var _base_energy := 0.0
var _base_pos := Vector3.ZERO
var _phase := 0.0


func _ready() -> void:
	add_to_group(&"antorchas")
	_base_energy = light_energy
	_base_pos = position
	_phase = randf() * 100.0
	shadow_enabled = false
	shadow_blur = 1.5
	distance_fade_enabled = true
	distance_fade_begin = 35.0
	distance_fade_length = 10.0
	distance_fade_shadow = 22.0


func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001 * velocidad + _phase
	var n := sin(t * 9.1) * 0.5 + sin(t * 23.7) * 0.3 + sin(t * 4.3) * 0.2
	light_energy = _base_energy * (1.0 + n * parpadeo)
	position = _base_pos + Vector3(sin(t * 7.3), sin(t * 11.9), cos(t * 8.7)) * 0.02 * parpadeo
	if Time.get_ticks_msec() >= _next_sort:
		_next_sort = Time.get_ticks_msec() + 300
		_assign_shadows()


func _assign_shadows() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var limit := 4
	var quality := get_node_or_null(^"/root/GfxQuality")
	if quality != null:
		limit = int(quality.call(&"get_value", "luces_sombra"))
	var eye := cam.global_position
	var lights: Array = get_tree().get_nodes_in_group(&"antorchas").filter(
		func(n: Node) -> bool: return n is DynamicLight and (n as DynamicLight).puede_sombra and (n as DynamicLight).is_visible_in_tree())
	lights.sort_custom(func(a: DynamicLight, b: DynamicLight) -> bool:
		return a.global_position.distance_squared_to(eye) < b.global_position.distance_squared_to(eye))
	for i in lights.size():
		(lights[i] as DynamicLight).shadow_enabled = i < limit
