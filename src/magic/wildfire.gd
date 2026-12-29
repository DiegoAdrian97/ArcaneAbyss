class_name Wildfire
extends Node3D
## Viento + fuego: el incendio corre por el pasto en franjas según el viento, quema al que pisa,
## se apaga con agua, hielo o lluvia y deja el suelo negro. Un solo nodo por escena, con tope de focos.

const CAP := 24
const CELL := 1.4
const BURN := 4.0
const SPREAD_AFTER := 0.7
const MAX_GEN := 6
const TICK := 0.5
const PAIR_SECONDS := 6.0
const PAIR_RANGE := 6.0
const WET: Array[StringName] = [&"lluvia", &"tormenta", &"nieve", &"ventisca"]

static var _current: Wildfire
static var _wind := {} ## {at, dir, until}
static var _fire := {} ## {at, power, until}

## {celda: {age, gen, dir, power, node, spread}}
var cells: Dictionary[Vector2i, Dictionary] = {}
var _burnt := {}
var _acc := 0.0
var _clock := 0.0

static func _now() -> float:
	return Time.get_ticks_msec() * 0.001

## Todo impacto de hechizo pasa por acá: apaga, deja viento o fuego, y los junta.
static func touch(spec: SpellSpec, at: Vector3) -> void:
	if spec == null:
		return
	if spec.element == &"hielo" or spec.catalyst == &"agua":
		if is_instance_valid(_current):
			_current.douse(at, maxf(spec.radius, 3.0))
		_fire = {}
		return
	var now := _now()
	if spec.catalyst == &"viento":
		var eye := GameSession.player as Node3D
		var dir := Vector3.FORWARD
		if is_instance_valid(eye) and eye.is_inside_tree():
			dir = (at - eye.global_position).slide(Vector3.UP).normalized()
		_wind = {"at": at, "dir": dir if dir != Vector3.ZERO else Vector3.FORWARD, "until": now + PAIR_SECONDS}
	if spec.element == &"fuego" and spec.damage > 0.0:
		_fire = {"at": at, "power": spec.damage * 0.12, "until": now + PAIR_SECONDS}
	if _wind.get("until", 0.0) > now and _fire.get("until", 0.0) > now and (_wind.at as Vector3).distance_to(_fire.at) <= PAIR_RANGE:
		ignite(_fire.at, _wind.dir, _fire.power)
		_wind = {}
		_fire = {}

static func raining() -> bool:
	return GameSession.world != null and GameSession.world.weather in WET

## Solo arde el pasto (tierra) de afuera. Devuelve NAN donde no puede haber un foco.
static func ground(at: Vector3) -> float:
	if is_instance_valid(World.current) and World.current.level_root is Region:
		var land := World.current.level_root as Region
		if not land.contains(at.x, at.z) or land.surface_at(at.x, at.z) != &"tierra":
			return NAN
		var y := land.height_at(at.x, at.z)
		return y if absf(y - at.y) < 3.0 else NAN
	return NAN if is_instance_valid(World.current) and World.current.level_root else at.y

static func ignite(at: Vector3, wind: Vector3, power: float) -> Wildfire:
	if raining() or is_nan(ground(at)):
		return null
	if not is_instance_valid(_current) or _current.is_queued_for_deletion():
		_current = Wildfire.new()
		SpellVfx.effects_root().add_child(_current)
	var dir := wind.slide(Vector3.UP).normalized()
	var side := dir.cross(Vector3.UP)
	# Tres frentes separados: se leen como franjas y no como una mancha.
	for lane: int in [0, -2, 2]:
		_current._light(at + side * lane * CELL * 0.8, dir, power, 0)
	MagicUtil.sfx("lanzar_fuego", at)
	return _current

static func key_of(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x / CELL), floori(at.z / CELL))

func _light(at: Vector3, dir: Vector3, power: float, gen: int) -> bool:
	var k := key_of(at)
	var y := ground(at)
	if cells.size() >= CAP or cells.has(k) or _burnt.has(k) or is_nan(y):
		return false
	var n := VfxNode.new()
	n.mine = true
	add_child(n)
	n.global_position = Vector3(at.x, y, at.z)
	VfxElements.seed_rng(hash(k))
	for i in 4:
		var p := Vector3(VfxElements.rf(-0.55, 0.55), 0.0, VfxElements.rf(-0.55, 0.55))
		VfxElements.flame(n, &"fuego", p, Vector3.UP + dir * 0.5, VfxElements.rf(0.14, 0.26), VfxElements.rf(0.5, 1.0))
	if cells.size() % 3 == 0:
		VfxParticles.add(n, &"embers", &"fuego", 0.9, 0.6, 0.6, false, Vector3(0, 0.2, 0), {"flat": 0.1})
	if cells.size() % 7 == 0:
		n.glow(VfxLib.pal(&"fuego")[1], 2.0, 4.5, Vector3(0, 0.8, 0), 0.0, 0.3)
	cells[k] = {"age": 0.0, "gen": gen, "dir": dir, "power": power, "node": n, "spread": false}
	return true

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	_clock += delta
	if raining():
		douse(global_position, INF)
	for k: Vector2i in cells.keys():
		var c: Dictionary = cells[k]
		c.age += delta
		var n := c.node as VfxNode
		n.scale.y = minf(1.0, c.age * 2.5) * (1.0 + 0.15 * sin(_clock * 11.0 + k.x * 3 + k.y))
		if not c.spread and c.age >= SPREAD_AFTER and c.gen < MAX_GEN:
			c.spread = true
			var ahead: Vector3 = n.global_position + (c.dir as Vector3) * CELL * 1.1
			_light(ahead, c.dir, c.power, c.gen + 1)
		if c.age >= BURN:
			_burn_out(k, false)
	_acc += delta
	if _acc >= TICK:
		_acc = 0.0
		_hurt()
	if cells.is_empty():
		queue_free()

func _hurt() -> void:
	for node: Node in MagicUtil.combatants():
		var c := node as Combatant
		if not c or c.dead or not c.is_inside_tree():
			continue
		var p := c.world_position()
		var k := key_of(p)
		if not cells.has(k) or absf(p.y - (cells[k].node as Node3D).global_position.y) > 1.2:
			continue
		var power: float = cells[k].power
		var h := HitInfo.make(null, power, &"fuego", [&"dot", &"incendio"])
		h.can_crit = false
		h.blockable = false
		h.dodgeable = false
		c.receive(h)
		if not c.dead:
			c.apply_status(&"quemado", 2.0, power * 0.5)

## Apaga los focos a `radius` de `at`, con humo.
func douse(at: Vector3, radius: float) -> void:
	for k: Vector2i in cells.keys():
		if (cells[k].node as Node3D).global_position.distance_to(at) <= radius:
			_burn_out(k, true)

func _burn_out(k: Vector2i, wet: bool) -> void:
	var n := cells[k].node as VfxNode
	var at := n.global_position
	cells.erase(k)
	_burnt[k] = true
	n.release()
	SpellVfx._mark(&"fuego", at, CELL * 0.85, 25.0)
	if wet:
		var steam := VfxNode.new(1.6)
		SpellVfx.effects_root().add_child(steam)
		steam.global_position = at
		VfxParticles.add(steam, &"puff", &"hielo", 0.8, 0.4, 0.4, true, Vector3(0, 0.3, 0))
