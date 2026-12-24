class_name FlameFx
extends Node3D
## Real flame for braziers, torches and campfires: tongue meshes, soft halo and rising embers.
## `size` 1 = brazier. Flicker of the light itself belongs to DynamicLight.

@export var size := 1.0
@export var ascuas := true
@export var halo := true


func _ready() -> void:
	var el := &"fuego"
	for t: Array in [[0.0, 0.0, 0.2, 0.75, 2.6], [0.11, 0.04, 0.13, 0.5, 2.0], [-0.1, 0.07, 0.12, 0.45, 2.0],
			[0.02, -0.11, 0.13, 0.55, 2.2]]:
		var f := VfxElements.flame(self, el, Vector3(t[0], 0.0, t[1]) * size, Vector3.UP, t[2] * size, t[3] * size, t[4])
		f.visibility_range_end = 80.0
	if halo:
		var h := VfxElements.flare(self, el, 0.65 * size, 0.45, 0.0, Vector3(0, 0.28 * size, 0))
		h.set_instance_shader_parameter(&"fade", 0.35)
		h.visibility_range_end = 120.0
	if ascuas:
		add_child(_embers())


func _embers() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 12
	p.lifetime = 1.8
	p.preprocess = 1.8
	p.position.y = 0.3 * size
	p.visibility_range_end = 40.0
	p.visibility_aabb = AABB(Vector3(-2, -1, -2), Vector3(4, 5, 4))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.16 * size
	pm.direction = Vector3.UP
	pm.spread = 22.0
	pm.initial_velocity_min = 0.4
	pm.initial_velocity_max = 1.1
	pm.gravity = Vector3(0.05, 0.25, 0.0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_scale = 2.0
	pm.turbulence_noise_strength = 0.8
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.15
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	var ct := CurveTexture.new()
	ct.curve = curve
	pm.scale_curve = ct
	p.process_material = pm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(3.5, 1.4, 0.35)
	var q := QuadMesh.new()
	q.size = Vector2(0.025, 0.025) * maxf(size, 0.6)
	q.material = m
	p.draw_pass_1 = q
	return p
