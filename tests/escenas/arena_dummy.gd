extends StaticBody3D
## Muñeco de la arena: recibe golpes, muestra el número y se recompone.

var combatant := Combatant.new()

func _init() -> void:
	collision_layer = 4
	collision_mask = 0
	combatant.name = "Combatant"
	combatant.faction = Combatant.Faction.ENEMY
	add_child(combatant)

func _ready() -> void:
	var s := StatBlock.new()
	s.set_base(&"vida_max", 1000.0)
	combatant.setup(s, 1, Combatant.Faction.ENEMY)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	var centro := Marker3D.new()
	centro.name = "centro"
	centro.position.y = 1.1
	add_child(centro)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("6a5440")
	for part: Array in [[0.28, 1.0, 0.75], [0.17, 0.34, 1.5], [0.07, 1.5, 0.75]]:
		var mi := MeshInstance3D.new()
		var m := CapsuleMesh.new()
		m.radius = part[0]
		m.height = part[1]
		m.material = mat
		mi.mesh = m
		mi.position.y = part[2]
		if part[1] == 1.5:
			mi.rotation.z = PI / 2.0
			mi.position.y = 1.2
		add_child(mi)
	combatant.damaged.connect(_on_damaged)
	combatant.died.connect(func(_h: HitInfo) -> void: combatant.refill.call_deferred())

func _on_damaged(_hit: HitInfo, result: HitResult) -> void:
	var label := Label3D.new()
	label.text = str(roundi(result.final))
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.004
	label.font_size = 80 if result.crit else 56
	label.modulate = Color("f2d04e") if result.crit else Color.WHITE
	label.position = Vector3(randf_range(-0.3, 0.3), 2.0, 0.0)
	add_child(label)
	var t := label.create_tween()
	t.tween_property(label, ^"position:y", 2.6, 0.7)
	t.tween_callback(label.queue_free)
