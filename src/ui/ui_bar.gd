class_name UiBar
extends Control
## Resource bar (assets/ui/barra.gdshader) with damage lag. set_value(current, maximum).

const SHADER := preload("res://assets/ui/barra.gdshader")

var value := 1.0
var lag := 1.0
var flash := 0.0
var _hold := 0.0

func _init(color: Color, min_size := Vector2(320, 20), ticks := 4.0) -> void:
	custom_minimum_size = min_size
	mouse_filter = MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter(&"color", color)
	m.set_shader_parameter(&"ticks", ticks)
	material = m
	resized.connect(queue_redraw)

func set_value(current: float, maximum: float) -> void:
	var v := clampf(current / maximum, 0.0, 1.0) if maximum > 0.0 else 0.0
	if v < value - 0.001:
		_hold = 0.45
	else:
		lag = maxf(v, lag) if v > lag else lag
	value = v
	_push()

func _process(delta: float) -> void:
	_hold -= delta
	flash = maxf(0.0, flash - delta * 3.0)
	if _hold <= 0.0 and lag > value:
		lag = move_toward(lag, value, delta * 0.7)
	lag = maxf(lag, value)
	_push()

func _push() -> void:
	var m := material as ShaderMaterial
	m.set_shader_parameter(&"value", value)
	m.set_shader_parameter(&"lag", lag)
	m.set_shader_parameter(&"flash", flash)

func _draw() -> void:
	(material as ShaderMaterial).set_shader_parameter(&"size", size)
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
