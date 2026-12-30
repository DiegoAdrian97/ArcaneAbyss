extends SceneTree
## pasos.bin -> assets/anim/pasos.res. Con `-- reposo` escribe antes reposo.json con los huesos del jugador.

const AQUI := "res://tools/arte/personajes/"

func _initialize() -> void:
	if "reposo" in OS.get_cmdline_user_args():
		_reposo()
	else:
		_guardar()
	quit()

func _reposo() -> void:
	var m: Node = (load("res://assets/models/chars/jugador.tscn") as PackedScene).instantiate()
	var sk: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]
	var out := []
	for i in sk.get_bone_count():
		var r := sk.get_bone_rest(i)
		var q := r.basis.get_rotation_quaternion()
		out.append({"n": sk.get_bone_name(i), "p": sk.get_bone_parent(i), "o": [r.origin.x, r.origin.y, r.origin.z], "q": [q.x, q.y, q.z, q.w]})
	FileAccess.open(AQUI + "reposo.json", FileAccess.WRITE).store_string(JSON.stringify(out))
	m.free()

func _guardar() -> void:
	var f := FileAccess.open(AQUI + "pasos.bin", FileAccess.READ)
	var cab: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	var n := int(cab.cuadros)
	var b := PoseBank.new()
	b.frames = n
	b.bones = PackedStringArray(cab.huesos)
	b.pose = f.get_buffer(n * b.bones.size() * 16).to_vector4_array()
	b.hips = f.get_buffer(n * 12).to_vector3_array()
	b.features = f.get_buffer(n * 96).to_vector4_array()
	b.motion = f.get_buffer(n * 16).to_vector4_array()
	b.centers = f.get_buffer((cab.grupos as Array).size() * 96).to_vector4_array()
	b.ends = f.get_buffer(n * 4).to_int32_array()
	b.candidates = f.get_buffer(int(cab.candidatos) * 4).to_int32_array()
	b.contact = f.get_buffer(n)
	b.radius = PackedFloat32Array(cab.radio)
	for g: Array in cab.grupos:
		b.spans.append_array(PackedInt32Array([int(g[0]), int(g[1])]))
	DirAccess.make_dir_recursive_absolute("res://assets/anim")
	print(ResourceSaver.save(b, "res://assets/anim/pasos.res", ResourceSaver.FLAG_COMPRESS), " ", n, " cuadros")
