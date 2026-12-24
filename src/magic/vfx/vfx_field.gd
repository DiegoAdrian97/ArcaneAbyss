class_name VfxField
extends RefCounted
## Zonas, detonaciones y roturas de escudo: cada elemento con su silueta.
## El radio de juego se lee siempre en el piso (anillo de borde).

const CURA: Array[Color] = [Color("eaffe8"), Color("5dff8a"), Color("0c4a1e")]
const FALL := Vector3(0.45, -1.0, 0.15)

static var _band: TorusMesh

## Anillo grueso (disco de acreción); el torus de VfxLib es un filo.
static func _band_mesh() -> TorusMesh:
	if _band == null:
		_band = TorusMesh.new()
		_band.inner_radius = 0.72
		_band.outer_radius = 1.0
		_band.rings = 40
		_band.ring_segments = 8
	return _band

static func circle(radius: float, y := 0.0, jitter := 0.0, steps := 48) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for i in steps + 1:
		var a := TAU * i / steps
		var r := radius + (jitter if i % 2 == 0 else -jitter) * (0.4 + 0.6 * absf(sin(i * 7.3)))
		pts.append(Vector3(cos(a) * r, y, sin(a) * r))
	return pts

static func _ring(parent: Node3D, element: StringName, radius: float, width: float, y: float, jitter := 0.0, flow := 0.25) -> VfxRibbon:
	var r := VfxRibbon.new(element, {&"core": 0.25, &"flow": flow})
	parent.add_child(r)
	r.add(circle(radius, y, jitter), width)
	return r

static func _tint(g: GeometryInstance3D, cols: Array[Color]) -> void:
	g.set_instance_shader_parameter(&"col_core", cols[0])
	g.set_instance_shader_parameter(&"col_mid", cols[1])
	g.set_instance_shader_parameter(&"col_dark", cols[2])

static func _hide_from_fade(mi: GeometryInstance3D, value: float) -> void:
	mi.set_meta(&"own_fade", true)
	mi.set_instance_shader_parameter(&"fade", value)

# ---------------- zonas ----------------

static func zone(n: VfxNode, element: StringName, modifier: StringName, R: float, tier: int, tick: float) -> void:
	var k := 1.0 + 0.08 * tier
	var calm := modifier == &"absorcion"
	var v := 0.4 if calm else 1.0
	_ring(n, element, R, 0.11, 0.06, R * 0.045 if element == &"electricidad" else 0.0, 0.6 if element == &"fuego" else 0.2)
	if modifier == &"persistencia":
		_ring(n, element, R * 0.86, 0.06, 0.05)
	var body := Node3D.new()
	n.add_child(body)
	n.tracks.append(func(age: float, _d: float) -> void:
		body.scale = Vector3(1.0, clampf(age / 0.35, 0.05, 1.0) * (0.75 if calm else 1.0), 1.0))
	match element:
		&"fuego":
			_fire(n, body, element, R, tier, k, v)
		&"hielo":
			_blizzard(n, body, element, R, tier, k, v)
		&"electricidad":
			_storm(n, body, element, R, tier, k, v)
		&"oscuridad":
			_pit(n, body, element, R, tier, k, v)
		&"gravedad":
			black_hole(n, body, R, tier, v)
		_:
			_obelisks(n, body, element, R, k, v)
	if calm:
		_heal(n, R, k)
	elif modifier == &"encadenamiento":
		_links(n, element, R, k, maxf(tick, 0.5) if tick > 0.0 else 1.0)
	n.glow(VfxLib.pal(element)[1], 1.6 + 0.4 * tier, R * 2.0 + 1.0, Vector3(0, 1.0, 0), 0.0, 0.0 if calm else 0.15)

## Torbellino central y géiseres que revientan alternados en el borde.
static func _fire(n: VfxNode, body: Node3D, element: StringName, R: float, tier: int, k: float, v: float) -> void:
	var H := 3.1 + 0.12 * tier
	var wide := minf(R * 0.45, 1.1)
	VfxElements.decal(n, 0, element, R * 0.55)
	var funnel := Node3D.new()
	body.add_child(funnel)
	for i in 16:
		var t := (i + 0.5) / 16.0
		var a := i * 2.4
		var out := Vector3(cos(a), 0, sin(a))
		var pos := out * lerpf(0.12, wide, t) + Vector3(0, t * H * 0.85, 0)
		VfxElements.flame(funnel, element, pos, Vector3(-out.z, 0.55, out.x), 0.17 + 0.2 * t, 0.75 + 0.6 * t, 1.8)
	VfxElements.spin(n, funnel, Vector3.UP, -7.0 * v)
	VfxElements.strands(n, element, 3, 0.11, func(i: int, t: float, age: float) -> Vector3:
		var a := TAU * i / 3.0 + t * 7.0 + age * 8.0 * v
		var r := lerpf(0.1, wide * 1.15, t)
		return Vector3(cos(a) * r, t * H * clampf(age * 3.0, 0.1, 1.0) * (0.75 if v < 1.0 else 1.0), sin(a) * r), {&"flow": 0.45})
	var vents: Array[Node3D] = []
	var count := 6 if tier < 4 else 8
	for i in count:
		var a := TAU * i / count
		var vent := Node3D.new()
		vent.position = Vector3(cos(a), 0, sin(a)) * R * 0.93
		body.add_child(vent)
		VfxElements.flame(vent, element, Vector3.ZERO, Vector3.UP, 0.22 * k, 1.7 * k, 2.0)
		for side: float in [-1.0, 1.0]:
			VfxElements.flame(vent, element, Vector3(-sin(a), 0, cos(a)) * side * 0.2, Vector3(-sin(a) * side * 0.4, 1, cos(a) * side * 0.4), 0.13 * k, 0.8 * k, 2.0)
		vents.append(vent)
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in vents.size():
			var f := fposmod(age * 0.9 * v + (i % 2) * 0.5, 1.0)
			var up := sqrt(maxf(sin(f * TAU), 0.0))
			vents[i].scale = Vector3(1.0, 0.18 + (0.3 if v < 1.0 else 1.0) * up, 1.0))
	VfxParticles.add(n, &"embers", element, k, R * 0.6, R * 0.6, false, Vector3(0, 0.8, 0), {"vel": Vector2(1.0, 3.0) * v, "spread": 25.0})

## Ventisca: lanzas inclinadas que caen y se clavan, viento en bandas y cristales en el borde.
static func _blizzard(n: VfxNode, body: Node3D, element: StringName, R: float, tier: int, k: float, v: float) -> void:
	var dir := FALL.normalized()
	var spears: Array[MeshInstance3D] = []
	var spots: Array[Vector3] = []
	var count := 11 + tier
	var length := 1.15 * k
	for i in count:
		var a := i * 2.39996
		spots.append(Vector3(cos(a), 0, sin(a)) * R * 0.86 * sqrt((i + 0.5) / count))
		spears.append(VfxElements.shard(body, spots[i], dir, 0.11 * k, length))
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in spears.size():
			var f := fposmod(age * 0.65 * v + i * 0.618 + 0.3, 1.0)
			var high := maxf(0.0, 1.0 - f / 0.3) * 3.8
			spears[i].position = spots[i] - dir * (length * 0.82 + high)
			spears[i].visible = f < 0.9)
	var rim := 12 + tier
	for i in rim:
		var a := TAU * i / rim
		var p := Vector3(cos(a), 0, sin(a))
		var s := VfxElements.shard(body, p * R * 0.97, Vector3.UP + p * 0.45, 0.09 * k, (0.5 if i % 2 == 0 else 0.28) * k)
		VfxElements.extrude(n, s, VfxElements.rf(0.0, 0.15))
	VfxElements.strands(n, element, 6, 0.06, func(i: int, t: float, age: float) -> Vector3:
		var a := TAU * i / 6.0 + t * 2.2 - age * 3.4 * v
		var r := R * (0.45 + 0.45 * fposmod(i * 0.37, 1.0))
		return Vector3(cos(a) * r, 0.35 + i * 0.44 + t * 0.35, sin(a) * r), {&"flow": 0.2})
	VfxParticles.add(n, &"motes", element, 0.9 * k, R * 0.9, R * 2.2, false, Vector3(0, 1.6, 0), {"flat": 0.8, "grav": -1.6 * v, "orbit": 0.45 * v, "vel": Vector2(0.1, 0.5)})
	VfxParticles.add(n, &"mist", element, R * 0.4, R * 0.85, R * 0.35, false, Vector3(0, 0.25, 0))

## Nubarrón a 4 m con rayos que caen en puntos distintos; en el piso solo quemaduras.
static func _storm(n: VfxNode, body: Node3D, element: StringName, R: float, tier: int, k: float, v: float) -> void:
	var H := 3.9
	var cloud := Node3D.new()
	cloud.position.y = H
	n.add_child(cloud)
	for i in 10:
		var a := i * 2.39996
		var rad := R * 0.75 * sqrt(i / 10.0)
		var size := R * VfxElements.rf(0.3, 0.46)
		var puff := VfxElements.orb(cloud, &"oscuridad", size, 0.55, Vector3(cos(a) * rad, VfxElements.rf(-0.15, 0.25), sin(a) * rad))
		puff.scale = Vector3(size, size * 0.55, size)
		puff.set_instance_shader_parameter(&"col_mid", Color("4a3a86"))
	VfxElements.spin(n, cloud, Vector3.UP, 0.25)
	var count := 1 if v < 1.0 else 2 + tier / 3
	var period := 0.34 / v
	var burns: Array[MeshInstance3D] = []
	for i in count:
		burns.append(VfxElements.decal(n, 2, element, minf(R * 0.45, 1.1)))
	var rng := RandomNumberGenerator.new()
	var spot := func(i: int, turn: int) -> Vector3:
		rng.seed = turn * 31 + i * 7 + 3
		var a := rng.randf() * TAU
		return Vector3(cos(a), 0, sin(a)) * R * sqrt(rng.randf_range(0.05, 0.9))
	VfxElements.bolts(n, element, 0.9, func(age: float) -> Array:
		var out: Array = []
		for i in count:
			var f := age / period + float(i) / count
			if fposmod(f, 1.0) < 0.75:
				var p: Vector3 = spot.call(i, int(f))
				out.append([p * 0.35 + Vector3(0, H - 0.2, 0), p, 0.17 * k * (0.5 if v < 1.0 else 1.0)])
		# Chispazo dentro de la nube: nunca queda muerta.
		var a := floorf(age * 8.0) * 2.1
		out.append([Vector3(cos(a), 0, sin(a)) * R * 0.6 + Vector3(0, H - 0.25, 0), Vector3(cos(a + 2.4), 0, sin(a + 2.4)) * R * 0.6 + Vector3(0, H - 0.25, 0), 0.06])
		return out, 20.0, 1)
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in burns.size():
			var f := age / period + float(i) / count
			var p: Vector3 = spot.call(i, int(f))
			burns[i].position = p
			burns[i].set_instance_shader_parameter(&"heat", 1.0 - fposmod(f, 1.0)))
	VfxParticles.floor_collider(n, 0.0, R)
	VfxParticles.add(n, &"sparks", element, k, R * 0.8, R * 0.4, false, Vector3(0, 0.15, 0), {"flat": 0.05, "explosive": 0.0, "vel": Vector2(1.5, 4.0) * v, "spread": 60.0})

## Pozo negro con brazos y manos que se estiran, y ojos adentro.
static func _pit(n: VfxNode, body: Node3D, element: StringName, R: float, tier: int, k: float, v: float) -> void:
	VfxElements.decal(n, 3, element, R)
	var hole := VfxElements.orb(n, element, 1.0, 1.1, Vector3(0, 0.03, 0))
	hole.scale = Vector3(R * 0.72, 0.05, R * 0.72)
	var skin := VfxLib.mat("spectral")
	var count := 5 if tier < 4 else 6
	var arms: Array[Node3D] = []
	for i in count:
		var a := TAU * i / count + 0.3
		var arm := Node3D.new()
		arm.position = Vector3(cos(a), 0, sin(a)) * R * (0.66 if i % 2 == 0 else 0.4)
		body.add_child(arm)
		# Los dedos miran al centro del pozo.
		var turn := Node3D.new()
		turn.rotation.y = atan2(-arm.position.x, -arm.position.z)
		arm.add_child(turn)
		var L := (1.05 if i % 2 == 0 else 1.35) * k
		var elbow := Vector3(0.16, 0.62, -0.18) * L
		var wrist := Vector3(0.0, 1.15, 0.06) * L
		var palm := wrist + Vector3(0, 0.13, 0.05) * L
		var meshes: Array[MeshInstance3D] = [
			VfxWorld._tube(turn, skin, element, Vector3.ZERO, elbow, 0.11 * k),
			VfxWorld._tube(turn, skin, element, elbow, wrist, 0.075 * k),
			VfxWorld._tube(turn, skin, element, wrist, palm, 0.1 * k)]
		for f in 3:
			var x := (f - 1) * 0.19
			meshes.append(VfxWorld._tube(turn, skin, element, palm, palm + Vector3(x, 0.3 - absf(x) * 0.3, 0.13) * L, 0.038 * k))
		for mi: MeshInstance3D in meshes:
			mi.set_instance_shader_parameter(&"body", 0.92)
		arms.append(arm)
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in arms.size():
			var t := age * v * 2.6 + i * 2.1
			arms[i].scale = Vector3(1.0, 0.7 + 0.3 * sin(t), 1.0)
			arms[i].rotation = Vector3(sin(t * 0.7) * 0.22, 0.0, cos(t * 0.9) * 0.22))
	var eyes: Array[Node3D] = []
	for i in 3:
		var a := i * 2.3 + 1.0
		var pair := Node3D.new()
		pair.position = Vector3(cos(a), 0, sin(a)) * R * 0.22 + Vector3(0, 0.14, 0)
		n.add_child(pair)
		for x: float in [-0.1, 0.1]:
			VfxElements.flare(pair, element, 0.11 * k, 3.2, 0.0, Vector3(x, 0, 0))
		eyes.append(pair)
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in eyes.size():
			eyes[i].visible = fposmod(age * 0.6 + i * 0.37, 1.0) < 0.82)
	VfxParticles.add(n, &"dark_smoke", element, R * 0.45, R * 0.8, R * 0.6, false, Vector3(0, 0.15, 0), {"flat": 0.1, "radial": -0.8, "swirl": 1.5})

## Seis obeliscos flotantes en el borde que se pasan haces en estrella.
static func _obelisks(n: VfxNode, body: Node3D, element: StringName, R: float, k: float, v: float) -> void:
	var star := Node3D.new()
	body.add_child(star)
	var H := 1.3
	var mat := VfxLib.mat("orb", {&"mode": 3})
	var at: Array[Vector3] = []
	for i in 6:
		var a := TAU * i / 6.0
		var p := Vector3(cos(a) * R, H, sin(a) * R)
		at.append(p)
		for half: Array in [[1.0, 0.95], [-1.0, 0.45]]:
			var mi := VfxLib.part(star, &"shard", mat, element)
			mi.transform = Transform3D(VfxElements.aim(Vector3.UP * half[0]) * Basis.from_scale(Vector3(0.15, half[1], 0.15) * k), p)
	var beams := VfxRibbon.new(element, {&"core": 0.25, &"flow": 0.15})
	star.add_child(beams)
	for i in 6:
		beams.add(PackedVector3Array([at[i], at[(i + 2) % 6]]), 0.08)
		# Proyección en el piso: se lee la estrella también desde arriba.
		beams.add(PackedVector3Array([at[i] * Vector3(1, 0, 1) + Vector3(0, 0.05, 0), at[(i + 2) % 6] * Vector3(1, 0, 1) + Vector3(0, 0.05, 0)]), 0.05)
	var beads: Array[MeshInstance3D] = []
	for i in 6:
		beads.append(VfxElements.flare(star, element, 0.2 * k, 2.6, 1.0))
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in beads.size():
			beads[i].position = at[i].lerp(at[(i + 2) % 6], fposmod(age * 1.3 * v + i * 0.21, 1.0)))
	VfxElements.spin(n, star, Vector3.UP, 0.4 * v)
	VfxParticles.add(n, &"glyphs", element, k, R * 0.8, 1.0, false, Vector3(0, 0.2, 0), {"flat": 0.1})

## Agujero negro suspendido con disco de acreción; polvo y piedras suben.
static func black_hole(n: VfxNode, body: Node3D, R: float, tier: int, v := 1.0) -> void:
	var element := &"gravedad"
	var k := 1.0 + 0.08 * tier
	var H := 2.2
	var well := Node3D.new()
	well.position.y = H
	n.add_child(well)
	VfxLib.part(well, &"sphere", VfxLib.mat("distort", {&"mode": 1}), element, Vector3.ONE * 1.25 * k)
	VfxLib.part(well, &"sphere", VfxLib.mat("orb", {&"mode": 4}), element, Vector3.ONE * 0.46 * k, Vector3.ZERO, {&"col_mid": Color("1a1a70")})
	var disk := Node3D.new()
	disk.rotation = Vector3(0.3, 0.0, 0.2)
	well.add_child(disk)
	for band: Array in [[0.82, 2.6], [1.25, 1.1]]:
		var mi := VfxLib.part(disk, &"torus", VfxLib.mat("orb", {&"mode": 2}), element,
			Vector3(1.0, 0.16, 1.0) * float(band[0]) * k, Vector3.ZERO, {&"boost": band[1]})
		mi.mesh = _band_mesh()
	VfxElements.strands(n, element, 4, 0.1, func(i: int, t: float, age: float) -> Vector3:
		var a := TAU * i / 4.0 + t * 4.0 + age * 3.0 * v
		var r := lerpf(1.75, 0.45, t) * k
		return Vector3(0, H, 0) + disk.basis * Vector3(cos(a) * r, 0, sin(a) * r), {&"flow": 0.3})
	var rocks: Array[MeshInstance3D] = []
	var count := 14 + tier
	for i in count:
		rocks.append(VfxElements.rock(body, element, VfxElements.rf(0.07, 0.17) * k, Vector3.ZERO, 1.3))
	n.tracks.append(func(age: float, delta: float) -> void:
		for i in rocks.size():
			var f := fposmod(age * 0.42 * v + i * 0.618, 1.0)
			var a := i * 2.39996 + f * f * 4.0
			var r := R * (0.35 + 0.55 * fposmod(i * 0.29, 1.0)) * (1.0 - f * f)
			rocks[i].position = Vector3(cos(a) * r, 0.08 + (H - 0.1) * pow(f, 1.6), sin(a) * r)
			rocks[i].rotate_y(delta * 2.0))
	VfxParticles.add(n, &"motes", element, k, R * 0.85, R, false, Vector3(0, 0.1, 0), {"flat": 0.05, "grav": 1.8 * v, "vel": Vector2(0.1, 0.4), "radial": -1.0})

## Zona de cura: anillo verde interior y cruces que suben.
static func _heal(n: VfxNode, R: float, k: float) -> void:
	_tint(_ring(n, &"fisico", R * 0.91, 0.09, 0.07, 0.0, 0.0), CURA)
	var crosses: Array[VfxRibbon] = []
	var spots: Array[Vector3] = []
	var s := 0.15 * k
	for i in 8:
		var a := i * 2.39996
		spots.append(Vector3(cos(a), 0, sin(a)) * R * (0.35 + 0.5 * fposmod(i * 0.37, 1.0)))
		var c := VfxRibbon.new(&"fisico", {&"core": 0.45, &"flow": 0.0})
		_tint(c, CURA)
		n.add_child(c)
		c.add(PackedVector3Array([Vector3(-s, 0, 0), Vector3(s, 0, 0)]), s * 0.8)
		c.add(PackedVector3Array([Vector3(0, -s, 0), Vector3(0, s, 0)]), s * 0.8)
		crosses.append(c)
	n.tracks.append(func(age: float, _d: float) -> void:
		var cam := n.get_viewport().get_camera_3d() if n.is_inside_tree() else null
		for i in crosses.size():
			var f := fposmod(age * 0.4 + i * 0.618, 1.0)
			crosses[i].position = spots[i] + Vector3(0, 0.15 + f * 2.2, 0)
			# La cruz mira a la cámara para leerse siempre como "+".
			if cam:
				crosses[i].global_basis = cam.global_basis.scaled(Vector3.ONE * clampf(sin(f * PI) * 1.6, 0.05, 1.0)))

## Pulsos encadenados: cadena en el borde, hilos al centro y latido en cada tick.
static func _links(n: VfxNode, element: StringName, R: float, k: float, tick: float) -> void:
	var chain := Node3D.new()
	n.add_child(chain)
	var links := VfxRibbon.new(element, {&"core": 0.35, &"flow": 0.0})
	chain.add_child(links)
	var count := clampi(int(TAU * R / 0.3), 16, 56)
	for i in count:
		var a := TAU * i / count
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x) * TAU * R / count * 0.68
		var other := (Vector3.UP if i % 2 == 0 else out) * 0.12 * k
		var pts := PackedVector3Array()
		for j in 11:
			var b := TAU * j / 10.0
			pts.append(out * R * 0.96 + Vector3(0, 0.45, 0) + side * cos(b) + other * sin(b))
		links.add(pts, 0.05 * k)
	var spokes := VfxRibbon.new(element, {&"core": 0.2, &"flow": 0.3})
	n.add_child(spokes)
	for i in 6:
		var a := TAU * i / 6.0
		var end := Vector3(cos(a) * R * 0.96, 0.45, sin(a) * R * 0.96)
		spokes.add(PackedVector3Array([Vector3(0, 0.9, 0), end * 0.5 + Vector3(0, 0.55, 0), end]), 0.07)
	spokes.set_meta(&"own_fade", true)
	var heart := VfxElements.flare(n, element, 0.4 * k, 2.6, 1.0, Vector3(0, 0.9, 0))
	var wave := _ring(n, element, 1.0, 0.08, 0.12)
	n.tracks.append(func(age: float, delta: float) -> void:
		var f := fposmod(age / tick, 1.0)
		var beat := exp(-f * 6.0)
		chain.rotate_y(delta * 0.5)
		chain.scale = Vector3.ONE * (1.0 - 0.07 * beat)
		heart.scale = Vector3.ONE * 0.4 * k * (0.6 + beat)
		spokes.set_instance_shader_parameter(&"fade", 0.2 + 0.8 * beat)
		var grow := clampf(f * 2.2, 0.05, 1.0)
		wave.scale = Vector3(R * grow, 1.0, R * grow)
		wave.visible = f < 0.45)

# ---------------- detonación ----------------

## Estallido de radio `R`; `gy` = altura del piso relativa al origen.
static func boom(n: VfxNode, element: StringName, R: float, tier: int, gy: float) -> void:
	var k := sqrt(maxf(R, 0.3))
	var base := Node3D.new()
	base.position.y = gy
	n.add_child(base)
	var flash := VfxElements.flare(n, element, R, 1.6, 1.0)
	_hide_from_fade(flash, 1.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf(age / 0.18, 0.0, 1.0)
		flash.scale = Vector3.ONE * R * (0.4 + 0.8 * t)
		flash.set_instance_shader_parameter(&"fade", pow(1.0 - t, 1.5)))
	n.glow(VfxLib.pal(element)[1], 5.5 + 0.9 * tier, R * 3.0 + 2.0, Vector3(0, gy + 0.8, 0), 0.9)
	match element:
		&"fuego":
			_boom_column(n, base, element, R, k)
		&"hielo":
			_boom_crown(n, base, element, R, tier, k)
		&"electricidad":
			_boom_spider(n, base, element, R, tier, k)
		&"oscuridad":
			_boom_implosion(n, element, R, gy, k)
		&"gravedad":
			_boom_crush(n, base, element, R, tier, k)
		_:
			_boom_seal(n, base, element, R, k)

static func _ease(age: float, seconds: float) -> float:
	return 1.0 - pow(1.0 - clampf(age / seconds, 0.0, 1.0), 3.0)

## Columna de fuego.
static func _boom_column(n: VfxNode, base: Node3D, element: StringName, R: float, k: float) -> void:
	var column := Node3D.new()
	base.add_child(column)
	for i in 14:
		var a := i * 2.4
		var t := i / 14.0
		var p := Vector3(cos(a), 0, sin(a)) * R * 0.22 * (1.0 - t * 0.5)
		VfxElements.flame(column, element, p + Vector3(0, t * R * 1.5, 0), Vector3(p.x * 0.3, 1, p.z * 0.3), R * (0.3 - t * 0.12), R * (1.3 - t * 0.4), 2.2)
	var skirt := Node3D.new()
	base.add_child(skirt)
	for i in 10:
		var a := TAU * i / 10.0
		var p := Vector3(cos(a), 0, sin(a))
		VfxElements.flame(skirt, element, p * R * 0.5, Vector3.UP * 0.35 + p, R * 0.16, R * 0.55, 2.0)
	n.tracks.append(func(age: float, d: float) -> void:
		var up := _ease(age, 0.22)
		column.scale = Vector3(1.0 - 0.45 * clampf(age - 0.3, 0.0, 1.0), 0.1 + 0.95 * up + age * 0.25, 1.0 - 0.45 * clampf(age - 0.3, 0.0, 1.0))
		column.rotate_y(7.0 * d)
		skirt.scale = Vector3(0.3 + 1.1 * up, 1.0, 0.3 + 1.1 * up)
		for group: Node3D in [column, skirt]:
			for c: Node in group.get_children():
				(c as MeshInstance3D).set_instance_shader_parameter(&"fade", clampf(1.0 - (age - 0.45) / 0.55, 0.0, 1.0)))
	column.set_meta(&"own_fade", true)
	for group: Node3D in [column, skirt]:
		for c: Node in group.get_children():
			c.set_meta(&"own_fade", true)
	VfxParticles.add(n, &"embers", element, k, R * 0.35, 1.8, true, base.position, {"vel": Vector2(3.0, 8.0), "spread": 30.0, "grav": -3.0})
	VfxParticles.add(n, &"puff", element, R * 0.6, R * 0.3, 0.6, true, base.position + Vector3(0, R * 1.9, 0))

## Corona de púas que brota del piso.
static func _boom_crown(n: VfxNode, base: Node3D, element: StringName, R: float, tier: int, k: float) -> void:
	var count := 16 + tier
	for i in count:
		var a := TAU * i / count
		var p := Vector3(cos(a), 0, sin(a))
		var tall := i % 2 == 0
		var s := VfxElements.shard(base, p * R * 0.55, Vector3.UP * (1.0 if tall else 0.45) + p * 0.75, R * (0.13 if tall else 0.09), R * (1.05 if tall else 0.6))
		VfxElements.extrude(n, s, VfxElements.rf(0.0, 0.05), 0.14)
	var heart := VfxElements.shard(base, Vector3.ZERO, Vector3.UP, R * 0.16, R * 1.5)
	VfxElements.extrude(n, heart, 0.04, 0.18)
	_ring(base, element, R, 0.1, 0.06)
	VfxParticles.add(n, &"ice_bits", element, k, R * 0.6, 1.2, true, base.position + Vector3(0, 0.3, 0))
	VfxParticles.add(n, &"mist", element, R * 0.7, R * 0.7, 0.6, true, base.position, {"flat": 0.15, "vel": Vector2(0.6, 1.6), "alpha": 0.4})

## Araña de rayos: patas arqueadas desde el centro hasta el borde.
static func _boom_spider(n: VfxNode, base: Node3D, element: StringName, R: float, tier: int, k: float) -> void:
	var legs := 8
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var web := VfxElements.bolts(n, element, 0.8, func(age: float) -> Array:
		var out: Array = []
		if age > 0.6:
			return out
		var reach := _ease(age, 0.12)
		var w := R * 0.11 * (1.0 - age)
		var center := base.position + Vector3(0, R * 0.55, 0)
		for i in legs:
			var a := TAU * i / legs + rng.randf_range(-0.12, 0.12)
			var p := Vector3(cos(a), 0, sin(a))
			var knee := base.position + p * R * 0.55 * reach + Vector3(0, R * 1.05, 0)
			out.append([center, knee, w])
			out.append([knee, base.position + p * R * 1.05 * reach, w * 0.8])
		return out, 24.0, 1)
	web.set_instance_shader_parameter(&"boost", 2.8)
	var core := VfxElements.orb(base, element, R * 0.22, 3.0, Vector3(0, R * 0.55, 0))
	var burn := VfxElements.decal(base, 2, element, R)
	n.tracks.append(func(age: float, _d: float) -> void:
		core.visible = age < 0.45
		burn.set_instance_shader_parameter(&"heat", clampf(1.0 - age / 0.8, 0.0, 1.0)))
	VfxParticles.add(n, &"sparks", element, k, R * 0.2, 1.4 + tier * 0.2, true, base.position + Vector3(0, R * 0.55, 0))

## Implosión: el borde se chupa hacia un punto negro que colapsa.
static func _boom_implosion(n: VfxNode, element: StringName, R: float, gy: float, k: float) -> void:
	var hole := VfxElements.orb(n, element, R * 0.6, 2.4)
	_hide_from_fade(hole, 1.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf(age / 0.75, 0.0, 1.0)
		hole.scale = Vector3.ONE * R * (0.75 * (1.0 - t * t) + 0.03)
		hole.visible = t < 1.0)
	# Espinas que viajan hacia adentro, gruesas afuera.
	VfxElements.strands(n, element, 11, R * 0.2, func(i: int, t: float, age: float) -> Vector3:
		var a := i * 2.39996
		var d := Vector3(cos(a), 0.5 * sin(i * 1.7), sin(a))
		var pull := clampf(age / 0.7, 0.0, 1.0)
		var head := R * 1.35 * (1.0 - pull * pull)
		return d * head * (1.0 - t * 0.85) + Vector3(0, gy * (1.0 - t) * (1.0 - pull), 0))
	var rim := _ring(n, element, 1.0, 0.1, gy + 0.08)
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf(age / 0.75, 0.0, 1.0)
		rim.scale = Vector3.ONE * Vector3(1, 0, 1) * R * (1.0 - t * t) + Vector3(0, 1, 0)
		rim.visible = t < 0.97)
	VfxParticles.add(n, &"dark_smoke", element, R * 1.1, R, 1.3, true)
	VfxParticles.add(n, &"inward", element, k, R * 1.4, 1.4, true)

## Sello que aparece y se parte en esquirlas.
static func _boom_seal(n: VfxNode, base: Node3D, element: StringName, R: float, k: float) -> void:
	var seal := VfxElements.sigil(base, element, R, Vector3(0, R * 0.55, 0))
	seal.rotation.x = -0.85
	_hide_from_fade(seal, 1.0)
	var mat := VfxLib.mat("orb", {&"mode": 3})
	var wedges: Array[MeshInstance3D] = []
	var home: Array[Transform3D] = []
	var plane := Basis(Vector3.RIGHT, -0.85)
	for i in 18:
		var a := TAU * i / 12.0
		var inner := i >= 12
		if inner:
			a = TAU * (i - 12) / 6.0 + 0.3
		var d := plane * Vector3(cos(a), sin(a), 0)
		var mi := VfxLib.part(base, &"shard", mat, element)
		home.append(Transform3D(VfxElements.aim(-d) * Basis.from_scale(Vector3(R * 0.2, R * (0.35 if inner else 0.45), R * 0.04)),
			Vector3(0, R * 0.55, 0) + d * R * (0.45 if inner else 0.95)))
		wedges.append(mi)
	n.tracks.append(func(age: float, _d: float) -> void:
		var whole := age < 0.22
		seal.visible = whole
		seal.scale = Vector3.ONE * R * (0.3 + 0.75 * _ease(age, 0.18))
		var fly := maxf(age - 0.22, 0.0)
		for i in wedges.size():
			var t := home[i]
			var out := t.origin - Vector3(0, R * 0.55, 0)
			t.basis = Basis(out.normalized(), fly * (5.0 + i % 3)) * t.basis
			t.origin += out * fly * 2.0 + Vector3(0, fly * 1.2 - fly * fly * 3.0, 0)
			wedges[i].transform = t
			wedges[i].visible = not whole)
	_ring(base, element, R, 0.09, 0.06)
	VfxParticles.add(n, &"glyphs", element, k, R * 0.8, 1.4, true, base.position + Vector3(0, R * 0.55, 0))
	VfxParticles.add(n, &"glints", element, k, R, 1.5, true, base.position + Vector3(0, R * 0.55, 0))

## Aplastamiento: un peso cae, el piso se hunde y las piedras saltan.
static func _boom_crush(n: VfxNode, base: Node3D, element: StringName, R: float, tier: int, k: float) -> void:
	var press := Node3D.new()
	base.add_child(press)
	var lens := VfxLib.part(press, &"sphere", VfxLib.mat("distort", {&"mode": 1}), element)
	var rings: Array[MeshInstance3D] = []
	for i in 3:
		var ring := VfxLib.part(press, &"torus", VfxLib.mat("orb", {&"mode": 2}), element, Vector3.ONE * R, Vector3.ZERO, {&"boost": 2.0})
		ring.mesh = _band_mesh()
		rings.append(ring)
	var rocks: Array[MeshInstance3D] = []
	var vel: Array[Vector3] = []
	for i in 14 + tier:
		var a := i * 2.39996
		var d := Vector3(cos(a), 0, sin(a))
		rocks.append(VfxElements.rock(base, element, VfxElements.rf(0.08, 0.17) * R * 0.7, d * R * VfxElements.rf(0.2, 0.9), 1.3))
		vel.append(d * VfxElements.rf(0.3, 1.2) + Vector3(0, VfxElements.rf(3.0, 6.5), 0))
	var from := rocks.map(func(r: MeshInstance3D) -> Vector3: return r.position)
	n.tracks.append(func(age: float, delta: float) -> void:
		var t := clampf(age / 0.16, 0.0, 1.0)
		var y := lerpf(R * 1.8, 0.15, t * t)
		lens.position.y = y
		lens.scale = Vector3(R * (0.5 + 0.55 * t), R * (0.7 - 0.55 * t), R * (0.5 + 0.55 * t))
		for i in rings.size():
			rings[i].position.y = y * (1.0 - i * 0.3)
			var s := R * (0.55 + 0.5 * t + maxf(age - 0.16, 0.0) * (0.2 + i * 0.25))
			rings[i].scale = Vector3(s, s * 0.14, s)
		press.visible = age < 0.6
		var air := maxf(age - 0.14, 0.0)
		for i in rocks.size():
			rocks[i].position = from[i] + vel[i] * air + Vector3(0, -7.0 * air * air, 0)
			rocks[i].position.y = maxf(rocks[i].position.y, 0.05)
			rocks[i].rotate_x(delta * 5.0))
	var crack := VfxElements.decal(base, 2, element, R)
	n.tracks.append(func(age: float, _d: float) -> void:
		crack.set_instance_shader_parameter(&"grow", clampf((age - 0.14) / 0.2, 0.0, 1.0)))
	VfxParticles.add(n, &"debris", element, k, R * 0.6, 1.0, true, base.position)

# ---------------- rotura de escudo ----------------

## El escudo se rompe con su propia materia.
static func shield_break(n: VfxNode, element: StringName, R: float) -> void:
	n.fade_time = 0.5
	VfxElements.seed_rng(8)
	var bits: Array[Node3D] = []
	var dirs: Array[Vector3] = []
	var fall := 0.6
	var push := 2.2
	var spin := 4.0
	var count := 22
	match element:
		&"fuego":
			fall = -1.0
			spin = 0.0
		&"hielo":
			fall = 5.0
		&"electricidad":
			count = 0
		&"oscuridad":
			count = 0
		&"gravedad":
			fall = 7.0
			push = 3.0
	for i in count:
		var d := VfxElements.on_sphere()
		var mi: MeshInstance3D
		match element:
			&"fuego":
				mi = VfxElements.flame(n, element, d * R, d, 0.14, 0.55)
			&"hielo":
				mi = VfxElements.shard(n, d * R, d.cross(Vector3.UP) + Vector3.UP * 0.4, 0.14, VfxElements.rf(0.25, 0.7))
			&"gravedad":
				mi = VfxElements.rock(n, element, VfxElements.rf(0.08, 0.2), d * R, 1.3)
			_:
				mi = VfxLib.part(n, &"shard", VfxLib.mat("orb", {&"mode": 3}), element)
				mi.transform = Transform3D(VfxElements.aim(d.cross(Vector3.UP) + Vector3.UP * 0.1) * Basis.from_scale(Vector3(0.2, 0.34, 0.03)), d * R)
		bits.append(mi)
		dirs.append(d)
	n.tracks.append(func(age: float, delta: float) -> void:
		for i in bits.size():
			bits[i].position = dirs[i] * (R + push * (1.0 - exp(-age * 3.0))) + Vector3.DOWN * age * age * fall
			if spin > 0.0:
				bits[i].rotate_object_local(Vector3.RIGHT, delta * (spin + i % 4)))
	if element == &"electricidad":
		var rng := RandomNumberGenerator.new()
		rng.seed = 6
		VfxElements.bolts(n, element, 1.6, func(age: float) -> Array:
			var out: Array = []
			if age < 0.55:
				for i in 11:
					var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.7, 0.9), rng.randf_range(-1, 1)).normalized()
					var from := d * R * (0.7 + age * 2.0)
					out.append([from, from + d * R * rng.randf_range(0.6, 1.3), 0.14 * (1.0 - age * 1.5)])
			return out, 24.0, 2)
	elif element == &"oscuridad":
		VfxElements.strands(n, element, 12, 0.36, func(i: int, t: float, age: float) -> Vector3:
			var a := i * 2.39996 + t * 2.0 + age * 2.0
			var r := R * (0.8 + age * 2.6) + t * 0.6
			return Vector3(cos(a) * r, sin(i * 2.7) * 0.8 + t * 0.7 - age * 0.6, sin(a) * r))
		VfxParticles.add(n, &"dark_smoke", element, 1.6, R, 1.4, true)
	var wave := VfxLib.part(n, &"sphere", VfxLib.mat("distort", {&"mode": 0}), element, Vector3.ONE * R)
	wave.set_meta(&"own_fade", true)
	n.tracks.append(func(age: float, _d: float) -> void:
		wave.scale = Vector3.ONE * R * (1.0 + age * 3.0)
		wave.set_instance_shader_parameter(&"fade", clampf(1.0 - age * 2.5, 0.0, 1.0)))
	var preset: StringName = {&"fuego": &"embers", &"hielo": &"ice_bits", &"arcano": &"glyphs", &"gravedad": &"debris"}.get(element, &"sparks")
	VfxParticles.add(n, preset, element, 1.3, R * 0.8, 1.2, true)
	n.glow(VfxLib.pal(element)[1], 4.0, R * 4.0, Vector3.ZERO, 0.6)
