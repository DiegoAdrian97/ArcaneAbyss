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

static func spawn(ctx: Node, src: Combatant, pos: Vector3, props: Dictionary) -> Hazard:
	var h := Hazard.new()
	h.source = src
	for k: String in props:
		if k == "statuses":
			h.statuses.assign(props[k])
		else:
			h.set(k, props[k])
	h.position = pos
	h.add_to_group(&"enemy_hazards")
	EnemyFx.root_of(ctx).add_child(h)
	if h.delay > 0.0:
		Telegraph.spawn(h, &"circle", pos, Vector3.FORWARD, h.radius, 0.0, EnemyFx.color(h.element), h.delay)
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
		if linger <= 0.0:
			queue_free()
			return
		var disc := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = radius
		cm.bottom_radius = radius
		cm.height = 0.05
		cm.material = EnemyFx.glow_material(EnemyFx.color(element), 1.2, 0.35)
		disc.mesh = cm
		disc.position.y = 0.05
		add_child(disc)
	_next += delta
	if _next >= tick:
		_next -= tick
		_strike(damage * 0.4)
	if _t >= delay + linger:
		queue_free()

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
