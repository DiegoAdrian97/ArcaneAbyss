extends "res://tests/test_case.gd"
## Cada conjunto se ve en el cuerpo del jugador: malla y color correctos en cada ranura.

func _wear(ids: Array) -> Dictionary:
	var out := {}
	for id: StringName in ids:
		var it := LootService.make_item(id, 10, &"conjunto")
		out[it.definition().slot] = it
	return out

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
			var d: ItemDefinition = (outfit[slot_id] as ItemInstance).definition()
			var piece := "%s_%s_%d" % [SetColors.family(d), slot_id, SetColors.variant(d)]
			ok(on.has(piece), "%s: falta la malla %s" % [col.id, piece])
			eq(body.mesh(piece).get_instance_shader_parameter(&"tela"), SetColors.of(d, &"conjunto").tela, "%s %s: color" % [col.id, piece])
		for base: String in PlayerBody.TAPA:
			ok(not on.has(base), "%s: %s asoma bajo la armadura" % [col.id, base])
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
