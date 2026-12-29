class_name Oficio
extends RefCounted
## G04. Un gesto de trabajo por oficio: claves de brazo y torso sobre el reposo, herramienta en la mano y un golpe que suena.

const WHO := {
	&"herrero": [&"bram", &"anselmo", &"baltasar", &"medina", &"olmo", &"herrero_agujas"],
	&"cocinero": [&"benita", &"panadera", &"consuelo", &"dorotea", &"ambrosio", &"perpetua"],
	&"granjero": [&"aldeano", &"hilario", &"flora", &"azucena", &"remedios"],
	&"lenador": [&"tadeo"],
	&"minero": [&"brigida", &"operaria"],
	&"comerciante": [&"casilda", &"gregorio", &"gualberto", &"prudencio", &"tobias", &"rogelia", &"modesta"],
	&"guardia": [&"guardia", &"guardia_puerta_este", &"guardia_puerta_oeste", &"ines", &"sargento_montiel"],
	&"pescador": [&"ciro", &"ona", &"nemesio", &"rufina"],
}
## len: segundos del ciclo. hit: instante del golpe (0..1). keys: hueso -> [[instante, adelante°, hacia adentro°]].
const MOVES := {
	&"herrero": {"len": 1.5, "hit": 0.62, "sound": &"fabricar_martillo", "tool": "martillo", "keys": {
		"upperarm.r": [[0.0, 35, 0], [0.45, 125, 5], [0.62, 40, 0], [0.7, 55, 0], [1.0, 35, 0]],
		"lowerarm.r": [[0.0, 45, 0], [0.45, 80, 0], [0.62, 20, 0], [1.0, 45, 0]],
		"upperarm.l": [[0.0, 45, -10], [1.0, 45, -10]], "lowerarm.l": [[0.0, 50, 0], [1.0, 50, 0]],
		"spine": [[0.0, -6, 0], [0.45, 2, 0], [0.62, -14, 0], [1.0, -6, 0]]}},
	&"cocinero": {"len": 2.2, "hit": 0.5, "sound": &"recoger", "tool": "cucharon", "keys": {
		"upperarm.r": [[0.0, 45, 0], [0.25, 55, 18], [0.5, 45, 28], [0.75, 35, 10], [1.0, 45, 0]],
		"lowerarm.r": [[0.0, 55, 0], [0.25, 45, 12], [0.5, 65, 20], [0.75, 70, 0], [1.0, 55, 0]],
		"upperarm.l": [[0.0, 30, -8], [1.0, 30, -8]], "lowerarm.l": [[0.0, 70, 0], [1.0, 70, 0]],
		"spine": [[0.0, -8, 0], [0.5, -11, 0], [1.0, -8, 0]]}},
	&"granjero": {"len": 1.8, "hit": 0.55, "sound": &"paso_tierra_2", "tool": "azada", "keys": {
		"upperarm.r": [[0.0, 40, 8], [0.4, 100, 8], [0.55, 30, 8], [0.75, 15, 8], [1.0, 40, 8]],
		"upperarm.l": [[0.0, 40, -8], [0.4, 90, -8], [0.55, 30, -8], [0.75, 15, -8], [1.0, 40, -8]],
		"lowerarm.r": [[0.0, 30, 0], [0.4, 60, 0], [0.55, 15, 0], [1.0, 30, 0]],
		"lowerarm.l": [[0.0, 40, 0], [0.4, 65, 0], [0.55, 25, 0], [1.0, 40, 0]],
		"spine": [[0.0, -14, 0], [0.4, -4, 0], [0.55, -26, 0], [0.75, -20, 0], [1.0, -14, 0]]}},
	&"lenador": {"len": 1.7, "hit": 0.6, "sound": &"talar", "tool": "hacha", "keys": {
		"upperarm.r": [[0.0, 40, 5], [0.45, 140, 0], [0.6, 45, 20], [1.0, 40, 5]],
		"upperarm.l": [[0.0, 40, -20], [0.45, 125, -20], [0.6, 45, -30], [1.0, 40, -20]],
		"lowerarm.r": [[0.0, 35, 0], [0.45, 70, 0], [0.6, 10, 0], [1.0, 35, 0]],
		"lowerarm.l": [[0.0, 45, 0], [0.45, 75, 0], [0.6, 25, 0], [1.0, 45, 0]],
		"spine": [[0.0, -6, 0], [0.45, 8, 0], [0.6, -20, 0], [1.0, -6, 0]]}},
	&"minero": {"len": 1.6, "hit": 0.58, "sound": &"picar", "tool": "pico", "keys": {
		"upperarm.r": [[0.0, 50, 5], [0.42, 150, 0], [0.58, 55, 5], [0.66, 70, 5], [1.0, 50, 5]],
		"upperarm.l": [[0.0, 45, -18], [0.42, 135, -18], [0.58, 50, -18], [1.0, 45, -18]],
		"lowerarm.r": [[0.0, 30, 0], [0.42, 60, 0], [0.58, 10, 0], [1.0, 30, 0]],
		"lowerarm.l": [[0.0, 40, 0], [0.42, 70, 0], [0.58, 20, 0], [1.0, 40, 0]],
		"spine": [[0.0, -10, 0], [0.42, 4, 0], [0.58, -22, 0], [1.0, -10, 0]]}},
	&"comerciante": {"len": 3.0, "hit": 0.45, "sound": &"oro_1", "tool": "monedas", "keys": {
		"upperarm.r": [[0.0, 30, 6], [0.3, 40, 12], [0.45, 30, 12], [0.7, 65, -15], [1.0, 30, 6]],
		"lowerarm.r": [[0.0, 75, 0], [0.3, 65, 14], [0.45, 80, 14], [0.7, 35, -10], [1.0, 75, 0]],
		"upperarm.l": [[0.0, 30, -8], [1.0, 30, -8]], "lowerarm.l": [[0.0, 80, -10], [1.0, 80, -10]],
		"head": [[0.0, -10, 0], [0.55, -10, 0], [0.7, 4, 0], [1.0, -10, 0]]}},
	&"guardia": {"len": 6.0, "hit": -1.0, "sound": &"", "tool": "lanza", "keys": {
		"upperarm.r": [[0.0, 20, 4], [1.0, 20, 4]], "lowerarm.r": [[0.0, 60, 0], [1.0, 60, 0]],
		"head": [[0.0, 0, 0], [0.2, 0, 38], [0.35, 0, 38], [0.6, 0, -38], [0.75, 0, -38], [1.0, 0, 0]],
		"chest": [[0.0, 0, 0], [0.3, 0, 8], [0.7, 0, -8], [1.0, 0, 0]]}},
	&"pescador": {"len": 4.0, "hit": 0.72, "sound": &"paso_agua_1", "tool": "cana", "keys": {
		"upperarm.r": [[0.0, 45, 0], [0.55, 40, 0], [0.65, 110, 0], [0.72, 35, 0], [1.0, 45, 0]],
		"lowerarm.r": [[0.0, 40, 0], [0.55, 45, 0], [0.65, 75, 0], [0.72, 20, 0], [1.0, 40, 0]],
		"upperarm.l": [[0.0, 35, -22], [1.0, 35, -22]], "lowerarm.l": [[0.0, 55, 0], [1.0, 55, 0]],
		"spine": [[0.0, -5, 0], [0.65, 5, 0], [0.72, -12, 0], [1.0, -5, 0]]}},
}

static func of(npc_id: StringName) -> StringName:
	for job: StringName in WHO:
		if npc_id in WHO[job]:
			return job
	return &""

## Ángulos (adelante, adentro) en el instante `t` de 0 a 1, con arranque y frenada suaves.
static func sample(keys: Array, t: float) -> Vector2:
	for i in range(1, keys.size()):
		if t <= float(keys[i][0]):
			var a: Array = keys[i - 1]
			var b: Array = keys[i]
			var k := smoothstep(0.0, 1.0, (t - float(a[0])) / maxf(0.001, float(b[0]) - float(a[0])))
			return Vector2(a[1], a[2]).lerp(Vector2(b[1], b[2]), k)
	return Vector2(keys[-1][1], keys[-1][2])

## El clip "oficio_<nombre>" armado sobre el reposo del modelo (se comparte entre los que usan la misma biblioteca).
static func clip(anim: AnimationPlayer, model: Node3D, job: StringName) -> StringName:
	var key := StringName("oficio_" + job)
	if anim.has_animation(key):
		return key
	var found := model.find_children("*", "Skeleton3D", true, false)
	if found.is_empty() or not anim.has_animation(&"idle"):
		return &"work"
	var skel := found[0] as Skeleton3D
	var move: Dictionary = MOVES[job]
	var idle := anim.get_animation(&"idle")
	var out := idle.duplicate() as Animation
	out.length = move.len
	out.loop_mode = Animation.LOOP_LINEAR
	# ejes del modelo vistos desde el esqueleto
	var basis := Basis.IDENTITY
	var n: Node3D = skel
	while n != null and n != model:
		basis = n.transform.basis.orthonormalized() * basis
		n = n.get_parent() as Node3D
	var side_axis := (basis.inverse() * Vector3.RIGHT).normalized()
	var up_axis := (basis.inverse() * Vector3.UP).normalized()
	var fwd_axis := (basis.inverse() * Vector3.FORWARD).normalized()
	for i in out.get_track_count():
		if out.track_get_type(i) != Animation.TYPE_ROTATION_3D:
			continue
		var bone := String(out.track_get_path(i).get_concatenated_subnames()).replace("_", ".")
		if not move.keys.has(bone):
			continue
		var index := skel.find_bone(bone)
		if index < 0:
			index = skel.find_bone(bone.replace(".", "_"))
		if index < 0:
			continue
		var parent := skel.get_bone_parent(index)
		var p := skel.get_bone_global_rest(parent).basis.get_rotation_quaternion() if parent >= 0 else Quaternion.IDENTITY
		var base := idle.rotation_track_interpolate(i, 0.0)
		for k in range(out.track_get_key_count(i) - 1, -1, -1):
			out.track_remove_key(i, k)
		var arm := "arm" in bone
		for frame in 33:
			var t := frame / 32.0
			var deg := sample(move.keys[bone], t)
			# brazos y tronco: cabeceo adelante y apertura; cabeza y pecho del guardia: giro
			var inward := deg_to_rad(deg.y) * (-1.0 if bone.ends_with(".r") else 1.0)
			var turn := Quaternion(fwd_axis, inward) if arm else Quaternion(up_axis, deg_to_rad(deg.y))
			var d := turn * Quaternion(side_axis, deg_to_rad(deg.x))
			out.rotation_track_insert_key(i, t * out.length, (p.inverse() * d * p * base).normalized())
	anim.get_animation_library(&"").add_animation(key, out)
	return key
