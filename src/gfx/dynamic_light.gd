class_name DynamicLight
extends OmniLight3D
## Flickering torch/brazier/crystal light. Fades with distance; only the nearest N cast shadows.

@export var parpadeo := 0.18 ## 0 = steady
@export var velocidad := 1.0
@export var puede_sombra := true

static var _next_sort := 0
var _near := true
var _score := INF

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
	if Time.get_ticks_msec() >= _next_sort:
		_next_sort = Time.get_ticks_msec() + 250
		_assign_shadows()
	if not _near or parpadeo == 0.0:
		return
	var t := Time.get_ticks_msec() * 0.001 * velocidad + _phase
	var n := sin(t * 9.1) * 0.5 + sin(t * 23.7) * 0.3 + sin(t * 4.3) * 0.2
	light_energy = _base_energy * (1.0 + n * parpadeo)
	# La intensidad parpadea sin invalidar el mapa de sombras de una luz fija.
	if not shadow_enabled:
		position = _base_pos + Vector3(sin(t * 7.3), sin(t * 11.9), cos(t * 8.7)) * 0.02 * parpadeo


func _assign_shadows() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var limit := 4
	var quality := get_node_or_null(^"/root/GfxQuality")
	if quality != null:
		limit = int(quality.call(&"get_value", "luces_sombra"))
	var eye := cam.global_position
	var chosen: Array[DynamicLight] = []
	for node: Node in get_tree().get_nodes_in_group(&"antorchas"):
		var light := node as DynamicLight
		if not light:
			continue
		var d2 := light.global_position.distance_squared_to(eye)
		light._near = d2 < 52.0*52.0 and light.is_visible_in_tree()
		if not light._near or not light.puede_sombra or d2 > 32.0*32.0 or limit <= 0:
			if light.shadow_enabled:
				light.shadow_enabled = false
			continue
		# Mantener la sombra ante pequeñas oscilaciones entre luces equidistantes.
		light._score = d2 * (0.86 if light.shadow_enabled else 1.0)
		var i := chosen.size()
		while i > 0 and chosen[i-1]._score > light._score:
			i -= 1
		if i >= limit:
			if light.shadow_enabled:
				light.shadow_enabled = false
			continue
		chosen.insert(i,light)
		if chosen.size() > limit:
			var removed: DynamicLight = chosen.pop_back()
			if removed.shadow_enabled:
				removed.shadow_enabled = false
	for light in chosen:
		if not light.shadow_enabled:
			light.position = light._base_pos
			light.shadow_enabled = true
