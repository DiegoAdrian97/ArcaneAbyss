extends "res://tests/test_case.gd"
## Los brazos en primera persona se ven con la manga, el guante y los anillos de lo que hay puesto.

var _arms: Node
var _skeleton: Skeleton3D

func _load() -> void:
	_arms = (load(Viewmodel.ARMS_GLB) as PackedScene).instantiate()
	tree.root.add_child(_arms)
	_skeleton = _arms.find_children("*", "Skeleton3D", true, false)[0]
	ViewmodelMeshes.adapt(_arms)
	ViewmodelOutfit.prepare(_arms)

func _wear(equipment: Dictionary) -> void:
	ViewmodelOutfit.dress(_arms, _skeleton, equipment)

## Mallas visibles de un lado cuyo nombre empieza con alguno de los prefijos.
func _shown(side: String, prefixes: Array) -> Array:
	return _arms.find_children("*_" + side, "MeshInstance3D", true, false).filter(func(mi: MeshInstance3D) -> bool:
		return mi.visible and prefixes.any(func(p: String) -> bool: return String(mi.name).begins_with(p)))

## Todo lo que puede ir en esas ranuras: objetos base, de conjunto y legendarios.
func _all(slots: Array) -> Array[ItemInstance]:
	var out: Array[ItemInstance] = []
	for d: ItemDefinition in Database.all(&"item"):
		if d.slot in slots:
			out.append(LootService.make_item(d.id, 10))
	for leg: LegendaryDefinition in Database.all(&"legendary"):
		if (Database.get_def(&"item", leg.item_base) as ItemDefinition).slot in slots:
			out.append(LootService.make_item(leg.item_base, 30, &"legendario", null, leg.id))
	return out

func _check_piece(it: ItemInstance, prefix: String, shown: Array, label: String) -> void:
	eq(shown.size(), 1, label + ": una sola pieza")
	if shown.size() != 1:
		return
	var mi: MeshInstance3D = shown[0]
	var d := it.definition()
	eq(String(mi.name).left(-2), "%s_%s_%d" % [prefix, SetColors.family(d), SetColors.variant(d)], label + ": malla")
	var colors := SetColors.of(d, it.rarity)
	for k: StringName in [&"tela", &"ribete"]:
		eq(mi.get_instance_shader_parameter(k), colors[k], "%s: %s" % [label, k])

func _check_bare(label: String) -> void:
	for side: String in ["l", "r"]:
		var names := _shown(side, ["manga_", "piel_", "guantes_"]).map(func(mi: Node) -> String: return String(mi.name).left(-2))
		names.sort()
		eq(names, ["manga_base", "piel_antebrazo", "piel_mano"], label + " " + side)

func test_every_torso_and_gloves() -> void:
	_load()
	var items := _all([&"torso", &"manos"])
	ok(items.size() > 80, "faltan objetos: %d" % items.size())
	for it in items:
		var slot_id: StringName = it.definition().slot
		_wear({slot_id: it})
		for side: String in ["l", "r"]:
			var label := "%s %s %s" % [it.base_id, it.legendary_id, side]
			var sleeve := _shown(side, ["manga_"])
			var hand := _shown(side, ["guantes_", "piel_mano"])
			if slot_id == &"torso":
				_check_piece(it, "manga", sleeve, label)
				eq(_shown(side, ["piel_"]).size(), 1, label + ": antebrazo tapado, solo la mano")
				eq(hand.size(), 1, label + ": una mano")
			else:
				_check_piece(it, "guantes", hand, label)
				eq(sleeve.size(), 1, label + ": una manga")
	_wear({})
	_check_bare("sin equipo")

func test_mixed_elements() -> void:
	_load()
	_wear({&"torso": LootService.make_item(&"cj_ceniza_viva_torso"), &"manos": LootService.make_item(&"cj_primera_escarcha_manos")})
	for side: String in ["l", "r"]:
		var sleeve := _shown(side, ["manga_"])
		var glove := _shown(side, ["guantes_"])
		if sleeve.size() != 1 or glove.size() != 1:
			ok(false, "faltan manga o guante " + side)
			continue
		ok((sleeve[0] as MeshInstance3D).get_instance_shader_parameter(&"tela") != (glove[0] as MeshInstance3D).get_instance_shader_parameter(&"tela"),
			"fuego y hielo con el mismo color " + side)

func test_rings_on_their_hand() -> void:
	_load()
	for it in _all([&"anillo"]):
		for slot_id: StringName in [&"anillo_1", &"anillo_2"]:
			_wear({slot_id: it})
			var side := "l" if slot_id == &"anillo_1" else "r"
			var other := "r" if side == "l" else "l"
			var at := _skeleton.get_node_or_null("anillo_" + side)
			ok(at != null and at.get_child_count() == 1, "%s %s: no aparece en %s" % [it.base_id, it.legendary_id, side])
			ok(not _skeleton.has_node("anillo_" + other), "%s: aparece también en %s" % [it.base_id, other])
	_wear({})
	eq(_skeleton.find_children("anillo_*", "BoneAttachment3D", false, false).size(), 0, "sin anillos no queda ninguno")
	_check_bare("sin equipo")
