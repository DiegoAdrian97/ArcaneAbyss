class_name UltimateMeteors
extends Ultimate
## Lluvia de meteoritos: 14 impactos sobre la zona apuntada, el último gigante.

const COUNT := 14
const INTERVAL := 0.28
const FALL := 0.7
const ZONE := 9.0
const RADIUS := 4.0
const MULT := 4.0
const LAST_MULT := 9.0

var _center: Vector3
var _spawned := 0
var _next := 0.0
## [{t, at, node, from, mult, radius}]
var _falling: Array[Dictionary] = []

func _begin(origin: Vector3, dir: Vector3) -> void:
	_center = MagicUtil.aim_ground(self, owner_c.world_position(), origin, dir, Formulas.MAX_CAST_RANGE)
	left = COUNT * INTERVAL + FALL + 0.5
	SpellVfx.telegraph(_center, ZONE, 1.5, spec.color)

func _update(delta: float) -> void:
	_next -= delta
	if _next <= 0.0 and _spawned < COUNT:
		_next += INTERVAL
		_launch()
	for m: Dictionary in _falling.duplicate():
		m.t -= delta
		var node: Node3D = m.node
		node.global_position = (m.from as Vector3).lerp(m.at, clampf(1.0 - m.t / FALL, 0.0, 1.0))
		if m.t <= 0.0:
			_falling.erase(m)
			SpellVfx.release(node)
			blast(m.at + Vector3.UP * 0.5, m.radius, m.mult)
			if Look.tiene(role):
				Look.impacto(role, spec.color, m.at + Vector3.UP * 0.5, m.radius)
			MagicUtil.sfx("meteorito_impacto", m.at)
			MagicUtil.shake(0.6, 0.25)

func _launch() -> void:
	var last := _spawned == COUNT - 1
	var at := _center
	var near := foes(_center, ZONE)
	# Dos de cada tres buscan a un enemigo; el resto cae al azar.
	if not last and not near.is_empty() and _spawned % 3 != 2:
		at = near[_spawned % near.size()].world_position()
	elif not last:
		var r := sqrt(randf()) * ZONE
		at = _center + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * r
	_spawned += 1
	var node: Node3D = Look.proyectil(role, spec.color) if Look.tiene(role) else SpellVfx.meteor(spec)
	add_child(node)
	var from := at + Vector3(-6.0, 22.0, -4.0)
	node.global_position = from
	if last:
		node.scale = Vector3.ONE * 2.2
	SpellVfx.telegraph(at, RADIUS * (1.8 if last else 1.0), FALL, spec.color)
	MagicUtil.sfx("meteorito_caida", at)
	_falling.append({"t": FALL, "at": at, "node": node, "from": from,
		"mult": LAST_MULT if last else MULT, "radius": RADIUS * (1.8 if last else 1.0)})
