class_name LegendaryHooks
extends Node
## Efectos legendarios que cambian hechizos, por flag `leg_*`. Catálogo: docs/arq/06_ganchos_legendarios.md.
## `on` = momento en que se evalúa; los parámetros se pisan con el stat "<flag>_<param>".

const HOOKS := {
	&"leg_rayo_extra": {"on": &"ray", "cada": 3.0, "saltos": 1.0},
	&"leg_proyectiles_atraen": {"on": &"projectile", "radio": 4.0, "fuerza": 6.0},
	&"leg_proyectil_divide": {"on": &"projectile", "n": 3.0, "dano": 0.35},
	&"leg_perforante": {"on": &"projectile", "n": 2.0},
	&"leg_proyectil_gratis": {"on": &"cost", "cada": 4.0},
	&"leg_fuego_libre": {"on": &"cost", "vida": 35.0},
	&"leg_rotacion": {"on": &"spec", "por": 8.0, "max": 5.0},
	&"leg_fuego_hielo": {"on": &"spec", "bono": 35.0},
	&"leg_cadena_malditos": {"on": &"chain"},
	&"leg_explosion_mayor": {"on": &"blast", "radio_pct": 50.0},
	&"leg_nova_gemela": {"on": &"area", "dano": 0.5},
	&"leg_escudo_nova": {"on": &"cast", "radio": 4.0, "dano": 1.2},
	&"leg_zona_errante": {"on": &"area", "vel": 1.5},
	&"leg_nova_muerte": {"on": &"kill", "radio": 4.0, "dano": 0.8, "cd": 0.5},
	&"leg_singularidad": {"on": &"kill", "radio": 5.0, "fuerza": 9.0, "seg": 1.5, "cd": 4.0},
	&"leg_legion_inestable": {"on": &"summon", "extra": 1.0, "radio": 3.5, "dano": 1.5},
	&"leg_anima_critico": {"on": &"crit", "prob": 35.0, "cd": 2.0},
	&"leg_mana_critico": {"on": &"crit", "mana": 6.0},
	&"leg_senuelo": {"on": &"dodge", "seg": 3.0, "cd": 6.0},
	&"leg_parpadeo": {"on": &"dodge", "m": 5.0, "cd": 3.0},
	&"leg_estela_escarcha": {"on": &"tick", "cada": 1.6, "seg": 2.5},
	&"leg_espinas_quieto": {"on": &"tick", "espera": 1.5, "radio": 3.0, "dano": 0.4},
	&"leg_salvar_muerte": {"on": &"lethal", "vida": 30.0, "cd": 90.0},
	&"leg_reflejo_escudo": {"on": &"projectile_in"},
	&"leg_parada_llama": {"on": &"parry", "radio": 4.5, "dano": 2.0},
	&"leg_flechas_vuelven": {"on": &"arrow", "dano": 1.0},
	&"leg_tajo_ignio": {"on": &"melee", "cada": 3.0, "dano": 1.2},
	&"leg_mit_sobrecarga": {"on": &"spec", "bono": 60.0, "vida": 5.0},
	&"leg_mit_eco": {"on": &"spec", "recarga": 1.6},
	&"leg_mit_hambre": {"on": &"kill", "mana": 25.0, "costo": 1.6},
	&"leg_mit_invierno": {"on": &"spec", "frio": 30.0, "fuego": 50.0},
	&"leg_mit_legion": {"on": &"summon", "extra": 3.0, "bono": 50.0, "malus": 30.0},
}
## Un tajo que toca a varios cuenta una sola vez.
const SWING_GAP := 0.25

var caster: SpellCaster
var _count: Dictionary[StringName, int] = {}
var _elements: Array[StringName] = []
var _last_element: StringName
var _was_dodging := false
var _still := 0.0
var _thorns_t := 0.0
var _thorns: Node3D
var _last_pos := Vector3.INF
var _trail := 0.0
var _last_swing := -10.0
var _listening: Combatant

static func param(c: Combatant, flag: StringName, key: String) -> float:
	var v := c.stats.get_stat(StringName("%s_%s" % [flag, key]))
	return v if v != 0.0 else float(HOOKS[flag].get(key, 0.0))

## Los ganchos del lanzador dueño de este combatiente, o null.
static func of(c: Combatant) -> LegendaryHooks:
	var actor := c.get_parent() if is_instance_valid(c) else null
	if actor:
		for n: Node in actor.get_children():
			if n is SpellCaster:
				return (n as SpellCaster).hooks
	return null

func setup(owner_caster: SpellCaster) -> void:
	caster = owner_caster

func _ready() -> void:
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.actor_died.connect(_on_died)

var _c: Combatant:
	get:
		return caster.combatant if caster else null

func has(flag: StringName) -> bool:
	return _c != null and _c.stats.has_flag(flag)

func p(flag: StringName, key: String) -> float:
	return param(_c, flag, key)

## Enfriamiento interno por flag, guardado en el combatiente.
func _ready_proc(flag: StringName) -> bool:
	if _c.clock < _c.procs.get(flag, 0.0):
		return false
	_c.procs[flag] = _c.clock + p(flag, "cd")
	return true

func _every(flag: StringName) -> bool:
	_count[flag] = _count.get(flag, 0) + 1
	return _count[flag] % maxi(1, int(p(flag, "cada"))) == 0

# ---------------- Sobre el hechizo ----------------

func cost_of(spec: SpellSpec) -> float:
	var cost := spec.cost
	if has(&"leg_fuego_libre") and spec.element == &"fuego" and _c.health < _c.max_health() * p(&"leg_fuego_libre", "vida") / 100.0:
		return 0.0
	if has(&"leg_proyectil_gratis") and spec.form == &"proyectil" \
			and (_count.get(&"leg_proyectil_gratis", 0) + 1) % int(p(&"leg_proyectil_gratis", "cada")) == 0:
		return 0.0
	if has(&"leg_mit_hambre"):
		cost *= p(&"leg_mit_hambre", "costo")
	return cost

## Copia del hechizo con los bonos situacionales de este lanzamiento.
func modify(spec: SpellSpec) -> SpellSpec:
	var s := MagicUtil.copy_spec(spec)
	var m := 1.0
	if has(&"leg_proyectil_gratis") and s.form == &"proyectil":
		_count[&"leg_proyectil_gratis"] = _count.get(&"leg_proyectil_gratis", 0) + 1
	if has(&"leg_rotacion"):
		if _elements.has(s.element):
			_elements.clear()
		_elements.append(s.element)
		m *= 1.0 + p(&"leg_rotacion", "por") / 100.0 * minf(_elements.size() - 1, p(&"leg_rotacion", "max"))
	if has(&"leg_fuego_hielo"):
		if (s.element == &"fuego" and _last_element == &"hielo") or (s.element == &"hielo" and _last_element == &"fuego"):
			m *= 1.0 + p(&"leg_fuego_hielo", "bono") / 100.0
	_last_element = s.element
	if has(&"leg_mit_sobrecarga"):
		m *= 1.0 + p(&"leg_mit_sobrecarga", "bono") / 100.0
	if has(&"leg_mit_legion"):
		m *= 1.0 - p(&"leg_mit_legion", "malus") / 100.0
	if has(&"leg_mit_eco"):
		s.cooldown *= p(&"leg_mit_eco", "recarga")
	s.damage *= m
	return s

func on_cast(spec: SpellSpec) -> void:
	if has(&"leg_mit_sobrecarga") and not caster.free_mode:
		# La desventaja no puede matar.
		_c.health = maxf(1.0, _c.health - _c.max_health() * p(&"leg_mit_sobrecarga", "vida") / 100.0)
		_c.health_changed.emit(_c.health, _c.max_health())
	if spec.form == &"escudo" and has(&"leg_escudo_nova"):
		_nova(spec.element, _c.world_position(), p(&"leg_escudo_nova", "radio"), p(&"leg_escudo_nova", "dano"))

## Saltos extra para este rayo.
func ray_jumps() -> int:
	if has(&"leg_rayo_extra") and _every(&"leg_rayo_extra"):
		return int(p(&"leg_rayo_extra", "saltos"))
	return 0

func setup_projectile(proj: SpellProjectile) -> void:
	if has(&"leg_proyectiles_atraen"):
		proj.attract = p(&"leg_proyectiles_atraen", "radio")
		proj.attract_force = p(&"leg_proyectiles_atraen", "fuerza")
	if has(&"leg_proyectil_divide"):
		proj.split = int(p(&"leg_proyectil_divide", "n"))
		proj.split_mult = p(&"leg_proyectil_divide", "dano")
	if has(&"leg_perforante"):
		proj.pierce += int(p(&"leg_perforante", "n"))

func setup_area(area: SpellArea) -> void:
	if has(&"leg_zona_errante") and area.mode != &"wall" and area.mode != &"nova":
		area.wander = p(&"leg_zona_errante", "vel")

func on_crit(target: Combatant) -> void:
	if has(&"leg_mana_critico"):
		_c.mana = minf(_c.max_mana(), _c.mana + p(&"leg_mana_critico", "mana"))
		_c.resources_changed.emit()
	if has(&"leg_anima_critico") and CombatResolver.rng.randf() * 100.0 < p(&"leg_anima_critico", "prob") \
			and _ready_proc(&"leg_anima_critico"):
		SummonAlly.summon(_c, target.world_position())

# ---------------- Efectos propios ----------------

## Hechizo auxiliar (sin grimorio) con `mult` veces la potencia base.
func effect_spec(element: StringName, mult: float, form: StringName = &"area") -> SpellSpec:
	var s := SpellFactory.build(element if SpellFactory.ELEMENTS.has(element) else &"arcano", form, &"ninguno", _c)
	s.key = &""
	s.damage = MagicUtil.power(_c) * mult
	return s

func _nova(element: StringName, at: Vector3, radius: float, mult: float) -> void:
	var s := effect_spec(element, mult)
	SpellVfx.pulse(s, at, radius)
	SpellEffects.explosion(_c, _c.faction, s, at + Vector3.UP, radius, 1.0, [], {"tags": [&"reflejo"]})

func _on_died(target: Combatant, hit: HitInfo) -> void:
	var c := _c
	if c == null or c.dead or not is_instance_valid(hit.source) or hit.source != c or target == c:
		return
	var at := target.world_position()
	if has(&"leg_nova_muerte") and _ready_proc(&"leg_nova_muerte"):
		_nova(hit.element, at, p(&"leg_nova_muerte", "radio"), p(&"leg_nova_muerte", "dano"))
	if has(&"leg_singularidad") and _ready_proc(&"leg_singularidad"):
		SpellArea.singularity(c, effect_spec(&"gravedad", 0.2), at, p(&"leg_singularidad", "radio"),
			p(&"leg_singularidad", "fuerza"), p(&"leg_singularidad", "seg"))
	if has(&"leg_mit_hambre"):
		c.mana = minf(c.max_mana(), c.mana + p(&"leg_mit_hambre", "mana"))
		c.resources_changed.emit()
		SpellArea.singularity(c, effect_spec(&"gravedad", 0.2), at, 5.0, 8.0, 1.2)

func _on_damaged(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	var c := _c
	if c == null:
		return
	if target == c:
		if result.killed and has(&"leg_salvar_muerte") and _ready_proc(&"leg_salvar_muerte"):
			_save_from_death(result)
		if result.parried and has(&"leg_parada_llama"):
			_nova(&"fuego", c.world_position(), p(&"leg_parada_llama", "radio"), p(&"leg_parada_llama", "dano"))
		return
	if not is_instance_valid(hit.source) or hit.source != c:
		return
	if hit.tags.has(&"flecha") and not hit.tags.has(&"vuelta") and has(&"leg_flechas_vuelven"):
		var s := effect_spec(&"arcano", 0.0, &"proyectil")
		s.damage = hit.amount * p(&"leg_flechas_vuelven", "dano")
		var at := target.aim_point()
		var back := SpellProjectile.spawn(c, s, at, c.aim_point() - at, {"plain": true, "returning": true})
		back.pierce = 99
		back.life = 3.0
		back.hit_uids.append(target.uid)
	if hit.tags.has(&"melee") and has(&"leg_tajo_ignio") and c.clock - _last_swing >= SWING_GAP:
		_last_swing = c.clock
		if _every(&"leg_tajo_ignio"):
			var s := effect_spec(&"fuego", p(&"leg_tajo_ignio", "dano"), &"proyectil")
			s.range = 12.0
			var wave := SpellProjectile.spawn(c, s, c.aim_point(), target.aim_point() - c.aim_point(), {"plain": true})
			wave.pierce = 99

## La resolución todavía no procesó la muerte cuando se emite actor_damaged: se la cancela acá.
func _save_from_death(result: HitResult) -> void:
	var c := _c
	result.killed = false
	c.dead = false
	c.health = c.max_health() * p(&"leg_salvar_muerte", "vida") / 100.0
	c.health_changed.emit(c.health, c.max_health())
	SpellVfx.heal_burst(c.aim_point())
	_nova(&"arcano", c.world_position(), 5.0, 1.0)
	for f: Combatant in MagicUtil.hostiles(c.faction, c.world_position(), 6.0,c):
		MagicUtil.push(f, (f.world_position() - c.world_position()).normalized() * 3.0)
		f.apply_status(&"aturdido", 1.0, 0.0, c)

# ---------------- Esquiva y movimiento ----------------

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	var c := _c
	if c == null or c.dead or c.body() == null:
		return
	var dodging := c.dodge_time > 0.0
	if dodging and not _was_dodging:
		_on_dodge()
	_was_dodging = dodging
	var pos := c.world_position()
	var moved := 0.0 if _last_pos == Vector3.INF else pos.distance_to(_last_pos)
	_last_pos = pos
	_still = 0.0 if moved > 0.02 else _still + delta
	if has(&"leg_estela_escarcha"):
		_trail += minf(moved, 2.0)
		if _trail >= p(&"leg_estela_escarcha", "cada"):
			_trail = 0.0
			var s := effect_spec(&"hielo", 0.15)
			s.radius = 1.2
			var patch := SpellArea.puddle(c, s, pos)
			patch.radius = 1.2
			patch.mult = 1.0
			patch.left = p(&"leg_estela_escarcha", "seg")
	_thorns_step(delta)

func _thorns_step(delta: float) -> void:
	var active := has(&"leg_espinas_quieto") and _still >= p(&"leg_espinas_quieto", "espera")
	if not active:
		SpellVfx.release(_thorns)
		_thorns = null
		return
	var radius := p(&"leg_espinas_quieto", "radio")
	if not is_instance_valid(_thorns):
		_thorns = SpellVfx.aura(SpellVfx.color_of(&"arcano"), radius)
		_c.body().add_child(_thorns)
	_thorns_t -= delta
	if _thorns_t <= 0.0:
		_thorns_t = 0.5
		var s := effect_spec(&"arcano", p(&"leg_espinas_quieto", "dano"))
		s.statuses.clear()
		for f: Combatant in MagicUtil.hostiles(_c.faction, _c.world_position(), radius,_c):
			SpellEffects.hit(_c, s, f, 1.0, {"tags": [&"reflejo"], "knockback": 0.0})

func _on_dodge() -> void:
	var c := _c
	var from := c.world_position()
	if has(&"leg_senuelo") and _ready_proc(&"leg_senuelo"):
		SummonAlly.decoy(c, from, p(&"leg_senuelo", "seg"))
	if has(&"leg_parpadeo") and _ready_proc(&"leg_parpadeo"):
		var body := c.body()
		var dir := c.forward()
		if body is CharacterBody3D and Vector2(body.velocity.x, body.velocity.z).length() > 0.5:
			dir = Vector3(body.velocity.x, 0.0, body.velocity.z).normalized()
		var step_v := dir * p(&"leg_parpadeo", "m")
		if body is CharacterBody3D:
			(body as CharacterBody3D).move_and_collide(step_v)
		else:
			body.position += step_v
		SpellVfx.blink(from, c.world_position(), SpellVfx.color_of(&"arcano"))
