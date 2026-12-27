class_name PlayerBody
extends Node3D
## Cuerpo visible del jugador: humano base + armaduras intercambiables sobre un mismo esqueleto. Solo presentación.

const ESCENA := preload("res://assets/models/chars/jugador.tscn")
const SHADER := preload("res://assets/shaders/armadura.gdshader")
const TEX := "res://assets/models/chars/jugador_%s_%s.png"
const RANURAS: Array[StringName] = [&"cabeza", &"torso", &"manos", &"piernas", &"botas"]
## Pieza base -> ranura que la tapa. La cabeza y el pelo de la malla base no se usan: los pone Rostro.
const TAPA := {"base_torso": &"torso", "base_torso_brazos": &"torso", "base_antebrazos": &"torso",
	"base_manos": &"manos", "base_cadera": &"piernas", "base_canillas": &"piernas", "base_pies": &"botas"}
## En primera persona el cuerpo se corre atrás: la cámara está en el eje y si no, se mete en el pecho.
## Es la distancia del hueso de la cabeza por detrás del ojo: menos, y mirando abajo se ve el hueco del cuello.
const ATRAS := 0.3
## Alto del hueso de la cabeza en reposo.
const CABEZA := 1.52
## Lo que es piel en el cuerpo base y el tono con que está horneado.
const PIEL := {"base_manos": "ad7e68", "base_antebrazos": "a87a67", "base_canillas": "916854", "base_pies": "886250", "cuello": "916554"}
## Cascos y capuchas que dejan ver la barba.
const DEJAN_BARBA: Array[String] = ["cuero_cabeza_0", "placas_cabeza_0", "tunica_cabeza_0", "tunica_cabeza_1"]

static var _materiales: Dictionary = {}
static var _cuello: ArrayMesh

## Metros por ciclo de paso (dos pasos) de cada clip: los escribe tools/arte/personajes/andar.gd.
const CICLO := {&"walk": 1.5, &"run": 3.2}
## Hasta dónde gira la cadera hacia donde camina cuando va de costado.
const DE_COSTADO := 0.75

## De cabeza, casco, brazos y manos queda solo la sombra (las manos las dibuja el viewmodel).
var first_person := false:
	set(v):
		first_person = v
		_model.position.z = ATRAS if v else 0.0
		_refresh()

## Montado, las manos que se ven son las del cuerpo: van en las riendas.
var reins := false:
	set(v):
		if reins != v:
			reins = v
			_refresh()

## Montado y mirando para atrás el propio cuerpo quedaría delante de los ojos, hueco por el cuello: pasa entero a ser sombra.
var looking_back := false:
	set(v):
		if looking_back != v:
			looking_back = v
			_refresh()

var face: Rostro
var _model: Node3D
var _skeleton: Skeleton3D
var _anim: AnimationPlayer
var _meshes: Dictionary[String, MeshInstance3D] = {}
var _worn: Dictionary[StringName, String] = {} ## ranura -> nombre de la malla puesta
var _equipment: Dictionary = {}
var _weapons: Array[Node3D] = []
var _show_weapons := false
var _hands: Array[BoneAttachment3D] = []
var _aside := 0.0 ## giro de la cadera al andar de costado
var _follow: Array[float] = [0.0, 0.0] ## cuánto copia cada brazo (derecho, izquierdo) a la mano que se ve

func _init() -> void:
	_model = ESCENA.instantiate()
	add_child(_model)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0]
	_anim = _model.get_node(^"AnimationPlayer")
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		_meshes[String(mi.name)] = mi
		mi.material_override = family_material(String(mi.name).get_slice("_", 0))
		mi.extra_cull_margin = 1.0 # la malla se mueve con los huesos (sentado, montado)
	_neck()
	face = Rostro.on(_skeleton)
	set_look(Rostro.DE_FABRICA)
	for bone: String in ["handslot.r", "handslot.l"]:
		var at := BoneAttachment3D.new()
		_skeleton.add_child(at)
		var i := _skeleton.find_bone(bone)
		at.bone_name = _skeleton.get_bone_name(i if i >= 0 else _skeleton.find_bone(bone.replace(".", "_")))
		_hands.append(at)
	_refresh()

func _ready() -> void:
	if _anim.current_animation == "" and _anim.assigned_animation == &"":
		play(&"idle")

## Cara, pelo, barba y color; manos, brazos y pies toman el tono de la cara.
func set_look(look: Dictionary) -> void:
	face.wear(look)
	for n: String in PIEL:
		var tone := Rostro.ratio(face.look[&"cara"], Color(str(PIEL[n])))
		_meshes[n].set_instance_shader_parameter(&"tono_piel", Vector3(tone.r, tone.g, tone.b))
	_refresh()

## El escote de la malla base, sin la cabeza: por encima va el cuello de la cara elegida.
func _neck() -> void:
	var base := _meshes["base_cabeza"]
	if _cuello == null:
		var a := base.mesh.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var keep := PackedInt32Array()
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for i in range(0, idx.size(), 3):
			if maxf(v[idx[i]].y, maxf(v[idx[i + 1]].y, v[idx[i + 2]].y)) < CABEZA - 0.005:
				keep.append_array(idx.slice(i, i + 3))
		for i in v.size():
			v[i] -= nr[i] * lerpf(0.0025, 0.010, smoothstep(CABEZA - 0.05, CABEZA - 0.02, v[i].y))
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_INDEX] = keep
		_cuello = ArrayMesh.new()
		_cuello.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, base.mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	var mi := MeshInstance3D.new()
	mi.name = "cuello"
	mi.mesh = _cuello
	mi.skin = base.skin
	mi.material_override = base.material_override
	mi.extra_cull_margin = 1.0
	base.get_parent().add_child(mi)
	mi.skeleton = base.skeleton
	_meshes["cuello"] = mi
	for n: String in ["base_cabeza", "base_pelo"]:
		_meshes[n].free()
		_meshes.erase(n)

## idle | walk | run | sit | jump | montado_<animal> | galope_<animal>
func play(clip: StringName, speed := 1.0) -> void:
	if _anim.has_animation(clip):
		_anim.speed_scale = speed
		if _anim.current_animation != String(clip):
			_anim.play(clip, 0.2)

## De pie, derecho y sin moverse: para mirarle la cara.
func hold_still() -> void:
	_anim.play(&"idle")
	_anim.seek(0.0, true)
	_anim.pause()
	for n: String in ["hips", "spine", "chest", "head"]:
		var i := _bone(n)
		_skeleton.set_bone_pose_rotation(i, _skeleton.get_bone_rest(i).basis.get_rotation_quaternion())

## A caballo: el clip del animal, y al galope al mismo compás (`cycle` 0..1; negativo, libre).
func ride(mount: StringName, run: bool, cycle: float) -> void:
	var clip := StringName(("galope_" if run else "montado_") + mount)
	play(clip)
	if cycle >= 0.0 and _anim.current_animation == String(clip):
		_anim.seek(cycle * _anim.get_animation(clip).length)

## Andar a ritmo: `phase` son los pasos dados (uno por pie), `pace` los metros por segundo. Los pies pisan donde van.
func walk(clip: StringName, pace: float, phase: float, aside := 0.0) -> void:
	if not _anim.has_animation(clip):
		return
	var length := _anim.get_animation(clip).length
	play(clip, pace / float(CICLO[clip]) * length)
	var at := fposmod(phase * 0.5, 1.0)
	var off := wrapf(at - _anim.current_animation_position / length, -0.5, 0.5)
	if absf(off) > 0.03:
		_anim.seek(at * length)
	_aside = lerpf(_aside, aside, 0.2)

func stand() -> void:
	_aside = lerpf(_aside, 0.0, 0.2)

## La sombra hace lo mismo que las manos que se ven: cada brazo del cuerpo va, con cinemática inversa, a la mano del viewmodel.
func follow_hands(arms: Array[Viewmodel.Arm], want: Array[float], delta: float) -> void:
	for i in 2:
		_follow[i] = move_toward(_follow[i], want[i], delta * 7.0)
		if _follow[i] > 0.001:
			_reach(arms[i], ["r", "l"][i], smoothstep(0.0, 1.0, _follow[i]))

func _bone(n: String) -> int:
	var i := _skeleton.find_bone(n)
	return i if i >= 0 else _skeleton.find_bone(n.replace(".", "_"))

func _reach(arm: Viewmodel.Arm, side: String, weight: float) -> void:
	var out := 1.0 if side == "r" else -1.0
	var inv := _skeleton.global_transform.affine_inverse()
	var upper := _bone("upperarm." + side)
	var lower := _bone("lowerarm." + side)
	var palm := _bone("hand." + side)
	var grip := _bone("handslot." + side)
	var shoulder := _skeleton.get_bone_global_pose(upper)
	var a := _skeleton.get_bone_rest(lower).origin.length()
	var b := (_skeleton.get_bone_global_rest(palm).origin - _skeleton.get_bone_global_rest(lower).origin).length()
	var to := (inv * arm.wrist.origin).lerp(_skeleton.get_bone_global_pose(palm).origin, 1.0 - weight) - shoulder.origin
	var reach := clampf(to.length(), absf(a - b) + 0.02, (a + b) * 0.995)
	var dir := to.normalized()
	var pole := Vector3(0.45 * out, -1.0, 0.35).slide(dir).normalized()
	var bend := acos(clampf((a * a + reach * reach - b * b) / (2.0 * a * reach), -1.0, 1.0))
	var up_dir := dir.rotated(dir.cross(pole).normalized(), bend)
	var elbow := shoulder.origin + up_dir * a
	var low_dir := (shoulder.origin + dir * reach - elbow).normalized()
	var rest_dir := Vector3(out, 0, 0) # reposo en T, palmas al piso, pulgares adelante
	var hand_now := inv.basis.orthonormalized() * arm.wrist.basis.orthonormalized()
	var weapon := inv.basis.orthonormalized() * arm.hand.global_basis.orthonormalized()
	var turn := hand_now * Basis(Vector3(0, out, 0), Vector3(0, 0, -1), Vector3(-out, 0, 0)).inverse()
	_aim(upper, _swing(rest_dir, up_dir, pole), weight)
	_aim(lower, _swing(rest_dir, low_dir, pole), weight)
	_aim(palm, turn, weight)
	_aim(grip, weapon * _skeleton.get_bone_global_rest(grip).basis.orthonormalized().inverse(), weight)

## Giro global que lleva el hueso del reposo a `dir`, con el codo doblando hacia `pole`.
static func _swing(from: Vector3, dir: Vector3, pole: Vector3) -> Basis:
	var hinge := dir.cross(pole).normalized()
	var rest_hinge := from.cross(Vector3.BACK).normalized() # en T el codo dobla para adelante
	return Basis(dir, hinge, dir.cross(hinge)) * Basis(from, rest_hinge, from.cross(rest_hinge)).inverse()

func _aim(bone: int, turn: Basis, weight: float) -> void:
	var parent := _skeleton.get_bone_global_pose(_skeleton.get_bone_parent(bone)).basis.orthonormalized()
	var goal := (parent.inverse() * turn * _skeleton.get_bone_global_rest(bone).basis.orthonormalized()).get_rotation_quaternion()
	_skeleton.set_bone_pose_rotation(bone, _skeleton.get_bone_pose_rotation(bone).slerp(goal, weight))

## La cadera mira para donde camina y el torso sigue de frente.
func _twist() -> void:
	if absf(_aside) < 0.01:
		return
	var spine := _bone("spine")
	var straight := _skeleton.get_bone_global_pose(spine).basis.orthonormalized()
	var hips := _bone("hips")
	_turn(hips, Basis(Vector3.UP, _aside) * _skeleton.get_bone_global_pose(hips).basis.orthonormalized())
	_turn(spine, straight)

func _turn(bone: int, to: Basis) -> void:
	var parent := _skeleton.get_bone_global_pose(_skeleton.get_bone_parent(bone)).basis.orthonormalized()
	_skeleton.set_bone_pose_rotation(bone, (parent.inverse() * to).get_rotation_quaternion())

## El dueño avanza la animación con `advance`, para leer los huesos del mismo cuadro.
func manual_animation() -> void:
	_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

func advance(delta: float) -> void:
	_anim.advance(delta)
	_twist()

## El hueco del puño en el mundo: 0 el derecho, 1 el izquierdo.
func grip(i: int) -> Vector3:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(_bone(["handslot.r", "handslot.l"][i])).origin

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
		if n == "cuello":
			slot_id = &"cabeza"
			worn = true
		elif n.begins_with("base_"):
			slot_id = TAPA.get(n, &"cabeza")
			worn = not (TAPA.has(n) and _worn.has(slot_id))
		var arms_only := slot_id == &"manos" or n.ends_with("brazos")
		var ghost := first_person and (slot_id == &"cabeza" or looking_back or (arms_only and not reins))
		_meshes[n].visible = worn
		_meshes[n].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if ghost else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if face:
		var hat: String = _worn.get(&"cabeza", "")
		face.cover(hat != "", hat != "" and hat not in DEJAN_BARBA)
		for mi in face.pieces():
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if first_person else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for w in _weapons:
		_shade(w)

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
		_shade(node)
		_weapons.append(node)

## En primera persona el arma del cuerpo es solo sombra (la que se ve es la del viewmodel). Montado va guardada.
func _shade(weapon: Node3D) -> void:
	weapon.visible = not reins # montado, el arma va guardada
	for mi: MeshInstance3D in weapon.find_children("*", "MeshInstance3D", true, false) + ([weapon] if weapon is MeshInstance3D else []):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if first_person else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

static func family_material(family: String) -> ShaderMaterial:
	if not _materiales.has(family):
		var m := ShaderMaterial.new()
		m.shader = SHADER
		for k: Array in [["albedo_tex", "albedo"], ["normal_tex", "normal"], ["orm_tex", "orm"], ["mascara_tex", "tinte"]]:
			if ResourceLoader.exists(TEX % [family, k[1]]):
				m.set_shader_parameter(k[0], load(TEX % [family, k[1]]))
		_materiales[family] = m
	return _materiales[family]
