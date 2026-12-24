extends RefCounted
## Piezas del rayo (tubo orgánico, aro grueso) y los saltos de cadena de cada elemento.

static var _ring_mesh: TorusMesh

## Aro con cuerpo: el torus de VfxLib es un hilo y de lejos no se lee.
static func ring(parent: Node3D, element: StringName) -> MeshInstance3D:
	if _ring_mesh == null:
		_ring_mesh = TorusMesh.new()
		_ring_mesh.inner_radius = 0.8
		_ring_mesh.outer_radius = 1.0
		_ring_mesh.rings = 32
		_ring_mesh.ring_segments = 8
	var mi := VfxLib.part(parent, &"torus", VfxLib.mat("orb", {&"mode": 4}), element, Vector3.ONE, Vector3.ZERO, {&"boost": 2.6})
	mi.mesh = _ring_mesh
	return mi

static func tube_node(parent: Node3D, element: StringName) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = ImmediateMesh.new()
	mi.material_override = VfxLib.mat("spectral")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	VfxLib.paint(mi, element, {&"body": 0.85})
	parent.add_child(mi)
	return mi

## tubes: [puntos, radios] por tubo.
static func draw_tubes(mi: MeshInstance3D, tubes: Array, sides := 7) -> void:
	var im := mi.mesh as ImmediateMesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES) # una sola superficie: una por aro eran 60 llamadas de dibujo
	for tube: Array in tubes:
		var pts: PackedVector3Array = tube[0]
		var radii: PackedFloat32Array = tube[1]
		var rows: Array = []
		for i in pts.size():
			var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var x := dir.cross(Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT).normalized()
			var y := x.cross(dir)
			var row: Array[Vector3] = []
			for k in sides + 1:
				var a := TAU * k / sides
				row.append(x * cos(a) + y * sin(a))
			rows.append(row)
		for i in pts.size() - 1:
			for k in sides:
				for c: Vector2i in [Vector2i(i, k), Vector2i(i + 1, k), Vector2i(i, k + 1), Vector2i(i, k + 1), Vector2i(i + 1, k), Vector2i(i + 1, k + 1)]:
					var n: Vector3 = rows[c.x][c.y]
					im.surface_set_normal(n)
					im.surface_add_vertex(pts[c.x] + n * radii[c.x])
	im.surface_end()

## Salto de `Vector3.ZERO` a `d`; n ya está en el origen.
static func chain(n: VfxNode, element: StringName, d: Vector3, tier: int) -> void:
	var s := 0.85 + 0.08 * tier
	var length := maxf(d.length(), 0.1)
	var dir := d / length
	var lift := Vector3.UP * minf(length * 0.25, 1.2)
	var arc := func(u: float) -> Vector3:
		return d * u + lift * sin(u * PI)
	VfxElements.seed_rng(29)
	match element:
		&"fuego":
			# Cometa en parábola: cabeza y cola de lenguas.
			var head := VfxElements.orb(n, element, 0.16 * s, 2.6)
			var tail: Array[MeshInstance3D] = []
			for i in 12:
				tail.append(VfxElements.flame(n, element, Vector3.ZERO, Vector3.UP, 0.1, 0.3, 2.0))
			n.tracks.append(func(age: float, _dt: float) -> void:
				var t := age / 0.28
				head.position = arc.call(minf(t, 1.0))
				head.visible = t < 1.1
				for i in tail.size():
					var u := t - i * 0.045
					var mi := tail[i]
					mi.visible = u > 0.0 and u < 1.0
					var k := 1.0 - float(i) / tail.size()
					var back: Vector3 = arc.call(clampf(u - 0.08, 0.0, 1.0)) - arc.call(clampf(u, 0.02, 1.0))
					var side := Vector3(sin(i * 2.3), cos(i * 3.1), sin(i * 1.7)) * 0.07 * s * (1.0 - k)
					mi.transform = Transform3D(VfxElements.aim(back, i) * Basis.from_scale(Vector3(0.16, 0.55, 0.16) * s * (0.35 + 0.65 * k)), arc.call(clampf(u, 0.0, 1.0)) + side))
		&"hielo":
			# Puente de carámbanos: cuelgan del arco, uno tras otro.
			var count := clampi(int(length * 5.0), 8, 26)
			for i in count:
				var u := (i + 0.5) / count
				var h := (0.22 + 0.35 * VfxElements.rf(0.0, 1.0)) * s
				var mi := VfxElements.shard(n, arc.call(u) + Vector3(0, 0.06, 0), Vector3(VfxElements.rf(-0.15, 0.15), -1.0, VfxElements.rf(-0.15, 0.15)), 0.075 * s, h)
				VfxElements.extrude(n, mi, u * 0.16, 0.08)
				var knob := VfxElements.shard(n, arc.call(u), dir + Vector3(0, VfxElements.rf(-0.3, 0.3), 0), 0.09 * s, length / count * 1.6)
				VfxElements.extrude(n, knob, u * 0.16, 0.05)
		&"oscuridad":
			# Mano espectral que se estira.
			var arm := tube_node(n, element)
			var frame := [-1]
			var build := func(age: float, _dt: float) -> void:
				if int(age * 24.0) == frame[0]:
					return
				frame[0] = int(age * 24.0)
				var reach := clampf((age + 0.04) / 0.24, 0.05, 1.0)
				var point := func(u: float) -> Vector3:
					return arc.call(u) + Vector3.UP.cross(dir) * sin(u * 8.0 - age * 14.0) * 0.14 * sin(u * PI)
				var pts := PackedVector3Array()
				var radii := PackedFloat32Array()
				for i in 17:
					var u := i / 16.0
					pts.append(point.call(u * reach))
					radii.append(s * (0.035 + 0.02 * u))
				var tubes: Array = [[pts, radii]]
				var wrist: Vector3 = point.call(reach)
				var ahead: Vector3 = (wrist - point.call(maxf(reach - 0.1, 0.0))).normalized()
				var x := ahead.cross(Vector3.UP).normalized()
				var y := x.cross(ahead)
				tubes.append([PackedVector3Array([wrist - ahead * 0.05 * s, wrist + ahead * 0.1 * s, wrist + ahead * 0.2 * s]), PackedFloat32Array([0.06 * s, 0.12 * s, 0.07 * s])])
				for k in 5:
					var spread := x * (k - 1.5) * 0.11 + y * 0.05 if k < 4 else y * -0.17 + x * 0.08
					var f := PackedVector3Array()
					var fr := PackedFloat32Array()
					for i in 6:
						var v := i / 5.0
						f.append(wrist + (ahead * (0.14 + 0.32 * v) + spread * sin(v * 2.4) * 1.6 - y * v * v * 0.12) * s)
						fr.append(s * 0.035 * (1.0 - v * 0.8))
					tubes.append([f, fr])
				draw_tubes(arm, tubes)
			n.tracks.append(build)
			build.call(0.0, 0.0)
			VfxParticles.add(n, &"dark_smoke", element, 0.8 * s, 0.15, 0.6, true, d)
		&"arcano":
			# Cadena de eslabones alternados, con un sello cada tanto.
			var count := clampi(int(length / (0.2 * s)), 6, 30)
			var links: Array[MeshInstance3D] = []
			var basis := Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT)
			for i in count:
				var link := ring(n, element)
				var r := length / count * 0.68
				link.transform = Transform3D((basis * Basis(Vector3.BACK, PI * 0.5 * (i % 2))) * Basis.from_scale(Vector3(r * 0.62, r * 0.62, r)), arc.call((i + 0.5) / count))
				links.append(link)
			for u: float in [0.0, 0.5, 1.0]:
				var seal := VfxElements.sigil(n, element, 0.22 * s, arc.call(u))
				seal.basis = basis.scaled_local(seal.scale)
			n.tracks.append(func(age: float, _dt: float) -> void:
				for i in links.size():
					links[i].visible = age * 6.0 >= float(i) / links.size())
		&"gravedad":
			# Aros en hilera que se cierran hacia el origen.
			var rings: Array[MeshInstance3D] = []
			for i in clampi(int(length * 3.5), 6, 16):
				rings.append(ring(n, element))
			var basis := VfxElements.aim(dir)
			var move := func(age: float, _dt: float) -> void:
				for i in rings.size():
					var u := fposmod((i + 0.5) / rings.size() - age * 1.4, 1.0)
					var rad := s * (0.1 + 0.2 * sin(u * PI)) * clampf(age * 8.0 + 0.3, 0.0, 1.0)
					rings[i].transform = Transform3D(basis * Basis.from_scale(Vector3.ONE * rad), d * u)
			n.tracks.append(move)
			move.call(0.0, 0.0)
		_:
			var w := 0.1 + 0.02 * tier
			VfxElements.bolts(n, element, 1.3, func(_a: float) -> Array:
				return [[Vector3.ZERO, d, w * 1.3], [Vector3.ZERO, d, w * 0.5]], 24.0, 2)
