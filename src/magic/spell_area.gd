class_name SpellArea
extends Node3D
## Efecto en el suelo: zona, nova, pulsos encadenados, muro, zona curativa, charco y singularidad.

const CAP := 6
const WALL_HEIGHT := 2.5
const WALL_THICK := 0.9
const WALL_TICK := 0.5
const NOVA_MULT := 2.0
const SOLID_ELEMENTS: Array[StringName] = [&"fuego", &"hielo", &"gravedad"]
const BLOCKING: Array[StringName] = [&"hielo", &"gravedad", &"arcano"]
## Capa que frena a los enemigos. El hielo es materia: además frena al jugador (1 << 9).
const BARRIER := 1 << 10

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var caster: Combatant:
	get:
		return caster if is_instance_valid(caster) else null
var faction: Combatant.Faction
var spec: SpellSpec
## zone | nova | pulses | wall | heal | puddle | singularity
var mode: StringName = &"zone"
var radius := 3.0
var left := 4.0
var tick := 1.0
var mult := 1.0
var wall_length := 0.0
var blocks_projectiles := false
var wander := 0.0
var well_radius := 0.0
var well_strength := 0.0
var _acc := 0.0
var _clock := 0.0
var _last: Dictionary[int, float] = {}
var _echoes: Array[Dictionary] = []

static func cast(source: Combatant, s: SpellSpec, at: Vector3, dir: Vector3) -> SpellArea:
	var a := _make(source, s, at)
	a.left = s.duration
	a.tick = s.tick if s.tick > 0.0 else 1.0
	match s.modifier:
		&"explosion":
			a.mode = &"nova"
			a.left = 0.4
		&"encadenamiento":
			a.mode = &"pulses"
		&"absorcion":
			a.mode = &"heal"
		&"persistencia":
			if SOLID_ELEMENTS.has(s.element) or source.stats.has_flag(&"muro"):
				a.mode = &"wall"
				a.tick = WALL_TICK
				a.mult = 0.5
		_:
			# La electricidad cae en descargas rápidas y sueltas.
			if s.element == &"electricidad":
				a.tick *= 0.5
				a.mult = 0.5
	var hooks := LegendaryHooks.of(source)
	if hooks:
		hooks.setup_area(a)
	match s.technique:
		"trap":
			a.mode = &"trap"
			a.left = 9.0
			a.tick = 0.15
		"collapse":
			a.mode = &"singularity"
			a.left = 2.0
			a.well_radius = a.radius * (2.4 if s.path == "Gravitatorio" else 1.6)
			a.well_strength = 6.0
			a.tick = 0.3
			a.mult = 0.0
		"ring":
			a.mode = &"zone"
		"nova":
			if s.combo == "stream":
				a._echoes.append({"t": 0.55, "m": 0.5})
				a.left = 0.9
	a._enter(at, dir)
	if a.mode == &"trap":
		a.add_to_group(&"ninja_traps")
	return a

static func puddle(source: Combatant, s: SpellSpec, at: Vector3) -> SpellArea:
	var a := _make(source, s, at)
	a.mode = &"puddle"
	a.radius = 1.8
	a.left = s.duration
	a.tick = 0.5
	a.mult = 0.25
	a._enter(at, Vector3.FORWARD)
	return a

## Atracción sin daño (o con daño si mult_ > 0).
static func singularity(source: Combatant, s: SpellSpec, at: Vector3, r: float, strength: float, seconds: float, mult_: float = 0.0) -> SpellArea:
	var a := _make(source, s, at)
	a.mode = &"singularity"
	a.radius = r
	a.left = seconds
	a.tick = 0.3
	a.mult = mult_
	a.well_radius = r
	a.well_strength = strength
	a._enter(at, Vector3.FORWARD)
	return a

static func _make(source: Combatant, s: SpellSpec, at: Vector3) -> SpellArea:
	var mine: Array = MagicUtil.tree().get_nodes_in_group(&"spell_areas").filter(
		func(n: Node) -> bool: return (n as SpellArea).faction == source.faction)
	for i in mine.size() - CAP + 1:
		(mine[i] as SpellArea).finish()
	var a := SpellArea.new()
	a.caster = source
	a.faction = source.faction
	a.spec = s
	a.radius = maxf(s.radius, 0.5)
	a.position = at
	return a

func _enter(at: Vector3, dir: Vector3) -> void:
	add_to_group(&"spell_areas")
	SpellVfx.effects_root().add_child(self)
	global_position = at
	SpellVfx.Art.play(spec,at+Vector3.UP*0.12,Vector3.DOWN,"zone",maxf(0.4,radius*0.9))
	if mode == &"wall":
		_build_wall(dir)
	elif mode == &"singularity":
		add_to_group(&"gravity_wells")
		add_child(SpellVfx.pull_lens(spec, radius))
		GravityWellFx.dress(self)
	elif mode != &"nova":
		var look := spec
		if not is_equal_approx(radius, maxf(spec.radius, 0.5)):
			look = MagicUtil.copy_spec(spec)
			look.radius = radius
		var v := SpellVfx.area(look)
		if mode == &"puddle":
			v.scale.y = 0.4 # un charco es bajo: no lleva la columna de una zona
		add_child(v)
		if spec.element == &"gravedad":
			add_to_group(&"gravity_wells")
			well_radius = radius * 1.3
			well_strength = 5.0
	if mode == &"nova":
		_nova(1.0)
		if is_instance_valid(caster) and caster.stats.has_flag(&"leg_nova_gemela"):
			left = 0.8
			_echoes.append({"t": 0.35, "m": LegendaryHooks.param(caster, &"leg_nova_gemela", "dano")})
	else:
		_acc = tick

func _build_wall(dir: Vector3) -> void:
	var f := Vector3(dir.x, 0.0, dir.z).normalized()
	if f == Vector3.ZERO:
		f = Vector3.FORWARD
	global_basis = Basis.looking_at(f)
	wall_length = radius * 2.4
	blocks_projectiles = BLOCKING.has(spec.element)
	add_to_group(&"spell_walls")
	add_child(SpellVfx.wall_segment(spec, Vector3(wall_length, WALL_HEIGHT, WALL_THICK)))
	var body := StaticBody3D.new()
	body.collision_layer = BARRIER | (1 << 9 if spec.element == &"hielo" else 0)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(wall_length, WALL_HEIGHT + 2.0, WALL_THICK) # hundido un metro: en una cuesta no se pasa por abajo
	shape.shape = box
	shape.position.y = WALL_HEIGHT * 0.5
	body.add_child(shape)
	add_child(body)

## Cruce de un segmento con el muro: {} o {position, normal}.
func segment_cross(from: Vector3, to: Vector3) -> Dictionary:
	var a := to_local(from)
	var b := to_local(to)
	if a.z * b.z > 0.0 or is_equal_approx(a.z, b.z):
		return {}
	var p := a.lerp(b, a.z / (a.z - b.z))
	if absf(p.x) > wall_length * 0.5 or p.y < -0.2 or p.y > WALL_HEIGHT:
		return {}
	return {"position": to_global(p), "normal": global_basis.z * signf(a.z)}

## Hay un muro de hechizo entre los dos puntos (con `solid`, solo los que también paran proyectiles).
static func between(from: Vector3, to: Vector3, solid := false) -> bool:
	return MagicUtil.tree().get_nodes_in_group(&"spell_walls").any(func(n: Node) -> bool:
		var a := n as SpellArea
		return (a.blocks_projectiles or not solid) and not a.segment_cross(from + Vector3.UP, to + Vector3.UP).is_empty())

## Por dónde rodear el muro yendo de `from` a `to`, o `to` si no estorba.
func around(from: Vector3, to: Vector3, body_radius: float) -> Vector3:
	var a := to_local(from)
	var b := to_local(to)
	var tip := wall_length * 0.5 + body_radius + 0.35
	if a.z * b.z >= 0.0 or absf(a.y) > WALL_HEIGHT + 1.0 or absf(lerpf(a.x, b.x, a.z / (a.z - b.z))) > tip:
		return to
	if absf(a.x) >= tip - 0.15: # ya está en la punta: cruza derecho
		return to_global(Vector3(a.x, a.y, signf(b.z) * (WALL_THICK + body_radius)))
	var side := signf(b.x + a.x) if absf(b.x + a.x) > 0.5 else 1.0
	return to_global(Vector3(side * tip, a.y, signf(a.z) * maxf(absf(a.z), WALL_THICK * 0.5 + body_radius + 0.1)))

func _physics_process(delta: float) -> void:
	step(delta)

func trigger_trap(remote: bool) -> void:
	if mode != &"trap" or is_queued_for_deletion():
		return
	mode = &"spent"
	remove_from_group(&"ninja_traps")
	if caster and not caster.dead:
		var reach := radius * (1.4 if remote else 1.0)
		SpellEffects.explosion(caster, faction, spec, global_position, reach, 1.6)
	finish()

func step(delta: float) -> void:
	if is_queued_for_deletion():
		return
	if not is_instance_valid(caster):
		caster = null
	_clock += delta
	if spec.technique == "ring" or mode == &"trap" or spec.technique == "collapse":
		if not caster or caster.dead:
			finish()
			return
		if spec.technique == "ring":
			global_position = caster.world_position()
	if mode == &"trap":
		left -= delta
		_acc += delta
		if left <= 0.0:
			finish()
		elif _clock >= 0.5 and _acc >= tick:
			_acc = 0.0
			if not MagicUtil.hostiles(faction, global_position, radius * 0.6,caster).is_empty():
				trigger_trap(false)
		return
	for e: Dictionary in _echoes.duplicate():
		e.t -= delta
		if e.t <= 0.0:
			_echoes.erase(e)
			_nova(e.m)
	if wander > 0.0:
		var near := MagicUtil.hostiles(faction, global_position, 10.0,caster)
		if not near.is_empty():
			var d := near[0].world_position() - global_position
			d.y = 0.0
			global_position += d.limit_length(wander * delta)
	if well_strength > 0.0:
		for c: Combatant in MagicUtil.hostiles(faction, global_position, well_radius,caster):
			MagicUtil.pull_to(c, global_position, well_strength * delta)
	if mode == &"wall":
		_wall_contact()
	elif mode != &"nova":
		_acc += delta
		if _acc >= tick - 0.0001 and left > 0.0001:
			_acc -= tick
			_pulse()
	left -= delta
	if left <= 0.0001 and _echoes.is_empty():
		if spec.technique == "collapse":
			_nova(1.0)
		for child in get_children():
			if child is GravityWellFx:
				(child as GravityWellFx).drop()
		finish()

func _nova(m: float) -> void:
	SpellVfx.pulse(spec, global_position, radius)
	var opts := {}
	if spec.element == &"gravedad":
		opts = {"knockback": 0.0}
	if spec.element == &"hielo" and is_instance_valid(caster):
		for c: Combatant in MagicUtil.hostiles(faction, global_position, radius,caster):
			c.apply_status(&"helado", 5.0, 35.0, caster)
	SpellEffects.explosion(caster, faction, spec, global_position, radius, NOVA_MULT * m, [], opts)
	if spec.element == &"gravedad":
		for c: Combatant in MagicUtil.hostiles(faction, global_position, radius * 1.6,caster):
			c.apply_status(&"atraido", 0.8, 8.0, caster if is_instance_valid(caster) else null)
			if c.has_status(&"atraido"):
				c.statuses[&"atraido"].position = global_position
			MagicUtil.pull_to(c, global_position, 2.5)
			if spec.technique == "collapse" and not c.dead and c.body() is Enemy:
				MindEffect.apply(c.body() as Enemy, MindEffect.LEVITATE, caster)
		MagicUtil.pull_bodies(self, global_position, radius * 1.6, 8.0)
	MagicUtil.shake(0.25, 0.2)

func _pulse() -> void:
	var src: Combatant = caster if is_instance_valid(caster) else null
	if src and not src.has_meta("coop_guest") and spec.technique == "grove" and (spec.path == "Curación y Soporte" or spec.effect == "regen"):
		for ally: Combatant in MagicUtil.allies(faction, global_position, radius,caster).slice(0, 5):
			ally.heal(ally.max_health() * 0.025 * tick)
	var found := MagicUtil.hostiles(faction, global_position, radius,caster)
	var cap := spec.max_targets if spec.max_targets > 1 else 8
	var opts := {"from": global_position, "pull_to": global_position, "knockback": 0.0}
	if spec.element == &"gravedad":
		MagicUtil.pull_bodies(self, global_position, radius, 2.0)
	match mode:
		&"pulses":
			if found.is_empty():
				return
			SpellVfx.pulse(spec, global_position, radius)
			var first := found[0]
			SpellEffects.hit(src, spec, first, mult, opts)
			var reached := SpellEffects.chain(src, faction, spec, first, mult, spec.jumps, spec.jump_falloff, opts)
			# El resto de la zona igual sufre el estado del elemento (la escarcha frena).
			for c in found:
				if c != first and not reached.has(c):
					for st: Dictionary in spec.statuses:
						c.apply_status(st.id, st.seconds, st.potency, src)
		&"singularity":
			for c in found.slice(0, cap):
				CombatResolver.apply_status(c, &"atraido", 0.4, well_strength, src, global_position)
				if mult > 0.0:
					if spec.key == &"" and spec.element in [&"electricidad", &"fuego"]:
						opts["tags"] = [&"reflejo"]
					SpellEffects.hit(src, spec, c, mult, opts)
			MagicUtil.pull_bodies(self, global_position, radius, well_strength * 0.3)
		_:
			for c in found.slice(0, cap):
				SpellEffects.hit(src, spec, c, mult, opts)
			if mode == &"heal" and src and not src.has_meta("coop_guest"):
				for a: Combatant in MagicUtil.allies(faction, global_position, radius,caster):
					var gain := spec.drain_gain("hp", minf(a.max_health() - a.health, spec.damage * spec.absorb))
					if gain > 0.0:
						a.heal(gain)
						SpellVfx.heal_burst(a.aim_point())

func _wall_contact() -> void:
	var src: Combatant = caster if is_instance_valid(caster) else null
	for c: Combatant in MagicUtil.hostiles(faction, global_position, wall_length * 0.5 + 1.0,caster):
		var p := to_local(c.world_position())
		var r := MagicUtil.radius_of(c)
		if absf(p.x) > wall_length * 0.5 + r or absf(p.z) > WALL_THICK * 0.5 + r + 0.25 or absf(p.y) > WALL_HEIGHT:
			continue
		if _clock - _last.get(c.uid, -10.0) < tick:
			continue
		_last[c.uid] = _clock
		var out := global_basis.z * (1.0 if p.z >= 0.0 else -1.0)
		SpellEffects.hit(src, spec, c, mult, {"from": c.world_position() - out, "pull_to": global_position,
			"knockback": 6.0 if spec.element == &"gravedad" else 0.0})
		if spec.element == &"gravedad":
			MagicUtil.push(c, out)

func finish() -> void:
	remove_from_group(&"spell_areas")
	remove_from_group(&"spell_walls")
	remove_from_group(&"gravity_wells")
	queue_free()
