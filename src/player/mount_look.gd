class_name MountLook
extends Node3D
## El animal que se ve: modelo y animación según lo que está haciendo. Sirve montado y suelto.

var id: StringName
var anim: AnimationPlayer
var _clip: StringName
var _once := 0.0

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
	_once = anim.get_animation(clip).length / speed
	anim.speed_scale = 1.0
	anim.play(clip, 0.12, speed)

## El andar que corresponde a esa velocidad, con las patas a ritmo.
func gait(speed: float, delta: float, charging := false) -> void:
	_once -= delta
	if _once > 0.0:
		return
	var v := absf(speed)
	var clip: StringName = &"idle"
	if v > 0.4:
		clip = &"walk"
		if v > 3.4:
			clip = &"trot" if has(&"trot") and v < 8.6 else &"run"
	if charging and has(&"charge"):
		clip = &"charge"
	var pace := 1.0
	if clip != &"idle" and has(clip):
		pace = clampf(v * anim.get_animation(clip).length / Mounts.stride(id, clip), 0.6, 2.2) * signf(speed)
	loop(clip, pace)

func loop(clip: StringName, pace := 1.0) -> void:
	if _once > 0.0 or not has(clip):
		return
	if _clip != clip:
		_clip = clip
		anim.play(clip, 0.25)
	anim.speed_scale = pace
