class_name BossSelene
extends Boss
## Archimaga Selene (si elegiste al Sello): parpadea y abre grietas de vacío.

func _ready() -> void:
	super()
	intro_line = "El Círculo no olvida a quien elige la jaula."
	phase_lines = {2: "Mirá lo que hay del otro lado.", 3: "Ya no hay piso. Solo vacío."}

func apply_alternate() -> void:
	super()
	display_name = "Selene, la Voz del Vacío"

func on_phase(_p: int) -> void:
	blink(10.0)

func void_rifts(a: Dictionary) -> void:
	for i in 1 + phase:
		var p := _locked if i == 0 else arena_point(rng.randf() * TAU, rng.randf_range(2.0, arena_radius * 0.7))
		keep(Hazard.spawn(self, combatant, EnemyFx.ground_point(get_world_3d(), p), {"radius": 2.4, "damage": attack_damage(a),
			"element": &"gravedad", "delay": 1.0, "linger": 3.5, "pull": 3.0}))

func blink_volley(a: Dictionary) -> void:
	blink(9.0)
	if target:
		var at := target.aim_point()
		get_tree().create_timer(0.6, false, true).timeout.connect(func() -> void:
			if fighting:
				for i in 3 + (2 if alternate else 0):
					var origin := cast_point()
					EnemyProjectile.fire(self, combatant, origin, (at - origin).rotated(Vector3.UP, (i - 1) * 0.18), 15.0,
						attack_damage(a), &"oscuridad", {"homing": 0.6}))
