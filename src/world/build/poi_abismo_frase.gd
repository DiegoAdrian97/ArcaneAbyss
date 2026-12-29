extends Node3D
## El hechizo que sigue lanzándose: tres aros de letras girando sobre su plataforma, esquirlas y un pulso
## cada nueve segundos. Se ve desde todo el Umbral.

const BEAT := 9.0
const SHARDS := 36

var _rings: Array[Node3D] = []
var _shards: MultiMesh
var _light: OmniLight3D
var _clock := 0.0
var _spoke := 0

static var _mat: StandardMaterial3D


func _ready() -> void:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.albedo_color = Color(0.3, 0.05, 0.25)
		_mat.emission_enabled = true
		_mat.emission = Color(1.0, 0.3, 0.85)
		_mat.emission_energy_multiplier = 2.2
	for i in 3:
		var torus := TorusMesh.new()
		var r := 9.0 + i * 4.0
		torus.inner_radius = r - 0.18
		torus.outer_radius = r + 0.18
		torus.rings = 64
		torus.ring_segments = 6
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = _mat
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pivot := Node3D.new()
		pivot.position.y = 24.0
		pivot.rotation = Vector3(0.35 + i * 0.5, i * 1.3, 0.2 * i)
		pivot.add_child(ring)
		add_child(pivot)
		_rings.append(pivot)
	var sliver := PrismMesh.new()
	sliver.size = Vector3(0.5, 1.7, 0.18)
	sliver.material = _mat
	_shards = MultiMesh.new()
	_shards.transform_format = MultiMesh.TRANSFORM_3D
	_shards.mesh = sliver
	_shards.instance_count = SHARDS
	var letters := MultiMeshInstance3D.new()
	letters.multimesh = _shards
	letters.custom_aabb = AABB(Vector3(-24, 0, -24), Vector3(48, 50, 48))
	letters.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(letters)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.4, 0.9)
	_light.omni_range = 34.0
	_light.position.y = 14.0
	add_child(_light)
	_move()


## Sílaba que toca decir: cambia cada BEAT segundos.
func syllable() -> int:
	return floori(_clock / BEAT)


func _move() -> void:
	var beat := fmod(_clock, BEAT) / BEAT
	_light.light_energy = 1.6 + 3.5 * exp(-beat * 9.0)
	for i in SHARDS:
		var a := TAU * i / SHARDS + _clock * (0.12 + 0.05 * (i % 3))
		var r := 6.0 + (i % 5) * 1.6 + 2.0 * exp(-beat * 6.0)
		var at := Vector3(cos(a) * r, 8.0 + (i * 7) % 30 + sin(_clock * 0.7 + i), sin(a) * r)
		_shards.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, _clock * 0.5 + i), at))


func _process(delta: float) -> void:
	_clock += delta
	for i in _rings.size():
		_rings[i].rotate(Vector3(0, 1, 0), delta * (0.16 - i * 0.04) * (1.0 if i % 2 else -1.0))
		(_rings[i].get_child(0) as Node3D).rotate_y(delta * 0.3)
	var p := GameSession.player as Node3D
	if not is_instance_valid(p) or p.global_position.distance_squared_to(global_position) > 260.0 * 260.0:
		return
	_move()
	if syllable() != _spoke:
		_spoke = syllable()
		AudioService.play(&"portal_abrir", global_position + Vector3.UP * 3.0)
