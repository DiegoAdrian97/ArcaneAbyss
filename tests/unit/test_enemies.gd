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
