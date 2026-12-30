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

## Armas guardadas: van a la espalda; las dagas, a la cintura.
var sheathed := false:
	set(v):
		if sheathed != v:
			sheathed = v
			_arm()

## Corriendo: [apertura de los brazos, brazos atrás (+ adelante)], en radianes. Solo se ve de afuera.
const BRAZOS_AL_CORRER := {"Guerrero": [0.32, 0.0], "Asesino": [0.12, -0.55], "Ninja": [0.18, -1.15],
	"Arcano": [-0.05, -0.2], "Mentalista": [0.3, -0.3], "Druida": [0.42, 0.35]}
var _stow: Array[BoneAttachment3D] = []
var _run := 0.0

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
var _aside_goal := 0.0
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
	_match_off()
	if _anim.has_animation(clip):
		_anim.speed_scale = speed
		if _anim.current_animation != String(clip):
			_anim.play(clip, 0.2)

## De pie, derecho y sin moverse: para mirarle la cara.
func hold_still() -> void:
	_match_off()
	_melt = 0.0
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
## Con capturas (MotionMatch) la pose la elige la búsqueda; `turn` es cuánto gira el cuerpo, en radianes por segundo.
func walk(clip: StringName, pace: float, phase: float, aside := 0.0, turn := 0.0, delta := 1.0 / 60.0) -> void:
	if _matcher != null:
		if not _matching:
			_matching = true
			_matcher.start()
		_matcher.aim(pace, turn, phase * 0.5, delta)
		_aside_goal = aside
		return
	if not _anim.has_animation(clip):
		return
	var length := _anim.get_animation(clip).length
	play(clip, pace / float(CICLO[clip]) * length)
	var at := fposmod(phase * 0.5, 1.0)
	var off := wrapf(at - _anim.current_animation_position / length, -0.5, 0.5)
	if absf(off) > 0.03:
		_anim.seek(at * length)
	_aside_goal = aside

func stand() -> void:
	_aside_goal = 0.0

## Para que otro lo repita igual (cooperativo): dónde está el modelo y si va al galope.
func model_transform() -> Transform3D:
	return _model.global_transform

func galloping() -> bool:
	return String(_anim.current_animation).begins_with("galope_")

# --- Motion Matching ---

const MELT := 0.24 ## lo que tarda en fundirse una pose con la siguiente
var _matcher: MotionMatch = MotionMatch.new() if MotionMatch.ready() else null
var _matching := false
var _melt := 0.0
var _melt_ask := false
var _shown: Array[Quaternion] = [] ## la pose base que se vio en el cuadro anterior
var _off: Array[Quaternion] = []
var _shown_hips := Vector3.ZERO
var _off_hips := Vector3.ZERO

## ¿Hay capturas para mover las piernas?
func captured() -> bool:
	return _matcher != null

func _match_off() -> void:
	if _matching:
		_matching = false
		_melt_ask = true

## La pose base del cuadro: la captura elegida o el clip. Al saltar de una a otra, la diferencia se disuelve sola.
func _base_pose(delta: float) -> void:
	var count := _skeleton.get_bone_count()
	var hip := _bone("hips")
	if _matching:
		var jumped := _matcher.step(delta)
		_melt_ask = _melt_ask or jumped
		for i in count:
			_skeleton.set_bone_pose_rotation(i, _matcher.rotation(i))
		var rest := _skeleton.get_bone_rest(_skeleton.get_bone_parent(hip)).basis.orthonormalized()
		_skeleton.set_bone_pose_position(hip, _skeleton.get_bone_rest(hip).origin + rest.inverse() * _matcher.hips())
	else:
		_anim.advance(delta)
	if _matcher == null:
		return
	if _melt_ask and _shown.size() == count:
		_melt = MELT
		_off.resize(count)
		for i in count:
			_off[i] = (_shown[i] * _skeleton.get_bone_pose_rotation(i).inverse()).normalized()
		_off_hips = _shown_hips - _skeleton.get_bone_pose_position(hip)
	_melt_ask = false
	_shown.resize(count)
	if _melt > 0.0:
		var w := smoothstep(0.0, 1.0, _melt / MELT)
		for i in count:
			_skeleton.set_bone_pose_rotation(i, (Quaternion.IDENTITY.slerp(_off[i], w) * _skeleton.get_bone_pose_rotation(i)).normalized())
		_skeleton.set_bone_pose_position(hip, _skeleton.get_bone_pose_position(hip) + _off_hips * w)
		_melt -= delta
	for i in count:
		_shown[i] = _skeleton.get_bone_pose_rotation(i)
	_shown_hips = _skeleton.get_bone_pose_position(hip)
	if _matching:
		_steps(delta)
	else:
		_held = [Vector3.INF, Vector3.INF]
		_slip = [Vector3.ZERO, Vector3.ZERO]

## Pie clavado: el punto del mundo donde pisó, y lo que falta para volver a la animación al soltarse.
const SLIP_MAX := 0.24
var _held: Array[Vector3] = [Vector3.INF, Vector3.INF]
var _slip: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]

## El paso se alarga o acorta lo que pide la velocidad, y el pie apoyado no se mueve de donde pisó.
func _steps(delta: float) -> void:
	# De costado la cadera gira después (_twist): el punto del piso se mira ya girado.
	var pivot := _skeleton.get_bone_global_pose(_bone("hips")).origin
	var turn := Basis(Vector3.UP, _aside)
	var xf := _skeleton.global_transform * Transform3D(turn, pivot - turn * pivot)
	for i in 2:
		var side: String = [".l", ".r"][i]
		var foot := _skeleton.get_bone_global_pose(_bone("foot" + side)).origin
		foot.z = pivot.z + (foot.z - pivot.z) * _matcher.reach
		var free := xf * foot
		if _matcher.planted(i):
			if _held[i] == Vector3.INF:
				_held[i] = free + _slip[i]
			_slip[i] = (_held[i] - free).slide(Vector3.UP)
			if _slip[i].length() > SLIP_MAX: # se fue lejos: da el paso
				_held[i] = Vector3.INF
		else:
			_held[i] = Vector3.INF
		if _held[i] == Vector3.INF:
			_slip[i] = _slip[i] * exp(-14.0 * delta)
		_place_foot(side, xf.affine_inverse() * (free + _slip[i]), Vector3.FORWARD)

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

var _foot_offsets := [0.0,0.0]
var _previous_speed := 0.0
var _recoil := Vector3.ZERO
func recoil(direction: Vector3, amount: float) -> void:
	var d := global_basis.inverse()*direction.normalized()
	_recoil = Vector3(d.z,0,-d.x)*amount

## Cómo corre y cómo descansa cada clase: inclinación al correr, torso en reposo, ritmo y amplitud del vaivén.
const ESTILO := {
	"Guerrero": {"run": 0.085, "stand": -0.05, "freq": 0.6, "sway": 0.02},
	"Asesino": {"run": 0.15, "stand": -0.17, "freq": 1.1, "sway": 0.012},
	"Ninja": {"run": 0.19, "stand": -0.11, "freq": 0.5, "sway": 0.004},
	"Arcano": {"run": 0.035, "stand": 0.05, "freq": 0.7, "sway": 0.018},
	"Mentalista": {"run": 0.015, "stand": 0.075, "freq": 0.9, "sway": 0.028},
	"Druida": {"run": 0.115, "stand": -0.08, "freq": 0.8, "sway": 0.045},
}
const SIN_ESTILO := {"run": 0.064, "stand": 0.0, "freq": 0.73, "sway": 0.02}

func style() -> Dictionary:
	var p := get_parent() as Player
	return ESTILO.get(p.combatant.hero_class if p and p.combatant else "", SIN_ESTILO)

var _drive := 0.0
var _idle_time := 0.0
var _lean_target := Vector3.ZERO
var _posture := Vector3.ZERO

func motion(delta: float, velocity: Vector3, grounded: bool) -> void:
	var forward := -global_basis.z.dot(velocity)
	var accel := clampf((forward - _previous_speed) / maxf(0.001,delta), -26,26)
	_previous_speed = forward
	if not grounded:
		_foot_offsets = [0.0,0.0]
		_idle_time = 0
		_lean_target = Vector3.ZERO
		_drive = 0
		return
	_drive = lerpf(_drive, accel, 1.0 - exp(-11.0 * delta))
	_idle_time = _idle_time + delta if velocity.length_squared() < 0.16 and _pose_left <= 0 else 0.0
	var rest := smoothstep(3.0,5.0,_idle_time)
	var weather := GameSession.world.weather
	var cold := weather in [&"nieve",&"ventisca"]
	var shelter := 0.085 if weather in [&"tormenta",&"lluvia",&"ventisca"] else 0.0
	var shiver := sin(_idle_time * 31) * 0.013 if cold else 0.0
	var mine := style()
	var stand := float(mine["stand"]) * (1.0 - clampf(velocity.length() / 2.0, 0.0, 1.0))
	_lean_target = Vector3(-_drive*0.006 - shelter + stand + rest*sin(_idle_time*1.6)*0.018, rest*sin(_idle_time*float(mine["freq"]))*0.064, rest*(sin(_idle_time*float(mine["freq"])*1.25)*float(mine["sway"])+shiver))

# Ajuste de dos segmentos sobre la pose animada. La pierna que avanza conserva su elevación.
func plant_feet(delta: float, exclude: RID) -> void:
	var space := get_world_3d().direct_space_state
	var xf := _skeleton.global_transform
	var inv := xf.affine_inverse()
	for i in 2:
		var side := ".l" if i == 0 else ".r"
		var hip := _bone("upperleg" + side)
		var knee := _bone("lowerleg" + side)
		var foot := _bone("foot" + side)
		if mini(hip,mini(knee,foot)) < 0:
			continue
		var a := _skeleton.get_bone_global_pose(hip)
		var b := _skeleton.get_bone_global_pose(knee)
		var end := _skeleton.get_bone_global_pose(foot)
		var ankle := xf * end.origin
		var sole := _skeleton.get_bone_global_rest(foot).origin.y
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(ankle + Vector3.UP*0.25, ankle - Vector3.UP*0.46, 1, [exclude]))
		var lift := 0.0
		if not hit.is_empty() and hit.normal.y > 0.6:
			var contact := 1.0 - smoothstep(0.04,0.22,end.origin.y - sole)
			lift = clampf(hit.position.y + sole - ankle.y,-0.16,0.21)*contact
		_foot_offsets[i] = lerpf(_foot_offsets[i],lift,1.0-exp(-23.0*delta))
		if absf(_foot_offsets[i]) < 0.002:
			continue
		var target := inv * (ankle + Vector3.UP * float(_foot_offsets[i]))
		_place_foot(side, target, inv.basis * -global_basis.z)

## Pierna de dos segmentos: el tobillo en `target` y la rodilla hacia `front`, en el espacio del esqueleto.
func _place_foot(side: String, target: Vector3, front: Vector3) -> void:
	var hip := _bone("upperleg" + side)
	var knee := _bone("lowerleg" + side)
	var foot := _bone("foot" + side)
	var a := _skeleton.get_bone_global_pose(hip)
	var b := _skeleton.get_bone_global_pose(knee)
	var end := _skeleton.get_bone_global_pose(foot)
	var axis := (target-a.origin).normalized()
	var upper := b.origin-a.origin
	var lower := end.origin-b.origin
	var dist := clampf(target.distance_to(a.origin),0.05,upper.length()+lower.length()-0.001)
	var along := (upper.length_squared()-lower.length_squared()+dist*dist)/(2.0*dist)
	var pole := front.slide(axis).normalized()
	var bend := axis*along + pole*sqrt(maxf(0,upper.length_squared()-along*along))
	_turn(hip,Basis(Quaternion(upper.normalized(),bend.normalized()))*a.basis.orthonormalized())
	_turn(knee,Basis(Quaternion(lower.normalized(),(axis*dist-bend).normalized()))*b.basis.orthonormalized())
	_turn(foot,end.basis.orthonormalized())

var _pose_left := 0.0
var _pose_duration := 0.46
var _pose_from := Vector3.ZERO
var _pose_now := Vector3.ZERO
var _pose_angle := Vector3.ZERO

var turn_bias := 0.0
var _breath := 0.0
var _wound := 0.0
var _fatigue := 0.0
var _gesture := Vector3.ZERO

func finisher() -> void:
	cancel_technique()
	_pose_from = _pose_now
	_pose_duration = 0.58
	_pose_left = _pose_duration
	_pose_angle = Vector3(-0.42,0.64,0.17)
	_gesture = Vector3(-0.3,0.2,0.12)

## Golpe básico visto de afuera: `kind` es light, heavy, arrow o magic.
func swing(kind: String, combo := 0) -> void:
	cancel_technique()
	var side := -1.0 if combo % 2 else 1.0
	_limb = "ambas" if kind == "arrow" else "r"
	_contact = 0.45
	_pose_duration = 0.7 if kind == "heavy" else 0.42
	_pose_from = _pose_now
	_pose_left = _pose_duration
	_pose_angle = Vector3(-0.1, 0.35 * side, 0.05 * side)
	_gesture = _pose_angle * 0.5
	if kind in ["light", "heavy"]:
		_wind = Vector3(-1.9, 0.45 * side, 0.3)
		_stroke = Vector3(-1.15, -0.5 * side, -0.2)
		_follow_through = Vector3(-0.6, -0.75 * side, -0.35)
	else:
		_wind = Vector3(-1.3, 0.0, 0.0)
		_stroke = Vector3(-1.6, 0.0, 0.0)
		_follow_through = _stroke

## Extremidad que acompaña una técnica con firma.
var _limb := ""
var _preparing: StringName
var _contact := 0.26
var _stroke := Vector3.ZERO
var _wind := Vector3.ZERO
var _follow_through := Vector3.ZERO
var _channeling := false

func cancel_technique() -> void:
	if _preparing != &"":
		# Soltar la preparación sin dejar el brazo inmóvil ni completar el golpe.
		_pose_from = _pose_now
		_pose_duration = 0.12
		_pose_left = _pose_duration
		_pose_angle = Vector3.ZERO
		_gesture = Vector3.ZERO
	_limb = ""
	_channeling = false
	_preparing = &""
	_contact = 0.26

func prepare_technique(s: SpellSpec, duration: float, shield: bool) -> void:
	var own := Firma.gesto(s)
	if own.is_empty():
		return
	_preparing = s.key
	_limb = "r" if own.lado == "escudo" and not shield else own.lado
	_contact = own.contacto
	_pose_duration = maxf(duration, 0.05)
	_pose_from = _pose_now
	_pose_left = _pose_duration
	_pose_angle = own.cuerpo
	_gesture = own.cuerpo * 0.4
	_channeling = s.form == &"rayo" and s.modifier == &"persistencia"
	# La trayectoria de la mano y la torsión de muñeca vienen del mismo
	# gesto que se ve en primera persona. El espejo se aplica una sola vez.
	_wind = _arm_angles(own.golpe[1])
	_stroke = _arm_angles(own.golpe[2])
	_follow_through = _arm_angles(own.golpe[3])

static func _arm_angles(key: Array) -> Vector3:
	var pos: Vector3 = key[2]
	var rot: Vector3 = key[3]
	return Vector3(clampf(-1.36 - pos.y*1.65, -1.95, -0.52),
		clampf((pos.x - 0.21)*1.4, -0.8, 0.58), clampf(deg_to_rad(rot.z)*0.24, -0.44, 0.44))

func technique(s: SpellSpec) -> void:
	if not Firma.gesto(s).is_empty():
		# En el lanzamiento el controlador ya recorrió el envión. No reiniciarlo.
		if _preparing != s.key:
			var owner_player := get_parent() as Player
			var timing := Firma.ritmo(s)
			prepare_technique(s, timing.x + timing.y, owner_player != null and owner_player.combat != null and owner_player.combat.has_shield())
		_preparing = &""
		_pose_left = _pose_duration * (1.0 - _contact)
		return
	cancel_technique()
	var idx := maxi(0, SpellFactory.Kit.index(s.role, s.key))
	var side := -1.0 if idx % 2 else 1.0
	_pose_duration = 0.34 if s.physical else 0.56
	_pose_from = _pose_now
	_pose_left = _pose_duration
	_pose_angle = Vector3(-0.19 if s.physical else 0.09, side * (0.14 + 0.04 * (idx % 5)), 0.055 * side)
	var profile := SpellVfx.Art.profile(s)
	if not profile.is_empty():
		var family := str(profile.kind)
		var rhythm := float(profile.phase)
		_pose_duration *= 0.92+0.06*float(idx%4)
		_gesture = Vector3(0.11*cos(rhythm),0.16*sin(rhythm),0.08*side)
		_pose_angle += _gesture
		if family in ["hammer","claw","slash","sweep"]:
			_pose_angle.x -= 0.13
			_pose_angle.y *= 1.25
		elif family in ["well","drain","eye","ghost"]:
			_pose_angle.x += 0.09
	else:
		_gesture = Vector3.ZERO
	if s.form == &"escudo":
		_pose_angle.x = -0.12
	# En primera persona la mano del cuerpo queda contra la cámara: ahí manda el viewmodel.
	if is_inside_tree() and is_instance_valid(_skeleton) and not first_person:
		EnemyFx.burst(self, grip(1), s.color, 5 + idx % 6, 0.6 + 0.15 * (idx % 4))

func advance(delta: float) -> void:
	_base_pose(delta)
	_aside = lerpf(_aside, _aside_goal, 1.0 - exp(-13.0 * delta))
	_twist()
	_class_arms(delta)
	_recoil *= exp(-9.0*delta)
	var owner_player := get_parent() as Player
	var extra := Vector3.ZERO
	if owner_player and not owner_player.riding.active():
		_breath += delta*(2.4+_fatigue*4.7)
		_wound = lerpf(_wound,1.0-smoothstep(0.10,0.37,owner_player.health_ratio()),1-exp(-6*delta))
		_fatigue = lerpf(_fatigue,owner_player.tiredness(),1-exp(-5*delta))
		var pace := clampf(_previous_speed/5.0,-0.35,1.0)
		var lean := float(style()["run"])
		var hill := owner_player.slope()
		var lateral := global_basis.x.dot(owner_player.velocity)
		var spent := owner_player.viewmodel.spent() if owner_player.viewmodel else 0.0
		extra = Vector3(-pace*lean-hill*0.4-_wound*0.15+_fatigue*(sin(_breath)*0.04-0.10)-spent*0.28,turn_bias*0.48,-clampf(lateral*0.028,-0.12,0.12)+_wound*0.069)
	_posture = _posture.lerp(_lean_target+_recoil+extra,1.0-exp(-13.0*delta))
	if _posture.length_squared() > 0.000001:
		var torso := _bone("spine")
		_turn(torso,Basis.from_euler(_posture)*_skeleton.get_bone_global_pose(torso).basis.orthonormalized())
	if _pose_left > 0.0:
		_pose_left = maxf(0.0, _pose_left - delta)
		var spine := _bone("spine")
		var t := 1.0 - _pose_left / _pose_duration
		if _channeling and t > _contact and owner_player and owner_player.caster and is_instance_valid(owner_player.caster.channel):
			t = _contact
			_pose_left = _pose_duration * (1.0 - t)
		var attack := smoothstep(0.0, _contact, t)
		var recover := smoothstep(_contact, 1.0, t)
		var chest := _bone("chest")
		if chest >= 0:
			_turn(chest,Basis.from_euler(_gesture*attack*(1.0-recover))*_skeleton.get_bone_global_pose(chest).basis.orthonormalized())
		_pose_now = _pose_from.lerp(_pose_angle, attack) * (1.0 - recover)
		var pose := Basis.from_euler(_pose_now)
		_turn(spine, pose * _skeleton.get_bone_global_pose(spine).basis.orthonormalized())
		if _limb != "":
			_move_limb(t)

func _move_limb(t: float) -> void:
	var prep := _contact * 0.4
	var end := lerpf(_contact, 1.0, 0.42)
	var rise := smoothstep(0.0, prep, t)
	var strike := smoothstep(prep, _contact, t)
	var settle := smoothstep(_contact, end, t)
	var fade := 1.0 - smoothstep(end, 1.0, t)
	if _limb == "pie":
		var lift := rise * (1.0 - strike)
		_offset_bone("upperleg.r", Vector3(-0.88 * lift, 0, 0))
		_offset_bone("lowerleg.r", Vector3(0.93 * lift, 0, 0))
		return
	var angle := _wind.lerp(_stroke, strike).lerp(_follow_through, settle) * rise * fade
	var bend := (0.56 - 0.41*strike + 0.17*settle) * rise * fade
	if _limb in ["r", "ambas"]:
		_offset_bone("upperarm.r", angle)
		_offset_bone("lowerarm.r", Vector3(-bend, 0, angle.z * 0.38))
	if _limb in ["l", "escudo", "ambas"]:
		_offset_bone("upperarm.l", angle * Vector3(1, -1, -1))
		_offset_bone("lowerarm.l", Vector3(-bend, 0, -angle.z * 0.38))

func _offset_bone(joint: String, angles: Vector3) -> void:
	var bone := _bone(joint)
	if bone >= 0:
		_turn(bone, Basis.from_euler(angles) * _skeleton.get_bone_global_pose(bone).basis.orthonormalized())

func _class_arms(delta: float) -> void:
	var owner_player := get_parent() as Player
	if owner_player == null:
		return
	_run = move_toward(_run, 1.0 if owner_player.sprinting and owner_player.is_on_floor() else 0.0, delta * 5.0)
	var pose: Array = BRAZOS_AL_CORRER.get(owner_player.combatant.hero_class if owner_player.combatant else "", [])
	if _run <= 0.0 or pose.is_empty():
		return
	for i in 2:
		var bone := _bone(["upperarm.r", "upperarm.l"][i])
		var out := 1.0 if i == 0 else -1.0
		var turn := Basis(Vector3.RIGHT, float(pose[1]) * _run) * Basis(Vector3.BACK, float(pose[0]) * out * _run)
		_turn(bone, turn * _skeleton.get_bone_global_pose(bone).basis.orthonormalized())

## El hueco del puño en el mundo: 0 el derecho, 1 el izquierdo.
func grip(i: int) -> Vector3:
	var suffix := ".r" if i == 0 else ".l"
	var bone := _bone("handslot" + suffix)
	if bone < 0:
		bone = _bone("hand" + suffix)
	if bone < 0:
		return global_position + Vector3.UP * 1.25
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(bone).origin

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
		if sheathed:
			_stow_weapon(node, d.category, i)
		else:
			# el arco se sostiene con la izquierda
			_hands[1 if i == 1 or d.category == &"arco" else 0].add_child(node)
		_shade(node)
		_weapons.append(node)

func _stow_weapon(node: Node3D, category: StringName, i: int) -> void:
	if _stow.is_empty():
		for bone: String in ["chest", "hips"]:
			var at := BoneAttachment3D.new()
			_skeleton.add_child(at)
			at.bone_name = bone
			_stow.append(at)
	var side := -1.0 if i == 1 else 1.0
	if category == &"daga":
		node.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.85), Vector3(0.2 * side, 0.05, 0.02))
		_stow[1].add_child(node)
	else:
		# Cruzada en la espalda, con el mango asomando sobre el hombro.
		node.transform = Transform3D(Basis(Vector3.BACK, PI * 0.8 * side), Vector3(0.14 * side, 0.22, 0.2 + 0.03 * i))
		_stow[0].add_child(node)

## En primera persona el arma del cuerpo es solo sombra (la que se ve es la del viewmodel). Montado va guardada.
func _shade(weapon: Node3D) -> void:
	weapon.visible = not reins # montado, el arma va guardada
	for mi: MeshInstance3D in weapon.find_children("*", "MeshInstance3D", true, false) + ([weapon] if weapon is MeshInstance3D else []):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if first_person else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

static func family_material(family: String) -> ShaderMaterial:
	if not _materiales.has(family):
		var m := ShaderMaterial.new()
		m.shader = SHADER
		m.set_shader_parameter("pano_vivo", family == "tunica")
		for k: Array in [["albedo_tex", "albedo"], ["normal_tex", "normal"], ["orm_tex", "orm"], ["mascara_tex", "tinte"]]:
			if ResourceLoader.exists(TEX % [family, k[1]]):
				m.set_shader_parameter(k[0], load(TEX % [family, k[1]]))
		_materiales[family] = m
	return _materiales[family]
