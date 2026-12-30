class_name SpellCaster
extends Node
## Lanzador de hechizos (jugador y enemigos). Hijo del actor, hermano de su Combatant.

signal cast_done(spec: SpellSpec)
signal ultimate_used(id: StringName)
signal ultimate_charge_changed(ratio: float)

const BASE_RECOVERY := 0.25
const DOUBLE_DELAY := 0.15
## Mantener la tecla carga el hechizo: el daño sube parejo hasta "mult" a los "hold" segundos. Los hitos suben el tope.
const OVERCHARGE := [{"flag": &"sobrecarga_2", "hold": 1.6, "mult": 2.4}, {"flag": &"sobrecarga", "hold": 1.2, "mult": 2.0},
	{"flag": &"", "hold": 1.0, "mult": 1.5}]
## Un toque corto no llega a cargar.
const TAP := 0.15
## Daño necesario para cargar la definitiva, en múltiplos de la potencia base.
const ULT_DAMAGE := 14.0
const ClassUlt := preload("res://src/magic/ultimates/class_ultimate.gd")

func ultimate_element() -> StringName:
	if combatant and ClassUlt.KIT.has(combatant.hero_class):
		if combatant.hero_class == "Arcano" and _is_player() and SpellFactory.Kit.path_for(combatant.sheet_owner()) == "Criomante":
			return &"hielo"
		return ClassUlt.KIT[combatant.hero_class][2]
	return dominant_element()

## En orden de desbloqueo.
const ULTIMATES := {
	&"lluvia_meteoritos": &"def_meteoritos", &"forma_elemental": &"def_elemental",
	&"dragon": &"def_dragon", &"tormenta_devastadora": &"def_tormenta"}
const SCHOOL_ELEMENT := {
	&"piromancia": &"fuego", &"criomancia": &"hielo", &"electromancia": &"electricidad",
	&"nigromancia": &"oscuridad", &"arcana": &"arcano", &"gravitomancia": &"gravedad"}

## Banco de pruebas: sin costo, sin recarga, definitivas siempre cargadas.
var free_mode := false
var cooldowns: Dictionary[StringName, float] = {}
var recovery := 0.0
var _last_element: StringName
var _last_cast := -10.0
var ult_charge := 0.0
## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var ultimate: Ultimate:
	get:
		return ultimate if is_instance_valid(ultimate) else null
var channel: SpellRay
var holding: SpellSpec
var hold_time := 0.0
## Forzar el elemento dominante (enemigos, pruebas). Vacío = según grimorio y talentos.
var element_override: StringName
var hooks: LegendaryHooks
var combatant: Combatant:
	get:
		if not is_instance_valid(combatant):
			combatant = get_parent().get_node_or_null(^"Combatant") as Combatant if get_parent() else null
		return combatant
var _preview: Node3D
var _glow: Node3D
var _pending: Array[Dictionary] = []

func _ready() -> void:
	hooks = LegendaryHooks.new()
	hooks.name = "Hooks"
	hooks.setup(self)
	add_child(hooks)
	var sets := SetEffects.new()
	sets.name = "Conjuntos"
	sets.setup(self)
	add_child(sets)
	add_child(TalentHooks.make(self))
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.actor_died.connect(_on_died)
	EventBus.level_up.connect(_on_level_up)

func _physics_process(delta: float) -> void:
	step(delta)

var _origin: Vector3
var _stored := 0.0
var _anchored := false
var _expires := 0.0

func _wears_prism() -> bool:
	return not combatant.dead and combatant.stats.has_flag(&"cj_color_4") and combatant.sheet_owner().hero_class == "Arcano"

func _check_resonance() -> void:
	if _stored <= 0.0:
		return
	if combatant.clock >= _expires or not _wears_prism():
		_stored = 0.0
		combatant.procs.erase(&"resonancia")
	elif combatant.world_position().distance_squared_to(_origin) > 4.0:
		_anchored = false

func _resonate(s: SpellSpec, at: Vector3) -> void:
	if not s.resonance.erase("ready") or not _wears_prism() or s.damage <= 0.0:
		return
	_check_resonance()
	if _stored == 0.0:
		_origin = combatant.world_position()
		_anchored = true
	_stored += s.damage
	_expires = combatant.clock + 8.0
	var count := int(combatant.procs.get(&"resonancia", 0)) + 1
	if count < 4:
		combatant.procs[&"resonancia"] = float(count)
		return
	_burst.call_deferred(at, _stored * (0.75 if _anchored else 0.5))
	_stored = 0.0
	combatant.procs.erase(&"resonancia")

func _burst(at: Vector3, power: float) -> void:
	if not is_inside_tree() or not is_instance_valid(combatant) or combatant.dead:
		return
	var burst := SpellSpec.new()
	burst.element = &"arcano"
	burst.form = &"area"
	burst.color = Color("bc85ff")
	burst.damage = power
	SpellEffects.explosion(combatant, combatant.faction, burst, at, 5.0, 1.0, [], {"tags": [&"reflejo"]})

var _last_pattern := ""
const CHAIN_SECONDS := 6.0
const RAGE_CALM := 8.0 ## Segundos sin golpes (dados o recibidos) antes de que la furia baje.
const RAGE_FADE := 0.04 ## Parte del máximo que se pierde por segundo.
var _chain := 0
var _chain_end := 0.0
var _path_step := 0
var _path_until := 0.0
var _path_key := ""

func _sequence(s: SpellSpec, idx: int) -> void:
	if not SpellFactory.Kit.FLOW.has(s.path) or s.role != combatant.hero_class:
		_path_step = 0
		return
	var seq: Array = SpellFactory.Kit.GUIDE[s.path][2]
	if _path_key != s.path or combatant.clock >= _path_until:
		_path_step = 0
	_path_key = s.path
	_path_step = _path_step+1 if idx == seq[_path_step] else (1 if idx == seq[0] else 0)
	_path_until = combatant.clock + 15.0
	if _path_step == seq.size():
		_path_step = 0
		var reward: Array = SpellFactory.Kit.FLOW[s.path]
		var bonus := SpellFactory.Kit.flow_value(s.path)
		if combatant.peer_character:
			bonus = float(SpellFactory.Kit.FLOW[s.path][1]) * (1.5 if combatant.peer_character.get_meta("coop_mastery",false) else 1.0)
		combatant.grant_buff(&"ritmo_clase",{reward[0]:bonus},6.0,s.path,1)


## La técnica que sigue en la cadena: {idx (-1 = ninguna), left (fracción de tiempo que queda)}.
func chain_next() -> Dictionary:
	var left := _chain_end - combatant.clock if combatant else 0.0
	if _chain <= 0 or left <= 0.0:
		return {"idx": -1, "left": 0.0}
	return {"idx": _chain, "left": clampf(left / CHAIN_SECONDS, 0.0, 1.0)}

func _prepare_combo(s: SpellSpec) -> void:
	var c := combatant
	s.victims = {}
	s.resource_rewarded = false
	if _is_player() and not s.basic:
		var idx := SpellFactory.Kit.index(s.role, s.key)
		_sequence(s,idx)
		if c.clock > _chain_end or idx != _chain:
			_chain = 0
		if idx == 3:
			_chain = 3
		if idx == _chain:
			_chain += 1
			_chain_end = c.clock + CHAIN_SECONDS
			if _chain == 6:
				_chain = 0
				combatant.grant_buff(&"impulso", {&"vel_mov": 15.0, &"vel_ataque": 20.0, &"vel_lanzamiento": 20.0}, 6.0, "Impulso", 1)
			elif _chain == 3:
				if (c.peer_character.get_meta("coop_finisher",false) if c.peer_character else GameSession.flag(&"hecho_8", false)):
					s.damage *= 1.25
					if not c.peer_id:
						EventBus.toast.emit("Remate del maestro", &"bien")
				_chain = 0
				combatant.grant_buff(&"cadencia", {&"dano_total_pct": 15.0}, 5.0, "Cadencia", 1)
	match s.role:
		"Guerrero":
			if s.technique in ["slash", "stun"] and c.clock < c.procs.get(&"replica", 0.0):
				s.damage *= 2.0 if s.path == "Centinela" else 1.5
				c.procs.erase(&"replica")
			if s.technique == "guard":
				c.procs[&"guardia"] = c.clock + 4.0
			elif s.technique in ["stun", "quake", "ring"]:
				var rage := int(c.procs.get(&"furia", 0)) if c.clock < c.procs.get(&"furia_fin", 0.0) else 0
				c.procs.erase(&"furia")
				if s.technique == "stun":
					s.damage *= 1.0 + 0.25 * rage
				elif s.technique == "quake":
					s.radius *= 1.0 + 0.2 * rage
				else:
					s.tick = 0.45
					s.duration = (4 + rage) * s.tick
					s.damage *= 0.55
		"Mentalista":
			if s.technique == "mindguard":
				c.procs[&"levitar"] = c.clock + 6.0
			elif s.technique == "pulse" and c.clock < c.procs.get(&"levitar", 0.0):
				s.combo = "lift"
				c.procs.erase(&"levitar")
		"Ninja":
			if c.clock < c.procs.get(&"velo_ninja", 0.0):
				if s.technique == "star":
					s.count += 2
					s.damage *= 0.75
				elif s.technique == "ambush":
					s.combo = "reset"
		"Arcano":
			if c.clock - _last_cast <= 6.0:
				s.combo = _last_pattern
				if s.technique == "orb" and s.combo == "chain":
					s.count += 2
					s.damage *= 0.7
				elif s.technique == "chain" and s.combo == "orb":
					s.jumps += 2
			_last_pattern = s.technique

func _rage(amount: int) -> void:
	var c := combatant
	var prior := int(c.procs.get(&"furia", 0)) if c.clock < c.procs.get(&"furia_fin", 0.0) else 0
	c.procs[&"furia"] = float(mini(3, prior + amount))
	c.procs[&"furia_fin"] = c.clock + 8.0

var _mental_target: Combatant

func step(delta: float) -> void:
	_check_resonance()
	if is_instance_valid(_mental_target) and combatant and not combatant.dead:
		var foe := _mental_target
		if not foe.dead and (foe.has_status(&"aturdido") or foe.has_status(&"atraido") or (foe.body() is Enemy and (foe.body() as Enemy).controlled())):
			combatant.procs[&"mental_hold"] = combatant.clock + 0.1
		else:
			_mental_target = null
	if combatant and combatant.procs.has(&"furia") and (combatant.dead or combatant.clock >= combatant.procs[&"furia_fin"]):
		combatant.procs.erase(&"furia")
	if combatant and combatant.hero_class == "Guerrero" and not combatant.dead and combatant.mana > 0.0 \
			and combatant.clock - combatant.procs.get(&"golpe", 0.0) >= RAGE_CALM:
		combatant.mana = maxf(0.0, combatant.mana - combatant.max_mana() * RAGE_FADE * delta)
		combatant.resources_changed.emit()
	recovery = maxf(0.0, recovery - delta)
	for key: StringName in cooldowns.keys():
		var before: float = cooldowns[key]
		cooldowns[key] = before - delta
		if cooldowns[key] <= 0.0:
			cooldowns.erase(key)
			if before > 0.0 and _is_player() and _full_cooldown.get(key, 0.0) >= 3.0:
				MagicUtil.sfx("enfriamiento_listo")
	for p: Dictionary in _pending.duplicate():
		p.t -= delta
		if p.t <= 0.0:
			_pending.erase(p)
			if combatant and combatant.is_alive():
				_launch(p.spec, p.origin, p.dir)

var _full_cooldown: Dictionary[StringName, float] = {}

func _is_player() -> bool:
	return combatant != null and combatant.faction == Combatant.Faction.PLAYER

func cooldown_left(key: StringName) -> float:
	return cooldowns.get(key, 0.0)

func cost_of(spec: SpellSpec) -> float:
	if free_mode:
		return 0.0
	var base_cost := hooks.cost_of(spec) if hooks else spec.cost
	if combatant and not spec.basic and not spec.physical and combatant.clock < combatant.procs.get(&"antimagia", 0.0):
		return base_cost * 1.5
	return base_cost

## "" = se puede lanzar.
func can_cast(spec: SpellSpec) -> StringName:
	if spec == null or not spec.valid:
		return &"invalido"
	var c := combatant
	if c == null or c.dead:
		return &"muerto"
	if spec.dash != Vector2.ZERO and c.body() is Player and not (c.body() as Player).can_dash():
		return &"sin_apoyo"
	if spec.technique != "" and c == GameSession.player_combatant() and not SpellFactory.Kit.allowed(combatant.sheet_owner(), spec.key):
		return &"tecnica_bloqueada"
	if c.has_status(&"aturdido") or c.has_status(&"congelado"):
		return &"aturdido"
	if free_mode:
		return &""
	if cooldown_left(spec.key) > 0.0:
		return &"enfriamiento"
	if recovery > 0.0:
		return &"lanzando"
	if c.mana < cost_of(spec) and not (c.gear and c.gear.can_pay_blood()):
		return &"sin_mana"
	return &""

func _share_delay(key: StringName, seconds: float) -> void:
	if cooldown_left(key) < seconds:
		cooldowns[key] = seconds
		_full_cooldown[key] = 0.0

func cast(spec: SpellSpec, origin: Vector3, dir: Vector3, charge: float = 1.0) -> bool:
	var reason := can_cast(spec)
	if reason != &"":
		if reason == &"sin_mana" and _is_player():
			MagicUtil.sfx("sin_mana")
		return false
	var c := combatant
	stop_channel()
	charge = minf(charge, affordable_charge(spec))
	var cost := cost_of(spec) * Formulas.charge_cost(charge)
	var s := hooks.modify(spec)
	s.mine = _is_player()
	s.set_meta("source_peer",c.peer_id if c.peer_id else (1 if c == GameSession.player_combatant() else 0))
	if s.role != "":
		_prepare_combo(s)
		if c.body() is Player and (c.body() as Player).body and not s.basic:
			(c.body() as Player).body.technique(s)
			(c.body() as Player).viewmodel.gesture(s)
		TalentHooks.prepare(s, self)
	if s.role == "Guerrero" and c.health < c.max_health() * 0.4:
		s.damage *= 1.2
		s.shield *= 1.3
	if s.role == "Arcano":
		if _is_player() and _wears_prism() and not s.basic and s.form != &"escudo":
			s.resonance = {"ready": true}
		if c.clock - _last_cast <= 6.0 and s.element != _last_element:
			s.damage *= 1.2
		_last_element = s.element
		_last_cast = c.clock
	if s.stealth > 0:
		c.procs[&"velo_ninja"] = c.clock + s.stealth
	elif c.procs.has(&"velo_ninja") and s.technique != "trap":
		if c.clock < c.procs[&"velo_ninja"]:
			s.set_meta(&"sigilo", true) # el velo se gasta acá y las misiones lo miran al impactar
		if s.role == "Asesino" and s.technique in ["cut", "execute", "fang"] and c.clock < c.procs[&"velo_ninja"]:
			s.damage *= 1.5
		if s.effect == "ambush" and c.clock < c.procs[&"velo_ninja"]:
			s.damage *= 4.0 if s.path == "Sombra" else 3.0
		c.procs.erase(&"velo_ninja")
	s.damage *= charge
	s.shield *= charge
	if c.gear:
		c.gear.prepare(s)
		if cost > c.mana:
			s = c.gear.pay_blood(s, cost - c.mana)
	s.spent = minf(cost, c.mana)
	if s.spent > 0.0:
		c.spend_mana(s.spent)
	if s.stealth > 0.0 and c.hero_class == "Ninja" and s.spent > 0.0:
		# Primero pagar el velo. A reserva llena no se pierde la devolución.
		c.restore_mana(minf(s.spent, c.max_mana() * 0.14))
	if s.absorb > 0.0:
		s.start_absorption(c)
	if not free_mode:
		cooldowns[s.key] = s.cooldown
		_full_cooldown[s.key] = s.cooldown
		# Cambiar de elemento permite rotar, pero no encadenar seis novas de golpe.
		var shared := SpellFactory.shared_cooldown(s)
		if shared > 0.0:
			if s.technique != "" and SpellFactory.Kit.SKILLS.has(s.role):
				for i in SpellFactory.Kit.LEVELS.size():
					if SpellFactory.Kit.LEVELS[i] > c.level:
						continue
					if SpellFactory.Kit.row(s.role, i)[6] == s.technique:
						_share_delay(SpellFactory.Kit.key(s.role, i), shared)
			else:
				for element in SpellFactory.ELEMENTS:
					_share_delay(SpellFactory.make_key(element, s.form, s.modifier), shared)
		var speed := c.stats.get_stat(&"vel_lanzamiento")
		recovery = BASE_RECOVERY * 100.0 / (speed if speed > 0.0 else 100.0)
	SpellVfx.Art.play(s,origin+dir*0.94,dir,"cast",0.36 if s.physical else 0.24)
	_launch(s, origin, dir)
	var channeled := s.form == &"rayo" and s.modifier == &"persistencia"
	if s.form != &"escudo" and not channeled and s.dash == Vector2.ZERO:
		if c.stats.has_flag(&"lanzamiento_doble"):
			_pending.append({"t": DOUBLE_DELAY, "spec": s, "origin": origin, "dir": dir})
		if c.stats.has_flag(&"leg_mit_eco"):
			_pending.append({"t": DOUBLE_DELAY * 2.0, "spec": s, "origin": origin, "dir": dir})
	hooks.on_cast(s)
	if not SpellVfx.salida(s, origin, dir):
		_muzzle(s, origin)
	MagicUtil.sfx("lanzar_%s" % s.element, origin)
	if s.stealth <= 0.0 and c.clock >= c.procs.get(&"velo_ninja", 0.0):
		EventBus.noise_made.emit(origin, 12.0, c.body())
	s.set_meta("coop_charge",charge)
	s.set_meta("coop_direction",dir)
	EventBus.spell_cast.emit(s, c)
	cast_done.emit(s)
	return true

## Destello en la boca de conjuro del actor, o en el origen del disparo.
func _muzzle(s: SpellSpec, origin: Vector3) -> void:
	var body := combatant.body()
	var mouth := body.get_node_or_null(^"boca_conjuro") as Node3D if body else null
	if mouth:
		SpellVfx.muzzle(s, mouth)
		return
	var mark := Node3D.new()
	SpellVfx.effects_root().add_child(mark)
	mark.global_position = origin
	SpellVfx.muzzle(s, mark)
	mark.queue_free()

func _bloom(s: SpellSpec) -> void:
	if combatant.has_meta("coop_guest"):
		return
	var c := combatant
	var allies := MagicUtil.allies(c.faction, c.world_position(), 12.0)
	if not allies.has(c):
		allies.append(c)
	allies.sort_custom(func(a: Combatant, b: Combatant): return a.health / a.max_health() < b.health / b.max_health())
	var ratio := 0.12 * SpellFactory.Kit.mastery(c.level)
	if c.clock < c.procs.get(&"semilla", 0.0):
		ratio *= 1.5
		c.procs.erase(&"semilla")
	if s.path == "Curación y Soporte":
		ratio *= 1.4
	for ally: Combatant in allies.slice(0, 5 if s.effect == "group" else 1):
		var amount := ally.max_health() * ratio
		if s.effect == "rescue" and ally.health < ally.max_health() * 0.35:
			amount *= 2
		ally.heal(amount)
		if s.effect == "vigor":
			ally.stamina = minf(ally.max_stamina(), ally.stamina + ally.max_stamina() * 0.25)
			ally.resources_changed.emit()
		if s.effect == "cleanse" or s.path == "Curación y Soporte":
			for id in [&"congelado", &"aturdido", &"envenenado", &"quemado", &"sangrado", &"helado"]:
				if ally.has_status(id):
					ally.remove_status(id)
					break
		EventBus.coop_visual.emit(s,"healing",ally.aim_point(),Vector3.UP,0.0)
		if not Firma.impacto(s, ally.aim_point(), Vector3.UP):
			SpellVfx.heal_burst(ally.aim_point())

func _launch(s: SpellSpec, origin: Vector3, dir: Vector3) -> void:
	var c := combatant
	if s.technique == "bloom":
		_bloom(s)
		return
	if s.stealth > 0.0:
		if s.path == "Maestro de ilusiones":
			var clone := PlayerBody.new()
			SpellVfx.effects_root().add_child(clone)
			clone.global_position = c.world_position()
			clone.set_look(combatant.sheet_owner().look)
			clone.dress(combatant.sheet_owner().equipment)
			clone.stand()
			clone.create_tween().tween_callback(clone.queue_free).set_delay(3.0)
			c.procs[&"sustitucion"] = c.clock + 3.0
			for foe in MagicUtil.hostiles(c.faction, c.world_position(), 8.0).slice(0, 5):
				if foe.body() is Enemy:
					(foe.body() as Enemy).mind_control(false, clone.global_position)
		if s.dash != Vector2.ZERO and c.body() is Player:
			(c.body() as Player).start_dash(s.dash)
		SpellVfx.pulse(s, c.world_position(), 2.5)
		return
	if s.technique == "bomb":
		for area: SpellArea in get_tree().get_nodes_in_group(&"ninja_traps"):
			if area.caster == c:
				area.trigger_trap(true)
	if s.technique in ["slash","stun","cut","execute","fang","ambush"]:
		var front := Vector3(dir.x, 0, dir.z).normalized()
		var count := 0
		for foe in MagicUtil.hostiles(c.faction, c.world_position(), s.range):
			var offset := foe.world_position() - c.world_position()
			if front.dot(Vector3(offset.x, 0, offset.z).normalized()) < 0.5:
				continue
			if not EnemyFx.clear_line(get_viewport().world_3d, c.aim_point(), foe.aim_point()):
				continue
			SpellVfx.impact(s, foe.aim_point(), -front)
			SpellEffects.hit(c, s, foe)
			count += 1
			if count >= (3 if s.technique in ["slash","stun"] else 1):
				break
		return
	match s.form:
		&"proyectil":
			if c.has_meta("coop_guest") and not s.basic and s.role != "":
				return
			for i in maxi(1, s.count):
				var spread := deg_to_rad(8.0) * (i - (s.count - 1) * 0.5)
				SpellProjectile.spawn(c, s, origin, dir.rotated(Vector3.UP, spread))
		&"rayo":
			var ray := SpellRay.fire(c, s, origin, dir, hooks.ray_jumps())
			if s.modifier == &"persistencia":
				channel = ray
				# Sostenerlo suma daño, así que también suma maná.
				if not free_mode and s.duration > 0.0:
					ray.upkeep = s.spent * Formulas.CHARGE_COST * s.tick / s.duration
					if s.combo == "ward":
						ray.upkeep *= 0.5
		&"area":
			SpellArea.cast(c, s, c.world_position() if s.technique in ["quake","ring","roar"] else aim_point(s, origin, dir), dir)
		&"escudo":
			SpellShield.raise(c, s)

func aim_point(s: SpellSpec, origin: Vector3, dir: Vector3) -> Vector3:
	var body := combatant.body()
	return MagicUtil.aim_ground(body, combatant.world_position(), origin, dir, s.range if s.range > 0.0 else 14.0)

## Actualiza la mira del rayo canalizado.
func set_aim(origin: Vector3, dir: Vector3) -> void:
	if is_instance_valid(channel):
		channel.aim(origin, dir)

func stop_channel() -> void:
	if is_instance_valid(channel):
		channel.stop()
	channel = null

# ---------------- Mantener: vista previa y sobrecarga ----------------

var _preparation: VfxNode

func _exit_tree() -> void:
	cancel_hold()

func begin_hold(spec: SpellSpec) -> StringName:
	cancel_hold()
	var reason := can_cast(spec)
	if reason == &"":
		holding = spec
		hold_time = 0.0
	return reason

func update_hold(origin: Vector3, dir: Vector3, delta: float) -> void:
	if holding == null:
		return
	hold_time += delta
	var own := Firma.tiene(holding)
	if own:
		var player := combatant.body() as Player
		if not is_instance_valid(_preparation) and player and player.viewmodel:
			_preparation = Firma.carga(holding, player.viewmodel.ancla(Firma.gesto(holding).get("lado", "r")))
		if is_instance_valid(_preparation):
			_preparation.set_meta(&"carga", charge_ratio())
	elif holding.role != "" and not holding.basic:
		if not is_instance_valid(_preparation):
			_preparation = VfxNode.new()
			SpellVfx.effects_root().add_child(_preparation)
			SpellVfx.Art.attach(_preparation,holding,"charge",0.105)
		_preparation.global_position = origin+dir*0.43
		if dir.length_squared() > 0.001:
			_preparation.global_basis = Basis.looking_at(dir.normalized(),Vector3.RIGHT if absf(dir.y)>0.98 else Vector3.UP).scaled(Vector3.ONE*(0.56+0.62*charge_ratio()))
	if holding.form == &"area":
		var wall: bool = holding.modifier == &"persistencia" \
			and (SpellArea.SOLID_ELEMENTS.has(holding.element) or combatant.stats.has_flag(&"muro"))
		if not is_instance_valid(_preview):
			_preview = SpellVfx.preview(holding, holding.radius * 2.4 if wall else 0.0)
			SpellVfx.effects_root().add_child(_preview)
		_preview.global_position = aim_point(holding, origin, dir)
		var flat := Vector3(dir.x, 0.0, dir.z).normalized()
		if flat != Vector3.ZERO:
			_preview.global_basis = Basis.looking_at(flat)
	if not own and holding.form != &"escudo" and hold_time > TAP:
		if not is_instance_valid(_glow) and combatant.body():
			_glow = SpellVfx.overcharge_glow(holding, combatant.body())
			if _glow:
				_glow.global_position = origin + dir * 0.4
		SpellVfx.overcharge_update(_glow, hold_time / float(_overcharge().hold))

func _overcharge() -> Dictionary:
	for o: Dictionary in OVERCHARGE:
		if o.flag == &"" or combatant.stats.has_flag(o.flag):
			return o
	return OVERCHARGE[-1]

## 0..1 de lo que se está preparando.
func charge_ratio() -> float:
	if holding == null or holding.form == &"escudo":
		return 0.0
	return clampf((hold_time - TAP) / (float(_overcharge().hold) - TAP), 0.0, 1.0)

## Daño del hechizo que se está cargando, en múltiplos del normal. No pasa de lo que el maná alcanza a pagar.
func overcharge_mult() -> float:
	if holding == null:
		return 1.0
	return minf(lerpf(1.0, float(_overcharge().mult), charge_ratio()), affordable_charge(holding))

func affordable_charge(spec: SpellSpec) -> float:
	var cost := cost_of(spec)
	return INF if cost <= 0.0 else maxf(1.0, 1.0 + (combatant.mana / cost - 1.0) / Formulas.CHARGE_COST)

## Suelta: lanza lo que se venía preparando o corta el canalizado.
func release(origin: Vector3, dir: Vector3) -> bool:
	if holding == null:
		stop_channel()
		return false
	var spec := holding
	var m := overcharge_mult()
	cancel_hold()
	return cast(spec, origin, dir, m)

func cancel_hold() -> void:
	if is_instance_valid(_preparation):
		_preparation.queue_free()
	_preparation = null
	holding = null
	hold_time = 0.0
	SpellVfx.release(_preview)
	SpellVfx.release(_glow)
	_preview = null
	_glow = null

# ---------------- Definitivas ----------------

func unlocked_ultimates() -> Array[StringName]:
	var out: Array[StringName] = []
	if combatant and ClassUlt.KIT.has(combatant.hero_class):
		if combatant.stats.has_flag(&"def_meteoritos"):
			out.append(ClassUlt.KIT[combatant.hero_class][0])
		return out
	for id: StringName in ULTIMATES:
		if combatant and combatant.stats.has_flag(ULTIMATES[id]):
			out.append(id)
	return out

## La equipada si está desbloqueada; si no, la mejor disponible.
func current_ultimate() -> StringName:
	var unlocked := unlocked_ultimates()
	if _is_player() and combatant.sheet_owner():
		var chosen := StringName(combatant.sheet_owner().loadout.get(&"definitiva", &""))
		if unlocked.has(chosen):
			return chosen
	return unlocked[-1] if not unlocked.is_empty() else &""

func can_ultimate(id: StringName = &"") -> StringName:
	if id == &"":
		id = current_ultimate()
	if combatant == null or combatant.dead:
		return &"muerto"
	if not unlocked_ultimates().has(id):
		return &"bloqueada"
	if is_instance_valid(ultimate) and not ultimate.is_queued_for_deletion():
		return &"activa"
	if not free_mode and ult_charge < 1.0:
		return &"sin_carga"
	if id == &"sentencia" and ClassUlt.weakest(combatant) == null:
		return &"sin_objetivo"
	return &""

func cast_ultimate(origin: Vector3, dir: Vector3, id: StringName = &"") -> bool:
	if id == &"":
		id = current_ultimate()
	if can_ultimate(id) != &"":
		return false
	match id:
		&"lluvia_meteoritos": ultimate = UltimateMeteors.new()
		&"forma_elemental": ultimate = UltimateForm.new()
		&"dragon": ultimate = UltimateDragon.new()
		&"tormenta_devastadora": ultimate = UltimateStorm.new()
		_: ultimate = ClassUlt.new()
	if not free_mode:
		ult_charge = 0.0
		ultimate_charge_changed.emit(0.0)
	stop_channel()
	ultimate.start(self, ultimate_element(), origin, dir)
	EventBus.coop_ultimate.emit(combatant,id,origin,dir)
	ultimate_used.emit(id)
	return true

## Elemento más usado/talentado: lanzamientos del grimorio + 25 por punto de talento de la escuela.
func dominant_element() -> StringName:
	if element_override != &"":
		return element_override
	var score := {}
	for e: StringName in SpellFactory.ELEMENTS:
		score[e] = 0
	if _is_player() and combatant.sheet_owner():
		var ch := combatant.sheet_owner()
		for key: Variant in ch.grimoire:
			var e := StringName(String(key).get_slice(".", 0))
			if score.has(e):
				score[e] += int(ch.grimoire[key].get(&"casts", 0))
		for id: StringName in ch.talents:
			var t := Database.get_def(&"talent", id) as TalentDefinition
			if t and SCHOOL_ELEMENT.has(t.school):
				score[SCHOOL_ELEMENT[t.school]] += 25 * int(ch.talents[id])
	var best: StringName = &"fuego"
	for e: StringName in score:
		if score[e] > score[best]:
			best = e
	return best

func _resource_hit(c: Combatant, target: Combatant, hit: HitInfo, r: HitResult) -> void:
	if c.dead or not is_instance_valid(hit.source) or hit.tags.has(&"reflejo") or hit.tags.has(&"dot"):
		return
	var incoming := target == c
	if not incoming and hit.source != c:
		return
	if not MagicUtil.hostile(hit.source.faction, target.faction):
		return
	if c.hero_class == "Guerrero":
		c.procs[&"golpe"] = c.clock
	if r.dodged and incoming and c.hero_class == "Ninja" and c.dodge_time > 0.0 and c.clock >= c.procs.get(&"ki_dodge", 0.0):
		c.procs[&"ki_dodge"] = c.clock + 0.4
		c.restore_mana(c.max_mana() * 0.24)
	var source_key := &"resource_taken" if incoming else &"resource_hit"
	if r.final <= 0 or c.clock < c.procs.get(source_key, 0.0):
		return
	var spell := hit.spell as SpellSpec
	if not incoming and spell and spell.resource_rewarded:
		return
	var gain := 0.0
	match c.hero_class:
		"Guerrero", "Druida":
			if incoming:
				gain = 0.08 if c.hero_class == "Guerrero" else 0.065
			elif not spell or spell.basic:
				gain = 0.10
			elif spell.technique == "seed":
				gain = 0.085
			else:
				gain = 0.035
		"Ninja":
			if not incoming and spell and spell.technique == "ambush":
				gain = 0.12
		"Asesino":
			if not incoming and spell and spell.technique == "execute":
				gain = 0.10
		"Mentalista":
			if not incoming and spell and spell.role == "Mentalista" and spell.effect in ["lift", "illusion", "stun", "push", "pull"]:
				# El impacto aún aporta concentración contra objetivos inmunes.
				# El flujo sostenido requiere que el control exista de verdad.
				gain = 0.045 if target.boss or r.killed else 0.09
				if not target.boss and not r.killed:
					_mental_target = target
	if gain > 0:
		if not incoming and spell:
			spell.resource_rewarded = true
		c.procs[source_key] = c.clock + 0.5
		c.restore_mana(c.max_mana() * gain)

## Sangre y veneno puestos por un arma también se ven; si sangra, cada golpe deja su tajo.
func _wound_marks(target: Combatant, hit: HitInfo) -> void:
	if not (target.has_status(&"sangrado") or target.has_status(&"envenenado")) or target.body() == null:
		return
	SpellEffects.watch(target)
	if hit.tags.has(&"dot") or not target.has_status(&"sangrado"):
		return
	var tilt := 0.6
	var player := combatant.body() as Player
	if player and hit.tags.has(&"melee"):
		var swing := player.combat._swing_dir * player.aim_basis()
		tilt = atan2(swing.y, swing.x)
	VfxBody.of(target.body()).cut(hit.direction, tilt)

func _on_damaged(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	var c := combatant
	if c and hit.source == c and target != c and result.final > 0.0 and not result.killed and target.is_inside_tree():
		_wound_marks(target, hit)
	if c and c.hero_class != "":
		_resource_hit(c, target, hit, result)
	if c and target == c and c.clock < c.procs.get(&"guardia", 0.0) and not hit.tags.has(&"dot") and is_instance_valid(hit.source) and MagicUtil.hostile(c.faction, hit.source.faction) and result.final + result.absorbed > 0:
		_rage(2)
	if c == null or not is_instance_valid(hit.source) or hit.source != c or target == c or hit.tags.has(&"definitiva"):
		return
	if hit.spell and result.final > 0 and not hit.tags.has(&"dot") and MagicUtil.hostile(c.faction, target.faction):
		_resonate(hit.spell, target.world_position())
		if hit.spell.technique == "slash":
			_rage(1)
		if hit.spell.combo == "reset":
			for k: StringName in cooldowns.keys():
				var idx := SpellFactory.Kit.index("Ninja", k)
				if idx >= 0 and SpellFactory.Kit.row("Ninja", idx)[6] == "star":
					cooldowns.erase(k)
	if ult_charge < 1.0 and not unlocked_ultimates().is_empty():
		ult_charge = minf(1.0, ult_charge + result.final / (ULT_DAMAGE * MagicUtil.power(c)))
		ultimate_charge_changed.emit(ult_charge)

## Aviso de las técnicas que cambian de forma en este nivel.
static func mastery_news(role: String, level: int) -> PackedStringArray:
	var out := PackedStringArray()
	if not SpellFactory.Kit.SKILLS.has(role):
		return out
	for i in SpellFactory.Kit.LEVELS.size():
		var rank := SpellFactory.Kit.rank_at(level, i)
		if level >= SpellFactory.Kit.LEVELS[i] and rank > SpellFactory.Kit.rank_at(level - 1, i):
			out.append("Maestría %s · %s cambia de forma" % ["I".repeat(rank), SpellFactory.Kit.title(role, i)])
	return out

func _on_level_up(level: int) -> void:
	if not _is_player() or combatant.peer_id:
		return
	var news := mastery_news(combatant.hero_class, level)
	for line in news.slice(0, 3):
		EventBus.toast.emit(line, &"bien")
	if not news.is_empty() and combatant.body():
		SpellVfx.level_up(combatant.world_position())
		MagicUtil.sfx("enfriamiento_listo")

## Los malditos por este lanzador dejan un ánima a su servicio.
func _on_died(target: Combatant, hit: HitInfo) -> void:
	var c := combatant
	if c and c == target:
		_last_cast = -10.0
		_last_pattern = ""
		_path_step = 0
		_chain = 0
		for id in [&"cambio",&"exceso",&"oso",&"pluma",&"guardia", &"replica", &"furia", &"levitar", &"velo_ninja"]:
			c.procs.erase(id)
	if c == null or c.dead or target == c or target.body() is SummonAlly or not MagicUtil.hostile(c.faction, target.faction):
		return
	var cursed_by_me: bool = target.has_status(&"maldito") and target.statuses[&"maldito"].source == c
	if c.hero_class == "Asesino" and hit.source == c and c.clock >= c.procs.get(&"energy_kill", 0.0):
		c.restore_mana(c.max_mana() * 0.12)
		c.procs[&"energy_kill"] = c.clock + 1.0
	var dark_blow: bool = hit.spell != null and hit.spell.element == &"oscuridad" and hit.source == c
	if cursed_by_me or dark_blow:
		SummonAlly.summon(c, target.world_position())

## Ataque principal durante la forma elemental. false = no está activa.
func form_attack(origin: Vector3, dir: Vector3) -> bool:
	if not is_instance_valid(ultimate) or ultimate.is_queued_for_deletion(): # la definitiva se borra al terminar: tocarla después cuelga el juego
		return false
	var form := ultimate as UltimateForm
	if form == null:
		return false
	form.attack(origin, dir)
	return true
