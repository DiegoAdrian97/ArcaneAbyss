class_name ReflejoPlano
extends Node
## Reflejo plano del agua y el hielo: una cámara espejada bajo la superficie dibuja la orilla, los árboles y los edificios
## que la pantalla no ve (lo que a los reflejos en pantalla les falta). Hay un solo plano vivo, el del agua más cercana.

const GROUP := &"agua_plana"
const SIN_REFLEJO := 1 << 19 ## capa de lo que el espejo no dibuja: el agua misma, el pasto y el sol con sombras. Las cámaras solo miran las capas 0 a 19
const SOLO_REFLEJO := 1 << 20 ## el sol sin sombras del espejo
const WATERS: Array[StringName] = [&"agua", &"agua_rio", &"agua_pantano", &"agua_hielo", &"agua_biomas"]
const REACH := 90.0
const FAR := 220.0

var luces: Array[DirectionalLight3D] = [] ## sol y luna de Atmosphere
var fuente: Environment ## el ambiente del mundo
var _view: SubViewport
var _cam: Camera3D
var _env := Environment.new()
var _twins: Array[DirectionalLight3D] = []
var _points: Dictionary = {} ## agua -> vértices en el mundo (ríos en pendiente)
var _clock := 0.0
var _frame := 0
var _plane := INF
var _shown := 0.0


## La marca al vestir los materiales (MaterialLibrary.apply).
static func mark(mi: MeshInstance3D) -> void:
	mi.layers = SIN_REFLEJO
	mi.add_to_group(GROUP)


## Cámara reflejada en el plano y = `height`. El eje Y va dado vuelta para que siga siendo una rotación: la imagen sale
## cabeza abajo y el agua la lee en (u, 1 - v).
static func mirrored(xf: Transform3D, height: float) -> Transform3D:
	var flip := func(v: Vector3) -> Vector3: return Vector3(v.x, -v.y, v.z)
	return Transform3D(Basis(flip.call(xf.basis.x), -flip.call(xf.basis.y), flip.call(xf.basis.z)),
		Vector3(xf.origin.x, 2.0 * height - xf.origin.y, xf.origin.z))


func _ready() -> void:
	process_priority = 1000 # después de que la cámara se movió
	_view = SubViewport.new()
	_view.name = "Espejo"
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.use_hdr_2d = true
	_view.positional_shadow_atlas_size = 0
	_view.mesh_lod_threshold = 6.0
	_view.msaa_3d = Viewport.MSAA_DISABLED
	_view.gui_disable_input = true
	_cam = Camera3D.new()
	_cam.environment = _env
	_cam.cull_mask = 0xFFFFF & ~SIN_REFLEJO | SOLO_REFLEJO
	_view.add_child(_cam)
	add_child(_view)
	RenderingServer.viewport_set_measure_render_time(_view.get_viewport_rid(), true)
	for l in luces:
		l.layers = SIN_REFLEJO
		var twin := DirectionalLight3D.new()
		twin.layers = SOLO_REFLEJO
		twin.sky_mode = l.sky_mode
		add_child(twin)
		_twins.append(twin)
	for id in WATERS:
		(MaterialLibrary.get_material(id) as ShaderMaterial).set_shader_parameter(&"reflejo_tex", _view.get_texture())


func _exit_tree() -> void:
	_tell(0.0)
	GfxQuality.espejo = RID()


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	cam.cull_mask &= ~SOLO_REFLEJO
	var size := float(GfxQuality.get_value("reflejo"))
	_clock -= delta
	if _clock <= 0.0:
		_clock = 0.2
		_plane = height_near(cam) if size > 0.0 else INF
	var on := _plane != INF and cam.global_position.y > _plane + 0.05
	_shown = move_toward(_shown, 1.0 if on else 0.0, delta * 3.0)
	_tell(_shown)
	_frame += 1
	GfxQuality.espejo = _view.get_viewport_rid() if on else RID()
	if not on or _frame % int(GfxQuality.get_value("reflejo_cada")) != 0:
		return
	var full := get_viewport().get_visible_rect().size
	var want := Vector2i(full * size).max(Vector2i(64, 36))
	if _view.size != want:
		_view.size = want
	_cam.fov = cam.fov
	_cam.keep_aspect = cam.keep_aspect
	_cam.global_transform = mirrored(cam.get_camera_transform(), _plane)
	# Lo que está entre el espejo y la superficie está bajo el agua: no se dibuja.
	_cam.near = clampf((cam.global_position.y - _plane) * 0.5, 0.05, 40.0)
	_cam.far = FAR
	_copy_mood()
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE


## Altura del agua que se está por ver; INF si no hay ninguna cerca y en cuadro.
func height_near(cam: Camera3D) -> float:
	var planes := cam.get_frustum()
	var ahead := -cam.global_basis.z
	var look := cam.global_position + Vector3(ahead.x, 0, ahead.z).normalized() * 10.0
	var best := REACH
	var out := INF
	for n: Node in get_tree().get_nodes_in_group(GROUP):
		var water := n as MeshInstance3D
		if water == null or water.mesh == null or not water.is_visible_in_tree():
			continue
		var box := water.global_transform * water.get_aabb()
		if cam.global_position.distance_to(cam.global_position.clamp(box.position, box.end)) > best or not seen(planes, box):
			continue
		if box.size.y < 0.4:
			best = cam.global_position.distance_to(cam.global_position.clamp(box.position, box.end))
			out = box.end.y
			continue
		var near := best * best
		for p in _slope(water):
			var d := p.distance_squared_to(look)
			if d < near:
				near = d
				out = p.y
		best = sqrt(near)
	return out


static func seen(planes: Array[Plane], box: AABB) -> bool:
	for p in planes:
		if p.is_point_over(box.get_support(-p.normal)):
			return false
	return true


## Uno de cada tres vértices del río, una sola vez.
func _slope(water: MeshInstance3D) -> PackedVector3Array:
	if not _points.has(water):
		water.tree_exited.connect(func() -> void: _points.erase(water), CONNECT_ONE_SHOT)
		var out := PackedVector3Array()
		var v: PackedVector3Array = water.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i in range(0, v.size(), 3):
			out.append(water.global_transform * v[i])
		_points[water] = out
	return _points[water]


## Mismo cielo, niebla y luz; sin nada que cueste por píxel y sin mapear tonos (eso pasa una sola vez, en la pantalla).
func _copy_mood() -> void:
	for key: StringName in [&"background_mode", &"background_color", &"sky", &"ambient_light_source", &"ambient_light_color", &"ambient_light_energy",
			&"reflected_light_source", &"fog_enabled", &"fog_mode", &"fog_light_color", &"fog_light_energy", &"fog_density", &"fog_depth_begin",
			&"fog_depth_end", &"fog_depth_curve", &"fog_sky_affect", &"fog_aerial_perspective", &"fog_height", &"fog_height_density", &"fog_sun_scatter"]:
		if _env.get(key) != fuente.get(key):
			_env.set(key, fuente.get(key))
	for i in luces.size():
		var l := luces[i]
		var t := _twins[i]
		t.visible = l.visible
		t.global_basis = l.global_basis
		t.light_color = l.light_color
		t.light_energy = l.light_energy


func _tell(force: float) -> void:
	for id in WATERS:
		var m := MaterialLibrary.get_material(id) as ShaderMaterial
		m.set_shader_parameter(&"reflejo_fuerza", force)
		if _plane != INF:
			m.set_shader_parameter(&"reflejo_y", _plane)
