class_name SpellLab
extends Node3D
## Banco de pruebas: muñecos que no mueren del todo; dentro del radio se lanza gratis. Mide daño.

signal stats_changed(dps: float, targets: int, total: float)

const RADIUS := 20.0
const WINDOW := 5.0
const RESPAWN := 2.0
## Posiciones relativas: grupo apretado, fila para cadenas y uno lejano.
const SPOTS: Array[Vector3] = [Vector3(0, 0, -8), Vector3(1.6, 0, -9), Vector3(-1.6, 0, -9), Vector3(0, 0, -10.5),
	Vector3(5, 0, -8), Vector3(9, 0, -8), Vector3(-7, 0, -12), Vector3(0, 0, -18)]

var dummies: Array[Node3D] = []
var total := 0.0
var _clock := 0.0
## [momento, daño, uid]
var _log: Array[Array] = []
var _dead: Dictionary[Node3D, float] = {}
var _caster: SpellCaster

func _ready() -> void:
	for spot in SPOTS:
		var d := make_dummy(500.0)
		add_child(d)
		d.position = spot
		d.set_meta(&"home", spot)
		dummies.append(d)
	EventBus.actor_damaged.connect(_on_damaged)

## Muñeco: cuerpo movible con Combatant enemigo. Sirve también para pruebas.
static func make_dummy(life: float = 500.0) -> Node3D:
	var body := Node3D.new()
	body.set_meta(&"magic_movable", true)
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = MagicUtil.BODY_RADIUS
	capsule.height = MagicUtil.BODY_HEIGHT
	mesh.mesh = capsule
	mesh.position.y = MagicUtil.BODY_HEIGHT * 0.5
	body.add_child(mesh)
	var st := StatBlock.new()
	st.set_base(&"vida_max", life)
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(st, 1, Combatant.Faction.ENEMY)
	body.add_child(c)
	return body

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	_clock += delta
	for d: Node3D in _dead.keys():
		_dead[d] -= delta
		if _dead[d] <= 0.0:
			_dead.erase(d)
			(d.get_node(^"Combatant") as Combatant).refill()
			d.position = d.get_meta(&"home")
			d.visible = true
	_log = _log.filter(func(e: Array) -> bool: return _clock - e[0] <= WINDOW)
	var player := GameSession.player
	var near: bool = is_instance_valid(player) and player.global_position.distance_to(global_position) <= RADIUS
	var found: SpellCaster = player.get_node_or_null(^"SpellCaster") as SpellCaster if near else null
	if found != _caster:
		if is_instance_valid(_caster):
			_caster.free_mode = false
		_caster = found
		if _caster:
			_caster.free_mode = true

func _exit_tree() -> void:
	if is_instance_valid(_caster):
		_caster.free_mode = false

## Daño por segundo sobre los últimos segundos con actividad.
func dps() -> float:
	if _log.is_empty():
		return 0.0
	var sum := 0.0
	for e: Array in _log:
		sum += e[1]
	return sum / maxf(1.0, _clock - _log[0][0])

func targets_hit() -> int:
	var seen := {}
	for e: Array in _log:
		seen[e[2]] = true
	return seen.size()

func reset() -> void:
	total = 0.0
	_log.clear()
	stats_changed.emit(0.0, 0, 0.0)

func _on_damaged(target: Combatant, _hit: HitInfo, result: HitResult) -> void:
	var body := target.body()
	if not dummies.has(body):
		return
	total += result.final
	_log.append([_clock, result.final, target.uid])
	if result.killed:
		_dead[body] = RESPAWN
		body.visible = false
	stats_changed.emit(dps(), targets_hit(), total)
