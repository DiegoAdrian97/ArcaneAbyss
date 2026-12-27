extends "res://tools/arte/criaturas/godot_build.gd"
## Arma assets/models/chars/jugador.tscn (GLB + animaciones); los materiales los pone PlayerBody.
## Uso: tools/gd run -s res://tools/arte/personajes/jugador_build.gd

func _init() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/criaturas/meta/jugador.json"))
	var root := Node3D.new()
	root.name = "jugador"
	var model := (load(DIR + "jugador.glb") as PackedScene).instantiate() as Node3D
	root.add_child(model)
	model.owner = root
	model.name = "modelo"
	var skel := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	root.add_child(ap)
	ap.owner = root
	var lib := AnimationLibrary.new()
	for clip_name: String in meta.clips:
		lib.add_animation(clip_name, _animation(meta.clips[clip_name], skel, _path(root, skel)))
	Clips.terminar("jugador", lib, skel)
	ResourceSaver.save(lib, DIR + "jugador_anims.res", ResourceSaver.FLAG_COMPRESS)
	ap.add_animation_library(&"", load(DIR + "jugador_anims.res"))
	root.set_meta(&"cadera", float(meta.hips))
	var packed := PackedScene.new()
	packed.pack(root)
	var err := ResourceSaver.save(packed, DIR + "jugador.tscn")
	print("jugador.tscn: %s, %d clips, %d huesos, cadera %.3f" % [error_string(err), meta.clips.size(), skel.get_bone_count(), meta.hips])
	root.free()
	quit()
