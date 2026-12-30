class_name UiFigure
extends Control
## El personaje vestido dentro de una pantalla: mundo y luz propios, fondo transparente, gira al arrastrar.

static var yaw := 0.3 ## sobrevive a que la pantalla se rearme al equipar

## Brazos derecho e izquierdo de cada clase (hombro→codo, codo→mano), en espacio del modelo: x afuera, y arriba, -z adelante.
const REST: Array = [[Vector3(0.24, -0.97, 0.0), Vector3(0.12, -0.98, -0.14)], [Vector3(0.24, -0.97, 0.0), Vector3(0.12, -0.98, -0.14)]]
const STANCES := {
	"Guerrero": [[Vector3(0.34, -0.94, 0.04), Vector3(0.18, -0.74, -0.65)], [Vector3(0.4, -0.88, -0.2), Vector3(-0.25, -0.35, -0.9)]],
	"Asesino": [[Vector3(0.45, -0.89, 0.08), Vector3(0.34, -0.74, -0.58)], [Vector3(0.45, -0.89, 0.08), Vector3(0.34, -0.74, -0.58)]],
	"Ninja": [[Vector3(0.3, -0.95, 0.1), Vector3(0.25, -0.8, -0.55)], [Vector3(0.22, -0.9, -0.36), Vector3(-0.78, 0.36, -0.5)]],
	"Arcano": [[Vector3(0.36, -0.93, -0.06), Vector3(0.16, -0.3, -0.94)], [Vector3(0.48, -0.85, -0.2), Vector3(0.12, 0.05, -0.99)]],
	"Mentalista": [[Vector3(0.42, -0.9, 0.0), Vector3(0.3, -0.7, -0.65)], [Vector3(0.78, -0.55, -0.3), Vector3(-0.66, 0.72, -0.2)]],
	"Druida": [[Vector3(0.42, -0.9, 0.0), Vector3(0.26, -0.36, -0.9)], [Vector3(0.4, -0.92, 0.0), Vector3(0.45, -0.75, -0.48)]],
}
## La pose de la clase elegida, más abierta que la de reposo.
const HEROIC := {
	"Guerrero": [[Vector3(0.62, -0.72, -0.3), Vector3(0.05, 0.86, -0.5)], [Vector3(0.45, -0.75, -0.45), Vector3(-0.55, 0.15, -0.82)]],
	"Asesino": [[Vector3(0.7, -0.7, 0.1), Vector3(0.2, -0.3, -0.93)], [Vector3(0.4, -0.7, -0.55), Vector3(-0.8, 0.4, -0.45)]],
	"Ninja": [[Vector3(0.55, -0.35, 0.72), Vector3(-0.1, 0.92, 0.3)], [Vector3(0.2, -0.75, -0.62), Vector3(-0.72, 0.62, -0.3)]],
	"Arcano": [[Vector3(0.75, -0.45, -0.45), Vector3(0.1, 0.8, -0.58)], [Vector3(0.7, -0.55, -0.45), Vector3(0.0, 0.3, -0.95)]],
	"Mentalista": [[Vector3(0.9, -0.3, -0.3), Vector3(0.3, 0.4, -0.86)], [Vector3(0.72, -0.4, -0.55), Vector3(-0.7, 0.68, -0.15)]],
	"Druida": [[Vector3(0.68, -0.6, -0.4), Vector3(0.0, 0.96, -0.25)], [Vector3(0.82, -0.55, -0.1), Vector3(0.5, 0.2, -0.84)]],
}
var role := ""
var heroic := false
## Para la vista previa de una técnica: 0 a 1, carga y golpe (o conjuro).
var wind := 0.0
var strike := 0.0
var magic := false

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
	set_process(false)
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
	# Busto con aire: llega hasta la cintura y se disuelve, no se corta.
	_cam.size = 0.92
	_cam.position.y = 1.44
	body.hold_still()
	var fade := ShaderMaterial.new()
	fade.shader = preload("res://assets/shaders/ui/fundido.gdshader")
	_shot.material = fade
	# Luz de estudio: una clave suave adelante y un recorte detrás.
	for l: Array in [[Vector3(-0.8, 2.1, 1.4), 1.6, "ffd9ae"], [Vector3(1.0, 1.9, -0.9), 2.4, "9fb6ff"]]:
		var lamp := OmniLight3D.new()
		lamp.position = l[0]
		lamp.light_energy = l[1]
		lamp.light_color = Color(str(l[2]))
		lamp.omni_range = 4.0
		_view.add_child(lamp)

## Postura de reposo de la clase, con respiración. Sin clase deja el clip.
func set_stance(role_name: String) -> void:
	role = role_name
	body.manual_animation()
	set_process(true)
	_process(0.0)

func _process(delta: float) -> void:
	if role == "":
		return
	body.advance(delta)
	pose(body, role, heroic, wind, strike, magic)

## Lleva los brazos de `who` a la postura de la clase. Se llama después de cada `advance`.
static func pose(who: PlayerBody, role_name: String, hero := false, wind_up := 0.0, hit := 0.0, spell := false) -> void:
	var arms: Array = (HEROIC if hero else STANCES).get(role_name, REST)
	var turn := who.global_basis.orthonormalized() if who.is_inside_tree() else Basis.IDENTITY
	var skeleton := who._skeleton
	var into := skeleton.global_basis.orthonormalized().inverse() * turn if who.is_inside_tree() else Basis.IDENTITY
	for side in 2:
		var out := 1.0 if side == 0 else -1.0
		var suffix: String = ["r", "l"][side]
		var upper: Vector3 = arms[side][0]
		var lower: Vector3 = arms[side][1]
		if side == 0 or spell:
			upper = upper.lerp(Vector3(0.45, 0.5, 0.75) if not spell else Vector3(0.5, -0.75, 0.2), wind_up)
			lower = lower.lerp(Vector3(0.0, 1.0, 0.1) if not spell else Vector3(-0.3, 0.3, -0.9), wind_up)
			upper = upper.lerp(Vector3(0.15, -0.3, -0.95) if not spell else Vector3(0.3, -0.15, -0.95), hit)
			lower = lower.lerp(Vector3(-0.35, -0.2, -0.92) if not spell else Vector3(0.0, 0.05, -1.0), hit)
		var rest := Vector3(out, 0, 0) # el esqueleto reposa en T
		for pair: Array in [["upperarm.", upper], ["lowerarm.", lower]]:
			var dir: Vector3 = (into * Vector3(pair[1].x * out, pair[1].y, pair[1].z)).normalized()
			var pole := Vector3(0.45 * out, -0.4, 0.8).slide(dir).normalized()
			who._aim(who._bone(pair[0] + suffix), PlayerBody._swing(rest, dir, pole), 1.0)

## Otro cuerpo en la misma escena: para las seis figuras de la elección de clase con un solo SubViewport.
func add_body() -> PlayerBody:
	var extra := PlayerBody.new()
	_view.add_child(extra)
	extra.show_weapons(true)
	extra.rotation.y = PI
	return extra

## Cámara con perspectiva y luces de teatro: el resto en penumbra, `lamps` sigue a la figura elegida.
func stage(distance: float, height: float, fov: float) -> Array[Light3D]:
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cam.fov = fov
	_cam.position = Vector3(0, height, distance)
	for node: Node in _view.get_children():
		if node is DirectionalLight3D:
			(node as DirectionalLight3D).light_energy *= 0.22
		elif node is WorldEnvironment:
			(node as WorldEnvironment).environment.ambient_light_energy = 0.3
	var lamps: Array[Light3D] = []
	for l: Array in [[Vector3(-0.7, 2.3, 1.5), 3.2], [Vector3(0.8, 2.0, -0.7), 5.0], [Vector3(0.0, 0.15, 0.8), 1.4]]:
		var lamp := OmniLight3D.new()
		lamp.position = l[0]
		lamp.light_energy = l[1]
		lamp.omni_range = 2.2
		lamp.set_meta(&"offset", l[0])
		_view.add_child(lamp)
		lamps.append(lamp)
	return lamps

## Espacio para seis cuerpos y armas, también en ventanas estrechas.
func fit_lineup(distance: float, forward: float, fov: float, columns: int) -> float:
	var aspect := maxf(0.1, size.x / maxf(1.0, size.y))
	var tangent := tan(deg_to_rad(fov * 0.5))
	var half_height := maxf(1.3, float(columns) * 0.85 / aspect)
	var fitted := maxf(distance, forward + half_height / tangent)
	_cam.position.z = fitted
	return fitted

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
