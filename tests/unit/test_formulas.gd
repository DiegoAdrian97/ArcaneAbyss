extends "res://tests/test_case.gd"

func test_xp_curve() -> void:
	eq(Formulas.xp_to_next(1), 100, "L1")
	eq(Formulas.xp_to_next(2), 255, "L2")
	eq(Formulas.xp_to_next(10), 2239, "L10")

func test_spell_formulas() -> void:
	eq(Formulas.spell_damage(1.0, 1.0, 0.0), 25.0, "daño base")
	eq(Formulas.spell_damage(2.0, 1.5, 50.0, 1.2, 0.5), 25.0 * 2 * 1.5 * 1.5 * 1.2 * 0.5, "daño compuesto")
	eq(Formulas.spell_cost(1.0, 1.0), 12.0, "costo base")
	eq(Formulas.spell_cost(2.0, 1.25, 0.1), 27.0, "con reducción")
	eq(Formulas.spell_cost(1.0, 1.0, 5.0), 3.0, "tope 75 %")

func test_mitigation() -> void:
	eq(Formulas.armor_mitigation(0, 1), 1.0, "sin armadura")
	eq(Formulas.armor_mitigation(100, 1), 0.5, "100 de armadura")
	eq(Formulas.armor_mitigation(220, 11), 0.5, "k a nivel 11")
	eq(Formulas.resist_mult(0.3), 0.7, "resistencia")
	eq(Formulas.resist_mult(5.0), 0.4, "nunca inmune")
	eq(Formulas.resist_mult(-3.0), 1.5, "debilidad tope")

func test_enemy_scaling() -> void:
	eq(Formulas.enemy_hp(100, 11), 300.0, "vida")
	eq(Formulas.enemy_damage(100, 11), 240.0, "daño")
	eq(Formulas.enemy_xp(20, 11), 90, "xp")

func test_control_mult() -> void:
	eq(Formulas.control_mult(0), 1.0, "1ª")
	eq(Formulas.control_mult(1), 0.5, "2ª")
	eq(Formulas.control_mult(2), 0.25, "3ª")
	eq(Formulas.control_mult(3), 0.0, "4ª inmune")
	eq(Formulas.control_mult(0, true), 0.35, "jefe")

func test_prices() -> void:
	eq(Formulas.buy_price(&"comun", 1), 20, "común")
	eq(Formulas.buy_price(&"raro", 11), 500, "raro nivel 11")
	eq(Formulas.buy_price(&"magico", 1, 100), 300, "valor propio")
	eq(Formulas.sell_price(200), 50, "venta 25 %")
	eq(Formulas.sell_price(1), 1, "mínimo")
	eq(Formulas.repair_cost(200, 100, 100), 0, "sano")
	eq(Formulas.repair_cost(200, 0, 100), 60, "roto")
	eq(Formulas.repair_cost(200, 50, 100), 30, "medio")
	eq(Formulas.upgrade_cost(0, 1), {&"oro": 40, &"mineral": 2, &"esencia": 1}, "mejora")
	eq(Formulas.reroll_cost(1, 1), {&"oro": 120, &"esencia": 3}, "reforja")
	eq(Formulas.item_level_mult(11), 1.8, "nivel de objeto")
	eq(Formulas.upgrade_mult(5), 1.5, "mejora máx")
	eq(Formulas.profession_xp_to_next(4), 400, "oficio")

func test_attributes_and_level() -> void:
	var c := GameSession.character
	c.level = 3
	c.attr = {&"vitalidad": 2, &"intelecto": 3, &"destreza": 4, &"voluntad": 5, &"fortaleza": 6}
	GameSession.rebuild_stats()
	var s := GameSession.stats
	eq(s.get_stat(&"vida_max"), 100.0 + 12 + 16, "vida")
	eq(s.get_stat(&"mana_max"), 100.0 + 4 + 20, "maná")
	eq(s.get_stat(&"poder_magico"), 6.0, "poder")
	eq(s.get_stat(&"dano_arma_pct"), 6.0, "arma")
	eq(s.get_stat(&"critico_prob"), 5.8, "crítico")
	eq(s.get_stat(&"mana_regen"), Formulas.MANA_REGEN_PCT * 1.06, "regen")
	eq(s.get_stat(&"resistencia_max"), 118.0, "resistencia")
	eq(s.get_stat(&"armadura"), 12.0, "armadura")

func test_stat_block() -> void:
	var s := StatBlock.new()
	s.set_base(&"x", 100)
	s.add_mod(&"a", &"x", 20)
	s.add_mod(&"b", &"x", 50, StatBlock.PCT)
	s.add_mod(&"c", &"x", 2, StatBlock.MULT)
	s.add_flag(&"a", &"f")
	eq(s.get_stat(&"x"), 360.0, "composición")
	s.remove_source(&"a")
	eq(s.get_stat(&"x"), 300.0, "quitar fuente")
	ok(not s.has_flag(&"f"), "flag quitado")

func test_grant_xp() -> void:
	GameSession.grant_xp(100 + 255 + 10)
	eq(GameSession.character.level, 3, "nivel")
	eq(GameSession.character.xp, 10, "resto")
	eq(GameSession.character.attr_points, 6, "atributos")
	eq(GameSession.character.talent_points, 2, "talentos")
	ok(GameSession.stats.has_flag(&"ranura_e"), "hito nivel 3")
