extends Node3D
## Fila de personajes en idle, vistos desde -Z (si miran a cámara, el frente está bien).
## Imprime altura del pie más bajo y verifica que los NPC de data/npc encuentren su modelo.

const IDS: Array[String] = ["herrero_bram", "anciana_ysra", "tabernera_lio", "mercader_tobias", "exploradora_nara",
	"guardia", "aldeano", "aldeana", "sacerdote_orden", "maga_circulo", "ingeniera_liga", "erudito", "guardia_orden",
	"adepto_circulo"]

func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.22, 0.25, 0.3)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.57, 0.65)
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 150, 0)
	sun.light_energy = 2.0
	sun.shadow_enabled = true
	add_child(sun)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 20)
	floor_mesh.mesh = plane
	add_child(floor_mesh)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.18, 0.16)
	floor_mesh.material_override = mat
	for i in IDS.size():
		var model := (load("res://assets/models/chars/%s.tscn" % IDS[i]) as PackedScene).instantiate() as Node3D
		model.position = Vector3(4.5 - (i % 7) * 1.5, 0, 0.0 if i < 7 else 2.6)
		if i >= 7:
			model.position.y = 1.3
			var step := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(1.4, 1.3, 1.0)
			step.mesh = box
			step.material_override = mat
			step.position = model.position - Vector3(0, 0.65, 0)
			add_child(step)
		add_child(model)
		var anim := model.get_node(^"AnimationPlayer") as AnimationPlayer
		anim.play(&"idle")
		anim.advance(0.0)
		var skel := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var low := INF
		for b in skel.get_bone_count():
			if skel.get_bone_name(b).begins_with("toes") or skel.get_bone_name(b).begins_with("foot"):
				low = minf(low, (skel.global_transform * skel.get_bone_global_pose(b)).origin.y - model.position.y)
		print("%s: hueso de pie más bajo %.3f m, %d clips" % [IDS[i], low, anim.get_animation_list().size()])
	for file: String in DirAccess.get_files_at("res://data/npc"):
		var def := load("res://data/npc/" + file.trim_suffix(".remap")) as NpcDefinition
		if def and not ResourceLoader.exists(def.scene_path if def.scene_path != "" else "res://assets/models/chars/%s.tscn" % def.id):
			print("SIN MODELO: ", def.id)
	var cam := Camera3D.new()
	cam.fov = 40.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 2.6, -14.5), Vector3(0, 1.5, 0))
	cam.make_current()
