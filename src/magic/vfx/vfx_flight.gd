class_name VfxFlight
extends RefCounted
## Cuerpos en vuelo y choques: una silueta, un movimiento y una estela por elemento. Frente = -Z.

const E := preload("res://src/magic/vfx/vfx_elements.gd")
const REDRAW := 24.0

static var _ring_mesh: TorusMesh

static func body(spec: SpellSpec) -> VfxNode:
	var tier := clampi(spec.tier if spec else 0, 0, 6)
	var element: StringName = SpellVfx.Art.palette(spec)
	var modifier: StringName = spec.modifier if spec else &"ninguno"
	var r := 0.07 + 0.03 * tier
	var k := 0.45 + 0.16 * tier
	E.seed_rng(tier * 31 + 7)
	var n := VfxNode.new()
	var b := Node3D.new()
	n.add_child(b)
	match element:
		&"fuego": _fire(n, b, r, k, tier)
		&"hielo": _ice(n, b, r, k)
		&"electricidad": _volt(n, b, r, k, tier)
		&"oscuridad": _souls(n, b, r, k, tier)
		&"arcano": _saw(n, b, r, k, tier)
		&"gravedad": _hole(n, b, r, k, tier)
		_: E.orb(b, element, r, 2.0)
	if spec and spec.role != "" and element in [&"fisico",&"zarza",&"sangre",&"veneno"]:
		VfxParticles.add(n,&"streaks",element,0.48,r*0.4,0.45,false,Vector3.ZERO,{"dir":Vector3.BACK,"vel":Vector2(0.4,1.0),"life":0.16})
	match modifier:
		&"explosion": _unstable(n, b, element, r, k)
		&"encadenamiento": _linked(n, b, element, r)
		&"absorcion": _siphon(n, b, element, r)
	if tier == 0:
		for p: Node in n.find_children("*", "GPUParticles3D", true, false):
			(p as GPUParticles3D).amount = maxi(1, (p as GPUParticles3D).amount / 3)
	n.glow(VfxLib.pal(element)[1], 0.7 + 0.45 * tier, 2.5 + 0.8 * tier)
	# Los enemigos no giran el nodo: el frente sale del movimiento.
	n.tracks.append(func(_age: float, _d: float) -> void:
		if not n.is_inside_tree():
			return
		var p := n.global_position
		var v: Vector3 = p - n.last_position if n.last_position != Vector3.INF else Vector3.ZERO
		if v.length_squared() > 0.0004:
			var d := v.normalized()
			var s := b.scale
			b.global_basis = Basis.looking_at(d, Vector3.RIGHT if absf(d.y) > 0.98 else Vector3.UP)
			b.scale = s
		if v.length_squared() > 0.0004 or n.last_position == Vector3.INF:
			n.last_position = p)
	if element in [&"electricidad", &"arcano", &"gravedad"] or modifier in [&"persistencia", &"absorcion"]:
		_wake(n, b, element, modifier, r)
	return n

## Llama `f(age)` a lo sumo REDRAW veces por segundo: reconstruir cintas es caro.
static func _redraw(n: VfxNode, f: Callable) -> void:
	var frame := [-1]
	n.tracks.append(func(age: float, _d: float) -> void:
		if int(age * REDRAW) != frame[0]:
			frame[0] = int(age * REDRAW)
			f.call(age))
	f.call(0.0)

static func _ribbon(parent: Node3D, element: StringName, params := {}) -> VfxRibbon:
	var p := {&"core": 0.2, &"flow": 0.1}
	p.merge(params, true)
	var r := VfxRibbon.new(element, p)
	parent.add_child(r)
	return r

## Aro grueso (el de VfxLib es un hilo).
static func _ring(parent: Node3D, material: Material, element: StringName, scale: Vector3, pos := Vector3.ZERO) -> MeshInstance3D:
	if _ring_mesh == null:
		_ring_mesh = TorusMesh.new()
		_ring_mesh.inner_radius = 0.76
		_ring_mesh.outer_radius = 1.0
		_ring_mesh.rings = 32
		_ring_mesh.ring_segments = 8
	var mi := VfxLib.part(parent, &"torus", material, element, scale, pos)
	mi.mesh = _ring_mesh
	return mi

static func _plasma(mode: int) -> ShaderMaterial:
	return VfxLib.mat("orb", {&"mode": mode})

# ---------------- los seis cuerpos ----------------

## Roca al rojo que da tumbos con melena de llamas.
static func _fire(n: VfxNode, b: Node3D, r: float, k: float, tier: int) -> void:
	var stone := E.rock(b, &"fuego", r * 1.5, Vector3.ZERO, 2.2)
	E.spin(n, stone, Vector3(1.0, 0.35, 0.2), 9.0)
	var count := 7 + tier / 2
	for i in count:
		var a := TAU * i / count
		var side := Vector3(cos(a), sin(a), 0.0)
		E.flame(b, &"fuego", side * r * 0.9, side * E.rf(0.55, 1.0) + Vector3(0, 0.25, 1.0), r * 1.1, r * E.rf(3.5, 6.0), 2.0)
	E.flame(b, &"fuego", Vector3(0, 0, r), Vector3(0, 0.12, 1), r * 2.0, r * 5.0, 1.6)
	VfxParticles.add(b, &"flames", &"fuego", r * 8.0, r * 1.6, 1.6, false, Vector3(0, 0, r * 2.0),
		{"dir": Vector3.BACK, "spread": 35.0, "vel": Vector2(2.0, 7.0), "grav": 0.0, "turb": 1.4, "life": 0.3})
	VfxParticles.add(b, &"embers", &"fuego", k * 1.3, r, 1.0, false, Vector3.ZERO,
		{"dir": Vector3.BACK, "spread": 40.0, "vel": Vector2(1.0, 4.0), "grav": -11.0, "life": 0.7, "turb": 0.3})

## Lanza de cristal de dos puntas, centrada en su origen, apuntando a -Z.
static func _lance(parent: Node3D, pos: Vector3, width: float, length: float) -> Node3D:
	var l := Node3D.new()
	l.position = pos
	parent.add_child(l)
	E.shard(l, Vector3(0, 0, length * 0.25), Vector3.FORWARD, width, length * 0.75)
	E.shard(l, Vector3(0, 0, length * 0.25), Vector3.BACK, width, length * 0.25)
	return l

## Tres lanzas en V.
static func _ice(n: VfxNode, b: Node3D, r: float, k: float) -> void:
	var i := 0
	for at: Vector3 in [Vector3(0, 1.4, -2.0), Vector3(-3.2, -0.6, 2.0), Vector3(3.2, -0.6, 2.0)]:
		E.spin(n, _lance(b, at * r, r * 0.75, r * 10.0), Vector3.BACK, 1.6 if i % 2 == 0 else -1.6)
		E.flare(b, &"hielo", r * 1.3, 1.2, 1.0, at * r + Vector3(0, 0, -r * 5.0))
		i += 1
	VfxParticles.add(b, &"glints", &"hielo", k, r * 3.0, 1.2, false, Vector3(0, 0, r * 6.0),
		{"dir": Vector3.BACK, "spread": 8.0, "vel": Vector2(3.0, 7.0), "life": 0.4})
	VfxParticles.add(b, &"mist", &"hielo", r * 1.2, r * 2.5, 0.6, false, Vector3(0, 0, r * 7.0),
		{"dir": Vector3.BACK, "vel": Vector2(1.0, 3.0), "life": 0.45, "flat": 0.6, "alpha": 0.18})

## Jabalina de relámpago que salta de lado a lado.
static func _volt(n: VfxNode, b: Node3D, r: float, k: float, tier: int) -> void:
	var spear := Node3D.new()
	b.add_child(spear)
	var bolt := _ribbon(spear, &"electricidad")
	var half := 0.85 + 0.08 * tier
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	_redraw(n, func(_age: float) -> void:
		bolt.clear()
		var main := VfxRibbon.jagged(Vector3(0, 0, -half), Vector3(0, 0, half), r * 1.7, 3, rng)
		bolt.add(main, r * 1.5, 0.3, true)
		bolt.add(VfxRibbon.jagged(main[0], main[main.size() - 1], r * 2.6, 3, rng), r * 0.5, 0.5)
		# Tres aletas quebradas: de atrás se ve una estrella, no un punto.
		for i in 3:
			var a := TAU * i / 3.0 + PI * 0.5 + rng.randf_range(-0.25, 0.25)
			var tip := Vector3(cos(a), sin(a), 0.0) * r * rng.randf_range(3.5, 4.8) + Vector3(0, 0, half * 0.7)
			bolt.add(VfxRibbon.jagged(Vector3(0, 0, -half * 0.2), tip, r * 1.3, 3, rng), r * 0.7, 0.9))
	n.tracks.append(func(age: float, _d: float) -> void:
		var f := age * 14.0
		spear.position = Vector3((absf(fposmod(f, 2.0) - 1.0) * 2.0 - 1.0) * r * 3.0, sin(f * 2.2) * r * 1.2, 0.0))
	b.set_meta(&"head", spear)
	VfxParticles.add(spear, &"sparks", &"electricidad", k, r, 0.6, false, Vector3.ZERO,
		{"explosive": 0.0, "vel": Vector2(1.0, 4.0), "life": 0.3})

## Bandada de ánimas trenzadas, cada una con sus ojos.
static func _souls(n: VfxNode, b: Node3D, r: float, k: float, tier: int) -> void:
	var count := clampi(4 + tier / 2, 4, 6)
	var path := func(i: int, age: float) -> Vector3:
		var a := TAU * i / count + age * (5.0 if i % 2 == 0 else -4.0)
		var rad := r * (2.6 + 1.2 * sin(age * 7.0 + i * 2.1))
		return Vector3(cos(a) * rad, sin(a) * rad * 0.8, r * 1.6 * sin(age * 6.0 + i * 1.7))
	var heads: Array[MeshInstance3D] = []
	var eyes: Array[MeshInstance3D] = []
	for i in count:
		heads.append(E.orb(b, &"oscuridad", r * 0.95, 2.6))
		for j in 2:
			var eye := E.flare(b, &"oscuridad", r * 0.42, 1.4, 0.0)
			eye.set_instance_shader_parameter(&"col_core", Color(1.0, 0.95, 1.0))
			eye.set_instance_shader_parameter(&"col_mid", Color(1.0, 0.55, 1.0))
			eye.sorting_offset = 2.0
			eyes.append(eye)
	n.tracks.append(func(age: float, _d: float) -> void:
		var cam := n.get_viewport().get_camera_3d() if n.is_inside_tree() else null
		for i in count:
			heads[i].position = path.call(i, age)
			if cam == null:
				continue
			# Los ojos miran a quien mira: desde atrás también se ven.
			var at := heads[i].global_position
			var front := (cam.global_position - at).normalized() * r * 1.1
			var right := cam.global_basis.x * r * 0.42
			eyes[i * 2].global_position = at + front - right
			eyes[i * 2 + 1].global_position = at + front + right)
	var tails := _ribbon(b, &"oscuridad", {&"core": 0.3, &"tail": 1.0, &"flow": 0.35, &"nscale": 0.8})
	_redraw(n, func(age: float) -> void:
		tails.clear()
		for i in count:
			var pts := PackedVector3Array()
			for s in 10:
				var p: Vector3 = path.call(i, age - s * 0.035)
				pts.append(p + Vector3(0, 0, s * r * 1.1))
			tails.add(pts, r * 1.6, 0.9))
	VfxParticles.add(b, &"motes", &"oscuridad", k, r * 3.0, 0.8, false, Vector3(0, 0, r * 4.0),
		{"dir": Vector3.BACK, "spread": 20.0, "vel": Vector2(1.0, 4.0)})

## Hoja plana de sierra en el plano XZ.
static func _blade(parent: Node3D, a: float, radius: float, size: float) -> void:
	var out := Vector3(cos(a), 0, sin(a))
	var y := (out * 0.7 + Vector3(-out.z, 0, out.x)).normalized()
	var mi := VfxLib.part(parent, &"shard", _plasma(3), &"arcano")
	mi.transform = Transform3D(Basis(y.cross(Vector3.UP) * size * 0.45, y * size * 1.5, Vector3.UP * size * 0.2), out * radius)

## Disco rúnico que gira como una sierra.
static func _saw(n: VfxNode, b: Node3D, r: float, k: float, tier: int) -> void:
	# Morro levantado: de atrás se ve la cara del disco y no el canto.
	var tilt := Node3D.new()
	tilt.rotation.x = 0.4
	b.add_child(tilt)
	var disc := Node3D.new()
	tilt.add_child(disc)
	for s: float in [3.3, 1.8]:
		E.sigil(disc, &"arcano", r * s, Vector3(0, r * 0.08 * s, 0)).rotation.x = -PI * 0.5
	_ring(disc, _plasma(3), &"arcano", Vector3(1, 0.5, 1) * r * 3.4)
	var teeth := 7 + tier
	for i in teeth:
		_blade(disc, TAU * i / teeth, r * 3.4, r * 1.3)
	E.spin(n, disc, Vector3.UP, 11.0)
	VfxParticles.add(b, &"glints", &"arcano", k, r * 3.0, 0.8, false, Vector3(0, 0, r * 3.0),
		{"dir": Vector3.BACK, "spread": 20.0, "vel": Vector2(1.0, 4.0)})

## Esfera negra con disco de acreción y escombros.
static func _hole(n: VfxNode, b: Node3D, r: float, k: float, tier: int) -> void:
	E.orb(b, &"gravedad", r * 1.7, 2.6)
	VfxLib.part(b, &"sphere", VfxLib.mat("distort", {&"mode": 1}), &"gravedad", Vector3.ONE * r * 3.0).sorting_offset = -1.0
	var tilt := Node3D.new()
	tilt.rotation = Vector3(0.35, 0.0, -0.45)
	b.add_child(tilt)
	var disc := Node3D.new()
	tilt.add_child(disc)
	for s: float in [2.8, 3.8]:
		_ring(disc, _plasma(2), &"gravedad", Vector3(1, 0.22, 1) * r * s)
	var count := 5 + tier
	for i in count:
		var a := TAU * i / count
		E.rock(disc, &"gravedad", r * E.rf(0.3, 0.6), Vector3(cos(a), E.rf(-0.15, 0.15), sin(a)) * r * E.rf(3.8, 4.8), 1.4)
	E.spin(n, disc, Vector3.UP, 5.5)
	VfxParticles.add(b, &"inward", &"gravedad", k, r * 5.0, 0.7)

# ---------------- firmas de modificador ----------------

## Copia chica del cuerpo, hecha de su materia; `back` es hacia dónde se estira.
static func _mini(parent: Node3D, element: StringName, s: float, back := Vector3.BACK) -> Node3D:
	var m := Node3D.new()
	parent.add_child(m)
	match element:
		&"fuego":
			E.rock(m, element, s, Vector3.ZERO, 2.2)
			E.flame(m, element, Vector3.ZERO, back, s * 1.5, s * 4.0, 2.0)
			E.flame(m, element, Vector3.ZERO, back + Vector3(0.5, 0.3, 0), s, s * 2.8, 2.0)
		&"hielo":
			_lance(m, Vector3.ZERO, s * 0.65, s * 6.0).basis = Basis.looking_at(-back.normalized(), Vector3.RIGHT)
			E.shard(m, Vector3.ZERO, Vector3(0.7, 0.6, 0.2), s * 0.4, s * 2.2)
		&"electricidad":
			var z := _ribbon(m, element)
			var rng := RandomNumberGenerator.new()
			rng.seed = 9
			for i in 3:
				var d := (back if i == 0 else Vector3(cos(i * 2.6), sin(i * 2.6), 0.3)) * s * 2.6
				z.add(VfxRibbon.jagged(-d, d, s * 1.2, 3, rng), s * 0.6, 0.5)
		&"oscuridad":
			E.orb(m, element, s * 1.2, 2.6)
			for x: float in [-0.5, 0.5]:
				E.flare(m, element, s * 0.55, 1.4, 0.0, Vector3(x, 0.2, 1.3) * s).sorting_offset = 2.0
		&"arcano":
			E.sigil(m, element, s * 2.2).rotation.x = -PI * 0.5 + 0.4
			for i in 3:
				_blade(m, TAU * i / 3.0, s * 2.0, s * 1.1)
		_:
			E.orb(m, element, s * 1.1, 2.6)
			_ring(m, _plasma(2), element, Vector3(1, 0.25, 1) * s * 2.4).rotation.x = 0.4
	return m

## Explosión: late cada vez más rápido y escupe chispas de mecha.
static func _unstable(n: VfxNode, b: Node3D, element: StringName, r: float, k: float) -> void:
	var halo := E.flare(n, element, r * 6.0, 1.6, 1.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		var a := minf(age, 1.1)
		var beat := pow(maxf(0.0, sin(TAU * (2.5 * a + 3.5 * a * a + maxf(0.0, age - 1.1) * 10.0))), 2.0)
		b.scale = Vector3.ONE * (0.9 + 0.45 * beat)
		halo.set_instance_shader_parameter(&"fade", beat))
	VfxParticles.add(b, &"sparks", element, k * 1.6, r * 3.0, 1.2, false, Vector3.ZERO,
		{"explosive": 0.0, "vel": Vector2(3.0, 7.0), "life": 0.25, "grav": -3.0})

## Encadenamiento: dos copias a los lados unidas por eslabones (arcos si es rayo).
static func _linked(n: VfxNode, b: Node3D, element: StringName, r: float) -> void:
	var ends: Array[Vector3] = [Vector3(-7.0, -0.5, 2.5) * r, Vector3(7.0, -0.5, 2.5) * r]
	for p in ends:
		_mini(b, element, r * 0.75).position = p
	if element == &"electricidad":
		var arcs := _ribbon(b, element)
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		_redraw(n, func(_age: float) -> void:
			arcs.clear()
			for p in ends:
				arcs.add(VfxRibbon.jagged(Vector3.ZERO, p, r * 1.8, 3, rng), r * 0.55))
		return
	var material: Material = VfxLib.mat("crystal") if element == &"hielo" else \
		_plasma({&"fuego": 0, &"oscuridad": 1, &"arcano": 3}.get(element, 2))
	for p in ends:
		for i in 4:
			var link := _ring(b, material, element, Vector3(0.65, 0.8, 1.0) * r, p * (0.2 + 0.19 * i))
			link.basis = Basis.looking_at(p.normalized(), Vector3.UP) * Basis(Vector3.BACK, PI * 0.5 * (i % 2)) \
				* Basis.from_scale(Vector3(0.6, 0.6, 1.0) * r)

## Absorción: materia que entra en espiral por delante (el hilo de vuelta está en la estela).
static func _siphon(n: VfxNode, b: Node3D, element: StringName, r: float) -> void:
	var motes: Array[Node3D] = []
	for i in 10:
		var m := Node3D.new()
		b.add_child(m)
		match element:
			&"fuego": E.flame(m, element, Vector3.ZERO, Vector3.FORWARD, r * 0.7, r * 2.4, 2.4)
			&"hielo": E.shard(m, Vector3.ZERO, Vector3.BACK, r * 0.35, r * 2.0)
			&"gravedad": E.rock(m, element, r * 0.55, Vector3.ZERO, 2.0)
			&"arcano": E.sigil(m, element, r)
			_: E.flare(m, element, r * 1.1, 1.6, 1.0 if element == &"electricidad" else 0.0)
		motes.append(m)
	n.tracks.append(func(age: float, _d: float) -> void:
		for i in motes.size():
			var t := fposmod(age * 1.8 + float(i) / motes.size(), 1.0)
			var a := (i % 2) * PI + t * 7.0
			motes[i].position = Vector3(cos(a) * r * 6.0, sin(a) * r * 6.0, -r * 14.0) * (1.0 - t)
			motes[i].scale = Vector3.ONE * (0.4 + 0.8 * sin(t * PI)))

# ---------------- estela en el mundo ----------------

## Lo que queda atrás vive en un nodo aparte: sigue apagándose cuando el proyectil ya chocó.
static func _wake(n: VfxNode, b: Node3D, element: StringName, modifier: StringName, r: float) -> void:
	var ref: WeakRef = weakref(n)
	var body_ref: WeakRef = weakref(b)
	n.tracks.append(func(_age: float, _d: float) -> void:
		var src := ref.get_ref() as VfxNode
		if src == null or src.wake_id == src.flight_id or not src.is_inside_tree():
			return
		src.wake_id = src.flight_id
		var w := VfxNode.new()
		w.top_level = true
		SpellVfx.effects_root().add_child(w)
		_wake_build(w, ref, body_ref, element, modifier, r))

static func _wake_build(w: VfxNode, ref: WeakRef, body_ref: WeakRef, element: StringName, modifier: StringName, r: float) -> void:
	var src := ref.get_ref() as VfxNode
	var flight := src.flight_id
	var start: Vector3 = src.global_position
	# [posición, nacimiento, ...]
	var path: Array[Array] = []
	var rings: Array[Array] = []
	var st := {"head": start, "gone": -1.0, "ring": start, "glyph": start, "stain": start, "ng": 0, "ns": 0}
	var glyphs: Array[Node3D] = []
	if element == &"arcano":
		for i in 8:
			var g := Node3D.new()
			w.add_child(g)
			E.sigil(g, element, r * 2.0)
			g.visible = false
			glyphs.append(g)
	var stains: Array[Node3D] = []
	if modifier == &"persistencia":
		for i in 10:
			var s := Node3D.new()
			w.add_child(s)
			_mini(s, element, r * 0.7, Vector3.UP)
			s.visible = false
			stains.append(s)
	var lines := _ribbon(w, element) if element in [&"electricidad", &"gravedad"] else null
	var thread := _ribbon(w, element, {&"core": 0.35, &"flow": 0.25}) if modifier == &"absorcion" else null
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	w.tracks.append(func(age: float, _d: float) -> void:
		var n := ref.get_ref() as VfxNode
		var alive := n != null and n.flight_id == flight and n.is_inside_tree() and not n.is_queued_for_deletion()
		if not alive:
			if st.gone < 0.0:
				st.gone = age
			if age - st.gone > (1.6 if not stains.is_empty() else 0.5):
				w.queue_free()
				return
		else:
			var b := body_ref.get_ref() as Node3D
			var tip := (b.get_meta(&"head", b) as Node3D).global_position
			st.head = n.global_position
			if element == &"electricidad" and (path.is_empty() or (path[-1][0] as Vector3).distance_to(tip) > 0.35):
				path.append([tip, age])
			# Sellos a distancia fija, sin importar la velocidad.
			while element == &"gravedad" and (st.ring as Vector3).distance_to(st.head) >= 0.9 + r * 3.0:
				var from: Vector3 = st.ring
				st.ring = from.move_toward(st.head, 0.9 + r * 3.0)
				rings.append([st.ring, age, ((st.ring as Vector3) - from).normalized()])
			while not glyphs.is_empty() and (st.glyph as Vector3).distance_to(st.head) >= 1.2:
				var from: Vector3 = st.glyph
				st.glyph = from.move_toward(st.head, 1.2)
				var g := glyphs[st.ng % glyphs.size()]
				st.ng += 1
				g.global_position = (st.glyph as Vector3) + Vector3(0, r * 2.0 * (1.0 if st.ng % 2 == 0 else -1.0), 0)
				g.global_basis = Basis.looking_at(((st.glyph as Vector3) - from).normalized(), Vector3.UP if absf((st.glyph as Vector3).y - from.y) < 1.19 else Vector3.RIGHT)
				g.set_meta(&"born", age)
			while not stains.is_empty() and (st.stain as Vector3).distance_to(st.head) >= 1.8:
				st.stain = (st.stain as Vector3).move_toward(st.head, 1.8)
				var s := stains[st.ns % stains.size()]
				st.ns += 1
				s.global_position = st.stain
				s.rotation.y = st.ns * 2.4
				s.set_meta(&"born", age)
				s.set_meta(&"floor", SpellVfx.floor_y(st.stain))
		for g in glyphs:
			var u: float = (age - g.get_meta(&"born", -9.0)) / 0.7
			g.visible = u < 1.0
			if g.visible:
				g.scale = Vector3.ONE * (0.6 + 0.6 * minf(u * 5.0, 1.0))
				VfxNode.set_fade(g, 1.0 - smoothstep(0.45, 1.0, u))
		for s in stains:
			var t: float = age - s.get_meta(&"born", -9.0)
			s.visible = t < 1.5
			if s.visible:
				var y: float = s.get_meta(&"floor")
				if not is_nan(y):
					s.global_position.y = maxf(y + r, (s.global_position.y) - t * t * 0.5)
				VfxNode.set_fade(s, clampf((1.5 - t) / 0.6, 0.0, 1.0)))
	_redraw(w, func(age: float) -> void:
		if lines:
			lines.clear()
			while not path.is_empty() and age - path[0][1] > 0.35:
				path.pop_front()
			# El rayo quebrado parpadea tramo a tramo.
			for i in range(1, path.size()):
				var u: float = (age - path[i][1]) / 0.35
				if rng.randf() > u * 0.6:
					lines.add(VfxRibbon.jagged(path[i - 1][0], path[i][0], r * 1.4, 2, rng), r * 0.9 * (1.0 - u * 0.7))
			while not rings.is_empty() and age - rings[0][1] > 0.45:
				rings.pop_front()
			for ring in rings:
				var u: float = (age - ring[1]) / 0.45
				var basis_ := E.aim(ring[2])
				var circle := PackedVector3Array()
				for i in 25:
					var a := TAU * i / 24.0
					circle.append((ring[0] as Vector3) + (basis_.x * cos(a) + basis_.z * sin(a)) * r * (1.5 + 5.0 * u))
				lines.add(circle, r * 0.55 * (1.0 - u))
		if thread:
			thread.clear()
			var n := ref.get_ref() as VfxNode
			if n == null or n.flight_id != flight or not n.is_inside_tree():
				return
			var back: Vector3 = start
			var who: Variant = n.get_meta(&"lanzador") if n.has_meta(&"lanzador") else null
			if who is WeakRef and (who as WeakRef).get_ref():
				# Debajo de la mira para no tapar la cámara.
				back = (who as WeakRef).get_ref().aim_point() + Vector3.DOWN * 0.35
			var d: Vector3 = back - (st.head as Vector3)
			var side := d.cross(Vector3.UP).normalized()
			var pts := PackedVector3Array()
			for i in 25:
				var u := i / 24.0
				pts.append((st.head as Vector3) + d * u + (side * sin(u * d.length() * 4.0 + age * 14.0) + Vector3.UP * cos(u * d.length() * 4.0 + age * 14.0)) * r * 0.8 * sin(u * PI))
			thread.add(pts, r * 0.4))

# ---------------- choque ----------------

## Choques con forma propia; false = vale el estallido común.
static func impact(n: VfxNode, element: StringName, R: float, tier: int, normal: Vector3, on_wall: bool) -> bool:
	var face := E.aim(normal)
	match element:
		&"hielo":
			if not on_wall:
				return false
			_stuck(n, R, tier, face)
		&"electricidad":
			# Arañas de rayo que trepan por la superficie.
			var rng := RandomNumberGenerator.new()
			rng.seed = 13
			var crawl := _ribbon(n, element)
			_redraw(n, func(age: float) -> void:
				crawl.clear()
				if age > 0.55:
					return
				for i in 6:
					var a := TAU * i / 6.0 + rng.randf_range(-0.3, 0.3)
					var tip := (face.x * cos(a) + face.z * sin(a)) * R * rng.randf_range(1.0, 1.9) * minf(age * 8.0 + 0.3, 1.0)
					crawl.add(VfxRibbon.jagged(face.y * 0.04, tip + face.y * 0.04, R * 0.35, 3, rng), R * 0.14 * (1.0 - age), 0.8))
			VfxParticles.add(n, &"sparks", element, sqrt(R), R * 0.1, 1.2 + tier * 0.2, true)
		&"arcano":
			# El disco estampa su círculo y se parte en hojas.
			var mark := Node3D.new()
			mark.basis = face
			mark.position = face.y * 0.05
			n.add_child(mark)
			E.sigil(mark, element, R * 1.4).rotation.x = -PI * 0.5
			var blades := Node3D.new()
			mark.add_child(blades)
			for i in 7 + tier:
				_blade(blades, TAU * i / (7.0 + tier), R * 0.4, R * 0.3)
			n.tracks.append(func(age: float, _d: float) -> void:
				var t := 1.0 - pow(1.0 - clampf(age / 0.35, 0.0, 1.0), 3.0)
				mark.scale = Vector3.ONE * (0.4 + 0.7 * t)
				blades.scale = Vector3.ONE * (1.0 + 2.2 * t)
				blades.rotation.y = age * 6.0)
			VfxParticles.add(n, &"glyphs", element, sqrt(R), R * 0.5, 1.0, true)
		_:
			return false
	n.glow(VfxLib.pal(element)[1], 2.0 + 0.7 * tier, R * 3.0 + 1.5, normal * 0.3, 0.8)
	return true

## Las tres lanzas quedan clavadas un segundo y se quiebran.
static func _stuck(n: VfxNode, R: float, tier: int, face: Basis) -> void:
	E.seed_rng(tier + 4)
	var lances := Node3D.new()
	n.add_child(lances)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		var side := face.x * cos(a) + face.z * sin(a)
		var out := (face.y + side * 0.55).normalized()
		var len_ := R * E.rf(1.8, 2.4)
		var l := _lance(lances, side * R * 0.5 + out * len_ * 0.3, R * 0.14, len_)
		l.basis = Basis.looking_at(-out, Vector3.RIGHT if absf(out.y) > 0.98 else Vector3.UP)
		E.shard(lances, side * R * 0.5, out + side * 1.2, R * 0.12, R * 0.5)
	var broken := [false]
	n.tracks.append(func(age: float, _d: float) -> void:
		if broken[0] or age < 1.0:
			return
		broken[0] = true
		lances.visible = false
		VfxParticles.add(n, &"ice_bits", &"hielo", sqrt(R) * 1.4, R * 0.7, 1.4, true, face.y * R * 0.6))
	VfxParticles.add(n, &"mist", &"hielo", R * 0.8, R * 0.4, 0.5, true, Vector3.ZERO, {"flat": 0.6, "vel": Vector2(0.4, 1.4), "alpha": 0.3})
