class_name Rostro
extends Node3D
## Cara, pelo y barba sobre el esqueleto de cualquier cuerpo humano. Las piezas salen de tools/arte/personajes/caras.py:
## todas comparten el esqueleto de referencia, y el pelo y los sombreros traen una forma por cara (`cara_<id>`).
## Un aspecto es {cara, pelo, barba, color, canas, sombrero}: lo guardan el personaje y cada NpcDefinition.

const DIR := "res://assets/models/caras/"
const BODIES := "res://assets/models/chars/"
const SKIN := preload("res://assets/shaders/piel.gdshader")
const HAIR := preload("res://assets/shaders/pelo.gdshader")

## id -> [nombre, mujer, tono del cuello en la textura (la mediana, medida sobre <id>_piel.png)]
const CARAS := {
	&"teo": ["Teo", false, "b88f76"], &"dario": ["Darío", false, "a3765c"], &"amaru": ["Amaru", false, "936241"], &"idris": ["Idris", false, "5b3523"],
	&"abril": ["Abril", true, "cea187"], &"zaira": ["Zaira", true, "7a4b32"], &"mika": ["Mika", true, "d3a987"], &"greta": ["Greta", true, "d6aa92"],
	&"bruno": ["Bruno", false, "a5795f"], &"osvaldo": ["Osvaldo", false, "aa7f66"], &"ceferino": ["Ceferino", false, "a68572"], &"ramiro": ["Ramiro", false, "b78e74"],
	&"tupac": ["Tupac", false, "8b5b3b"], &"kofi": ["Kofi", false, "553220"], &"wen": ["Wen", false, "bc906b"], &"lisandro": ["Lisandro", false, "b28b74"],
	&"isela": ["Isela", true, "c79e86"], &"eufemia": ["Eufemia", true, "bb9076"], &"carmela": ["Carmela", true, "c9997d"], &"amina": ["Amina", true, "6f442d"],
	&"mei": ["Mei", true, "d2a784"], &"juana": ["Juana", true, "996748"], &"sofia": ["Sofía", true, "cfa58b"], &"rita": ["Rita", true, "d5a88f"],
}
## Las que elige el jugador: ningún vecino las lleva.
const DEL_JUGADOR: Array[StringName] = [&"teo", &"dario", &"amaru", &"idris", &"abril", &"zaira", &"mika", &"greta"]
const PELOS := {
	&"pelo_corto": "Corto", &"pelo_rapado": "Rapado", &"pelo_lado": "De lado", &"pelo_atras": "Para atrás", &"pelo_costados": "Costados al ras",
	&"pelo_rulos": "Rulos", &"pelo_melena": "Melena", &"pelo_largo": "Largo suelto", &"pelo_coleta": "Coleta", &"pelo_rodete": "Rodete",
	&"pelo_trenza": "Trenza", &"pelo_corona": "Trenza corona",
}
const BARBAS := {&"": "Sin barba", &"barba_corta": "Corta", &"barba_larga": "Larga", &"barba_candado": "Candado", &"barba_bigote": "Bigote"}
## id -> [nombre, raíz, punta]
const COLORES := {
	&"negro": ["Negro", "0b0908", "1f1814"], &"castano_oscuro": ["Café", "22160f", "46301f"], &"castano": ["Castaño", "38241a", "6b4a30"],
	&"caoba": ["Caoba", "3a170d", "74341c"], &"pelirrojo": ["Pelirrojo", "5c2810", "a8552a"], &"miel": ["Miel", "5a3d20", "94703f"],
	&"rubio": ["Rubio", "7a5a32", "c09a60"], &"ceniza": ["Ceniza", "4c443c", "857a6d"], &"gris": ["Gris", "55504c", "8f8a85"], &"blanco": ["Blanco", "9a958d", "d2cec6"],
}
const DE_FABRICA := {&"cara": &"teo", &"pelo": &"pelo_corto", &"barba": &"", &"color": &"castano_oscuro"}
## Tono con que build.py hornea manos y escote de los vecinos.
const PIEL_NEUTRA := Color("b08672")
## Borde de cada sombrero: (alto sobre los ojos adelante, cuánto baja por metro hacia la nuca). Lo de arriba no se dibuja.
const TAPAS := {&"guardia": Vector2(0.060, 0.0), &"aldeano": Vector2(0.080, 0.0), &"mercader_tobias": Vector2(0.070, 0.0), &"aldeana": Vector2(0.090, 0.75)}
const SIN_TAPA := Vector2(9.0, 0.0)
const BLINK_RANGE := 14.0

static var _skins: Dictionary = {} ## cara o atlas -> Material

var look: Dictionary = {}
var talking := false
var dialogue_open := -1.0
var shelter := 0.0
var _squint := 0.0
var _skeleton: Skeleton3D
var _pieces: Dictionary[StringName, MeshInstance3D] = {} ## cara | pelo | barba
var _blink := 2.0
var _shut := 0.0
var _mouth := 0.0
var _under := SIN_TAPA

static func on(skeleton: Skeleton3D) -> Rostro:
	var r := Rostro.new()
	r.name = "Rostro"
	r._skeleton = skeleton
	skeleton.add_child(r)
	return r

## Le pone cara a un vecino: `model` es la escena del cuerpo. Los que tienen la suya horneada (guardias de la orden) no cambian.
static func dress_npc(model: Node3D, body: StringName, aspect: Dictionary) -> Rostro:
	var skins := model.find_children("*_piel", "MeshInstance3D", true, false)
	if skins.is_empty() or aspect.is_empty():
		return null
	var r := on(model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D)
	var hat: bool = aspect.get(&"sombrero", true)
	r._under = TAPAS.get(body, SIN_TAPA) if hat else SIN_TAPA
	r.wear(aspect)
	for mi: MeshInstance3D in skins:
		mi.set_surface_override_material(0, _tinted(body, mi.get_active_material(0) as StandardMaterial3D, r.look[&"cara"]))
	for mi: MeshInstance3D in model.find_children("*_sombrero", "MeshInstance3D", true, false):
		mi.visible = hat
		_shape(mi, StringName("cara_" + r.look[&"cara"]), 1.0)
	return r

## Un aspecto válido a partir de lo que haya guardado (partidas viejas, datos a medias).
static func complete(aspect: Dictionary) -> Dictionary:
	var out := DE_FABRICA.duplicate()
	for k: Variant in aspect:
		out[StringName(str(k))] = StringName(str(aspect[k])) if aspect[k] is String or aspect[k] is StringName else aspect[k]
	if not CARAS.has(out[&"cara"]):
		out[&"cara"] = DE_FABRICA[&"cara"]
	if out[&"pelo"] != &"" and not PELOS.has(out[&"pelo"]):
		out[&"pelo"] = DE_FABRICA[&"pelo"]
	if not BARBAS.has(out[&"barba"]):
		out[&"barba"] = &""
	if not COLORES.has(out[&"color"]):
		out[&"color"] = DE_FABRICA[&"color"]
	return out

static func skin_tone(face: StringName) -> Color:
	return Color(str(CARAS[face][2]))

func wear(aspect: Dictionary) -> void:
	var before := look
	look = complete(aspect)
	for k: StringName in [&"cara", &"pelo", &"barba"]:
		if before.get(k) != look[k] or not _pieces.has(k):
			_swap(k, look[k])
	for k: StringName in [&"pelo", &"barba"]:
		if _pieces.has(k):
			for face: StringName in CARAS:
				_shape(_pieces[k], StringName("cara_" + face), 1.0 if face == look[&"cara"] else 0.0)
	_paint()

func piece(k: StringName) -> MeshInstance3D:
	return _pieces.get(k)

func pieces() -> Array[MeshInstance3D]:
	return _pieces.values()

func _swap(k: StringName, id: StringName) -> void:
	if _pieces.has(k):
		_pieces[k].free()
		_pieces.erase(k)
	if id == &"" or not ResourceLoader.exists(DIR + id + ".glb"):
		return
	var scene := (load(DIR + id + ".glb") as PackedScene).instantiate()
	var src := scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var mi := MeshInstance3D.new()
	mi.name = k
	mi.mesh = src.mesh
	mi.skin = _fit(src.skin, scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D)
	mi.extra_cull_margin = 1.0
	add_child(mi)
	mi.skeleton = ^"../.."
	for i in mi.mesh.get_surface_count():
		mi.set_surface_override_material(i, _material(mi.mesh.surface_get_material(i).resource_name))
	scene.free()
	_pieces[k] = mi

## La cabeza va entera a donde el cuerpo tiene el hueso `head`: el cuello no se estira aunque el cuerpo sea más alto.
func _fit(src: Skin, reference: Skeleton3D) -> Skin:
	var shift := _skeleton.get_bone_global_rest(_skeleton.find_bone("head")).origin - reference.get_bone_global_rest(reference.find_bone("head")).origin
	var out := Skin.new()
	for i in src.get_bind_count():
		var bone := String(src.get_bind_name(i))
		if bone == "":
			bone = reference.get_bone_name(src.get_bind_bone(i))
		var at := _skeleton.find_bone(bone)
		out.add_named_bind(bone, _skeleton.get_bone_global_rest(maxi(at, 0)).affine_inverse() * Transform3D(Basis(), shift))
	return out

func _material(slot: String) -> Material:
	var face: StringName = look[&"cara"]
	var key := slot if slot not in ["piel", "ojos"] else slot + "/" + face
	if _skins.has(key):
		return _skins[key]
	var m: Material
	match slot:
		"piel":
			var s := ShaderMaterial.new()
			s.shader = SKIN
			for t: Array in [["albedo_tex", "piel"], ["normal_tex", "normal"], ["rugo_tex", "rugo"]]:
				s.set_shader_parameter(t[0], load("%s%s_%s.png" % [DIR, face, t[1]]))
			m = s
		"ojos":
			var e := StandardMaterial3D.new()
			e.albedo_texture = load("%s%s_ojos.png" % [DIR, face])
			e.vertex_color_use_as_albedo = true
			e.roughness = 0.1
			MaterialLibrary.relieve(e, "cristal")
			e.normal_scale = 0.08
			m = e
		_:
			var h := ShaderMaterial.new()
			h.shader = HAIR
			h.set_shader_parameter("mechones", slot == "pelo")
			var path := DIR + ("pestanas" if slot == "pestanas" else "pelo") + "_atlas"
			h.set_shader_parameter("atlas", load(path + ".png"))
			h.set_shader_parameter("detalle_tex", load(path + "_detalle.png"))
			h.set_shader_parameter("recorte", 0.38 if slot == "pelo" else 0.3)
			h.set_shader_parameter("barba", 1.0 if slot == "barba" else 0.0)
			m = h
	_skins[key] = m
	return m

func _paint() -> void:
	var c: Array = COLORES[look[&"color"]]
	var root := Color(str(c[1]))
	var tip := Color(str(c[2]))
	for k: StringName in [&"pelo", &"barba"]:
		if _pieces.has(k):
			var mi := _pieces[k]
			mi.set_instance_shader_parameter(&"color_raiz", root)
			mi.set_instance_shader_parameter(&"color_punta", tip)
			mi.set_instance_shader_parameter(&"canas", float(look.get(&"canas", 0.0)))
			mi.set_instance_shader_parameter(&"tapa", _under if k == &"pelo" else SIN_TAPA)
	if _pieces.has(&"cara"):
		var face := _pieces[&"cara"]
		face.set_instance_shader_parameter(&"color_pelo", root.lerp(tip, 0.25))
		face.set_instance_shader_parameter(&"calvo", 0.0 if _pieces.has(&"pelo") else 1.0)
		face.set_instance_shader_parameter(&"color_raiz", Color("120b08")) # pestañas
		face.set_instance_shader_parameter(&"color_punta", Color("1a100b"))
		face.set_instance_shader_parameter(&"tapa", SIN_TAPA)

## Con casco o capucha el pelo no se ve.
func cover(hair: bool, beard: bool) -> void:
	for p: Array in [[&"pelo", hair], [&"barba", beard]]:
		if _pieces.has(p[0]):
			_pieces[p[0]].visible = not p[1]

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not _pieces.has(&"cara") or cam.global_position.distance_squared_to(_skeleton.global_position) > BLINK_RANGE * BLINK_RANGE:
		return
	_blink -= delta
	if _blink <= 0.0:
		_blink = randf_range(2.2, 5.5)
		_shut = 0.16
	_shut = maxf(0.0, _shut - delta)
	_squint = lerpf(_squint,shelter,1.0-exp(-5.0*delta))
	_shape(_pieces[&"cara"], &"parpadeo", maxf(_squint,sin(_shut / 0.16 * PI)))
	var open := (0.35 + 0.35 * sin(Time.get_ticks_msec() * 0.013) + 0.3 * sin(Time.get_ticks_msec() * 0.0217)) if talking else 0.0
	if dialogue_open >= 0:
		open = dialogue_open
	_mouth = move_toward(_mouth, clampf(open, 0.0, 1.0), delta * 10.0)
	for k: StringName in [&"cara", &"barba"]:
		if _pieces.has(k):
			_shape(_pieces[k], &"habla", _mouth)

static func _shape(mi: MeshInstance3D, shape: StringName, value: float) -> void:
	var i := mi.find_blend_shape_by_name(shape)
	if i >= 0 and not is_equal_approx(mi.get_blend_shape_value(i), value):
		mi.set_blend_shape_value(i, value)

## Manos y escote del cuerpo, al tono de la cara.
static func _tinted(body: StringName, base: StandardMaterial3D, face: StringName) -> StandardMaterial3D:
	var key := "%s/%s" % [body, face]
	if not _skins.has(key):
		var m := base.duplicate() as StandardMaterial3D
		m.albedo_color = ratio(face, PIEL_NEUTRA).linear_to_srgb()
		_skins[key] = m
	return _skins[key]

## Por cuánto multiplicar (en lineal) una piel horneada en `baked` para que quede como la de la cara.
static func ratio(face: StringName, baked: Color) -> Color:
	var want := skin_tone(face).srgb_to_linear()
	var have := baked.srgb_to_linear()
	return Color(want.r / have.r, want.g / have.g, want.b / have.b)
