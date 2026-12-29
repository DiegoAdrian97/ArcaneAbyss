extends Node3D
## Reglas del Umbral: el que cae al vacío vuelve al último piso firme (los enemigos no vuelven), y las
## mantas del vacío dan vueltas por debajo y alrededor.

const CATCH := 22.0 ## altura local: por debajo de esto ya no hay nada que pisar
const SOLID := 30.0
const COST := 0.1
const MANTAS := 14

var safe := Vector3.INF
var _land: Region
var _flock: MultiMeshInstance3D
var _enemy_tick := 0.0
var _clock := 0.0
var _draw_tick := 0.0

static var _manta: ArrayMesh


func _ready() -> void:
	_land = get_parent() as Region
	_flock = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh()
	mm.instance_count = MANTAS
	_flock.multimesh = mm
	_flock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flock.custom_aabb = AABB(Vector3(-200, 0, -200), Vector3(400, 120, 400))
	add_child(_flock)
	_swim()


## ¿Se puede dejar al jugador acá? Piso de verdad, con margen hasta el borde.
func firm(at: Vector3) -> bool:
	for off: Vector2 in [Vector2.ZERO, Vector2(1.2, 0), Vector2(-1.2, 0), Vector2(0, 1.2), Vector2(0, -1.2)]:
		var h := _land.height_at(at.x + off.x, at.z + off.y)
		if h - _land.position.y < SOLID or absf(h - at.y) > 1.0:
			return false
	return true


func fell(at: Vector3) -> bool:
	return at.y - _land.position.y < CATCH


func _physics_process(delta: float) -> void:
	var p := GameSession.player as Player
	if not is_instance_valid(p) or not _land.contains(p.global_position.x, p.global_position.z):
		return
	_clock += delta
	_draw_tick -= delta
	if _draw_tick <= 0.0:
		_draw_tick = 0.05
		_swim()
		# El oclusor del relieve taparía lo que se ve por debajo de las plataformas.
		for o: Node in _land.get_node(^"Terrain").get_children():
			if o is OccluderInstance3D:
				(o as OccluderInstance3D).visible = false
	var at := p.global_position
	if p.is_on_floor():
		if firm(at):
			safe = at
	elif fell(at) and not p.modo_vuelo and not (p.riding.active() and p.riding.flying):
		catch_player(p)
	_enemy_tick -= delta
	if _enemy_tick <= 0.0:
		_enemy_tick = 0.5
		for n: Node in get_tree().get_nodes_in_group(&"enemies"):
			var e := n as Enemy
			if e and not e.is_dead() and fell(e.global_position) and _land.contains(e.global_position.x, e.global_position.z):
				e.combatant.receive(HitInfo.make(GameSession.player_combatant(), 999999.0, &"fisico", [&"caida", &"dot"]))


func catch_player(p: Player) -> void:
	var to := safe if safe != Vector3.INF else _land.entry(&"inicio").origin
	p.place(Transform3D(p.global_basis, to + Vector3.UP * 0.2))
	p.velocity = Vector3.ZERO
	var c := p.combatant
	c.health = maxf(1.0, c.health - c.max_health() * COST)
	c.health_changed.emit(c.health, c.max_health())
	EventBus.toast.emit("La frase te devuelve. Falta una palabra para que te suelte.", &"mal")


func _swim() -> void:
	for i in MANTAS:
		var turn := 1.0 if i % 2 else -1.0
		var radius := 45.0 + (i * 23) % 110
		var a := i * 2.399 + turn * _clock * (2.6 / radius)
		var high := 14.0 + (i * 11) % 20 if radius < 130.0 else 30.0 + (i * 17) % 60
		var at := Vector3(cos(a) * radius, high + sin(_clock * 0.4 + i) * 3.0, sin(a) * radius - 40.0)
		var ahead := Vector3(-sin(a), 0, cos(a)) * turn
		var basis := Basis.looking_at(ahead, Vector3.UP) * Basis(Vector3.BACK, sin(_clock * 1.1 + i) * 0.25)
		_flock.multimesh.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * (1.0 + (i % 4) * 0.5)), at))


## Raya de diez triángulos: alas anchas y cola larga. Una sola para todas.
static func _mesh() -> ArrayMesh:
	if _manta:
		return _manta
	var nose := Vector3(0, 0, -2.2)
	var back := Vector3(0, 0, 1.2)
	var hump := Vector3(0, 0.45, -0.3)
	var v := PackedVector3Array()
	for s: float in [-1.0, 1.0]:
		var tip := Vector3(s * 3.6, 0.1, 0.5)
		var mid := Vector3(s * 1.5, 0.05, -0.9)
		v.append_array(PackedVector3Array([nose, mid, hump, mid, tip, hump, tip, back, hump]))
	v.append_array(PackedVector3Array([back, Vector3(0.14, 0, 1.2), Vector3(0, 0, 5.0), back, Vector3(0, 0, 5.0), Vector3(-0.14, 0, 1.2)]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	_manta = ArrayMesh.new()
	_manta.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.06, 0.02, 0.09)
	m.emission_enabled = true
	m.emission = Color(0.5, 0.18, 0.75)
	m.emission_energy_multiplier = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	MaterialLibrary.relieve(m, "piel_bicho", true)
	_manta.surface_set_material(0, m)
	return _manta
