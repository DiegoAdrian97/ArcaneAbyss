extends Node3D
## Pasarela que aparece: de lejos es un reflejo; a menos de 9 m se vuelve sólida y se puede pisar.

const NEAR := 9.0
const HALF := 1.8

@export var desde := Vector3.ZERO ## local al grupo (igual a la región)
@export var hasta := Vector3.ZERO

var solid := false
var _mesh: MeshInstance3D
var _shape: CollisionShape3D
var _tick := 0.0

static var _mats: Array[StandardMaterial3D] = []


func _ready() -> void:
	if _mats.is_empty():
		for alpha: float in [0.12, 0.85]:
			var m := StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.55, 0.35, 0.95, alpha)
			m.emission_enabled = true
			m.emission = Color(0.55, 0.3, 1.0)
			m.emission_energy_multiplier = 0.4 + alpha
			MaterialLibrary.relieve(m, "piedra_tallada", true)
			_mats.append(m)
	var along := hasta - desde
	var size := Vector3(HALF * 2.0, 0.25, along.length())
	var frame := Node3D.new()
	# El canto de arriba queda a ras de las dos plataformas.
	var basis := Basis.looking_at(along.normalized(), Vector3.UP)
	frame.transform = Transform3D(basis, (desde + hasta) * 0.5 - basis.y * 0.125)
	_mesh = MeshInstance3D.new()
	_mesh.mesh = slabs(size.z)
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	frame.add_child(_mesh)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	_shape = CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	_shape.shape = shape
	body.add_child(_shape)
	frame.add_child(body)
	add_child(frame)
	set_solid(false)


## Losas rotas y flotantes (2 m cada una, tools/arte/abismo.py) juntadas a lo largo del tramo, centradas.
static func slabs(length: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	var n := maxi(1, roundi(length / 2.0))
	var step := length / n
	for i in n:
		var basis := Basis(Vector3.UP, PI * (i % 2)).scaled(Vector3(1.0, 1.0, step / 2.0))
		st.append_from(Props.mesh("losa_puente_%s" % "abc"[i % 3]), 0, Transform3D(basis, Vector3(0, 0, (i + 0.5) * step - length * 0.5)))
	return st.commit()


func set_solid(on: bool) -> void:
	solid = on
	_mesh.material_override = _mats[1 if on else 0]
	_shape.set_deferred(&"disabled", not on)


## Distancia (en el plano de la región) a la que está `at` del tramo.
func gap(at: Vector3) -> float:
	var a := Vector2(desde.x, desde.z)
	var b := Vector2(hasta.x, hasta.z)
	var q := Vector2(at.x, at.z)
	return Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q)


func _physics_process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.15
	var p := GameSession.player as Node3D
	if not is_instance_valid(p):
		return
	var at := to_local(p.global_position)
	var on := gap(at) < NEAR and at.y > minf(desde.y, hasta.y) - 6.0
	if on != solid:
		set_solid(on)
		if on:
			AudioService.play(&"runa_nueva", to_global((desde + hasta) * 0.5))
