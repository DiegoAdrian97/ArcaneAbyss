class_name SpellSpec
extends RefCounted
## Hechizo ya calculado para un lanzador.

var key: StringName
var name: String
var description: String
var element: StringName
var form: StringName
var modifier: StringName
## Daño por impacto, con poder mágico y bonos estáticos incluidos.
var damage: float = 0.0
var cost: float = 0.0
var cooldown: float = 0.0
var range: float = 0.0
var radius: float = 0.0
var duration: float = 0.0
var speed: float = 0.0
var tick: float = 0.0
var max_targets: int = 1
var jumps: int = 0
var jump_falloff: float = 0.0
## Fracción del daño convertida en vida/maná.
var absorb: float = 0.0
## Puntos de escudo (forma escudo).
var shield: float = 0.0
## Proyectiles por lanzamiento.
var count: int = 1
## [{id, seconds, potency}]
var statuses: Array[Dictionary] = []
var color: Color = Color.WHITE
var tier: int = 0
## Ataque básico del arma: % del maná total que devuelve al acertar (una vez por disparo).
var refund: float = 0.0
var basic: bool = false
var spent: float = 0.0
var valid: bool = false
var invalid_reason: StringName

## Golpe listo para resolver.
func make_hit(caster: Combatant, mult: float = 1.0) -> HitInfo:
	var h := HitInfo.make(caster, damage * mult, element, [&"hechizo", form])
	h.spell = self
	h.statuses = statuses.duplicate(true)
	return h
