class_name ViewmodelOutfit
extends RefCounted
## Viste los brazos de primera persona: manga, guante o piel según el equipo, y los anillos.

const TEX := "res://assets/models/fp/fp_%s_%s.png"
const ANILLOS_GLB := "res://assets/models/fp/anillos.glb"
const SHADER := preload("res://assets/shaders/armadura.gdshader")
## Dedo que lleva el anillo en cada mano. Empuñando un arma el anular derecho queda tapado: ahí va en el índice.
const DEDO := {"l": "anular", "r": "indice"}
const PIEL := Color("9e7863") ## la mediana de fp_piel_albedo.png
const RADIO_ARO := 0.01 ## Radio interior de las mallas de anillos.glb.
const EN_DEDO := 0.022 ## Metros desde el nudillo: donde brazos.py midió el dedo.
## [radio, corrimiento hacia la palma] del dedo del anillo según lo que haya en las manos ("" = piel). Medidos sobre la malla:
## el hueso corre pegado al dorso, así que un aro centrado en él quedaría flotando.
const AJUSTE := {"": [0.0085, 0.0045], "tunica": [0.0092, 0.0044], "cuero": [0.0105, 0.0045], "placas": [0.0120, 0.0028]}
## anillo (base o legendario) -> [metal, rugosidad, malla]. Los de conjunto salen de FORMAS y de su elemento.
const ANILLOS := {
	&"anillo_cobre": [Color("b8704a"), 0.35, "aro"],
	&"anillo_plata": [Color("d4d8de"), 0.25, "aro"],
	&"anillo_hierro_frio": [Color("46566e"), 0.35, "aro"],
	&"anillo_obsidiana": [Color("17121f"), 0.05, "aro"],
	&"sortija_usurero": [Color("e6b23c"), 0.25, "aro_sello"],
}
const FORMAS := {&"erizo": "aro_puas", &"muda_serpiente": "aro_serpiente", &"dinamo": "aro_bobina", &"titiritero": "aro_hilo"}
const PLATA_OSCURA := Color("74747f")

static var _materiales: Dictionary = {}

## Materiales del GLB por nombre (fp_<atlas>). Una sola vez, al cargar.
static func prepare(scene: Node) -> void:
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var source := mi.mesh.surface_get_material(i)
			var atlas := source.resource_name.trim_prefix("fp_") if source else ""
			if SetColors.COMUN.has(atlas) or (atlas == "piel" and ResourceLoader.exists(TEX % [atlas, "albedo"])):
				mi.set_surface_override_material(i, _material(atlas))

static func dress(scene: Node, skeleton: Skeleton3D, equipment: Dictionary) -> void:
	var torso: ItemInstance = equipment.get(&"torso")
	var manos: ItemInstance = equipment.get(&"manos")
	var sleeve := _piece("manga", torso)
	var glove := _piece("guantes", manos)
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var piece := String(mi.name).trim_suffix("_r").trim_suffix("_l")
		var it: ItemInstance = null
		if piece.begins_with("manga_"):
			mi.visible = piece == (sleeve if torso else "manga_base")
			it = torso
		elif piece.begins_with("guantes_"):
			mi.visible = piece == glove
			it = manos
		elif piece.begins_with("piel_"):
			var tone := Rostro.ratio(GameSession.character.look.get(&"cara", &"teo"), PIEL)
			mi.set_instance_shader_parameter(&"tono_piel", Vector3(tone.r, tone.g, tone.b))
		if piece == "piel_antebrazo":
			mi.visible = torso == null
		elif piece == "piel_mano":
			mi.visible = manos == null
		if it and mi.visible:
			var colors := SetColors.of(it.definition(), it.rarity)
			for k: StringName in colors:
				mi.set_instance_shader_parameter(k, colors[k])
	var on_hands := SetColors.family(manos.definition()) if manos else ""
	_ring(skeleton, "l", equipment.get(&"anillo_1"), on_hands)
	_ring(skeleton, "r", equipment.get(&"anillo_2"), on_hands)

static func _piece(prefix: String, it: ItemInstance) -> String:
	return "%s_%s_%d" % [prefix, SetColors.family(it.definition()), SetColors.variant(it.definition())] if it else ""

static func _ring(skeleton: Skeleton3D, side: String, it: ItemInstance, on_hands: String) -> void:
	var old := skeleton.get_node_or_null("anillo_" + side)
	if old:
		skeleton.remove_child(old)
		old.queue_free()
	var bone := skeleton.find_bone("%s_1.%s" % [DEDO[side], side])
	if it == null or bone < 0 or not ResourceLoader.exists(ANILLOS_GLB):
		return
	var d := it.definition()
	var key: StringName = it.legendary_id if ANILLOS.has(it.legendary_id) else d.id
	var row: Array = ANILLOS.get(key, ANILLOS[&"anillo_plata"])
	var metal: Color = row[0]
	var shape: String = row[2]
	var gem := Color(0, 0, 0, 0)
	var glow := 0.0
	if d.collection != &"":
		var kind := SetColors.kind_of(d)
		metal = PLATA_OSCURA
		shape = FORMAS.get(d.collection, "aro_gema")
		gem = Color(SetColors.KIND[kind if kind != "" else "mezcla"][1])
		glow = 1.6
	elif shape == "aro" and Formulas.RARITIES.find(it.rarity) > 0:
		shape = "aro_gema"
		gem = UiKit.RARITY[it.rarity]
		glow = 0.4
	var source := (load(ANILLOS_GLB) as PackedScene).instantiate()
	var found := source.find_child(shape, true, false) as MeshInstance3D
	if found == null:
		source.free()
		return
	var ring := MeshInstance3D.new()
	ring.mesh = found.mesh
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in ring.mesh.get_surface_count():
		var m := ring.mesh.surface_get_material(i)
		var is_gem := m != null and m.resource_name.begins_with("gema")
		ring.set_surface_override_material(i, ViewmodelMeshes.mat(gem if gem.a > 0.0 else metal, 0.15, 0.1, glow) if is_gem
			else ViewmodelMeshes.mat(metal, row[1], ViewmodelMeshes.hand_metal()))
	source.free()
	var fit: Array = AJUSTE[on_hands]
	# Media vuelta: el adorno (+Z de la malla) va al dorso, que en los huesos de los dedos es -Z en las dos manos.
	ring.basis = Basis(Vector3.UP, PI).scaled(Vector3.ONE * (float(fit[0]) / RADIO_ARO))
	ring.position = Vector3(0, EN_DEDO, fit[1])
	var at := BoneAttachment3D.new()
	at.name = "anillo_" + side
	skeleton.add_child(at)
	at.bone_name = skeleton.get_bone_name(bone)
	at.add_child(ring)

static func _material(atlas: String) -> Material:
	if not _materiales.has(atlas):
		var maps := {}
		for map: String in ["albedo", "normal", "orm", "mascara"]:
			if ResourceLoader.exists(TEX % [atlas, map]):
				maps[map] = load(TEX % [atlas, map])
		if SetColors.COMUN.has(atlas):
			var m := ShaderMaterial.new()
			m.shader = SHADER
			for map: String in maps:
				m.set_shader_parameter(map + "_tex", maps[map])
			m.set_shader_parameter(&"fov_propio", ViewmodelMeshes.FOV)
			m.set_shader_parameter(&"recorte_z", ViewmodelMeshes.Z_CLIP)
			_materiales[atlas] = m
		else:
			var m := ViewmodelMeshes.mat(Color.WHITE, 1.0)
			m.albedo_texture = maps.get("albedo")
			m.normal_enabled = maps.has("normal")
			m.normal_texture = maps.get("normal")
			m.roughness_texture = maps.get("orm")
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			_materiales[atlas] = m
	return _materiales[atlas]
