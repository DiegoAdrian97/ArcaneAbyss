extends Node3D
## El haz se ve desde la costa y conserva la elección al recargar el sector.
var _luz: OmniLight3D
var _linterna: MeshInstance3D
var _fase := 0.0

func _ready() -> void:
	_luz = OmniLight3D.new()
	_luz.omni_range = 27.0
	_luz.shadow_enabled = false
	add_child(_luz)
	_linterna = MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 1.48
	esfera.height = 2.96
	_linterna.mesh = esfera
	var vidrio := StandardMaterial3D.new()
	vidrio.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vidrio.emission_enabled = true
	vidrio.emission_energy_multiplier = 3.0
	_linterna.material_override = vidrio
	add_child(_linterna)
	EventBus.world_flag_changed.connect(_cambiar)
	_cambiar(&"fb_cria",null)

func _cambiar(clave: StringName, _valor: Variant) -> void:
	if clave not in [&"fb_cria",&"fb_barco"]:
		return
	var cria := bool(GameSession.flag(&"fb_cria",false))
	var barco := bool(GameSession.flag(&"fb_barco",false))
	_fase = 0.0
	_luz.light_color = Color("88f8ff") if cria else Color("ffc36b")
	_luz.light_energy = 5.0
	var vidrio := _linterna.material_override as StandardMaterial3D
	vidrio.emission = _luz.light_color
	vidrio.albedo_color = _luz.light_color
	visible = cria or barco
	set_process(cria)

func _process(delta: float) -> void:
	_fase = fmod(_fase+delta,6.0)
	visible = _fase<3.0 and fmod(_fase,1.0)<0.58
