extends Node
## Autoload CombatResolver: único lugar que aplica daño y estados.
## Orden: esquiva → bloqueo/parada → crítico → bonos → armadura/resistencia → escudo → vida → estados → señales.

## Flags legendarios de daño/stats resueltos acá (los de hechizos/VFX los lee la magia con stats.has_flag).
const FLAGS: Array[StringName] = [
	&"onda_invierno",        # enemigos congelados liberan una onda al morir
	&"pira_contagiosa",      # enemigos quemados estallan al morir
	&"sobrecarga_estatica",  # crítico sobre electrizado salta a otro enemigo
	&"cosecha_sombria",      # matar malditos cura 8 %
	&"ultimo_aliento",       # golpe letal deja 1 de vida y escudo (cada 60 s)
	&"furia_baja_vida",      # bajo 35 % de vida: +30 % daño
	&"verdugo",              # +50 % contra objetivos bajo 20 %
	&"sifon_escudo",         # lo absorbido por el escudo da maná
	&"parada_explosiva",     # parada perfecta suelta una onda arcana
	&"golpe_runico",         # golpes cuerpo a cuerpo marcan
]
## Lo que el equipo le agrega a cada golpe: stat -> [elemento, estado, segundos que dura (0 = todo de una)].
const ON_HIT := {
	&"golpe_fuego": [&"fuego", &"", 0.0],
	&"golpe_hielo": [&"hielo", &"helado", 3.0],
	&"golpe_electricidad": [&"electricidad", &"", 0.0],
	&"golpe_veneno": [&"veneno", &"envenenado", 5.0],
	&"golpe_sangrado": [&"fisico_dot", &"sangrado", 5.0],
}
## Un hechizo toca a muchos y muchas veces: lleva menos de lo que agrega el equipo que un golpe de arma.
const ON_HIT_SPELL := 0.35
## Veneno y sangrado del jugador se suman golpe a golpe, hasta tantas veces lo que deja uno.
const DOT_STACKS := 5.0
const DOT_BONUS := {&"envenenado": &"dano_veneno_pct", &"sangrado": &"dano_sangrado_pct"}
const PARRY_WINDOW := 0.2
const BLOCK_STAMINA := 0.4
const FROZEN_SECONDS := 2.0
const CHILL_DECAY := 10.0

var rng := RandomNumberGenerator.new()
var _event_id: int = 0

func _ready() -> void:
	rng.randomize()

func emit_event(type: StringName, src: Combatant, dst: Combatant, amount: float = 0.0,
		element: StringName = &"fisico", crit: bool = false, tags: Array[StringName] = []) -> int:
	_event_id += 1
	var p := dst.world_position() if dst else Vector3.ZERO
	EventBus.combat_event.emit({"id": _event_id, "type": String(type), "src": src.uid if _ok(src) else 0,
		"dst": dst.uid if dst else 0, "amount": amount, "element": String(element), "crit": crit,
		"pos": [p.x, p.y, p.z], "tags": tags.map(func(t: StringName) -> String: return String(t))})
	return _event_id

func _ok(c: Variant) -> bool:
	return is_instance_valid(c)

func resolve(hit: HitInfo) -> HitResult:
	var r := HitResult.new()
	var t := hit.target
	if not _ok(t) or t.dead or t.benchmark_protected:
		return r
	var s: Combatant = hit.source if _ok(hit.source) else null
	var dot := hit.tags.has(&"dot")
	var secondary := dot or hit.tags.has(&"reflejo")
	if hit.dodgeable and t.dodge_time > 0.0:
		r.dodged = true
		hit.event_id = emit_event(&"dodge", s, t, 0.0, hit.element)
		EventBus.actor_damaged.emit(t, hit, r)
		return r
	var amount := maxf(hit.amount, 0.0)

	if t.blocking and hit.blockable and _facing(t, hit):
		if t.clock - t.block_started <= PARRY_WINDOW:
			r.parried = true
			hit.event_id = emit_event(&"parry", s, t, 0.0, hit.element)
			if s:
				apply_status(s, &"aturdido", 1.0, 0.0, t)
				if t.stats.has_flag(&"parada_explosiva"):
					s.receive(_secondary(t, amount * 1.5, &"arcano"))
					_wave(t, s, s.world_position(), 4.0, amount * 1.5, &"arcano", [])
			EventBus.actor_damaged.emit(t, hit, r)
			return r
		var pct := clampf(t.stats.get_stat(&"bloqueo_pct") / 100.0, 0.0, 0.9)
		if t.spend_stamina(amount * BLOCK_STAMINA):
			amount *= 1.0 - pct
		else:
			t.stamina = 0.0
			t.blocking = false
			amount *= 1.0 - pct * 0.5
			apply_status(t, &"aturdido", 0.8, 0.0, s)
		r.blocked = true

	if s and not secondary:
		if hit.can_crit and rng.randf() * 100.0 < s.stats.get_stat(&"critico_prob"):
			r.crit = true
			var cd := s.stats.get_stat(&"critico_dano")
			amount *= (cd if cd > 0.0 else 150.0) / 100.0
		amount *= _source_bonus(s, t, hit)
	var echo := hit.tags.has(&"eco") # parte de un golpe que ya trae estos bonos
	if s and s.gear and not dot and not echo:
		amount *= s.gear.boost(t, hit)
	for id: StringName in t.statuses:
		var sd := Database.get_def(&"status", id) as StatusDefinition
		if sd and not echo:
			amount *= sd.damage_taken_mult
	if t.faction == Combatant.Faction.PLAYER and s and s.faction == Combatant.Faction.ENEMY:
		amount *= Formulas.DIFF_DAMAGE_TAKEN.get(GameSession.difficulty, 1.0)

	if t.gear:
		amount = t.gear.taken(hit, amount)

	var before := amount
	if hit.element == &"fisico":
		var lvl := s.level if s else t.level
		amount *= Formulas.armor_mitigation(t.stats.get_stat(&"armadura"), lvl)
	else:
		var res := t.stats.get_stat(StringName("resist_" + hit.element)) / 100.0
		var rune := Database.get_def(&"rune", hit.element) as RuneDefinition
		if rune and res > 0.0:
			res *= 1.0 - rune.resist_ignore
		amount *= Formulas.resist_mult(res)
	r.resisted = maxf(0.0, before - amount)

	if t.shield > 0.0:
		r.absorbed = minf(t.shield, amount)
		amount -= r.absorbed
		t.add_shield(-r.absorbed)
		if t.stats.has_flag(&"sifon_escudo"):
			t.mana = minf(t.max_mana(), t.mana + r.absorbed * 0.3)
		if t.shield <= 0.0:
			emit_event(&"shield_break", s, t, r.absorbed, hit.element)

	r.final = amount
	if amount >= t.health and t.stats.has_flag(&"ultimo_aliento") and t.clock >= t.procs.get(&"ultimo_aliento", 0.0):
		t.procs[&"ultimo_aliento"] = t.clock + 60.0
		r.final = maxf(0.0, t.health - 1.0)
		t.add_shield(t.max_health() * 0.25)
	if r.final >= t.health and t.gear and t.gear.last_stand():
		r.final = maxf(0.0, t.health - 1.0)
	if r.final + r.absorbed > 0.0:
		t.last_hurt = t.clock
	var life_before := t.health
	t.health = maxf(0.0, t.health - r.final)
	r.killed = t.health <= 0.0
	if r.killed:
		t.dead = true

	if not r.killed:
		for st: Dictionary in hit.statuses:
			if not r.blocked:
				apply_status(t, StringName(st.id), float(st.get("seconds", 0.0)), float(st.get("potency", 0.0)), s, hit.position)
	# Para atribuir al hechizo las muertes por daño en el tiempo.
	if hit.spell:
		for st: Dictionary in hit.spell.statuses:
			if t.statuses.has(st.id):
				t.statuses[st.id].origin = hit.spell.key

	var tags := hit.tags.duplicate()
	if hit.spell:
		tags.append(hit.spell.key)
	hit.event_id = emit_event(&"block" if r.blocked else &"hit", s, t, r.final, hit.element, r.crit, tags)
	t.health_changed.emit(t.health, t.max_health())
	t.damaged.emit(hit, r)
	EventBus.actor_damaged.emit(t, hit, r)
	if s and not secondary:
		_on_hit(s, t, hit, r, life_before)
	if r.killed:
		_on_death(s, t, hit)
	return r

## Fuente delante del objetivo (cono frontal).
func _facing(t: Combatant, hit: HitInfo) -> bool:
	var dir := hit.direction
	if dir == Vector3.ZERO and _ok(hit.source):
		dir = t.world_position() - hit.source.world_position()
	dir.y = 0.0
	if dir.length_squared() < 0.0001:
		return true
	return t.forward().dot(-dir.normalized()) > 0.2

func _source_bonus(s: Combatant, t: Combatant, hit: HitInfo) -> float:
	var m := 1.0
	var pct := 0.0
	for pair: Array in [[&"congelado", &"dano_congelados_pct"], [&"quemado", &"dano_quemados_pct"],
			[&"electrizado", &"dano_electrizados_pct"], [&"maldito", &"dano_malditos_pct"]]:
		if t.has_status(pair[0]):
			pct += s.stats.get_stat(pair[1])
	# Los hechizos ya traen sus bonos en SpellSpec.damage; las armas los reciben acá.
	if hit.tags.has(&"arma"):
		m *= 1.0 + s.stats.get_stat(&"dano_arma_pct") / 100.0
		if hit.element != &"fisico":
			pct += s.stats.get_stat(StringName("dano_%s_pct" % hit.element))
	m *= (1.0 + pct / 100.0) * (1.0 + s.stats.get_stat(&"dano_total_pct") / 100.0)
	for id: StringName in s.statuses:
		var sd := Database.get_def(&"status", id) as StatusDefinition
		if sd:
			m *= sd.damage_dealt_mult
	if s.stats.has_flag(&"furia_baja_vida") and s.health < s.max_health() * 0.35:
		m *= 1.3
	if s.stats.has_flag(&"verdugo") and t.health < t.max_health() * 0.2:
		m *= 1.5
	return m

func _on_hit(s: Combatant, t: Combatant, hit: HitInfo, r: HitResult, life_before: float) -> void:
	var steal := s.stats.get_stat(&"robo_vida") / 100.0
	if steal > 0.0:
		var gained := s.heal(minf(r.final, life_before) * steal)
		if gained > 0.0 and s.faction == Combatant.Faction.PLAYER and hit.tags.has(&"arma") and is_instance_valid(World.current):
			SpellVfx.drain(null, t.aim_point(), s.aim_point())
	if not r.killed and r.final > 0.0:
		_gear_hits(s, t, hit)
	if hit.tags.has(&"melee"):
		var thorns := t.stats.get_stat(&"espinas")
		if thorns > 0.0 and not s.dead:
			s.receive(_secondary(t, thorns, &"fisico"))
		if s.stats.has_flag(&"golpe_runico") and not r.killed:
			apply_status(t, &"marcado", 0.0, 0.0, s)
	if r.crit and t.has_status(&"electrizado") and s.stats.has_flag(&"sobrecarga_estatica"):
		var near := nearby(t, t.world_position(), 6.0)
		if not near.is_empty():
			near[0].receive(_secondary(s, r.final * 0.5, &"electricidad"))

func _gear_hits(s: Combatant, t: Combatant, hit: HitInfo) -> void:
	var share := 1.0 if hit.tags.has(&"arma") or (hit.spell and hit.spell.basic) else ON_HIT_SPELL
	for stat: StringName in ON_HIT:
		var n := s.stats.get_stat(stat) * share
		if n <= 0.0 or t.dead:
			continue
		var how: Array = ON_HIT[stat]
		if how[0] in [&"fuego", &"hielo", &"electricidad"]:
			t.receive(_secondary(s, n * (1.0 + s.stats.get_stat(StringName("dano_%s_pct" % how[0])) / 100.0), how[0]))
			if how[1] != &"" and not t.dead:
				apply_status(t, how[1], how[2], 12.0 * share, s)
		else:
			apply_status(t, how[1], how[2], n / how[2], s)

func _secondary(src: Combatant, amount: float, element: StringName) -> HitInfo:
	var h := HitInfo.make(src, amount, element, [&"reflejo"])
	h.can_crit = false
	h.blockable = false
	h.dodgeable = false
	return h

func _on_death(s: Combatant, t: Combatant, hit: HitInfo) -> void:
	emit_event(&"death", s, t, 0.0, hit.element)
	t.died.emit(hit)
	EventBus.actor_died.emit(t, hit)
	if t == GameSession.player_combatant():
		EventBus.player_died.emit()
	if s and not s.dead:
		s.heal(s.stats.get_stat(&"vida_al_matar"))
		s.mana = minf(s.max_mana(), s.mana + s.stats.get_stat(&"mana_al_matar"))
		var at := t.world_position()
		if t.has_status(&"congelado") and s.stats.has_flag(&"onda_invierno"):
			_wave(s, t, at, 4.0, t.max_health() * 0.2, &"hielo", [{"id": &"helado", "seconds": 4.0, "potency": 60.0}])
		if t.has_status(&"quemado") and s.stats.has_flag(&"pira_contagiosa"):
			_wave(s, t, at, 3.5, t.max_health() * 0.15, &"fuego", [{"id": &"quemado", "seconds": 4.0, "potency": t.max_health() * 0.02}])
		if t.has_status(&"maldito") and s.stats.has_flag(&"cosecha_sombria"):
			s.heal(s.max_health() * 0.08)
	t.clear_statuses()

## Combatientes vivos del mismo bando que ref (sin ref) a menos de radius, del más cercano al más lejano.
func nearby(ref: Combatant, at: Vector3, radius: float) -> Array[Combatant]:
	var out: Array[Combatant] = []
	if not ref.is_inside_tree():
		return out
	for n: Node in ref.get_tree().get_nodes_in_group(&"combatants"):
		var c := n as Combatant
		if c and c != ref and not c.dead and c.faction == ref.faction and c.world_position().distance_to(at) <= radius:
			out.append(c)
	out.sort_custom(func(a: Combatant, b: Combatant) -> bool:
		return a.world_position().distance_squared_to(at) < b.world_position().distance_squared_to(at))
	return out

func _wave(src: Combatant, ref: Combatant, at: Vector3, radius: float, amount: float, element: StringName, statuses: Array) -> void:
	for c: Combatant in nearby(ref, at, radius):
		var h := _secondary(src, amount, element)
		h.statuses.assign(statuses)
		c.receive(h)

func apply_status(c: Combatant, id: StringName, seconds: float = 0.0, potency: float = 0.0,
		source: Combatant = null, position: Vector3 = Vector3.ZERO) -> bool:
	var d := Database.get_def(&"status", id) as StatusDefinition
	if d == null or not _ok(c) or c.dead:
		return false
	var time := seconds if seconds > 0.0 else d.duration
	var is_new := not c.statuses.has(id)
	if d.is_control:
		if c.clock < c.control_immune_until:
			return false
		c.control_log = c.control_log.filter(func(at: float) -> bool: return c.clock - at < Formulas.CONTROL_WINDOW)
		var mult := Formulas.control_mult(c.control_log.size(), c.boss)
		if mult <= 0.0:
			c.control_immune_until = c.clock + Formulas.CONTROL_IMMUNITY
			c.control_log.clear()
			return false
		c.control_log.append(c.clock)
		time *= mult
	if d.is_control:
		time *= 1.0 - clampf(c.stats.get_stat(&"res_control") / 100.0, 0.0, 0.8)
	var entry: Dictionary = c.statuses.get(id, {"time": 0.0, "potency": 0.0, "acc": 0.0})
	entry.time = maxf(entry.time, time)
	if DOT_BONUS.has(id) and _ok(source):
		potency *= 1.0 + source.stats.get_stat(DOT_BONUS[id]) / 100.0
	if id == &"helado":
		entry.potency += potency
	elif DOT_BONUS.has(id) and _ok(source) and source.faction == Combatant.Faction.PLAYER:
		entry.potency = maxf(entry.potency, minf(entry.potency + potency, potency * DOT_STACKS))
	else:
		entry.potency = maxf(entry.potency, potency)
	entry.source = source
	entry.position = position
	c.statuses[id] = entry
	if is_new:
		c.status_added.emit(id)
	emit_event(&"status", source, c, time, d.dot_element, false, [id])
	if id == &"electrizado" or d.is_control:
		c.interrupted.emit()
	if id == &"helado" and entry.potency >= 100.0:
		c.remove_status(&"helado")
		apply_status(c, &"congelado", FROZEN_SECONDS, 0.0, source, position)
	return true

## Avanza estados, regeneración y temporizadores. Lo llama Combatant cada tick de física.
func tick(c: Combatant, delta: float) -> void:
	c.clock += delta
	c.dodge_time = maxf(0.0, c.dodge_time - delta)
	if c.dead:
		return
	for id: StringName in c.statuses.keys():
		if not c.statuses.has(id):
			continue
		var e: Dictionary = c.statuses[id]
		var d := Database.get_def(&"status", id) as StatusDefinition
		var step := minf(delta, e.time)
		e.time -= delta
		if d.tick > 0.0:
			e.acc += step
			while e.acc >= d.tick - 0.0001 and not c.dead:
				e.acc -= d.tick
				if id == &"regeneracion":
					c.heal(e.potency * d.tick)
					continue
				var h := HitInfo.make(e.source if _ok(e.source) else null, e.potency * d.tick, d.dot_element if d.dot_element else &"fisico", [&"dot", id])
				h.can_crit = false
				h.blockable = false
				h.dodgeable = false
				h.origin_spell = e.get("origin", &"")
				c.receive(h)
				if id == &"quemado":
					_spread_fire(c, e)
			if c.dead:
				return
		if id == &"helado":
			e.potency -= CHILL_DECAY * delta
		if e.time <= 0.0001 or (id == &"helado" and e.potency <= 0.0):
			c.remove_status(id)
	if c.health > c.max_health(): # se fue un estado o un bono que subía el máximo
		c.health = c.max_health()
		c.health_changed.emit(c.health, c.health)
	c.mana = minf(c.mana, c.max_mana())
	var vr := c.stats.get_stat(&"vida_regen")
	if c.faction == Combatant.Faction.PLAYER and c.clock - c.last_hurt >= Formulas.REST_HEAL_DELAY:
		vr += c.max_health() / Formulas.REST_HEAL_SECONDS
	if vr > 0.0 and c.health < c.max_health():
		c.health = minf(c.max_health(), c.health + vr * delta)
		c.health_changed.emit(c.health, c.max_health())
	var mana_ready := c.clock - c.last_mana_spend >= Formulas.REGEN_DELAY
	var stamina_ready := c.clock - c.last_stamina_spend >= Formulas.REGEN_DELAY and not c.blocking
	if mana_ready or stamina_ready:
		var mm := c.max_mana()
		var sm := c.max_stamina()
		if (mana_ready and c.mana < mm) or (stamina_ready and c.stamina < sm):
			if mana_ready:
				c.mana = minf(mm, c.mana + mm * c.stats.get_stat(&"mana_regen") / 100.0 * delta)
			if stamina_ready:
				c.stamina = minf(sm, c.stamina + c.stats.get_stat(&"resistencia_regen") * delta)
			c.resources_changed.emit()

## El fuego salta una sola vez a un vecino.
func _spread_fire(c: Combatant, e: Dictionary) -> void:
	if e.get("spread", false) or rng.randf() > 0.15:
		return
	for other: Combatant in nearby(c, c.world_position(), 2.5):
		if not other.has_status(&"quemado"):
			e.spread = true
			if apply_status(other, &"quemado", e.time, e.potency * 0.5, e.source if _ok(e.source) else null):
				other.statuses[&"quemado"].spread = true
				other.statuses[&"quemado"].origin = e.get("origin", &"")
			return
