extends Node
## El cuerpo se oye: jadeo sin aliento o tras un poder fuerte, y el corazón con poca vida. El jadeo se genera una vez.

const RATE := 11025
static var _gasp: AudioStreamWAV

var _player: Player
var _voice := AudioStreamPlayer.new()
var _next_breath := 0.0
var _next_beat := 0.0

func _ready() -> void:
	_player = get_parent() as Player
	_voice.bus = &"SFX"
	_voice.stream = gasp()
	add_child(_voice)

func _process(delta: float) -> void:
	if _player.dead:
		return
	var effort := maxf(_player.tiredness(), _player.viewmodel.spent())
	_next_breath -= delta
	if effort > 0.3 and _next_breath <= 0.0:
		_next_breath = lerpf(1.5, 0.75, effort)
		_voice.volume_db = lerpf(-16.0, -6.0, effort)
		_voice.pitch_scale = randf_range(0.92, 1.08)
		_voice.play()
	var ratio := _player.health_ratio()
	_next_beat -= delta
	if ratio < 0.3 and _next_beat <= 0.0:
		_next_beat = lerpf(0.8, 1.4, ratio / 0.3)
		AudioService.play(&"corazon_bajo", null, 0.0, -5.0)

## Ruido filtrado con la forma de una inspiración corta y una exhalación larga.
static func gasp() -> AudioStreamWAV:
	if _gasp:
		return _gasp
	var n := int(RATE * 0.7)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var low := 0.0
	for i in n:
		var t := float(i) / n
		var envelope := sin(PI * t / 0.3) * 0.6 if t < 0.3 else (sin(PI * (t - 0.36) / 0.64) if t > 0.36 else 0.0)
		low = lerpf(low, rng.randf_range(-1.0, 1.0), 0.45 if t < 0.3 else 0.22)
		data.encode_s16(i * 2, int(clampf(low * envelope, -1.0, 1.0) * 14000.0))
	_gasp = AudioStreamWAV.new()
	_gasp.format = AudioStreamWAV.FORMAT_16_BITS
	_gasp.mix_rate = RATE
	_gasp.data = data
	return _gasp
