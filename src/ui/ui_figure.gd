class_name UiFigure
extends Control
## El personaje vestido dentro de una pantalla: mundo y luz propios, fondo transparente, gira al arrastrar.

static var yaw := 0.3 ## sobrevive a que la pantalla se rearme al equipar

var body := PlayerBody.new()
var _cam := Camera3D.new()
var _view := SubViewport.new()
var _shot := TextureRect.new()

func _init(px: Vector2) -> void:
	custom_minimum_size = px
	size = px
	process_mode = Node.PROCESS_MODE_ALWAYS
	var view := _view
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(view)
	_shot.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shot.texture = view.get_texture()
	add_child(_shot)
	resized.connect(_sharpen)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7a7e94")
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	var world := WorldEnvironment.new()
	world.environment = env
	view.add_child(world)
	# clave cálida, relleno y contra fría, como los iconos
	for l: Array in [[Vector3(-35, -35, 0), 2.0, "ffe0bc"], [Vector3(-10, 50, 0), 0.6, "a8c0ff"], [Vector3(-25, 160, 0), 1.4, "8a9cff"]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = l[0]
		sun.light_energy = l[1]
		sun.light_color = Color(str(l[2]))
		view.add_child(sun)
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.size = 2.12
	_cam.position = Vector3(0, 0.97, 4)
	view.add_child(_cam)
	view.add_child(body)
	body.show_weapons(true)
	_turn()

func _ready() -> void:
	_sharpen()

## Se dibuja a los píxeles que de verdad ocupa: la interfaz se agranda con la pantalla y el personaje quedaba pixelado.
func _sharpen() -> void:
	if not is_inside_tree():
		return
	var k := clampf(get_screen_transform().get_scale().x, 1.0, 3.0)
	_view.size = Vector2i((size * k).round()).clamp(Vector2i(8, 8), Vector2i(2048, 2048))

## Busto: para elegir la cara y el pelo. Quieto: solo parpadea.
func close_up() -> void:
	_cam.size = 0.62
	_cam.position.y = 1.56
	body.hold_still()

func dress(equipment: Dictionary) -> void:
	body.dress(equipment)

func _turn() -> void:
	body.rotation.y = PI + yaw # el modelo mira a -Z y la cámara también

func _gui_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion and motion.button_mask & MOUSE_BUTTON_MASK_LEFT:
		yaw += motion.relative.x * 0.012
		_turn()
		accept_event()
