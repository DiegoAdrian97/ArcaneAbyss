extends SetPower
## Rosal de Cementerio: el escudo pincha.

const REFLECT := 0.8
const RADIUS := 3.5
const TICK := 0.5
const THORN := 0.45
const SLOW := 40.0
const BOOM := 2.5
const BOOM_RADIUS := 4.0

var _soaked := 0.0
var _wait := 0.0
var _bush: Array[Node3D] = []

func hurt(h: HitInfo, r: HitResult) -> void:
	if r.absorbed <= 0.0:
		return
	_soaked += r.absorbed
	if is_instance_valid(h.source) and h.source != me:
		strike(h.source, r.absorbed * REFLECT, &"fisico")

func step(delta: float) -> void:
	var up := me.shield > 0.01
	if up and n >= 4:
		while _bush.size() < 5:
			_bush.append(mote(&"zarza", 0.2))
		orbit(_bush, 1.6, 0.3, 1.2)
		_wait -= delta
		if _wait <= 0.0:
			_wait = TICK
			for f: Combatant in foes(RADIUS):
				strike(f, power() * THORN, &"fisico")
				chill(f, SLOW)
	elif not _bush.is_empty():
		for node: Node3D in _bush:
			drop(node)
		_bush.clear()
	if not up and _soaked > 0.0:
		if n >= 6:
			SpellVfx.gear_burst(&"zarza", pos() + Vector3.UP, BOOM_RADIUS)
			for f: Combatant in foes(BOOM_RADIUS):
				strike(f, _soaked * BOOM, &"fisico")
		_soaked = 0.0
