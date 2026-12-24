class_name LightOrb
extends Node3D
## Orbe de luz que flota junto al jugador.

var owner_player: Player
var _t := 0.0

func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var light := OmniLight3D.new()
	light.light_color = Color("ffd9a0")
	light.light_energy = 2.2
	light.omni_range = 11.0
	light.omni_attenuation = 1.3
	add_child(light)
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.045
	sphere.height = 0.09
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.6) * 4.0
	sphere.material = mat
	mesh.mesh = sphere
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)
	global_position = _anchor()

func _anchor() -> Vector3:
	return owner_player.head.global_transform * Vector3(-0.8, 0.45, -1.2)

func _process(delta: float) -> void:
	_t += delta
	global_position = global_position.lerp(_anchor() + Vector3.UP * sin(_t * 2.0) * 0.08, 1.0 - exp(-4.0 * delta))
