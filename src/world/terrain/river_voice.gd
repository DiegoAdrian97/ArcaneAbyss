class_name RiverVoice
extends Node3D
## El rumor del agua: una sola voz que se coloca en el punto del cauce más cercano a la cámara.

@export var points := PackedVector3Array() ## (x, nivel, z) de todos los cauces, locales a la región

@export var flow := PackedVector2Array()

func current_at(pos: Vector3) -> Vector3:
	if flow.is_empty():
		# Regiones guardadas antes de añadir los vectores de corriente.
		for i in points.size():
			var a := points[maxi(0, i - 1)]
			var b := points[mini(points.size() - 1, i + 1)]
			if a.distance_to(points[i]) > 24.0:
				a = points[i]
			if b.distance_to(points[i]) > 24.0:
				b = points[i]
			var dir := Vector2(b.x - a.x, b.z - a.z).normalized()
			flow.append(dir if a.y >= b.y else -dir)
	var here := to_local(pos)
	var best := 900.0
	var current := Vector3.ZERO
	for i in mini(points.size(), flow.size()):
		var distance := points[i].distance_squared_to(here)
		if distance < best:
			best = distance
			current = Vector3(flow[i].x, 0, flow[i].y)
	return current

var _voice: AudioStreamPlayer3D
var _wait := 0.0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		set_process(false)
		return
	_voice = AudioService.loop(&"rio", self) as AudioStreamPlayer3D
	if _voice == null:
		set_process(false)
		return
	_voice.unit_size = 4.0
	_voice.max_distance = 34.0


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.4
	var cam := get_viewport().get_camera_3d()
	if cam == null or points.is_empty():
		return
	var here := to_local(cam.global_position)
	var best := points[0]
	for p in points:
		if p.distance_squared_to(here) < best.distance_squared_to(here):
			best = p
	_voice.position = best
