extends UiScreen
## Loading screen: region art (the Fracture), a tip and progress from SceneRouter.

const TIPS := [
	"Si te quedás sin maná, el bastón igual lanza una chispa débil. Nunca estás indefenso.",
	"Frío sobre frío termina en hielo. Un enemigo congelado no puede atacarte.",
	"Los ataques fuertes avisan con un brillo y un sonido. Ahí es cuando conviene esquivar.",
	"Bloquear justo antes del golpe es una parada: aturde y no te cuesta nada.",
	"Los recursos de una expedición no son tuyos hasta que los asegurás en un santuario.",
	"El banco de hechizos deja probar combinaciones sin gastar nada.",
	"La electricidad hace que el objetivo reciba más daño de todo lo demás.",
	"Ningún enemigo es inmune a un elemento. Algunos solo se lo toman con calma.",
]

var tip := -1
var _bar: UiBar

func _init() -> void:
	closable = false

func _ready() -> void:
	if tip < 0:
		tip = randi() % TIPS.size()
	super()
	SceneRouter.progress.connect(_on_progress)

func _exit_tree() -> void:
	super()
	SceneRouter.progress.disconnect(_on_progress)

func _on_progress(r: float) -> void:
	if is_instance_valid(_bar):
		_bar.set_value(r, 1.0)

func _backdrop() -> void:
	var bg := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = preload("res://assets/ui/fondo.gdshader")
	m.set_shader_parameter(&"fracture_x", 0.5)
	m.set_shader_parameter(&"intensity", 0.8)
	bg.material = m
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)

func _fill() -> void:
	body.add_child(UiKit.spacer())
	var region: StringName = data.get("region", GameSession.world.region)
	body.add_child(UiKit.label(UiKit.REGION_NAMES.get(region, String(region).capitalize()), UiKit.H1, UiKit.BONE, UiKit.display()))
	body.add_child(UiKit.wrap_label(TIPS[tip % TIPS.size()], UiKit.H3, UiKit.BONE, 0.0, UiKit.italic()))
	_bar = UiBar.new(UiKit.FRACTURE, Vector2(100, 14), 1.0)
	_bar.set_value(float(data.get("progress", 0.0)), 1.0)
	_bar.lag = _bar.value
	body.add_child(_bar)
