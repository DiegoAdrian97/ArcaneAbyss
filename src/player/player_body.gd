class_name PlayerBody
extends Node3D
## Cuerpo visible del jugador: humano base + armaduras intercambiables sobre un mismo esqueleto. Solo presentación.

const ESCENA := preload("res://assets/models/chars/jugador.tscn")
const SHADER := preload("res://assets/shaders/armadura.gdshader")
const TEX := "res://assets/models/chars/jugador_%s_%s.png"
const RANURAS: Array[StringName] = [&"cabeza", &"torso", &"manos", &"piernas", &"botas"]
## Pieza base -> ranura que la tapa.
const TAPA := {"base_pelo": &"cabeza", "base_torso": &"torso", "base_torso_brazos": &"torso", "base_antebrazos": &"torso",
	"base_manos": &"manos", "base_cadera": &"piernas", "base_canillas": &"piernas", "base_pies": &"botas"}
## En primera persona el cuerpo se corre atrás: la cámara está en el eje y si no, se mete en el pecho.
## Es la distancia del hueso de la cabeza por detrás del ojo: menos, y mirando abajo se ve el hueco del cuello.
const ATRAS := 0.3
## Alto del hueso de la cabeza en reposo.
const CABEZA := 1.52

static var _materiales: Dictionary = {}

## De cabeza, casco, brazos y manos queda solo la sombra (las manos las dibuja el viewmodel).
var first_person := false:
	set(v):
		first_person = v
		_model.position.z = ATRAS if v else 0.0
		_refresh()

## Montado y mirando para atrás el torso quedaría delante de los ojos: también pasa a ser solo sombra.
var looking_back := false:
	set(v):
		if looking_back != v:
			looking_back = v
			_refresh()

var _model: Node3D
var _skeleton: Skeleton3D
var _anim: AnimationPlayer
var _meshes: Dictionary[String, MeshInstance3D] = {}
var _worn: Dictionary[StringName, String] = {} ## ranura -> nombre de la malla puesta
var _equipment: Dictionary = {}
var _weapons: Array[Node3D] = []
var _show_weapons := false
var _hands: Array[BoneAttachment3D] = []

func _init() -> void:
	_model = ESCENA.instantiate()
	add_child(_model)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0]
	_anim = _model.get_node(^"AnimationPlayer")
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		_meshes[String(mi.name)] = mi
		mi.material_override = _material(String(mi.name).get_slice("_", 0))
		mi.extra_cull_margin = 1.0 # la malla se mueve con los huesos (sentado, montado)
	for bone: String in ["handslot.r", "handslot.l"]:
		var at := BoneAttachment3D.new()
		_skeleton.add_child(at)
		var i := _skeleton.find_bone(bone)
		at.bone_name = _skeleton.get_bone_name(i if i >= 0 else _skeleton.find_bone(bone.replace(".", "_")))
		_hands.append(at)
	_refresh()

func _ready() -> void:
	if _anim.current_animation == "":
		play(&"idle")

## idle | walk | run | sit | montado | jump
func play(clip: StringName, speed := 1.0) -> void:
	if _anim.has_animation(clip):
		_anim.speed_scale = speed
		if _anim.current_animation != String(clip):
			_anim.play(clip, 0.2)

## El dueño avanza la animación con `advance`, para leer los huesos del mismo cuadro.
func manual_animation() -> void:
	_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

func advance(delta: float) -> void:
	_anim.advance(delta)

## Posición del hueso de la cabeza en el mundo.
func head_position() -> Vector3:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(_skeleton.find_bone("head")).origin

## Corre todo el cuerpo para que la cabeza quede siempre igual respecto del ojo, haga lo que haga el clip.
func follow_eye(eye: Vector3, yaw: float) -> void:
	var at := eye + Basis(Vector3.UP, yaw).z * ATRAS + Vector3.DOWN * (Player.EYE_HEIGHT - CABEZA)
	global_position += at - head_position()

## Viste lo que haya en `equipment` (ranura -> ItemInstance), como CharacterState.equipment.
func dress(equipment: Dictionary) -> void:
	_equipment = equipment
	_worn.clear()
	for slot_id in RANURAS:
		var it: ItemInstance = equipment.get(slot_id)
		var d := it.definition() if it else null
		if d == null:
			continue
		var piece := "%s_%s_%d" % [SetColors.family(d), slot_id, SetColors.variant(d)]
		_worn[slot_id] = piece
		var colors := SetColors.of(d, it.rarity)
		for n: String in [piece, piece + "_brazos"]:
			if _meshes.has(n):
				for k: StringName in colors:
					_meshes[n].set_instance_shader_parameter(k, colors[k])
	_refresh()
	_arm()

## Mallas visibles ahora (nombres): para pruebas y capturas.
func visible_pieces() -> PackedStringArray:
	return PackedStringArray(_meshes.keys().filter(func(n: String) -> bool:
		return _meshes[n].visible and _meshes[n].cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY))

func mesh(piece: String) -> MeshInstance3D:
	return _meshes.get(piece)

func show_weapons(on: bool) -> void:
	_show_weapons = on
	_arm()

func _refresh() -> void:
	for n: String in _meshes:
		var slot_id: StringName = StringName(n.get_slice("_", 1))
		var worn: bool = _worn.get(slot_id, "") == n.trim_suffix("_brazos")
		if n.begins_with("base_"):
			slot_id = TAPA.get(n, &"cabeza")
			worn = not (TAPA.has(n) and _worn.has(slot_id))
		var ghost := first_person and (slot_id in [&"cabeza", &"manos"] or n.ends_with("brazos") or (looking_back and slot_id == &"torso"))
		_meshes[n].visible = worn
		_meshes[n].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if ghost else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for w in _weapons:
		w.visible = not first_person

func _arm() -> void:
	for w in _weapons:
		w.get_parent().remove_child(w)
		w.queue_free()
	_weapons.clear()
	if not _show_weapons:
		return
	for i in 2:
		var it: ItemInstance = _equipment.get([&"arma_principal", &"arma_secundaria"][i])
		var d := it.definition() if it else null
		if d == null or d.model_path == "" or not ResourceLoader.exists(d.model_path):
			continue
		var node := (load(d.model_path) as PackedScene).instantiate() as Node3D
		SetColors.tint_weapon(node, d)
		# el arco se sostiene con la izquierda
		_hands[1 if i == 1 or d.category == &"arco" else 0].add_child(node)
		node.visible = not first_person
		_weapons.append(node)

static func _material(family: String) -> ShaderMaterial:
	if not _materiales.has(family):
		var m := ShaderMaterial.new()
		m.shader = SHADER
		for k: Array in [["albedo_tex", "albedo"], ["normal_tex", "normal"], ["orm_tex", "orm"], ["mascara_tex", "tinte"]]:
			if ResourceLoader.exists(TEX % [family, k[1]]):
				m.set_shader_parameter(k[0], load(TEX % [family, k[1]]))
		_materiales[family] = m
	return _materiales[family]
