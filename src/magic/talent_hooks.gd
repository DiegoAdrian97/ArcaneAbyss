class_name TalentHooks
extends Node
## Lo que hacen los talentos de clase (flags `t_*`), todo en una tabla.
## `on`: cast (cambia la técnica antes de salir), hit (mi daño), taken (el que recibo), struck (acerté), kill, hurt (me pegaron).
## Condiciones: t técnicas · e efectos · el elementos · tag etiqueta del golpe · foe estados del rival (alguno) · mark proc del rival
## · low/high vida del rival · me_low vida mía · full recurso · proc ventana mía · shield · form · crit · cd enfriamiento interno.
## Acciones: dmg/cdr/shield_pct/radius (%) · count · jumps · stealth_add · status [id, s, parte del daño] · less (%)
## · res/heal/barrier (% del máximo) · cut (s de recarga) · stealth (s) · buff [stat, valor, s] · wave [radio, potencia] (+ wave_status).

const HOOKS := {
	# Guerrero
	&"t_acero_baluarte": {"on": "taken", "proc": &"guardia", "less": 12.0},
	&"t_acero_frenesi": {"on": "struck", "t": ["slash"], "crit": true, "res": 5.0, "cd": 1.0},
	&"t_acero_postura": {"on": "hit", "mark": &"abierto", "dmg": 30.0},
	&"t_acero_onda": {"on": "kill", "wave": [4.0, 1.0]},
	&"t_berserker_herida": {"on": "cast", "t": ["slash"], "status": [&"sangrado", 4.0, 0.15]},
	&"t_berserker_aplasta": {"on": "cast", "t": ["quake", "stun"], "dmg": 20.0},
	&"t_berserker_sed": {"on": "kill", "res": 15.0, "heal": 4.0},
	&"t_berserker_borde": {"on": "cast", "me_low": 50.0, "dmg": 25.0},
	&"t_berserker_molino": {"on": "struck", "t": ["ring"], "heal": 1.5, "cd": 0.4},
	&"t_berserker_desata": {"on": "cast", "full": 90.0, "dmg": 35.0, "cdr": 30.0},
	&"t_centinela_muro": {"on": "cast", "t": ["guard"], "shield_pct": 30.0},
	&"t_centinela_contra": {"on": "hurt", "proc": &"guardia", "buff": [&"dano_total_pct", 20.0, 4.0], "cd": 1.0},
	&"t_centinela_firme": {"on": "taken", "shield": true, "less": 12.0},
	&"t_centinela_grito": {"on": "cast", "t": ["quake"], "barrier": 6.0},
	&"t_centinela_pomo": {"on": "hit", "foe": [&"aturdido"], "dmg": 25.0},
	&"t_centinela_nopasan": {"on": "hurt", "me_low": 35.0, "barrier": 30.0, "cd": 30.0},
	# Asesino
	&"t_filo_vital": {"on": "hit", "mark": &"vital", "dmg": 20.0},
	&"t_filo_sigilo": {"on": "cast", "proc": &"velo_ninja", "dmg": 25.0},
	&"t_filo_cobro": {"on": "kill", "res": 20.0, "cut": 1.0},
	&"t_filo_deguello": {"on": "cast", "t": ["execute"], "cdr": 35.0},
	&"t_filo_rebote": {"on": "cast", "t": ["ricochet"], "jumps": 2},
	&"t_filo_contrato": {"on": "kill", "stealth": 1.5, "buff": [&"critico_dano", 40.0, 6.0]},
	&"t_destripador_abre": {"on": "cast", "t": ["ricochet", "fang"], "status": [&"sangrado", 4.0, 0.15]},
	&"t_destripador_remata": {"on": "hit", "low": 35.0, "dmg": 25.0},
	&"t_destripador_olor": {"on": "struck", "foe": [&"sangrado"], "res": 4.0, "cd": 1.0},
	&"t_destripador_festin": {"on": "kill", "heal": 8.0},
	&"t_destripador_corre": {"on": "kill", "foe": [&"sangrado"], "wave": [4.0, 1.0], "wave_status": &"sangrado"},
	&"t_destripador_carne": {"on": "hit", "foe": [&"sangrado"], "dmg": 20.0},
	&"t_alquimia_untado": {"on": "cast", "t": ["cut"], "status": [&"envenenado", 5.0, 0.14]},
	&"t_alquimia_conc": {"on": "hit", "foe": [&"envenenado"], "dmg": 20.0},
	&"t_alquimia_debil": {"on": "taken", "foe": [&"envenenado"], "less": 15.0},
	&"t_alquimia_nube": {"on": "kill", "foe": [&"envenenado"], "wave": [4.0, 0.6], "wave_status": &"envenenado"},
	&"t_alquimia_destila": {"on": "struck", "t": ["toxin"], "cut": 0.5, "cd": 1.0},
	&"t_alquimia_peste": {"on": "cast", "t": ["toxin"], "count": 1},
	# Ninja
	&"t_senda_abanico": {"on": "cast", "t": ["star"], "count": 1},
	&"t_senda_carga": {"on": "cast", "t": ["bomb"], "dmg": 20.0, "radius": 20.0},
	&"t_senda_trampa": {"on": "cast", "t": ["trap"], "dmg": 30.0, "radius": 25.0},
	&"t_senda_ki": {"on": "struck", "t": ["star"], "crit": true, "res": 6.0, "cd": 0.5},
	&"t_senda_emboscada": {"on": "cast", "t": ["ambush"], "proc": &"velo_ninja", "cdr": 40.0},
	&"t_senda_camino": {"on": "cast", "full": 60.0, "dmg": 25.0},
	&"t_sombra_humo": {"on": "cast", "t": ["veil"], "stealth_add": 1.5},
	&"t_sombra_limpio": {"on": "hit", "high": 85.0, "dmg": 20.0},
	&"t_sombra_atras": {"on": "cast", "t": ["ambush"], "proc": &"velo_ninja", "dmg": 30.0},
	&"t_sombra_apaga": {"on": "kill", "stealth": 1.5, "cd": 6.0},
	&"t_sombra_aliento": {"on": "cast", "t": ["veil"], "barrier": 10.0},
	&"t_sombra_ultima": {"on": "hit", "low": 30.0, "dmg": 35.0},
	&"t_ilusion_puas": {"on": "cast", "t": ["veil"], "wave": [5.0, 1.2]},
	&"t_ilusion_abrigo": {"on": "cast", "t": ["veil"], "barrier": 12.0},
	&"t_ilusion_distrae": {"on": "hit", "foe": [&"aturdido"], "dmg": 30.0},
	&"t_ilusion_ciega": {"on": "cast", "t": ["bomb", "trap"], "status": [&"aturdido", 0.8, 0.0]},
	&"t_ilusion_ileso": {"on": "hurt", "me_low": 40.0, "stealth": 2.0, "res": 20.0, "cd": 20.0},
	&"t_ilusion_teatro": {"on": "cast", "t": ["star", "ambush"], "status": [&"aturdido", 0.5, 0.0]},
	# Mentalista
	&"t_mente_aguja": {"on": "cast", "t": ["pulse"], "dmg": 20.0},
	&"t_mente_eco": {"on": "cast", "t": ["echo"], "dmg": 10.0, "radius": 30.0},
	&"t_mente_despeja": {"on": "kill", "res": 15.0, "cut": 1.0},
	&"t_mente_coraza": {"on": "cast", "t": ["mindguard"], "shield_pct": 35.0},
	&"t_mente_colapso": {"on": "cast", "t": ["collapse"], "dmg": 20.0, "radius": 25.0},
	&"t_mente_hierro": {"on": "cast", "full": 70.0, "dmg": 25.0},
	&"t_dominio_miedo": {"on": "hit", "mark": &"fractura_mental", "dmg": 20.0},
	&"t_dominio_blanco": {"on": "cast", "e": ["illusion"], "status": [&"aturdido", 0.8, 0.0]},
	&"t_dominio_obedece": {"on": "hit", "tag": &"dominio", "dmg": 50.0},
	&"t_dominio_come": {"on": "struck", "e": ["illusion"], "res": 6.0, "cd": 1.0},
	&"t_dominio_contagio": {"on": "kill", "mark": &"fractura_mental", "wave": [5.0, 0.4], "wave_status": &"aturdido"},
	&"t_dominio_titere": {"on": "taken", "foe": [&"aturdido"], "less": 25.0},
	&"t_grav_orbita": {"on": "cast", "e": ["lift"], "cdr": 20.0},
	&"t_grav_impacto": {"on": "cast", "e": ["push", "pull"], "dmg": 20.0},
	# Druida
	&"t_raiz_semilla": {"on": "cast", "t": ["seed"], "status": [&"sangrado", 4.0, 0.15]},
	&"t_raiz_zarzal": {"on": "cast", "t": ["grove"], "dmg": 15.0, "radius": 25.0},
	&"t_raiz_forma": {"on": "cast", "form": true, "dmg": 30.0},
	&"t_raiz_robada": {"on": "struck", "t": ["seed"], "res": 4.0, "cd": 1.0},
	&"t_raiz_rugido": {"on": "cast", "t": ["roar"], "status": [&"aturdido", 1.0, 0.0]},
	&"t_raiz_madre": {"on": "hit", "foe": [&"sangrado", &"helado", &"aturdido"], "dmg": 25.0},
	&"t_savia_cura": {"on": "cast", "t": ["bloom"], "heal": 8.0},
	&"t_savia_flor": {"on": "cast", "t": ["bloom"], "barrier": 12.0},
	&"t_savia_vuelve": {"on": "cast", "t": ["bloom"], "res": 8.0},
	&"t_savia_arboleda": {"on": "cast", "t": ["grove"], "heal": 6.0},
	&"t_savia_buena": {"on": "struck", "t": ["seed"], "heal": 1.5, "cd": 1.0},
	&"t_savia_primavera": {"on": "cast", "t": ["bloom"], "cdr": 30.0, "buff": [&"dano_total_pct", 20.0, 6.0]},
	&"t_corteza_gruesa": {"on": "cast", "t": ["bark"], "shield_pct": 30.0},
	&"t_corteza_brote": {"on": "cast", "t": ["bark"], "heal": 8.0},
	&"t_corteza_firme": {"on": "taken", "shield": true, "less": 12.0},
	&"t_corteza_grito": {"on": "cast", "t": ["roar"], "barrier": 10.0},
	&"t_corteza_oso": {"on": "taken", "form": true, "less": 15.0},
	&"t_corteza_arbol": {"on": "hurt", "me_low": 35.0, "barrier": 30.0, "cd": 30.0},
	# Arcano
	&"t_arcana_erudito": {"on": "cast", "proc": &"exceso", "dmg": 15.0},
	&"t_arcana_guardian": {"on": "cast", "t": ["ward"], "shield_pct": 20.0},
	&"t_piro_art": {"on": "cast", "t": ["orb"], "el": [&"fuego"], "dmg": 15.0},
	&"t_piro_agr": {"on": "cast", "t": ["nova"], "el": [&"fuego"], "status": [&"quemado", 4.0, 0.12]},
	&"t_crio_vent": {"on": "cast", "t": ["nova"], "el": [&"hielo"], "radius": 20.0},
	&"t_crio_lanza": {"on": "hit", "foe": [&"helado", &"congelado"], "dmg": 12.0},
	&"t_elec_ram": {"on": "struck", "el": [&"electricidad"], "crit": true, "res": 3.0, "cd": 0.5},
	&"t_elec_vol": {"on": "cast", "t": ["chain"], "el": [&"electricidad"], "cdr": 15.0},
}

var caster: SpellCaster

static func make(owner_caster: SpellCaster) -> TalentHooks:
	var h := TalentHooks.new()
	h.name = "Talentos"
	h.caster = owner_caster
	return h

func _ready() -> void:
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.actor_died.connect(_on_died)
	TalentService.refund_foreign.call_deferred()

static func _mine(c: Variant, on: String) -> Array:
	var out: Array = []
	if not is_instance_valid(c) or c.faction != Combatant.Faction.PLAYER:
		return out
	for f: StringName in HOOKS:
		if HOOKS[f].on == on and c.stats.has_flag(f):
			out.append(f)
	return out

## ¿Se cumplen las condiciones? `foe` puede ser null (al lanzar), `spec` null (golpe de arma).
static func matches(r: Dictionary, me: Combatant, spec: SpellSpec, foe: Combatant = null, hit: HitInfo = null, crit := false) -> bool:
	if (r.has("t") or r.has("e") or r.has("el")) and spec == null:
		return false
	if r.has("t") and spec.technique not in r.t:
		return false
	if r.has("e") and spec.effect not in r.e:
		return false
	if r.has("el") and spec.element not in r.el:
		return false
	if r.has("tag") and (hit == null or not hit.tags.has(r.tag)):
		return false
	if r.has("crit") and not crit:
		return false
	if r.has("foe") and (foe == null or not (r.foe as Array).any(func(id: StringName) -> bool: return foe.has_status(id))):
		return false
	if r.has("mark") and (foe == null or foe.clock >= foe.procs.get(r.mark, 0.0)):
		return false
	if r.has("low") and (foe == null or foe.health >= foe.max_health() * r.low / 100.0):
		return false
	if r.has("high") and (foe == null or foe.health <= foe.max_health() * r.high / 100.0):
		return false
	if r.has("me_low") and me.health >= me.max_health() * r.me_low / 100.0:
		return false
	if r.has("full") and me.mana < me.max_mana() * r.full / 100.0:
		return false
	if r.has("proc") and me.clock >= me.procs.get(r.proc, 0.0):
		return false
	if r.has("shield") and me.shield <= 0.0:
		return false
	if r.has("form"):
		var p := me.body() as Player
		if p == null or p.discipline == null or String(p.discipline.get(&"form")) == "":
			return false
	return true

static func _cool(me: Combatant, flag: StringName) -> bool:
	var r: Dictionary = HOOKS[flag]
	if not r.has("cd"):
		return true
	var key := StringName("tal_" + flag)
	if me.clock < me.procs.get(key, 0.0):
		return false
	me.procs[key] = me.clock + r.cd
	return true

## Multiplicador del daño del jugador (lo llama CombatResolver).
static func boost(source: Combatant, target: Combatant, hit: HitInfo) -> float:
	var m := 1.0
	for f: StringName in _mine(source, "hit"):
		if matches(HOOKS[f], source, hit.spell, target, hit):
			m *= 1.0 + HOOKS[f].dmg / 100.0
	return m

## Daño que recibe el jugador después de sus talentos (lo llama CombatResolver).
static func taken(source: Combatant, target: Combatant, hit: HitInfo, amount: float) -> float:
	for f: StringName in _mine(target, "taken"):
		if matches(HOOKS[f], target, null, source, hit):
			amount *= 1.0 - HOOKS[f].less / 100.0
	return amount

## Números de la técnica que cambian con un flag. Sin efectos: también lo usa la pantalla para el antes y después.
static func shape(flag: StringName, s: SpellSpec) -> void:
	var r: Dictionary = HOOKS[flag]
	s.damage *= 1.0 + float(r.get("dmg", 0.0)) / 100.0
	s.cooldown *= 1.0 - float(r.get("cdr", 0.0)) / 100.0
	s.shield *= 1.0 + float(r.get("shield_pct", 0.0)) / 100.0
	s.radius *= 1.0 + float(r.get("radius", 0.0)) / 100.0
	s.count += int(r.get("count", 0))
	s.jumps += int(r.get("jumps", 0))
	if s.stealth > 0.0:
		s.stealth += float(r.get("stealth_add", 0.0))
	if r.has("status"):
		var st: Array = r.status
		s.statuses.append({"id": st[0], "seconds": st[1], "potency": maxf(1.0, s.damage * st[2])})

## Antes de que salga la técnica (lo llama SpellCaster.cast).
static func prepare(s: SpellSpec, from: SpellCaster) -> void:
	var me := from.combatant
	if s.role == "" or s.basic:
		return
	for f: StringName in _mine(me, "cast"):
		if matches(HOOKS[f], me, s) and _cool(me, f):
			shape(f, s)
			_act(f, from, s)

## Lo que pasa además de cambiar números.
static func _act(flag: StringName, from: SpellCaster, spec: SpellSpec = null, foe: Combatant = null) -> void:
	var r: Dictionary = HOOKS[flag]
	var me := from.combatant
	if r.has("res"):
		me.restore_mana(me.max_mana() * r.res / 100.0)
	if r.has("heal"):
		me.heal(me.max_health() * r.heal / 100.0)
	if r.has("barrier"):
		me.add_shield(maxf(0.0, me.max_health() * r.barrier / 100.0 - me.shield))
	if r.has("cut"):
		for k: StringName in from.cooldowns:
			from.cooldowns[k] = maxf(0.01, from.cooldowns[k] - r.cut)
	if r.has("stealth"):
		me.procs[&"velo_ninja"] = maxf(me.procs.get(&"velo_ninja", 0.0), me.clock + r.stealth)
	if r.has("buff"):
		GameSession.add_buff(flag, {r.buff[0]: r.buff[1]}, r.buff[2], "Talento", 1)
	if r.has("wave"):
		_wave(r, me, foe)

static func _wave(r: Dictionary, me: Combatant, dead_foe: Combatant) -> void:
	var at := dead_foe.world_position() if dead_foe else me.world_position()
	var amount := MagicUtil.power(me) * float(r.wave[1])
	SpellVfx.gear_burst(&"fisico", at + Vector3.UP * 0.3, r.wave[0])
	for c: Combatant in MagicUtil.hostiles(me.faction, at, r.wave[0]).slice(0, 8):
		if c == dead_foe:
			continue
		var h := HitInfo.make(me, amount, &"fisico", [&"reflejo"])
		h.can_crit = false
		h.blockable = false
		h.dodgeable = false
		c.receive(h)
		var id: StringName = r.get("wave_status", &"")
		if id != &"" and not c.dead:
			c.apply_status(id, 3.0, amount * 0.15 if id != &"aturdido" else 0.0, me)

func _react(on: String, spec: SpellSpec, foe: Combatant, hit: HitInfo, crit := false) -> void:
	var me := caster.combatant
	for f: StringName in _mine(me, on):
		if matches(HOOKS[f], me, spec, foe, hit, crit) and _cool(me, f):
			_act(f, caster, spec, foe if on == "kill" else null)

func _on_damaged(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	var me := caster.combatant
	if me == null or me.dead or hit.tags.has(&"dot"):
		return
	if target == me:
		if result.final + result.absorbed > 0.0 and not result.killed:
			_react("hurt", null, hit.source if is_instance_valid(hit.source) else null, hit)
	elif is_instance_valid(hit.source) and hit.source == me and result.final > 0.0 and not hit.tags.has(&"reflejo"):
		_react("struck", hit.spell, target, hit, result.crit)

func _on_died(target: Combatant, hit: HitInfo) -> void:
	var me := caster.combatant
	if me and not me.dead and target != me and is_instance_valid(hit.source) and hit.source == me \
			and MagicUtil.hostile(me.faction, target.faction):
		_react("kill", hit.spell, target, hit)
