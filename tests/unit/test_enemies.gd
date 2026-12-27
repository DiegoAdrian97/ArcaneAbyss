extends "res://tests/test_case.gd"
## Enemigos y jefes. La suite real necesita física: corre en su propio proceso acelerado.

const ARENA := "res://tests/escenas/enemigos.tscn"

func test_enemies_arena() -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--audio-driver", "Dummy", "--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"), ARENA, "--", "auto"], out, true)
	var text := "\n".join(PackedStringArray(out))
	var report: PackedStringArray = []
	for line in text.split("\n"):
		if line.begins_with("ENEMIGOS") or line.begins_with("FALLA") or "SCRIPT ERROR" in line:
			report.append(line)
	ok(code == 0 and text.contains("ENEMIGOS OK") and not text.contains("SCRIPT ERROR"), "arena: " + "\n".join(report.slice(0, 30)))

func test_ethereal_spectre_stays_visible() -> void:
	var e := EnemyFactory.spawn(&"espectro", 3, Vector3.ZERO) as Espectro
	var solid := e.tint
	e._set_ethereal(true)
	for m in EnemyFx.meshes(e.model):
		ok(m.transparency <= 0.4, "el espectro etéreo se tiene que ver")
	ok(e._light.visible and e.tint.b > 1.0, "etéreo brilla")
	e._set_ethereal(false)
	eq(e.tint, solid, "vuelve a su color")
	e.free()

func test_agujas_units() -> void:
	for id: StringName in [&"alabardero_laton", &"bobinador", &"saboteador_faro"]:
		var e := EnemyFactory.spawn(id, 26, Vector3.ZERO)
		ok(e != null and e.model != null and e.def.attacks.size() >= 2, "enemigo de Las Agujas " + id)
		if e:
			e.free()
