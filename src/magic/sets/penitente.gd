extends SetPower
## El Penitente: cuanto peor, mejor.

const PER := 2.0 ## % de vida perdida por cada 1 % de daño
const TOP := 40
const PRICE := 0.5
const BLOOD_DAMAGE := 1.4
const BLEED := 0.4
const SECONDS := 5.0
const SAFE := 4.0
const FURY := 80.0
const CD := 90.0

var _safe_until := -1.0

func step(_delta: float) -> void:
	var bonus := mini(TOP, int((1.0 - me.health / me.max_health()) * 100.0 / PER))
	if bonus > 0:
		buff(&"cj_penitente_2", {&"dano_total_pct": float(bonus)}, 0.3, "Penitencia", bonus)
	else:
		unbuff(&"cj_penitente_2")

func can_pay_blood() -> bool:
	return n >= 4

func bleed(cost: float) -> bool:
	if n < 4:
		return false
	me.health = maxf(1.0, me.health - cost * PRICE)
	me.health_changed.emit(me.health, me.max_health())
	return true

func pay_blood(spec: SpellSpec, cost: float) -> SpellSpec:
	if not bleed(cost):
		return spec
	var s := MagicUtil.copy_spec(spec)
	s.damage *= BLOOD_DAMAGE
	s.statuses.append(over_time(&"sangrado", s.damage * BLEED, SECONDS))
	return s

func last_stand() -> bool:
	if n < 6 or not cool(&"cj_penitente_6", CD):
		return false
	_safe_until = me.clock + SAFE
	buff(&"cj_penitente_6", {&"dano_total_pct": FURY}, SAFE, "Sin pecado")
	SpellVfx.gear_burst(&"sangre", pos() + Vector3.UP, 2.5)
	return true

func taken(_hit: HitInfo, amount: float) -> float:
	return 0.0 if me.clock < _safe_until else amount
