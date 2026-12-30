class_name SpellShield
extends Node3D
## Barrera que absorbe: orbita, castiga y reacciona al romperse.

signal broken()
signal expired()

const CONTACT_MULT := 0.35
const CONTACT_TICK := 1.0
const PUNISH_MULT := 0.5
const REGEN_PCT := 0.08
const ALLY_SHARE := 0.5
const ALLY_RADIUS := 8.0

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var owner_c: Combatant:
	get:
		return owner_c if is_instance_valid(owner_c) else null
var caster: Combatant:
	get:
		return caster if is_instance_valid(caster) else null
var spec: SpellSpec
var capacity := 0.0
var remaining := 0.0
var left := 0.0
var _acc := 0.0
var _calm := 0.0
var _visual: Node3D
var _closed := false
var _reacted := false

static func raise(source: Combatant, s: SpellSpec) -> SpellShield:
	var main := _attach(source, source, s, s.shield)
	if s.modifier == &"encadenamiento":
		for a: Combatant in MagicUtil.allies(source.faction, source.world_position(), ALLY_RADIUS,source):
			if a != source:
				SpellVfx.chain_arc(s, source.aim_point(), a.aim_point())
				_attach(source, a, s, s.shield * ALLY_SHARE)
	return main

static func of(c: Combatant) -> SpellShield:
	var v: Variant = c.get_meta(&"spell_shield") if c.has_meta(&"spell_shield") else null
	return v as SpellShield if is_instance_valid(v) else null

static func _attach(source: Combatant, holder: Combatant, s: SpellSpec, amount: float) -> SpellShield:
	var old := of(holder)
	if old:
		old._close()
	var sh := SpellShield.new()
	sh.owner_c = holder
	sh.caster = source
	sh.spec = s
	sh.capacity = amount
	sh.remaining = amount
	sh.left = s.duration
	var parent: Node = holder.body() if holder.body() else holder
	parent.add_child(sh)
	sh.position.y = 1.0
	sh._visual = SpellVfx.shield(s)
	sh.add_child(sh._visual)
	holder.set_meta(&"spell_shield", sh)
	holder.add_shield(amount)
	holder.damaged.connect(sh._on_damaged)
	MagicUtil.sfx("escudo_on", holder.world_position())
	return sh

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	if _closed:
		return
	if not is_instance_valid(owner_c) or owner_c.dead:
		_close()
		return
	if not is_instance_valid(caster):
		caster = null
	left -= delta
	if spec.technique == "bark" and spec.effect == "regen":
		owner_c.heal(owner_c.max_health() * 0.02 * delta)
	_calm += delta
	_acc += delta
	if _visual is VfxShield: # las firmas de clase se mueven solas
		_visual.rotate_y(delta * 2.5)
	if _acc >= CONTACT_TICK and spec.technique not in ["guard", "mindguard", "veil"]:
		_acc -= CONTACT_TICK
		for c: Combatant in MagicUtil.hostiles(owner_c.faction, owner_c.world_position(), spec.radius + 0.5,owner_c):
			_strike(c, CONTACT_MULT)
	if spec.modifier == &"persistencia" and _calm >= 1.0 and remaining < capacity:
		var gain := minf(capacity - remaining, capacity * REGEN_PCT * delta)
		remaining += gain
		owner_c.add_shield(gain)
		SpellVfx.shield_strength(_visual, remaining / capacity)
	if left <= 0.0:
		_end(false)

func _strike(c: Combatant, m: float) -> void:
	SpellEffects.hit(caster if is_instance_valid(caster) else null, spec, c, m,
		{"from": owner_c.world_position(), "pull_to": owner_c.world_position(), "tags": [&"castigo"]})

func _on_damaged(hit: HitInfo, result: HitResult) -> void:
	if _closed or result.absorbed <= 0.0:
		return
	remaining = minf(remaining - result.absorbed, owner_c.shield)
	_calm = 0.0
	SpellVfx.shield_hit(spec, owner_c.aim_point() - hit.direction * spec.radius * 0.6)
	MagicUtil.sfx("escudo_golpe", owner_c.world_position())
	SpellVfx.shield_strength(_visual, remaining / capacity)
	if spec.modifier == &"absorcion":
		owner_c.restore_mana(spec.drain_gain("mana", result.absorbed * spec.absorb))
	var attacker: Combatant = hit.source if is_instance_valid(hit.source) else null
	# "castigo" evita que dos escudos se respondan sin fin.
	if attacker and not hit.tags.has(&"castigo") and not hit.tags.has(&"dot") and MagicUtil.can_hit(owner_c,attacker):
		if spec.technique == "bark" and spec.effect == "thorns":
			_strike(attacker, 0.6)
		if not _reacted and spec.technique == "mindguard" and not attacker.boss and attacker.body() is Enemy:
			_reacted = true
			(attacker.body() as Enemy).mind_control(false)
		if not _reacted and spec.technique == "guard":
			_reacted = true
			var idx := SpellFactory.Kit.index("Guerrero", spec.key)
			match idx:
				2:
					owner_c.procs[&"replica"] = owner_c.clock + 6.0
				7:
					for foe in MagicUtil.hostiles(owner_c.faction, owner_c.world_position(), 4.0,owner_c):
						MagicUtil.push(foe, (foe.world_position() - owner_c.world_position()).slide(Vector3.UP).normalized() * 1.5)
				12:
					if not attacker.boss:
						attacker.apply_status(&"aturdido", 1.0, 1.0, owner_c)
				17:
					owner_c.stamina = minf(owner_c.max_stamina(), owner_c.stamina + owner_c.max_stamina() * 0.12)
					owner_c.resources_changed.emit()
				22:
					MagicUtil.pull_to(attacker, owner_c.world_position(), 5.0)
				27:
					var controller := owner_c.get_parent().get_node_or_null(^"SpellCaster") as SpellCaster
					if controller:
						controller.cooldowns.erase(SpellFactory.Kit.key("Guerrero", 1))
		if spec.modifier == &"encadenamiento":
			SpellVfx.chain_arc(spec, owner_c.aim_point(), attacker.aim_point())
			_strike(attacker, PUNISH_MULT)
			SpellEffects.chain(caster, owner_c.faction, spec, attacker, PUNISH_MULT, spec.jumps, spec.jump_falloff,
				{"tags": [&"castigo"]})
		elif spec.modifier == &"ninguno":
			for st: Dictionary in spec.statuses:
				attacker.apply_status(st.id, st.seconds, st.potency, caster if is_instance_valid(caster) else null)
	if remaining <= 0.001:
		_end(true)

func _end(was_broken: bool) -> void:
	if _closed:
		return
	var at := owner_c.aim_point()
	_close()
	if was_broken:
		SpellVfx.shield_break(spec, at)
		MagicUtil.sfx("escudo_rompe", at)
		broken.emit()
	else:
		expired.emit()
	if spec.modifier == &"explosion":
		SpellEffects.explosion(caster, owner_c.faction, spec, owner_c.world_position() + Vector3.UP, spec.radius, 2.0,
			[], {"tags": [&"castigo"], "knockback": 8.0})

## Retira lo que quede del escudo sin efectos.
func _close() -> void:
	_closed = true
	if is_instance_valid(owner_c):
		if owner_c.damaged.is_connected(_on_damaged):
			owner_c.damaged.disconnect(_on_damaged)
		if remaining > 0.0 and owner_c.shield > 0.0:
			owner_c.add_shield(-minf(remaining, owner_c.shield))
		if of(owner_c) == self:
			owner_c.remove_meta(&"spell_shield")
	remaining = 0.0
	queue_free()
