class_name MountLook
extends Node3D
## El animal que se ve: modelo y animación según lo que está haciendo. Sirve montado y suelto.

const FASTEST := 2.7 ## zancadas por segundo: más, y las patas son un borrón

var id: StringName
var anim: AnimationPlayer
var _clip: StringName
var _once := false
var _skeleton: Skeleton3D
var _back := -1
## Gestos hechos por código encima del andar: nombre -> [hueso, grados de cabeceo, de giro, de alabeo, vaivén (0 = fijo)].
const POSES := {
	&"brake": [["upper_fl", 28, 0, 0, 0], ["upper_fr", 34, 0, 0, 0], ["upper_hl", 26, 0, 0, 0], ["upper_hr", 22, 0, 0, 0], ["neck", 16, 0, 0, 0]],
	&"land": [["upper_fl", 22, 0, 0, 0], ["lower_fl", -48, 0, 0, 0], ["upper_fr", 22, 0, 0, 0], ["lower_fr", -48, 0, 0, 0],
		["upper_hl", 28, 0, 0, 0], ["lower_hl", -40, 0, 0, 0], ["upper_hr", 28, 0, 0, 0], ["lower_hr", -40, 0, 0, 0], ["neck", -18, 0, 0, 0]],
	&"lie": [["upper_fl", 20, 0, 0, 0], ["lower_fl", -110, 0, 0, 0], ["upper_fr", 20, 0, 0, 0], ["lower_fr", -110, 0, 0, 0],
		["upper_hl", 25, 0, 0, 0], ["lower_hl", -60, 0, 0, 0], ["upper_hr", 25, 0, 0, 0], ["lower_hr", -60, 0, 0, 0], ["neck", -12, 0, 0, 0]],
	## La pantera se echa como esfinge: las manos para adelante.
	&"sphinx": [["upper_fl", 68, 0, 0, 0], ["upper_fr", 68, 0, 0, 0],
		["upper_hl", 25, 0, 0, 0], ["lower_hl", -60, 0, 0, 0], ["upper_hr", 25, 0, 0, 0], ["lower_hr", -60, 0, 0, 0]],
	&"shake": [["neck", 0, 14, 22, 26], ["head", 0, 10, 26, 26], ["chest", 0, 0, 7, 26], ["spine1", 0, 0, -7, 26], ["tail1", 0, 26, 0, 20]],
	&"scratch": [["upper_hr", 62, 0, 0, 0], ["lower_hr", -55, 0, 0, 0], ["hock_hr", 26, 0, 0, 22], ["neck", -26, -24, 14, 0], ["head", -12, -18, 18, 0]],
	&"nuzzle": [["neck", -12, 0, 0, 0], ["head", -16, 0, 8, 7]],
	&"eat": [["neck", -34, 0, 0, 0], ["head", -14, 0, 0, 0], ["jaw", -13, 0, 0, 15]],
	&"rear": [["upper_fl", 55, 0, 0, 0], ["lower_fl", -80, 0, 0, 0], ["upper_fr", 40, 0, 0, 0], ["lower_fr", -95, 0, 0, 0], ["neck", 20, 0, 0, 0]],
}
const PAWS := ["paw_fl", "paw_fr", "paw_hl", "paw_hr"]
var pose: StringName = &""
var pose_weight := 0.0
var gaze := 0.0 ## giro de la cabeza hacia alguien, en radianes
var _wanted: StringName = &""
var _left := 0.0
var _clock := 0.0
var _written: Dictionary = {} ## hueso -> [lo que dejó la animación, lo que se escribió]

func _init() -> void:
	process_priority = 1 # después de la animación, para sumar encima

## Sostiene un gesto `seconds` segundos; &"" lo suelta.
func act(which: StringName, seconds := 1.0) -> void:
	_wanted = which
	_left = seconds

func acting() -> StringName:
	return _wanted if _left > 0.0 else &""

func _process(delta: float) -> void:
	_clock += delta
	_left = maxf(0.0, _left - delta)
	var want := acting()
	if want != &"" and (pose == want or pose_weight <= 0.0):
		pose = want
		pose_weight = move_toward(pose_weight, 1.0, delta * (12.0 if pose in [&"land", &"brake"] else 3.0))
	else:
		pose_weight = move_toward(pose_weight, 0.0, delta * (5.0 if pose in [&"land", &"brake"] else 2.5))
	overlay()

## Los giros van en los ejes del animal: cabeceo sobre X (+ levanta lo que apunta adelante), giro sobre Y, alabeo sobre Z.
func overlay() -> void:
	var s := _bones()
	if s == null:
		return
	# Si nadie reescribió el hueso desde la vez pasada (animación quieta), se parte de lo que había.
	for b: int in _written:
		if s.get_bone_pose_rotation(b).is_equal_approx(_written[b][1]):
			s.set_bone_pose_rotation(b, _written[b][0])
	_written.clear()
	if pose_weight > 0.0:
		for row: Array in POSES.get(&"sphinx" if pose == &"lie" and id == &"pantera" else pose, []):
			var wave := sin(_clock * float(row[4])) if float(row[4]) > 0.0 else 1.0
			_add(s, str(row[0]), Vector3(row[1], row[2], row[3]) * (PI / 180.0) * pose_weight * wave)
	if absf(gaze) > 0.01:
		_add(s, "neck", Vector3(0, gaze * 0.6, 0))
		_add(s, "head", Vector3(0, gaze * 0.4, 0))
	# El cuerpo baja lo que se hayan recogido las patas (la que menos): siguen apoyadas.
	var model := get_child(0) as Node3D if get_child_count() > 0 else null
	if model == null:
		return
	var lift := INF
	for n: String in PAWS:
		var i := s.find_bone(n)
		if i >= 0:
			lift = minf(lift, s.get_bone_global_pose(i).origin.y - s.get_bone_global_rest(i).origin.y)
	model.position.y = -clampf(lift, 0.0, 0.9) * pose_weight if lift < INF and pose_weight > 0.0 else 0.0

func _add(s: Skeleton3D, bone: String, angles: Vector3) -> void:
	var b := s.find_bone(bone)
	if b < 0 or angles == Vector3.ZERO:
		return
	var parent := s.get_bone_parent(b)
	var up := s.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis.IDENTITY
	var now := s.get_bone_pose_rotation(b)
	var turned := (up.inverse() * Basis.from_euler(angles) * s.get_bone_global_pose(b).basis.orthonormalized()).get_rotation_quaternion()
	s.set_bone_pose_rotation(b, turned)
	if _written.has(b):
		_written[b][1] = turned
	else:
		_written[b] = [now, turned]

static func make(which: StringName) -> MountLook:
	var look := MountLook.new()
	look.id = which
	look.name = "Montura"
	var path := Mounts.SCENE % which
	if ResourceLoader.exists(path):
		var model := (load(path) as PackedScene).instantiate() as Node3D
		look.add_child(model)
		var players := model.find_children("*", "AnimationPlayer", true, false)
		look.anim = players[0] as AnimationPlayer if not players.is_empty() else null
	return look

func has(clip: StringName) -> bool:
	return anim != null and anim.has_animation(clip)

## Una vez, por encima del andar.
func once(clip: StringName, speed := 1.0) -> void:
	if not has(clip):
		return
	_clip = clip
	_once = true
	anim.speed_scale = 1.0
	anim.play(clip, 0.12, speed)

## El andar que corresponde a esa velocidad, con las patas a ritmo.
func gait(speed: float, _delta: float, charging := false) -> void:
	var v := absf(speed)
	var clip: StringName = &"idle"
	if v > 0.4:
		# Cada aire hasta donde le dan las patas: más rápido, cambia de aire en vez de moverlas a lo loco.
		clip = &"walk"
		if v > Mounts.stride(id, &"walk") * 1.9:
			clip = &"trot" if has(&"trot") and v < Mounts.stride(id, &"trot") * 2.4 else &"run"
	if charging and has(&"charge"):
		clip = &"charge"
	var pace := 1.0
	if clip != &"idle" and has(clip):
		var length := anim.get_animation(clip).length
		pace = clampf(v * length / Mounts.stride(id, clip), 0.6, maxf(1.0, FASTEST * length)) * signf(speed)
	loop(clip, pace)

func loop(clip: StringName, pace := 1.0) -> void:
	if not has(clip):
		return
	# En vuelo no se llama a gait. El propio reproductor sabe si termino el gesto.
	if _once and anim.is_playing() and anim.current_animation == _clip:
		return
	_once = false
	if _clip != clip or not anim.is_playing():
		_clip = clip
		anim.play(clip, 0.25)
	anim.speed_scale = pace

func clip() -> StringName:
	return _clip

## Por dónde va el ciclo del clip puesto, 0..1.
func cycle() -> float:
	return fposmod(anim.current_animation_position / maxf(anim.current_animation_length, 0.01), 1.0) if anim and anim.is_playing() else 0.0

## Las riendas van a los puños de quien monta (en el mundo). Sin nadie arriba vuelven a la perilla.
func reins(left: Vector3, right: Vector3) -> void:
	var s := _bones()
	if s == null:
		return
	var in_ := s.global_transform.affine_inverse()
	for i in 2:
		var b := s.find_bone(["rein_l", "rein_r"][i])
		if b < 0:
			continue
		var up := s.get_bone_global_pose(s.get_bone_parent(b))
		s.set_bone_pose_position(b, up.affine_inverse() * (in_ * [left, right][i] as Vector3))

func drop_reins() -> void:
	var s := _bones()
	if s == null:
		return
	for n: String in ["rein_l", "rein_r"]:
		if s.find_bone(n) >= 0:
			s.reset_bone_pose(s.find_bone(n))

func _bones() -> Skeleton3D:
	if _skeleton == null:
		var found := find_children("*", "Skeleton3D", true, false)
		if not found.is_empty():
			_skeleton = found[0]
			_back = _skeleton.find_bone("spine1")
	return _skeleton

## Dónde está la silla en este cuadro, en el espacio del animal: el lomo sube, baja y se inclina con el andar.
func saddle() -> Transform3D:
	var seat := Mounts.seat(id)
	if _bones() == null:
		return Transform3D(Basis.IDENTITY, seat)
	var to_me := global_transform.affine_inverse() * _skeleton.global_transform
	var moved := to_me * _skeleton.get_bone_global_pose(_back) * (to_me * _skeleton.get_bone_global_rest(_back)).affine_inverse()
	return Transform3D(moved.basis.orthonormalized(), moved * seat)
