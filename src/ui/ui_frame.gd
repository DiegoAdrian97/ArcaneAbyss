class_name UiFrame
extends PanelContainer
## Panel whose brass outline writes itself when it appears (assets/ui/marco.gdshader).

const SHADER := preload("res://assets/ui/marco.gdshader")

## 0 = no magenta fracture at the unclosed corner.
var crack := 0.0

func _init(pad := 28.0, crack_amount := 0.0, animate := true) -> void:
	crack = crack_amount
	var box := StyleBoxEmpty.new()
	box.set_content_margin_all(pad)
	add_theme_stylebox_override(&"panel", box)
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter(&"crack", crack)
	m.set_shader_parameter(&"progress", 0.0 if animate else 1.0)
	material = m

func _ready() -> void:
	var m := material as ShaderMaterial
	if m.get_shader_parameter(&"progress") < 1.0:
		var t := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale()
		t.tween_method(func(v: float) -> void: m.set_shader_parameter(&"progress", v), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	resized.connect(queue_redraw)

func _draw() -> void:
	(material as ShaderMaterial).set_shader_parameter(&"size", size)
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
