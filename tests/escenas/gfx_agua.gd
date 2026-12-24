extends Node3D
## Water presets, lava, ice and crystals.

const Lib := preload("res://tests/escenas/gfx_lib.gd")

@export var hora := 19.0
@export var clima: StringName = &"despejado"
@export var region: StringName = &"montana"


func _ready() -> void:
	Lib.atmosphere(self, region, hora, clima)
	Lib.mesh_node(self, Lib.box(Vector3(80, 1, 80)), &"roca", Vector3(0, -2.6, -20))
	var presets: Array[StringName] = [&"agua", &"agua_pantano", &"agua_hielo", &"lava"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	for i in 4:
		var x := -13.5 + i * 9.0
		var p := PlaneMesh.new()
		p.size = Vector2(8, 22)
		Lib.mesh_node(self, p, presets[i], Vector3(x, -0.25 if i < 3 else -0.7, -8))
		for k in 5:
			Lib.mesh_node(self, Lib.rock(rng.randf_range(0.5, 1.4), i * 7 + k), &"piedra_rustica",
				Vector3(x + rng.randf_range(-3, 3), rng.randf_range(-1.0, -0.3), rng.randf_range(-16, 0)), rng.randf() * TAU)
		Lib.mesh_node(self, Lib.box(Vector3(1, 3.5, 24)), &"piedra_sillar", Vector3(x + 4.5, -2.3, -8))
	Lib.mesh_node(self, Lib.box(Vector3(1, 3.5, 24)), &"piedra_sillar", Vector3(-18, -2.3, -8))
	Lib.mesh_node(self, Lib.box(Vector3(38, 3.2, 2)), &"piedra_sillar", Vector3(0, -2.2, -20))
	var elements := ["arcano", "hielo", "electricidad", "gravedad", "fuego", "oscuridad"]
	for i in elements.size():
		var x := -11.0 + i * 4.4
		var m := Lib.mesh_node(self, Lib.crystal(0.55, 2.6 + (i % 2)), StringName("cristal_" + elements[i]), Vector3(x, 0.9, -20))
		m.rotation.z = rng.randf_range(-0.2, 0.2)
		var l := DynamicLight.new()
		l.position = Vector3(x, 2.4, -18.6)
		l.light_color = Color(String(MaterialLibrary.ELEMENT_COLORS[elements[i]]))
		l.light_energy = 1.6
		l.omni_range = 7.0
		l.parpadeo = 0.05
		add_child(l)
	Lib.camera(self, Vector3(0, 5.0, 8.5), Vector3(0, 0.0, -11.0), 72.0)
