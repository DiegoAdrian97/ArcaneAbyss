extends "res://tests/test_case.gd"

func test_database_valid() -> void:
	eq(Array(Database.validate()), [], "validate")
	eq(Database.all(&"rune").size(), 14, "14 runas")

func test_all_120_keys() -> void:
	var keys := SpellFactory.all_keys()
	eq(keys.size(), 120, "cantidad")
	for key in keys:
		var p := key.split(".")
		var s := SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2]))
		ok(s.valid and s.key == key and s.name != "", "válido " + key)
		for v: float in [s.damage, s.cost, s.cooldown, s.range, s.radius, s.duration, s.speed, s.tick, s.shield, s.absorb, s.jump_falloff]:
			ok(is_finite(v) and v >= 0.0, "finito " + key)
		ok(s.damage > 0 and s.cost > 0 and s.cooldown > 0, "positivo " + key)

func test_exact_examples() -> void:
	# Proyectil básico sin override de data/spell.
	var bolt := SpellFactory.build(&"hielo", &"proyectil")
	eq(bolt.cost, 12.0, "costo proyectil")
	eq(bolt.damage, 25.0, "daño proyectil")
	var chain := SpellFactory.build(&"hielo", &"area", &"encadenamiento")
	eq(chain.cost, 30.0, "maná")
	eq(chain.duration, 4.0, "duración")
	eq(chain.cooldown, 8.0, "recarga")
	eq(chain.jumps, 3, "saltos")
	eq(chain.jump_falloff, 0.25, "caída")

func test_tiers_and_caster_bonuses() -> void:
	eq([1, 9, 10, 20, 35, 50, 75, 100].map(SpellFactory.tier_for), [0, 0, 1, 2, 3, 4, 5, 6], "tiers")
	var c := actor(Combatant.Faction.PLAYER)
	c.stats.set_base(&"poder_magico", 100.0)
	c.stats.set_base(&"reduccion_costo", 50.0)
	c.stats.set_base(&"saltos_extra", 2.0)
	var s := SpellFactory.build(&"fuego", &"proyectil", &"encadenamiento", c)
	eq(s.damage, 50.0, "poder mágico")
	eq(s.cost, 7.5, "reducción")
	eq(s.jumps, 5, "saltos extra")

func test_validate_runes() -> void:
	var ch := GameSession.character
	eq(SpellFactory.validate(&"fuego", &"proyectil", &"ninguno", ch), &"falta_runa_fuego", "sin runas")
	GameSession.unlock_rune(&"fuego")
	GameSession.unlock_rune(&"proyectil")
	eq(SpellFactory.validate(&"fuego", &"proyectil", &"ninguno", ch), &"", "con runas")
	eq(SpellFactory.validate(&"agua", &"proyectil", &"ninguno"), &"combinacion_invalida", "inexistente")
	ok(not SpellFactory.build(&"agua", &"rayo").valid, "inválido")
