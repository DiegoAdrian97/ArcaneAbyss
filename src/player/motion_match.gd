class_name MotionMatch
extends RefCounted
## Motion Matching: diez veces por segundo busca, entre todos los cuadros grabados, el que mejor sigue la pose de ahora y va
## hacia donde se va a mover el cuerpo (velocidad, recorrido y giro de los próximos 0,6 s). Arrancar, frenar, girar y
## correr salen de capturas distintas sin que nadie las elija a mano.

const BANK := "res://assets/anim/pasos.res"
const FPS := 30.0
const EVERY := 0.1
## Los pesos de pasos.py: van juntos.
const PHASE := 0.55
const HIP := 0.9
const PATH := 2.6
const TURN := 1.1
## Lo más rápido que hay grabado hacia adelante y hacia atrás.
const FASTEST := 4.2
const FASTEST_BACK := 2.8
## Saltar a otro cuadro tiene que valer la pena.
const WORTH := 0.12
## Dónde está cada pie parado, ya pesado: ancho, alto y adelanto.
const STAND := Vector3(0.24, 0.22, 0.0)

static var bank: PoseBank

var index := 0.0
var rate := 1.0
## Cuánto se alarga el paso para que el pie pise donde va el cuerpo.
var reach := 1.0
var jumps := 0
var _speed := 0.0 ## adelante, negativo hacia atrás
var _accel := 0.0
var _turn := 0.0
var _phase := 0.0
var _left := 0.0
var _goal: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]


static func ready() -> bool:
	if bank == null and ResourceLoader.exists(BANK):
		bank = load(BANK)
	return bank != null


## Metros por ciclo (dos pasos) a esa velocidad: la cadencia de las capturas con el paso un cuarto más largo.
static func cycle(speed: float) -> float:
	return 1.41 * sqrt(clampf(absf(speed), 0.6, 6.0))


## `phase`: 0 pisa el izquierdo, 0,5 el derecho. `turn` en radianes por segundo.
func aim(speed: float, turn: float, phase: float, delta: float) -> void:
	_accel = lerpf(_accel, clampf((speed - _speed) / maxf(delta, 0.001), -14.0, 14.0), 1.0 - exp(-12.0 * delta))
	_speed = speed
	_turn = lerpf(_turn, clampf(turn, -1.8, 1.8), 1.0 - exp(-10.0 * delta))
	_phase = phase


func start() -> void:
	_accel = 0.0
	_left = 0.0
	index = -1.0


## Avanza y devuelve si cambió de toma (hay que fundir la pose).
func step(delta: float) -> bool:
	var i := int(index)
	_left -= delta
	var over := index < 0.0 or i + 2 >= bank.ends[i]
	if not over:
		var m := bank.motion[i]
		_pace(m)
		index = minf(index + delta * FPS * rate, bank.ends[i] - 1.01)
	if _left > 0.0 and not over:
		return false
	_left = EVERY
	i = maxi(0, int(index))
	var best := search(-1 if index < 0.0 else i)
	if not over and (best == i or absi(best - i) < 7 and bank.ends[best] == bank.ends[i]):
		return false
	index = best
	jumps += 1
	return true


## Ritmo y largo del paso para que las piernas lleven justo la velocidad del cuerpo, al compás de las pisadas.
func _pace(m: Vector4) -> void:
	var clip := -m.y
	if absf(_speed) < 0.4 or absf(clip) < 0.45:
		rate = clampf(_turn / m.z, 0.8, 1.8) if absf(_turn) > 0.4 and absf(m.z) > 0.3 and signf(_turn) == signf(m.z) else 1.0
		reach = move_toward(reach, 1.0, 0.05)
		return
	var own := absf(clip) / (cycle(clip) / 1.25)
	var ratio := absf(_speed / clip)
	var long := clampf(ratio / (absf(_speed) / cycle(_speed) / own), 0.8, 1.3)
	reach = lerpf(reach, long, 0.2)
	rate = clampf(ratio / reach, 0.6, 1.8)
	if m.w >= 0.0:
		rate *= 1.0 + clampf(wrapf(_phase - m.w, -0.5, 0.5) * signf(_speed) * 1.2, -0.25, 0.25)


## Lo que se quiere, con los mismos pesos que los rasgos grabados.
func _want() -> void:
	var at := Vector2.ZERO
	var yaw := 0.0
	var path: Array[Vector2] = []
	var turns := PackedFloat32Array()
	var now := clampf(_speed, -FASTEST_BACK, FASTEST)
	for k in 3:
		for n in 2:
			var t := 0.2 * k + 0.1 * n + 0.05
			var v := _speed + _accel * 0.12 * (1.0 - exp(-t / 0.12))
			if v * _speed < 0.0 and absf(_speed) > 0.2:
				v = 0.0
			yaw = _turn * 0.35 * (1.0 - exp(-t / 0.35))
			at += Vector2(0.0, -clampf(v, -FASTEST_BACK, FASTEST) * 0.1).rotated(-yaw)
		path.append(at * PATH)
		turns.append(yaw * TURN)
	var walks := absf(_speed) > 0.45
	_goal[0] = Vector4(cos(_phase * TAU) * PHASE if walks else 0.0, sin(_phase * TAU) * PHASE if walks else 0.0, 0.0, -now * HIP)
	_goal[1] = Vector4(path[0].x, path[0].y, path[1].x, path[1].y)
	_goal[2] = Vector4(path[2].x, path[2].y, turns[1], turns[2])


## El mejor cuadro para seguir desde `from` (-1: desde cualquier pose). Descarta grupos enteros por su distancia al centro.
func search(from: int) -> int:
	_want()
	var f := bank.features
	var base := maxi(from, 0) * 6
	var pose := 1.0
	var q0 := Vector4(f[base].x, f[base].y, f[base].z, _goal[0].x)
	var q1 := Vector4(f[base + 1].x, f[base + 1].y, f[base + 1].z, _goal[0].y)
	var q2 := Vector4(f[base + 2].x, f[base + 2].y, f[base + 2].z, _goal[0].z)
	var q3 := Vector4(f[base + 3].x, f[base + 3].y, f[base + 3].z, _goal[0].w)
	if from < 0: # arrancar parado: los dos pies juntos y quietos; en movimiento da igual de qué pose viene
		pose = 1.0 if absf(_speed) < 1.2 else 0.0
		q0 = Vector4(-STAND.x, STAND.y, STAND.z, _goal[0].x)
		q1 = Vector4(STAND.x, STAND.y, STAND.z, _goal[0].y)
		q2 = Vector4(0.0, 0.0, 0.0, _goal[0].z)
		q3 = Vector4(0.0, 0.0, 0.0, _goal[0].w)
	var q4 := _goal[1]
	var q5 := _goal[2]
	var best := from
	var least := INF
	if from >= 0 and from + 2 < bank.ends[from]:
		least = maxf(0.0, (q0 - f[base]).length_squared() + (q1 - f[base + 1]).length_squared() + (q2 - f[base + 2]).length_squared()
			+ (q3 - f[base + 3]).length_squared() + (q4 - f[base + 4]).length_squared() + (q5 - f[base + 5]).length_squared() - WORTH)
	var order := PackedVector2Array()
	var c := bank.centers
	for g in bank.radius.size():
		var o := g * 6
		var d := (q4 - c[o + 4]).length_squared() + (q5 - c[o + 5]).length_squared()
		if pose > 0.0:
			d += (q0 - c[o]).length_squared() + (q1 - c[o + 1]).length_squared() + (q2 - c[o + 2]).length_squared() + (q3 - c[o + 3]).length_squared()
		var low := maxf(0.0, sqrt(d) - bank.radius[g])
		if low * low < least:
			order.append(Vector2(d, g))
	order.sort()
	for e in order:
		var g := int(e.y)
		var low := maxf(0.0, sqrt(e.x) - bank.radius[g])
		if low * low >= least:
			continue
		for k in range(bank.spans[g * 2], bank.spans[g * 2 + 1]):
			var i := bank.candidates[k]
			var o := i * 6
			var d := (q4 - f[o + 4]).length_squared()
			if d >= least:
				continue
			d += (q5 - f[o + 5]).length_squared()
			if pose > 0.0:
				d += (q0 - f[o]).length_squared() + (q1 - f[o + 1]).length_squared() + (q2 - f[o + 2]).length_squared() + (q3 - f[o + 3]).length_squared()
			else:
				d += (q3.w - f[o + 3].w) ** 2.0
			if d < least:
				least = d
				best = i
	return best


## Pose de un hueso, entre dos cuadros.
func rotation(bone: int) -> Quaternion:
	var i := int(index)
	var j := mini(i + 1, bank.ends[i] - 1)
	var n := bank.bones.size()
	var a := bank.pose[i * n + bone]
	var b := bank.pose[j * n + bone]
	if a.dot(b) < 0.0:
		b = -b
	var v := a.lerp(b, index - i).normalized()
	return Quaternion(v.x, v.y, v.z, v.w)


## ¿El pie está apoyado? 0 el izquierdo, 1 el derecho.
func planted(side: int) -> bool:
	return bank.contact[int(index)] & (1 << side) != 0


func hips() -> Vector3:
	var i := int(index)
	return bank.hips[i].lerp(bank.hips[mini(i + 1, bank.ends[i] - 1)], index - i)
