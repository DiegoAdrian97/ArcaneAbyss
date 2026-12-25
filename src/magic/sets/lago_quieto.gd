extends SetPower
## Lago Quieto: frío alrededor y helada cada tanto.

const COLD := 5.0
const CHILL := 8.0 ## por medio segundo
const BITE := 0.2 ## del poder, por medio segundo
const EVERY := 10.0
const FROST := 7.0
const FREEZE := 2.0
const BONUS := 1.3
const WEAK := 4.0

var _wait := 0.0
var _frost := 0.0
var _weak: Dictionary[int, float] = {} ## enemigo -> hasta cuándo recibe más

func boost(target: Combatant, _hit: HitInfo) -> float:
	return BONUS if _weak.get(target.uid, -1.0) > me.clock else 1.0

func step(delta: float) -> void:
	if n < 4:
		return
	_wait -= delta
	_frost -= delta
	if _wait > 0.0:
		return
	_wait = 0.5
	for f: Combatant in foes(COLD):
		strike(f, power() * BITE, &"hielo")
		if not f.has_status(&"congelado"):
			f.apply_status(&"helado", 2.0, CHILL, me)
	if n < 6 or _frost > 0.0:
		return
	var list := foes(FROST)
	if list.is_empty():
		return
	_frost = EVERY
	_weak.clear()
	SpellVfx.gear_burst(&"hielo", pos() + Vector3.UP, FROST)
	for f: Combatant in list:
		f.apply_status(&"congelado", FREEZE, 0.0, me)
		_weak[f.uid] = me.clock + WEAK
