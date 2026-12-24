extends "res://tests/escenas/botin.gd"
## Enemigos de verdad, cada uno con un estado encima. quien: ids separados por coma. noche: con luz de luna.
@export var quien := "esbirro_oseo,acechador,hechicero"
@export var estados := "quemado,helado,electrizado,maldito,envenenado,sangrado"
@export var noche := true

func _ready() -> void:
	tanda = 0
	super()
	for c in get_children():
		if c is LootDrop or c is Camera3D:
			c.queue_free()
		elif c is DirectionalLight3D and noche:
			(c as DirectionalLight3D).light_energy = 0.35
		elif c is WorldEnvironment and noche:
			(c as WorldEnvironment).environment.ambient_light_energy = 0.35
			(c as WorldEnvironment).environment.background_color = Color(0.03, 0.035, 0.05)
	var ids := quien.split(",")
	var st := estados.split(",")
	for i in st.size():
		var e := EnemyFactory.spawn(StringName(ids[i % ids.size()]), 5, Vector3((i - (st.size() - 1) * 0.5) * 2.0, 0.05, 0), {"parent": self})
		e.rotation.y = PI + 0.5
		e.set_physics_process(false)
		if e.anim:
			for clip: StringName in [&"idle", &"Idle"]:
				if e.anim.has_animation(clip):
					e.anim.play(clip)
		if st[i] == "congelado":
			SpellVfx.freeze_shell(e)
		else:
			SpellVfx.status_loop(StringName(st[i]), e)
	var cam := Camera3D.new()
	cam.fov = 50.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.9, 7.4), Vector3(0, 0.9, 0))
	cam.make_current()
