class_name SpellRay
extends Node3D
## Rayo instantáneo o canalizado (persistencia).

const CHANNEL_TICK_MULT := 0.3
## Objetivos atravesados en línea.
const PIERCE := {&"arcano": 3}

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var caster: Combatant:
	get:
		return caster if is_instance_valid(caster) else null
var faction: Combatant.Faction
var spec: SpellSpec
var origin: Vector3
var dir: Vector3
var extra_jumps := 0
## Maná por pulso mientras se sostiene.
var upkeep := 0.0
var left := 0.0
var _acc := 0.0
var _beam: Node3D
var _anchor: Vector3

static func fire(source: Combatant, s: SpellSpec, from: Vector3, direction: Vector3, jumps: int = 0) -> SpellRay:
	var r := SpellRay.new()
	r.caster = source
	r.faction = source.faction
	r.spec = s
	r.origin = from
	r.dir = direction.normalized()
	r.extra_jumps = jumps
	SpellVfx.effects_root().add_child(r)
	r.global_position = from
	if s.modifier == &"persistencia":
		r.left = s.duration
		r._anchor = from - source.world_position()
		r._beam = SpellVfx.beam(s)
		r.add_child(r._beam)
		MagicUtil.loop_sfx("bucle_%s" % s.element, r)
		r._tick()
	else:
		r._shoot()
		r._end()
	return r

## Lo llama quien canaliza, cada tick, con la mira actual.
func aim(from: Vector3, direction: Vector3) -> void:
	origin = from
	dir = direction.normalized()
	if is_instance_valid(caster):
		_anchor = from - caster.world_position()

func stop() -> void:
	_end()

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	if left <= 0.0 or is_queued_for_deletion():
		return
	if not is_instance_valid(caster) or caster.dead or caster.has_status(&"aturdido") or caster.has_status(&"congelado"):
		_end()
		return
	origin = caster.world_position() + _anchor
	left -= delta
	_acc += delta
	if _acc >= spec.tick - 0.0001:
		_acc -= spec.tick
		if upkeep > 0.0 and not caster.spend_mana(upkeep) and not (caster.gear and caster.gear.bleed(upkeep)):
			_end()
			return
		_tick()
		if caster and caster.hero_class == "Arcano" and upkeep > 0.0:
			caster.restore_mana(upkeep * 0.3)
	else:
		_draw(_trace()[1])
	if left <= 0.0001:
		_end()

## [objetivos en orden, punto final, chocó con algo]
func _trace() -> Array:
	var end := origin + dir * spec.range
	var wall := MagicUtil.world_ray(self, origin, end)
	if not wall.is_empty():
		end = wall.position
	var found: Array = []
	for c: Combatant in MagicUtil.combatants():
		if is_instance_valid(c) and not c.dead and MagicUtil.hostile(faction, c.faction):
			var t := MagicUtil.segment_hit(c, origin, end, spec.radius if spec.radius < 1.0 else 0.2)
			if t >= 0.0:
				found.append([t, c])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var targets: Array[Combatant] = []
	for f: Array in found.slice(0, PIERCE.get(spec.element, 1)):
		targets.append(f[1])
	if not targets.is_empty() and targets.size() >= PIERCE.get(spec.element, 1):
		end = targets[-1].aim_point()
	return [targets, end, not wall.is_empty() or targets.size() >= PIERCE.get(spec.element, 1)]

func _draw(end: Vector3) -> void:
	if _beam:
		SpellVfx.beam_update(_beam, origin, end)
		EventBus.coop_visual.emit(spec,"beam",origin,end,0.0)

func _shoot() -> void:
	var trace := _trace()
	var targets: Array[Combatant] = trace[0]
	var end: Vector3 = trace[1]
	SpellVfx.ray(spec, origin, end)
	if trace[2] and spec.role != "":
		SpellVfx.impact(spec,end,-dir)
	var hit_ids: Array = []
	for c in targets:
		hit_ids.append(c.uid)
		# La gravedad en línea empuja hacia atrás.
		var opts := {"from": origin, "pull_to": c.world_position() + dir * 3.0}
		SpellEffects.hit(caster, spec, c, 1.0, opts)
		if spec.element == &"gravedad":
			MagicUtil.push(c, dir * 1.5)
	if spec.modifier == &"explosion":
		SpellEffects.explosion(caster, faction, spec, end, spec.radius, 0.8, hit_ids, {"struck": trace[2]})
	var jumps := spec.jumps + extra_jumps
	if jumps > 0 and not targets.is_empty():
		SpellEffects.chain(caster, faction, spec, targets[0], 1.0, jumps,
			spec.jump_falloff if spec.jump_falloff > 0.0 else 0.25)

func _tick() -> void:
	var trace := _trace()
	_draw(trace[1])
	for c: Combatant in trace[0]:
		# El haz de gravedad sostenido sujeta: lo deja clavado donde está.
		SpellEffects.hit(caster, spec, c, CHANNEL_TICK_MULT, {"from": origin, "pull_to": c.world_position(), "knockback": 0.0})
		c.apply_status(&"marcado", 3.0, 0.0, caster)
		if extra_jumps > 0:
			SpellEffects.chain(caster, faction, spec, c, CHANNEL_TICK_MULT, extra_jumps, 0.25)

func _end() -> void:
	left = 0.0
	queue_free()
