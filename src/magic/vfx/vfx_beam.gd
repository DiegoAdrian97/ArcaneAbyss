class_name VfxBeam
extends VfxNode
## Sustained ray between two world points (set_ends). Geometry is rebuilt in world space.

var element: StringName
var width := 0.1
var from := Vector3.ZERO
var to := Vector3(0, 0, -1)
var _outer: VfxRibbon
var _inner: VfxRibbon
var _strands: VfxRibbon
var _head := Node3D.new()
var _tail := Node3D.new()
var _beads: Array[Node3D] = []
var _rng := RandomNumberGenerator.new()
var _frame := -1

func _init(element_: StringName = &"arcano", width_: float = 0.1, tier := 0, seconds := 0.0) -> void:
	super(seconds)
	element = element_
	width = width_
	var flow: float = {&"fuego": 0.9, &"oscuridad": 0.8, &"gravedad": 0.45, &"hielo": 0.3}.get(element, 0.15)
	_outer = VfxRibbon.new(element, {&"core": 0.0, &"flow": flow, &"nscale": 0.6, &"speed": 2.6})
	_inner = VfxRibbon.new(element, {&"core": 0.5, &"flow": flow * 0.35, &"nscale": 0.9, &"speed": 4.0})
	_strands = VfxRibbon.new(element, {&"core": 0.3, &"flow": 0.1})
	for r: VfxRibbon in [_outer, _inner, _strands]:
		r.top_level = true
		add_child(r)
	_outer.set_instance_shader_parameter(&"boost", 1.8)
	if element == &"oscuridad":
		_inner.set_instance_shader_parameter(&"col_core", Color(0.01, 0.0, 0.02))
	add_child(_head)
	add_child(_tail)
	_head.top_level = true
	_tail.top_level = true
	VfxElements.flare(_head, element, width * 4.5, 2.0, 1.0)
	VfxElements.flare(_tail, element, width * 6.5, 2.0, 1.0)
	var k := 0.7 + 0.1 * tier
	match element:
		&"fuego":
			VfxParticles.add(_tail, &"embers", element, k, 0.15, 1.0, false, Vector3.ZERO, {"local": false, "vel": Vector2(1.0, 3.5), "spread": 110.0})
			VfxParticles.add(_tail, &"flames", element, k * 1.3, 0.2, 0.8, false, Vector3.ZERO, {"local": false})
		&"hielo":
			VfxParticles.add(_tail, &"ice_bits", element, k, 0.1, 0.8, false, Vector3.ZERO, {"local": false, "explosive": 0.0})
			VfxParticles.add(_tail, &"mist", element, 0.6, 0.2, 0.6, false, Vector3.ZERO, {"flat": 1.0})
		&"electricidad":
			VfxParticles.add(_tail, &"sparks", element, k, 0.05, 0.8, false, Vector3.ZERO, {"local": false, "explosive": 0.0})
		&"oscuridad":
			VfxParticles.add(_tail, &"dark_smoke", element, 1.0 * k, 0.35, 1.0)
		&"gravedad":
			VfxParticles.add(_tail, &"inward", element, k, 0.7, 1.0)
		_:
			VfxParticles.add(_tail, &"glyphs", element, k, 0.25, 0.8, false, Vector3.ZERO, {"local": false})
			for i in 3:
				var s := VfxElements.sigil(self, element, width * (3.6 - i * 0.7))
				s.top_level = true
				_beads.append(s)
	for i in 0 if element != &"gravedad" else 4:
		var ring := VfxLib.part(self, &"torus", VfxLib.mat("orb", {&"mode": 2}), element, Vector3.ONE * width * 2.4)
		ring.top_level = true
		_beads.append(ring)
	for i in 0 if element != &"hielo" else 7:
		var s := VfxElements.shard(self, Vector3.ZERO, Vector3.UP, width * 0.6, width * 3.0)
		s.top_level = true
		_beads.append(s)
	glow(VfxLib.pal(element)[1], 1.4 + 0.3 * tier, 4.0 + tier * 0.5)
	tracks.append(_rebuild)

func set_ends(from_: Vector3, to_: Vector3) -> void:
	from = from_
	to = to_
	_frame = -1
	_rebuild(age, 0.0)

func _rebuild(t: float, _delta: float) -> void:
	if not is_inside_tree():
		return
	var d := to - from
	var length := maxf(d.length(), 0.05)
	var dir := d / length
	var side := dir.cross(Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT).normalized()
	var up := side.cross(dir)
	global_position = from
	_head.global_position = from
	_tail.global_position = to - dir * 0.1
	var frame := int(t * 24.0)
	if frame != _frame:
		_frame = frame
		_rng.seed = frame * 977 + 13
		var n := clampi(int(length * 2.5), 6, 32)
		var pts := PackedVector3Array()
		for i in n + 1:
			pts.append(from + d * (float(i) / n))
		_outer.clear()
		_inner.clear()
		_strands.clear()
		if element == &"electricidad":
			var main := VfxRibbon.jagged(from, to, minf(length * 0.07, 0.5), 5, _rng)
			_outer.add(main, width * 3.5)
			_inner.add(main, width * 1.3)
			for k in 3:
				_strands.add(VfxRibbon.jagged(from, to, minf(length * 0.13, 0.9), 5, _rng), width * 0.55)
			for k in 4:
				var at := main[_rng.randi_range(3, main.size() - 4)]
				_strands.add(VfxRibbon.jagged(at, at + (dir * 0.6 + side * _rng.randf_range(-1, 1) + up * _rng.randf_range(-1, 1)).normalized() * 0.9, 0.2, 3, _rng), width * 0.4, 0.9)
		else:
			_outer.add(pts, width * (4.6 if element == &"fuego" else 3.4), 0.0, true)
			_inner.add(pts, width * 1.25, 0.0, true)
			var helix: int = {&"arcano": 2, &"oscuridad": 3, &"gravedad": 2, &"hielo": 2, &"fuego": 0}.get(element, 2)
			for k in helix:
				var spiral := PackedVector3Array()
				var m := clampi(int(length * 8.0), 16, 96)
				for i in m + 1:
					var u := float(i) / m
					var a := u * length * 2.6 - t * 9.0 + TAU * k / helix
					var rad := width * 2.2 * minf(1.0, minf(u, 1.0 - u) * 8.0)
					spiral.append(from + d * u + (side * cos(a) + up * sin(a)) * rad)
				_strands.add(spiral, width * 0.45)
	for i in _beads.size():
		var u := fposmod((i + 0.5) / _beads.size() + t * 0.5, 1.0) if element != &"arcano" else [0.04, 0.5, 0.97][i] as float
		var b := Basis.looking_at(dir, up)
		var s := _beads[i].scale
		if element == &"hielo":
			var a := i * 2.4
			var out := (side * cos(a) + up * sin(a))
			b = VfxElements.aim(out + dir * 1.2)
			_beads[i].global_transform = Transform3D(b.scaled_local(s), from + d * u + out * width)
		else:
			if element == &"gravedad":
				b = b * Basis(Vector3.RIGHT, PI * 0.5)
			else:
				b = b * Basis(Vector3.BACK, t * (2.0 + i))
			_beads[i].global_transform = Transform3D(b.scaled_local(s), from + d * u)
