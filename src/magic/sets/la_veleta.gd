extends SetPower
## La Veleta: el elemento cambia con el viento.

const ORDER: Array[StringName] = [&"fuego", &"hielo", &"electricidad", &"oscuridad"]
const NAMES: Array[String] = ["fuego", "hielo", "electricidad", "oscuridad"]
const TURN := 8.0
const PART := 0.2
const BLAST := 2.0
const RADIUS := 6.0
const MEMORY := 5.0
const EXTRA := 1.25

var _turn := 0
var _left := TURN
var _shown := -1.0
var _touched: Dictionary[int, Dictionary] = {} ## enemigo -> {elemento: cuándo}

func raw_hit(target: Combatant, h: HitInfo, r: HitResult) -> void:
	if h.tags.has(&"arma"):
		echo(target, r.final * PART, ORDER[_turn])

func boost(target: Combatant, h: HitInfo) -> float:
	if n < 6:
		return 1.0
	var seen: Dictionary = _touched.get_or_add(target.uid, {})
	if SpellFactory.ELEMENTS.has(h.element):
		seen[h.element] = me.clock
	return EXTRA if seen.values().filter(func(t: float) -> bool: return me.clock - t <= MEMORY).size() >= 2 else 1.0

func step(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		if n >= 4 and not foes(RADIUS).is_empty():
			blast(ORDER[_turn], pos(), RADIUS, power() * BLAST)
		_turn = (_turn + 1) % ORDER.size()
		_left = TURN
		_shown = -1.0
	if ceilf(_left) != _shown: # el cartel del HUD, una vez por segundo
		_shown = ceilf(_left)
		buff(&"cj_la_veleta_2", {}, _left, "Veleta: " + NAMES[_turn])
