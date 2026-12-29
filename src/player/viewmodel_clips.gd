class_name ViewmodelClips
extends RefCounted
## Biblioteca de animaciones de primera persona horneada en Blender (tools/arte/brazos_anim.py).
## Un clip de familia se llama "<familia>__<nombre>"; sin familia, solo "<nombre>".
## Se leen las pistas directamente: no hay un AnimationPlayer corriendo.

const GLB := "res://assets/models/fp/brazos_anim.glb"
const CADENA := ["hombro", "brazo", "antebrazo", "torsion", "mano", "arma"]

static var _loaded := false
static var _anims: Dictionary[StringName, Animation] = {}
static var _tracks: Dictionary[StringName, Dictionary] = {} ## clip -> {hueso: [pista pos, pista rot]}
static var _rest: Dictionary[String, Transform3D] = {}

static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if not ResourceLoader.exists(GLB):
		return
	var scene := (load(GLB) as PackedScene).instantiate()
	var skeleton := scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for i in skeleton.get_bone_count():
		_rest[skeleton.get_bone_name(i)] = skeleton.get_bone_rest(i)
	var player := scene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	for name: StringName in player.get_animation_list():
		var anim := player.get_animation(name)
		var found := {}
		for t in anim.get_track_count():
			var bone := String(anim.track_get_path(t).get_concatenated_subnames())
			if not found.has(bone):
				found[bone] = [-1, -1]
			if anim.track_get_type(t) == Animation.TYPE_POSITION_3D:
				found[bone][0] = t
			elif anim.track_get_type(t) == Animation.TYPE_ROTATION_3D:
				found[bone][1] = t
		_anims[name] = anim
		_tracks[name] = found
	scene.free()

static func names() -> Array[StringName]:
	_load()
	return _anims.keys()

static func has(key: StringName) -> bool:
	_load()
	return _anims.has(key)

## El clip de esa familia; si no tiene uno propio, el común; si no hay, &"" (lo anima el código).
static func resolve(family: StringName, clip: StringName) -> StringName:
	if clip == &"":
		return &""
	var own := StringName("%s__%s" % [family, clip])
	if has(own):
		return own
	return clip if has(clip) else &""

static func length(key: StringName) -> float:
	_load()
	return _anims[key].length

## Si ese brazo participa del clip.
static func takes(key: StringName, side: String) -> bool:
	return has(key) and _local(key, "dato." + side, 0.0).origin.y > 0.5

static func _local(key: StringName, bone: String, time: float) -> Transform3D:
	var rest: Transform3D = _rest[bone]
	var track: Array = _tracks[key].get(bone, [-1, -1])
	var anim := _anims[key]
	var origin := rest.origin if track[0] < 0 else anim.position_track_interpolate(track[0], time)
	var rot := rest.basis.get_rotation_quaternion() if track[1] < 0 else anim.rotation_track_interpolate(track[1], time)
	return Transform3D(Basis(rot), origin)

## Todo en espacio de cámara. t va de 0 a 1.
## pos/rot: el mango; base_pos/base_rot: la base con la que se horneó; weight: cuánto sigue a la base actual;
## contact: instante del golpe (-1 si no hay); shoulder/elbow/wrist/hand: el brazo; fingers: {hueso: Quaternion}.
static func sample(key: StringName, side: String, t: float, with_fingers := true) -> Dictionary:
	_load()
	var time := clampf(t, 0.0, 1.0) * _anims[key].length
	var at := Transform3D.IDENTITY
	var chain: Array[Transform3D] = []
	for bone: String in CADENA:
		at *= _local(key, "%s.%s" % [bone, side], time)
		chain.append(at)
	var data := _local(key, "dato." + side, time).origin
	var base := _local(key, "base." + side, time)
	var fingers := {}
	if with_fingers:
		for finger: String in ["indice", "medio", "anular", "menique", "pulgar"]:
			for i in 3:
				var bone := "%s_%d.%s" % [finger, i + 1, side]
				fingers[bone] = _local(key, bone, time).basis.get_rotation_quaternion()
	return {"pos": at.origin, "rot": at.basis.get_rotation_quaternion(), "weight": data.x, "contact": data.z,
		"base_pos": base.origin, "base_rot": base.basis.get_rotation_quaternion(), "shoulder": chain[0].origin,
		"elbow": chain[2].origin, "wrist": chain[4].origin, "hand": chain[4].basis, "fingers": fingers}
