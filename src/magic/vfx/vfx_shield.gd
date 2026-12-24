class_name VfxShield
extends VfxNode
## Hex ward around the holder: impact ripples, cracks as the pool drains, element satellites below eye level.

var dome: MeshInstance3D
var element: StringName
var radius := 1.3
var _hit_age := 10.0
var _hit_dir := Vector3.FORWARD

func _init(element_: StringName = &"arcano", radius_: float = 1.6, tier := 0) -> void:
	super(0.0)
	element = element_
	radius = maxf(radius_ * 0.75, 1.0)
	add_to_group(&"vfx_shields")
	dome = VfxLib.part(self, &"sphere", VfxLib.mat("shield", {&"rune_tex": VfxLib.sigil(element)}), element, Vector3.ONE * radius)
	var k := 1.0 + 0.1 * tier
	var sats := Node3D.new()
	sats.position.y = -radius * 0.42
	add_child(sats)
	var count := 3 + tier / 2
	for i in count:
		var a := TAU * i / count
		var p := Vector3(cos(a), 0.0, sin(a)) * radius * 0.96
		var s := Node3D.new()
		s.position = p
		sats.add_child(s)
		match element:
			&"fuego":
				VfxElements.orb(s, element, 0.07 * k, 2.4)
				VfxElements.flame(s, element, Vector3.ZERO, Vector3(sin(a), 0.5, -cos(a)), 0.09 * k, 0.42 * k)
			&"hielo":
				VfxElements.shard(s, Vector3(0, -0.2, 0) * k, Vector3.UP + p * 0.2, 0.08 * k, 0.45 * k)
			&"electricidad":
				VfxElements.orb(s, element, 0.06 * k, 2.8)
			&"oscuridad":
				VfxElements.orb(s, element, 0.11 * k, 2.2)
			&"gravedad":
				VfxElements.rock(s, element, 0.11 * k, Vector3.ZERO)
			_:
				var g := VfxElements.sigil(s, element, 0.19 * k)
				g.rotation.y = -a + PI * 0.5
	VfxElements.spin(self, sats, Vector3.UP, 1.3)
	if element == &"electricidad":
		var rng := RandomNumberGenerator.new()
		rng.seed = 9
		VfxElements.bolts(self, element, 1.2, func(_t: float) -> Array:
			var out: Array = []
			for i in 3:
				var a := rng.randf() * TAU
				var p := Vector3(cos(a), -0.55, sin(a)).normalized() * radius
				var q := Vector3(cos(a + 0.9), rng.randf_range(-0.6, 0.1), sin(a + 0.9)).normalized() * radius
				out.append([p, q, 0.035 * k])
			return out, 20.0, 1)
	glow(VfxLib.pal(element)[1], 0.8 + 0.2 * tier, radius * 3.0, Vector3(0, -0.5, 0))
	tracks.append(func(_a: float, delta: float) -> void:
		_hit_age += delta
		var local := dome.global_basis.orthonormalized().inverse() * _hit_dir if dome.is_inside_tree() else _hit_dir
		dome.set_instance_shader_parameter(&"hit", Vector4(local.x, local.y, local.z, _hit_age)))

func strike(at: Vector3) -> void:
	_hit_dir = (at - global_position).normalized()
	_hit_age = 0.0

func strength(ratio: float) -> void:
	dome.set_instance_shader_parameter(&"strength", clampf(ratio, 0.0, 1.0))
