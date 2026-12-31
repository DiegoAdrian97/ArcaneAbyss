extends SceneTree
## Arma assets/models/chars/<id>.tscn desde el GLB + texturas + /tmp/criaturas/meta/<id>.json.
## Uso: tools/gd run -s res://tools/arte/criaturas/godot_build.gd -- <id>...

const DIR := "res://assets/models/chars/"
const Clips := preload("res://tools/arte/personajes/clips.gd")
## Cuerpos hechos para una región: regional.gd no los reemplaza por su versión armada en código.
const REGIONALES := ["ariete_cornisa", "aguja_nevero", "mantarraya_ventisca", "baluarte_cuarzo", "optico_glaciar", "pastor_cumbres",
	"mandibula_turba", "cangrejero_limo", "farol_ahogados", "sauce_devorador", "sembradora_esporas", "nodriza_manglar",
	"segador_grietas", "mano_errante", "manto_umbral", "carcelero_sima", "cartografo_fin", "heraldo_sima",
	"jaulero", "sanguijuela_reina", "garza_hueso", "campanero_ahogado", "polilla_mortaja"]

func _init() -> void:
	for id: String in OS.get_cmdline_user_args():
		_build(id)
	quit()

func _build(id: String) -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/criaturas/meta/%s.json" % id))
	var root := Node3D.new()
	root.name = id
	var propio: bool = meta.get("propio", false)
	if propio:
		root.set_meta(&"cuerpo_nuevo", true)
	if id in REGIONALES:
		root.set_meta(&"cuerpo_regional", true)
	# con estado de edición, los cuerpos nuevos no copian la malla adentro de cada .tscn (ni por cada variante)
	var model := (load(DIR + id + ".glb") as PackedScene).instantiate(
		PackedScene.GEN_EDIT_STATE_INSTANCE if propio else PackedScene.GEN_EDIT_STATE_DISABLED) as Node3D
	root.add_child(model)
	model.owner = root
	model.name = "modelo"
	root.set_editable_instance(model, true)
	model.scale = Vector3.ONE * float(meta.get("escala", 1.0))
	var skel := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var mat := _material(id, meta)
	var attach: Dictionary = meta.get("attach", {})
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var m := mat
			# la 2.ª ranura (o el único slot "velo" de una parte suelta) es translúcida / a dos caras
			if mesh.mesh.surface_get_material(i).resource_name.ends_with("_velo"):
				m = _veil(mat, meta)
			mesh.set_surface_override_material(i, m)
	for node_name: String in meta.get("apagados", []):
		(model.find_child(node_name, true, false) as MeshInstance3D).visible = false
	for node_name: String in attach:
		var src := model.find_child(node_name + "_src", true, false) as MeshInstance3D
		var at := _attach(root, skel, node_name + "_hueso", attach[node_name][0])
		var axis := Node3D.new()
		axis.name = node_name + "_eje"
		axis.transform = skel.get_bone_global_rest(skel.find_bone(at.bone_name)).affine_inverse() * Transform3D(Basis(), _v(attach[node_name][1]))
		at.add_child(axis)
		axis.owner = root
		var mi := MeshInstance3D.new()
		mi.name = node_name
		mi.mesh = src.mesh
		for i in src.mesh.get_surface_count():
			mi.set_surface_override_material(i, src.get_surface_override_material(i))
		axis.add_child(mi)
		mi.owner = root
		src.mesh = null
		src.visible = false

	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	root.add_child(ap)
	ap.owner = root
	var path := str(root.get_path_to(skel)) if root.is_inside_tree() else _path(root, skel)
	var lib_path := DIR + id + "_anims.res"
	if meta.get("anims_of") != null:
		lib_path = DIR + str(meta.anims_of) + "_anims.res"
	else:
		var lib := AnimationLibrary.new()
		for clip_name: String in meta.clips:
			lib.add_animation(clip_name, _animation(meta.clips[clip_name], skel, path))
		if not propio: # las muñecas de Clips suponen el reposo de KayKit
			Clips.terminar(id, lib, skel)
		ResourceSaver.save(lib, lib_path, ResourceSaver.FLAG_COMPRESS)
	ap.add_animation_library(&"", load(lib_path))

	var hands: Array = meta.hands
	for i in 2:
		_attach(root, skel, ["mano_der", "mano_izq"][i], hands[i])
	for pair: Array in [["boca_conjuro", meta.mouth], ["centro", meta.centre]]:
		var mk := Marker3D.new()
		mk.name = pair[0]
		mk.position = _v(pair[1])
		root.add_child(mk)
		mk.owner = root
	if meta.core != null:
		var at := _attach(root, skel, "nucleo_hueso", meta.core_bone)
		var light := OmniLight3D.new()
		light.name = "nucleo"
		light.light_color = Color(1.0, 0.5, 0.12) if meta.get("light") == null else Color(str(meta.light))
		light.light_energy = 1.4
		light.omni_range = 2.2
		var bone := skel.find_bone(at.bone_name)
		light.position = skel.get_bone_global_rest(bone).affine_inverse() * (_v(meta.core) + Vector3(0, 0, 0.12))
		at.add_child(light)
		light.owner = root
	var packed := PackedScene.new()
	packed.pack(root)
	var err := ResourceSaver.save(packed, DIR + id + ".tscn")
	print("%s.tscn: %s, %d clips, %d huesos" % [id, error_string(err), meta.clips.size(), skel.get_bone_count()])
	# variantes: la misma malla y animaciones con otro color y otras piezas prendidas
	var variants: Dictionary = meta.get("variantes", {})
	for v: String in variants:
		var other := mat.duplicate() as StandardMaterial3D
		other.albedo_texture = load("%s%s_%s_albedo.png" % [DIR, id, v])
		if ResourceLoader.exists("%s%s_%s_emis.png" % [DIR, id, v]):
			other.emission_texture = load("%s%s_%s_emis.png" % [DIR, id, v])
		for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			for i in mesh.mesh.get_surface_count():
				var velo := mesh.mesh.surface_get_material(i).resource_name.ends_with("_velo")
				mesh.set_surface_override_material(i, _veil(other, meta) if velo else other)
			var node_name := String(mesh.name)
			mesh.visible = node_name in variants[v].muestra or not (node_name in meta.apagados or node_name in variants[v].oculta)
		var light := root.find_child("nucleo", true, false) as OmniLight3D
		if light and meta.get("luces", {}).has(v):
			light.light_color = Color(str(meta.luces[v]))
		root.name = "%s_%s" % [id, v]
		var scene := PackedScene.new()
		scene.pack(root)
		print("%s_%s.tscn: %s" % [id, v, error_string(ResourceSaver.save(scene, "%s%s_%s.tscn" % [DIR, id, v]))])
	root.free()

## La ranura "velo": a dos caras y, si la criatura lo pide, translúcida.
func _veil(base: StandardMaterial3D, meta: Dictionary) -> StandardMaterial3D:
	var m := base.duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if meta.veil != null:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		m.albedo_color.a = float(meta.veil)
	return m

func _path(root: Node, n: Node) -> String:
	var parts: PackedStringArray = []
	while n != root:
		parts.insert(0, n.name)
		n = n.get_parent()
	return "/".join(parts)

func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])

func _bone(skel: Skeleton3D, n: String) -> int:
	var i := skel.find_bone(n)
	return i if i >= 0 else skel.find_bone(n.replace(".", "_"))

func _attach(root: Node3D, skel: Skeleton3D, node_name: String, bone: String) -> BoneAttachment3D:
	var at := BoneAttachment3D.new()
	at.name = node_name
	skel.add_child(at)
	at.owner = root
	at.bone_name = skel.get_bone_name(_bone(skel, bone))
	return at

func _animation(clip: Dictionary, skel: Skeleton3D, path: String) -> Animation:
	var a := Animation.new()
	a.length = clip.len
	a.loop_mode = Animation.LOOP_LINEAR if clip.loop else Animation.LOOP_NONE
	for bone_name: String in clip.tracks:
		if bone_name.begins_with("rein_"): # las lleva el juego a los puños
			continue
		var i := _bone(skel, bone_name)
		assert(i >= 0, "hueso " + bone_name)
		var rest := skel.get_bone_rest(i)
		var rq := rest.basis.get_rotation_quaternion()
		var tr: Dictionary = clip.tracks[bone_name]
		var quats: Array = tr.q
		var rot := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(rot, "%s:%s" % [path, skel.get_bone_name(i)])
		var step: float = a.length / maxi(quats.size() - 1, 1)
		for k in quats.size():
			var q: Array = quats[k]
			a.rotation_track_insert_key(rot, k * step, (rq * Quaternion(q[1], q[2], q[3], q[0])).normalized())
		if tr.p != null:
			var pos := a.add_track(Animation.TYPE_POSITION_3D)
			a.track_set_path(pos, "%s:%s" % [path, skel.get_bone_name(i)])
			var locs: Array = tr.p
			for k in locs.size():
				a.position_track_insert_key(pos, k * step, rest.origin + rest.basis * _v(locs[k]))
	a.optimize()
	return a

func _material(id: String, meta: Dictionary) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED  # telas de una sola cara
	var tex := func(k: String) -> Texture2D: return load("%s%s_%s.png" % [DIR, id, k])
	m.albedo_texture = tex.call("albedo")
	m.normal_enabled = true
	m.normal_texture = tex.call("normal")
	var orm: Texture2D = tex.call("orm")
	m.ao_enabled = true
	m.ao_texture = orm
	m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness_texture = orm
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.metallic = 1.0
	m.metallic_texture = orm
	m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	if "emis" in meta.maps:
		m.emission_enabled = true
		m.emission = Color.BLACK
		m.emission_texture = tex.call("emis")
		m.emission_energy_multiplier = meta.emis
		if meta.get("tint") != null:
			m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			m.emission = Color(str(meta.tint))
	return m
