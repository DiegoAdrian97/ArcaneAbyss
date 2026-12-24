extends Node3D
## Personajes de cerca, para mirar pose y cara: ids separados por coma, clip, instante y cara=true para el primer plano.

@export var ids := "herrero_bram,mercader_tobias,tabernera_lio,aldeana,aldeano,exploradora_nara"
@export var clip := "idle"
@export var t := 0.5
@export var cara := false
@export var giro := 0.0

func _ready() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.22, 0.25, 0.3)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.57, 0.65)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 150, 0)
	sun.light_energy = 2.0
	sun.shadow_enabled = true
	add_child(sun)
	var list := ids.split(",")
	var gap := 0.62 if cara else 1.35
	for i in list.size():
		var m := (load("res://assets/models/chars/%s.tscn" % list[i]) as PackedScene).instantiate() as Node3D
		m.position.x = ((list.size() - 1) * 0.5 - i) * gap
		m.rotation_degrees.y = giro
		add_child(m)
		var a := m.get_node(^"AnimationPlayer") as AnimationPlayer
		if a.has_animation(clip):
			a.play(clip)
			a.seek(t, true)
			a.pause()
		if cara: # todas a la misma altura de ojos
			var sk := m.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
			m.position.y = 1.6 - (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head"))).origin.y
	var cam := Camera3D.new()
	cam.fov = 26.0
	add_child(cam)
	var far := gap * list.size() * 1.25
	cam.look_at_from_position(Vector3(0, 1.72 if cara else 1.25, -maxf(far, 2.0 if cara else 4.6)), Vector3(0, 1.7 if cara else 0.95, 0))
	cam.make_current()
