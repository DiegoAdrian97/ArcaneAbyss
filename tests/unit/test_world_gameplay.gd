extends "res://tests/test_case.gd"
## Interactuables, NPC, construcción y expedición. Necesita física: corre en su propio proceso.

const ARENA := "res://tests/escenas/interactivos.tscn"

func test_world_gameplay() -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--audio-driver", "Dummy", "--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"), ARENA, "--", "auto"], out, true)
	var text := "\n".join(PackedStringArray(out))
	var report: PackedStringArray = []
	for line in text.split("\n"):
		if line.begins_with("INTERACTIVOS") or line.begins_with("FALLA") or "SCRIPT ERROR" in line:
			report.append(line)
	ok(code == 0 and text.contains("INTERACTIVOS OK") and not text.contains("SCRIPT ERROR"), "mundo: " + "\n".join(report.slice(0, 30)))
