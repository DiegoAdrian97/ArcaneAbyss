extends SetPower
## Nube Negra: un rayo que te sigue.

const EVERY := 2.0
const RANGE := 9.0
const BOLT := 1.8
const AREA := 3.0
const BIG := 3
const CRIT_CD := 0.5

var _cloud: Node3D
var _wait := 0.0
var _count := 0

func raw_hit(_target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if n >= 6 and r.crit and cool(&"cj_nube_negra_6", CRIT_CD):
		_bolt()

func step(delta: float) -> void:
	if n < 4:
		return
	if not is_instance_valid(_cloud):
		var c := VfxNode.new()
		VfxElements.flare(c, &"electricidad", 0.45, 1.2)
		VfxParticles.add(c, &"mist", &"electricidad", 0.7, 0.5, 0.6)
		_cloud = keep(c, pos() + Vector3(0.0, 2.6, 0.0))
	_cloud.global_position = _cloud.global_position.lerp(pos() + Vector3(0.0, 2.6, 0.0), minf(1.0, delta * 4.0))
	_wait -= delta
	if _wait <= 0.0:
		_wait = EVERY
		_bolt()

func _bolt() -> void:
	var list := foes(RANGE)
	if list.is_empty():
		return
	var f: Combatant = list[0]
	_count += 1
	arc(&"electricidad", pos() + Vector3(0.0, 2.6, 0.0), f.aim_point())
	if n >= 6 and _count % BIG == 0:
		SpellVfx.storm_strike(&"electricidad", f.world_position())
		for o: Combatant in foes(AREA, f.world_position()):
			strike(o, power() * BOLT * 2.0, &"electricidad")
	else:
		strike(f, power() * BOLT, &"electricidad")
