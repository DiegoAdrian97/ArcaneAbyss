class_name Hazard
extends Node3D
## Área en el suelo de enemigos: avisa (telegraph), explota y opcionalmente queda dañando.

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var source: Combatant:
	get:
		return source if is_instance_valid(source) else null
var radius: float = 2.0
var damage: float = 8.0
var element: StringName = &"fuego"
var statuses: Array[Dictionary] = []
var delay: float = 0.8
## Segundos que persiste tras el impacto (0 = un solo golpe).
var linger: float = 0.0
var tick: float = 0.6
## Atrae hacia el centro (m/s aplicados como knockback).
var pull: float = 0.0
var knockback: float = 0.0

var _t: float = 0.0
var _next: float = 0.0
var _armed: bool = false
var _disc: MeshInstance3D

## Áreas guardadas para reusar.
const IDLE := 16

static func spawn(ctx: Node, src: Combatant, pos: Vector3, props: Dictionary) -> Hazard:
	var holder := EnemyFx.root_of(ctx)
	var h := Pool.take(holder, &"area") as Hazard
	if not h:
		h = Hazard.new()
	h.source = src
	for k: String in props:
		if k == "statuses":
			h.statuses.assign(props[k])
		else:
			h.set(k, props[k])
	h.position = pos
	h.add_to_group(&"enemy_hazards")
	holder.add_child(h)
	h.reset_physics_interpolation()
	if h.delay > 0.0:
		Telegraph.spawn(h, &"circle", pos, Vector3.FORWARD, h.radius, 0.0, EnemyFx.color(h.element), h.delay, true)
		EnemyFx.sound(h, "aviso_area", pos)
	return h

func _physics_process(delta: float) -> void:
	_t += delta
	if _t < delay:
		return
	if not _armed:
		_armed = true
		_strike(damage)
		EnemyFx.burst(self, global_position + Vector3.UP * 0.2, EnemyFx.color(element), 32, 5.0)
		if linger > 0.0:
			Coop.show("marca", ["circle", global_position, Vector3.FORWARD, radius, 0.0, EnemyFx.color(element), linger])
		if linger <= 0.0:
			_recycle()
			return
		if not _disc:
			_disc = MeshInstance3D.new()
			_disc.mesh = CylinderMesh.new()
			add_child(_disc)
		var cm := _disc.mesh as CylinderMesh
		cm.top_radius = radius
		cm.bottom_radius = radius
		cm.height = 0.05
		cm.material = EnemyFx.glow_material(EnemyFx.color(element), 1.2, 0.35)
		_disc.position.y = 0.05
		_disc.visible = true
	_next += delta
	if _next >= tick:
		_next -= tick
		_strike(damage * 0.4)
	if _t >= delay + linger:
		_recycle()

## Vuelve a los valores de fábrica y a la reserva (boss.cleanup puede tener la referencia: liberarla es inocuo).
func _recycle() -> void:
	source = null
	radius = 2.0
	damage = 8.0
	element = &"fuego"
	statuses.clear()
	delay = 0.8
	linger = 0.0
	tick = 0.6
	pull = 0.0
	knockback = 0.0
	_t = 0.0
	_next = 0.0
	_armed = false
	if _disc:
		_disc.visible = false
	transform = Transform3D.IDENTITY
	remove_from_group(&"enemy_hazards")
	Pool.give(get_parent(), &"area", self, IDLE)

func _strike(amount: float) -> void:
	var src: Combatant = source if is_instance_valid(source) else null
	for c: Combatant in EnemyAttacks.hostiles(get_tree()):
		var d := c.world_position() - global_position
		if Vector2(d.x, d.z).length() > radius + 0.3 or absf(d.y) > 2.0:
			continue
		var h := HitInfo.make(src, amount, element, [&"area"])
		h.statuses = statuses.duplicate(true)
		h.blockable = false
		h.position = c.world_position()
		h.direction = -d.normalized() if pull > 0.0 else d.normalized()
		h.knockback = pull if pull > 0.0 else knockback
		c.receive(h)
