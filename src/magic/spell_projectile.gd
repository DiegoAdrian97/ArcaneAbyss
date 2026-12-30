class_name SpellProjectile
extends Node3D
## Proyectil con colisión barrida: rebota, atraviesa, estalla, deja charco, se curva en pozos de gravedad.

const CAP := 64
const COLLIDE := 0.3
const WELL_SLOW := 3.0
## Cómo vuela cada elemento: velocidad, giro de guiado (rad/s), caída, perforación y radio de arrastre.
const FEEL := {
	&"fuego": {"speed": 1.0, "drop": 2.0},
	&"hielo": {"speed": 1.2},
	&"electricidad": {"speed": 1.6},
	&"oscuridad": {"speed": 0.75, "turn": 2.5},
	&"arcano": {"speed": 1.1, "turn": 1.2, "pierce": 1},
	&"gravedad": {"speed": 0.6, "attract": 2.5},
}
const PLAYER_ASSIST := 0.5

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var caster: Combatant:
	get:
		return caster if is_instance_valid(caster) else null
var faction: Combatant.Faction
var spec: SpellSpec
var velocity: Vector3
var mult := 1.0
var life := 2.0
var turn := 0.0
var drop := 0.0
var pierce := 0
var jumps_left := 0
var attract := 0.0
var attract_force := 4.0
## Esquirlas y regresos no repiten el modificador.
var plain := false
var returning := false
var split := 0
var split_mult := 0.35
var hit_uids: Array = []
var _attract_t := 0.0
var _done := false
var _pool_key: Array
var _pool: FlightPool

# El dueño de la escena libera también los nodos fuera del árbol.
class FlightPool extends Node:
	const LIMIT := 20
	var idle: Array[SpellProjectile] = []

	func acquire(signature: Array) -> SpellProjectile:
		for i in range(idle.size()-1,-1,-1):
			var shot := idle[i]
			if shot._pool_key == signature:
				idle.remove_at(i)
				return shot
		var shot := SpellProjectile.new()
		shot._pool_key = signature
		shot._pool = self
		return shot

	func _exit_tree() -> void:
		for shot in idle:
			shot.free()
		idle.clear()

static func spawn(source: Combatant, s: SpellSpec, origin: Vector3, dir: Vector3, opts: Dictionary = {}) -> SpellProjectile:
	var live := MagicUtil.tree().get_nodes_in_group(&"spell_projectiles")
	if live.size() >= CAP:
		(live[0] as SpellProjectile)._finish()
	var root := SpellVfx.effects_root()
	var pool := root.get_node_or_null(^"FlightPool") as FlightPool
	if not pool:
		pool = FlightPool.new()
		pool.name = "FlightPool"
		root.add_child(pool)
	var p := pool.acquire([s.key,s.role,s.path,s.tier,s.modifier,SpellVfx.Art.palette(s),s.basic,s.mastery,VfxLib.particle_factor()])
	p._done = false
	p.hit_uids.clear()
	p.jumps_left = 0
	p.split = 0
	p.split_mult = 0.35
	p.attract_force = 4.0
	p._attract_t = 0.0
	p.transform = Transform3D.IDENTITY
	p.caster = source
	p.faction = source.faction
	p.spec = s
	p.plain = opts.get("plain", false)
	p.mult = opts.get("mult", 1.0)
	p.returning = opts.get("returning", false)
	var feel: Dictionary = FEEL.get(s.element, {})
	var speed: float = (s.speed if s.speed > 0.0 else 28.0) * feel.get("speed", 1.0)
	p.velocity = dir.normalized() * speed
	p.life = (s.range if s.range > 0.0 else Formulas.MAX_CAST_RANGE) / speed
	p.turn = feel.get("turn", 0.0) + (PLAYER_ASSIST if source.faction == Combatant.Faction.PLAYER else 0.0)
	p.drop = feel.get("drop", 0.0)
	p.pierce = feel.get("pierce", 0)
	p.attract = feel.get("attract", 0.0)
	if s.modifier == &"encadenamiento" and not p.plain:
		p.jumps_left = s.jumps
		p.pierce = 0
	elif s.modifier == &"explosion":
		p.pierce = 0
	var hooks := LegendaryHooks.of(source)
	if hooks and not p.plain:
		hooks.setup_projectile(p)
	p.add_to_group(&"spell_projectiles")
	root.add_child(p)
	p.global_position = origin
	var vis: Node3D
	if p.get_child_count() == 0:
		vis = SpellVfx.projectile(s)
		p.add_child(vis)
	else:
		vis = p.get_child(0) as VfxNode
		(vis as VfxNode).resume_flight()
	vis.set_meta(&"lanzador", weakref(source)) # el hilo de absorción vuelve a quien lanzó
	p._face()
	p.reset_physics_interpolation()
	return p

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	if _done:
		return
	if not is_instance_valid(caster):
		caster = null
	life -= delta
	if life <= 0.0:
		SpellVfx.impact(spec, global_position, -velocity.normalized()) # se apaga a la vista: hasta acá llega
		_expire(false)
		return
	_steer(delta)
	if _done:
		return
	_drag(delta)
	var from := global_position
	var to := from + velocity * delta
	var wall := MagicUtil.world_ray(self, from, to)
	var end: Vector3 = wall.get("position", to)
	var barrier := _barrier(from, end)
	if not barrier.is_empty():
		wall = barrier
		end = barrier.position
	var best: Combatant = null
	var best_t := 2.0
	for c: Combatant in MagicUtil.combatants():
		if not is_instance_valid(c) or c.dead or hit_uids.has(c.uid) or not MagicUtil.can_hit(caster,c):
			continue
		var t := MagicUtil.segment_hit(c, from, end, COLLIDE)
		if t >= 0.0 and t < best_t:
			best_t = t
			best = c
	if best:
		global_position = from.lerp(end, best_t)
		_on_target(best)
	elif not wall.is_empty():
		global_position = end
		_on_wall(wall)
	else:
		global_position = to
	if not _done:
		_face()

func _face() -> void:
	var d := velocity.normalized()
	if d != Vector3.ZERO:
		basis = Basis.looking_at(d, Vector3.RIGHT if absf(d.y) > 0.98 else Vector3.UP)

func _steer(delta: float) -> void:
	velocity.y -= drop * delta
	var speed := velocity.length()
	if returning:
		if not is_instance_valid(caster) or global_position.distance_to(caster.aim_point()) < 0.8:
			_finish()
			return
		velocity = velocity.slerp((caster.aim_point() - global_position).normalized() * speed, minf(1.0, 8.0 * delta))
	elif turn > 0.0:
		var forward := velocity / maxf(speed, 0.001)
		for c: Combatant in MagicUtil.hostiles(faction, global_position, 18.0,caster):
			var want := (c.aim_point() - global_position).normalized()
			if not hit_uids.has(c.uid) and forward.dot(want) > 0.9:
				var angle := forward.angle_to(want)
				if angle > 0.001:
					velocity = velocity.slerp(want * speed, minf(1.0, turn * delta / angle))
				break
	# Pozos de gravedad enemigos: curvan y frenan.
	for well: Node in get_tree().get_nodes_in_group(&"gravity_wells"):
		if well == self or well.is_queued_for_deletion() or not MagicUtil.hostile(well.get(&"faction"), faction):
			continue
		var to_well: Vector3 = (well as Node3D).global_position - global_position
		var reach: float = well.get(&"well_radius")
		if to_well.length() < reach:
			velocity += to_well.normalized() * float(well.get(&"well_strength")) * 6.0 * delta
			velocity *= maxf(0.0, 1.0 - WELL_SLOW * delta)

func _drag(delta: float) -> void:
	if attract <= 0.0:
		return
	_attract_t -= delta
	for c: Combatant in MagicUtil.hostiles(faction, global_position, attract,caster):
		if _attract_t <= 0.0:
			CombatResolver.apply_status(c, &"atraido", 0.3, attract_force, caster if is_instance_valid(caster) else null, global_position)
		MagicUtil.pull_to(c, global_position, attract_force * delta)
	if _attract_t <= 0.0:
		_attract_t = 0.15

## Muros de hechizo hostiles que frenan proyectiles.
func _barrier(from: Vector3, to: Vector3) -> Dictionary:
	for n: Node in get_tree().get_nodes_in_group(&"spell_walls"):
		var w := n as SpellArea
		if w == null or w.is_queued_for_deletion() or not w.blocks_projectiles or not MagicUtil.hostile(w.faction, faction):
			continue
		var found := w.segment_cross(from, to)
		if not found.is_empty():
			return found
	return {}

func _on_target(c: Combatant) -> void:
	if c.shield > 0.0 and c.stats.has_flag(&"leg_reflejo_escudo"):
		velocity = -velocity
		caster = c
		faction = c.faction
		hit_uids.clear()
		life = maxf(life, 1.0)
		SpellVfx.shield_hit(spec, global_position)
		return
	hit_uids.append(c.uid)
	SpellEffects.hit(caster, spec, c, mult, {"from": global_position - velocity.normalized(), "pull_to": global_position})
	SpellVfx.impact(spec, global_position, -velocity.normalized())
	MagicUtil.sfx("impacto_%s" % spec.element, global_position)
	if split > 0 and not plain:
		_split(c)
	if not plain:
		match spec.modifier:
			&"explosion":
				_burst([c.uid])
				_finish()
				return
			&"encadenamiento":
				if _redirect(c):
					return
				_finish()
				return
			&"persistencia":
				if pierce <= 0:
					_expire()
					return
	if pierce > 0:
		pierce -= 1
		return
	_finish()

func _redirect(from: Combatant) -> bool:
	if jumps_left <= 0:
		return false
	var next := SpellEffects.nearest_new(faction, from.world_position(), 10.0, hit_uids)
	if next == null:
		return false
	jumps_left -= 1
	mult = SpellEffects.next_mult(caster, next, mult, spec.jump_falloff)
	SpellVfx.chain_arc(spec, global_position, next.aim_point())
	velocity = (next.aim_point() - global_position).normalized() * velocity.length()
	drop = 0.0
	turn = 8.0
	life = 1.0
	return true

func _on_wall(wall: Dictionary) -> void:
	var normal: Vector3 = wall.get("normal", -velocity.normalized())
	SpellVfx.impact(spec, global_position, normal)
	MagicUtil.sfx("impacto_%s" % spec.element, global_position)
	if not plain and spec.modifier == &"encadenamiento" and jumps_left > 0:
		jumps_left -= 1
		mult *= 1.0 - spec.jump_falloff
		velocity = velocity.bounce(normal)
		global_position += normal * 0.05
		return
	if not plain and spec.modifier == &"explosion":
		_burst([])
		_finish()
		return
	_expire()

func _burst(exclude: Array, struck := true) -> void:
	SpellEffects.explosion(caster, faction, spec, global_position, spec.radius, 0.8, exclude, {"struck": struck})

## Fin del vuelo. struck: chocó con algo. En el aire estalla igual, pero no enciende el piso de abajo.
func _expire(struck := true) -> void:
	if not plain and is_instance_valid(caster):
		if spec.modifier == &"explosion":
			_burst(hit_uids, struck)
		elif spec.modifier == &"persistencia":
			var below := MagicUtil.floor_under(self, global_position, MagicUtil.FALL_HIT if struck else MagicUtil.FALL_AIR)
			if not below.is_empty():
				SpellArea.puddle(caster, spec, below.position)
	_finish()

func _split(source: Combatant) -> void:
	if not is_instance_valid(caster):
		return
	var base := velocity.normalized()
	for i in split:
		var dir := base.rotated(Vector3.UP, deg_to_rad(-50.0 + 100.0 * i / maxf(1.0, split - 1.0)))
		var p := SpellProjectile.spawn(caster, spec, global_position, dir, {"plain": true, "mult": mult * split_mult})
		p.hit_uids.append(source.uid)

func _finish() -> void:
	if _done:
		return
	_done = true
	remove_from_group(&"spell_projectiles")
	if not is_instance_valid(_pool) or not _pool.is_inside_tree() or not is_inside_tree():
		queue_free()
		return
	if _pool.idle.size() >= FlightPool.LIMIT:
		var oldest: SpellProjectile = _pool.idle.pop_front()
		oldest.queue_free()
	(get_child(0) as VfxNode).park_flight()
	get_parent().remove_child(self)
	caster = null
	spec = null
	_pool.idle.append(self)
