extends "res://tests/test_case.gd"
## El runner es síncrono y el jugador necesita pasos de física: la simulación corre en otro proceso.

func test_player_simulation() -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--audio-driver", "Dummy", "--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"), "res://tests/escenas/player_sim.tscn"], out, true)
	var lines := Array(String(out[0]).split("\n")).filter(func(l: String) -> bool: return l.begins_with("SIM"))
	ok(code == 0, "\n".join(lines) if lines else String(out[0]).right(1500))

## Un gesto por elemento y forma, con sus dos variantes: vuelven a la base y no cruzan la cámara ni la mira.
func test_cast_clips() -> void:
	var bases: Array = [ViewmodelPoses.SHIELD]
	for kind: StringName in ViewmodelPoses.BASE:
		bases.append(ViewmodelPoses.BASE[kind]["l"])
	for element in SpellFactory.ELEMENTS:
		ok(ViewmodelPoses.CLIPS.has(StringName("spell_charge_%s" % element)), "falta la carga de %s" % element)
		for form in SpellFactory.FORMS:
			var id := StringName(CombatController.CAST_CLIPS % [element, form])
			ok(ViewmodelPoses.CLIPS.has(id), "falta %s" % id)
			if not ViewmodelPoses.CLIPS.has(id):
				continue
			var keys: Array = ViewmodelPoses.CLIPS[id]["l"]
			ok(keys[-1][2] == null and keys[-1][3] == null and keys[-1][0] == 1.0, "%s no vuelve a la base" % id)
			var near := -INF
			var side := -INF
			for variant: Array in [keys, ViewmodelPoses.variante(keys)]:
				for base: Array in bases:
					for i in 101:
						var pos: Vector3 = ViewmodelPoses.sample(variant, i / 100.0, base, false)[0]
						near = maxf(near, pos.z)
						side = maxf(side, pos.x)
			ok(near <= -0.3, "%s acerca la mano a z=%.2f" % [id, near])
			ok(side <= -0.04, "%s cruza la mira (x=%.2f)" % [id, side])
