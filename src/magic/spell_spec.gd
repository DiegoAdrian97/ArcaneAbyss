class_name SpellSpec
extends RefCounted
## Hechizo ya calculado para un lanzador.

var key: StringName
var technique := ""
var role := ""
var path := ""
var catalyst: StringName
var dash := Vector2.ZERO # distancia lateral y hacia delante
var stealth := 0.0
var combo := ""
var victims := {}
var resource_rewarded := false ## Una devolución por lanzamiento, no por pulso o por víctima.
var resonance: Dictionary = {}
var effect := ""
var physical := false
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
var mastery: int = 0 ## 0..3: cambia la forma y la estela de la técnica
var mine := false ## lo lanzó el jugador: sus partículas tienen prioridad
## Ataque básico del arma: % del maná total que devuelve al acertar (una vez por disparo).
var refund: float = 0.0
var basic: bool = false
var spent: float = 0.0
var valid: bool = false
var invalid_reason: StringName

# Las copias de MagicUtil comparten este diccionario durante un mismo lanzamiento.
var drain_left: Dictionary = {}

func start_absorption(c: Combatant) -> void:
	drain_left = {"hp": c.max_health() * (0.065 if form == &"area" else 0.045),
		"mana": spent * (0.35 if form == &"escudo" else 0.25)}

func drain_gain(pool: String, amount: float) -> float:
	var gain := clampf(amount, 0.0, float(drain_left.get(pool, 0.0)))
	drain_left[pool] = float(drain_left.get(pool, 0.0)) - gain
	return gain

## Golpe listo para resolver.
func make_hit(caster: Combatant, mult: float = 1.0) -> HitInfo:
	var h := HitInfo.make(caster, damage * mult, &"fisico" if physical else element, [&"hechizo", form])
	h.spell = self
	h.statuses = statuses.duplicate(true)
	return h
