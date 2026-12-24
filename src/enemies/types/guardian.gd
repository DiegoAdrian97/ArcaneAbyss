class_name Guardian
extends Enemy
## Blindado por delante, lento para girar; el núcleo de la espalda recibe ×2,2.

const WEAK_MULT := 2.2
const FRONT_MULT := 0.6

func _ready() -> void:
	super()
	turn_speed = 1.7

func core_position() -> Vector3:
	var h: float = get_meta(&"height", 2.4)
	return global_position + Vector3.UP * h * 0.62 - facing() * h * 0.2

## Golpe al núcleo: el que viaja en la misma dirección en que mira el guardián (viene de atrás).
# shortcut: la magia informa el centro como punto de impacto; usar la zona exacta cuando mande el hurtbox.
func hits_core(hit: HitInfo) -> bool:
	var d := hit.direction
	if d == Vector3.ZERO and is_instance_valid(hit.source):
		d = global_position - hit.source.world_position()
	d.y = 0.0
	return d.length_squared() > 0.001 and facing().dot(d.normalized()) > 0.5

func filter_hit(hit: HitInfo) -> bool:
	if not hit.tags.has(&"dot"):
		if hits_core(hit):
			hit.amount *= WEAK_MULT
			hit.tags.append(&"punto_debil")
			EnemyFx.burst(self, core_position(), Color(1.0, 0.7, 0.2), 20, 5.0)
		elif is_frontal(hit):
			hit.amount *= FRONT_MULT
	return super(hit)
