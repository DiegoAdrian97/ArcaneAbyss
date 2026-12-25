extends SetPower
## Dínamo: acelera mientras no se pare.

const TOP := 10
const SPEED := 3.0
const HOLD := 2.0
const EVERY := 1.0
const BOLT := 2.0
const RANGE := 10.0
const JUMPS := 2
const JUMP_REACH := 7.0
const JUMP := 0.6

var _current := 0
var _wait := 0.0

func hit(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if n < 4:
		return
	_current = mini(_current + 1, TOP)
	buff(&"cj_dinamo_4", {&"vel_ataque": SPEED * _current, &"vel_lanzamiento": SPEED * _current}, HOLD, "Corriente", _current)
	if n < 6 or _current < TOP:
		return
	var left := JUMPS
	for f: Combatant in foes(JUMP_REACH, target.world_position()):
		if f != target and left > 0:
			left -= 1
			arc(&"electricidad", target.aim_point(), f.aim_point())
			strike(f, r.final * JUMP, &"electricidad")

func step(delta: float) -> void:
	if _current > 0 and not GameSession.buffs.has(&"cj_dinamo_4"):
		_current = 0
	_wait -= delta
	if n < 6 or _current < TOP or _wait > 0.0:
		return
	_wait = EVERY
	var list := foes(RANGE)
	if not list.is_empty():
		var f: Combatant = list[CombatResolver.rng.randi() % list.size()]
		SpellVfx.storm_strike(&"electricidad", f.world_position())
		strike(f, power() * BOLT, &"electricidad")
