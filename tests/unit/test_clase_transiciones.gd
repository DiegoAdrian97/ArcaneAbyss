extends "res://tests/test_case.gd"

func test_nieve() -> void:
	var a := Atmosphere.new()
	tree.root.add_child(a)
	_nodes.append(a)
	a.set_region(&"cordillera")
	ok(a.region.nieve > 0.0, "cordillera nevada")
	a._cross(&"ciudad")
	ok(a.region.nieve > 0.0, "la nieve no desaparece de golpe")
	a._crossing.custom_step(Atmosphere.CROSS_SECONDS * 0.5)
	eq(a.region.nieve, 0.0, "a mitad de camino ya no queda")
	a._cross(&"cordillera")
	a.set_region(&"valle")
	ok(not a._crossing.is_valid(), "el viaje cancela la mezcla anterior")
	eq(a.region.nieve, 0.0, "el valle no hereda la nieve")

func test_montura() -> void:
	var ride := Riding.new()
	var mount := MountActor.new()
	ride.actor = mount
	ride.id = &"grifo"
	ride._combat_changed(true)
	ok(ride.active() and not mount.is_queued_for_deletion(), "alerta sin desmontar")
	ride.id = &""
	ride._combat_changed(true)
	ok(ride.actor == null and mount.is_queued_for_deletion(), "guardar al entrar a combatir a pie")
	ride.free()

func test_rama() -> void:
	var c := GameSession.character
	c.hero_class = "Guerrero"
	c.level = 19
	GameSession.set_flag(&"tutorial_pendiente", false)
	ok(not QuestService.can_start(&"elegir_rama"), "sin adelantar")
	GameSession.grant_xp(Formulas.xp_to_next(19))
	eq(QuestService.state(&"elegir_rama"), &"activa", "aparece al nivel 20")
	ok(not SpellFactory.Kit.select_path("Piromante"), "rechaza otra clase")
	ok(SpellFactory.Kit.select_path("Centinela"), "elección válida")
	eq(QuestService.state(&"elegir_rama"), &"completada", "cierra la misión")

func test_partida_vieja() -> void:
	GameSession.character.hero_class = "Arcano"
	GameSession.character.level = 48
	GameSession.set_flag(&"tutorial_pendiente", false)
	QuestService.check_auto_start()
	eq(QuestService.state(&"elegir_rama"), &"activa", "recupera la misión al cargar")

func test_definitivas() -> void:
	var c := actor(Combatant.Faction.PLAYER, 1000.0)
	var enemy := actor(Combatant.Faction.ENEMY, 100000.0, Vector3(0, 0, -2))
	var caster := SpellCaster.new()
	caster.combatant = c
	c.body().add_child(caster)
	GameSession.character.loadout[&"definitiva"] = &"dragon"
	c.hero_class = "Druida"
	ok(caster.unlocked_ultimates().is_empty(), "espera al primer hito")
	c.stats.add_flag(&"prueba", &"def_meteoritos")
	c.stats.add_flag(&"prueba", &"def_dragon")
	var found := {}
	for role: String in SpellCaster.ClassUlt.KIT:
		c.hero_class = role
		GameSession.character.hero_class = role
		caster.ult_charge = 1.0
		var id := caster.current_ultimate()
		ok(id != &"" and not found.has(id), role)
		found[id] = true
		ok(not caster.cast_ultimate(Vector3.ZERO, Vector3.FORWARD, &"dragon"), "ignora la antigua")
		c.health = 500.0
		var launched := caster.cast_ultimate(Vector3.UP, Vector3.FORWARD)
		ok(launched, "lanzar " + role)
		if launched:
			caster.ultimate.step(7.0)
			ok(caster.ultimate.is_queued_for_deletion(), "finaliza " + role)
			eq(caster.ult_charge, 0.0, "consume carga")
			if role == "Druida": ok(c.health > 500, "cura dentro del santuario")
			if role == "Guerrero": ok(c.shield > 0, "bastión")
	ok(enemy.health < enemy.max_health(), "daño aplicado")
