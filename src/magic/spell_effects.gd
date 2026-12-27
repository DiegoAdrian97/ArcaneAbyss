class_name SpellEffects
extends RefCounted
## Aplicar un hechizo a un objetivo: golpe, reacciones elementales, estallido y cadena.

const SHATTER_BONUS := 1.5
const CHAIN_RANGE := 8.0
const BLAST_CAP := 8
const KNOCKBACK := {&"fuego": 3.0, &"gravedad": 2.0, &"arcano": 1.0}

## opts: from (origen, para la dirección), pull_to (centro de atracción), tags (extra), knockback.
static func hit(caster: Combatant, spec: SpellSpec, target: Combatant, mult: float = 1.0, opts: Dictionary = {}) -> HitResult:
	if not is_instance_valid(target) or target.dead:
		return null
	var src: Combatant = caster if is_instance_valid(caster) else null
	watch(target)
	var shatter := target.has_status(&"congelado")
	var m := mult * (SHATTER_BONUS if shatter else 1.0)
	var tags: Array = opts.get("tags", [])
	if src and src.stats.has_flag(&"leg_mit_invierno") and spec.element == &"fuego":
		m *= 1.0 - LegendaryHooks.param(src, &"leg_mit_invierno", "fuego") / 100.0
	var h := spec.make_hit(src, m)
	for t: StringName in tags:
		h.tags.append(t)
	# Las definitivas y la chispa débil no cuentan para el grimorio.
	if spec.key == &"":
		h.spell = null
	var from: Vector3 = opts.get("from", src.world_position() if src else target.world_position())
	var dir := target.world_position() - from
	dir.y = 0.0
	h.direction = dir.normalized()
	h.knockback = float(opts.get("knockback", KNOCKBACK.get(spec.element, 0.0)))
	var pull: Vector3 = opts.get("pull_to", from)
	h.position = pull if spec.element == &"gravedad" else target.aim_point()
	if src and src.stats.has_flag(&"leg_mit_invierno") and spec.element != &"hielo":
		h.statuses.append({"id": &"helado", "seconds": 4.0, "potency": LegendaryHooks.param(src, &"leg_mit_invierno", "frio")})
	var available := target.health
	var r := target.receive(h)
	if r.dodged or r.parried:
		return r
	if target.faction != Combatant.Faction.PLAYER:
		SpellVfx.body_hit(spec.element, target.body())
	if src and spec.refund > 0.0 and r.final > 0.0:
		src.restore_mana(src.max_mana() * spec.refund / 100.0)
		spec.refund = 0.0
		spec.basic = false
	if spec.element == &"gravedad" and not r.killed:
		MagicUtil.pull_to(target, pull, 0.8)
	if shatter and not tags.has(&"dot"):
		target.remove_status(&"congelado")
		SpellVfx.shatter(target.aim_point())
		MagicUtil.sfx("romper_hielo", target.world_position())
	if src and spec.absorb > 0.0 and r.final > 0.0:
		var gain := minf(available, r.final) * spec.absorb
		var hp := spec.drain_gain("hp", gain * 0.6)
		var mana := spec.drain_gain("mana", gain * 0.4)
		if hp > 0.0 or mana > 0.0:
			src.heal(hp)
			src.restore_mana(mana)
			SpellVfx.drain(spec, target.aim_point(), src.aim_point())
	if src and r.crit:
		var hooks := LegendaryHooks.of(src)
		if hooks:
			hooks.on_crit(target)
	return r

## Estallido alrededor de `at`. Devuelve cuántos alcanzó.
static func explosion(caster: Combatant, faction: Combatant.Faction, spec: SpellSpec, at: Vector3, radius: float,
		mult: float = 1.0, exclude: Array = [], opts: Dictionary = {}) -> int:
	if is_instance_valid(caster) and caster.stats.has_flag(&"leg_explosion_mayor"):
		radius *= 1.0 + LegendaryHooks.param(caster, &"leg_explosion_mayor", "radio_pct") / 100.0
	SpellVfx.explosion(spec, at, radius, opts.get("struck", true))
	MagicUtil.sfx("impacto_%s" % spec.element, at)
	var n := 0
	for c: Combatant in MagicUtil.hostiles(faction, at, radius):
		if exclude.has(c.uid):
			continue
		var o := opts.duplicate()
		o["from"] = at
		o["pull_to"] = at
		hit(caster, spec, c, mult, o)
		n += 1
		if n >= maxi(BLAST_CAP, spec.max_targets):
			break
	return n

## Arcos desde `first` (ya golpeado con `mult`) a `jumps` objetivos más, perdiendo `falloff` por salto.
static func chain(caster: Combatant, faction: Combatant.Faction, spec: SpellSpec, first: Combatant, mult: float,
		jumps: int, falloff: float, opts: Dictionary = {}) -> Array[Combatant]:
	var seen: Array = [first.uid]
	var out: Array[Combatant] = []
	var from := first.aim_point()
	var at := first.world_position()
	var m := mult
	for i in jumps:
		var next := nearest_new(faction, at, CHAIN_RANGE, seen)
		if next == null:
			break
		seen.append(next.uid)
		m = next_mult(caster, next, m, falloff)
		SpellVfx.chain_arc(spec, from, next.aim_point())
		from = next.aim_point()
		at = next.world_position()
		var o := opts.duplicate()
		o["from"] = from
		hit(caster, spec, next, m, o)
		out.append(next)
	return out

static func next_mult(caster: Combatant, next: Combatant, mult: float, falloff: float) -> float:
	if is_instance_valid(caster) and caster.stats.has_flag(&"leg_cadena_malditos") and next.has_status(&"maldito"):
		return mult
	return mult * (1.0 - falloff)

static func nearest_new(faction: Combatant.Faction, at: Vector3, radius: float, seen: Array) -> Combatant:
	for c: Combatant in MagicUtil.hostiles(faction, at, radius):
		if not seen.has(c.uid):
			return c
	return null

## Engancha una sola vez los visuales de estados de un objetivo tocado por magia.
static func watch(target: Combatant) -> void:
	if target.has_meta(&"magic_vis") or target.body() == null:
		return
	target.set_meta(&"magic_vis", {})
	target.status_added.connect(_status_on.bind(target))
	target.status_removed.connect(_status_off.bind(target))
	target.died.connect(func(_h: HitInfo) -> void:
		SpellVfx.death(_h.element, target.world_position())
		for id: StringName in (target.get_meta(&"magic_vis") as Dictionary).keys():
			_status_off(id, target))
	for id: StringName in target.statuses: # lo que ya tenía encima
		_status_on(id, target)

static func _status_on(id: StringName, target: Combatant) -> void:
	var nodes: Dictionary = target.get_meta(&"magic_vis")
	_status_off(id, target)
	var n: Node3D
	if id == &"congelado":
		n = SpellVfx.freeze_shell(target.body())
		MagicUtil.sfx("congelar", target.world_position())
	else:
		n = SpellVfx.status_loop(id, target.body())
	if n:
		nodes[id] = n

static func _status_off(id: StringName, target: Combatant) -> void:
	var nodes: Dictionary = target.get_meta(&"magic_vis")
	var n: Variant = nodes.get(id)
	nodes.erase(id)
	SpellVfx.status_end(id, target.body())
	if is_instance_valid(n):
		SpellVfx.release(n)
