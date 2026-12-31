extends SceneTree
## Ejecuta los métodos test_* de tests/unit/test_*.gd. Sale con 1 si algo falla.
## Argumento: parte del nombre de un archivo, o "2/3" = la segunda de tres tandas (así las reparte el workflow).

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	# Las pruebas no tocan las partidas ni ajustes reales.
	var settings := root.get_node(^"SettingsService")
	settings.set(&"path", "user://test/settings.cfg")
	root.get_node(^"SaveService").set(&"dir", "user://test/saves")
	root.get_node(^"SaveService").set(&"autosave_enabled", false)
	var filter := OS.get_cmdline_user_args()
	var total := 0
	var failed := 0
	var files := Array(DirAccess.get_files_at("res://tests/unit"))
	files = files.filter(func(f: String) -> bool: return f.begins_with("test_") and f.ends_with(".gd"))
	files.sort()
	var part: PackedStringArray = filter[0].split("/") if not filter.is_empty() and "/" in filter[0] else PackedStringArray()
	for i in files.size():
		var f: String = files[i]
		if i % int(part[1]) != int(part[0]) - 1 if part else (not filter.is_empty() and not filter[0] in f):
			continue
		var script := load("res://tests/unit/" + f) as GDScript
		if script == null or not script.can_instantiate():
			failed += 1
			print("FALLA (no compila) ", f)
			continue
		var suite: Object = script.new()
		suite.set(&"tree", self)
		for m: Dictionary in script.get_script_method_list():
			var name: String = m.name
			if not name.begins_with("test_"):
				continue
			total += 1
			suite.call(&"reset")
			await suite.call(name)
			var errors: Array = suite.get(&"failures")
			if not errors.is_empty() or suite.get(&"asserts") == 0:
				failed += 1
				print("FALLA %s::%s %s" % [f, name, "; ".join(errors) if errors else "(sin aserciones)"])
			suite.call(&"cleanup")
	print("tests: %d, pasan: %d, fallan: %d" % [total, total - failed, failed])
	await create_timer(0.45).timeout
	for node in root.find_children("*", "AudioStreamPlayer", true, false) + root.find_children("*", "AudioStreamPlayer3D", true, false):
		node.call(&"stop")
		node.set(&"stream", null)
	await create_timer(0.12).timeout
	quit(1 if failed or total == 0 else 0)
