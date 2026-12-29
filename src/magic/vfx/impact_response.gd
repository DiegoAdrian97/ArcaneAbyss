extends Node
## Las posiciones son mundiales. Una onda y cuatro zonas de pasto en recuperación
## comparten el material de todas las celdas sin modificar el terreno ni sus colisiones.
const SLOTS := [&"g_quema_0", &"g_quema_1", &"g_quema_2", &"g_quema_3"]
const RECOVERY := 8.0
const MAX_CUTS := 6
var centers: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var radii := Vector4.ZERO
var ages := Vector4.ZERO
var origin := Vector3.ZERO
var front := 0.0
var reach := 0.0
var cuts: Array[MeshInstance3D] = []
var star: ArrayMesh

func _ready() -> void:
	add_to_group(&"impact_response")
	EventBus.actor_damaged.connect(_critical)
	set_process(false)

func _exit_tree() -> void:
	reset_field()

func reset_field() -> void:
	if reach > 0.0:
		RenderingServer.global_shader_parameter_set(&"g_onda_impacto", Vector4.ZERO)
	if ages != Vector4.ZERO:
		RenderingServer.global_shader_parameter_set(&"g_quema_edades", Vector4.ZERO)
	ages = Vector4.ZERO
	radii = Vector4.ZERO
	front = 0.0
	reach = 0.0
	set_process(false)

func _process(delta: float) -> void:
	if reach > 0.0:
		front += delta * 12.0
		if front >= reach:
			reach = 0.0
		var wave := Vector4(origin.x,origin.y,origin.z,front) if reach > 0 else Vector4.ZERO
		RenderingServer.global_shader_parameter_set(&"g_onda_impacto", wave)
	if ages != Vector4.ZERO:
		var soaked := GameSession.world.weather in [&"lluvia",&"tormenta"]
		for i in SLOTS.size():
			if ages[i] > 0.0:
				ages[i] += delta * (2.5 if soaked else 1.0)
				if ages[i] >= RECOVERY:
					ages[i] = 0.0
		RenderingServer.global_shader_parameter_set(&"g_quema_edades", ages)
	if reach <= 0.0 and ages == Vector4.ZERO:
		set_process(false)

func _near(at: Vector3, distance: float) -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera != null and camera.global_position.distance_squared_to(at)<distance*distance

func _on_land(at: Vector3) -> bool:
	var world := get_parent() as World
	var land := world.level_root as Region
	if not is_instance_valid(land):
		return false
	# En un límite de región el proyectil puede cruzar antes que el jugador.
	if not land.contains(at.x,at.z):
		if not is_instance_valid(world.continent):
			return false
		land = world.continent.regions.get(Continent.at(at))
		if not is_instance_valid(land):
			return false
	return absf(land.height_at(at.x,at.z)-at.y) < 0.25 and land.surface_at(at.x,at.z) != &"agua"

func blast(at: Vector3, radius: float, element: StringName) -> void:
	if radius <= 0 or not _near(at,42.0) or not _on_land(at):
		return
	if radius >= 0.8 and (reach <= front or radius >= (reach-front)*0.5):
		origin = at
		front = 0.0
		reach = clampf(radius*1.55,2.0,9.0)
		set_process(true)
	if element == &"fuego":
		_scorch(at,radius)

func singe(at: Vector3, radius: float) -> void:
	if radius > 0.0 and _near(at,42.0) and _on_land(at):
		_scorch(at,radius)

func _scorch(at: Vector3, radius: float) -> void:
	# Reutilizar una zona al arder el mismo punto; si todas siguen activas, renovar la más vieja.
	var slot := -1
	var same := false
	var oldest := 0
	for i in SLOTS.size():
		if ages[i] == 0.0:
			slot = i
		elif centers[i].distance_squared_to(at) < 0.49:
			slot = i
			same = true
			if radius < radii[i]:
				at = centers[i]
			radius = maxf(radius,radii[i])
			break
		elif ages[i] > ages[oldest]:
			oldest = i
	if slot < 0:
		slot = oldest
	centers[slot] = at
	radii[slot] = clampf(radius,1.1,6.5)
	# No volver a verde entre pulsos de una misma llamarada.
	ages[slot] = minf(ages[slot],0.72) if same else 0.001
	RenderingServer.global_shader_parameter_set(SLOTS[slot], Vector4(at.x,at.y,at.z,radii[slot]))
	RenderingServer.global_shader_parameter_set(&"g_quema_edades",ages)
	set_process(true)

func _show(mesh: ArrayMesh,at: Vector3) -> MeshInstance3D:
	var parent := (get_parent() as World).effects
	if not is_instance_valid(parent):
		return null
	for i in range(cuts.size()-1,-1,-1):
		if not is_instance_valid(cuts[i]):
			cuts.remove_at(i)
	while cuts.size()>=MAX_CUTS:
		var old: MeshInstance3D = cuts.pop_front()
		old.queue_free()
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	m.global_position = at
	cuts.append(m)
	return m

static func _face(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	st.set_color(color)
	st.set_normal((c-a).cross(b-a).normalized())
	for v: Vector3 in [a,b,c]:
		st.add_vertex(v)

func _critical(target: Combatant,hit: HitInfo,result: HitResult) -> void:
	if not result.crit or result.final<=0 or not hit.source or not is_instance_valid(target):
		return
	if hit.tags.has(&"dot") or hit.tags.has(&"reflejo") or not target.body() is Enemy:
		return
	var at := target.aim_point()
	if not _near(at,32.0):
		return
	if not star:
		star = _spark()
	var camera := get_viewport().get_camera_3d()
	var m := _show(star,at+at.direction_to(camera.global_position)*0.38)
	if not m:
		return
	m.global_basis = camera.global_basis
	m.rotate_object_local(Vector3.BACK,0.52 if hit.direction.dot(camera.global_basis.x)>=0 else -0.52)
	m.scale = Vector3.ONE*0.04
	var t := m.create_tween()
	t.tween_property(m,"scale",Vector3.ONE,0.065).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(m,"scale",Vector3(1.34,0.005,1),0.16)
	t.tween_callback(m.queue_free)

static func _spark() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	for i in 8:
		var axis := Vector3.RIGHT.rotated(Vector3.BACK,i*PI/4)
		var width := axis.cross(Vector3.BACK)*0.034
		var tip := axis*(0.82 if i%4==0 else (0.31 if i%2==0 else 0.16))
		_face(st,width,tip,-width,Color("ffd28a"))
	return st.commit()
