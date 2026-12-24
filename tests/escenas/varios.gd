extends "res://tests/escenas/botin.gd"
## Cofres cerrados y abierto, la caja de Bram y una vecina sentada en su silla.
func _ready() -> void:
	super()
	for c in get_children():
		if c is LootDrop or c is Camera3D:
			c.queue_free()
	for i in 4:
		var c := Chest.new()
		c.tier = ["comun", "raro", "oculto", "jefe"][i]
		c.uid = StringName("prueba_cofre_%d" % i)
		c.position = Vector3(-2.4 + i * 1.2, 0, 0)
		add_child(c)
		if i == 3:
			c._lid.rotation.x = -1.9
	var tools := LootLook.kit("caja_herramientas")
	tools.position = Vector3(2.6, 0, 0)
	add_child(tools)
	for i in 2:
		var at := Marker3D.new()
		at.name = "punto_%d" % i
		at.position = Vector3(-1.2 + i * 2.4, 0, -2.0)
		add_child(at)
		var seat := NpcSeat.take(at)
		seat.rotation.y = PI + (0.0 if i == 0 else 1.2)
		var who := (load("res://assets/models/chars/%s.tscn" % ["anciana_ysra", "herrero_bram"][i]) as PackedScene).instantiate() as Node3D
		who.transform = Transform3D(seat.global_basis, seat.stand())
		add_child(who)
		var skel := who.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		get_tree().create_timer(0.3).timeout.connect(func() -> void:
			print("cadera ", seat.to_local(skel.to_global(skel.get_bone_global_pose(skel.find_bone("hips")).origin))))
		(who.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).play(&"sit")
	var cam := Camera3D.new()
	cam.fov = 45.0
	add_child(cam)
	cam.look_at_from_position(Vector3(2.6, 2.4, 1.6), Vector3(0, 0.6, -1.8))
	cam.make_current()
