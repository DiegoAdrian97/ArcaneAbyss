class_name ClipMatch
extends RefCounted
## Motion Matching para quien solo tiene sus clips propios (enemigos, fauna, vecinos): al pasar de un andar a otro entra
## por el momento del clip nuevo cuya pose y movimiento más se parecen a los de ahora, y no siempre por el principio.
## Compara los giros de los huesos que comparten los dos clips: sirve igual para dos patas que para cuatro.

const SAMPLES := 12
const STEP := 0.06
## Alcanza con los huesos que más se mueven (las patas).
const KEEP := 8

static var _poses: Dictionary = {} ## id del clip -> [rutas de las pistas, giros por muestra]
static var _entry: Dictionary = {} ## ids [de, a] -> segundo de entrada para cada muestra de `de`


## Segundo de `to` por el que conviene entrar viniendo de `from` en `at`.
static func entry(from: Animation, at: float, to: Animation) -> float:
	if from == null or to == null or from == to or to.loop_mode == Animation.LOOP_NONE:
		return 0.0
	var key := [from.get_instance_id(), to.get_instance_id()]
	if not _entry.has(key):
		_entry[key] = _table(from, to)
	var table: PackedFloat32Array = _entry[key]
	return table[roundi(fposmod(at / maxf(from.length, 0.01), 1.0) * SAMPLES) % SAMPLES] if table.size() else 0.0


## De esos andares, el que menos hay que apurar o frenar para ir a `speed` (velocidad natural de cada uno).
static func gait(speed: float, natural: PackedFloat32Array) -> int:
	var best := 0
	var least := INF
	for i in natural.size():
		var cost := absf(log(maxf(speed, 0.05) / maxf(natural[i], 0.05)))
		if cost < least:
			least = cost
			best = i
	return best


static func _table(from: Animation, to: Animation) -> PackedFloat32Array:
	var a := _sample(from)
	var b := _sample(to)
	var shared: Array[Vector2i] = []
	for path: String in a[0]:
		if (b[0] as Dictionary).has(path):
			shared.append(Vector2i(a[0][path], b[0][path]))
	var out := PackedFloat32Array()
	if shared.is_empty():
		return out
	shared.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return b[2][x.y] > b[2][y.y])
	shared.resize(mini(shared.size(), KEEP))
	for i in SAMPLES:
		var best := 0
		var least := INF
		for j in SAMPLES:
			var cost := 0.0
			for s in shared:
				var p: PackedVector4Array = a[1][s.x]
				var q: PackedVector4Array = b[1][s.y]
				cost += 2.0 - absf(p[i * 2].dot(q[j * 2])) - absf(p[i * 2 + 1].dot(q[j * 2 + 1])) # dónde está y adónde va
			if cost < least:
				least = cost
				best = j
		out.append(to.length * best / SAMPLES)
	return out


## Cada pista de giro, muestreada ahora y un instante después.
static func _sample(clip: Animation) -> Array:
	var id := clip.get_instance_id()
	if _poses.has(id):
		return _poses[id]
	var paths := {}
	var turns: Array[PackedVector4Array] = []
	var moves := PackedFloat32Array() ## cuánto se mueve cada pista
	for t in clip.get_track_count():
		if clip.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var row := PackedVector4Array()
		for i in SAMPLES:
			var at := clip.length * i / SAMPLES
			for when: float in [at, fmod(at + STEP, clip.length)]:
				var q := clip.rotation_track_interpolate(t, when)
				row.append(Vector4(q.x, q.y, q.z, q.w))
		paths[String(clip.track_get_path(t))] = turns.size()
		turns.append(row)
		var sum := 0.0
		for i in range(0, row.size(), 2):
			sum += 1.0 - absf(row[i].dot(row[(i + 2) % row.size()]))
		moves.append(sum)
	_poses[id] = [paths, turns, moves]
	return _poses[id]


## Pone `clip` en ese reproductor entrando por el momento que mejor empalma.
static func play(anim: AnimationPlayer, clip: StringName, blend: float, speed := 1.0) -> void:
	var from := anim.current_animation
	var at := 0.0
	if from != "" and anim.is_playing() and from != clip:
		at = entry(anim.get_animation(from), anim.current_animation_position, anim.get_animation(clip))
	anim.play(clip, blend, speed)
	if at > 0.0:
		anim.seek(at)
