extends SetPower
## Pluma de Fénix: un ave y una segunda vez.

const EVERY := 8.0
const LENGTH := 12.0
const WIDTH := 1.5
const BIRD := 2.0
const BURN := 0.5
const REBIRTH := 0.35
const BOOM_RADIUS := 8.0
const BOOM := 4.0
const CD := 120.0

var _reborn := false

func cast(spec: SpellSpec) -> void:
	if n >= 4 and spec.element == &"fuego" and cool(&"cj_pluma_fenix_4", EVERY):
		var dir := me.forward()
		dir = Vector3(dir.x, 0.0, dir.z).normalized()
		var from := pos() + Vector3.UP
		var to := from + dir * LENGTH
		fly(&"fuego", from, to, 0.7)
		for f: Combatant in foes(LENGTH + 1.0):
			if MagicUtil.segment_hit(f, from, to, WIDTH) >= 0.0:
				strike(f, power() * BIRD, &"fuego", [over_time(&"quemado", power() * BURN, 4.0)])

func last_stand() -> bool:
	_reborn = n >= 6 and cool(&"cj_pluma_fenix_6", CD)
	return _reborn

func hurt(_hit: HitInfo, _r: HitResult) -> void:
	if _reborn:
		_reborn = false
		me.heal(me.max_health() * REBIRTH - me.health)
		blast(&"fuego", pos(), BOOM_RADIUS, power() * BOOM)
