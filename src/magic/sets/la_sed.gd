extends SetPower
## La Sed: sangra, y lo que sobra de curación queda de escudo.

const BLEED := 0.4
const SECONDS := 5.0
const LOW := 0.5
const BONUS := 35.0
const STEAL := 4.0
const CAP := 0.25
const BOOM := 3.0
const RADIUS := 4.0

var _blood := 0.0 ## escudo de sangre que queda
var _peak := 0.0

func hit(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if not target.dead:
		afflict(target, &"sangrado", r.final * BLEED, SECONDS)

## Lo que queda de sangre: primero se gasta la del hechizo de escudo, si hay uno.
func _own() -> float:
	var s := SpellShield.of(me)
	return clampf(me.shield - (s.remaining if s else 0.0), 0.0, _blood)

func step(_delta: float) -> void:
	_blood = _own()
	if n >= 4 and me.health < me.max_health() * LOW:
		buff(&"cj_la_sed_4", {&"dano_total_pct": BONUS, &"robo_vida": STEAL}, 0.3, "Con sed")
	else:
		unbuff(&"cj_la_sed_4")

func overheal(amount: float) -> void:
	var add := minf(amount, me.max_health() * CAP - _blood)
	if n >= 6 and add > 0.0:
		me.add_shield(add)
		_blood += add
		_peak = maxf(_peak, _blood)

func hurt(_hit: HitInfo, r: HitResult) -> void:
	if _peak <= 0.0 or r.absorbed <= 0.0:
		return
	_blood = _own()
	if _blood <= 0.01:
		var amount := _peak * BOOM
		_peak = 0.0
		_blood = 0.0
		SpellVfx.gear_burst(&"sangre", pos() + Vector3.UP, RADIUS)
		for f: Combatant in foes(RADIUS):
			strike(f, amount, &"fisico_dot")

func off() -> void:
	me.add_shield(-minf(_blood, me.shield))
	_blood = 0.0
	_peak = 0.0
	super()
