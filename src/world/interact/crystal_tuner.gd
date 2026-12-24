class_name CrystalTuner
extends Interactable
## Cristal a afinar: cada toque cambia de tono. Señal doble: nota audible y color + número de marcas.

signal tuned()

const COLORS: Array[Color] = [Color(1.0, 0.3, 0.3), Color(1.0, 0.8, 0.2), Color(0.3, 1.0, 0.4), Color(0.3, 0.7, 1.0), Color(0.8, 0.4, 1.0)]
## Escala pentatónica (Hz).
const NOTES: Array[float] = [261.6, 293.7, 329.6, 392.0, 440.0]

@export_range(0, 4) var target_tone: int = 3
var tone := 0
var _mesh: MeshInstance3D
var _light: OmniLight3D
var _marks: Label3D
var _voice: AudioStreamPlayer3D

func _setup() -> void:
	use_size = Vector3(1.0, 2.0, 1.0)
	add_child(Props.solid(Vector3(0.5, 1.6, 0.5)))
	_mesh = Props.box(Vector3(0.4, 1.6, 0.4), COLORS[0], Vector3(0, 0.8, 0), 1.0)
	add_child(_mesh)
	_light = Props.light(COLORS[0], 1.0, 5.0, Vector3(0, 1.8, 0))
	add_child(_light)
	_marks = Props.label("", Color.WHITE, Vector3(0, 2.0, 0))
	add_child(_marks)
	_voice = AudioStreamPlayer3D.new()
	_voice.bus = &"Mundo"
	add_child(_voice)
	enabled = not is_done()
	if is_done():
		tone = target_tone
	_show()

static func note(hz: float) -> AudioStreamWAV:
	const RATE := 22050
	var data := PackedByteArray()
	data.resize(RATE * 2)
	for i in RATE:
		var fade := minf(i / 200.0, 1.0) * (1.0 - float(i) / RATE)
		data.encode_s16(i * 2, int(sin(TAU * hz * i / RATE) * fade * 14000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s

func _show() -> void:
	(_mesh.mesh as BoxMesh).material = Props.material(COLORS[tone], 2.5 if is_done() else 1.0)
	_light.light_color = COLORS[tone]
	_light.light_energy = 2.5 if is_done() else 1.0
	_marks.text = "|".repeat(tone + 1) + (" ✓" if is_done() else "")
	prompt = "Afinar el cristal"

func _play() -> void:
	if _voice.is_inside_tree():
		_voice.stream = note(NOTES[tone])
		_voice.play()

func _use(_player: Node) -> bool:
	if is_done():
		return false
	tone = (tone + 1) % NOTES.size()
	if tone == target_tone:
		mark_done()
		enabled = false
		vfx(COLORS[tone], 40, 1.6)
		tuned.emit()
	_show()
	_play()
	return true
