class_name VfxParticles
extends RefCounted
## GPU particle presets. Process materials and quads are cached per (preset, element, size bucket).

static var _cache: Dictionary = {}
## Presupuesto de partículas vivas: [emisor, prioridad]. El tope sale del nivel de calidad.
static var _live: Array[Array] = []
const MAX_EMITTERS := 40
const MAX_PARTICLES := 700
## Emisores de un disparo guardados para reusar.
const IDLE := 48

## Preset fields: n life shape add boost size(Vector2) vel(Vector2) spread dir grav damp scale(curve start,mid,end)
## sphere turb spin colors("core"/"mid"/"dark"/"smoke" names) alpha align explosive
const PRESETS := {
	&"embers": {"n": 24, "life": 1.3, "shape": 0, "add": true, "boost": 2.4, "size": Vector2(0.03, 0.07), "vel": Vector2(0.4, 1.8), "spread": 70.0, "grav": 1.2, "turb": 1.0, "cols": ["core", "mid", "dark"]},
	&"sparks": {"n": 28, "life": 0.6, "shape": 1, "add": true, "boost": 2.6, "size": Vector2(0.02, 0.045), "aspect": 7.0, "vel": Vector2(3.0, 9.0), "spread": 180.0, "grav": -12.0, "damp": 3.0, "align": true, "explosive": 0.95, "cols": ["core", "core", "mid"], "floor": true},
	&"streaks": {"n": 20, "life": 0.45, "shape": 1, "add": true, "boost": 1.8, "size": Vector2(0.02, 0.04), "aspect": 9.0, "vel": Vector2(2.0, 6.0), "spread": 14.0, "align": true, "cols": ["core", "mid", "mid"]},
	&"smoke": {"n": 16, "life": 1.8, "shape": 2, "size": Vector2(0.5, 0.9), "vel": Vector2(0.3, 0.9), "spread": 40.0, "grav": 0.5, "damp": 0.4, "spin": 0.6, "grow": [0.35, 0.9, 1.4], "cols": ["smokehot", "smoke", "smoke"], "alpha": 0.8},
	&"puff": {"n": 18, "life": 0.9, "shape": 2, "size": Vector2(0.5, 1.0), "vel": Vector2(1.5, 4.0), "spread": 180.0, "damp": 4.0, "explosive": 0.95, "grow": [0.4, 1.0, 1.35], "cols": ["smokehot", "smoke", "smoke"], "alpha": 0.75},
	&"mist": {"n": 22, "life": 2.2, "shape": 2, "size": Vector2(0.55, 1.1), "vel": Vector2(0.1, 0.5), "spread": 85.0, "damp": 0.2, "spin": 0.2, "flat": 0.12, "grow": [0.5, 1.0, 1.3], "cols": ["core", "mid", "mid"], "alpha": 0.3},
	&"flames": {"n": 22, "life": 0.55, "shape": 2, "size": Vector2(0.14, 0.3), "vel": Vector2(0.2, 1.0), "spread": 25.0, "grav": 3.0, "boost": 2.0, "turb": 0.5, "grow": [1.0, 0.8, 0.1], "cols": ["core", "mid", "dark"]},
	&"dark_smoke": {"n": 20, "life": 1.2, "shape": 2, "size": Vector2(0.18, 0.42), "vel": Vector2(0.2, 0.8), "spread": 180.0, "radial": -2.4, "swirl": 3.0, "grow": [1.2, 0.9, 0.2], "cols": ["mid", "dark", "black"], "alpha": 0.95},
	&"glints": {"n": 14, "life": 0.8, "shape": 0, "add": true, "boost": 2.8, "size": Vector2(0.025, 0.07), "vel": Vector2(0.0, 0.3), "spread": 180.0, "grow": [0.0, 1.0, 0.0], "cols": ["core", "core", "mid"]},
	&"ice_bits": {"n": 20, "life": 0.9, "shape": 3, "boost": 1.4, "size": Vector2(0.05, 0.13), "vel": Vector2(2.0, 6.0), "spread": 110.0, "grav": -11.0, "spin": 6.0, "explosive": 0.95, "cols": ["core", "mid", "mid"], "floor": true},
	&"motes": {"n": 18, "life": 1.4, "shape": 0, "add": true, "boost": 2.0, "size": Vector2(0.035, 0.08), "vel": Vector2(0.2, 0.9), "spread": 30.0, "grav": 0.4, "turb": 0.6, "cols": ["core", "mid", "dark"]},
	&"glyphs": {"n": 9, "life": 1.3, "shape": 5, "add": true, "boost": 2.0, "size": Vector2(0.09, 0.17), "vel": Vector2(0.2, 0.7), "spread": 40.0, "grow": [0.0, 1.0, 0.6], "cols": ["core", "mid", "mid"]},
	&"shards": {"n": 14, "life": 1.0, "shape": 3, "add": true, "boost": 1.6, "size": Vector2(0.06, 0.14), "vel": Vector2(0.5, 2.5), "spread": 180.0, "damp": 1.5, "spin": 3.0, "swirl": 2.0, "cols": ["core", "mid", "dark"]},
	&"debris": {"n": 18, "life": 1.3, "shape": 7, "size": Vector2(0.05, 0.16), "vel": Vector2(2.0, 7.0), "spread": 65.0, "grav": -13.0, "spin": 5.0, "explosive": 0.95, "cols": ["stone", "stone", "stone"], "floor": true},
	&"inward": {"n": 30, "life": 0.9, "shape": 1, "add": true, "boost": 1.8, "size": Vector2(0.02, 0.05), "aspect": 6.0, "vel": Vector2(0.0, 0.1), "spread": 180.0, "radial": -7.0, "align": true, "shell": true, "grow": [0.1, 1.0, 0.4], "cols": ["mid", "mid", "core"]},
	&"gotas": {"n": 14, "life": 0.7, "shape": 1, "size": Vector2(0.018, 0.035), "aspect": 2.5, "vel": Vector2(0.0, 0.3), "spread": 180.0, "grav": -7.0, "cols": ["core", "mid", "dark"]},
	&"hojas": {"n": 16, "life": 1.8, "shape": 3, "size": Vector2(0.05, 0.11), "aspect": 1.7, "vel": Vector2(0.6, 2.2), "spread": 80.0, "grav": -1.6, "spin": 4.0, "turb": 1.2, "cols": ["core", "mid", "mid"]},
	&"flores": {"n": 12, "life": 1.6, "shape": 4, "add": true, "boost": 1.5, "size": Vector2(0.04, 0.09), "vel": Vector2(0.4, 1.4), "spread": 70.0, "grav": -0.8, "grow": [0.0, 1.0, 0.8], "cols": ["core", "mid", "mid"]},
	&"esporas": {"n": 26, "life": 2.4, "shape": 0, "add": true, "boost": 1.6, "size": Vector2(0.012, 0.03), "vel": Vector2(0.1, 0.5), "spread": 180.0, "grav": 0.25, "turb": 1.4, "cols": ["core", "mid", "mid"]},
	&"orbit_rocks": {"n": 16, "life": 2.0, "shape": 7, "size": Vector2(0.04, 0.12), "vel": Vector2(0.0, 0.2), "spread": 180.0, "orbit": 0.55, "radial": -0.6, "flat": 0.5, "shell": true, "grow": [0.3, 1.0, 0.3], "cols": ["stone", "stone", "stone"]},
}

## Invisible floor at local height `y` so sparks and debris bounce.
static func floor_collider(parent: Node3D, y: float, radius: float) -> void:
	var c := GPUParticlesCollisionBox3D.new()
	c.size = Vector3(radius * 4.0, 0.5, radius * 4.0)
	c.position.y = y - 0.25
	parent.add_child(c)

static func _color(name: String, element: StringName) -> Color:
	var p := VfxLib.pal(element)
	match name:
		"core": return p[0]
		"mid": return p[1]
		"dark": return p[2]
		"gas": return ((p[1] as Color).lerp(p[2], 0.55)).srgb_to_linear()
		"smoke": return Color(0.035, 0.03, 0.033)
		"smokehot": return Color(0.3, 0.09, 0.03) if element == &"fuego" else (p[2] as Color).lerp(Color(0.2, 0.2, 0.22), 0.5)
		"black": return Color(0.004, 0.0, 0.008)
		_: return Color(0.2, 0.18, 0.17)

## Adds an emitter. size multiplies particle size; radius is the emission sphere; count multiplies amount.
static func add(parent: Node3D, preset: StringName, element: StringName, size := 1.0, radius := 0.1,
		count := 1.0, one_shot := false, pos := Vector3.ZERO, opts: Dictionary = {}) -> GPUParticles3D:
	var d: Dictionary = PRESETS[preset].duplicate()
	d.merge(opts, true)
	size = snappedf(size, 0.05)
	radius = snappedf(radius, 0.05)
	var key := "%s|%s|%s|%s|%s" % [preset, element, size, radius, opts]
	if not _cache.has(key):
		_cache[key] = _build(d, element, size, radius)
	var c: Array = _cache[key]
	var g := emitter(one_shot)
	g.process_material = c[0]
	g.draw_pass_1 = c[1]
	g.amount = maxi(1, roundi(float(d.n) * count * VfxLib.particle_factor()))
	g.lifetime = d.life
	g.one_shot = one_shot
	g.explosiveness = d.get("explosive", 0.85 if one_shot else 0.0)
	g.randomness = 0.3
	g.fixed_fps = 30
	g.local_coords = opts.get("local", true)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if d.get("align", false):
		g.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	var reach: float = radius + float(d.vel.y) * float(d.life) * 0.6 + 2.0
	g.visibility_aabb = AABB(Vector3.ONE * -reach, Vector3.ONE * reach * 2.0)
	g.position = pos
	start(parent, g)
	return g

## Emisor limpio: uno reciclado si es de un disparo (los continuos los guarda quien los creó), o nuevo.
static func emitter(one_shot: bool) -> GPUParticles3D:
	if not one_shot:
		return GPUParticles3D.new()
	var holder := SpellVfx.effects_root()
	var g := Pool.take(holder, &"gpu") as GPUParticles3D
	if not g:
		g = GPUParticles3D.new()
		g.set_meta(&"pool_holder", weakref(holder))
		return g
	g.transform = Transform3D.IDENTITY
	g.visible = true
	g.amount_ratio = 1.0
	g.speed_scale = 1.0
	g.randomness = 0.0
	g.transform_align = GPUParticles3D.TRANSFORM_ALIGN_DISABLED
	return g

## Lo cuelga, lo prende desde cero y lo cuenta en el presupuesto.
static func start(parent: Node3D, g: GPUParticles3D) -> void:
	parent.add_child(g)
	g.restart()
	g.emitting = true
	g.reset_physics_interpolation()
	_budget(g, _priority(parent))

## Devuelve a la reserva los emisores de un disparo que cuelgan de un efecto que se va.
static func reclaim(effect: Node) -> void:
	for n: Node in effect.find_children("*", "GPUParticles3D", true, false):
		if not n.has_meta(&"pool_holder"):
			continue
		(n as GPUParticles3D).emitting = false
		for i in range(_live.size() - 1, -1, -1):
			if is_same(_live[i][0], n):
				_live.remove_at(i)
		var holder: Variant = (n.get_meta(&"pool_holder") as WeakRef).get_ref()
		if holder:
			Pool.give(holder, &"gpu", n, IDLE)

## [emisores, partículas] vivos como máximo con ese factor de calidad.
static func caps(factor: float) -> Vector2i:
	return Vector2i(roundi(MAX_EMITTERS * clampf(factor, 0.35, 1.25)), roundi(MAX_PARTICLES * clampf(factor, 0.35, 1.25)))

## 2 lo del jugador, 1 lo que se ve cerca, 0 lo lejano.
static func _priority(parent: Node3D) -> int:
	var node: Node = parent
	while node:
		if node is VfxNode and (node as VfxNode).mine:
			return 2
		node = node.get_parent()
	if not parent.is_inside_tree():
		return 1
	var cam := parent.get_viewport().get_camera_3d()
	return 1 if cam == null or cam.global_position.distance_to(parent.global_position) < 22.0 else 0

## Pasado el tope se apaga el emisor menos importante y más viejo; si el nuevo es el peor, no prende.
static func _budget(g: GPUParticles3D, priority: int) -> void:
	var total := 0
	for i in range(_live.size() - 1, -1, -1):
		var e: Variant = _live[i][0]
		if not is_instance_valid(e) or not (e as GPUParticles3D).emitting:
			_live.remove_at(i)
		else:
			total += (e as GPUParticles3D).amount
	_live.append([g, priority])
	total += g.amount
	var cap := caps(VfxLib.particle_factor())
	while _live.size() > 1 and (_live.size() > cap.x or total > cap.y):
		var worst := 0
		for i in range(1, _live.size()):
			if int(_live[i][1]) < int(_live[worst][1]):
				worst = i
		var out := _live[worst][0] as GPUParticles3D
		total -= out.amount
		out.emitting = false
		out.visible = false
		_live.remove_at(worst)

static func _build(d: Dictionary, element: StringName, size: float, radius: float) -> Array:
	var m := ParticleProcessMaterial.new()
	if d.get("shell", false):
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE_SURFACE
	else:
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = maxf(radius, 0.01)
	if d.has("flat"):
		m.emission_shape_scale = Vector3(1.0, d.flat, 1.0)
	m.direction = d.get("dir", Vector3.UP)
	m.spread = d.spread
	var speed_k := sqrt(size)
	m.initial_velocity_min = d.vel.x * speed_k
	m.initial_velocity_max = d.vel.y * speed_k
	m.gravity = Vector3(0.0, d.get("grav", 0.0), 0.0)
	m.damping_min = d.get("damp", 0.0)
	m.damping_max = d.get("damp", 0.0) * 1.5
	if d.has("radial"):
		m.radial_accel_min = d.radial * maxf(radius, 0.5)
		m.radial_accel_max = d.radial * maxf(radius, 0.5) * 0.7
	if d.has("swirl"):
		m.tangential_accel_min = d.swirl * 0.6
		m.tangential_accel_max = d.swirl
	if d.has("orbit"):
		m.orbit_velocity_min = d.orbit * 0.5
		m.orbit_velocity_max = d.orbit
	if d.has("spin"):
		m.angle_min = 0.0
		m.angle_max = 360.0
		m.angular_velocity_min = -d.spin * 40.0
		m.angular_velocity_max = d.spin * 40.0
	if d.get("turb", 0.0) > 0.0:
		m.turbulence_enabled = true
		m.turbulence_noise_scale = 2.5
		m.turbulence_noise_strength = d.turb
		m.turbulence_influence_min = 0.05
		m.turbulence_influence_max = 0.15
	m.scale_min = d.size.x * size
	m.scale_max = d.size.y * size
	var curve := Curve.new()
	var grow: Array = d.get("grow", [0.7, 1.0, 0.0])
	curve.max_value = 2.0
	curve.add_point(Vector2(0.0, grow[0]))
	curve.add_point(Vector2(0.4, grow[1]))
	curve.add_point(Vector2(1.0, grow[2]))
	var ct := CurveTexture.new()
	ct.curve = curve
	m.scale_curve = ct
	var alpha: float = d.get("alpha", 1.0)
	var cols: Array = d.cols
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.08, 0.5, 1.0])
	grad.colors = PackedColorArray([Color(_color(cols[0], element), 0.0), Color(_color(cols[0], element), alpha),
		Color(_color(cols[1], element), alpha * 0.85), Color(_color(cols[2], element), 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	gt.use_hdr = true
	m.color_ramp = gt
	if d.get("floor", false):
		m.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
		m.collision_bounce = 0.45
		m.collision_friction = 0.2
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, d.get("aspect", 1.0)) * 2.0
	var params := {&"shape": d.shape, &"boost": d.get("boost", 1.0), &"billboard": not d.get("align", false)}
	if d.shape == 5:
		params[&"sprite"] = VfxLib.sigil(element)
	quad.material = VfxLib.mat("particle_add" if d.get("add", false) else "particle_mix", params)
	return [m, quad]
