extends SceneTree
## Parsea todos los .gd y .gdshader y carga todas las .tscn; sale con 1 si algo falla.
var bad := 0
func _initialize() -> void:
	for d: String in ["res://src", "res://tests", "res://scenes"]:
		_walk(d)
	print("check: %d fallas" % bad)
	quit(1 if bad else 0)
func _walk(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() in ["gd", "gdshader", "tscn"]:
			var r := load(dir.path_join(f))
			if r == null or (r is GDScript and not (r as GDScript).can_instantiate() and not (r as GDScript).is_abstract()):
				bad += 1
				print("FALLA ", dir.path_join(f))
	for s in DirAccess.get_directories_at(dir):
		_walk(dir.path_join(s))
