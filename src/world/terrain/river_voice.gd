class_name RiverVoice
extends Node3D
## El rumor del agua: una sola voz que se coloca en el punto del cauce más cercano a la cámara.

@export var points := PackedVector3Array() ## (x, nivel, z) de todos los cauces, locales a la región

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
