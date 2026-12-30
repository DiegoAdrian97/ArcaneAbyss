class_name AmbienteFx
extends Node3D
## Rayos de sol entre las copas y por las ventanas, polvo suspendido bajo techo, anillos al pisar charcos
## y el humo que sigue al viento. Todo con mallas y materiales compartidos y con tope.

const SHAFTS := 7
const RINGS := 6
const HUMO := &"humo"

var atmosfera: Atmosphere
var _shafts: MultiMeshInstance3D
var _shaft_mat: ShaderMaterial
var _dust: GPUParticles3D
const RIPPLE_LIFE := 0.6
var _rings: MultiMeshInstance3D
var _centres := PackedVector3Array()
var _ages := PackedFloat32Array()
var _walker: Player
var _wait := 0.0


## Fuerza de los rayos: sol bajo pega más; de noche, nublado o sin sol no hay.
static func shaft_strength(sun_elevation: float, overcast: float, night_or_indoor: bool) -> float:
	if night_or_indoor or sun_elevation <= 0.06:
		return 0.0
	return smoothstep(0.06, 0.2, sun_elevation) * (1.0 - smoothstep(0.55, 0.95, sun_elevation) * 0.7) * clampf(1.0 - overcast, 0.0, 1.0)


func _ready() -> void:
	_shaft_mat = MaterialLibrary.shader_material("haz")
	var quad := QuadMesh.new()
	quad.size = Vector2(1.3, 9.0)
	quad.material = _shaft_mat
	_shafts = _batch(quad, SHAFTS, false)
	_shafts.extra_cull_margin = 5.0 # el shader orienta los haces hacia la cámara
	_dust = _make_dust()
	add_child(_dust)
	var torus := TorusMesh.new()
	torus.inner_radius = 0.9
	torus.outer_radius = 1.0
	torus.rings = 24
	torus.ring_segments = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.75, 0.82, 0.9, 0.45)
	m.vertex_color_use_as_albedo = true
	torus.material = m
	_rings = _batch(torus, RINGS, true)

func _batch(mesh: Mesh, count: int, colors: bool) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colors
	mm.mesh = mesh
	mm.instance_count = count
	mm.visible_instance_count = 0
	var draw := MultiMeshInstance3D.new()
	draw.multimesh = mm
	draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	draw.top_level = true
	add_child(draw)
	return draw


func _make_dust() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 110
	p.lifetime = 8.0
	p.preprocess = 8.0
	p.emitting = false
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-8, -5, -8), Vector3(16, 10, 16))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(3.5, 1.6, 3.5)
	pm.gravity = Vector3(0, -0.008, 0)
	pm.initial_velocity_min = 0.02
	pm.initial_velocity_max = 0.08
	pm.spread = 180.0
	p.process_material = pm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(1.0, 0.85, 0.6, 0.55)
	m.albedo_texture = SombraContacto.texture().duplicate()
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	(m.albedo_texture as GradientTexture2D).gradient = g
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.016
	q.material = m
	p.draw_pass_1 = q
	return p


func _process(delta: float) -> void:
	if not _ages.is_empty():
		_update_rings(delta)
	var cam := get_viewport().get_camera_3d()
	if cam == null or atmosfera == null:
		return
	_follow_player()
	var indoors := atmosfera.region.interior or atmosfera.roof() > 0.5
	_dust.emitting = indoors
	if indoors:
		_dust.global_position = cam.global_position - cam.global_basis.z * 2.0
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.7
	_wind_smoke()
	_place_shafts(cam.global_position)


func _place_shafts(here: Vector3) -> void:
	var sun := atmosfera.sun
	var up := sun.global_basis.z ## hacia el sol
	var strength := shaft_strength(up.y, atmosfera.overcast(), atmosfera.region.interior or not sun.visible)
	var spots: Array[Vector3] = []
	if strength > 0.0:
		_shaft_mat.set_shader_parameter(&"color", sun.light_color * (0.34 * strength))
		if atmosfera.roof() > 0.5:
			# Por las ventanas: desde la pared que mira al sol, hacia adentro.
			var flat := Vector3(up.x, 0, up.z).normalized()
			var space := get_world_3d().direct_space_state
			for side: float in [-1.2, 0.0, 1.2]:
				var from := here + flat.cross(Vector3.UP) * side
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + flat * 7.0, 1))
				if not hit.is_empty():
					spots.append((hit.position as Vector3) - flat * 0.25 + Vector3.UP * 0.35 - up * 1.6)
		elif not atmosfera.env.volumetric_fog_enabled: # con luz volumétrica los haces entre los árboles son de verdad
			var trees := Vegetation.trees_near(get_tree(), here, 1)
			trees.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(here) < b.distance_squared_to(here))
			for t in trees:
				if spots.size() >= SHAFTS:
					break
				if t.distance_to(here) > 5.0:
					spots.append(t + Vector3(sin(t.x) * 2.2, 3.2, cos(t.z) * 2.2))
	var mm := _shafts.multimesh
	mm.visible_instance_count = spots.size()
	if spots.is_empty():
		return
	var side := up.cross(Vector3.FORWARD).normalized()
	var basis := Basis(side, up, side.cross(up))
	if atmosfera.roof() > 0.5:
		basis = basis.scaled_local(Vector3(0.55, 0.45, 1.0))
	_shafts.global_position = here
	for i in spots.size():
		mm.set_instance_transform(i, Transform3D(basis, spots[i] - here))


func _follow_player() -> void:
	var p := GameSession.player as Player
	if p == _walker or not is_instance_valid(p):
		return
	_walker = p
	p.footstep.connect(_step)


func _step(surface: StringName) -> void:
	if surface == &"agua" or (atmosfera.wetness() > 0.5 and atmosfera.roof() < 0.5 and not atmosfera.region.interior):
		splash(_walker.global_position + Vector3.UP * 0.04)


func splash(at: Vector3) -> void:
	if _ages.size() == RINGS:
		_ages.remove_at(0)
		_centres.remove_at(0)
	_ages.append(0.0)
	_centres.append(at)
	_update_rings(0.0)


## Se compactan en orden de aparición. No quedan tweens viejos ocultando anillos reutilizados.
func _update_rings(delta: float) -> void:
	var mm := _rings.multimesh
	while not _ages.is_empty() and _ages[0] + delta >= RIPPLE_LIFE:
		_ages.remove_at(0)
		_centres.remove_at(0)
	mm.visible_instance_count = _ages.size()
	if _ages.is_empty():
		return
	_rings.global_position = _centres[0]
	for i in _ages.size():
		_ages[i] += delta
		var t := _ages[i] / RIPPLE_LIFE
		var r := lerpf(0.12, 0.7, t)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(r, 0.05, r)), _centres[i] - _centres[0]))
		mm.set_instance_color(i, Color(1, 1, 1, 1.0 - t))


static func smoke_gravity(wind: Vector2) -> Vector3:
	return Vector3(wind.x * 0.8, 0.05, wind.y * 0.8)


func _wind_smoke() -> void:
	var g := smoke_gravity(atmosfera.wind_vector())
	for n: Node in get_tree().get_nodes_in_group(HUMO):
		var pm := (n as GPUParticles3D).process_material as ParticleProcessMaterial
		pm.gravity = g
