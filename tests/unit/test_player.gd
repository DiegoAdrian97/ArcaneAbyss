extends "res://tests/test_case.gd"
## El runner es síncrono y el jugador necesita pasos de física: la simulación corre en otro proceso.

func test_player_simulation() -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--audio-driver", "Dummy", "--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"), "res://tests/escenas/player_sim.tscn"], out, true)
	var lines := Array(String(out[0]).split("\n")).filter(func(l: String) -> bool: return l.begins_with("SIM"))
	ok(code == 0, "\n".join(lines) if lines else String(out[0]).right(1500))
