class_name VfxNode
extends Node3D
## Root of every effect: age, one-shot lifetime, fade out, animated lights and custom tracks.

## 0 = persistent (until release()).
var life := 0.0
var mine := false ## del jugador: sus partículas no se recortan primero
var age := 0.0
var flight_id := 0
var wake_id := -1
var last_position := Vector3.INF
var emitters: Array[GPUParticles3D] = []

func park_flight() -> void:
	flight_id += 1
	if emitters.is_empty():
		emitters.assign(find_children("*","GPUParticles3D",true,false))
	for emitter in emitters:
		if is_instance_valid(emitter) and is_ancestor_of(emitter):
			emitter.emitting = false

func resume_flight() -> void:
	age = 0.0
	last_position = Vector3.INF
	for emitter in emitters:
		if is_instance_valid(emitter) and is_ancestor_of(emitter):
			emitter.restart()
			emitter.emitting = true
var fade_time := 0.25
## Called as f(age, delta) each step.
var tracks: Array[Callable] = []
var _fading := -1.0
## [light, base energy, attack, decay (0 = sustained), flicker]
var _lights: Array[Array] = []

func _init(seconds: float = 0.0) -> void:
	life = seconds

## Al liberarse, sus emisores de un disparo y sus luces vuelven a la reserva.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		VfxParticles.reclaim(self)
		VfxLib.reclaim_lights(self)

func glow(color: Color, energy: float, reach: float, pos := Vector3.ZERO, decay := 0.0, flicker := 0.0) -> OmniLight3D:
	var l := VfxLib.light(self, color, energy, reach, pos)
	if l:
		_lights.append([l, energy, 0.03, decay, flicker])
	return l

## Fades and frees; emitters stop and their live particles finish.
func release() -> void:
	if _fading >= 0.0:
		return
	_fading = 0.0
	for p: Node in find_children("*", "GPUParticles3D", true, false):
		(p as GPUParticles3D).emitting = false

func _process(delta: float) -> void:
	if not VfxLib.manual:
		advance(delta)

func advance(delta: float) -> void:
	age += delta
	for t in tracks:
		t.call(age, delta)
	var k := 1.0
	if life > 0.0 and age > life - fade_time:
		k = clampf((life - age) / fade_time, 0.0, 1.0)
	if _fading >= 0.0:
		_fading += delta
		k = clampf(1.0 - _fading / fade_time, 0.0, 1.0)
	if k < 1.0 or _fading >= 0.0:
		set_fade(self, k)
	for e in _lights:
		var l: OmniLight3D = e[0]
		var v: float = e[1] * clampf(age / e[2], 0.0, 1.0) * k
		if e[3] > 0.0:
			v *= maxf(0.0, 1.0 - age / e[3])
		if e[4] > 0.0:
			v *= 1.0 + e[4] * sin(age * 37.0) * sin(age * 13.7)
		l.light_energy = v
	if (life > 0.0 and age >= life) or _fading >= fade_time:
		queue_free()

static func set_fade(n: Node, k: float) -> void:
	for c in n.get_children():
		# Children VfxNodes run their own lifetime.
		if c is MeshInstance3D and not c.has_meta(&"own_fade"):
			(c as MeshInstance3D).set_instance_shader_parameter(&"fade", k)
		set_fade(c, k)
