class_name UltimateStorm
extends Ultimate
## Tormenta devastadora: cubre toda la zona; descargas continuas y ondas que arrasan.

const SECONDS := 10.0
const RADIUS := 22.0
const STRIKE_EVERY := 0.12
const STRIKE_MULT := 3.0
const STRIKE_RADIUS := 3.0
const WAVE_EVERY := 2.5
const WAVE_MULT := 5.0

var _strike := 0.0
var _wave := 1.0
var _n := 0

func _begin(_origin: Vector3, _dir: Vector3) -> void:
	left = SECONDS
	add_child(Look.techo(role, spec.color, RADIUS) if Look.tiene(role) else SpellVfx.storm(element, RADIUS))
	MagicUtil.loop_sfx("tormenta_bucle", self)

func _update(delta: float) -> void:
	global_position = owner_c.world_position()
	var found := foes(global_position, RADIUS)
	_strike -= delta
	while _strike <= 0.0:
		_strike += STRIKE_EVERY
		_n += 1
		var at := global_position + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * RADIUS
		if not found.is_empty() and _n % 2 == 0:
			at = found[_n / 2 % found.size()].world_position()
		if Look.tiene(role):
			Look.descarga(role, spec.color, at)
		else:
			SpellVfx.storm_strike(element, at)
		for c: Combatant in foes(at, STRIKE_RADIUS):
			strike(c, STRIKE_MULT, at)
		if _n % 4 == 0:
			MagicUtil.sfx("trueno", at)
	_wave -= delta
	if _wave <= 0.0:
		_wave += WAVE_EVERY
		wave(global_position, RADIUS)
		for c: Combatant in foes(global_position, RADIUS):
			strike(c, WAVE_MULT, global_position)
		MagicUtil.shake(1.0, 0.4)
		EventBus.screen_flash.emit(spec.color, 0.3)
