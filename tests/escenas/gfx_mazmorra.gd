extends Node3D
## Crypt room: block walls, pillars, torches, altar crystal.

const Lib := preload("res://tests/escenas/gfx_lib.gd")

@export var hora := 13.0
@export var clima: StringName = &"despejado"
@export var region: StringName = &"cripta"

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 4
	Lib.atmosphere(self, region, hora, clima)
	# Floor slabs.
	for i in 8:
		for j in 11:
			Lib.mesh_node(self, Lib.box(Vector3(1.97, 0.4, 1.97)), &"losa",
				Vector3(-7.0 + i * 2.0, -0.4 + _rng.randf_range(-0.02, 0.01), 2.0 - j * 2.0))
	_wall(Vector3(-8.0, 0, -19.4), Vector3(1, 0, 0), 16.0, 0.0)
	_wall(Vector3(-8.3, 0, 3.0), Vector3(0, 0, -1), 22.0, PI / 2.0)
	_wall(Vector3(8.3, 0, 3.0), Vector3(0, 0, -1), 22.0, PI / 2.0)
	Lib.mesh_node(self, Lib.box(Vector3(17, 0.6, 24)), &"piedra_rustica", Vector3(0, 6.6, -8.0))
	# Backing so the block joints show dark mortar, not the void.
	for x: float in [-9.0, 9.0]:
		Lib.mesh_node(self, Lib.box(Vector3(0.6, 7, 26)), &"piedra_rustica", Vector3(x, 0, -8))
	Lib.mesh_node(self, Lib.box(Vector3(19, 7, 0.6)), &"piedra_rustica", Vector3(0, 0, -20.05))
	for z: float in [-3.0, -9.0, -15.0]:
		Lib.mesh_node(self, Lib.box(Vector3(17, 0.6, 0.7)), &"piedra_tallada", Vector3(0, 6.0, z))
		for x: float in [-4.6, 4.6]:
			Lib.mesh_node(self, Lib.box(Vector3(1.3, 0.5, 1.3)), &"piedra_tallada", Vector3(x, 0, z))
			for b in 6:
				Lib.mesh_node(self, Lib.box(Vector3(0.9, 0.86, 0.9)), &"piedra_tallada",
					Vector3(x, 0.5 + b * 0.9, z), _rng.randf_range(-0.05, 0.05))
			_torch(Vector3(x - signf(x) * 0.65, 2.3, z), z > -10.0 or x < 0.0)
	for k in 3:
		Lib.mesh_node(self, Lib.box(Vector3(4.4 - k * 0.9, 0.25, 3.0 - k * 0.6)), &"piedra_tallada", Vector3(0, k * 0.25, -16.0))
	Lib.mesh_node(self, Lib.box(Vector3(1.4, 0.8, 0.8)), &"obsidiana", Vector3(0, 0.75, -16.0))
	Lib.mesh_node(self, Lib.crystal(0.28, 1.2), &"cristal_arcano", Vector3(0, 1.75, -16.0))
	var l := DynamicLight.new()
	l.position = Vector3(0, 2.6, -15.4)
	l.light_color = Color("ff2fb3")
	l.light_energy = 3.0
	l.omni_range = 10.0
	l.parpadeo = 0.06
	l.light_volumetric_fog_energy = 2.5
	add_child(l)
	for k in 30:
		var r := _rng.randf_range(0.08, 0.32)
		var side := -1.0 if k % 2 else 1.0
		Lib.mesh_node(self, Lib.rock(r, k), &"piedra_rustica",
			Vector3(side * _rng.randf_range(6.2, 7.8), r * 0.3, _rng.randf_range(-18.0, 1.0)), _rng.randf() * TAU)
	Lib.camera(self, Vector3(0.6, 1.75, 1.6), Vector3(-0.3, 1.9, -12.0), 72.0)


func _wall(start: Vector3, dir: Vector3, length: float, yaw: float) -> void:
	var y := 0.0
	var row := 0
	while y < 6.4:
		var x := -0.6 * (row % 2)
		while x < length:
			var w := _rng.randf_range(1.0, 1.7)
			Lib.mesh_node(self, Lib.box(Vector3(w - 0.05, 0.62, 0.7 + _rng.randf_range(-0.07, 0.07))), &"piedra_tallada",
				start + dir * (x + w * 0.5) + Vector3(0, y, 0), yaw + _rng.randf_range(-0.012, 0.012))
			x += w
		y += 0.66
		row += 1


func _torch(pos: Vector3, lit: bool) -> void:
	Lib.mesh_node(self, Lib.box(Vector3(0.09, 0.5, 0.09)), &"hierro", pos - Vector3(0, 0.5, 0))
	if not lit:
		return
	Lib.mesh_node(self, Lib.crystal(0.07, 0.28), &"llama", pos)
	var l := DynamicLight.new()
	l.position = pos + Vector3(0, 0.35, 0)
	l.light_color = Color("ff8026")
	l.light_energy = 1.8
	l.omni_range = 7.5
	l.omni_attenuation = 1.3
	l.light_volumetric_fog_energy = 1.6
	add_child(l)
