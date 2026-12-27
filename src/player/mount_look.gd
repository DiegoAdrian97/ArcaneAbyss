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
