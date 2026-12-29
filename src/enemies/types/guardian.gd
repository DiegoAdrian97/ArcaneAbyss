class_name Guardian
extends Enemy
## Blindado por delante, lento para girar; el núcleo de la espalda recibe ×2,2.

const WEAK_MULT := 2.2
const FRONT_MULT := 0.6

var core: Destructible
var core_broken := false

func _ready() -> void:
	super()
	turn_speed = 1.7
	var h: float = get_meta(&"height", 2.4)
	# Delante del sello del pecho y asomado del cuerpo (si no, no se le puede pegar). Rojo y con dos aros en cruz
	# para que no se confunda con la insignia. El de la espalda sigue rindiendo ×2,2.
	var front := -float(get_meta(&"hit_radius", 0.75)) * 1.25
	core = WeakPoint.create(self, Vector3(0, h * 0.71, front), def.base_hp * 0.25, Color(1.0, 0.1, 0.08))
	var cross := BossKit.ring(0.34, BossKit.glow(Color(1.0, 0.1, 0.08)))
	cross.position.y = 0.45
	cross.rotation.z = PI * 0.5
	core.add_child(cross)
	core.destroyed.connect(_on_core_broken)
	combatant.died.connect(func(_hit: HitInfo) -> void:
		if is_instance_valid(core):
			core.queue_free())

## Sin núcleo se desarma un rato y ya no puede pisotear ni embestir.
func _on_core_broken(_part: Destructible) -> void:
	core_broken = true
	EventBus.toast.emit("¡Rompiste el núcleo del guardián!", &"bien")
	_stagger()
	stagger_time = 3.5

func can_use(a: Dictionary) -> bool:
	if core_broken and String(a.get("id", "")) in ["pisoton", "embestida"]:
		return false
	return super(a)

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
