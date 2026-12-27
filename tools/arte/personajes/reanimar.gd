extends SceneTree
## Rehace las animaciones humanoides ya guardadas (andar.gd + munecas.gd) sin tocar mallas ni texturas. Correrlo de nuevo
## no acumula: las muñecas se corrigen una sola vez por biblioteca.
## Uso: tools/gd run -s res://tools/arte/personajes/reanimar.gd [-- <id>...]

const DIR := "res://assets/models/chars/"
const Clips := preload("res://tools/arte/personajes/clips.gd")

func _init() -> void:
	var pedidos := OS.get_cmdline_user_args()
	for f in DirAccess.get_files_at(DIR):
		var id := f.trim_suffix(".tscn")
		if not f.ends_with(".tscn") or (not pedidos.is_empty() and id not in pedidos):
			continue
		var s := (load(DIR + f) as PackedScene).instantiate()
		var skel := s.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var lib := (s.get_node(^"AnimationPlayer") as AnimationPlayer).get_animation_library(&"")
		if Clips.terminar(id, lib, skel):
			print(id, ": ", error_string(ResourceSaver.save(lib, lib.resource_path, ResourceSaver.FLAG_COMPRESS)))
		s.free()
	quit()
