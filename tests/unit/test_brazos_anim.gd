extends "res://tests/test_case.gd"
## La biblioteca de Blender: están todos los clips que pide el juego, el golpe cae donde caía y el brazo no se rompe.

const FAMILIAS := ["escudo", "espada", "mandoble", "daga", "varita", "baston", "orbe", "arco", "manos"]
## Instante del golpe de las tablas (fracción de la duración) y duración nominal en segundos.
const GOLPES := {"slash_1": [0.42, 0.48], "slash_2": [0.42, 0.48], "slash_3": [0.45, 0.64], "heavy_release": [0.24, 0.60],
	"dual_cut": [0.48, 0.48], "punch_1": [0.42, 0.48], "punch_2": [0.42, 0.48], "punch_3": [0.46, 0.64],
	"punch_heavy": [0.28, 0.60], "staff_cast": [0.34, 0.35], "staff_cast_2": [0.34, 0.35], "staff_cast_3": [0.34, 0.35],
	"staff_cast_pesado": [0.34, 0.35], "wand_flick_a": [0.38, 0.30], "wand_flick_b": [0.38, 0.30],
	"wand_flick_c": [0.38, 0.30], "bow_release": [0.18, 0.35], "bow_release_2": [0.18, 0.35],
	"bow_release_3": [0.18, 0.35], "bow_release_pesado": [0.18, 0.35], "spell_cast_throw": [0.36, 0.45]}
const ZURDOS := ["punch_2", "dual_cut", "spell_cast_throw"]

func _expected() -> Array[String]:
	var out: Array[String] = ["drink", "pickup", "door", "chest_open", "vault", "push", "interact", "land", "ultimate"]
	for fam: String in FAMILIAS:
		for clip: String in ["reposo", "equip", "unequip", "inspect"]:
			out.append("%s__%s" % [fam, clip])
		if fam != "arco":
			out.append(fam + "__spell_cast_throw")
	for fam: String in ["escudo", "espada", "mandoble", "daga", "orbe"]:
		for clip: String in ["slash_1", "slash_2", "slash_3", "heavy_release"]:
			out.append("%s__%s" % [fam, clip])
		var s := "_shield" if fam == "escudo" else ""
		for clip: String in ["guard" + s, "guard%s_bucle" % s, "parry" + s, "impact"]:
			out.append("%s__%s" % [fam, clip])
	for fam: String in ["escudo", "espada", "mandoble", "orbe"]:
		out.append(fam + "__heavy_charge")
		out.append(fam + "__heavy_charge_bucle")
	out.append_array(["daga__dual_cut", "manos__punch_1", "manos__punch_2", "manos__punch_3", "manos__punch_charge",
		"manos__punch_charge_bucle", "manos__punch_heavy", "manos__guard_fists", "manos__parry_fists", "manos__impact",
		"baston__staff_cast", "baston__staff_cast_2", "baston__staff_cast_3", "baston__staff_cast_pesado",
		"baston__staff_charge", "baston__staff_charge_bucle", "varita__wand_flick_a", "varita__wand_flick_b",
		"varita__wand_flick_c", "varita__staff_cast", "varita__staff_charge", "varita__staff_charge_bucle",
		"arco__bow_draw", "arco__bow_draw_bucle", "arco__bow_release", "arco__bow_release_2", "arco__bow_release_3",
		"arco__bow_release_pesado"])
	for element in SpellFactory.ELEMENTS:
		out.append("spell_charge_%s" % element)
		out.append("spell_charge_%s_bucle" % element)
		for form in SpellFactory.FORMS:
			out.append(CombatController.CAST_CLIPS % [element, form])
			out.append(CombatController.CAST_CLIPS % [element, form] + "__b")
	return out

func test_all_clips_exist() -> void:
	for name: String in _expected():
		ok(ViewmodelClips.has(StringName(name)), "falta el clip " + name)

func test_contact_and_dominant_hand() -> void:
	for key: StringName in ViewmodelClips.names():
		var clip := String(key).get_slice("__", 1) if "__" in String(key) and not String(key).ends_with("__b") else String(key)
		if not GOLPES.has(clip):
			continue
		var when: float = GOLPES[clip][0]
		var seconds: float = GOLPES[clip][1]
		var side := "l" if clip in ZURDOS else "r"
		if clip.begins_with("bow_release"):
			side = "r" # la mano que suelta la cuerda
		ok(ViewmodelClips.takes(key, side), "%s: no mueve la mano %s" % [key, side])
		var hit: float = ViewmodelClips.sample(key, side, when, false).contact
		ok(absf(hit - when) * seconds <= 0.03, "%s: contacto en %.3f s, hoy %.3f" % [key, hit * seconds, when * seconds])
		var at: Vector3 = ViewmodelClips.sample(key, side, when, false).pos
		ok(at.z < -0.2, "%s: la mano queda atrás en el golpe (z=%.2f)" % [key, at.z])
		# La mano que manda recorre más que la otra hasta el golpe.
		var other := "r" if side == "l" else "l"
		if String(key).begins_with("mandoble") or (String(key).begins_with("daga") and clip in ["slash_3", "heavy_release"]) or clip == "bow_release" or clip.begins_with("bow_release"):
			continue
		if ViewmodelClips.takes(key, other):
			ok(_travel(key, side, when) > _travel(key, other, when), "%s: manda la mano equivocada" % key)

func _travel(key: StringName, side: String, until: float) -> float:
	var total := 0.0
	var last: Vector3 = ViewmodelClips.sample(key, side, 0.0, false).pos
	for i in range(1, 25):
		var at: Vector3 = ViewmodelClips.sample(key, side, until * i / 24.0, false).pos
		total += last.distance_to(at)
		last = at
	return total

func test_joint_limits() -> void:
	var wrist_max := 0.0
	var elbow_max := 0.0
	var grip_max := 0.0
	for key: StringName in ViewmodelClips.names():
		for side: String in ["r", "l"]:
			for i in 11:
				var s := ViewmodelClips.sample(key, side, i / 10.0, false)
				var fore: Vector3 = (s.elbow as Vector3) - (s.wrist as Vector3)
				# La mano del hueso lleva los ejes de BONE_BASIS: su dorso hacia atrás es +Z de la tabla.
				var hand: Basis = (s.hand as Basis) * (Viewmodel.BONE_BASIS if side == "r" else Viewmodel.BONE_BASIS * Basis(Vector3.UP, PI)).inverse()
				wrist_max = maxf(wrist_max, hand.z.angle_to(fore))
				elbow_max = maxf(elbow_max, PI - ((s.shoulder as Vector3) - (s.elbow as Vector3)).angle_to(-fore))
				if (s.weight as float) == 0.0:
					grip_max = maxf(grip_max, (s.pos as Vector3).distance_to(s.wrist))
	ok(wrist_max <= Viewmodel.WRIST_LIMIT + 0.02, "muñeca %.1f°" % rad_to_deg(wrist_max))
	ok(elbow_max <= deg_to_rad(150.0), "codo %.1f°" % rad_to_deg(elbow_max))
	ok(grip_max <= 0.09, "la muñeca se despega del mango: %.3f m" % grip_max)

func _player() -> Player:
	var floor_body := StaticBody3D.new()
	floor_body.add_child(Props.shape(Vector3(20, 1, 20), Vector3(0, -0.5, 0)))
	tree.root.add_child(floor_body)
	_nodes.append(floor_body)
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	p.process_mode = Node.PROCESS_MODE_DISABLED
	return p

## En el juego: cada familia reproduce sus clips, el golpe llega adelante y el brazo respeta los límites.
func test_viewmodel_plays_them() -> void:
	var vm := _player().viewmodel
	for fam: String in FAMILIAS:
		vm._family = StringName(fam)
		vm._kind = &"" if fam == "manos" else &"espada" # a mano limpia el pesado es un puñetazo
		for clip: String in ["slash_1", "heavy_release", "equip", "inspect", "spell_charge_fuego", "cast_hielo_area"]:
			var lib := ViewmodelClips.resolve(StringName(fam), StringName(clip))
			if lib == &"" or (fam == "manos" and clip == "heavy_release"):
				continue
			vm.play(StringName(clip), 0.5)
			ok(vm.arms.any(func(a: Viewmodel.Arm) -> bool: return String(a.lib).begins_with(lib)), "%s no reproduce %s" % [fam, lib])
			for i in 20:
				vm._process(0.03)
				for arm in vm.arms:
					var wrist := vm._rig.global_transform.affine_inverse() * arm.wrist
					var fore := arm.forearm.transform.basis.y
					ok(wrist.basis.z.angle_to(fore) <= Viewmodel.WRIST_LIMIT + 0.01, "%s/%s: muñeca %s" % [fam, clip, arm.key])
					ok(arm.hand.position.is_finite(), "%s/%s: mano rota" % [fam, clip])
	vm._family = &"baston"
	var seen := {}
	for i in 3:
		vm.play(&"staff_cast", 0.3)
		seen[vm.arms[0].lib] = true
	eq(seen.size(), 3, "tres descargas encadenadas")
	vm.stop()
	vm.play(&"staff_charge", 0.1)
	for i in 8:
		vm._process(0.05)
	ok(vm.arms[0].held > 0.0, "la carga queda en su bucle")
	vm.play(&"staff_cast", 0.3)
	eq(vm.arms[0].lib, &"baston__staff_cast_pesado", "a carga plena, el pesado")
	vm.stop()
	vm._inspect()
	ok(not vm.busy(), "mirar el arma no ocupa las manos")
