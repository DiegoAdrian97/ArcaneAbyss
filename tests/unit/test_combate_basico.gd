extends "res://tests/test_case.gd"
## Curación en reposo, costo según daño, alcance y accesos de consumibles.

func test_rest_heal() -> void:
	var c := actor(Combatant.Faction.PLAYER, 200.0)
	c.receive(HitInfo.make(null, 100.0, &"fisico"))
	var hurt := c.health
	advance(c, 29.0)
	eq(c.health, hurt, "antes de 30 s no cura")
	advance(c, 31.0)
	ok(absf(c.health - (hurt + 200.0 / 300.0 * 30.0)) < 2.0, "cura lento: %.1f" % (c.health - hurt))
	c.receive(HitInfo.make(null, 5.0, &"fisico"))
	var again := c.health
	advance(c, 20.0)
	eq(c.health, again, "otro golpe reinicia la espera")
	c.health = 1.0
	c.last_hurt = -100.0
	advance(c, 300.0, 0.5)
	ok(c.health >= 199.0, "de 0 a 100 en cinco minutos: %.0f" % c.health)
	var enemy := actor(Combatant.Faction.ENEMY, 100.0)
	enemy.receive(HitInfo.make(null, 50.0, &"fisico"))
	var before := enemy.health
	advance(enemy, 60.0)
	eq(enemy.health, before, "los enemigos no")

func test_cost_follows_damage() -> void:
	var weak := actor(Combatant.Faction.PLAYER)
	var strong := actor(Combatant.Faction.PLAYER)
	strong.stats.set_base(&"poder_magico", 200.0)
	var a := SpellFactory.build(&"fuego", &"proyectil", &"ninguno", weak)
	var b := SpellFactory.build(&"fuego", &"proyectil", &"ninguno", strong)
	ok(a.cost > 0.0 and b.damage > a.damage and b.cost > a.cost, "más daño, más maná: %.0f/%.0f y %.0f/%.0f" % [a.damage, a.cost, b.damage, b.cost])

func test_every_spell_has_a_reach() -> void:
	for key in SpellFactory.all_keys():
		var p := key.split(".")
		ok(SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2])).range <= 24.0, "%s llega demasiado lejos" % key)

func test_quick_items() -> void:
	var c := GameSession.character
	InventoryService.add(LootService.make_item(&"pocion_vida", 1))
	InventoryService.add(LootService.make_item(&"espada_hierro", 1))
	eq(c.consumables[0], &"pocion_vida", "la primera poción toma un lugar sola")
	eq(c.consumables[1], &"", "una espada no")
	InventoryService.set_quick(2, &"pocion_vida")
	eq(c.consumables, [&"", &"", &"pocion_vida"], "se muda, no se duplica")
	var back := CharacterState.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	eq(back.consumables, [&"", &"", &"pocion_vida"], "sobrevive al guardado")
	var old := c.to_dict()
	old.erase("consumables")
	eq(CharacterState.from_dict(old).consumables, [&"", &"", &""], "partida vieja sin accesos")

func test_personaje_key_moves_once() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("binds", "personaje", "k:C")
	cfg.save("user://test/viejo.cfg")
	var was := SettingsService.path
	SettingsService.path = "user://test/viejo.cfg"
	SettingsService.load_settings()
	eq(SettingsService.binding(&"personaje"), "k:P", "de C a P")
	eq(SettingsService.binding(&"consumible_3"), "k:C", "la C es del consumible")
	SettingsService.path = was
	SettingsService.load_settings()

func test_level_you_see_is_the_level_you_need() -> void:
	const U := preload("res://src/ui/ui2.gd")
	GameSession.character.level = 7
	var shield := LootService.make_item(&"escudo_hierro", 6)
	eq(shield.required_level(), 6, "escudo de hierro de potencia 6")
	InventoryService.add(shield)
	eq(InventoryService.equip(shield.uid), &"", "con nivel 7 te lo ponés")
	var far := LootService.make_item(&"espada_ceniza", 30)
	eq(InventoryService.can_equip(far, &"arma_principal"), &"nivel", "lo de nivel 25 no")
	eq(U.level_text(far), "Pide nivel 25 (tenés 7)", "y dice cuánto falta")
	for d: ItemDefinition in Database.all(&"item"):
		if d.slot != &"":
			ok(LootService.make_item(d.id, 7).required_level() <= 7, "%s hecho a tu nivel" % d.id)
