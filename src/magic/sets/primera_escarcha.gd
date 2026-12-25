extends SetPower
## Primera Escarcha: carámbanos y estatuas.

const CHILLED := 1.2
const EVERY := 3
const LENGTH := 10.0
const WIDTH := 1.2
const SHARD := 1.5
const STATUE := 4.0
const STATUES := 3
const BOOM := 1.5
const BOOM_RADIUS := 4.0

var _count := 0
var _statues: Array[Dictionary] = []

func boost(target: Combatant, _hit: HitInfo) -> float:
	return CHILLED if target.has_status(&"helado") or target.has_status(&"congelado") else 1.0

func hit(target: Combatant, _hit: HitInfo, _r: HitResult) -> void:
	if n < 4:
		return
	_count += 1
	if _count % EVERY != 0:
		return
	var from := target.world_position()
	var dir := from - pos()
	dir = Vector3(dir.x, 0.0, dir.z).normalized()
	from += Vector3.UP
	var to := from + dir * LENGTH
	fly(&"hielo", pos() + Vector3.UP, to, 0.35)
	for f: Combatant in foes(LENGTH + 1.0, target.world_position()):
		if MagicUtil.segment_hit(f, from, to, WIDTH) >= 0.0:
			strike(f, power() * SHARD, &"hielo", [{"id": &"helado", "seconds": 4.0, "potency": 30.0}])

func kill(target: Combatant, _hit: HitInfo) -> void:
	if n >= 6 and _statues.size() < STATUES and (target.has_status(&"helado") or target.has_status(&"congelado")):
		var at := target.world_position()
		_statues.append({"node": SummonAlly.decoy(me, at, STATUE), "at": at, "left": STATUE})
		SpellVfx.gear_burst(&"hielo", at + Vector3.UP, 1.0)

func step(delta: float) -> void:
	for s: Dictionary in _statues.duplicate():
		s.left -= delta
		if s.left <= 0.0 or not is_instance_valid(s.node) or (s.node as SummonAlly).combatant.dead:
			_statues.erase(s)
			dismiss(s.node)
			blast(&"hielo", s.at, BOOM_RADIUS, power() * BOOM, [{"id": &"helado", "seconds": 4.0, "potency": 60.0}])

func off() -> void:
	for s: Dictionary in _statues:
		dismiss(s.node)
	_statues.clear()
	super()
