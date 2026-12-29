extends TrapZone
## Gas del marjal: el daño y el aviso de TrapZone, dibujado como vahos verdes en vez de una caja.

static var _process_mat: ParticleProcessMaterial
static var _puff: QuadMesh


func _build_box() -> void:
	var p := GPUParticles3D.new()
	p.amount = clampi(int(size.x * size.z * 0.35), 8, 40)
	p.lifetime = 4.0
	p.preprocess = 4.0
	p.visibility_aabb = AABB(Vector3(-size.x, -1, -size.z), Vector3(size.x * 2, 5, size.z * 2))
	p.visibility_range_end = 70.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _puff == null:
		_puff = QuadMesh.new()
		_puff.size = Vector2.ONE * 1.8
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.particles_anim_h_frames = 1
		m.particles_anim_v_frames = 1
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.8))
		g.set_color(1, Color(1, 1, 1, 0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		m.albedo_texture = t
		m.albedo_color = Color(0.55, 0.85, 0.2, 0.35)
		_puff.material = m
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(size.x * 0.45, 0.2, size.z * 0.45)
	pm.direction = Vector3.UP
	pm.spread = 25.0
	pm.initial_velocity_min = 0.1
	pm.initial_velocity_max = 0.4
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.6
	pm.scale_max = 1.4
	p.process_material = pm
	p.draw_pass_1 = _puff
	p.position.y = 0.5
	add_child(p)
