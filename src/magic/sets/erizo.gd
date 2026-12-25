extends SetPower
## Paño de Erizo: púas al esquivar.

const NEAR := 3.0
const FAR := 5.0
const SPIKE := 2.0
const STUCK := 5
const BURST_RADIUS := 3.5
const BURST := 4.0

var _stuck: Dictionary[int, int] = {}

func dodge() -> void:
	_volley(NEAR, 1)

func evaded() -> void:
	if n >= 4 and cool(&"cj_erizo_4", 0.4):
		_volley(FAR, 2)

func _volley(radius: float, spikes: int) -> void:
	SpellVfx.gear_burst(&"zarza", pos() + Vector3.UP * 0.6, radius)
	for f: Combatant in foes(radius):
		strike(f, power() * SPIKE * spikes, &"fisico")
		if n < 6:
			continue
		_stuck[f.uid] = _stuck.get(f.uid, 0) + spikes
		if _stuck[f.uid] >= STUCK:
			_stuck.erase(f.uid)
			SpellVfx.gear_burst(&"zarza", f.aim_point(), BURST_RADIUS)
			for o: Combatant in foes(BURST_RADIUS, f.world_position()):
				if o != f:
					strike(o, power() * BURST, &"fisico")
