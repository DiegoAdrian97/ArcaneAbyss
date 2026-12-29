class_name VfxWorld
extends RefCounted
## Effects tied to actors and places: statuses, deaths, summons, ultimates, loot, level up.

const RARITIES := {&"comun": Color("b9b4a8"), &"magico": Color("5a8dff"), &"raro": Color("f2d04e"), &"conjunto": Color("3fd98a"),
	&"legendario": Color("ff8a2a"), &"mitico": Color("e0335a")}

static func element_of(color: Color) -> StringName:
	var best: StringName = &"arcano"
	var best_d := 10.0
	for e: StringName in SpellVfx.COLORS:
		var c: Color = SpellVfx.COLORS[e]
		var d := absf(c.r - color.r) + absf(c.g - color.g) + absf(c.b - color.b)
		if d < best_d:
			best_d = d
			best = e
	return best

static func status(n: VfxNode, id: StringName, body: VfxBody) -> void:
	VfxElements.seed_rng(hash(id))
	var h := body.height
	var k := h / 1.8
	match id:
		&"quemado": # las llamas y la piel son de VfxBody; acá, lo que se desprende
			VfxParticles.add(n, &"embers", &"fuego", k, 0.25 * k, 0.8, false, Vector3(0, h * 0.5, 0), {"vel": Vector2(0.8, 2.6), "spread": 25.0})
			VfxParticles.add(n, &"smoke", &"fuego", 0.35 * k, 0.15 * k, 0.4, false, Vector3(0, h * 0.95, 0), {"local": false, "alpha": 0.35})
			n.glow(VfxLib.pal(&"fuego")[1], 1.4, 2.0 + h, Vector3(0, h * 0.55, 0), 0.0, 0.3)
		&"helado":
			VfxParticles.add(n, &"mist", &"hielo", 0.55 * k, 0.3 * k, 0.6, false, Vector3(0, 0.2, 0))
			VfxParticles.add(n, &"glints", &"hielo", k, 0.3 * k, 0.8, false, Vector3(0, h * 0.55, 0))
		&"electrizado": # arcos de un hueso a otro
			var rng := RandomNumberGenerator.new()
			rng.seed = 4
			VfxElements.bolts(n, &"electricidad", 1.5, func(_a: float) -> Array:
				var out: Array = []
				if not is_instance_valid(body):
					return out
				var pts := body.points()
				var mid := Vector3(0, h * 0.55, 0)
				for i in 4:
					var from := pts[rng.randi() % pts.size()]
					var to := pts[rng.randi() % pts.size()]
					if from.distance_to(to) > 0.12 * h:
						out.append([from + (from - mid).normalized() * 0.09 * k, to + (to - mid).normalized() * 0.09 * k, 0.035 * k])
				return out, 16.0, 1)
			VfxParticles.add(n, &"sparks", &"electricidad", 0.5 * k, 0.25 * k, 0.5, false, Vector3(0, h * 0.5, 0), {"explosive": 0.0})
		&"maldito":
			VfxElements.strands(n, &"oscuridad", 3, 0.1 * k, func(i: int, t: float, age: float) -> Vector3:
				var a := TAU * i / 3.0 + t * 5.0 + age * 1.6
				return Vector3(cos(a) * 0.3 * k, t * h * 0.95, sin(a) * 0.3 * k))
			VfxParticles.add(n, &"dark_smoke", &"oscuridad", 0.6 * k, 0.25 * k, 0.6, false, Vector3(0, h * 0.5, 0))
			VfxElements.darken(n, 2.5 + h, Vector3(0, h * 0.6, 0))
		&"envenenado": # gotas que chorrean y vapor de lo que corroe
			VfxParticles.add(n, &"gotas", &"veneno", k, 0.28 * k, 1.0, false, Vector3(0, h * 0.65, 0), {"local": false})
			VfxParticles.add(n, &"smoke", &"veneno", 0.3 * k, 0.2 * k, 0.3, false, Vector3(0, h * 0.6, 0), {"alpha": 0.35})
		&"sangrado":
			VfxParticles.add(n, &"gotas", &"sangre", 0.8 * k, 0.22 * k, 0.8, false, Vector3(0, h * 0.55, 0), {"local": false})
		&"marcado":
			var s := VfxElements.sigil(n, &"arcano", 0.28 * k, Vector3(0, h + 0.5, 0))
			VfxElements.spin(n, s, Vector3.UP, 2.0)
		&"aturdido":
			var ring := Node3D.new()
			ring.position.y = h + 0.25
			n.add_child(ring)
			for i in 3:
				var a := TAU * i / 3.0
				VfxElements.flare(ring, &"fisico", 0.13, 2.2, 1.0, Vector3(cos(a), 0, sin(a)) * 0.32 * k)
			VfxElements.spin(n, ring, Vector3.UP, 5.0)
		&"atraido":
			VfxParticles.add(n, &"inward", &"gravedad", 0.8 * k, 0.7 * k, 0.6, false, Vector3(0, h * 0.55, 0))
			for i in 2:
				var t := VfxLib.part(n, &"torus", VfxLib.mat("orb", {&"mode": 2}), &"gravedad", Vector3.ONE * 0.45 * k, Vector3(0, h * (0.35 + 0.38 * i), 0))
				t.rotation.x = 0.25 - 0.5 * i
				VfxElements.spin(n, t, Vector3.UP, 4.0 - i * 7.0)
			VfxParticles.add(n, &"orbit_rocks", &"gravedad", 0.7 * k, 0.6 * k, 0.6, false, Vector3(0, h * 0.4, 0))
			var warp := VfxLib.part(n, &"sphere", VfxLib.mat("distort", {&"mode": 2}), &"gravedad", Vector3(0.6, 0.55, 0.6) * h, Vector3(0, h * 0.5, 0))
			warp.set_instance_shader_parameter(&"power", 0.5)

static func freeze(n: VfxNode, height: float) -> void:
	VfxElements.seed_rng(12)
	var ice := VfxLib.mat("crystal", {&"opacity": 0.3})
	var core := VfxLib.part(n, &"shard", ice, &"hielo", Vector3(height * 0.3, height * 1.12, height * 0.28))
	core.rotation.y = 0.5
	for i in 8:
		var a := i * 2.4
		var y := height * VfxElements.rf(0.0, 0.55)
		var out := Vector3(cos(a), 0, sin(a))
		var low := i < 5
		VfxElements.shard(n, out * height * 0.24 + Vector3(0, 0.0 if low else y, 0), Vector3.UP + out * (0.35 if low else 0.9),
			height * VfxElements.rf(0.06, 0.1), height * VfxElements.rf(0.25, 0.55))
	VfxParticles.add(n, &"glints", &"hielo", 1.0, height * 0.35, 0.8, false, Vector3(0, height * 0.5, 0))
	VfxParticles.add(n, &"mist", &"hielo", 0.5, height * 0.3, 0.4, false, Vector3(0, 0.15, 0))

static func shield_break(n: VfxNode, element: StringName, R: float) -> void:
	n.fade_time = 0.5
	VfxElements.seed_rng(8)
	var bits: Array[MeshInstance3D] = []
	var dirs: Array[Vector3] = []
	for i in 26:
		var d := VfxElements.on_sphere()
		var mi := VfxElements.flame(n, element, d * R, d, 0.1, 0.34) if element == &"fuego" else \
			VfxLib.part(n, &"shard", VfxLib.mat("orb", {&"mode": 3}), element, Vector3(0.16, 0.3, 0.035), d * R)
		mi.basis = Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT) * Basis.from_scale(mi.scale)
		bits.append(mi)
		dirs.append(d)
	n.tracks.append(func(age: float, delta: float) -> void:
		for i in bits.size():
			bits[i].position = dirs[i] * (R + 2.2 * (1.0 - exp(-age * 3.0))) + Vector3.DOWN * age * age * 2.0
			bits[i].rotate_object_local(Vector3.RIGHT, delta * (3.0 + i % 4)))
	var wave := VfxLib.part(n, &"sphere", VfxLib.mat("distort", {&"mode": 0}), element, Vector3.ONE * R)
	wave.set_meta(&"own_fade", true)
	n.tracks.append(func(age: float, _d: float) -> void:
		wave.scale = Vector3.ONE * R * (1.0 + age * 3.0)
		wave.set_instance_shader_parameter(&"fade", clampf(1.0 - age * 2.5, 0.0, 1.0)))
	VfxParticles.add(n, &"sparks", element, 1.3, R * 0.8, 1.5, true)
	n.glow(VfxLib.pal(element)[1], 4.0, R * 4.0, Vector3.ZERO, 0.6)

static func death(n: VfxNode, element: StringName) -> void:
	n.fade_time = 0.7
	VfxElements.seed_rng(19)
	var body := Node3D.new()
	body.position.y = 0.9
	n.add_child(body)
	var up := {"vel": Vector2(0.5, 1.8), "spread": 25.0, "grav": 1.0, "explosive": 0.6}
	match element:
		&"fuego":
			VfxParticles.add(body, &"embers", element, 1.2, 0.55, 2.2, true, Vector3.ZERO, up)
			VfxParticles.add(body, &"puff", element, 0.7, 0.4, 0.8, true, Vector3.ZERO, {"vel": Vector2(0.3, 1.0), "grav": 1.0})
			for i in 7:
				VfxElements.flame(body, element, Vector3(VfxElements.rf(-0.3, 0.3), VfxElements.rf(-0.8, 0.2), VfxElements.rf(-0.3, 0.3)), Vector3.UP, 0.22, 0.9)
		&"hielo":
			VfxParticles.add(body, &"ice_bits", element, 2.0, 0.5, 2.0, true, Vector3.ZERO, {"vel": Vector2(0.5, 3.0), "spread": 180.0})
			VfxParticles.add(body, &"mist", element, 1.0, 0.5, 1.0, true, Vector3.ZERO, {"flat": 1.0})
		&"electricidad":
			VfxElements.burst(n, element, 0.9, 2, false)
			VfxParticles.add(body, &"motes", element, 1.2, 0.5, 2.0, true, Vector3.ZERO, up)
		&"gravedad":
			VfxParticles.add(body, &"inward", element, 1.5, 1.2, 2.0, true)
			VfxElements.orb(body, element, 0.25)
		_:
			VfxParticles.add(body, &"dark_smoke" if element == &"oscuridad" else &"shards", element, 1.6, 0.55, 2.0, true)
			VfxParticles.add(body, &"motes", element, 1.3, 0.5, 2.0, true, Vector3.ZERO, up)
	var soul := VfxElements.flare(n, element, 0.35, 2.0, 1.0, Vector3(0, 0.9, 0))
	n.tracks.append(func(age: float, _d: float) -> void:
		soul.position.y = 0.9 + age * 1.2
		if element != &"gravedad":
			body.position.y = 0.9 + age * 0.35)
	n.glow(VfxLib.pal(element)[1], 2.0, 4.0, Vector3(0, 1.0, 0), 1.2)

static func heal(n: VfxNode, color: Color) -> void:
	VfxElements.seed_rng(6)
	var ring := VfxElements.decal(n, 9, &"fisico", 0.9, Vector3(0, -0.9, 0), {&"col_mid": color, &"col_dark": color.darkened(0.7), &"col_core": color.lerp(Color.WHITE, 0.6)})
	ring.sorting_offset = -5.0
	var motes: Array[MeshInstance3D] = []
	for i in 12:
		var m := VfxElements.flare(n, &"fisico", 0.09, 1.8, 1.0)
		m.set_instance_shader_parameter(&"col_mid", color)
		motes.append(m)
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in motes.size():
			var a := i * 2.4 + age * 3.0
			motes[i].position = Vector3(cos(a) * 0.55, -0.9 + fposmod(age * 1.3 + i * 0.083, 1.0) * 1.8, sin(a) * 0.55))
	n.glow(color, 1.2, 3.0, Vector3.ZERO, 1.0)

static func blink(n: VfxNode, element: StringName) -> void:
	VfxElements.seed_rng(14)
	var streak := VfxElements.flare(n, element, 1.0, 2.2, 0.0)
	var ribbon := VfxRibbon.new(element, {&"core": 0.3, &"flow": 0.5})
	n.add_child(ribbon)
	for i in 7:
		var a := i * 2.4
		var x := Vector3(cos(a), 0, sin(a)) * 0.35
		ribbon.add(PackedVector3Array([x + Vector3(0, -1.0, 0), x * 0.5, x * 0.2 + Vector3(0, 1.2, 0)]), 0.07, 0.6, true)
	streak.set_meta(&"own_fade", true)
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf(age / 0.4, 0.0, 1.0)
		streak.scale = Vector3(0.7 * (1.0 - t), 1.4 * (1.0 - t * 0.6), 1.0)
		streak.set_instance_shader_parameter(&"fade", 1.0 - t)
		ribbon.scale = Vector3(1.0 - t, 1.0 + t * 0.6, 1.0 - t))
	VfxParticles.add(n, &"motes", element, 1.0, 0.45, 1.5, true)
	n.glow(VfxLib.pal(element)[1], 2.0, 4.0, Vector3.ZERO, 0.4)

static func aura(n: VfxNode, element: StringName, R: float) -> void:
	var d := VfxElements.decal(n, 9, element, R, Vector3(0, 0.03, 0))
	d.set_instance_shader_parameter(&"fade", 0.85)
	VfxElements.strands(n, element, clampi(int(R * 4.0), 5, 14), 0.08, func(i: int, t: float, age: float) -> Vector3:
		var a := TAU * i / clampf(R * 4.0, 5.0, 14.0) + age * 0.8 + t * 0.7
		return Vector3(cos(a), 0, sin(a)) * R * (0.92 - 0.15 * t) + Vector3(0, t * (0.5 + 0.2 * sin(age * 3.0 + i)), 0))
	VfxParticles.add(n, &"motes", element, 0.8, R * 0.8, R * 0.4, false, Vector3(0, 0.1, 0), {"flat": 0.05})

static func summon(n: VfxNode, element: StringName) -> void:
	n.fade_time = 0.5
	VfxElements.seed_rng(27)
	var circle := VfxElements.decal(n, 4, element, 1.0, Vector3(0, 0.02, 0))
	var pillar := VfxRibbon.new(element, {&"core": 0.05, &"flow": 0.9, &"nscale": 0.8, &"speed": 1.6})
	n.add_child(pillar)
	pillar.add(PackedVector3Array([Vector3.ZERO, Vector3(0, 1.3, 0), Vector3(0, 2.8, 0)]), 1.5, 0.7)
	n.tracks.append(func(age: float, _d: float) -> void:
		circle.set_instance_shader_parameter(&"grow", clampf(age / 0.45, 0.0, 1.0))
		pillar.scale.y = clampf((age - 0.3) / 0.3, 0.001, 1.0))
	VfxParticles.add(n, &"motes", element, 1.2, 0.8, 1.6, false, Vector3(0, 0.1, 0), {"flat": 0.05, "vel": Vector2(1.0, 2.5)})
	VfxParticles.add(n, &"dark_smoke", element, 1.2, 0.7, 0.8, true, Vector3(0, 0.3, 0), {"flat": 0.2, "radial": -0.5})
	n.glow(VfxLib.pal(element)[1], 3.0, 5.0, Vector3(0, 1.0, 0))

## Skull-faced wisp.
static func anima(n: VfxNode, element: StringName) -> void:
	VfxElements.seed_rng(33)
	var head := Node3D.new()
	head.position.y = 1.2
	n.add_child(head)
	var spectral := VfxLib.mat("spectral")
	VfxLib.part(head, &"sphere", spectral, element, Vector3(0.19, 0.21, 0.2))
	VfxLib.part(head, &"sphere", spectral, element, Vector3(0.11, 0.09, 0.12), Vector3(0, -0.18, -0.06))
	for x: float in [-0.075, 0.075]:
		VfxLib.part(head, &"sphere", VfxLib.mat("orb", {&"mode": 4}), &"fisico", Vector3(0.05, 0.06, 0.05), Vector3(x, 0.0, -0.17),
			{&"col_mid": Color(0.02, 0, 0.03), &"col_core": Color(0, 0, 0)})
		VfxElements.flare(head, element, 0.07, 3.0, 0.0, Vector3(x, 0.0, -0.23))
	VfxElements.strands(n, element, 6, 0.2, func(i: int, t: float, age: float) -> Vector3:
		var a := TAU * i / 6.0 + age + t * 1.5
		var rad := 0.16 * (1.0 - t * 0.6) + sin(t * 8.0 - age * 6.0 + i) * 0.07 * t
		return Vector3(cos(a) * rad, 1.15 - t * 0.95, sin(a) * rad + t * t * 0.45))
	VfxParticles.add(n, &"motes", element, 0.8, 0.25, 0.8, false, Vector3(0, 0.8, 0), {"local": false})
	n.tracks.append(func(age: float, _d: float) -> void:
		head.position.y = 1.2 + sin(age * 2.3) * 0.07)
	n.glow(VfxLib.pal(element)[1], 0.9, 3.0, Vector3(0, 1.0, 0))

static func _tube(parent: Node3D, material: Material, element: StringName, a: Vector3, b: Vector3, r: float) -> MeshInstance3D:
	var mi := VfxLib.part(parent, &"capsule", material, element)
	var d := b - a
	mi.transform = Transform3D(VfxElements.aim(d) * Basis.from_scale(Vector3(r, d.length() / 3.0 + r * 0.45, r)), (a + b) * 0.5)
	return mi

## Spectral dragon: serpentine body, horned head with open jaw, fingered wing membranes. Front -Z.
static func dragon(n: VfxNode, element: StringName) -> void:
	VfxElements.seed_rng(51)
	var m := VfxLib.mat("spectral")
	var spine: Array[Vector3] = [Vector3(0, 1.0, -2.5), Vector3(0, 0.75, -1.9), Vector3(0, 0.25, -1.3), Vector3(0, 0.0, -0.5),
		Vector3(0, 0.05, 0.4), Vector3(0, -0.15, 1.3), Vector3(0, -0.45, 2.2), Vector3(0, -0.35, 3.1), Vector3(0, 0.0, 3.9), Vector3(0, 0.45, 4.5)]
	var radii: Array[float] = [0.24, 0.3, 0.46, 0.55, 0.45, 0.3, 0.22, 0.15, 0.09]
	for i in radii.size():
		_tube(n, m, element, spine[i], spine[i + 1], radii[i])
		if i < 8:
			VfxElements.shard(n, (spine[i] + spine[i + 1]) * 0.5 + Vector3(0, radii[i] * 0.8, 0), Vector3(0, 1, 0.8), radii[i] * 0.2, radii[i] * 1.5) \
				.material_override = VfxLib.mat("spectral")
			(n.get_child(n.get_child_count() - 1) as MeshInstance3D).set_instance_shader_parameter(&"body", 0.9)
	# Head: skull, snout, open jaw, horns, eyes.
	_tube(n, m, element, Vector3(0, 1.05, -2.4), Vector3(0, 1.12, -3.0), 0.34)
	_tube(n, m, element, Vector3(0, 1.1, -2.9), Vector3(0, 1.0, -3.75), 0.17)
	_tube(n, m, element, Vector3(0, 0.82, -2.7), Vector3(0, 0.5, -3.5), 0.11)
	for x: float in [-1.0, 1.0]:
		var horn := VfxElements.shard(n, Vector3(0.22 * x, 1.3, -2.55), Vector3(0.45 * x, 0.55, 1.0), 0.11, 1.15)
		horn.material_override = m
		VfxElements.paint_body(horn, element, 0.95)
		for k in 3:
			var fang := VfxElements.shard(n, Vector3(0.12 * x, 0.96, -3.1 - 0.22 * k), Vector3(0, -1, -0.15), 0.035, 0.2)
			fang.material_override = VfxLib.mat("orb", {&"mode": 3})
			VfxLib.paint(fang, element)
		VfxElements.flare(n, element, 0.22, 3.2, 1.0, Vector3(0.24 * x, 1.24, -3.05))
		# Hind claws.
		_tube(n, m, element, Vector3(0.35 * x, -0.1, 0.5), Vector3(0.7 * x, -0.8, 0.3), 0.14)
		_tube(n, m, element, Vector3(0.7 * x, -0.8, 0.3), Vector3(0.65 * x, -1.25, 0.8), 0.08)
		var wing := Node3D.new()
		wing.position = Vector3(0.35 * x, 0.35, -0.7)
		n.add_child(wing)
		_wing(wing, element, x)
		n.tracks.append(func(age: float, _d: float) -> void:
			wing.rotation.z = x * (0.12 + sin(age * 4.2) * 0.45))
	VfxElements.flare(n, element, 0.55, 2.0, 0.0, Vector3(0, 0.75, -3.4))
	VfxParticles.add(n, &"motes", element, 2.2, 0.9, 2.5, false, Vector3(0, 0, 0.8), {"local": false})
	VfxParticles.add(n, &"embers" if element == &"fuego" else &"glints", element, 2.0, 0.8, 1.6, false, Vector3(0, 0, 2.0), {"local": false})
	n.glow(VfxLib.pal(element)[1], 3.5, 12.0)

static func _wing(wing: Node3D, element: StringName, side: float) -> void:
	var elbow := Vector3(1.5 * side, 0.75, -0.55)
	var wrist := Vector3(2.9 * side, 0.55, -0.75)
	var tips: Array[Vector3] = [Vector3(4.6 * side, 0.3, -0.1), Vector3(3.9 * side, -0.05, 1.1), Vector3(2.7 * side, -0.2, 1.6), Vector3(1.3 * side, -0.2, 1.5), Vector3(0.1 * side, -0.1, 1.0)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in tips.size() - 1:
		var root := wrist if i < 2 else elbow
		# Scalloped trailing edge between finger tips.
		var mid := (tips[i] + tips[i + 1]) * 0.5
		mid = mid.lerp(root, 0.22)
		for v: Vector3 in [root, tips[i], mid, root, mid, tips[i + 1]]:
			st.add_vertex(v)
	for v: Vector3 in [Vector3.ZERO, elbow, tips[4], elbow, wrist, tips[2]]:
		st.add_vertex(v)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = VfxLib.mat("wing")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wing.add_child(mi)
	VfxLib.paint(mi, element, {&"body": 0.3})
	var m := VfxLib.mat("spectral")
	_tube(wing, m, element, Vector3.ZERO, elbow, 0.13)
	_tube(wing, m, element, elbow, wrist, 0.1)
	for i in 3:
		_tube(wing, m, element, wrist, tips[i], 0.045)
	_tube(wing, m, element, elbow, tips[3], 0.035)

static func ultimate_cast(n: VfxNode, element: StringName) -> void:
	n.fade_time = 0.8
	VfxElements.seed_rng(61)
	var circle := VfxElements.decal(n, 4, element, 4.0, Vector3(0, 0.03, 0))
	var pillar := VfxRibbon.new(element, {&"core": 0.1, &"flow": 0.8, &"nscale": 0.25, &"speed": 2.0})
	n.add_child(pillar)
	pillar.add(PackedVector3Array([Vector3.ZERO, Vector3(0, 5, 0), Vector3(0, 14, 0)]), 2.2, 0.4)
	var halo := VfxElements.sigil(n, element, 2.2, Vector3(0, 3.6, 0))
	halo.rotation.x = PI * 0.5
	VfxElements.spin(n, halo, Vector3.UP, 1.5)
	var wave := VfxLib.part(n, &"sphere", VfxLib.mat("distort", {&"mode": 0}), element)
	wave.set_meta(&"own_fade", true)
	n.tracks.append(func(age: float, _d: float) -> void:
		circle.set_instance_shader_parameter(&"grow", clampf(age / 0.5, 0.0, 1.0))
		pillar.scale = Vector3(maxf(0.05, 1.2 - age * 0.6), clampf(age / 0.25, 0.001, 1.0), maxf(0.05, 1.2 - age * 0.6))
		wave.scale = Vector3.ONE * (0.5 + age * 11.0)
		wave.set_instance_shader_parameter(&"fade", clampf(1.0 - age * 1.6, 0.0, 1.0)))
	VfxParticles.add(n, &"streaks", element, 2.0, 3.0, 3.0, false, Vector3(0, 0.2, 0), {"flat": 0.05, "vel": Vector2(4.0, 9.0), "spread": 3.0, "life": 0.9})
	VfxParticles.add(n, &"motes", element, 2.0, 3.0, 3.0, true, Vector3(0, 0.2, 0), {"flat": 0.1, "vel": Vector2(1.0, 4.0)})
	n.glow(VfxLib.pal(element)[1], 7.0, 16.0, Vector3(0, 2.5, 0), 1.8)

## Falling rock with its elemental tail pointing back along the fall (from -6,22,-4 offset).
static func meteor(n: VfxNode, element: StringName) -> void:
	VfxElements.seed_rng(71)
	var back := Vector3(-6.0, 22.0, -4.0).normalized()
	VfxElements.rock(n, element, 0.85, Vector3.ZERO, 2.2)
	for i in 4:
		VfxElements.rock(n, element, VfxElements.rf(0.25, 0.45), VfxElements.on_sphere() * 0.7, 2.0)
	for i in 9:
		var off := VfxElements.on_sphere()
		off -= back * off.dot(back)
		VfxElements.flame(n, element, off * 0.6, back + off * 0.22, VfxElements.rf(0.5, 0.75), VfxElements.rf(2.4, 4.0), 1.9)
	VfxElements.flame(n, element, Vector3.ZERO, back, 1.15, 5.0, 1.6)
	var tail := VfxRibbon.new(element, {&"tail": 1.0, &"core": 0.1, &"flow": 0.7, &"nscale": 0.3})
	n.add_child(tail)
	tail.add(PackedVector3Array([Vector3.ZERO, back * 3.5, back * 9.0]), 2.0, 0.6)
	VfxParticles.add(n, &"smoke", element, 1.8, 0.6, 1.5, false, back * 2.0, {"local": false, "vel": Vector2(0.2, 1.0), "life": 1.2})
	VfxParticles.add(n, &"embers", element, 2.2, 0.8, 1.5, false, back, {"local": false, "spread": 180.0, "vel": Vector2(0.5, 3.0)})
	n.glow(VfxLib.pal(element)[1], 4.0, 11.0)

static func form(n: VfxNode, element: StringName, target: Node3D) -> void:
	VfxElements.seed_rng(81)
	var cam := n.get_viewport().get_camera_3d()
	var first_person := cam != null and cam.global_position.distance_to(target.global_position + Vector3.UP * 1.5) < 1.2
	# Body aura stays at waist and behind: it must not fill the first-person view.
	var ring := VfxElements.decal(n, 4, element, 1.8, Vector3(0, 0.03, 0))
	ring.set_instance_shader_parameter(&"fade", 0.8)
	VfxElements.strands(n, element, 9, 0.16, func(i: int, t: float, age: float) -> Vector3:
		var a := TAU * i / 9.0 + age * 2.4 + t * 2.0
		var rad := 0.85 + sin(t * PI) * 0.3
		return Vector3(cos(a) * rad, t * (1.0 if first_person else 2.2) + sin(age * 3.0 + i) * 0.1, sin(a) * rad))
	var wings := Node3D.new()
	wings.position = Vector3(0, 1.35, 0.35)
	n.add_child(wings)
	for side: float in [-1.0, 1.0]:
		for i in 6:
			var dir := Vector3(side * (1.0 - i * 0.07), 0.85 - i * 0.3, 0.35)
			var from := Vector3(side * 0.18, 0, 0)
			match element:
				&"fuego":
					VfxElements.flame(wings, element, from, dir, 0.17, 1.5 - i * 0.12, 1.8)
				&"hielo":
					VfxElements.shard(wings, from + dir.normalized() * 0.25, dir, 0.07, 1.2 - i * 0.1)
				&"oscuridad":
					VfxElements.flame(wings, element, from, dir, 0.14, 1.7 - i * 0.14, 1.7)
				_:
					var r := VfxRibbon.new(element, {&"core": 0.25, &"flow": 0.4, &"tail": 1.0})
					wings.add_child(r)
					r.add(PackedVector3Array([from, from + dir * 0.7 + Vector3(0, 0.15, 0), from + dir * 1.5]), 0.16, 0.8)
	if element == &"gravedad":
		var belt := Node3D.new()
		belt.position.y = 0.8
		n.add_child(belt)
		for i in 12:
			var a := TAU * i / 12.0
			VfxElements.rock(belt, element, VfxElements.rf(0.08, 0.18), Vector3(cos(a), VfxElements.rf(-0.3, 0.3), sin(a)) * 1.3)
		VfxElements.spin(n, belt, Vector3.UP, 1.4)
	VfxParticles.add(n, &"motes", element, 1.3, 0.9, 2.0, false, Vector3(0, 0.6, 0), {"local": false})
	n.glow(VfxLib.pal(element)[1], 2.5, 9.0, Vector3(0, 1.4, 0), 0.0, 0.15)
	if not first_person:
		return
	var layer := CanvasLayer.new()
	layer.layer = 0
	n.add_child(layer)
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = load(VfxLib.SHADERS + "screen.gdshader")
	mat.set_shader_parameter(&"noise_tex", VfxLib.noise())
	mat.set_shader_parameter(&"col_mid", VfxLib.pal(element)[1])
	mat.set_shader_parameter(&"col_dark", VfxLib.pal(element)[2])
	rect.material = mat
	layer.add_child(rect)
	n.tracks.append(func(age: float, _d: float) -> void:
		var k := clampf(age / 0.4, 0.0, 1.0) * (1.0 - clampf(n._fading / n.fade_time, 0.0, 1.0))
		mat.set_shader_parameter(&"fade", k * lerpf(0.5, 1.0, VfxLib.setting(&"flashes"))))
	# Hands burn with the element: wreaths pinned to the lower corners of the view.
	for x: float in [-0.3, 0.3]:
		var hand := VfxNode.new()
		hand.set_meta(&"hand", true)
		cam.add_child(hand)
		hand.position = Vector3(x, -0.23, -0.6)
		VfxElements.core(hand, element, 0.028, 0)
		VfxParticles.add(hand, &"motes", element, 0.35, 0.06, 0.7)
		n.tree_exiting.connect(hand.queue_free)

static func storm(n: VfxNode, element: StringName, radius: float) -> void:
	VfxElements.seed_rng(91)
	var p := VfxLib.pal(element)
	var layers := [[radius, 13.0, 0.09, 1.0], [radius * 0.6, 12.2, 0.16, 1.0], [radius * 0.28, 11.6, 0.3, 1.0]]
	for i in layers.size():
		var l: Array = layers[i]
		var mat := VfxLib.mat("swirl", {&"rim": 0.0, &"twist": 4.0, &"speed": l[2], &"col_dark": (p[2] as Color).darkened(0.6),
			&"col_mid": (p[1] as Color).darkened(0.45), &"col_core": p[1]})
		var disc := VfxLib.part(n, &"floor_quad", mat, &"", Vector3(l[0], 1, l[0]), Vector3(0, l[1], 0))
		VfxElements.spin(n, disc, Vector3.UP, 0.15 + 0.2 * i)
	var eye := VfxElements.sigil(n, element, radius * 0.18, Vector3(0, 11.2, 0))
	eye.rotation.x = PI * 0.5
	VfxElements.spin(n, eye, Vector3.UP, -0.8)
	var ring := VfxElements.decal(n, 9, element, radius, Vector3(0, 0.02, 0))
	ring.set_instance_shader_parameter(&"fade", 0.7)
	var fall := {"dir": Vector3.DOWN, "spread": 6.0, "vel": Vector2(9.0, 15.0), "flat": 0.03, "life": 0.9, "explosive": 0.0, "grav": -4.0}
	VfxParticles.add(n, &"streaks", element, 2.0, radius * 0.7, 9.0, false, Vector3(0, 9.0, 0), fall)
	VfxParticles.add(n, &"motes", element, 2.2, radius * 0.7, 6.0, false, Vector3(0, 2.0, 0), {"flat": 0.25, "swirl": 2.0})
	n.glow(p[1], 3.0, radius * 1.4, Vector3(0, 9.0, 0), 0.0, 0.3)

static func storm_strike(n: VfxNode, element: StringName) -> void:
	n.fade_time = 0.3
	VfxElements.seed_rng(int(n.global_position.x * 71.0 + n.global_position.z * 13.0))
	var top := Vector3(VfxElements.rf(-2, 2), 12.0, VfxElements.rf(-2, 2))
	if element == &"electricidad":
		VfxElements.bolts(n, element, 0.9, func(_a: float) -> Array:
			return [[top, Vector3.ZERO, 0.55]], 24.0, 3)
	else:
		var r := VfxRibbon.new(element, {&"core": 0.16, &"flow": 0.7, &"nscale": 0.4, &"speed": 5.0})
		n.add_child(r)
		r.add(PackedVector3Array([top, top * 0.5, Vector3.ZERO]), 0.9, 0.0, true)
		match element:
			&"fuego":
				for i in 6:
					var a := TAU * i / 6.0
					VfxElements.flame(n, element, Vector3.ZERO, Vector3(cos(a) * 0.6, 1, sin(a) * 0.6), 0.45, 1.8)
			&"hielo":
				for i in 7:
					var a := TAU * i / 7.0
					VfxElements.shard(n, Vector3.ZERO, Vector3(cos(a) * 0.7, 1, sin(a) * 0.7), 0.22, VfxElements.rf(0.9, 1.9))
			&"gravedad":
				for i in 6:
					VfxElements.rock(n, element, 0.22, Vector3(VfxElements.rf(-1, 1), VfxElements.rf(0.2, 1.4), VfxElements.rf(-1, 1)))
			_:
				VfxElements.orb(n, element, 0.6)
	VfxElements.flare(n, element, 1.6, 2.0, 1.0, Vector3(0, 0.3, 0))
	var mark := VfxElements.decal(n, 2, element, 2.0)
	mark.set_instance_shader_parameter(&"heat", 1.0)
	VfxParticles.add(n, &"sparks", element, 1.8, 0.2, 0.8, true)
	n.glow(VfxLib.pal(element)[1], 4.0, 8.0, Vector3(0, 1.0, 0), 0.5)

static func loot(n: VfxNode, rarity: Variant) -> void:
	var names: Array = RARITIES.keys()
	var key: StringName = names[clampi(int(rarity), 0, 4)] if rarity is int else StringName(rarity)
	var rank := maxi(names.find(key), 0)
	var c: Color = RARITIES.get(key, RARITIES[&"comun"])
	var tint := {&"col_mid": c, &"col_core": c.lerp(Color.WHITE, 0.65), &"col_dark": c.darkened(0.7)}
	var h := 0.7 + rank * rank * 0.28
	var beam := VfxRibbon.new(&"fisico", {&"core": 0.1, &"flow": 0.35, &"tail": 1.0, &"nscale": 0.5, &"speed": 0.5})
	n.add_child(beam)
	beam.add(PackedVector3Array([Vector3.ZERO, Vector3(0, h * 0.5, 0), Vector3(0, h, 0)]), 0.14 + rank * 0.05)
	for k: StringName in tint:
		beam.set_instance_shader_parameter(k, tint[k])
	var ring := VfxElements.decal(n, 9, &"fisico", 0.3 + 0.07 * rank, Vector3(0, 0.02, 0), tint)
	ring.sorting_offset = -5.0
	var f := VfxElements.flare(n, &"fisico", 0.16 + rank * 0.04, 1.6, 1.0, Vector3(0, 0.15, 0))
	for k: StringName in [&"col_mid", &"col_core"]:
		f.set_instance_shader_parameter(k, tint[k])
	if rank >= 2:
		var motes: Array[MeshInstance3D] = []
		for i in rank * 3:
			var m := VfxElements.flare(n, &"fisico", 0.045, 2.0, 0.0)
			m.set_instance_shader_parameter(&"col_mid", c)
			motes.append(m)
		n.tracks.append(func(age: float, _d: float) -> void:
			for i in motes.size():
				var a := i * 2.4 + age * 1.6
				motes[i].position = Vector3(cos(a) * 0.28, fposmod(age * 0.35 + i * 0.13, 1.0) * h * 0.7, sin(a) * 0.28))
		n.glow(c, 0.5 + 0.25 * rank, 2.0 + rank * 0.5, Vector3(0, 0.5, 0))

static func level_up(n: VfxNode) -> void:
	n.fade_time = 0.6
	var gold := {&"col_mid": Color("ffb52e"), &"col_core": Color("fff3c0"), &"col_dark": Color("5a2c00")}
	var circle := VfxElements.decal(n, 4, &"arcano", 1.8, Vector3(0, 0.03, 0), gold)
	var helix := VfxElements.strands(n, &"fisico", 3, 0.12, func(i: int, t: float, age: float) -> Vector3:
		var a := TAU * i / 3.0 + t * 5.0 + age * 3.0
		var h := clampf(age * 1.4, 0.05, 1.0) * 2.8
		return Vector3(cos(a), 0, sin(a)) * (1.1 - t * 0.6) + Vector3(0, t * h, 0), {&"flow": 0.2, &"core": 0.3})
	for k: StringName in gold:
		helix.set_instance_shader_parameter(k, gold[k])
	var ring := VfxElements.decal(n, 9, &"fisico", 1.0, Vector3(0, 0.05, 0), gold)
	n.tracks.append(func(age: float, _d: float) -> void:
		circle.set_instance_shader_parameter(&"grow", clampf(age / 0.6, 0.0, 1.0))
		var r := 0.5 + minf(age, 0.8) * 5.0
		ring.scale = Vector3(r, 0.45, r)
		ring.set_instance_shader_parameter(&"fade", clampf(1.2 - age * 1.5, 0.0, 1.0)))
	ring.set_meta(&"own_fade", true)
	VfxParticles.add(n, &"motes", &"fuego", 1.4, 1.0, 2.0, false, Vector3(0, 0.2, 0), {"flat": 0.05, "vel": Vector2(1.0, 2.5), "turb": 0.0})
	n.glow(Color("ffc24a"), 3.0, 7.0, Vector3(0, 1.2, 0))

static func shrine(n: VfxNode, element: StringName) -> void:
	n.fade_time = 1.0
	var circle := VfxElements.decal(n, 4, element, 2.8, Vector3(0, 0.03, 0))
	var rings: Array[MeshInstance3D] = []
	for i in 3:
		var s := VfxElements.sigil(n, element, 1.3 - i * 0.3, Vector3(0, 1.2 + i * 0.7, 0))
		s.rotation.x = PI * 0.5
		VfxElements.spin(n, s, Vector3.UP, 1.0 + i if i % 2 == 0 else -1.5)
		rings.append(s)
	var pillar := VfxRibbon.new(element, {&"core": 0.08, &"flow": 0.6, &"tail": 1.0, &"nscale": 0.3, &"speed": 0.8})
	n.add_child(pillar)
	pillar.add(PackedVector3Array([Vector3.ZERO, Vector3(0, 4, 0), Vector3(0, 9, 0)]), 1.3)
	n.tracks.append(func(age: float, _d: float) -> void:
		circle.set_instance_shader_parameter(&"grow", clampf(age / 0.9, 0.0, 1.0))
		pillar.scale.y = clampf((age - 0.4) / 0.5, 0.001, 1.0)
		for i in rings.size():
			rings[i].set_instance_shader_parameter(&"grow", clampf((age - 0.2 - i * 0.2) / 0.6, 0.0, 1.0)))
	VfxParticles.add(n, &"motes", element, 1.6, 2.0, 2.5, false, Vector3(0, 0.3, 0), {"flat": 0.1})
	n.glow(VfxLib.pal(element)[1], 4.0, 10.0, Vector3(0, 2.0, 0))
