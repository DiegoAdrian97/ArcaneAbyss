extends Node3D
## Line-up de criaturas tal como las arma EnemyFactory, en idle. La cámara mira desde -Z (el frente).

const IDS: Array[StringName] = [&"esbirro_oseo", &"acechador", &"hechicero", &"custodio", &"guardian", &"invocador", &"espectro"]
const CLIPS := "idle walk run attack_a attack_b attack_c cast cast_big summon hit stagger block death spawn taunt dodge"

func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.22, 0.24, 0.28)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.65, 0.8)
	env.environment.ambient_light_energy = 0.7
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment.glow_enabled = true
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 150, 0)  # de frente y de costado
	sun.light_energy = 1.8
	sun.shadow_enabled = true
	add_child(sun)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.25, 0.23, 0.21)
	plane.material = stone
	floor_mesh.mesh = plane
	add_child(floor_mesh)
	var x := 6.6
	for id: StringName in IDS:
		var def := Database.get_def(&"enemy", id) as EnemyDefinition
		var model := EnemyFactory._model(def, 2.0)
		model.position.x = x
		x -= 2.2
		add_child(model)
		var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var missing: PackedStringArray = []
		for clip: String in CLIPS.split(" "):
			if anim == null or not anim.has_animation(clip):
				missing.append(clip)
		if anim:
			anim.play(&"idle")
		var top := 0.0
		for m: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			top = maxf(top, m.get_aabb().end.y)
		var mouth := model.find_child("boca_conjuro", true, false) as Node3D
		print("%s escena=%s alto=%.2f boca_z=%.2f faltan=%s sockets=%s nucleo=%s" % [id, model.scene_file_path.get_file(), top,
				mouth.position.z if mouth else 0.0, missing,
				model.find_child("mano_der", true, false) != null and model.find_child("mano_izq", true, false) != null,
				model.find_child("nucleo", true, false) != null])
	var cam := Camera3D.new()
	cam.fov = 38.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 2.6, -18.5), Vector3(0, 1.5, 0))
	cam.current = true
