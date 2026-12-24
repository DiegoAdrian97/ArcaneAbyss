class_name Espectro
extends Enemy
## Alterna fase etérea (casi no recibe daño) y vulnerable, con aviso visual y sonoro. Drena maná.

const ETHEREAL_TIME := 3.0
const VULNERABLE_TIME := 5.0
const ETHEREAL_MULT := 0.25
const MANA_DRAIN := 14.0

var ethereal: bool = false
var _phase_time: float = 0.0

func tick_extra(delta: float) -> void:
	if target == null:
		if ethereal:
			_set_ethereal(false)
		return
	_phase_time += delta
	if _phase_time >= (ETHEREAL_TIME if ethereal else VULNERABLE_TIME):
		_set_ethereal(not ethereal)

func _set_ethereal(on: bool) -> void:
	ethereal = on
	_phase_time = 0.0
	for m in EnemyFx.meshes(model):
		m.transparency = 0.7 if on else 0.0
	EnemyFx.sound(self, "espectro_idle" if on else "espectro_alerta", global_position)
	EnemyFx.burst(self, combatant.aim_point(), Color(0.3, 0.8, 1.0) if on else Color(1.0, 0.9, 0.7), 28, 3.0)

func filter_hit(hit: HitInfo) -> bool:
	if ethereal:
		hit.amount *= ETHEREAL_MULT
		hit.statuses.clear()
	return super(hit)

func on_dealt(r: HitResult, c: Combatant, a: Dictionary) -> void:
	super(r, c, a)
	if r.final > 0.0 and c.max_mana() > 0.0:
		var drained := minf(c.mana, MANA_DRAIN)
		c.mana -= drained
		c.last_mana_spend = c.clock
		c.resources_changed.emit()
		combatant.heal(drained * 0.5)
