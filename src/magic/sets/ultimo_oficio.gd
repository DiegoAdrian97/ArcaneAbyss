extends SetPower
## El Último Oficio: remata.

const LOW := 0.35
const BONUS := 1.5
const STAMINA := 0.25
const MANA := 15.0
const EXECUTE := 0.12
const BLEED := 0.6
const SECONDS := 5.0
const RADIUS := 3.0

func boost(target: Combatant, _hit: HitInfo) -> float:
	return BONUS if target.health < target.max_health() * LOW else 1.0

func kill(_target: Combatant, _hit: HitInfo) -> void:
	if n >= 4:
		me.stamina = minf(me.max_stamina(), me.stamina + me.max_stamina() * STAMINA)
		me.restore_mana(MANA)

func raw_hit(target: Combatant, _hit: HitInfo, _r: HitResult) -> void:
	if n < 6 or target.dead or target.boss or not target.has_status(&"sangrado") or target.health >= target.max_health() * EXECUTE:
		return
	SpellVfx.gear_burst(&"sangre", target.aim_point(), 1.6)
	for f: Combatant in foes(RADIUS, target.world_position()):
		if f != target:
			afflict(f, &"sangrado", power() * BLEED, SECONDS)
	fx.strike(target, target.health + target.shield + 1.0, &"fisico_dot", [], [&"reflejo", &"dot"]) # justo lo que le queda: de más cargaría la definitiva
