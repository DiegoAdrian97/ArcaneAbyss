class_name VfxBeam
extends VfxNode
## Ray between two world points (set_ends). Each element has its own shape; spec.modifier adds a signature.
## Everything is built in beam space: origin at the hand, -Z towards the target.

const Forms := preload("res://src/magic/vfx/vfx_beam_forms.gd")

var element: StringName
var modifier: StringName
var width := 0.1
var from := Vector3.ZERO
var to := Vector3(0, 0, -1)
var _size := 1.0
var _flow := 1.0
var _len := 1.0
var _down := Vector3.DOWN
var _frame := -1
var _rng := RandomNumberGenerator.new()
var _ribbons: VfxRibbon
var _hard: VfxRibbon
var _tube: MeshInstance3D
var _head := Node3D.new()
var _tail := Node3D.new()
var _smoke: GPUParticles3D
## Piezas propias del elemento.
var _bits: Array[MeshInstance3D] = []
var _extra: Array[MeshInstance3D] = []
var _rocks: Array[MeshInstance3D] = []
var _fork: Array[MeshInstance3D] = []
var _motes: Array[MeshInstance3D] = []
var _charge: Array[MeshInstance3D] = []

func _init(element_: StringName = &"arcano", width_: float = 0.1, tier := 0, seconds := 0.0, modifier_: StringName = &"ninguno") -> void:
	super(seconds)
	element = element_
	width = width_
	modifier = modifier_
	_size = 0.82 + 0.07 * tier
	_flow = -1.0 if modifier == &"absorcion" else 1.0
	VfxElements.seed_rng(61)
	add_child(_head)
	add_child(_tail)
	_ribbons = VfxRibbon.new(element, {&"core": 0.25, &"flow": 0.1})
	add_child(_ribbons)
	var k := 0.6 + 0.1 * tier
	match element:
		&"fuego":
			for i in 34 + 2 * tier:
				_bits.append(VfxElements.flame(self, element, Vector3.ZERO, Vector3.FORWARD, 0.1, 0.3, 2.0))
			_smoke = VfxParticles.add(self, &"smoke", element, 0.55 * _size, 0.35, 0.8, false, Vector3.ZERO, {"local": false, "alpha": 0.6})
			VfxParticles.add(_tail, &"embers", element, k, 0.3, 1.0, false, Vector3.ZERO, {"local": false, "vel": Vector2(1.0, 3.0), "spread": 80.0})
		&"hielo":
			for i in 32:
				_bits.append(VfxElements.shard(self, Vector3.ZERO, Vector3.UP, 0.1, 0.3))
			VfxParticles.add(_tail, &"ice_bits", element, k, 0.25, 0.8, false, Vector3.ZERO, {"local": false, "explosive": 0.0})
			VfxParticles.add(_tail, &"mist", element, 0.6, 0.3, 0.5, false, Vector3.ZERO, {"local": false, "flat": 1.0})
		&"electricidad":
			VfxParticles.add(_tail, &"sparks", element, k, 0.05, 0.8, false, Vector3.ZERO, {"local": false, "explosive": 0.0})
			_extra.append(VfxElements.flare(_tail, element, 0.2, 2.4, 1.0))
		&"oscuridad":
			_tube = Forms.tube_node(self, element)
			_smoke = VfxParticles.add(self, &"dark_smoke", element, 0.6 * _size, 0.2, 0.8, false, Vector3.ZERO, {"local": false})
			VfxParticles.add(_tail, &"motes", element, k, 0.2, 0.7, false, Vector3.ZERO, {"local": false})
		&"gravedad":
			for i in 12:
				_bits.append(Forms.ring(self, element))
			for i in 3:
				_extra.append(VfxLib.part(self, &"sphere", VfxLib.mat("distort", {&"mode": 1}), element))
			for i in 9 + tier:
				_rocks.append(VfxElements.rock(self, element, 0.05, Vector3.ZERO, 1.3))
			VfxParticles.add(_tail, &"inward", element, k, 0.7, 1.0)
		_:
			# Láseres de borde duro y aros que no ondulan.
			_hard = VfxRibbon.new(element, {&"core": 0.75, &"flow": 0.0})
			add_child(_hard)
			for i in 3:
				_extra.append(VfxElements.sigil(self, element, 0.2))
			for i in 6:
				_bits.append(VfxLib.part(self, &"ico", VfxLib.mat("orb", {&"mode": 3}), element))
			_extra.append(VfxLib.part(_tail, &"ico", VfxLib.mat("orb", {&"mode": 3}), element, Vector3.ONE * 0.1 * _size))
			_extra.append(VfxElements.sigil(_tail, element, 0.26 * _size))
			VfxParticles.add(_tail, &"glyphs", element, k, 0.25, 0.8, false, Vector3.ZERO, {"local": false})
	match modifier:
		&"explosion":
			_charge.append(VfxElements.orb(_tail, element, 0.1, 2.6))
			_charge.append(VfxElements.flare(_tail, element, 0.3, 2.2, 1.0))
			for i in 2:
				_charge.append(Forms.ring(_tail, element))
		&"encadenamiento":
			for i in 3:
				for j in 4:
					match element:
						&"fuego": _fork.append(VfxElements.flame(self, element, Vector3.ZERO, Vector3.FORWARD, 0.1, 0.3, 2.2))
						&"hielo": _fork.append(VfxElements.shard(self, Vector3.ZERO, Vector3.UP, 0.1, 0.3))
						&"gravedad": _fork.append(Forms.ring(self, element))
				_fork.append(VfxElements.flare(self, element, 0.1 * _size, 2.4, 1.0))
		&"absorcion":
			for i in 12:
				_motes.append(VfxElements.flare(self, element, 0.07 * _size, 2.6, 0.6))
	if element != &"oscuridad" and element != &"gravedad":
		VfxElements.flare(_head, element, width * 0.8, 2.0, 1.0) # a medio metro de los ojos
		VfxElements.flare(_tail, element, width * 2.6, 2.0, 1.0)
	glow(VfxLib.pal(element)[1], 1.4 + 0.3 * tier, 4.0 + tier * 0.5, Vector3(-0.1, 0.25, 0.55)) # hacia atrás: ilumina el dorso de la mano, que si no queda a contraluz
	tracks.append(_animate)

func set_ends(from_: Vector3, to_: Vector3) -> void:
	from = from_
	to = to_
	if not is_inside_tree():
		return
	var d := to - from
	_len = maxf(d.length(), 0.05)
	var dir := d / _len
	var side := dir.cross(Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT).normalized()
	global_transform = Transform3D(Basis(side, side.cross(dir), -dir), from)
	_down = global_basis.inverse() * Vector3.DOWN
	_tail.position = Vector3(0, 0, -_len)
	# Las mallas siguen la mira cada cuadro; la geometría se rehace solo a 24 Hz.
	if _frame < 0:
		_animate(age, 0.0)

## Punto a `u` (0..1) del recorrido, con desvío lateral.
func _at(u: float, x := 0.0, y := 0.0) -> Vector3:
	return Vector3(x, y, -u * _len)

## Reparto de piezas: en un rayo largo se juntan cerca de la mano, que es lo que más se ve.
func _near(u: float) -> float:
	return pow(u, lerpf(1.0, 2.2, clampf((_len - 5.0) / 13.0, 0.0, 1.0)))

static func _hash(i: int, k: int) -> float:
	return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)

static func _place(mi: MeshInstance3D, pos: Vector3, axis: Vector3, thick: float, length: float, twist := 0.0) -> void:
	mi.transform = Transform3D(VfxElements.aim(axis, twist) * Basis.from_scale(Vector3(thick, length, thick)), pos)

func _animate(t: float, _delta: float) -> void:
	if not is_inside_tree():
		return
	# Persistencia: engorda el primer segundo. Instantáneo: se estira desde la mano.
	var g := 1.0
	if modifier == &"persistencia" and life <= 0.0:
		g = 0.4 + 0.6 * smoothstep(0.0, 1.0, t)
	var s := _size * g
	var reach := 1.0 if life <= 0.0 else clampf((t + 0.03) / 0.1, 0.0, 1.0)
	var frame := int(t * 24.0)
	var redraw := frame != _frame
	if redraw:
		_frame = frame
		_rng.seed = frame * 977 + 13
		_ribbons.clear()
	match element:
		&"fuego": _fire(t, s, reach)
		&"hielo": _ice(t, s, g, reach, redraw)
		&"electricidad":
			if redraw:
				_electric(t, s, g, reach)
		&"oscuridad":
			if redraw:
				_shadow(t, s, reach)
		&"gravedad": _gravity(t, s, reach)
		_: _arcane(t, s, g, reach, redraw)
	match modifier:
		&"explosion": _bomb(t, s)
		&"encadenamiento": _forked(t, s, reach, redraw)
		&"absorcion": _returning(t, s)

## Lanzallamas: cono de lenguas que ruedan hacia adelante, sin línea central.
func _fire(t: float, s: float, reach: float) -> void:
	var n := _bits.size()
	for i in n:
		var u := fposmod(float(i) / n + t * 1.5 * _flow, 1.0)
		var mi := _bits[i]
		mi.visible = u <= reach
		var a := _hash(i, 1) * TAU + t * 3.0 + u * 4.0
		var out := Vector3(cos(a), sin(a), 0.0)
		var rad := 0.4 * s * u * sqrt(_hash(i, 2))
		var thick := lerpf(0.02, 0.26 * s, u)
		var length := lerpf(0.22, 0.95 * s, u) * (0.75 + 0.5 * _hash(i, 3))
		var axis := Vector3(0, 0, -_flow) + out * 0.5 + Vector3(0, 0.35 * u, 0)
		# La lengua gira sobre sí misma mientras avanza.
		axis = axis.rotated(out.cross(Vector3.BACK).normalized(), sin(t * 11.0 + i * 2.1) * 0.4 * u)
		_place(mi, _at(_near(u)) + out * rad - axis.normalized() * length * 0.4, axis, thick, length, t * 4.0 + i)
		mi.set_instance_shader_parameter(&"fade", clampf((1.0 - u) * 4.0, 0.0, 1.0))
	_smoke.position = _at(0.72 * reach, 0.0, 0.35 * s)

## Cresta de cristales que brotan de la mano al objetivo y se quiebran.
func _ice(t: float, s: float, g: float, reach: float, redraw: bool) -> void:
	var n := mini(_bits.size(), int(_len * 4.0) + 6)
	for i in _bits.size():
		var mi := _bits[i]
		var u := (i + 0.5) / n
		var up := 0.0
		var broke := 0.0
		if life > 0.0:
			up = clampf((t - u * 0.1) / 0.05, 0.0, 1.0)
			broke = clampf((t - 0.27) / 0.15, 0.0, 1.0)
		else:
			# Una ola recorre la línea y va renovando la cresta.
			var ph := fposmod(t * 1.3 - u * _flow, 1.0)
			up = clampf(ph / 0.09, 0.0, 1.0)
			broke = clampf((ph - 0.72) / 0.28, 0.0, 1.0)
		mi.visible = i < n and up > 0.0 and broke < 1.0
		if not mi.visible:
			continue
		var h := lerpf(0.12, 0.75 * s, pow(u, 0.6)) * (0.6 + 0.8 * _hash(i, 1))
		var lean := (i % 3 - 1) * (0.35 + 0.5 * _hash(i, 2))
		var axis := Vector3(lean, 1.0, -0.55 * _flow)
		var pos := _at(_near(u), lean * 0.08 * s, -0.04) + axis * h * broke * 0.9 + Vector3(sin(i * 5.0), 0, cos(i * 3.0)) * broke * 0.15
		var tall := h * up * (1.0 + 0.4 * sin(up * PI)) * (1.0 - broke)
		_place(mi, pos, axis.rotated(Vector3.BACK, broke * (2.5 if i % 2 == 0 else -2.5)), h * 0.22 * (1.0 - broke * 0.6), maxf(tall, 0.01), i * 1.7)
	if redraw:
		_ribbons.add(PackedVector3Array([_at(0), _at(reach * 0.5), _at(reach)]), width * 0.8 * g, 0.0, true)

## Tronco quebrado, ramas al suelo y destello de retorno desde el objetivo.
func _electric(t: float, s: float, g: float, reach: float) -> void:
	var tip := _at(reach)
	var main := VfxRibbon.jagged(Vector3.ZERO, tip, minf(_len * 0.07, 0.45), 5, _rng)
	_ribbons.add(main, width * 3.6 * g, 0.0, true)
	_ribbons.add(main, width * 1.5 * g, 0.0, true)
	for k in 5:
		var at := main[_rng.randi_range(5, main.size() - 3)]
		var end := at + _down * _rng.randf_range(0.5, 1.3) * s + Vector3(_rng.randf_range(-0.45, 0.45), 0.0, _rng.randf_range(-0.6, 0.2))
		var branch := VfxRibbon.jagged(at, end, 0.22 * s, 4, _rng)
		_ribbons.add(branch, width * 0.9 * g, 0.85)
		_ribbons.add(VfxRibbon.jagged(branch[8], branch[8] + _down * 0.3 * s + Vector3(_rng.randf_range(-0.3, 0.3), 0, -0.2), 0.1, 3, _rng), width * 0.45 * g, 0.9)
	var back := (t - 0.1) / 0.09 if life > 0.0 else fposmod(t * 2.6, 1.0) * 2.0
	var flash := back > 0.0 and back < 1.3
	if flash:
		var head := tip.lerp(Vector3.ZERO, minf(back, 1.0))
		_ribbons.add(VfxRibbon.jagged(tip, head, 0.3, 4, _rng), width * 6.0 * g, 0.6)
	_extra[0].scale = Vector3.ONE * s * (0.4 if flash else 0.18)

## Tentáculo que se estira como látigo, con un bulto que viaja y dedos en la punta.
func _shadow(t: float, s: float, reach: float) -> void:
	var whip := 1.0 + (1.0 - reach) * 2.0
	var path := func(u: float) -> Vector3:
		var amp := 0.3 * s * whip * sin(PI * minf(u, 0.92))
		return _at(u, sin(u * 9.0 - t * 9.0 * _flow) * amp, cos(u * 6.5 - t * 7.0 * _flow) * amp * 0.7)
	var bulge := fposmod(t * (3.6 if life > 0.0 else 1.6) * _flow, 1.0)
	var pts := PackedVector3Array()
	var radii := PackedFloat32Array()
	for i in 29:
		var u := i / 28.0
		pts.append(path.call(u * reach))
		var r := (0.025 + 0.13 * smoothstep(0.0, 0.3, u)) * (1.0 - 0.45 * u)
		radii.append(s * (r + 0.17 * exp(-pow((u - bulge) / 0.07, 2.0)) * minf(u * 3.0, 1.0)))
	var tubes: Array = [[pts, radii]]
	var base: Vector3 = path.call(reach * (1.0 - minf(0.35 / _len, 0.3)))
	var tip := _at(reach)
	for k in 4:
		var a := TAU * k / 4.0 + 0.6 + sin(t * 6.0 + k) * 0.2
		var out := Vector3(cos(a), sin(a), 0.0) * s * 1.2
		var mid := base.lerp(tip, 0.5) + out * 0.5
		var end := tip + out * (0.1 + 0.05 * sin(t * 10.0 + k * 2.0)) + Vector3(0, 0, -0.22)
		var f := PackedVector3Array()
		var fr := PackedFloat32Array()
		for i in 9:
			var v := i / 8.0
			f.append(base.lerp(mid, v).lerp(mid.lerp(end, v), v))
			fr.append(s * 0.08 * (1.0 - v * 0.85))
		tubes.append([f, fr])
	Forms.draw_tubes(_tube, tubes)
	# El humo acompaña al bulto.
	_smoke.position = path.call(bulge * reach)

## Sin línea: aros de compresión que viajan del objetivo a la mano y arrastran escombros.
func _gravity(t: float, s: float, reach: float) -> void:
	var speed := 2.2 if life > 0.0 else 0.9
	for i in _bits.size():
		var u := 1.0 - fposmod(t * speed + float(i) / _bits.size(), 1.0)
		var mi := _bits[i]
		mi.visible = u >= 1.0 - reach
		var rad := lerpf(0.06, 0.4 * s, u) * (1.0 + 0.18 * sin(t * 9.0 + i * 2.0))
		mi.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(rad, rad * 0.7, rad)), _at(_near(u)))
	for i in _extra.size():
		var u := 1.0 - fposmod(t * speed * 0.6 + i / 3.0, 1.0)
		_extra[i].position = _at(_near(u))
		_extra[i].scale = Vector3.ONE * lerpf(0.08, 0.45 * s, u)
	for i in _rocks.size():
		var u := 1.0 - fposmod(t * speed * 0.7 + _hash(i, 1), 1.0)
		var a := i * 2.4 + t * 4.0
		var rad := (0.1 + 0.35 * u) * s
		_rocks[i].position = _at(_near(u), cos(a) * rad, sin(a) * rad)
		_rocks[i].scale = Vector3.ONE * s * (0.03 + 0.06 * _hash(i, 2)) * minf(1.0, u * 4.0)
		_rocks[i].rotation = Vector3(t * 5.0 + i, i, t * 3.0)

## Tres láseres rectos que atraviesan aros rúnicos y convergen en el objetivo.
func _arcane(t: float, s: float, g: float, reach: float, redraw: bool) -> void:
	var spread := func(k: int) -> Vector3:
		var a := TAU * k / 3.0 + PI * 0.5
		return Vector3(cos(a), sin(a), 0.0) * 0.17 * s
	var tip := _at(reach)
	if redraw:
		_hard.clear()
		for k in 3:
			var start: Vector3 = spread.call(k)
			_hard.add(PackedVector3Array([start, start.lerp(tip, 0.5), start.lerp(tip, 0.999)]), width * 0.85 * g, 0.0)
	for i in 3:
		var u: float = [0.2, 0.47, 0.74][i]
		var rad := (0.17 * (1.0 - u) + 0.14) * s
		var seal := _extra[i]
		seal.visible = u <= reach
		var turn := t * (1.6 if i % 2 == 0 else -1.6) * _flow
		seal.transform = Transform3D(Basis(Vector3.BACK, turn) * Basis.from_scale(Vector3.ONE * rad * 1.1), _at(u))
		if redraw and seal.visible:
			var hex := PackedVector3Array()
			for k in 7:
				var a := TAU * k / 6.0 - turn
				hex.append(_at(u, cos(a) * rad * 1.3, sin(a) * rad * 1.3))
			for k in 6:
				_hard.add(PackedVector3Array([hex[k], hex[k + 1]]), 0.035 * s)
	for i in _bits.size():
		var u := fposmod(t * 1.8 * _flow + i / 6.0, 1.0)
		var start: Vector3 = spread.call(i % 3)
		_bits[i].visible = u <= reach
		_bits[i].position = start.lerp(_at(1.0), u)
		_bits[i].scale = Vector3(0.6, 0.6, 1.8) * width * 0.9 * g
	_extra[3].rotation = Vector3(t * 3.0, t * 4.0, 0)
	_extra[4].rotation.z = -t * 2.5

## Explosión: la carga late y crece en la punta.
func _bomb(t: float, s: float) -> void:
	var r := s * (0.1 + 0.3 * minf(t, 0.45)) * (1.0 + 0.35 * sin(t * 45.0))
	_charge[0].scale = Vector3.ONE * r
	_charge[1].scale = Vector3.ONE * r * 2.4
	for i in 2:
		var p := fposmod(t * 4.0 + i * 0.5, 1.0)
		var ring := _charge[2 + i]
		ring.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + i * 0.7) * Basis(Vector3.BACK, i * 1.2) * Basis.from_scale(Vector3.ONE * s * (0.12 + 0.5 * (1.0 - p))), Vector3.ZERO)

## Encadenamiento: la punta se abre en horquilla de tres.
func _forked(t: float, s: float, reach: float, redraw: bool) -> void:
	var u0 := maxf(0.0, 1.0 - 1.5 / _len)
	var prong := func(k: int, v: float) -> Vector3:
		var a := TAU * k / 3.0 + PI / 6.0
		var out := Vector3(cos(a), sin(a), 0.0) * 0.65 * s * pow(v, 1.4)
		return _at(lerpf(u0, 1.0 + 0.3 / _len, v)) + out
	var on := reach >= 1.0
	var per := _fork.size() / 3
	for k in 3:
		for j in per:
			var mi := _fork[k * per + j]
			mi.visible = on
			if j == per - 1:
				mi.position = prong.call(k, 1.0)
				continue
			var v := fposmod((j + 0.5) / (per - 1) + (t * 1.5 * _flow if element != &"hielo" else 0.0), 1.0)
			var pos: Vector3 = prong.call(k, v)
			var axis: Vector3 = prong.call(k, minf(v + 0.1, 1.0)) - prong.call(k, maxf(v - 0.1, 0.0))
			if element == &"gravedad":
				mi.transform = Transform3D(VfxElements.aim(axis) * Basis.from_scale(Vector3.ONE * s * (0.07 + 0.08 * v)), pos)
			else:
				_place(mi, pos, axis, s * 0.07, s * 0.3)
	if not on or not redraw or element == &"gravedad" or element == &"fuego":
		return
	for k in 3:
		var pts := PackedVector3Array()
		for i in 9:
			pts.append(prong.call(k, i / 8.0))
		if element == &"electricidad":
			pts = VfxRibbon.jagged(pts[0], pts[8], 0.2, 4, _rng)
		_ribbons.add(pts, width * (2.6 if element == &"oscuridad" else 1.4), 0.5)

## Absorción: motas que vuelven en espiral hacia la mano.
func _returning(t: float, s: float) -> void:
	for i in _motes.size():
		var u := 1.0 - fposmod(t * 1.7 + float(i) / _motes.size(), 1.0)
		var a := i * 2.4 + u * 9.0
		var rad := (0.12 + 0.3 * sin(u * PI)) * s
		_motes[i].position = _at(u, cos(a) * rad, sin(a) * rad)
		_motes[i].scale = Vector3.ONE * s * (0.05 + 0.05 * u)
