extends "res://tests/test_case.gd"

const P := Combatant.Faction.PLAYER
const E := Combatant.Faction.ENEMY

func _hit(src: Combatant, amount: float, element: StringName = &"fisico", tags: Array[StringName] = []) -> HitInfo:
	var h := HitInfo.make(src, amount, element, tags)
	h.can_crit = false
	return h

func test_basic_damage_and_death() -> void:
	var a := actor(P)
	var b := actor(E, 50)
	var deaths := [0]
	b.died.connect(func(_h: HitInfo) -> void: deaths[0] += 1)
	eq(b.receive(_hit(a, 30)).final, 30.0, "daño")
	ok(b.receive(_hit(a, 30)).killed, "muere")
	eq(b.receive(_hit(a, 30)).final, 0.0, "muerto no recibe")
	eq(deaths[0], 1, "una muerte")

func test_dodge_block_parry() -> void:
	var a := actor(E, 100, Vector3(0, 0, -2))
	var b := actor(P)
	var h := _hit(a, 20)
	h.direction = Vector3(0, 0, 1)
	b.dodge_time = 0.3
	ok(b.receive(h).dodged, "esquiva")
	b.dodge_time = 0.0
	b.set_blocking(true)
	ok(b.receive(h).parried, "parada")
	ok(a.has_status(&"aturdido"), "atacante aturdido")
	b.clock += 1.0
	var r := b.receive(h)
	ok(r.blocked, "bloqueo")
	eq(r.final, 20.0, "sin stat de bloqueo")
	b.stats.set_base(&"bloqueo_pct", 50.0)
	eq(b.receive(h).final, 10.0, "bloqueo 50 %")
	h.direction = Vector3(0, 0, -1)
	ok(not b.receive(h).blocked, "por la espalda no bloquea")

func test_crit_armor_resist_shield() -> void:
	var a := actor(P)
	a.stats.set_base(&"critico_prob", 100.0)
	a.stats.set_base(&"critico_dano", 200.0)
	var b := actor(E, 1000)
	b.stats.set_base(&"armadura", 100.0)
	var h := HitInfo.make(a, 40)
	var r := b.receive(h)
	ok(r.crit, "crítico")
	eq(r.final, 40.0, "crítico y armadura")
	b.stats.set_base(&"resist_fuego", 500.0)
	eq(b.receive(_hit(a, 100, &"fuego")).final, 40.0, "resistencia tope 60 %")
	eq(b.receive(_hit(a, 100, &"arcano")).final, 100.0, "arcano sin resistencia")
	b.stats.set_base(&"resist_arcano", 50.0)
	eq(b.receive(_hit(a, 100, &"arcano")).final, 65.0, "arcano ignora 30 %")
	b.add_shield(30)
	r = b.receive(_hit(a, 100))
	eq(r.absorbed, 30.0, "escudo")
	eq(r.final, 20.0, "resto")
	eq(b.shield, 0.0, "roto")

func test_difficulty_and_electrified() -> void:
	var a := actor(E)
	var b := actor(P, 1000)
	GameSession.set_difficulty(&"pesadilla")
	eq(b.receive(_hit(a, 100)).final, 160.0, "pesadilla")
	GameSession.set_flag(&"dificultad", &"normal")
	b.apply_status(&"electrizado")
	eq(b.receive(_hit(a, 100)).final, 115.0, "+15 %")

func test_dot_burn() -> void:
	var b := actor(E, 100)
	b.apply_status(&"quemado", 4.0, 5.0, actor(P))
	advance(b, 6.0)
	eq(b.health, 80.0, "8 ticks de 2.5")
	ok(not b.has_status(&"quemado"), "expira")

func test_chill_accumulates_to_freeze() -> void:
	var b := actor(E)
	b.apply_status(&"helado", 5, 35)
	ok(b.speed_mult() < 1.0 and b.speed_mult() > 0.5, "ralentiza")
	b.apply_status(&"helado", 5, 35)
	ok(not b.has_status(&"congelado"), "70 no congela")
	b.apply_status(&"helado", 5, 35)
	ok(b.has_status(&"congelado") and not b.has_status(&"helado"), "congela")
	eq(b.speed_mult(), 0.0, "quieto")

func test_control_diminishing_never_permanent() -> void:
	var b := actor(E)
	var stunned := 0.0
	var free_time := 0.0
	for i in 600:
		b.apply_status(&"aturdido", 1.5)
		if b.has_status(&"aturdido"):
			stunned += 0.1
		else:
			free_time += 0.1
		CombatResolver.tick(b, 0.1)
	ok(free_time > 40.0, "libre la mayor parte: %.1f" % free_time)
	ok(stunned > 0.0, "algo aturde")
	var c := actor(E)
	ok(c.apply_status(&"aturdido", 2.0), "1ª")
	ok(c.apply_status(&"congelado", 2.0), "2ª")
	ok(c.apply_status(&"aturdido", 2.0), "3ª")
	ok(not c.apply_status(&"aturdido", 2.0), "4ª inmune")
	var boss := actor(E)
	boss.boss = true
	boss.apply_status(&"aturdido", 2.0)
	eq(boss.statuses[&"aturdido"].time, 0.7, "jefe ×0.35")

func test_legendary_flags() -> void:
	var a := actor(P)
	a.health = 40.0
	a.stats.add_flag(&"t", &"onda_invierno")
	a.stats.add_flag(&"t", &"cosecha_sombria")
	a.stats.set_base(&"vida_al_matar", 5.0)
	var victim := actor(E, 100)
	var near := actor(E, 100, Vector3(2, 0, 0))
	var far := actor(E, 100, Vector3(20, 0, 0))
	victim.apply_status(&"congelado")
	victim.apply_status(&"maldito")
	victim.receive(_hit(a, 500))
	eq(near.health, 80.0, "onda")
	eq(far.health, 100.0, "lejos")
	eq(a.health, 53.0, "curación")
	var b := actor(P, 100)
	b.stats.add_flag(&"t", &"ultimo_aliento")
	b.receive(_hit(near, 500))
	ok(b.is_alive() and b.health == 1.0 and b.shield > 0, "último aliento")

func test_regen_delay() -> void:
	var a := actor(P)
	a.stats.set_base(&"mana_regen", 6.0)
	a.spend_mana(50)
	advance(a, 0.9)
	eq(a.mana, 50.0, "demora")
	advance(a, 1.1)
	ok(a.mana > 55.0 and a.mana < 58.0, "regenera 6 %%/s: %s" % a.mana)

func test_session_tracks_kills_and_spells() -> void:
	var a := actor(P)
	var spec := SpellFactory.build(&"fuego", &"proyectil")
	EventBus.spell_cast.emit(spec, a)
	ok(not GameSession.character.grimoire.has(spec.key), "sin la runa no se aprende: era prestado")
	GameSession.unlock_rune(&"fuego")
	EventBus.spell_cast.emit(spec, a)
	actor(E, 10).receive(spec.make_hit(a))
	eq(GameSession.character.grimoire[spec.key][&"casts"], 1, "usos")
	eq(GameSession.character.grimoire[spec.key][&"kills"], 1, "muertes")
	ok(GameSession.in_combat, "en combate")
	ok(not GameSession.set_difficulty(&"historia"), "no se cambia en combate")

func test_life_never_above_max() -> void:
	var c := actor(Combatant.Faction.PLAYER, 240.3)
	c.health = c.max_health()
	eq(ceili(c.health), roundi(c.max_health()), "la barra llena muestra lo mismo de los dos lados")
	c.stats.set_base(&"vida_max", 200.0)
	c.stats.set_base(&"mana_max", 50.0)
	advance(c, 0.1)
	eq(c.health, 200.0, "si baja el máximo, baja la vida")
	eq(c.mana, 50.0, "y el maná")

func test_benchmark_protection() -> void:
	var player := actor(P, 50)
	var enemy := actor(E)
	player.benchmark_protected = true
	var hit := _hit(enemy, 1000)
	hit.dodgeable = false
	eq(player.receive(hit).final, 0.0, "inmune en medición")
	ok(not player.dead and player.health == 50.0, "sin muerte")
	player.benchmark_protected = false
	ok(player.receive(hit).killed, "daño normal fuera de la medición")
