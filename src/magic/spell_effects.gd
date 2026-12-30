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
	if src and src!=target and (Coop.duel.isolated(src,target) or (src.faction==Combatant.Faction.PLAYER and target.faction==Combatant.Faction.PLAYER and not Coop.duel.allowed(src,target))):
		return null
	watch(target)
	var shatter := target.has_status(&"congelado")
	var m := mult * (SHATTER_BONUS if shatter else 1.0)
	# Los factores externos (crítico, carga, congelación) se mantienen separados.
	# Las condiciones de una misma ejecución se suman al golpe base una sola vez.
	var finisher_bonus := 0.0
	match spec.path:
		"Destripador":
			if spec.technique == "execute" and target.has_status(&"sangrado"):
				finisher_bonus += 0.35
		"Piromante":
			if spec.element == &"fuego" and target.has_status(&"quemado"):
				m *= 1.25
		"Criomante":
			if shatter and spec.technique == "nova":
				m *= 2.0 / SHATTER_BONUS
	var points := 0
	var mark := &""
	var expiry := &""
	if spec.role == "Asesino" and src:
		mark = StringName("corte_%d" % src.uid)
		expiry = StringName("corte_fin_%d" % src.uid)
		if target.clock < target.procs.get(expiry, 0.0):
			points = int(target.procs.get(mark, 0))
		if spec.technique == "execute":
			finisher_bonus += 0.35 * clampi(points, 0, 3)
	match spec.role:
		"Asesino":
			if target.health < target.max_health() * 0.35:
				if spec.technique == "execute":
					finisher_bonus += 0.25
				else:
					m *= 1.25
		"Ninja":
			if target.health > target.max_health() * 0.85:
				m *= 1.3
		"Mentalista":
			if target.clock < target.procs.get(&"fractura_mental", 0.0):
				m *= 1.25
	if spec.effect == "finish" and target.health < target.max_health() * 0.35:
		if spec.technique == "execute":
			finisher_bonus += 1.0
		else:
			m *= 2.0
	if spec.technique == "stun" and target.has_status(&"sangrado"):
		m *= 1.35
	if spec.technique == "execute":
		if target.has_status(&"envenenado"):
			finisher_bonus += 0.4
		m *= 1.0 + finisher_bonus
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
	if spec.effect == "push":
		h.knockback += 5.0
	var pull: Vector3 = opts.get("pull_to", from)
	h.position = pull if spec.element == &"gravedad" else target.aim_point()
	if src and src.stats.has_flag(&"leg_mit_invierno") and spec.element != &"hielo":
		h.statuses.append({"id": &"helado", "seconds": 4.0, "potency": LegendaryHooks.param(src, &"leg_mit_invierno", "frio")})
	var available := target.health
	var r := target.receive(h)
	if r.dodged or r.parried:
		return r
	if src and r.final > 0:
		if spec.technique == "seed":
			src.procs[&"semilla"] = src.clock + 6.0
		elif spec.technique == "roar" and spec.path == "Tanque":
			target.procs[&"rugido"] = target.clock + 5.0
	if src and not r.killed and r.final > 0:
		if spec.path == "Alquimista oscuro" and target.has_status(&"envenenado"):
			target.procs[&"toxina_debil"] = target.clock + 5.0
		if spec.path == "Dominador" and spec.effect == "illusion":
			var spread := 0
			for other in MagicUtil.hostiles(src.faction, target.world_position(), 5.0,src):
				if other != target and not other.boss and other.body() is Enemy:
					MindEffect.apply(other.body() as Enemy, MindEffect.kind_of(spec.name), src)
					spread += 1
					if spread >= 3:
						break
		if spec.path == "Gravitatorio" and spec.effect in ["lift", "illusion"]:
			for other in MagicUtil.hostiles(src.faction, target.world_position(), 6.0,src).slice(0, 8):
				MagicUtil.pull_to(other, target.world_position(), 3.0)
	if mark != &"" and r.final > 0 and not spec.victims.has(target.uid):
		spec.victims[target.uid] = true
		if spec.technique in ["cut", "ricochet", "toxin"]:
			target.procs[mark] = float(mini(3, points + 1))
			target.procs[expiry] = target.clock + 7.0
		elif spec.technique in ["fang", "execute"] and points > 0:
			target.procs.erase(mark)
			target.procs.erase(expiry)
			if spec.technique == "fang":
				src.heal(src.max_health() * 0.03 * points)
	if spec.technique == "pulse" and src and r.final > 0 and not r.killed and target.body() is Enemy:
		var enemy := target.body() as Enemy
		var reaction := enemy.break_control()
		if reaction == "slam":
			target.apply_status(&"aturdido", 1.2, 1.0, src)
			SpellVfx.pulse(spec, target.world_position(), 2.0)
		elif reaction == "panic":
			SpellVfx.pulse(spec, target.world_position(), 5.0)
			for nearby in MagicUtil.hostiles(src.faction, target.world_position(), 5.0,src).slice(0, 6):
				if not nearby.boss:
					nearby.apply_status(&"aturdido", 1.5, 1.0, src)
		elif spec.combo == "lift" and spec.effect not in ["lift", "illusion"]:
			MindEffect.apply(enemy, MindEffect.LEVITATE, src)
	if spec.role == "Mentalista" and spec.effect in ["lift", "illusion"] and r.final > 0 and not r.killed:
		target.procs[&"fractura_mental"] = target.clock + 5.0
	if spec.effect == "slow" and spec.physical and not target.boss:
		target.procs[&"lesion"] = target.clock + 3.0
	if spec.effect in ["lift","illusion"] and not r.killed and target.body() is Enemy:
		MindEffect.apply(target.body() as Enemy, MindEffect.LEVITATE if spec.effect == "lift" else MindEffect.kind_of(spec.name), src)
	if target.faction != Combatant.Faction.PLAYER:
		SpellVfx.body_hit(spec.element, target.body())
	if src and spec.refund > 0.0 and r.final > 0.0:
		if src.hero_class not in ["Druida", "Guerrero"]:
			src.restore_mana(src.max_mana() * spec.refund / 100.0)
		spec.refund = 0.0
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
	if opts.get("sin_vfx", false): # la definitiva dibuja lo suyo
		Wildfire.touch(spec, at)
	else:
		SpellVfx.explosion(spec, at, radius, opts.get("struck", true))
	MagicUtil.sfx("impacto_%s" % spec.element, at)
	var n := 0
	for c: Combatant in MagicUtil.hostiles(faction, at, radius,caster):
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
		var next := nearest_new(faction, at, CHAIN_RANGE, seen,caster)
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

static func nearest_new(faction: Combatant.Faction, at: Vector3, radius: float, seen: Array, caster: Combatant = null) -> Combatant:
	for c: Combatant in MagicUtil.hostiles(faction, at, radius,caster):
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
