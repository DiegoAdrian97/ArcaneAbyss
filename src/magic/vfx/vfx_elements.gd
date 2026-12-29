class_name VfxElements
extends RefCounted
## The six element languages: flying core, burst, ground zone and wall. Each has its own shapes and motion.

const Lib := preload("res://src/magic/vfx/vfx_lib.gd")

static var _rng := RandomNumberGenerator.new()

static func seed_rng(s: int) -> void:
	_rng.seed = s

static func rf(a: float, b: float) -> float:
	return _rng.randf_range(a, b)

static func on_sphere() -> Vector3:
	var v := Vector3(rf(-1, 1), rf(-1, 1), rf(-1, 1))
	return v.normalized() if v.length_squared() > 0.001 else Vector3.UP

## Basis whose Y axis is `dir`, so tongues, shards and capsules can be aimed.
static func aim(dir: Vector3, twist := 0.0) -> Basis:
	var y := dir.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.95 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y)) * Basis(Vector3.UP, twist)

static func flame(parent: Node3D, element: StringName, pos: Vector3, dir: Vector3, width: float, length: float, boost := 2.2) -> MeshInstance3D:
	var mi := Lib.part(parent, &"tongue", Lib.mat("flame"), element)
	mi.transform = Transform3D(aim(dir, rf(0.0, TAU)) * Basis.from_scale(Vector3(width, length, width)), pos)
	mi.set_instance_shader_parameter(&"seed", _rng.randf())
	mi.set_instance_shader_parameter(&"boost", boost)
	return mi

static func shard(parent: Node3D, pos: Vector3, dir: Vector3, width: float, length: float) -> MeshInstance3D:
	var mi := Lib.part(parent, &"shard" if _rng.randf() < 0.5 else &"shard_b", Lib.mat("crystal"), &"hielo")
	mi.transform = Transform3D(aim(dir, rf(0.0, TAU)) * Basis.from_scale(Vector3(width, length, width)), pos)
	mi.set_instance_shader_parameter(&"seed", _rng.randf())
	return mi

## Shards that extrude from their base with a little overshoot, staggered.
static func extrude(node: VfxNode, mi: MeshInstance3D, delay: float, seconds := 0.22) -> void:
	var full := mi.transform
	mi.transform = full.scaled_local(Vector3(0.6, 0.001, 0.6))
	node.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf((age - delay) / seconds, 0.001, 1.0)
		var h := 1.0 + 2.2 * pow(t - 1.0, 3.0) + 1.2 * pow(t - 1.0, 2.0)
		mi.transform = full.scaled_local(Vector3(0.6 + 0.4 * t, h, 0.6 + 0.4 * t)))

static func sigil(parent: Node3D, element: StringName, radius: float, pos := Vector3.ZERO) -> MeshInstance3D:
	return Lib.part(parent, &"quad", Lib.mat("sigil", {&"tex": Lib.sigil(element)}), element, Vector3.ONE * radius, pos)

static func flare(parent: Node3D, element: StringName, radius: float, power := 2.0, spikes := 0.0, pos := Vector3.ZERO) -> MeshInstance3D:
	return Lib.part(parent, &"quad", Lib.mat("flare"), element, Vector3.ONE * radius, pos, {&"power": power, &"spikes": spikes})

static func orb(parent: Node3D, element: StringName, radius: float, boost := 2.0, pos := Vector3.ZERO) -> MeshInstance3D:
	var mode: int = {&"fuego": 0, &"oscuridad": 1, &"electricidad": 2, &"arcano": 3, &"gravedad": 4}.get(element, 2)
	return Lib.part(parent, &"ico" if mode == 3 else &"sphere", Lib.mat("orb", {&"mode": mode}), element,
		Vector3.ONE * radius, pos, {&"boost": boost, &"seed": _rng.randf()})

static func rock(parent: Node3D, element: StringName, radius: float, pos: Vector3, boost := 1.6) -> MeshInstance3D:
	var mi := Lib.part(parent, &"rock", Lib.mat("orb", {&"mode": 5}), element, Vector3.ONE * radius, pos,
		{&"boost": boost, &"seed": _rng.randf()})
	mi.rotation = Vector3(rf(0, TAU), rf(0, TAU), rf(0, TAU))
	return mi

## Ground mark hugging the floor. mode: see decal.gdshader.
static func decal(parent: Node3D, mode: int, element: StringName, radius: float, pos := Vector3.ZERO, params := {}) -> MeshInstance3D:
	var p := {&"mode": mode}
	if mode == 4:
		p[&"sigil_tex"] = Lib.sigil(element)
	var mi := Lib.part(parent, &"box", Lib.mat("decal", p), element, Vector3(radius, 0.45, radius), pos, params)
	mi.set_instance_shader_parameter(&"seed", _rng.randf())
	mi.sorting_offset = -4.0
	return mi

## Re-jittered lightning: `paths` returns [from, to, width] triples; rebuilt at ~24 Hz.
static func bolts(node: VfxNode, element: StringName, amp: float, paths: Callable, hz := 24.0, branches := 1) -> VfxRibbon:
	var r := VfxRibbon.new(element, {&"core": 0.2, &"flow": 0.08})
	node.add_child(r)
	var rng := RandomNumberGenerator.new()
	rng.seed = _rng.randi()
	var state := [-1]
	var build := func(age: float, _d: float) -> void:
		var frame := int(age * hz)
		if frame == state[0]:
			return
		state[0] = frame
		r.clear()
		for seg: Array in paths.call(age):
			var from: Vector3 = seg[0]
			var to: Vector3 = seg[1]
			var w: float = seg[2]
			var pts := VfxRibbon.jagged(from, to, amp * from.distance_to(to) * 0.22, 4, rng)
			r.add(pts, w, 0.35)
			for b in branches:
				var at := pts[rng.randi_range(2, pts.size() - 4)]
				var dir := (to - from).normalized() + Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
				r.add(VfxRibbon.jagged(at, at + dir.normalized() * from.distance_to(to) * rng.randf_range(0.2, 0.45),
					amp * 0.12, 3, rng), w * 0.55, 0.9)
	node.tracks.append(build)
	build.call(0.0, 0.0)
	return r

## Curling ribbons (shadow tendrils, gravity streams). `point` = f(index, t 0..1, age) -> Vector3.
static func strands(node: VfxNode, element: StringName, count: int, width: float, point: Callable, params := {}) -> VfxRibbon:
	var p := {&"core": 0.12, &"flow": 0.55, &"nscale": 0.8, &"speed": 1.2}
	p.merge(params, true)
	var r := VfxRibbon.new(element, p)
	node.add_child(r)
	var state := [-1]
	var build := func(age: float, _d: float) -> void:
		if int(age * 30.0) == state[0]:
			return
		state[0] = int(age * 30.0)
		r.clear()
		for i in count:
			var pts := PackedVector3Array()
			for k in 14:
				pts.append(point.call(i, k / 13.0, age))
			r.add(pts, width, 0.85)
	node.tracks.append(build)
	build.call(0.0, 0.0)
	return r

## Luz negativa: apaga lo que hay alrededor (oscuridad).
static func darken(n: VfxNode, reach: float, pos := Vector3.ZERO) -> void:
	var l := n.glow(Color.WHITE, 2.2, reach, pos)
	if l:
		l.light_negative = true
		l.light_volumetric_fog_energy = 0.0

static func spin(node: VfxNode, target: Node3D, axis: Vector3, speed: float) -> void:
	var a := axis.normalized()
	node.tracks.append(func(_age: float, delta: float) -> void:
		if is_instance_valid(target):
			target.transform.basis = Basis(a, speed * delta) * target.transform.basis)

# ---------------- flying core ----------------

## Projectile heart of radius `r`, front = -Z.
static func core(n: VfxNode, element: StringName, r: float, tier: int) -> void:
	match element:
		&"fuego":
			orb(n, element, r, 2.4)
			for i in 7:
				var a := TAU * i / 7.0
				var off := Vector3(cos(a), sin(a), 0.0) * r * 0.55
				flame(n, element, off + Vector3(0, 0, -r * 0.2), Vector3(off.x * 0.7, off.y * 0.7 + r * 0.25, r), r * 0.8, r * rf(2.8, 4.2), 2.0)
			flame(n, element, Vector3.ZERO, Vector3(0, 0.1, 1), r * 1.25, r * 3.2, 1.8)
		&"hielo":
			shard(n, Vector3(0, 0, r * 0.9), Vector3.FORWARD, r * 0.62, r * 3.3)
			for i in 4 + tier:
				var a := TAU * i / (4.0 + tier) + 0.4
				var off := Vector3(cos(a), sin(a), 0.0)
				shard(n, off * r * 0.3 + Vector3(0, 0, r * 0.5), Vector3(off.x * 0.45, off.y * 0.45, -1.0 if i % 2 == 0 else 0.9), r * 0.3, r * rf(1.2, 2.0))
			flare(n, element, r * 2.6, 0.7)
		&"electricidad":
			orb(n, element, r * 0.7, 2.6)
			flare(n, element, r * 2.8, 1.0, 1.0)
			var count := 3 + tier / 2
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			bolts(n, element, 1.6, func(_age: float) -> Array:
				var out: Array = []
				for i in count:
					var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-0.6, 1.4)).normalized()
					out.append([d * r * 0.5, d * r * rng.randf_range(2.0, 3.4), r * 0.3])
				return out, 24.0, 1)
		&"oscuridad":
			orb(n, element, r * 1.15, 2.2)
			strands(n, element, 4 + tier / 2, r * 0.65, func(i: int, t: float, age: float) -> Vector3:
				var a := TAU * i / (4.0 + tier / 2) + t * 3.6 - age * 5.0
				var rad := r * (0.8 + sin(t * PI) * 1.1)
				return Vector3(cos(a) * rad, sin(a) * rad, -r * 0.3 + t * r * 4.0))
			VfxParticles.add(n, &"dark_smoke", element, r * 4.0, r * 2.0, 0.8)
			if tier >= 2:
				for x: float in [-0.34, 0.34]:
					flare(n, element, r * 0.3, 2.8, 0.0, Vector3(x * r, r * 0.18, -r * 1.3))
		&"arcano":
			var prism := orb(n, element, r * 0.8, 1.9)
			spin(n, prism, Vector3(0.3, 1.0, 0.5), 5.0)
			var s := sigil(n, element, r * 2.3, Vector3(0, 0, r * 0.3))
			spin(n, s, Vector3.BACK, 2.4)
			if tier >= 2:
				var s2 := sigil(n, element, r * 1.5, Vector3(0, 0, r * 2.2))
				spin(n, s2, Vector3.BACK, -3.5)
			var ring := Node3D.new()
			n.add_child(ring)
			for i in 3 + tier / 2:
				var a := TAU * i / (3.0 + tier / 2)
				var mi := Lib.part(ring, &"shard", Lib.mat("orb", {&"mode": 3}), element)
				mi.transform = Transform3D(aim(Vector3(-sin(a), cos(a), 0.0)) * Basis.from_scale(Vector3(r * 0.2, r * 0.95, r * 0.2)),
					Vector3(cos(a), sin(a), 0.0) * r * 1.7)
			spin(n, ring, Vector3.BACK, -4.5)
			flare(n, element, r * 3.0, 0.55)
		&"gravedad":
			orb(n, element, r * 0.9, 2.4)
			var lens := Lib.part(n, &"sphere", Lib.mat("distort", {&"mode": 1}), element, Vector3.ONE * r * 2.6)
			lens.sorting_offset = -1.0
			for i in 2 + tier / 3:
				var ring := Lib.part(n, &"torus", Lib.mat("orb", {&"mode": 2}), element,
					Vector3(1, 0.6, 1) * r * (1.7 + 0.5 * i), Vector3.ZERO, {&"boost": 1.5})
				ring.rotation = Vector3(0.5 + i * 1.1, i * 0.7, 0.3 * i)
				spin(n, ring, Vector3(sin(i * 2.0), 1.0, cos(i * 2.0)), 4.0 - i)
			var belt := Node3D.new()
			n.add_child(belt)
			for i in 5 + tier:
				var a := TAU * i / (5.0 + tier)
				rock(belt, element, r * rf(0.14, 0.3), Vector3(cos(a), rf(-0.25, 0.25), sin(a)) * r * rf(1.8, 2.5), 1.2)
			belt.rotation.z = 0.35
			spin(n, belt, belt.basis.y, 5.0)
		_:
			orb(n, element, r, 2.0)

## Particles shed while flying (local space, streaming behind).
static func travel(n: VfxNode, element: StringName, r: float, k: float) -> void:
	var back := {"dir": Vector3.BACK, "spread": 16.0, "vel": Vector2(2.0, 5.5), "grav": 0.0, "turb": 0.4}
	match element:
		&"fuego":
			VfxParticles.add(n, &"embers", element, k, r, 1.0, false, Vector3.ZERO, back)
			VfxParticles.add(n, &"smoke", element, r * 2.4, r * 0.5, 0.7, false, Vector3(0, 0, r * 3.0),
				{"dir": Vector3.BACK, "spread": 10.0, "vel": Vector2(2.0, 3.5), "grav": 0.3, "life": 0.7})
		&"hielo":
			VfxParticles.add(n, &"glints", element, k, r * 2.0, 1.0, false, Vector3(0, 0, r * 2.0), back)
			VfxParticles.add(n, &"mist", element, r * 2.4, r, 0.6, false, Vector3(0, 0, r * 2.0), {"dir": Vector3.BACK, "vel": Vector2(1.0, 3.0), "life": 0.6, "flat": 1.0})
		&"electricidad":
			VfxParticles.add(n, &"sparks", element, k, r, 0.6, false, Vector3.ZERO, {"explosive": 0.0, "vel": Vector2(1.0, 4.0), "life": 0.35})
		&"oscuridad":
			VfxParticles.add(n, &"dark_smoke", element, r * 3.5, r, 1.0, false, Vector3(0, 0, r * 2.5),
				{"dir": Vector3.BACK, "spread": 12.0, "vel": Vector2(1.5, 3.5), "radial": 0.0})
			VfxParticles.add(n, &"motes", element, k, r, 0.6, false, Vector3.ZERO, back)
		&"arcano":
			VfxParticles.add(n, &"glyphs", element, k, r, 0.8, false, Vector3(0, 0, r), back)
			VfxParticles.add(n, &"glints", element, k * 0.7, r * 1.6, 0.8, false, Vector3(0, 0, r * 2.0), back)
		&"gravedad":
			VfxParticles.add(n, &"inward", element, k, r * 4.0, 0.7)
			VfxParticles.add(n, &"motes", element, k, r, 0.8, false, Vector3.ZERO, back)

# ---------------- burst (impact / explosion) ----------------

## Instant release of radius `R`. ground = the floor is at the burst origin - `lift`.
static func burst(n: VfxNode, element: StringName, R: float, tier: int, big: bool) -> void:
	var k := sqrt(maxf(R, 0.3))
	# El núcleo de la paleta física es blanco puro: a tamaño completo es una mancha.
	var flash := 0.3 if element == &"fisico" else 1.0
	var fl := flare(n, element, R * 1.5 * flash, 1.8, 1.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf(age / 0.22, 0.0, 1.0)
		fl.scale = Vector3.ONE * R * flash * (0.5 + 1.4 * t)
		fl.set_instance_shader_parameter(&"fade", pow(1.0 - t, 1.5)))
	fl.set_meta(&"own_fade", true)
	n.glow(Lib.pal(element)[1], 2.5 + 0.9 * tier + (3.0 if big else 0.0), R * 3.0 + 2.0, Vector3(0, 0.3, 0), 0.9)
	if tier >= 2 or big:
		var wave := Lib.part(n, &"sphere", Lib.mat("distort", {&"mode": 0}), element, Vector3.ONE * 0.2)
		wave.set_meta(&"own_fade", true)
		n.tracks.append(func(age: float, _d: float) -> void:
			var t := clampf(age / 0.45, 0.0, 1.0)
			wave.scale = Vector3.ONE * R * (0.3 + 1.35 * (1.0 - pow(1.0 - t, 3.0)))
			wave.set_instance_shader_parameter(&"fade", 1.0 - t)
			wave.visible = t < 1.0)
	match element:
		&"fuego":
			var fire := Node3D.new()
			n.add_child(fire)
			for i in 9 + tier * 2:
				var d := on_sphere()
				d.y = absf(d.y) * 0.9 + 0.1
				flame(fire, element, d * R * 0.1, d, R * rf(0.22, 0.42), R * rf(0.65, 1.15), 2.0)
			var ball := orb(fire, element, R * 0.35, 2.3)
			n.tracks.append(func(age: float, _d: float) -> void:
				var t := clampf(age / 0.25, 0.0, 1.0)
				fire.scale = Vector3.ONE * (0.35 + 0.75 * (1.0 - pow(1.0 - t, 2.0)))
				ball.visible = age < 0.3
				for c: Node in fire.get_children():
					(c as MeshInstance3D).set_instance_shader_parameter(&"fade", clampf(1.0 - (age - 0.25) / 0.45, 0.0, 1.0)))
			fire.set_meta(&"own_fade", true)
			VfxParticles.add(n, &"puff", element, R * 0.75, R * 0.3, 1.0, true)
			VfxParticles.add(n, &"embers", element, k, R * 0.35, 1.0 + tier * 0.25, true, Vector3.ZERO, {"vel": Vector2(2.0, 6.0), "spread": 180.0, "grav": -2.0})
			VfxParticles.add(n, &"sparks", element, k, R * 0.1, 0.8, true)
		&"hielo":
			for i in 9 + tier * 2:
				var d := on_sphere()
				d.y = absf(d.y) * 0.8
				var s := shard(n, d * R * 0.08, d, R * rf(0.09, 0.17), R * rf(0.55, 1.05))
				extrude(n, s, rf(0.0, 0.05), 0.14)
			VfxParticles.add(n, &"ice_bits", element, k, R * 0.2, 1.0 + tier * 0.2, true)
			VfxParticles.add(n, &"mist", element, R * 0.8, R * 0.4, 0.8, true, Vector3.ZERO, {"flat": 0.6, "vel": Vector2(0.4, 1.4), "alpha": 0.4})
			VfxParticles.add(n, &"glints", element, k, R * 0.8, 1.2, true)
		&"electricidad":
			var count := 6 + tier
			var dirs: Array[Vector3] = []
			for i in count:
				var d := on_sphere()
				d.y = absf(d.y) * 0.8 - 0.1
				dirs.append(d.normalized())
			var b := bolts(n, element, 1.5, func(age: float) -> Array:
				var out: Array = []
				if age < 0.4:
					for i in dirs.size():
						out.append([dirs[i] * R * 0.05, dirs[i] * R * (0.8 + 0.4 * sin(i * 12.9 + floorf(age * 24.0))), R * 0.09 * (1.0 - age * 2.0)])
				return out, 26.0, 2)
			b.set_instance_shader_parameter(&"boost", 2.8)
			orb(n, element, R * 0.18, 3.0).set_meta(&"short", true)
			n.tracks.append(func(age: float, _d: float) -> void:
				for c: Node in n.get_children():
					if c.has_meta(&"short"):
						(c as Node3D).visible = age < 0.2)
			VfxParticles.add(n, &"sparks", element, k, R * 0.1, 1.4 + tier * 0.25, true)
			VfxParticles.add(n, &"motes", element, k, R * 0.5, 1.0, true)
		&"oscuridad":
			var void_ := orb(n, element, R * 0.5, 2.4)
			void_.set_meta(&"own_fade", true)
			n.tracks.append(func(age: float, _d: float) -> void:
				var t := clampf(age / 0.7, 0.0, 1.0)
				void_.scale = Vector3.ONE * R * (0.62 - 0.55 * t * t + 0.12 * sin(t * PI))
				void_.set_instance_shader_parameter(&"fade", 1.0 - smoothstep(0.7, 1.0, t)))
			var arms := 7 + tier
			var axes: Array[Basis] = []
			for i in arms:
				axes.append(aim(on_sphere(), rf(0, TAU)))
			strands(n, element, arms, R * 0.26, func(i: int, t: float, age: float) -> Vector3:
				var reach := R * 1.15 * clampf(age * 5.0, 0.15, 1.0) * clampf(1.6 - age, 0.0, 1.0)
				var a := t * 3.8 + age * 3.0
				return axes[i] * Vector3(sin(a) * t * reach * 0.5, t * reach, (cos(a) - 1.0) * t * reach * 0.35))
			VfxParticles.add(n, &"dark_smoke", element, R * 1.2, R * 0.9, 1.2, true)
			VfxParticles.add(n, &"motes", element, k, R * 0.5, 1.2, true, Vector3.ZERO, {"vel": Vector2(0.5, 2.0), "spread": 180.0})
		&"arcano":
			var circles := Node3D.new()
			n.add_child(circles)
			var a := sigil(circles, element, R * 0.95)
			var b := sigil(circles, element, R * 0.65)
			b.rotation = Vector3(PI * 0.5, 0.0, 0.0)
			spin(n, a, Vector3.BACK, 2.0)
			spin(n, b, Vector3.UP, -2.6)
			n.tracks.append(func(age: float, _d: float) -> void:
				circles.scale = Vector3.ONE * (0.3 + 0.85 * (1.0 - pow(1.0 - clampf(age / 0.3, 0.0, 1.0), 3.0))))
			var rays := VfxRibbon.new(element, {&"core": 0.3})
			n.add_child(rays)
			for i in 10 + tier * 2:
				var d := on_sphere()
				rays.add(PackedVector3Array([d * R * 0.2, d * R * rf(0.9, 1.6)]), R * 0.05, 1.0)
			rays.set_meta(&"short", true)
			n.tracks.append(func(age: float, _d: float) -> void:
				rays.set_instance_shader_parameter(&"fade", clampf(1.0 - age / 0.35, 0.0, 1.0)))
			rays.set_meta(&"own_fade", true)
			VfxParticles.add(n, &"shards", element, k, R * 0.3, 1.3 + tier * 0.2, true)
			VfxParticles.add(n, &"glyphs", element, k, R * 0.6, 1.2, true)
		&"gravedad":
			var lens := Lib.part(n, &"sphere", Lib.mat("distort", {&"mode": 1}), element, Vector3.ONE * R)
			var heart := orb(n, element, R * 0.28, 2.6)
			var rings: Array[MeshInstance3D] = []
			for i in 3:
				var ring := Lib.part(n, &"torus", Lib.mat("orb", {&"mode": 2}), element, Vector3.ONE * R, Vector3.ZERO, {&"boost": 1.5})
				ring.rotation = Vector3(0.25 * i, 0.0, 0.3 - 0.3 * i)
				rings.append(ring)
			n.tracks.append(func(age: float, _d: float) -> void:
				var t := clampf(age / 0.7, 0.0, 1.0)
				lens.scale = Vector3.ONE * R * (1.0 - 0.7 * t * t)
				heart.scale = Vector3.ONE * R * (0.32 - 0.22 * t)
				heart.visible = t < 0.95
				lens.visible = t < 0.95
				for i in rings.size():
					var p := fposmod(1.0 - age * 1.7 - i * 0.33, 1.0)
					rings[i].scale = Vector3(1.0, 0.5, 1.0) * R * (0.15 + 1.25 * p)
					rings[i].visible = age < 0.85)
			VfxParticles.add(n, &"inward", element, k, R * 1.3, 1.6, true)
			VfxParticles.add(n, &"debris", element, k, R * 0.4, 1.0 + tier * 0.2, true)

## Gear bursts without a rune behind: poison cloud, blood spray, thorns.
static func cloud(n: VfxNode, element: StringName, R: float) -> void:
	var k := sqrt(maxf(R, 0.3))
	n.glow(Lib.pal(element)[1], 2.6, R * 2.0 + 1.5, Vector3(0, 0.4, 0), 0.8)
	var ring := decal(n, 9, element, R, Vector3(0, -0.5, 0))
	n.tracks.append(func(age: float, _d: float) -> void:
		var r := R * (0.2 + 0.8 * (1.0 - pow(1.0 - clampf(age / 0.35, 0.0, 1.0), 3.0)))
		ring.scale = Vector3(r, 0.45, r))
	match element:
		&"veneno":
			VfxParticles.add(n, &"puff", element, k * 0.75, R * 0.4, 2.0, true, Vector3(0, 0.3, 0), {"cols": ["gas", "gas", "gas"], "alpha": 0.5, "flat": 0.6, "life": 1.5})
			VfxParticles.add(n, &"mist", element, k * 0.55, R * 0.6, 1.8, true, Vector3.ZERO, {"flat": 0.25, "vel": Vector2(0.4, 1.2), "cols": ["gas", "gas", "gas"], "alpha": 0.4})
			VfxParticles.add(n, &"motes", element, k, R * 0.6, 2.0, true)
		&"sangre":
			VfxParticles.add(n, &"sparks", element, k * 0.8, R * 0.1, 1.4, true, Vector3.ZERO, {"add": false, "boost": 1.0, "cols": ["mid", "mid", "dark"]})
			VfxParticles.add(n, &"debris", element, k * 0.45, R * 0.1, 1.8, true, Vector3.ZERO, {"spread": 120.0, "cols": ["mid", "dark", "dark"]}) # gotas
			VfxParticles.add(n, &"puff", element, k * 0.35, R * 0.15, 1.0, true, Vector3.ZERO, {"cols": ["gas", "dark", "dark"], "alpha": 0.55})
		_:
			for i in 16:
				var a := TAU * i / 16.0
				var out := Vector3(cos(a), 0.0, sin(a))
				var thorn := Lib.part(n, &"shard", Lib.mat("orb", {&"mode": 5}), element)
				thorn.set_instance_shader_parameter(&"boost", 0.5)
				thorn.transform = Transform3D(aim(out + Vector3.UP * rf(0.4, 1.2)) * Basis.from_scale(Vector3(0.05, rf(0.5, 1.1), 0.05) * k), out * R * rf(0.35, 0.9) + Vector3(0, -0.6, 0))
				extrude(n, thorn, i * 0.008, 0.16)
			VfxParticles.add(n, &"debris", element, k * 0.6, R * 0.5, 1.6, true, Vector3.ZERO, {"cols": ["gas", "gas", "gas"]}) # hojas

## Mark left on the floor by a burst; lives on its own.
static func ground_mark(n: VfxNode, element: StringName, R: float) -> void:
	var mode: int = {&"fuego": 0, &"hielo": 1, &"electricidad": 2, &"oscuridad": 3, &"arcano": 4, &"gravedad": 2, &"sangre":9, &"zarza":9, &"veneno":9}.get(element, 2)
	var d := decal(n, mode, element, R)
	n.tracks.append(func(age: float, _d: float) -> void:
		d.set_instance_shader_parameter(&"grow", clampf(age / (0.5 if mode == 1 else 0.18), 0.0, 1.0))
		d.set_instance_shader_parameter(&"heat", clampf(1.0 - age / (0.8 if element == &"electricidad" else 3.5), 0.0, 1.0)))

# ---------------- ground zone ----------------

## Persistent field of radius `R`; grows in, loops until released.
static func zone(n: VfxNode, element: StringName, R: float, tier: int) -> void:
	var k := 1.0 + 0.1 * tier
	var mode: int = {&"fuego": 0, &"hielo": 1, &"electricidad": 2, &"oscuridad": 3, &"arcano": 4, &"gravedad": 5}.get(element, 9)
	var base := decal(n, mode, element, R)
	var edge := decal(n, 9, element, R * 1.04, Vector3(0, 0.02, 0))
	n.tracks.append(func(age: float, _d: float) -> void:
		var g := clampf(age / 0.45, 0.0, 1.0)
		base.set_instance_shader_parameter(&"grow", g)
		edge.set_instance_shader_parameter(&"grow", g)
		base.set_instance_shader_parameter(&"heat", 0.75))
	n.glow(Lib.pal(element)[1], 1.6 + 0.4 * tier, R * 2.0 + 1.0, Vector3(0, 0.8, 0), 0.0, 0.18 if element != &"arcano" else 0.0)
	var count := clampi(int(R * R * (1.6 + 0.3 * tier)), 8, 44)
	match element:
		&"fuego":
			var grow := Node3D.new()
			n.add_child(grow)
			for i in count:
				var a := i * 2.39996
				var rad := sqrt((i + 0.5) / count) * R * 0.9
				var p := Vector3(cos(a) * rad, -0.05, sin(a) * rad)
				var h := rf(0.45, 1.0) * (1.35 - rad / R * 0.6) * k
				flame(grow, element, p, Vector3(rf(-0.12, 0.12), 1, rf(-0.12, 0.12)), h * rf(0.2, 0.32), h, 1.7)
			n.tracks.append(func(age: float, _d: float) -> void:
				grow.scale = Vector3(1.0, clampf(age / 0.4, 0.05, 1.0), 1.0))
			VfxParticles.add(n, &"embers", element, k, R * 0.75, R * 0.6, false, Vector3(0, 0.3, 0), {"flat": 0.2, "vel": Vector2(0.6, 2.2), "spread": 25.0})
			VfxParticles.add(n, &"smoke", element, R * 0.35, R * 0.6, 0.8, false, Vector3(0, 1.1, 0), {"flat": 0.2, "alpha": 0.5})
			if tier >= 3:
				Lib.part(n, &"sphere", Lib.mat("distort", {&"mode": 2}), element, Vector3(R, 1.8, R), Vector3(0, 0.8, 0))
		&"hielo":
			for i in count:
				var a := i * 2.39996
				var rim := i % 3 != 0
				var rad := R * (rf(0.72, 0.95) if rim else rf(0.15, 0.6))
				var p := Vector3(cos(a) * rad, -0.05, sin(a) * rad)
				var out := Vector3(p.x, 0, p.z).normalized()
				var h := (rf(0.6, 1.25) if rim else rf(0.3, 0.7)) * k
				var s := shard(n, p, Vector3.UP + out * rf(0.15, 0.55), h * rf(0.14, 0.22), h)
				extrude(n, s, rad / R * 0.25 + rf(0.0, 0.08))
			VfxParticles.add(n, &"mist", element, R * 0.45, R * 0.85, R * 0.55, false, Vector3(0, 0.2, 0))
			VfxParticles.add(n, &"glints", element, k, R * 0.9, R * 0.7, false, Vector3(0, 0.6, 0), {"flat": 0.4})
		&"electricidad":
			var posts := 4 + tier
			var rng := RandomNumberGenerator.new()
			rng.seed = _rng.randi()
			bolts(n, element, 1.4, func(_age: float) -> Array:
				var out: Array = []
				for i in posts:
					var a := rng.randf() * TAU
					var p := Vector3(cos(a), 0, sin(a)) * R * sqrt(rng.randf()) * 0.95
					var b := a + rng.randf_range(0.6, 2.4)
					out.append([p + Vector3(0, 0.05, 0), Vector3(cos(b), 0, sin(b)) * R * rng.randf_range(0.3, 0.95) + Vector3(0, 0.08, 0), 0.07 * k])
				for i in 1 + tier / 2:
					var p := Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.7, 0.7)) * R
					out.append([p + Vector3(rng.randf_range(-0.4, 0.4), 2.2 * k, rng.randf_range(-0.4, 0.4)), p, 0.13 * k])
				return out, 22.0, 1)
			VfxParticles.floor_collider(n, 0.0, R)
			VfxParticles.add(n, &"sparks", element, k, R * 0.8, R * 0.5, false, Vector3(0, 0.15, 0), {"flat": 0.05, "explosive": 0.0, "vel": Vector2(1.5, 4.5), "spread": 60.0})
			VfxParticles.add(n, &"motes", element, k, R * 0.85, R * 0.5, false, Vector3(0, 0.3, 0), {"flat": 0.1})
		&"oscuridad":
			var arms := clampi(int(R * 3.0) + tier, 6, 18)
			var roots: Array[Vector3] = []
			for i in arms:
				var a := i * 2.39996
				roots.append(Vector3(cos(a), 0, sin(a)) * R * rf(0.55, 0.95))
			strands(n, element, arms, 0.22 * k, func(i: int, t: float, age: float) -> Vector3:
				var p := roots[i]
				var rise := clampf(age * 2.0, 0.1, 1.0) * (1.0 + 0.6 * sin(i * 3.7)) * k
				var curl := t * t * 2.6 + age * 1.7 + i
				var inward := p * (1.0 - t * t * 0.55)
				return inward + Vector3(sin(curl) * t * 0.35, sin(t * 2.2) * rise * 1.2, cos(curl) * t * 0.35))
			VfxParticles.add(n, &"dark_smoke", element, R * 0.5, R * 0.8, R * 0.7, false, Vector3(0, 0.3, 0), {"flat": 0.2, "radial": -0.8, "swirl": 1.5})
			VfxParticles.add(n, &"motes", element, k, R * 0.8, R * 0.5, false, Vector3(0, 0.2, 0), {"flat": 0.1})
			for i in 2 + tier / 2:
				var a := TAU * i / (2.0 + tier / 2) + 0.7
				var wisp := Node3D.new()
				wisp.position = Vector3(cos(a) * R * 0.45, 1.0 + 0.25 * i, sin(a) * R * 0.45)
				n.add_child(wisp)
				orb(wisp, element, 0.16 * k, 2.2)
				for x: float in [-0.06, 0.06]:
					flare(wisp, element, 0.07 * k, 3.0, 0.0, Vector3(x, 0.02, 0.19) * k)
		&"arcano":
			var glyph_ring := Node3D.new()
			n.add_child(glyph_ring)
			for i in 6 + tier:
				var a := TAU * i / (6.0 + tier)
				var s := sigil(glyph_ring, element, 0.26 * k, Vector3(cos(a), 0, sin(a)) * R * 0.92 + Vector3(0, 0.7, 0))
				s.rotation.y = -a + PI * 0.5
			spin(n, glyph_ring, Vector3.UP, 0.5)
			var floating := Node3D.new()
			n.add_child(floating)
			for i in 5 + tier:
				var a := TAU * i / (5.0 + tier)
				var mi := Lib.part(floating, &"shard", Lib.mat("orb", {&"mode": 3}), element,
					Vector3(0.09, 0.42, 0.09) * k, Vector3(cos(a) * R * 0.55, rf(0.5, 1.4), sin(a) * R * 0.55))
				mi.rotation = Vector3(rf(-0.3, 0.3), a, rf(-0.3, 0.3))
			spin(n, floating, Vector3.UP, -0.9)
			var rays := VfxRibbon.new(element, {&"core": 0.18, &"tail": 1.0, &"flow": 0.2})
			n.add_child(rays)
			for i in 8 + tier * 2:
				var a := i * 2.39996
				var p := Vector3(cos(a), 0, sin(a)) * R * rf(0.3, 0.9)
				rays.add(PackedVector3Array([p, p + Vector3(0, rf(1.0, 2.4) * k, 0)]), 0.07)
			var top := sigil(n, element, R * 0.45, Vector3(0, 2.3 * k, 0))
			top.rotation.x = PI * 0.5
			spin(n, top, Vector3.UP, 1.2)
			VfxParticles.add(n, &"glyphs", element, k, R * 0.8, 1.2, false, Vector3(0, 0.2, 0), {"flat": 0.1})
		&"gravedad":
			var well := Node3D.new()
			well.position.y = 1.1
			n.add_child(well)
			orb(well, element, 0.26 * k, 2.6)
			Lib.part(well, &"sphere", Lib.mat("distort", {&"mode": 1}), element, Vector3.ONE * minf(R * 0.5, 1.6))
			var belt := Node3D.new()
			well.add_child(belt)
			for i in 10 + tier * 2:
				var a := i * 2.39996
				rock(belt, element, rf(0.07, 0.19) * k, Vector3(cos(a) * R * rf(0.35, 0.8), rf(-0.7, 0.6), sin(a) * R * rf(0.35, 0.8)), 1.3)
			spin(n, belt, Vector3.UP, 1.6)
			var rings: Array[MeshInstance3D] = []
			for i in 3:
				var ring := Lib.part(n, &"torus", Lib.mat("orb", {&"mode": 2}), element, Vector3.ONE * R, Vector3.ZERO, {&"boost": 1.3})
				rings.append(ring)
			n.tracks.append(func(age: float, _d: float) -> void:
				for i in rings.size():
					var p := fposmod(1.0 - age * 0.7 - i / 3.0, 1.0)
					rings[i].position.y = 0.08 + (1.0 - p) * 1.0
					rings[i].scale = Vector3(1.0, 0.35, 1.0) * R * (0.12 + 0.9 * p))
			VfxParticles.add(n, &"inward", element, k, R, R * 0.5, false, Vector3(0, 0.5, 0), {"flat": 0.35, "swirl": 4.0})

# ---------------- wall ----------------

## Wall of the element itself: size = (length, height, thickness), base at y=0.
static func wall(n: VfxNode, element: StringName, size: Vector3, tier: int) -> void:
	var L := size.x
	var H := size.y * (1.0 + 0.05 * tier)
	var base := decal(n, {&"fuego": 0, &"hielo": 1, &"electricidad": 2, &"oscuridad": 3, &"gravedad": 2}.get(element, 3), element, 1.0)
	base.scale = Vector3(L * 0.56, 0.45, size.z * 1.3)
	n.glow(Lib.pal(element)[1], 2.0 + 0.3 * tier, L, Vector3(0, H * 0.6, 0), 0.0, 0.15)
	var cols := int(L * 2.4)
	match element:
		&"fuego":
			var grow := Node3D.new()
			n.add_child(grow)
			for i in cols * 2:
				var x := (float(i / 2) / (cols - 1) - 0.5) * L * 0.96 + rf(-0.12, 0.12)
				var back := i % 2 == 0
				flame(grow, element, Vector3(x, -0.1, rf(-0.2, 0.2) * size.z), Vector3(rf(-0.1, 0.1), 1, rf(-0.08, 0.08)),
					rf(0.28, 0.42), H * (rf(0.8, 1.15) if back else rf(0.4, 0.65)), 1.5 if back else 2.0)
			n.tracks.append(func(age: float, _d: float) -> void:
				grow.scale = Vector3(1.0, clampf(age / 0.35, 0.05, 1.0), 1.0))
			VfxParticles.add(n, &"embers", element, 1.2, L * 0.45, 1.4, false, Vector3(0, H * 0.6, 0), {"flat": 0.12})
			VfxParticles.add(n, &"smoke", element, 1.0, L * 0.4, 1.0, false, Vector3(0, H, 0), {"flat": 0.1, "alpha": 0.55})
		&"hielo":
			for i in cols * 2:
				var x := (float(i / 2) / (cols - 1) - 0.5) * L * 0.96 + rf(-0.1, 0.1)
				var tall := i % 2 == 0
				var h := H * (rf(0.8, 1.15) if tall else rf(0.35, 0.65))
				var s := shard(n, Vector3(x, -0.08, rf(-0.25, 0.25) * size.z), Vector3(rf(-0.25, 0.25), 1, rf(-0.2, 0.2) + (0.0 if tall else signf(rf(-1, 1)) * 0.4)), rf(0.22, 0.34), h)
				extrude(n, s, absf(x) / L * 0.45)
			VfxParticles.add(n, &"mist", element, 1.3, L * 0.45, 1.5, false, Vector3(0, 0.2, 0), {"flat": 0.1})
			VfxParticles.add(n, &"glints", element, 1.2, L * 0.45, 1.5, false, Vector3(0, H * 0.5, 0), {"flat": 0.5})
		&"electricidad":
			var rng := RandomNumberGenerator.new()
			rng.seed = 3
			bolts(n, element, 1.4, func(_age: float) -> Array:
				var out: Array = []
				for i in 5:
					var x := (i / 4.0 - 0.5) * L
					out.append([Vector3(x, 0, 0), Vector3(x + rng.randf_range(-0.2, 0.2), H, 0), 0.1])
				for i in 6:
					var x := rng.randf_range(-0.5, 0.25) * L
					out.append([Vector3(x, rng.randf() * H, 0), Vector3(x + L * 0.25, rng.randf() * H, 0), 0.06])
				return out, 22.0, 1)
			VfxParticles.add(n, &"sparks", element, 1.0, L * 0.4, 1.0, false, Vector3(0, H * 0.4, 0), {"flat": 0.3, "explosive": 0.0})
		&"gravedad":
			for i in 3:
				Lib.part(n, &"sphere", Lib.mat("distort", {&"mode": 1}), element, Vector3(L * 0.2, H * 0.55, size.z * 0.5), Vector3((i - 1) * L * 0.33, H * 0.5, 0))
			var rocks: Array[MeshInstance3D] = []
			for i in cols * 3:
				var mi := rock(n, element, rf(0.1, 0.34), Vector3(rf(-0.5, 0.5) * L, rf(0.1, 1.0) * H, rf(-0.3, 0.3) * size.z), 1.3)
				rocks.append(mi)
			n.tracks.append(func(age: float, delta: float) -> void:
				for i in rocks.size():
					rocks[i].position.y += sin(age * 2.0 + i * 1.7) * delta * 0.25
					rocks[i].rotate_y(delta * (0.5 + 0.1 * (i % 5))))
			strands(n, element, 7, 0.14, func(i: int, t: float, age: float) -> Vector3:
				return Vector3((t - 0.5) * L, H * (i + 0.5) / 7.0 + sin(t * 7.0 + age * 3.0 + i) * 0.16, sin(t * 11.0 - age * 2.0 + i * 2.0) * 0.18), {&"flow": 0.3})
		&"oscuridad":
			strands(n, element, cols, 0.45, func(i: int, t: float, age: float) -> Vector3:
				var x := (float(i) / (cols - 1) - 0.5) * L * 0.95
				return Vector3(x + sin(t * 4.0 - age * 2.0 + i) * 0.3 * t, t * H * (0.8 + 0.3 * sin(i * 4.3)), cos(t * 5.0 - age * 2.5 + i * 2.0) * 0.25 * t))
			VfxParticles.add(n, &"dark_smoke", element, 1.8, L * 0.45, 2.0, false, Vector3(0, H * 0.45, 0), {"flat": 0.35, "radial": 0.0})
		_:
			for i in 4:
				var s := sigil(n, element, H * 0.42, Vector3((i / 3.0 - 0.5) * (L - H * 0.8), H * 0.52, 0))
				spin(n, s, Vector3.BACK, 0.8 if i % 2 == 0 else -0.8)
			for i in cols:
				var x := (float(i) / (cols - 1) - 0.5) * L
				var mi := Lib.part(n, &"shard", Lib.mat("orb", {&"mode": 3}), element, Vector3(0.12, rf(0.5, 1.0), 0.12), Vector3(x, 0, 0))
				extrude(n, mi, absf(x) / L * 0.4)
			VfxParticles.add(n, &"glyphs", element, 1.2, L * 0.45, 1.5, false, Vector3(0, H * 0.5, 0), {"flat": 0.3})

static func paint_body(g: GeometryInstance3D, element: StringName, body: float) -> void:
	Lib.paint(g, element, {&"body": body})
