extends "res://tests/test_case.gd"
## Cada conjunto se ve en el cuerpo del jugador: malla y color correctos en cada ranura.

func _wear(ids: Array) -> Dictionary:
	var out := {}
	for id: StringName in ids:
		var it := LootService.make_item(id, 10, &"conjunto")
		out[it.definition().slot] = it
	return out

func test_step_contact() -> void:
	var body := PlayerBody.new()
	tree.root.add_child(body)
	_nodes.append(body)
	body.hold_still()
	var skel := body._skeleton
	var foot := body._bone("foot.l")
	ok(foot >= 0,"hueso del pie izquierdo")
	var start := skel.global_transform * skel.get_bone_global_pose(foot).origin
	var step := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.13,0.12,0.45)
	shape.shape = box
	step.add_child(shape)
	step.position = start + Vector3.UP*(0.06-skel.get_bone_global_rest(foot).origin.y)
	tree.root.add_child(step)
	_nodes.append(step)
	await tree.physics_frame
	await tree.physics_frame
	body.plant_feet(0.1,RID())
	var end := skel.global_transform * skel.get_bone_global_pose(foot).origin
	ok(end.is_finite() and end.y > start.y+0.02, "el apoyo se eleva sobre el escalón")
	ok(absf(body._foot_offsets[1]) < 0.005,"el otro pie queda libre")

func test_every_set_dresses() -> void:
	var body := PlayerBody.new()
	tree.root.add_child(body)
	for col: CollectionDefinition in Database.all(&"collection"):
		if not col.gear:
			continue
		var outfit := _wear(col.pieces)
		body.dress(outfit)
		var on := body.visible_pieces()
		for slot_id in PlayerBody.RANURAS:
			if not outfit.has(slot_id):
				continue
			var d: ItemDefinition = (outfit[slot_id] as ItemInstance).definition()
			var piece := "%s_%s_%d" % [SetColors.family(d), slot_id, SetColors.variant(d)]
			ok(on.has(piece), "%s: falta la malla %s" % [col.id, piece])
			eq(body.mesh(piece).get_instance_shader_parameter(&"tela"), SetColors.of(d, &"conjunto").tela, "%s %s: color" % [col.id, piece])
		for base: String in PlayerBody.TAPA:
			eq(on.has(base), not outfit.has(PlayerBody.TAPA[base]), "%s: cobertura de %s" % [col.id, base])
	body.free()

func test_bare_first_person_and_icons() -> void:
	var body := PlayerBody.new()
	tree.root.add_child(body)
	body.dress({})
	for n: String in PlayerBody.TAPA:
		ok(body.visible_pieces().has(n), "sin equipo se ve " + n)
	body.dress(_wear((Database.get_def(&"collection", &"ceniza_viva") as CollectionDefinition).pieces))
	body.first_person = true
	for n: String in body.visible_pieces():
		ok(not n.ends_with("_brazos") and not "cabeza" in n and not "manos" in n, "en primera persona sobra " + n)
	for clip: StringName in [&"idle", &"walk", &"run", &"sit", &"montado_caballo", &"galope_grifo", &"jump"]:
		ok(body.get_node(^"jugador/AnimationPlayer").has_animation(clip), "falta la animación %s" % clip)
	body.free()
	for d: ItemDefinition in Database.all(&"item"):
		ok(UiGlyphs.icon(d.id, d.icon_path) != null, "sin icono: %s" % d.id)
