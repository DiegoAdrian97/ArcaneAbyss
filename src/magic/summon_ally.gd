class_name SummonAlly
extends CharacterBody3D
## Ánima aliada (y señuelo): sigue a su dueño, persigue enemigos cercanos y golpea.

const BASE_CAP := 3
const SPEED := 5.0
const REACH := 1.8
const SEEK := 14.0
const LEASH := 4.0
const ATTACK_EVERY := 1.2
const ATTACK_MULT := 0.35
const LIFETIME := 20.0

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var master: Combatant:
	get:
		return master if is_instance_valid(master) else null
var combatant: Combatant
var left := LIFETIME
var is_decoy := false
var might := 1.0 ## lo que le suman los conjuntos
var splash := 0.0 ## metros alrededor a los que también pega
var look: Node3D
var _cd := 0.5
var _gone := false

static func cap_of(owner_c: Combatant) -> int:
	var cap := BASE_CAP + int(owner_c.stats.get_stat(&"animas_max"))
	for flag: StringName in [&"leg_legion_inestable", &"leg_mit_legion"]:
		if owner_c.stats.has_flag(flag):
			cap += int(LegendaryHooks.param(owner_c, flag, "extra"))
	return cap

static func of(owner_c: Combatant) -> Array:
	return MagicUtil.tree().get_nodes_in_group(&"summons").filter(
		func(n: Node) -> bool: return (n as SummonAlly).master == owner_c and not (n as SummonAlly)._gone)

static func summon(owner_c: Combatant, at: Vector3) -> SummonAlly:
	var all := of(owner_c)
	var plain := all.filter(func(o: SummonAlly) -> bool: return o.splash <= 0.0 and o.left < INF) # ni el gigante ni el títere ceden su lugar
	for i in mini(plain.size(), all.size() - cap_of(owner_c) + 1):
		(plain[i] as SummonAlly).expire()
	var a := _make(owner_c, at, 40.0 + 12.0 * owner_c.level, SpellVfx.color_of(&"oscuridad"))
	a.add_to_group(&"summons")
	SpellVfx.summon(&"oscuridad", at)
	return a

## Señuelo: aguanta golpes y no ataca.
static func decoy(owner_c: Combatant, at: Vector3, seconds: float) -> SummonAlly:
	var a := _make(owner_c, at, owner_c.max_health() * 0.5, SpellVfx.color_of(&"arcano"))
	a.is_decoy = true
	a.left = seconds
	a.add_to_group(&"decoys")
	return a

static func _make(owner_c: Combatant, at: Vector3, life: float, color: Color) -> SummonAlly:
	var a := SummonAlly.new()
	a.master = owner_c
	a.collision_layer = 1 << 8
	a.collision_mask = 1
	a.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	a.set_meta(&"magic_movable", true)
	if owner_c.faction == Combatant.Faction.PLAYER:
		a.add_to_group(&"allies")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.4
	shape.shape = capsule
	shape.position.y = 0.9
	a.add_child(shape)
	var hurtbox := Area3D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 1 << (3 if owner_c.faction == Combatant.Faction.PLAYER else 4)
	hurtbox.collision_mask = 0
	hurtbox.add_child(shape.duplicate())
	a.add_child(hurtbox)
	var st := StatBlock.new()
	st.set_base(&"vida_max", life)
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(st, owner_c.level, owner_c.faction)
	a.combatant = c
	a.add_child(c)
	a.look = SpellVfx.anima(color)
	a.add_child(a.look)
	SpellVfx.effects_root().add_child(a)
	a.global_position = at
	c.died.connect(func(_h: HitInfo) -> void: a.expire())
	return a

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	if _gone:
		return
	left -= delta
	if left <= 0.0 or not is_instance_valid(master) or master.dead:
		expire()
		return
	if is_decoy or combatant.has_status(&"aturdido") or combatant.has_status(&"congelado"):
		return
	_cd -= delta
	var pos := global_position
	var foes := MagicUtil.hostiles(combatant.faction, pos, SEEK)
	var goal := master.world_position()
	var stop := LEASH
	if not foes.is_empty() and pos.distance_to(master.world_position()) < SEEK * 1.5:
		goal = foes[0].world_position()
		stop = REACH * 0.8
		if _cd <= 0.0 and pos.distance_to(goal) <= REACH + MagicUtil.radius_of(foes[0]):
			_cd = ATTACK_EVERY
			attack(foes[0])
	var d := goal - pos
	d.y = 0.0
	velocity = d.normalized() * SPEED * combatant.speed_mult() if d.length() > stop else Vector3.ZERO
	move_and_collide(velocity * delta)

func attack(target: Combatant) -> void:
	var mult := 1.0 + master.stats.get_stat(&"poder_invocacion_pct") / 100.0
	if master.stats.has_flag(&"leg_mit_legion"):
		mult *= 1.0 + LegendaryHooks.param(master, &"leg_mit_legion", "bono") / 100.0
	var near: Array[Combatant] = []
	if splash > 0.0:
		near = MagicUtil.hostiles(combatant.faction, target.world_position(), splash)
		SpellVfx.gear_burst(&"oscuridad", target.aim_point(), splash)
	else:
		near.append(target)
	for foe: Combatant in near:
		var h := HitInfo.make(combatant, MagicUtil.power(master) * ATTACK_MULT * mult * might, &"oscuridad", [&"invocacion"])
		h.direction = (foe.world_position() - global_position).normalized()
		SpellVfx.chain_arc(null, combatant.aim_point(), foe.aim_point())
		foe.receive(h)

func expire() -> void:
	if _gone:
		return
	_gone = true
	remove_from_group(&"summons")
	combatant.dead = true
	SpellVfx.death(&"oscuridad", global_position)
	if not is_decoy and is_instance_valid(master) and master.stats.has_flag(&"leg_legion_inestable"):
		var s := SpellFactory.build(&"oscuridad", &"area", &"ninguno", master)
		s.key = &""
		s.damage = MagicUtil.power(master) * LegendaryHooks.param(master, &"leg_legion_inestable", "dano")
		SpellEffects.explosion(master, master.faction, s, global_position + Vector3.UP,
			LegendaryHooks.param(master, &"leg_legion_inestable", "radio"))
	queue_free()
