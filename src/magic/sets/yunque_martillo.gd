extends SetPower
## Yunque y Martillo: se calienta bloqueando.

const ARMOR := 0.25
const TOP := 5
const PER_CHARGE := 1.5
const RADIUS := 2.5
const HOT := 6.0
const RING := 3.0
const RING_DAMAGE := 0.3
const BURN := 0.2
const TICK := 0.5
const GUARD := 0.75

var _charge := 0
var _hot := 0.0
var _wait := 0.0
var _ring: Array[Node3D] = []

func raw_hit(target: Combatant, h: HitInfo, _r: HitResult) -> void:
	if h.tags.has(&"arma"):
		strike(target, me.stats.get_stat(&"armadura") * ARMOR, &"fuego")
	if _charge == 0:
		return
	var c := _charge
	_charge = 0
	unbuff(&"cj_yunque_martillo_4")
	blast(&"fuego", target.world_position(), RADIUS + 0.2 * c, power() * PER_CHARGE * c)
	if c >= TOP and n >= 6:
		_hot = HOT
		buff(&"cj_yunque_martillo_6", {}, HOT, "Incandescente")
		while _ring.size() < 6:
			_ring.append(mote(&"fuego", 0.3))

func hurt(_hit: HitInfo, r: HitResult) -> void:
	if n >= 4 and (r.blocked or r.parried):
		_charge = mini(_charge + 1, TOP)
		buff(&"cj_yunque_martillo_4", {}, 3600.0, "Al Rojo", _charge)

func taken(_hit: HitInfo, amount: float) -> float:
	return amount * GUARD if _hot > 0.0 else amount

func step(delta: float) -> void:
	if _hot <= 0.0:
		return
	_hot -= delta
	orbit(_ring, RING * 0.8, 0.4, 4.0)
	_wait -= delta
	if _wait <= 0.0:
		_wait = TICK
		for f: Combatant in foes(RING):
			strike(f, power() * RING_DAMAGE, &"fuego", [over_time(&"quemado", power() * BURN, 3.0)])
	if _hot <= 0.0:
		for node: Node3D in _ring:
			drop(node)
		_ring.clear()
