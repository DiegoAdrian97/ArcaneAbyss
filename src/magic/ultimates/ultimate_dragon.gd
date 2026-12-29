class_name UltimateDragon
extends Ultimate
## Dragón: invoca al dragón espectral del elemento dominante.

const SECONDS := 15.0

var dragon: DragonAlly
var _court: VfxNode

func _begin(_origin: Vector3, _dir: Vector3) -> void:
	left = SECONDS
	spec.damage = MagicUtil.power(owner_c) * (1.0 + owner_c.stats.get_stat(&"poder_invocacion_pct") / 100.0)
	dragon = DragonAlly.summon(owner_c, spec, SECONDS)
	blast(owner_c.aim_point(), 7.0, 3.0)
	if Look.tiene(role):
		_court = Look.cortejo(role, spec.color)
		add_child(_court)

func _update(_delta: float) -> void:
	if is_instance_valid(_court) and is_instance_valid(dragon):
		_court.global_position = dragon.global_position

func _end() -> void:
	SpellVfx.release(dragon)
	SpellVfx.release(_court)
