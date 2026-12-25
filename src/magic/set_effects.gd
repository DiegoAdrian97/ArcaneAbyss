class_name SetEffects
extends Node
## Lo que hacen los conjuntos puestos, por flag `cj_*` (data/collection/*.tres). Sirve igual para espada, arco, bastón y hechizos.
## Los golpes que nacen de acá llevan la etiqueta `reflejo`: no vuelven a disparar efectos de golpe, pero si matan sí cuentan.

const P := {
	&"cj_veneno_2": {"parte": 0.45, "seg": 5.0},
	&"cj_veneno_4": {"radio": 4.0, "poder": 0.6, "veneno": 0.9},
	&"cj_veneno_6": {"golpes": 5, "extra": 1.6},
	&"cj_fuego_2": {"parte": 0.3, "seg": 4.0},
	&"cj_fuego_4": {"cada": 4, "radio": 3.2, "poder": 0.9},
	&"cj_fuego_6": {"radio": 4.0, "poder": 0.8, "por": 5.0, "max": 8, "seg": 8.0},
	&"cj_hielo_2": {"frio": 28.0, "seg": 4.0},
	&"cj_hielo_4": {"radio": 4.0, "poder": 0.6, "frio": 40.0, "cd": 0.4},
	&"cj_hielo_6": {"mana": 12.0, "escudo": 8.0},
	&"cj_rayo_4": {"a": 3, "radio": 7.0, "parte": 1.0},
	&"cj_rayo_6": {"metros": 18.0, "radio": 3.5, "poder": 3.5, "aturde": 0.6},
	&"cj_sangre_2": {"parte": 0.4, "seg": 5.0},
	&"cj_sangre_4": {"extra": 0.5, "vida": 4.0, "cd": 0.5},
	&"cj_sangre_6": {"por": 5.0, "vel": 3.0, "max": 8, "seg": 7.0},
	&"cj_zarza_2": {"parte": 0.6},
	&"cj_zarza_4": {"radio": 4.0, "poder": 1.2, "cd": 1.0},
	&"cj_zarza_6": {"radio": 6.0, "veces": 2.0, "cada": 8.0},
	&"cj_anima_2": {"seg": 5.0},
	&"cj_anima_6": {"por": 8.0, "radio": 3.5, "poder": 1.2},
	&"cj_color_4": {"seg": 8.0, "por": 10.0, "max": 5},
	&"cj_color_6": {"con": 4, "radio": 3.5, "poder": 2.5, "cd": 4.0},
}
## Un mismo enemigo no dispara dos veces lo mismo antes de esto: un rayo sostenido pega cinco veces por segundo.
const GAP := 0.2
const SETS := "res://src/magic/sets/%s.gd"
## Los bonos que juntan cargas se van con las piezas que los dan.
const STACKING := {&"cj_brasa": &"cj_fuego_6", &"cj_frenesi": &"cj_sangre_6", &"cj_prisma": &"cj_color_4"}
const STEADY: Array[StringName] = [&"cj_coro", &"cj_carga", &"cj_rencor", &"cj_lodo_viejo_6", &"cj_la_sed_4", &"cj_penitente_2",
	&"cj_rey_quieto_4", &"cj_muda_serpiente_6", &"cj_yunque_martillo_4", &"cj_corona_nadie_4", &"cj_espejo_roto_4"] ## Duran mientras se cumpla la condición: el HUD no les cuenta segundos.
const BURN_STACKS := 5.0
const RIPPLE := 0.12 ## Las explosiones en cadena salen una detrás de otra.

var caster: SpellCaster
var powers: Dictionary[StringName, SetPower] = {} ## conjuntos con archivo propio en sets/ y dos piezas o más
var _last: Dictionary[int, float] = {}
var _iced: Dictionary[int, float] = {} ## enemigo -> cuándo estalló en esquirlas
var _on_poisoned: Dictionary[int, int] = {}
var _count := 0
var _colors: Dictionary[StringName, float] = {}
var _charge := 0.0
var _grudge := 0.0
var _grudge_left := 0.0
var _last_pos := Vector3.INF
var _tick := 0.0
var _animas: Dictionary[int, Vector3] = {} ## ánima viva (id de instancia) -> dónde estaba
## [{at, wait, element, radius, amount, statuses}]
var _queue: Array[Dictionary] = []

func setup(owner_caster: SpellCaster) -> void:
	caster = owner_caster

func _ready() -> void:
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.actor_died.connect(_on_died)
	EventBus.combat_event.connect(_on_event)
	EventBus.spell_cast.connect(_on_cast)
	EventBus.equipment_changed.connect(func(_slot: StringName) -> void: refresh())
	EventBus.region_entered.connect(func(_id: StringName) -> void: drop_all())
	if caster.get_parent() and caster.get_parent().has_signal(&"dodged"):
		caster.get_parent().connect(&"dodged", on_dodge)
	refresh()

var leaving := false ## se está yendo del árbol

func _exit_tree() -> void:
	leaving = true
	drop_all()

## Crea o apaga los poderes según las piezas puestas.
func refresh() -> void:
	var c := _c
	if c == null or c.faction != Combatant.Faction.PLAYER or GameSession.character == null:
		return
	var worn := CharacterStats.worn_ids(GameSession.character)
	var want: Dictionary[StringName, int] = {}
	if not c.dead and not worn.is_empty():
		for col: CollectionDefinition in Database.all(&"collection"):
			var n := 0
			for piece: StringName in col.pieces:
				n += int(worn.has(piece))
			if col.gear and n >= 2 and ResourceLoader.exists(SETS % col.id):
				want[col.id] = n
	for id: StringName in powers.keys():
		if want.get(id, 0) != powers[id].n:
			powers[id].off()
			powers.erase(id)
	for id: StringName in want:
		if not powers.has(id):
			var p: SetPower = (load(SETS % id) as GDScript).new()
			p.fx = self
			p.me = c
			p.n = want[id]
			powers[id] = p
	c.gear = self if not powers.is_empty() else null

func drop_all() -> void:
	for p: SetPower in powers.values():
		p.off()
	powers.clear()
	_queue.clear()

# ---------------- Lo que pregunta el combate ----------------

func boost(target: Combatant, hit: HitInfo) -> float:
	var m := 1.0
	for p: SetPower in powers.values():
		m *= p.boost(target, hit)
	return m

func taken(hit: HitInfo, amount: float) -> float:
	for p: SetPower in powers.values():
		amount = p.taken(hit, amount)
	return amount

func last_stand() -> bool:
	for p: SetPower in powers.values():
		if p.last_stand():
			return true
	return false

func overheal(amount: float) -> void:
	for p: SetPower in powers.values():
		p.overheal(amount)

func prepare(spec: SpellSpec) -> void:
	for p: SetPower in powers.values():
		p.prepare(spec)

func can_pay_blood() -> bool:
	return powers.values().any(func(p: SetPower) -> bool: return p.can_pay_blood())

func bleed(cost: float) -> bool:
	return powers.values().any(func(p: SetPower) -> bool: return p.bleed(cost))

func pay_blood(spec: SpellSpec, cost: float) -> SpellSpec:
	for p: SetPower in powers.values():
		spec = p.pay_blood(spec, cost)
	return spec

# ---------------- Reenvío ----------------

func _on_cast(spec: SpellSpec, who: Combatant) -> void:
	if who == _c:
		for p: SetPower in powers.values():
			p.cast(spec)

func on_dodge() -> void:
	for p: SetPower in powers.values():
		p.dodge()

var _c: Combatant:
	get:
		return caster.combatant if caster else null

func has(flag: StringName) -> bool:
	return _c.stats.has_flag(flag)

func _p(flag: StringName, key: String) -> float:
	return float(P[flag][key])

func cool(key: StringName, seconds: float) -> bool:
	if _c.clock < _c.procs.get(key, 0.0):
		return false
	_c.procs[key] = _c.clock + seconds
	return true

## Lo que pega el personaje, sea de espada o de magia: los efectos sirven a los dos.
func power() -> float:
	var s := _c.stats
	return maxf(MagicUtil.power(_c), s.get_stat(&"dano_arma") * (1.0 + s.get_stat(&"dano_arma_pct") / 100.0)) * (1.0 + s.get_stat(&"dano_total_pct") / 100.0)

# ---------------- Pegar ----------------

func _on_damaged(target: Combatant, hit: HitInfo, r: HitResult) -> void:
	var c := _c
	if c == null or c.faction != Combatant.Faction.PLAYER:
		return
	if target == c:
		_hurt(hit, r)
		if not c.dead and not hit.tags.has(&"reflejo"):
			for p: SetPower in powers.values():
				p.hurt(hit, r)
		return
	if target.faction != Combatant.Faction.ENEMY or not is_instance_valid(hit.source) or hit.source != c or r.final <= 0.0 or hit.tags.has(&"dot") or hit.tags.has(&"reflejo"):
		return
	SpellEffects.watch(target) # lo que deje el equipo también se ve, aunque el golpe sea de espada
	if has(&"cj_color_4") and SpellFactory.ELEMENTS.has(hit.element) and hit.tags.has(&"hechizo"):
		_prism(hit.element, target)
	for p: SetPower in powers.values():
		p.raw_hit(target, hit, r)
	if c.clock - _last.get(target.uid, -10.0) < GAP:
		return
	_last[target.uid] = c.clock
	var dmg := r.final
	var alive := not r.killed
	if has(&"cj_veneno_6") and alive and target.has_status(&"envenenado"):
		_on_poisoned[target.uid] = _on_poisoned.get(target.uid, 0) + 1
		if _on_poisoned[target.uid] >= int(_p(&"cj_veneno_6", "golpes")):
			_on_poisoned.erase(target.uid)
			_cash_poison(target)
	if alive and not target.dead:
		if has(&"cj_veneno_2"):
			target.apply_status(&"envenenado", _p(&"cj_veneno_2", "seg"), dmg * _p(&"cj_veneno_2", "parte") / _p(&"cj_veneno_2", "seg"), c)
		if has(&"cj_fuego_2"):
			# Se suma a la quemadura que ya tenga (la de la runa de fuego incluida), hasta cinco golpes.
			var burn := dmg * _p(&"cj_fuego_2", "parte") / _p(&"cj_fuego_2", "seg")
			var had: float = target.statuses[&"quemado"].potency if target.has_status(&"quemado") else 0.0
			target.apply_status(&"quemado", _p(&"cj_fuego_2", "seg"), minf(had + burn, maxf(had, burn * BURN_STACKS)), c)
		if has(&"cj_hielo_2") and not target.has_status(&"congelado"):
			target.apply_status(&"helado", _p(&"cj_hielo_2", "seg"), _p(&"cj_hielo_2", "frio"), c)
		if has(&"cj_anima_2"):
			target.apply_status(&"maldito", _p(&"cj_anima_2", "seg"), 0.0, c)
		if has(&"cj_sangre_4") and target.has_status(&"sangrado") and (r.crit or hit.tags.has(&"pesado")):
			if cool(&"cj_sangre_4", _p(&"cj_sangre_4", "cd")): # la cura no se multiplica por los que toque un mismo tajo
				c.heal(c.max_health() * _p(&"cj_sangre_4", "vida") / 100.0)
			strike(target, dmg * _p(&"cj_sangre_4", "extra"), &"fisico_dot")
			SpellVfx.gear_burst(&"sangre", target.aim_point(), 1.2)
		if has(&"cj_sangre_2"):
			target.apply_status(&"sangrado", _p(&"cj_sangre_2", "seg"), dmg * _p(&"cj_sangre_2", "parte") / _p(&"cj_sangre_2", "seg"), c)
	if has(&"cj_hielo_4") and alive and target.has_status(&"congelado") and c.clock - _iced.get(target.uid, -10.0) >= _p(&"cj_hielo_4", "cd"):
		_iced[target.uid] = c.clock
		_ice(target.world_position())
	if has(&"cj_fuego_4"):
		_count += 1
		if _count % int(_p(&"cj_fuego_4", "cada")) == 0:
			blast(&"fuego", target.world_position(), _p(&"cj_fuego_4", "radio"), power() * _p(&"cj_fuego_4", "poder"))
	if has(&"cj_rayo_4") and r.crit:
		_fork(target, dmg * _p(&"cj_rayo_4", "parte"))
	if has(&"cj_rayo_6") and _charge >= _p(&"cj_rayo_6", "metros"):
		_charge = 0.0
		var at := target.world_position()
		SpellVfx.storm_strike(&"electricidad", at)
		blast(&"electricidad", at, _p(&"cj_rayo_6", "radio"), power() * _p(&"cj_rayo_6", "poder"),
			[{"id": &"aturdido", "seconds": _p(&"cj_rayo_6", "aturde"), "potency": 0.0}])
	for p: SetPower in powers.values():
		p.hit(target, hit, r)

## Todo el veneno que le quedaba, de una y con recargo.
func _cash_poison(target: Combatant) -> void:
	var e: Dictionary = target.statuses[&"envenenado"]
	var owed: float = e.potency * maxf(e.time, 1.0) * _p(&"cj_veneno_6", "extra")
	SpellVfx.gear_burst(&"veneno", target.aim_point(), 1.6)
	MagicUtil.sfx("impacto_oscuridad", target.world_position())
	# Sigue siendo veneno: ni escudos ni frente lo frenan. Se quita después, así si lo mata también deja la nube.
	strike(target, owed, &"veneno", [], [&"reflejo", &"dot"])
	if not target.dead:
		target.remove_status(&"envenenado")

func _fork(from: Combatant, amount: float) -> void:
	var left := int(_p(&"cj_rayo_4", "a"))
	var spec := look(&"electricidad")
	for f: Combatant in MagicUtil.hostiles(_c.faction, from.world_position(), _p(&"cj_rayo_4", "radio")):
		if f != from and left > 0:
			left -= 1
			SpellVfx.chain_arc(spec, from.aim_point(), f.aim_point())
			strike(f, amount, &"electricidad")

func _prism(element: StringName, target: Combatant) -> void:
	var c := _c
	_colors[element] = c.clock
	var n := mini(_colors.values().filter(func(t: float) -> bool: return c.clock - t <= _p(&"cj_color_4", "seg")).size(), int(_p(&"cj_color_4", "max")))
	GameSession.add_buff(&"cj_prisma", {&"dano_total_pct": _p(&"cj_color_4", "por") * n}, _p(&"cj_color_4", "seg"), "Prisma", n)
	if has(&"cj_color_6") and n >= int(_p(&"cj_color_6", "con")) and cool(&"cj_color_6", _p(&"cj_color_6", "cd")):
		var at := target.world_position()
		var spec := look(element)
		var rock := SpellVfx.meteor(spec)
		SpellVfx.effects_root().add_child(rock)
		var from := at + Vector3(2.5, 14.0, 2.5)
		rock.global_position = from
		var fall := rock.create_tween()
		fall.tween_property(rock, ^"global_position", at, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		fall.tween_callback(func() -> void: SpellVfx.release(rock))
		_queue.append({"at": at, "wait": 0.55, "element": element, "radius": _p(&"cj_color_6", "radio"), "amount": power() * _p(&"cj_color_6", "poder"), "statuses": []})

# ---------------- Matar ----------------

func _on_died(target: Combatant, hit: HitInfo) -> void:
	var c := _c
	if c == null or c.dead or c.faction != Combatant.Faction.PLAYER or not is_instance_valid(hit.source) or target.faction != Combatant.Faction.ENEMY:
		return
	var anima := hit.source.body() as SummonAlly # lo que matan tus ánimas también es tuyo
	if hit.source == c or (anima and anima.master == c):
		for p: SetPower in powers.values():
			p.kill(target, hit)
	if hit.source != c:
		return
	_last.erase(target.uid)
	_iced.erase(target.uid)
	_on_poisoned.erase(target.uid)
	var at := target.world_position()
	if has(&"cj_veneno_4") and target.has_status(&"envenenado"):
		var seconds := 5.0
		later(&"veneno", at, _p(&"cj_veneno_4", "radio"), power() * _p(&"cj_veneno_4", "poder"),
			[{"id": &"envenenado", "seconds": seconds, "potency": power() * _p(&"cj_veneno_4", "veneno") / seconds}])
	if has(&"cj_fuego_6") and target.has_status(&"quemado"):
		later(&"fuego", at, _p(&"cj_fuego_6", "radio"), power() * _p(&"cj_fuego_6", "poder"),
			[{"id": &"quemado", "seconds": 4.0, "potency": power() * 0.08}])
		stack(&"cj_brasa", "Brasa", int(_p(&"cj_fuego_6", "max")), _p(&"cj_fuego_6", "seg"), {&"dano_total_pct": _p(&"cj_fuego_6", "por")})
	if has(&"cj_hielo_4") and target.has_status(&"congelado"):
		_ice(at)
	if has(&"cj_sangre_6"):
		stack(&"cj_frenesi", "Frenesí", int(_p(&"cj_sangre_6", "max")), _p(&"cj_sangre_6", "seg"), {&"dano_total_pct": _p(&"cj_sangre_6", "por"),
			&"vel_ataque": _p(&"cj_sangre_6", "vel"), &"vel_lanzamiento": _p(&"cj_sangre_6", "vel")})

func stack(id: StringName, label: String, top: int, seconds: float, each: Dictionary) -> void:
	var n := mini(GameSession.buff_stacks(id) + 1, top)
	var bonus := {}
	for s: StringName in each:
		bonus[s] = each[s] * n
	GameSession.add_buff(id, bonus, seconds, label, n)

func _ice(at: Vector3) -> void:
	later(&"hielo", at, _p(&"cj_hielo_4", "radio"), power() * _p(&"cj_hielo_4", "poder"),
		[{"id": &"helado", "seconds": 4.0, "potency": _p(&"cj_hielo_4", "frio")}])

## Congelar a alguien, venga de donde venga.
func _on_event(e: Dictionary) -> void:
	var c := _c
	if c == null:
		return
	if e.dst == c.uid and e.type == "dodge":
		for p: SetPower in powers.values():
			p.evaded()
	elif e.dst == c.uid and e.type == "shield_break":
		for p: SetPower in powers.values():
			p.shield_broke(e.amount)
	if e.type != "status" or e.src != c.uid or not e.tags.has("congelado"):
		return
	if not powers.is_empty():
		for f: Node in MagicUtil.combatants():
			if (f as Combatant).uid == e.dst:
				for p: SetPower in powers.values():
					p.froze(f as Combatant)
	if not has(&"cj_hielo_6"):
		return
	c.restore_mana(c.max_mana() * _p(&"cj_hielo_6", "mana") / 100.0)
	var top := c.max_health() * _p(&"cj_hielo_6", "escudo") / 100.0
	if c.shield < top:
		c.add_shield(top - c.shield)

# ---------------- Recibir ----------------

func _hurt(hit: HitInfo, r: HitResult) -> void:
	var c := _c
	var taken := r.final + r.absorbed
	var foe: Combatant = hit.source if is_instance_valid(hit.source) and hit.source != c else null
	if hit.tags.has(&"reflejo") or c.dead:
		return
	if has(&"cj_zarza_2") and foe and taken > 0.0 and not hit.tags.has(&"dot"):
		strike(foe, taken * _p(&"cj_zarza_2", "parte"), &"fisico")
	if has(&"cj_zarza_4") and (r.blocked or r.parried) and cool(&"cj_zarza_4", _p(&"cj_zarza_4", "cd")):
		blast(&"fisico", c.world_position(), _p(&"cj_zarza_4", "radio"), power() * _p(&"cj_zarza_4", "poder"))
	if has(&"cj_zarza_6") and r.final > 0.0:
		if _grudge <= 0.0:
			_grudge_left = _p(&"cj_zarza_6", "cada")
		_grudge = minf(_grudge + r.final, c.max_health())

# ---------------- Golpes propios ----------------

func strike(target: Combatant, amount: float, element: StringName, statuses: Array = [], tags: Array[StringName] = [&"reflejo"]) -> void:
	var h := HitInfo.make(_c, amount, element, tags)
	h.can_crit = false
	h.blockable = false
	h.dodgeable = false
	h.statuses.assign(statuses)
	SpellEffects.watch(target)
	target.receive(h)

func look(element: StringName) -> SpellSpec:
	var s := SpellSpec.new()
	s.element = element
	s.form = &"area"
	s.modifier = &"explosion"
	s.tier = clampi(SpellFactory.tier_for(_c.level), 1, 3)
	return s

func blast(element: StringName, at: Vector3, radius: float, amount: float, statuses: Array = []) -> void:
	SpellVfx.gear_burst(&"zarza" if element == &"fisico" else element, at + Vector3.UP * 0.6, radius)
	MagicUtil.sfx("impacto_%s" % (element if SpellFactory.ELEMENTS.has(element) else (&"oscuridad" if element == &"veneno" else &"arcano")), at)
	var pct := _c.stats.get_stat(StringName("dano_%s_pct" % element)) / 100.0
	for f: Combatant in MagicUtil.hostiles(_c.faction, at, radius):
		strike(f, amount * (1.0 + pct), element, statuses)

func later(element: StringName, at: Vector3, radius: float, amount: float, statuses: Array = []) -> void:
	_queue.append({"at": at, "wait": RIPPLE, "element": element, "radius": radius, "amount": amount, "statuses": statuses})

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	var c := _c
	if c == null or c.faction != Combatant.Faction.PLAYER or c.body() == null:
		return
	for q: Dictionary in _queue.duplicate():
		q.wait -= delta
		if q.wait <= 0.0:
			_queue.erase(q)
			blast(q.element, q.at, q.radius, q.amount, q.statuses)
	if c.dead:
		_grudge = 0.0
		drop_all()
		return
	for p: SetPower in powers.values():
		p.step(delta)
	var pos := c.world_position()
	if has(&"cj_rayo_6"):
		var before := _charge
		_charge = minf(_charge + (0.0 if _last_pos == Vector3.INF else minf(pos.distance_to(_last_pos), 1.0)), _p(&"cj_rayo_6", "metros"))
		if _charge >= _p(&"cj_rayo_6", "metros") and before < _charge:
			SpellVfx.spark(c.aim_point(), &"electricidad", 1.4)
	_last_pos = pos
	if _grudge > 0.0:
		_grudge_left -= delta
		if _grudge_left <= 0.0 or _grudge >= c.max_health() * 0.99:
			var owed := _grudge * _p(&"cj_zarza_6", "veces")
			_grudge = 0.0
			if has(&"cj_zarza_6"):
				blast(&"fisico", pos, _p(&"cj_zarza_6", "radio"), owed)
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		refresh()
		_labels()

## Cada medio segundo: ánimas vivas, y las cargas que se ven en el HUD.
func _labels() -> void:
	var c := _c
	for id: StringName in STACKING:
		if GameSession.buffs.has(id) and not has(STACKING[id]):
			GameSession.buffs[id].left = 0.0
	if has(&"cj_anima_6"):
		var now: Dictionary[int, Vector3] = {}
		for a: SummonAlly in SummonAlly.of(c):
			if not a.is_decoy:
				now[a.get_instance_id()] = a.global_position
		for id: int in _animas:
			if not now.has(id): # se fue: estalla donde se la vio
				later(&"oscuridad", _animas[id], _p(&"cj_anima_6", "radio"), power() * _p(&"cj_anima_6", "poder"))
		_animas = now
		if not now.is_empty():
			GameSession.add_buff(&"cj_coro", {&"dano_total_pct": _p(&"cj_anima_6", "por") * now.size()}, 1.2, "Coro", now.size())
	if has(&"cj_rayo_6") and _charge >= _p(&"cj_rayo_6", "metros"):
		GameSession.add_buff(&"cj_carga", {}, 1.2, "Cargado")
	if has(&"cj_zarza_6") and _grudge > 0.0:
		GameSession.add_buff(&"cj_rencor", {}, 1.2, "Rencor: %d" % roundi(_grudge))
