class_name EnemyPlaceholder
extends RefCounted
## Modelo provisional por arquetipo: silueta legible con primitivas y las animaciones lógicas.

const ANIMS := {
	&"idle": [1.6, true, [[0.0, 0.0, 0.0], [0.5, 0.05, 0.0], [1.0, 0.0, 0.0]]],
	&"walk": [0.7, true, [[0.0, 0.0, -0.04], [0.5, 0.08, 0.04], [1.0, 0.0, -0.04]]],
	&"run": [0.4, true, [[0.0, 0.0, -0.18], [0.5, 0.12, -0.1], [1.0, 0.0, -0.18]]],
	&"attack_a": [1.0, false, [[0.0, 0.0, 0.0], [0.8, 0.05, 0.3], [1.0, 0.0, -0.45]]],
	&"attack_b": [1.0, false, [[0.0, 0.0, 0.0], [0.8, -0.25, 0.15], [1.0, 0.25, -0.5]]],
	&"attack_c": [1.0, false, [[0.0, 0.0, 0.0], [0.8, 0.35, 0.35], [1.0, -0.1, -0.6]]],
	&"cast": [1.0, false, [[0.0, 0.0, 0.0], [0.8, 0.2, 0.18], [1.0, 0.0, -0.2]]],
	&"cast_big": [1.0, false, [[0.0, 0.0, 0.0], [0.8, 0.5, 0.25], [1.0, 0.0, -0.3]]],
	&"summon": [1.0, false, [[0.0, 0.0, 0.0], [0.5, 0.45, 0.3], [1.0, 0.45, 0.3]]],
	&"hit": [0.25, false, [[0.0, 0.0, 0.0], [0.3, 0.0, 0.2], [1.0, 0.0, 0.0]]],
	&"stagger": [0.9, false, [[0.0, 0.0, 0.0], [0.2, -0.1, 0.45], [1.0, 0.0, 0.0]]],
	&"block": [0.5, false, [[0.0, 0.0, 0.0], [0.4, -0.1, -0.15], [1.0, -0.1, -0.15]]],
	&"death": [1.2, false, [[0.0, 0.0, 0.0], [0.6, -0.25, 1.0], [1.0, -0.45, 1.45]]],
	&"spawn": [1.0, false, [[0.0, -1.2, 0.0], [1.0, 0.0, 0.0]]],
	&"taunt": [0.8, false, [[0.0, 0.0, 0.0], [0.3, 0.12, 0.25], [0.6, 0.0, -0.15], [1.0, 0.0, 0.0]]],
	&"dodge": [0.4, false, [[0.0, 0.0, 0.0], [0.5, -0.3, -0.3], [1.0, 0.0, 0.0]]],
}

const BONE := Color(0.72, 0.67, 0.55)
const DARK := Color(0.11, 0.1, 0.12)
const IRON := Color(0.24, 0.25, 0.28)

static func build(def: EnemyDefinition, height: float) -> Node3D:
	var root := Node3D.new()
	root.name = "modelo"
	var rig := Node3D.new()
	rig.name = "rig"
	root.add_child(rig)
	var h := height
	match String(def.id).get_slice("_", 0):
		"acechador":
			var fur := Color(0.16, 0.12, 0.13)
			_box(rig, Vector3(0.6, 0.45, 1.25), Vector3(0, 0.72, 0.05), fur)
			_box(rig, Vector3(0.42, 0.36, 0.5), Vector3(0, 0.92, -0.78), fur)
			_cone(rig, 0.09, 0.4, Vector3(0.14, 1.18, -0.7), BONE)
			_cone(rig, 0.09, 0.4, Vector3(-0.14, 1.18, -0.7), BONE)
			for i in 4:
				_cone(rig, 0.1, 0.35 - i * 0.04, Vector3(0, 1.08, -0.35 + i * 0.3), BONE)
			for x: float in [-0.3, 0.3]:
				for z: float in [-0.42, 0.5]:
					_box(rig, Vector3(0.14, 0.58, 0.16), Vector3(x, 0.29, z), DARK)
				_ball(rig, 0.05, Vector3(x * 0.4, 0.97, -1.03), Color(1.0, 0.3, 0.05), 5.0)
			_box(rig, Vector3(0.1, 0.1, 0.8), Vector3(0, 0.85, 1.0), DARK)
		"guardian", "custodio", "coloso":
			var stone := Color(0.27, 0.25, 0.23) if def.id != &"coloso_prismatico" else Color(0.32, 0.3, 0.45)
			_box(rig, Vector3(h * 0.5, h * 0.38, h * 0.3), Vector3(0, h * 0.58, 0), stone)
			_box(rig, Vector3(h * 0.18, h * 0.15, h * 0.17), Vector3(0, h * 0.86, -h * 0.04), IRON)
			_box(rig, Vector3(h * 0.13, h * 0.025, 0.04), Vector3(0, h * 0.87, -h * 0.13), Color(1.0, 0.5, 0.1), 4.0)
			for x: float in [-1.0, 1.0]:
				_box(rig, Vector3(h * 0.16, h * 0.39, h * 0.18), Vector3(x * h * 0.14, h * 0.2, 0), DARK)
				_box(rig, Vector3(h * 0.14, h * 0.45, h * 0.15), Vector3(x * h * 0.33, h * 0.5, 0), stone)
				_ball(rig, h * 0.11, Vector3(x * h * 0.29, h * 0.76, 0), IRON)
			if def.id == &"coloso_prismatico":
				for i in 7:
					_cone(rig, h * 0.06, h * 0.25, Vector3(sin(i * 2.4) * h * 0.22, h * (0.8 + 0.03 * (i % 3)), cos(i * 2.4) * h * 0.14), Color(0.6, 0.35, 1.0), 1.8)
			else:
				_box(rig, Vector3(h * 0.36, h * 0.55, h * 0.05), Vector3(-h * 0.3, h * 0.45, -h * 0.24), IRON)
				_box(rig, Vector3(h * 0.05, h * 0.55, h * 0.06), Vector3(-h * 0.3, h * 0.45, -h * 0.27), Color(0.55, 0.42, 0.2))
			_ball(rig, h * 0.09, Vector3(0, h * 0.62, h * 0.16), Color(1.0, 0.55, 0.12), 6.0).name = "nucleo"
			if def.id == &"custodio":
				for i in 5:
					_cone(rig, h * 0.035, h * 0.14, Vector3((i - 2) * h * 0.06, h * 0.98, -h * 0.02), Color(1.0, 0.35, 0.05), 3.0)
		"madre":
			var flesh := Color(0.14, 0.2, 0.17)
			_cone(rig, h * 0.42, h * 0.6, Vector3(0, h * 0.3, 0), flesh)
			_ball(rig, h * 0.24, Vector3(0, h * 0.68, 0), flesh)
			_ball(rig, h * 0.1, Vector3(0, h * 0.72, -h * 0.2), Color(0.5, 1.0, 0.75), 3.0)
			for i in 8:
				var a := TAU * i / 8.0
				_cone(rig, h * 0.05, h * 0.45, Vector3(cos(a) * h * 0.4, h * 0.22, sin(a) * h * 0.4), DARK)
				_ball(rig, h * 0.04, Vector3(cos(a) * h * 0.24, h * 0.55, sin(a) * h * 0.24), Color(0.6, 0.9, 0.8), 2.0)
		"esbirro":
			_box(rig, Vector3(0.34, 0.45, 0.2), Vector3(0, h * 0.62, 0), BONE)
			_ball(rig, 0.16, Vector3(0, h * 0.91, -0.03), BONE)
			_box(rig, Vector3(0.18, 0.04, 0.03), Vector3(0, h * 0.92, -0.18), Color(0.3, 1.0, 0.6), 4.0)
			for x: float in [-1.0, 1.0]:
				_box(rig, Vector3(0.07, h * 0.45, 0.07), Vector3(x * 0.12, h * 0.23, 0), BONE)
				_box(rig, Vector3(0.06, 0.55, 0.06), Vector3(x * 0.25, h * 0.55, 0), BONE)
			_box(rig, Vector3(0.05, 0.7, 0.1), Vector3(0.3, h * 0.6, -0.25), IRON)
		"espectro":
			var veil := Color(0.2, 0.3, 0.42)
			_cone(rig, h * 0.24, h * 0.62, Vector3(0, h * 0.45, 0), veil).rotation.x = PI
			_ball(rig, h * 0.12, Vector3(0, h * 0.84, 0), DARK)
			for x: float in [-1.0, 1.0]:
				_ball(rig, 0.045, Vector3(x * 0.08, h * 0.86, -h * 0.11), Color(0.4, 0.95, 1.0), 6.0)
				_box(rig, Vector3(0.08, 0.08, 0.7), Vector3(x * h * 0.22, h * 0.6, -0.3), veil)
				for i in 3:
					_cone(rig, 0.02, 0.22, Vector3(x * h * 0.22 + (i - 1) * 0.06, h * 0.58, -0.7), BONE).rotation.x = -PI / 2
		"guardia":
			_box(rig, Vector3(0.55, 0.65, 0.34), Vector3(0, h * 0.62, 0), Color(0.55, 0.52, 0.44))
			_ball(rig, 0.17, Vector3(0, h * 0.9, 0), IRON)
			_cone(rig, 0.1, 0.25, Vector3(0, h * 1.0, 0), Color(0.6, 0.45, 0.15))
			for x: float in [-0.14, 0.14]:
				_box(rig, Vector3(0.18, h * 0.42, 0.2), Vector3(x, h * 0.21, 0), DARK)
			_box(rig, Vector3(0.55, 0.8, 0.07), Vector3(-0.36, h * 0.55, -0.3), Color(0.5, 0.4, 0.18))
			_box(rig, Vector3(0.06, 1.0, 0.1), Vector3(0.4, h * 0.65, -0.2), Color(0.6, 0.62, 0.66))
		_:
			# Lanzadores: túnica, capucha y báculo.
			var cloth := Color(0.19, 0.08, 0.24)
			match String(def.id).get_slice("_", 0):
				"invocador": cloth = Color(0.22, 0.05, 0.06)
				"gran": cloth = Color(0.62, 0.58, 0.48)
				"archimaga": cloth = Color(0.08, 0.06, 0.2)
				"adepto": cloth = Color(0.1, 0.05, 0.13)
				"primer": cloth = Color(0.07, 0.07, 0.1)
			_cone(rig, h * 0.22, h * 0.72, Vector3(0, h * 0.36, 0), cloth)
			_box(rig, Vector3(h * 0.26, h * 0.2, h * 0.16), Vector3(0, h * 0.66, 0), cloth.lightened(0.08))
			_ball(rig, h * 0.09, Vector3(0, h * 0.83, 0), DARK)
			_cone(rig, h * 0.11, h * 0.17, Vector3(0, h * 0.94, h * 0.02), cloth)
			_box(rig, Vector3(h * 0.07, h * 0.015, 0.02), Vector3(0, h * 0.83, -h * 0.088), Color(1.0, 0.25, 0.8), 5.0)
			_box(rig, Vector3(0.05, h * 0.85, 0.05), Vector3(h * 0.2, h * 0.46, -0.1), Color(0.2, 0.13, 0.08))
			_ball(rig, h * 0.055, Vector3(h * 0.2, h * 0.93, -0.1), EnemyFx.color(StringName(def.attacks[0].get("element", "arcano"))) if not def.attacks.is_empty() else Color.MAGENTA, 4.0)
			if def.id.begins_with("invocador"):
				for x: float in [-1.0, 1.0]:
					_cone(rig, 0.07, 0.6, Vector3(x * 0.2, h * 0.98, 0), BONE).rotation.z = -x * 0.6
					_ball(rig, 0.12, Vector3(x * h * 0.3, h * 0.75, 0.1), BONE)
					_ball(rig, 0.035, Vector3(x * h * 0.3, h * 0.76, -0.02), Color(0.3, 1.0, 0.5), 5.0)
			elif def.id == &"primer_arcanista":
				var ring := MeshInstance3D.new()
				var t := TorusMesh.new()
				t.inner_radius = h * 0.34
				t.outer_radius = h * 0.38
				t.material = EnemyFx.glow_material(Color(1.0, 0.2, 0.7), 2.5)
				ring.mesh = t
				ring.rotation.x = PI / 2
				ring.position = Vector3(0, h * 0.78, 0.35)
				rig.add_child(ring)
	var mouth := Marker3D.new()
	mouth.name = "boca_conjuro"
	mouth.position = Vector3(0, h * 0.75, -0.6)
	root.add_child(mouth)
	root.add_child(_player_for(h))
	return root

static func _player_for(h: float) -> AnimationPlayer:
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	var lib := AnimationLibrary.new()
	for id: StringName in ANIMS:
		var spec: Array = ANIMS[id]
		var a := Animation.new()
		a.length = spec[0]
		a.loop_mode = Animation.LOOP_LINEAR if spec[1] else Animation.LOOP_NONE
		var pos := a.add_track(Animation.TYPE_VALUE)
		var rot := a.add_track(Animation.TYPE_VALUE)
		a.track_set_path(pos, "rig:position")
		a.track_set_path(rot, "rig:rotation")
		for k: Array in spec[2]:
			a.track_insert_key(pos, k[0] * a.length, Vector3(0, k[1] * minf(h, 2.0) * 0.5, 0))
			a.track_insert_key(rot, k[0] * a.length, Vector3(k[2], 0, 0))
		lib.add_animation(id, a)
	ap.add_animation_library(&"", lib)
	return ap

static func _add(parent: Node3D, mesh: PrimitiveMesh, pos: Vector3, col: Color, glow: float) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.85
	MaterialLibrary.relieve(m, "cuero", true)
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = glow
	mesh.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func _box(p: Node3D, size: Vector3, pos: Vector3, col: Color, glow: float = 0.0) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _add(p, m, pos, col, glow)

static func _ball(p: Node3D, r: float, pos: Vector3, col: Color, glow: float = 0.0) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 8
	return _add(p, m, pos, col, glow)

static func _cone(p: Node3D, r: float, height: float, pos: Vector3, col: Color, glow: float = 0.0) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = 0.02
	m.bottom_radius = r
	m.height = height
	m.radial_segments = 12
	return _add(p, m, pos, col, glow)
