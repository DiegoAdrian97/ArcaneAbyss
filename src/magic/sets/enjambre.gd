extends SetPower
## El Enjambre: avispas que pican solas.

const CHANCE := 0.3
const STING := 0.4 ## parte del poder
const POISON := 0.5 ## del pinchazo, en veneno
const SECONDS := 4.0
const RANGE := 9.0
const WASPS := 6
const EVERY := 1.0
const HURT_CD := 0.5

var _swarm: Array[Node3D] = []
var _wait := 0.0
var _loose := 0 ## avispas por soltar: salen de a una, así una muerte no encadena en el mismo golpe

func hit(_target: Combatant, _hit: HitInfo, _r: HitResult) -> void:
	if chance(CHANCE):
		_sting()

func kill(target: Combatant, _hit: HitInfo) -> void:
	if n >= 6 and target.has_status(&"envenenado"):
		_loose += 3

func hurt(h: HitInfo, r: HitResult) -> void:
	if n >= 6 and r.final > 0.0 and not h.tags.has(&"dot") and cool(&"cj_enjambre_6", HURT_CD):
		_loose += 1

func step(delta: float) -> void:
	if _loose > 0:
		_loose -= 1
		_sting()
	if n < 4:
		return
	while _swarm.size() < WASPS:
		_swarm.append(mote(&"veneno", 0.09))
	orbit(_swarm, 1.1, 1.3, 3.5)
	_wait -= delta
	if _wait <= 0.0:
		_wait = EVERY
		_sting()

func _sting() -> void:
	var list := foes(RANGE)
	if list.is_empty():
		return
	var f: Combatant = list[CombatResolver.rng.randi() % list.size()]
	arc(&"veneno", pos() + Vector3.UP * 1.3, f.aim_point())
	strike(f, power() * STING, &"veneno", [over_time(&"envenenado", power() * STING * POISON, SECONDS)])
