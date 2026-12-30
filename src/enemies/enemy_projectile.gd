class_name EnemyProjectile
extends Node3D
## Adaptador de proyectiles enemigos: visual de SpellVfx, daño por datos del enemigo, sin maná ni runas.

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var source: Combatant:
	get:
		return source if is_instance_valid(source) else null
var velocity: Vector3
var damage: float = 8.0
var element: StringName = &"arcano"
var statuses: Array[Dictionary] = []
var radius: float = 0.25
var splash: float = 0.0
var homing: float = 0.0
var life: float = 4.0
var friendly_to_source: bool = false
var ghost := false ## copia de un disparo del anfitrión: se ve, no pega
var arrow: bool = false ## flecha de verdad, no un orbe

static func fire(ctx: Node, src: Combatant, origin: Vector3, dir: Vector3, speed: float, dmg: float, elem: StringName, extra: Dictionary = {}) -> EnemyProjectile:
	var holder := EnemyFx.root_of(ctx)
	var key := StringName("shot_" + String(elem) + ("_arrow" if extra.get("arrow", false) else "_orb"))
	var p := EnemyFx.take_cached(holder, key) as EnemyProjectile
	if not p:
		p = EnemyProjectile.new()
		p.set_meta(&"pool_key", key)
	p.statuses.clear()
	p.radius = 0.25
	p.life = 4.0
	p.splash = 0.0
	p.homing = 0.0
	p.arrow = false
	p.ghost = false
	p.friendly_to_source = false
	p.source = src
	p.velocity = dir.normalized() * speed
	p.damage = dmg
	p.element = elem
	for k: String in extra:
		if k == "statuses":
			p.statuses.assign(extra[k])
		else:
			p.set(k, extra[k])
	if not p.ghost:
		Coop.show("disparo", [origin, p.velocity, String(elem), p.arrow])
	p.position = origin
	p.add_to_group(&"enemy_projectiles")
	if p.is_inside_tree():
		p.global_position = origin
		p.reset_physics_interpolation()
		if p.arrow:
			(p.get_child(0) as Node3D).basis = Basis.looking_at(p.velocity.normalized())
		elif p.get_child(0) is VfxNode:
			(p.get_child(0) as VfxNode).resume_flight()
		EnemyFx.sound(p, "arco_disparo" if p.arrow else "lanzar_" + String(elem), origin)
		return p
	var spec := SpellSpec.new()
	spec.element = elem if elem in SpellFactory.ELEMENTS else &"oscuridad"
	spec.form = &"proyectil"
	spec.modifier = &"ninguno"
	spec.color = EnemyFx.color(elem)
	if p.arrow:
		var hold := Node3D.new()
		hold.basis = Basis.looking_at(p.velocity.normalized())
		var shaft := ViewmodelMeshes.arrow()
		shaft.rotation.x = -PI / 2.0
		hold.add_child(shaft)
		p.add_child(hold)
	else:
		p.add_child(SpellVfx.projectile(spec))
	EnemyFx.root_of(ctx).add_child(p)
	EnemyFx.sound(p, "arco_disparo" if p.arrow else "lanzar_" + String(elem), origin)
	return p

func _physics_process(delta: float) -> void:
	life -= delta
	var from := global_position
	var targets := EnemyAttacks.hostiles(get_tree())
	if homing > 0.0 and not targets.is_empty():
		var want := (targets[0].aim_point() - from).normalized() * velocity.length()
		velocity = velocity.slerp(want, clampf(homing * delta, 0.0, 1.0))
	var to := from + velocity * delta
	if SpellArea.between(from - Vector3.UP, to - Vector3.UP, true):
		_end(from)
		return
	for c: Combatant in targets:
		var closest := Geometry3D.get_closest_point_to_segment(c.aim_point(), from, to)
		if closest.distance_to(c.aim_point()) <= radius + 0.45:
			_hit(c, closest)
			_end(closest)
			return
	if life <= 0.0 or not EnemyFx.clear_line(get_world_3d(), from, to):
		_end(to)
		return
	global_position = to

func _hit(c: Combatant, at: Vector3) -> HitResult:
	if ghost:
		return HitResult.new()
	var h := HitInfo.make(source if is_instance_valid(source) else null, damage, element, [&"proyectil"])
	h.statuses = statuses.duplicate(true)
	h.position = at
	h.direction = velocity.normalized()
	h.knockback = 1.5
	return c.receive(h)

func _end(at: Vector3) -> void:
	if splash > 0.0 and not ghost:
		Hazard.spawn(self, source if is_instance_valid(source) else null, EnemyFx.ground_point(get_world_3d(), at),
			{"radius": splash, "damage": damage * 0.5, "element": element, "delay": 0.0})
	EnemyFx.burst(self, at, EnemyFx.color(element), 12, 3.0)
	remove_from_group(&"enemy_projectiles")
	source = null
	if not arrow and get_child(0) is VfxNode:
		(get_child(0) as VfxNode).park_flight()
	EnemyFx.cache(self, get_meta(&"pool_key", &"shot_misc"), 12)
