class_name RayosSol
extends MeshInstance3D
## Rayos de sol (y de luna, tenues) entre árboles, casas y montañas. Un dibujo de pantalla completa que se apaga solo
## cuando el astro no está cerca del cuadro. No depende de la niebla volumétrica: también anda en calidad baja.

const CAPA := 1 << 19 ## las sondas de reflejo no la miran
const MARGEN := 0.45 ## cuánto puede salirse el sol de la pantalla antes de apagarse

var _mat: ShaderMaterial


func _init() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_mat = MaterialLibrary.shader_material("rayos_sol")
	_mat.render_priority = 100
	quad.material = _mat
	mesh = quad
	layers = CAPA
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16384.0
	ignore_occlusion_culling = true
	visible = false


## `dir` apunta hacia el astro. `en_pantalla` va de 0 a 1.
static func fuerza_en(en_pantalla: Vector2, fuerza: float) -> float:
	var afuera := maxf(maxf(-en_pantalla.x, en_pantalla.x - 1.0), maxf(-en_pantalla.y, en_pantalla.y - 1.0))
	return fuerza * (1.0 - smoothstep(0.0, MARGEN, afuera))


## Cuánto se marcan: con el sol bajo más que al mediodía; nublado, de noche cerrada o bajo tierra, nada.
static func fuerza_sol(elevacion: float, nublado: float, techo: float) -> float:
	return smoothstep(-0.04, 0.08, elevacion) * lerpf(0.62, 0.3, smoothstep(0.15, 0.7, elevacion)) \
		* pow(clampf(1.0 - nublado, 0.0, 1.0), 1.5) * lerpf(1.0, 0.45, techo)


func actualizar(cam: Camera3D, dir: Vector3, color: Color, fuerza: float, muestras: int) -> void:
	visible = false
	if cam == null or muestras <= 0 or fuerza < 0.01 or -cam.global_basis.z.dot(dir) < 0.15:
		return
	var at := cam.unproject_position(cam.global_position + dir * 100.0) / cam.get_viewport().get_visible_rect().size
	fuerza = fuerza_en(at, fuerza)
	if fuerza < 0.01:
		return
	visible = true
	global_position = cam.global_position - cam.global_basis.z
	_mat.set_shader_parameter(&"sol", at)
	_mat.set_shader_parameter(&"color", color.srgb_to_linear())
	_mat.set_shader_parameter(&"fuerza", fuerza)
	_mat.set_shader_parameter(&"muestras", muestras)
