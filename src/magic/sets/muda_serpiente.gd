extends SetPower
## Muda de Serpiente: contagio y mordida.

const SPREAD := 5.0
const EVERY := 1.0
const STUN := 1.0
const BITE := 1.8 ## del poder, en veneno
const SECONDS := 5.0
const NEAR := 12.0
const PER := 6.0
const TOP := 8

var _wait := 0.0
var _count_wait := 0.0

func raw_hit(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if n >= 6 and not target.dead and target.health + r.final >= target.max_health() - 0.5:
		target.apply_status(&"aturdido", STUN, 0.0, me)
		afflict(target, &"envenenado", power() * BITE, SECONDS)
		SpellVfx.gear_burst(&"veneno", target.aim_point(), 1.0)

func step(delta: float) -> void:
	if n < 4:
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = EVERY
		_spread()
	_count_wait -= delta
	if n >= 6 and _count_wait <= 0.0:
		_count_wait = 0.5
		var sick := mini(foes(NEAR).filter(func(f: Combatant) -> bool: return f.has_status(&"envenenado")).size(), TOP)
		if sick > 0:
			buff(&"cj_muda_serpiente_6", {&"dano_total_pct": PER * sick}, 0.8, "Muda", sick)

func _spread() -> void:
	var list := foes(NEAR) # una sola búsqueda
	for f: Combatant in list:
		if not f.has_status(&"envenenado"):
			continue
		for o: Combatant in list:
			if not o.has_status(&"envenenado") and o.world_position().distance_to(f.world_position()) <= SPREAD:
				var e: Dictionary = f.statuses[&"envenenado"]
				# El bono de veneno ya está en lo que se copia: se descuenta para que no crezca a cada salto.
				o.apply_status(&"envenenado", e.time, e.potency / (1.0 + me.stats.get_stat(&"dano_veneno_pct") / 100.0), me)
				arc(&"veneno", f.aim_point(), o.aim_point())
				return
