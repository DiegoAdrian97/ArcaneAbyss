class_name FlightIn
extends RefCounted
## La llegada del grifo: baja planeando en una curva, frena batiendo las alas y apoya las patas en el lugar justo.

const SPEED := 15.0

var from := Vector3.ZERO
var to := Vector3.ZERO ## dónde se posa; se puede mover mientras vuela alto
var t := 0.0
var yaw := 0.0 ## hacia dónde queda mirando
var _side := Vector3.ZERO
var _time := 1.0
var _at := Vector3.ZERO
var _facing := 0.0
var _bank := 0.0

func _init(start: Vector3, land: Vector3, final_yaw: float) -> void:
	from = start
	to = land
	yaw = final_yaw
	_at = from
	var way := (to - from).slide(Vector3.UP)
	_side = way.normalized().cross(Vector3.UP) * way.length() * 0.35
	_time = clampf(from.distance_to(to) * 1.25 / SPEED, 1.6, 6.0)
	_facing = atan2(-way.x, -way.z)

func done() -> bool:
	return t >= 1.0

func height() -> float:
	return _at.y - to.y

func step(delta: float) -> Transform3D:
	t = minf(1.0, t + delta / _time * (1.0 if t < 0.72 else lerpf(1.0, 0.55, (t - 0.72) / 0.28)))
	# Entra bajo y de costado, pasa casi rasante y sube un poco antes de posarse.
	var c1 := from.lerp(to, 0.4) + _side + Vector3.DOWN * from.distance_to(to) * 0.05
	var back := -Vector3(sin(yaw), 0, cos(yaw)) * -5.0
	var c2 := to + back + Vector3.UP * 3.4
	var next := from.bezier_interpolate(c1, c2, to, t)
	var v := (next - _at) / maxf(delta, 0.0001)
	_at = next
	var flat := v.slide(Vector3.UP)
	var goal := atan2(-flat.x, -flat.z) if flat.length() > 0.6 and t < 0.86 else yaw
	var turn := angle_difference(_facing, goal)
	_facing = rotate_toward(_facing, goal, 2.8 * delta)
	_bank = lerpf(_bank, clampf(turn * 1.2, -0.6, 0.6) if t < 0.8 else 0.0, 1.0 - exp(-4.0 * delta))
	var flare := smoothstep(0.7, 0.9, t) * (1.0 - smoothstep(0.95, 1.0, t))
	var pitch := clampf(atan2(v.y, maxf(flat.length(), 3.0)) * 0.7, -0.6, 0.3) * (1.0 - smoothstep(0.75, 0.95, t)) + flare * 0.45
	return Transform3D(Basis(Vector3.UP, _facing) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, _bank), _at)

func clip() -> StringName:
	return &"fly" if t < 0.12 or t > 0.62 else &"glide"

func clip_speed() -> float:
	return 1.5 if t > 0.62 else 1.0

## De dónde viene para que se lo vea llegar: adelante, a un costado y alto.
static func start_for(eye: Vector3, look_yaw: float, away := 52.0) -> Vector3:
	var b := Basis(Vector3.UP, look_yaw + 0.55)
	return eye - b.z * away + Vector3.UP * 30.0
