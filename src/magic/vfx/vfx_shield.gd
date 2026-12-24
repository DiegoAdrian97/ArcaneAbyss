class_name VfxShield
extends VfxNode
## Escudo por elemento (el hexágono es solo de arcano). La capacidad se lee en cuántas piezas quedan
## y el modificador en una capa extra. Con la cámara adentro (primera persona) se aplasta y baja
## para no cruzar la mira.

var element: StringName
var radius := 1.3
var dome: MeshInstance3D
var _body := Node3D.new()
var _mark := Node3D.new()
var _ratio := 1.0
var _hit_age := 10.0
var _hit_dir := Vector3.FORWARD
var _inside := false
var _lens: Node3D
## Grupos de piezas que se van apagando con la capacidad.
var _pools: Array[Array] = []

func _init(element_: StringName = &"arcano", radius_: float = 1.6, tier := 0, modifier := &"ninguno") -> void:
	super(0.0)
	element = element_
	radius = maxf(radius_ * 0.75, 1.0)
	add_to_group(&"vfx_shields")
	add_child(_body)
	var k := 1.0 + 0.08 * tier
	match element:
		&"fuego":
			_fire(k)
		&"hielo":
			_ice(k)
		&"electricidad":
			_cage(k, tier)
		&"oscuridad":
			_shroud(k)
		&"gravedad":
			_belts(k, tier)
		_:
			_hex(k, tier)
	match modifier:
		&"explosion":
			_charge(k)
		&"encadenamiento":
			_chains(k)
		&"persistencia":
			_layer(k)
		&"absorcion":
			_intake(k)
	_build_mark(k)
	glow(VfxLib.pal(element)[1], 0.8 + 0.2 * tier, radius * 3.0, Vector3(0, -0.5, 0))
	tracks.append(_update)

func strike(at: Vector3) -> void:
	_hit_dir = (at - global_position).normalized()
	_hit_age = 0.0
	_mark.global_position = global_position + _hit_dir * radius
	var side := _hit_dir.cross(Vector3.UP)
	if side.length_squared() > 0.001:
		_mark.global_basis = Basis(side.normalized(), _hit_dir, side.normalized().cross(_hit_dir))

func strength(ratio: float) -> void:
	_ratio = clampf(ratio, 0.0, 1.0)
	for pool: Array in _pools:
		var left := ceili(pool.size() * _ratio)
		for i in pool.size():
			(pool[i] as Node3D).visible = i < left
	if dome:
		dome.set_instance_shader_parameter(&"strength", _ratio)

func _update(_age: float, delta: float) -> void:
	_hit_age += delta
	_mark.visible = _hit_age < 0.3
	_mark.scale = Vector3.ONE * (0.5 + _hit_age * 3.0)
	if dome:
		var local := dome.global_basis.orthonormalized().inverse() * _hit_dir if dome.is_inside_tree() else _hit_dir
		dome.set_instance_shader_parameter(&"hit", Vector4(local.x, local.y, local.z, _hit_age))
	if _inside or not is_inside_tree():
		return
	var cam := get_viewport().get_camera_3d()
	if cam and cam.global_position.distance_to(global_position) < radius:
		_inside = true
		_body.scale = Vector3(1.0, 0.55, 1.0)
		# Estos dos van a la altura de la cintura: más abajo no se ven desde los ojos.
		_body.position.y = {&"gravedad": 0.02, &"electricidad": -0.02}.get(element, -0.22)
		if _lens: # vista desde adentro es una franja azul de lado a lado
			_lens.visible = false
		for mi: Node in _body.find_children("*", "MeshInstance3D", true, false):
			if mi != dome:
				mi.set_meta(&"own_fade", true)
				(mi as MeshInstance3D).set_instance_shader_parameter(&"fade", 0.6)

func _node(parent: Node3D, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n

func _around(i: int, count: int) -> Vector3:
	return Vector3(cos(TAU * i / count), 0.0, sin(TAU * i / count))

## Dos aros de llamas cruzados.
func _fire(k: float) -> void:
	for tilt: float in [0.45, -0.45]:
		var frame := _node(_body, Vector3(0, -0.18, 0))
		frame.rotation = Vector3(tilt * 0.4, 0.0, tilt)
		var ring := _node(frame)
		var trace := VfxRibbon.new(element, {&"core": 0.2, &"flow": 0.7})
		ring.add_child(trace)
		trace.add(VfxField.circle(radius), 0.09)
		var flames: Array[Node3D] = []
		for i in 12:
			var p := _around(i, 12)
			var f := VfxElements.flame(ring, element, p * radius, Vector3(p.z, 0.55, -p.x), 0.11 * k, 0.55 * k, 2.0)
			flames.append(f)
		_pools.append(flames)
		# El segundo aro se apaga a media capacidad.
		if tilt < 0.0:
			_pools.append([frame, Node3D.new()])
			_body.add_child(_pools.back()[1])
		VfxElements.spin(self, ring, Vector3.UP, 2.6 * signf(tilt))
	VfxParticles.add(_body, &"embers", element, k, radius * 0.9, 0.5, false, Vector3(0, -0.5, 0), {"flat": 0.2})

## Seis placas facetadas con huecos.
func _ice(k: float) -> void:
	var plates: Array[Node3D] = []
	var ring := _node(_body)
	for i in 6:
		var p := _around(i, 6)
		var plate := _node(ring, p * radius)
		plate.rotation.y = atan2(p.x, p.z)
		var slab := VfxLib.part(plate, &"shard", VfxLib.mat("crystal", {&"opacity": 0.62}), &"hielo", Vector3(0.36, 1.35, 0.07), Vector3(0, -0.75, 0))
		slab.set_instance_shader_parameter(&"seed", i * 0.17)
		for x: float in [-0.2, 0.2]:
			VfxElements.shard(plate, Vector3(x, -0.75, 0), Vector3(x * 0.8, 1, 0), 0.09 * k, 0.62 * k)
		plates.append(plate)
	# Se rompen salteadas, no en abanico.
	_pools.append([plates[0], plates[3], plates[1], plates[4], plates[2], plates[5]])
	VfxParticles.add(_body, &"glints", &"hielo", k, radius, 0.6, false, Vector3(0, -0.3, 0), {"flat": 0.5})

## Jaula de arcos verticales entre cuatro nodos que orbitan.
func _cage(k: float, tier: int) -> void:
	for i in 4:
		var p := _around(i, 4)
		var pivot := _node(_body)
		VfxElements.orb(pivot, element, 0.11 * k, 2.8, p * radius)
		VfxElements.flare(pivot, element, 0.26 * k, 1.6, 1.0, p * radius)
		VfxElements.spin(self, pivot, Vector3.UP, 1.4)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	VfxElements.bolts(self, element, 0.45, func(t: float) -> Array:
		var out: Array = []
		var turn := t * 1.4
		var sq := 0.3 if _inside else 1.0
		var down := Vector3(0, -0.02 if _inside else 0.0, 0)
		# Cada nodo tira un arco hacia arriba, uno hacia abajo y uno al vecino.
		for i in ceili(12 * _ratio):
			var a := TAU * (i % 4) / 4.0 - turn
			var node := Vector3(cos(a), 0, sin(a)) * radius
			var to: Vector3
			match i / 4:
				0:
					to = node * 0.45 + Vector3(0, 0.95, 0) * sq
				1:
					to = node * 0.75 + Vector3(0, -0.95, 0) * sq
				_:
					to = Vector3(cos(a + PI * 0.5), 0, sin(a + PI * 0.5)) * radius + Vector3(0, rng.randf_range(-0.25, 0.1), 0)
			out.append([node + down, to + down, 0.05 * k])
		return out, 18.0, 1 if tier >= 2 else 0)

## Manto de jirones que suben y envuelven, con tres ánimas.
func _shroud(k: float) -> void:
	var cloth := VfxRibbon.new(element, {&"core": 0.1, &"flow": 0.55, &"nscale": 0.8})
	_body.add_child(cloth)
	var state := [-1]
	tracks.append(func(age: float, _d: float) -> void:
		if int(age * 22.0) == state[0]:
			return
		state[0] = int(age * 22.0)
		cloth.clear()
		for i in ceili(13 * _ratio):
			var rise := fposmod(age * 0.35 + i * 0.618, 1.0)
			var pts := PackedVector3Array()
			for j in 10:
				var t := j / 9.0
				var a := i * 2.39996 + t * 1.6 + age * 0.8
				var r := radius * (1.0 - 0.18 * t) + sin(t * 9.0 - age * 5.0 + i) * 0.08
				pts.append(Vector3(cos(a) * r, -1.0 + rise * 0.5 + t * (0.55 + 0.5 * rise), sin(a) * r))
			cloth.add(pts, 0.24 * k, 0.9))
	var wraiths: Array[Node3D] = []
	var orbit := _node(_body)
	for i in 3:
		var w := _node(orbit, _around(i, 3) * radius * 1.05 + Vector3(0, -0.05, 0))
		var head := VfxElements.orb(w, element, 0.17 * k, 2.2)
		head.scale.y *= 1.25
		for x: float in [-0.065, 0.065]:
			VfxElements.flare(w, element, 0.09 * k, 3.2, 0.0, _around(i, 3) * 0.17 * k + Vector3(-_around(i, 3).z, 0, _around(i, 3).x) * x + Vector3(0, 0.03, 0))
		wraiths.append(w)
	_pools.append(wraiths)
	VfxElements.spin(self, orbit, Vector3.UP, -1.6)
	VfxParticles.add(_body, &"dark_smoke", element, 1.0, radius * 0.9, 0.7, false, Vector3(0, -0.75, 0), {"flat": 0.2, "radial": 0.0})

## Dos cinturones de rocas y lente de distorsión.
func _belts(k: float, tier: int) -> void:
	_lens = VfxLib.part(_body, &"sphere", VfxLib.mat("distort", {&"mode": 1}), element, Vector3.ONE * radius * 1.05, Vector3.ZERO, {&"power": 0.7})
	var belts: Array[Node3D] = []
	for b in 2:
		var frame := _node(_body, Vector3(0, -0.15 - b * 0.15, 0))
		frame.rotation.z = 0.42 if b == 0 else -0.42
		var belt := _node(frame)
		var trace := VfxRibbon.new(element, {&"core": 0.2, &"flow": 0.4})
		belt.add_child(trace)
		trace.add(VfxField.circle(radius), 0.035)
		var rocks: Array[Node3D] = []
		var count := 8 + tier / 2
		for i in count:
			rocks.append(VfxElements.rock(belt, element, VfxElements.rf(0.08, 0.17) * k, _around(i, count) * radius * VfxElements.rf(0.94, 1.08), 1.3))
		_pools.append(rocks)
		belts.append(frame)
		VfxElements.spin(self, belt, Vector3.UP, 1.8 if b == 0 else -2.4)
	_pools.append(belts)

## Esfera hexagonal con sellos: exclusiva de arcano.
func _hex(k: float, tier: int) -> void:
	dome = VfxLib.part(_body, &"sphere", VfxLib.mat("shield", {&"rune_tex": VfxLib.sigil(element)}), element, Vector3.ONE * radius)
	var sats := _node(_body, Vector3(0, -radius * 0.42, 0))
	var seals: Array[Node3D] = []
	var count := 3 + tier / 2
	for i in count:
		var g := VfxElements.sigil(sats, element, 0.22 * k, _around(i, count) * radius * 1.02)
		g.rotation.y = -TAU * i / count + PI * 0.5
		seals.append(g)
	_pools.append(seals)
	VfxElements.spin(self, sats, Vector3.UP, 1.3)

## Explosión: carga que crece adentro.
func _charge(k: float) -> void:
	var charge := _node(_body, Vector3(0, -0.15, 0))
	VfxElements.orb(charge, element, 1.0, 2.4)
	VfxElements.flare(charge, element, 1.9, 1.2, 1.0)
	tracks.append(func(age: float, _d: float) -> void:
		var t := clampf(age / 5.0, 0.0, 1.0)
		charge.scale = Vector3.ONE * (0.3 + 0.28 * t) * k * (1.0 + 0.1 * sin(age * (6.0 + 14.0 * t))))

## Encadenamiento: eslabones colgando.
func _chains(k: float) -> void:
	var links := VfxRibbon.new(element, {&"core": 0.35, &"flow": 0.0})
	var hang := _node(_body)
	hang.add_child(links)
	for c in 6:
		var p := _around(c, 6) * radius * 1.08
		var side := Vector3(-p.z, 0, p.x).normalized()
		for i in 5:
			var mid := p + Vector3(0, 0.1 - i * 0.19, 0)
			var wide := (side if i % 2 == 0 else p.normalized()) * 0.075 * k
			var pts := PackedVector3Array()
			for j in 11:
				var a := TAU * j / 10.0
				pts.append(mid + wide * cos(a) + Vector3(0, 0.13 * sin(a), 0))
			links.add(pts, 0.04 * k)
	VfxElements.spin(self, hang, Vector3.UP, -0.5)

## Persistencia: segunda capa exterior, contrarrotando.
func _layer(k: float) -> void:
	var outer := _node(_body, Vector3(0, -0.6, 0))
	var R := radius * 1.25
	for y: float in [0.0, 0.34]:
		var trace := VfxRibbon.new(element, {&"core": 0.25, &"flow": 0.15})
		outer.add_child(trace)
		trace.add(VfxField.circle(R, y), 0.05 * k)
	var mat := VfxLib.mat("orb", {&"mode": 3})
	for i in 10:
		var p := _around(i, 10) * R
		VfxLib.part(outer, &"shard", mat, element, Vector3(0.07, 0.34, 0.07) * k, p)
	VfxElements.spin(self, outer, Vector3.UP, -1.0)

## Absorción: hilos que entran desde afuera.
func _intake(k: float) -> void:
	VfxElements.strands(self, element, 9, 0.09 * k, func(i: int, t: float, age: float) -> Vector3:
		var head := 1.0 - fposmod(age * 0.9 + i * 0.618, 1.0)
		var f := head + t * 0.35
		var a := i * 2.39996 + f * 1.4
		var r := radius * (0.35 + 1.35 * f)
		return Vector3(cos(a) * r, -0.35 - 0.2 * sin(i * 1.9) - (0.2 if _inside else 0.0), sin(a) * r), {&"flow": 0.1, &"core": 0.3})
	VfxParticles.add(_body, &"inward", element, k, radius * 1.4, 0.6, false, Vector3(0, -0.3, 0), {"flat": 0.6})

## Marca del golpe, con la materia del elemento (Y = hacia afuera).
func _build_mark(k: float) -> void:
	_mark.top_level = true
	_mark.visible = false
	add_child(_mark)
	VfxElements.flare(_mark, element, 0.22 * k, 2.2, 1.0)
	for i in 5:
		var p := _around(i, 5)
		var d := p + Vector3(0, 0.5, 0)
		match element:
			&"fuego":
				VfxElements.flame(_mark, element, p * 0.08, d, 0.09, 0.4)
			&"hielo":
				VfxElements.shard(_mark, p * 0.08, d, 0.06, 0.34)
			&"gravedad":
				VfxElements.rock(_mark, element, 0.07, p * 0.26)
			_:
				var zap := VfxRibbon.new(element, {&"core": 0.3, &"flow": 0.1})
				_mark.add_child(zap)
				var bend := p * 0.2 + Vector3(-p.z, 0.3, p.x) * (0.12 if element == &"electricidad" else 0.05)
				zap.add(PackedVector3Array([Vector3.ZERO, bend, p * 0.42]), 0.06, 0.8)
