extends SetPower
## El Pararrayos: junta golpes y los devuelve.

const EVERY := 5
const RADIUS := 5.0
const WAVE := 1.2
const STUN := 0.4
const NEAR := 8.0
const SHARE := 0.2

var _count := 0

func hit(_target: Combatant, _hit: HitInfo, _r: HitResult) -> void:
	_charge()

func hurt(h: HitInfo, r: HitResult) -> void:
	if r.final > 0.0 and not h.tags.has(&"dot"):
		_charge()

func _charge() -> void:
	if n < 4:
		return
	_count += 1
	if _count < EVERY:
		return
	_count = 0
	SpellVfx.gear_burst(&"electricidad", pos() + Vector3.UP, RADIUS)
	for f: Combatant in foes(RADIUS):
		strike(f, power() * WAVE, &"electricidad", [{"id": &"aturdido", "seconds": STUN, "potency": 0.0},
			{"id": &"electrizado", "seconds": 4.0, "potency": 0.0}])

func taken(h: HitInfo, amount: float) -> float:
	if n < 6 or amount <= 0.0 or h.tags.has(&"dot"):
		return amount
	var live := foes(NEAR).filter(func(f: Combatant) -> bool: return f.has_status(&"electrizado"))
	if live.is_empty():
		return amount
	for f: Combatant in live:
		arc(&"electricidad", me.aim_point(), f.aim_point())
		strike(f, amount * SHARE, &"electricidad")
	return amount * (1.0 - SHARE)
