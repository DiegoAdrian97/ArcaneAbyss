class_name UltimateForm
extends Ultimate
## Forma elemental: 12 s de vuelo (flag "vuelo"), cuerpo transformado, descargas y aura.

const SECONDS := 12.0
const SOURCE := &"forma_elemental"
const BOLT_EVERY := 0.45
const BOLT_MULT := 1.4
const AURA_EVERY := 0.5
const AURA_MULT := 0.7
const AURA_RADIUS := 3.5
const BLAST_MULT := 4.0

var _bolt := 0.2
var _aura := 0.0
var _visual: Node3D

func _begin(_origin: Vector3, _dir: Vector3) -> void:
	left = SECONDS
	_apply_buffs()
	if Look.tiene(role):
		_visual = Look.forma(role, spec.color)
		owner_c.body().add_child(_visual)
	else:
		_visual = SpellVfx.elemental_form(element, owner_c.body())
	MagicUtil.sfx("transformacion", owner_c.world_position())
	blast(owner_c.aim_point(), 6.0, BLAST_MULT)

## El stat block se reconstruye al cambiar equipo: se repone si se perdió.
func _apply_buffs() -> void:
	var st := owner_c.stats
	if st.has_flag(&"vuelo"):
		return
	st.add_flag(SOURCE, &"vuelo")
	st.add_flag(SOURCE, &"forma_elemental")
	st.add_mod(SOURCE, &"vel_mov", 40.0)
	st.add_mod(SOURCE, &"armadura", 50.0)
	st.add_mod(SOURCE, &"resist_" + element, 60.0)

func _update(delta: float) -> void:
	_apply_buffs()
	global_position = owner_c.world_position()
	_bolt -= delta
	if _bolt <= 0.0:
		_bolt += BOLT_EVERY
		for c: Combatant in foes(global_position, 20.0).slice(0, 2):
			attack(owner_c.aim_point(), c.aim_point() - owner_c.aim_point())
	_aura -= delta
	if _aura <= 0.0:
		_aura += AURA_EVERY
		wave(global_position, AURA_RADIUS)
		for c: Combatant in foes(global_position, AURA_RADIUS):
			strike(c, AURA_MULT, global_position)

## Ataque de la forma: el jugador lo usa como ataque principal mientras dura.
func attack(origin: Vector3, dir: Vector3) -> void:
	var s := MagicUtil.copy_spec(spec)
	s.form = &"proyectil"
	s.damage *= BOLT_MULT
	s.basic = true
	s.refund = Formulas.basic_mana_back(100.0)
	s.speed = 38.0
	s.range = Formulas.MAX_CAST_RANGE
	s.radius = 0.3
	SpellProjectile.spawn(owner_c, s, origin, dir, {"plain": true})
	MagicUtil.sfx("lanzar_%s" % element, origin, -6.0)

func _end() -> void:
	SpellVfx.release(_visual)
	if is_instance_valid(owner_c):
		owner_c.stats.remove_source(SOURCE)
