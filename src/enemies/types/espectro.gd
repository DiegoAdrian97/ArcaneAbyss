class_name Espectro
extends Enemy
## Alterna fase etérea (casi no recibe daño) y vulnerable, con aviso visual y sonoro. Drena maná.

const ETHEREAL_TIME := 3.0
const VULNERABLE_TIME := 5.0
const ETHEREAL_MULT := 0.25
const MANA_DRAIN := 14.0
## Traslúcido pero siempre a la vista: en la cripta, más transparencia que esto lo vuelve invisible.
const ETHEREAL_ALPHA := 0.3
const ETHEREAL_GLOW := Color(0.45, 1.5, 2.2)

var ethereal: bool = false
var _phase_time: float = 0.0
var _solid_tint: Color
var _light: OmniLight3D

func _ready() -> void:
	super()
	_solid_tint = tint
	_light = OmniLight3D.new()
	_light.light_color = Color(0.35, 0.8, 1.0)
	_light.light_energy = 1.6
	_light.omni_range = 4.5
	_light.position.y = 1.2
	_light.visible = false
	add_child(_light)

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
		m.transparency = ETHEREAL_ALPHA if on else 0.0
	tint = ETHEREAL_GLOW if on else _solid_tint
	_light.visible = on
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
