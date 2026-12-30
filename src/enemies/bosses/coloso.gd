class_name BossColoso
extends Boss
## Coloso Prismático: placas de cristal que hay que romper, rayos refractados y golpes de gravedad.

const PLATE_HP := 70.0
const PLATED_MULT := 0.3
const PLATE_COUNT := 4

var plates: Array[Destructible] = []
var crystals: Array[Vector3] = []

func _ready() -> void:
	super()
	turn_speed = 2.0
	intro_line = "La montaña afina. Vos desafinás."
	phase_lines = {2: "El cristal vuelve a crecer.", 3: "Resonancia total."}

func apply_alternate() -> void:
	super()
	display_name = "Coloso Prismático Fracturado"

func start_fight(c: Combatant) -> void:
	var was := fighting
	super(c)
	if was or not fighting:
		return
	crystals.clear()
	for i in 3:
		var pos := arena_point(TAU * i / 3.0 + 0.5, arena_radius * 0.75)
		crystals.append(pos + Vector3.UP * 2.0)
		var mi := Piezas.nodo(&"prisma_coloso", {&"brillo": EnemyFx.glow_material(Color(0.55, 0.35, 1.0), 1.6, 0.85)})
		mi.position = pos + Vector3.UP * 1.5
		get_parent().add_child(mi)
		keep(mi)
	grow_plates()

func grow_plates() -> void:
	if not fighting or is_dead():
		return
	for i in PLATE_COUNT - intact_plates():
		var glass := EnemyFx.glow_material(Color(0.45, 0.8, 1.0), 1.4, 0.8)
		var mi := Piezas.nodo(&"placa_prisma", {&"brillo": glass})
		Rotos.marcar(mi, &"placa", glass, EnemyFx.glow_material(Color(0.75, 0.95, 1.0), 2.0, 0.9), Vector3(0, -0.65, 0))
		mi.position.y = 0.65
		var a := TAU * i / PLATE_COUNT + PI / 4.0
		var h: float = get_meta(&"height", 4.6)
		var d := Destructible.create(self, Vector3(cos(a), 0, sin(a)) * 1.9 + Vector3.UP * h * 0.35, PLATE_HP, level, 0.6, 1.3, mi, false)
		d.destroyed.connect(_on_plate_broken)
		plates.append(d)
		keep(d)

func intact_plates() -> int:
	plates = plates.filter(func(p: Variant) -> bool: return is_instance_valid(p) and not (p as Destructible).combatant.dead)
	return plates.size()

func _on_plate_broken(_p: Destructible) -> void:
	EnemyFx.sound(self, "romper_hielo", global_position)
	if fighting and intact_plates() == 0:
		open_window(5.0)

func on_phase(_p: int) -> void:
	grow_plates.call_deferred()
	if def.id == &"coloso_lunar" and is_instance_valid(target):
		EventBus.subtitle.emit(display_name, "¡Marea lunar! Salí de los círculos.", 3.0)
		var centre := target.world_position()
		for i in _p:
			var pos := centre + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * i * 1.7
			keep(Hazard.spawn(self, combatant, EnemyFx.ground_point(get_world_3d(), pos),
				{"element": &"gravedad", "radius": 2.5, "damage": attack_damage({}) * 0.75, "pull": 4.0, "delay": 1.8 + i * 0.45}))

func filter_hit(hit: HitInfo) -> bool:
	if intact_plates() > 0 and _window <= 0.0:
		hit.amount *= PLATED_MULT
	return super(hit)

## Rayo coloso → cristal → vos: los dos tramos se marcan antes.
func prism_beam(a: Dictionary) -> void:
	if target == null or crystals.is_empty():
		return
	var shots := 2 if phase >= 3 or alternate else 1
	for s in shots:
		var crystal := crystals[rng.randi() % crystals.size()]
		var from := cast_point()
		var aim := target.aim_point()
		var end := crystal + (aim - crystal).normalized() * arena_radius * 1.6
		var col := EnemyFx.color(&"arcano")
		var g := EnemyFx.ground_point(get_world_3d(), crystal)
		Telegraph.spawn(self, &"line", g, aim - crystal, arena_radius * 1.6, 1.4, col, 0.8 + s * 0.4, true)
		EnemyFx.beam_charge(self, from, crystal)
		var dmg := attack_damage(a)
		get_tree().create_timer(0.8 + s * 0.4, false, true).timeout.connect(func() -> void:
			if not fighting:
				return
			EnemyAttacks.beam_visual(self, from, crystal, &"arcano", 0.3)
			EnemyAttacks.beam_visual(self, crystal, end, &"arcano", 0.4)
			for c: Combatant in EnemyAttacks.hostiles(get_tree()):
				var p := c.aim_point()
				if Geometry3D.get_closest_point_to_segment(p, crystal, end).distance_to(p) < 1.0 \
						or Geometry3D.get_closest_point_to_segment(p, from, crystal).distance_to(p) < 1.0:
					var h := HitInfo.make(combatant, dmg, &"arcano", [&"rayo"])
					h.position = p
					c.receive(h))

## Primero atrae, después estalla.
func gravity_slam(a: Dictionary) -> void:
	var r := float(a.get("radius", 7.0))
	keep(Hazard.spawn(self, combatant, global_position, {"radius": r * 1.4, "damage": 2.0, "element": &"gravedad",
		"delay": 0.1, "linger": 1.1, "tick": 0.25, "pull": 4.0}))
	keep(Hazard.spawn(self, combatant, global_position, {"radius": r, "damage": attack_damage(a), "element": &"gravedad",
		"delay": 1.3, "knockback": 9.0}))
