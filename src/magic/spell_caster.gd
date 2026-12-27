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
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.actor_died.connect(_on_died)

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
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
	return hooks.cost_of(spec) if hooks else spec.cost

## "" = se puede lanzar.
func can_cast(spec: SpellSpec) -> StringName:
	if spec == null or not spec.valid:
		return &"invalido"
	var c := combatant
	if c == null or c.dead:
		return &"muerto"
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
	s.damage *= charge
	s.shield *= charge
	if c.gear:
		c.gear.prepare(s)
		if cost > c.mana:
			s = c.gear.pay_blood(s, cost - c.mana)
	s.spent = minf(cost, c.mana)
	if s.spent > 0.0:
		c.spend_mana(s.spent)
	if s.absorb > 0.0:
		s.start_absorption(c)
	if not free_mode:
		cooldowns[s.key] = s.cooldown
		_full_cooldown[s.key] = s.cooldown
		# Cambiar de elemento permite rotar, pero no encadenar seis novas de golpe.
		var shared := SpellFactory.shared_cooldown(s)
		if shared > 0.0:
			for element in SpellFactory.ELEMENTS:
				var variant_key := SpellFactory.make_key(element, s.form, s.modifier)
				if cooldown_left(variant_key) < shared:
					cooldowns[variant_key] = shared
					_full_cooldown[variant_key] = 0.0
		var speed := c.stats.get_stat(&"vel_lanzamiento")
		recovery = BASE_RECOVERY * 100.0 / (speed if speed > 0.0 else 100.0)
	_launch(s, origin, dir)
	var channeled := s.form == &"rayo" and s.modifier == &"persistencia"
	if s.form != &"escudo" and not channeled:
		if c.stats.has_flag(&"lanzamiento_doble"):
			_pending.append({"t": DOUBLE_DELAY, "spec": s, "origin": origin, "dir": dir})
		if c.stats.has_flag(&"leg_mit_eco"):
			_pending.append({"t": DOUBLE_DELAY * 2.0, "spec": s, "origin": origin, "dir": dir})
	hooks.on_cast(s)
	_muzzle(s, origin)
	MagicUtil.sfx("lanzar_%s" % s.element, origin)
	EventBus.noise_made.emit(origin, 12.0, c.body())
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

func _launch(s: SpellSpec, origin: Vector3, dir: Vector3) -> void:
	var c := combatant
	match s.form:
		&"proyectil":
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
		&"area":
			SpellArea.cast(c, s, aim_point(s, origin, dir), dir)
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
	if holding.form != &"escudo" and hold_time > TAP:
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
	holding = null
	hold_time = 0.0
	SpellVfx.release(_preview)
	SpellVfx.release(_glow)
	_preview = null
	_glow = null

# ---------------- Definitivas ----------------

func unlocked_ultimates() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in ULTIMATES:
		if combatant and combatant.stats.has_flag(ULTIMATES[id]):
			out.append(id)
	return out

## La equipada si está desbloqueada; si no, la mejor disponible.
func current_ultimate() -> StringName:
	var unlocked := unlocked_ultimates()
	if _is_player() and GameSession.character:
		var chosen := StringName(GameSession.character.loadout.get(&"definitiva", &""))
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
	if not free_mode:
		ult_charge = 0.0
		ultimate_charge_changed.emit(0.0)
	stop_channel()
	ultimate.start(self, dominant_element(), origin, dir)
	ultimate_used.emit(id)
	return true

## Elemento más usado/talentado: lanzamientos del grimorio + 25 por punto de talento de la escuela.
func dominant_element() -> StringName:
	if element_override != &"":
		return element_override
	var score := {}
	for e: StringName in SpellFactory.ELEMENTS:
		score[e] = 0
	if _is_player() and GameSession.character:
		var ch := GameSession.character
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

func _on_damaged(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	var c := combatant
	if c == null or not is_instance_valid(hit.source) or hit.source != c or target == c or hit.tags.has(&"definitiva"):
		return
	if ult_charge < 1.0 and not unlocked_ultimates().is_empty():
		ult_charge = minf(1.0, ult_charge + result.final / (ULT_DAMAGE * MagicUtil.power(c)))
		ultimate_charge_changed.emit(ult_charge)

## Los malditos por este lanzador dejan un ánima a su servicio.
func _on_died(target: Combatant, hit: HitInfo) -> void:
	var c := combatant
	if c == null or c.dead or target == c or target.body() is SummonAlly or not MagicUtil.hostile(c.faction, target.faction):
		return
	var cursed_by_me: bool = target.has_status(&"maldito") and target.statuses[&"maldito"].source == c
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
