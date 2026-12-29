class_name BossCustodio
extends Boss
## Custodio de Ceniza (GDD 08): golpes y proyectiles; al 65 % dos braseros opcionales; al 30 % fuego y ventanas.

const BRAZIER_HP := 90.0
const BRAZIER_BONUS := 0.2

var braziers: Array[Destructible] = []

func _ready() -> void:
	super()
	intro_line = "Nadie cruza. El fuego recuerda cada nombre."
	phase_lines = {2: "Que las brasas me den su fuerza.", 3: "¡Entonces que todo arda!"}

func apply_alternate() -> void:
	super()
	display_name = "Custodio de Ceniza Fría"
	tint = Color(0.1, 0.5, 0.9)

func on_phase(p: int) -> void:
	if p != 2:
		return
	var hp := BRAZIER_HP
	for side: float in [-1.0, 1.0]:
		var v := Node3D.new()
		var bowl := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.7
		cm.bottom_radius = 0.35
		cm.height = 1.3
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.2, 0.15, 0.12)
		cm.material = m
		bowl.mesh = cm
		bowl.position.y = 0.65
		v.add_child(bowl)
		var fire := OmniLight3D.new()
		fire.light_color = Color(1.0, 0.45, 0.1)
		fire.omni_range = 7.0
		fire.light_energy = 2.5
		fire.position.y = 1.8
		v.add_child(fire)
		var flame := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.4
		sm.height = 1.1
		sm.material = EnemyFx.glow_material(Color(1.0, 0.4, 0.05), 4.0, 0.85)
		flame.mesh = sm
		flame.position.y = 1.65
		v.add_child(flame)
		var pos := EnemyFx.ground_point(get_world_3d(), home + Vector3(side * arena_radius * 0.45, 0, 0))
		var b := Destructible.create(get_parent(), pos, hp, level, 0.7, 1.9, v)
		b.destroyed.connect(_on_brazier_down)
		braziers.append(b)
		keep(b)

func lit_braziers() -> int:
	braziers = braziers.filter(func(b: Variant) -> bool: return is_instance_valid(b) and not (b as Destructible).combatant.dead)
	return braziers.size()

func _on_brazier_down(_b: Destructible) -> void:
	EventBus.toast.emit("Brasero apagado: el Custodio se debilita.", &"bien")
	if lit_braziers() == 0 and fighting:
		open_window(4.0)

func attack_damage(a: Dictionary) -> float:
	return super(a) * (1.0 + BRAZIER_BONUS * lit_braziers())

## Proyectiles: los braseros encendidos suman uno cada uno.
func ember_volley(a: Dictionary) -> void:
	var n := int(a.get("count", 3)) + lit_braziers()
	var origin := cast_point()
	for i in n:
		var off := deg_to_rad(12.0) * (i - (n - 1) * 0.5)
		var aim := _locked + Vector3.UP
		EnemyProjectile.fire(self, combatant, origin, (aim - origin).rotated(Vector3.UP, off), 13.0, attack_damage(a), &"fuego",
			{"statuses": attack_statuses(a), "radius": 0.3})

func fire_rain(a: Dictionary) -> void:
	var count := 5 if alternate or GameSession.difficulty in [&"dificil", &"pesadilla"] else 4
	for i in count:
		var p := _locked if i == 0 else arena_point(rng.randf() * TAU, rng.randf_range(2.0, arena_radius * 0.8))
		keep(Hazard.spawn(self, combatant, EnemyFx.ground_point(get_world_3d(), p), {"radius": float(a.get("radius", 3.0)),
			"damage": attack_damage(a), "element": &"fuego", "delay": 0.9 + i * 0.15, "linger": 3.0,
			"statuses": attack_statuses(a)}))
	get_tree().create_timer(1.6, false, true).timeout.connect(func() -> void:
		if fighting and phase >= 3:
			open_window(3.0))
