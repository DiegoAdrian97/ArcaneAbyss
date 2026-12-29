extends "res://tests/conjuntos_case.gd"
## Los veinticuatro conjuntos con archivo propio: qué hacen con 2, 4 y 6, y que se apaguen.

## Se cambian las piezas y se avisa, como al equipar.
func _put(me: Combatant, id: StringName, n: int) -> SetPower:
	_wear(id, n, 26)
	me.stats = GameSession.stats
	_fxs(me).refresh()
	return _fxs(me).powers.get(id)

func _start(id: StringName, n: int) -> Combatant:
	_wear(id, n, 26)
	var me := _me()
	me.health = me.max_health()
	return me

func _power(me: Combatant, id: StringName) -> Variant:
	return _fxs(me).powers[id]

func _blow(me: Combatant, foe: Combatant, amount: float, element: StringName = &"fisico", tags: Array[StringName] = []) -> HitResult:
	var h := HitInfo.make(foe, amount, element, tags)
	h.can_crit = false
	return me.receive(h)

func _spell(element: StringName = &"fuego", key: StringName = &"prueba") -> SpellSpec:
	var s := SpellSpec.new()
	s.element = element
	s.key = key
	s.form = &"proyectil"
	s.damage = 100.0
	s.spent = 10.0
	s.cost = 10.0
	return s

func _lost(f: Combatant) -> float:
	return f.max_health() - f.health

func _clean(me: Combatant, id: StringName) -> void:
	_put(me, id, 0)
	ok(not _fxs(me).powers.has(id) and me.gear == null, "%s: sin piezas no queda nada" % id)
	ok(GameSession.buffs.keys().all(func(k: StringName) -> bool: return not String(k).begins_with("cj_" + id)), "%s: sin bonos colgados" % id)

func test_enjambre() -> void:
	var me := _start(&"enjambre", 2)
	var a := _foe(Vector3(0, 0, -3))
	for i in 30:
		_hit(me, a, 10.0)
	ok(a.has_status(&"envenenado"), "de tanto pegar sale una avispa")
	var p := _put(me, &"enjambre", 4)
	var b := _foe(Vector3(0, 0, -4))
	a.health = 0.0
	a.dead = true
	_wait(me, 2.2)
	ok(_lost(b) > 0.0 and p._swarm.size() == 6, "seis avispas que pican solas")
	p = _put(me, &"enjambre", 6)
	b.apply_status(&"envenenado", 5.0, 1.0, me)
	p.kill(b, null)
	eq(p._loose, 3, "matar a un envenenado suelta tres")
	_blow(me, b, 5.0)
	eq(p._loose, 4, "que te peguen, otra")
	_clean(me, &"enjambre")

func test_lodo_viejo() -> void:
	var me := _start(&"lodo_viejo", 2)
	var a := _foe(Vector3(0, 0, -2))
	me.health = me.max_health()
	var full := _blow(me, a, 100.0, &"arcano").final
	a.apply_status(&"envenenado", 5.0, 1.0, me)
	me.health = me.max_health()
	eq(_blow(me, a, 100.0, &"arcano").final, full * 0.8, "el envenenado pega 20 % menos")
	var p := _put(me, &"lodo_viejo", 4)
	a.clear_statuses()
	for i in 12:
		me.body().position.x = i * 0.5
		_wait(me, DT)
	ok(p._puddles.size() >= 1 and p._puddles.size() <= 5, "deja charcos al caminar: %d" % p._puddles.size())
	a.body().position = p._puddles[-1].at
	_wait(me, 0.5)
	ok(a.has_status(&"envenenado") and a.has_status(&"helado"), "envenenan y frenan")
	ok(not a.has_status(&"congelado"), "sin congelar")
	p = _put(me, &"lodo_viejo", 6)
	me.body().position.x = 20.0
	p._drop_puddle(me.body().position)
	me.health = me.max_health() * 0.5
	_wait(me, 0.5)
	ok(me.health > me.max_health() * 0.5 and GameSession.stats.get_stat(&"dano_total_pct") >= 35.0, "en el lodo cura y pega más")
	_clean(me, &"lodo_viejo")

func test_muda_serpiente() -> void:
	var me := _start(&"muda_serpiente", 2)
	ok(GameSession.stats.get_stat(&"dano_veneno_pct") >= 30.0 and GameSession.stats.get_stat(&"vel_mov") >= 105.0, "más veneno y velocidad")
	var p := _put(me, &"muda_serpiente", 4)
	var a := _foe(Vector3(0, 0, -3))
	var b := _foe(Vector3(1, 0, -3))
	a.apply_status(&"envenenado", 5.0, 10.0, me)
	_wait(me, 1.1)
	ok(b.has_status(&"envenenado"), "contagia")
	ok(b.statuses[&"envenenado"].potency <= a.statuses[&"envenenado"].potency + 0.01, "sin crecer al saltar")
	p = _put(me, &"muda_serpiente", 6)
	var c := _foe(Vector3(-3, 0, -3))
	_hit(me, c, 10.0)
	ok(c.has_status(&"aturdido") and c.statuses[&"envenenado"].potency > p.power() * 0.3, "muerde al sano")
	_wait(me, 1.0)
	ok(GameSession.buff_stacks(&"cj_muda_serpiente_6") == 3, "suma por envenenado")
	_clean(me, &"muda_serpiente")

func test_la_sed() -> void:
	var me := _start(&"la_sed", 2)
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a)
	ok(a.has_status(&"sangrado") and GameSession.stats.get_stat(&"robo_vida") >= 4.0, "sangra y roba")
	_put(me, &"la_sed", 4)
	me.health = me.max_health() * 0.4
	_wait(me, DT)
	ok(GameSession.buffs.has(&"cj_la_sed_4") and GameSession.stats.get_stat(&"robo_vida") >= 8.0, "con poca vida, más daño y doble robo")
	var p := _put(me, &"la_sed", 6)
	me.health = me.max_health()
	me.heal(1000.0)
	eq(me.health, me.max_health(), "la vida no pasa del máximo")
	eq(me.shield, me.max_health() * 0.25, "lo que sobra es escudo, hasta 25 %")
	a.health = a.max_health()
	_blow(me, a, 10000.0 if me.max_health() < 100.0 else me.max_health() * 0.6, &"arcano")
	ok(_lost(a) >= me.max_health() * 0.7 and p._blood == 0.0, "al romperse estalla por el triple: %.0f" % _lost(a))
	_clean(me, &"la_sed")

func test_ultimo_oficio() -> void:
	var me := _start(&"ultimo_oficio", 2)
	var a := _foe(Vector3(0, 0, -3), 1000.0)
	_hit(me, a)
	var full := _lost(a)
	a.health = 300.0
	_hit(me, a)
	ok(300.0 - a.health > full * 1.2, "remata a los heridos")
	_put(me, &"ultimo_oficio", 4)
	me.mana = 0.0
	me.stamina = 0.0
	a.health = 1.0
	_hit(me, a)
	eq(me.mana, 15.0, "la muerte devuelve maná")
	ok(me.stamina > 0.0, "y resistencia")
	_put(me, &"ultimo_oficio", 6)
	var b := _foe(Vector3(0, 0, -5), 1000.0)
	var c := _foe(Vector3(1, 0, -5), 1000.0)
	b.apply_status(&"sangrado", 5.0, 1.0, me)
	b.health = 100.0
	var worst: Array[float] = [0.0]
	b.damaged.connect(func(_h: HitInfo, r: HitResult) -> void: worst[0] = maxf(worst[0], r.final))
	_hit(me, b, 10.0)
	ok(b.dead and c.has_status(&"sangrado"), "ejecuta y contagia la sangre")
	ok(worst[0] <= 101.0, "sin pegar de más: cargaría la definitiva")
	var boss := _foe(Vector3(0, 0, -9), 1000.0)
	boss.boss = true
	boss.apply_status(&"sangrado", 5.0, 1.0, me)
	boss.health = 100.0
	_hit(me, boss, 10.0)
	ok(not boss.dead, "a los jefes no")
	_clean(me, &"ultimo_oficio")

func test_penitente() -> void:
	var me := _start(&"penitente", 2)
	me.health = me.max_health() * 0.5
	_wait(me, DT)
	eq(GameSession.buff_stacks(&"cj_penitente_2"), 25, "media vida: +25 %")
	var p := _put(me, &"penitente", 4)
	me.mana = 0.0
	ok(me.gear.can_pay_blood(), "puede pagar con sangre")
	var before := me.health
	var s := me.gear.pay_blood(_spell(), 10.0)
	ok(is_equal_approx(before - me.health, 5.0) and is_equal_approx(s.damage, 140.0) and s.statuses[0].id == &"sangrado", "paga con vida, pega más y sangra")
	me.health = 2.0
	me.gear.pay_blood(_spell(), 100.0)
	eq(me.health, 1.0, "nunca te mata")
	p = _put(me, &"penitente", 6)
	var a := _foe(Vector3(0, 0, -3))
	_blow(me, a, 100000.0, &"arcano")
	ok(not me.dead and me.health == 1.0, "queda en 1")
	_blow(me, a, 100000.0, &"arcano")
	ok(not me.dead and me.health == 1.0 and GameSession.stats.get_stat(&"dano_total_pct") >= 80.0, "4 s intocable y furioso")
	me.clock += 5.0
	_blow(me, a, 100000.0, &"arcano")
	ok(me.dead, "una vez cada 90 s")
	_wait(me, 0.6)
	ok(_fxs(me).powers.is_empty(), "muerto se apaga")

func test_yunque_martillo() -> void:
	var me := _start(&"yunque_martillo", 2)
	var a := _foe(Vector3(0, 0, -2))
	_hit(me, a)
	ok(_lost(a) > 100.0, "la armadura suma fuego")
	var p := _put(me, &"yunque_martillo", 4)
	var r := HitResult.new()
	r.blocked = true
	for i in 7:
		p.hurt(HitInfo.new(), r)
	eq(GameSession.buff_stacks(&"cj_yunque_martillo_4"), 5, "Al Rojo hasta 5")
	var b := _foe(Vector3(1, 0, -2))
	_hit(me, a)
	_wait(me, 0.3)
	ok(_lost(b) > 0.0 and p._charge == 0, "descarga en una explosión")
	p = _put(me, &"yunque_martillo", 6)
	for i in 5:
		p.hurt(HitInfo.new(), r)
	_hit(me, a)
	var life := b.health
	_wait(me, 1.2)
	ok(b.health < life and b.has_status(&"quemado"), "Incandescente quema alrededor")
	eq(p.taken(HitInfo.new(), 100.0), 75.0, "y recibís menos")
	_wait(me, 6.0)
	eq(p.taken(HitInfo.new(), 100.0), 100.0, "se enfría")
	_clean(me, &"yunque_martillo")

func test_polvora_mojada() -> void:
	var me := _start(&"polvora_mojada", 2)
	ok(GameSession.stats.get_stat(&"dano_fuego_pct") >= 20.0 and GameSession.stats.get_stat(&"radio_area_pct") >= 20.0, "fuego y radio")
	var p := _put(me, &"polvora_mojada", 4)
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a, 100.0)
	_wait(me, 1.0)
	eq(_lost(a), 100.0, "la mecha todavía arde")
	_wait(me, 1.3)
	ok(_lost(a) > 130.0, "explota por el 30 %%: %.0f" % _lost(a))
	p = _put(me, &"polvora_mojada", 6)
	var others: Array[Combatant] = [_foe(Vector3(1, 0, -3)), _foe(Vector3(-1, 0, -3))]
	_hit(me, a, 100.0)
	_wait(me, 2.05)
	eq(p._wicks.size(), 2, "prende dos más")
	_wait(me, 2.4)
	ok(p._wicks.is_empty() and _lost(others[0]) > 0.0, "y ahí se corta")
	_clean(me, &"polvora_mojada")

func test_pluma_fenix() -> void:
	var me := _start(&"pluma_fenix", 2)
	ok(GameSession.stats.get_stat(&"dano_fuego_pct") >= 25.0, "más fuego")
	_put(me, &"pluma_fenix", 4)
	var a := _foe(Vector3(0, 0, -9))
	var side := _foe(Vector3(6, 0, -5))
	_fxs(me)._on_cast(_spell(), me)
	ok(_lost(a) > 0.0 and _lost(side) == 0.0, "el ave quema en línea")
	var life := a.health
	_fxs(me)._on_cast(_spell(), me)
	eq(a.health, life, "cada 8 s")
	_put(me, &"pluma_fenix", 6)
	_blow(me, a, 100000.0, &"arcano")
	_wait(me, 0.3)
	ok(not me.dead and is_equal_approx(me.health, me.max_health() * 0.35), "renace")
	ok(side.health < side.max_health(), "con una explosión")
	_clean(me, &"pluma_fenix")

func test_erizo() -> void:
	var me := _start(&"erizo", 2)
	ok(GameSession.stats.get_stat(&"espinas") >= 8.0, "espinas")
	var a := _foe(Vector3(0, 0, -2))
	var far := _foe(Vector3(0, 0, -4.8))
	_fxs(me).on_dodge()
	ok(_lost(a) > 0.0 and _lost(far) == 0.0, "esquivar dispara púas a 3 m")
	var near := _lost(a)
	var p := _put(me, &"erizo", 4)
	me.dodge_time = 0.3
	_blow(me, a, 10.0)
	ok(_lost(far) > 0.0 and _lost(a) - near >= near * 1.9, "la esquiva justa, el doble y más lejos")
	p = _put(me, &"erizo", 6)
	var b := _foe(Vector3(0, 0, 4.5))
	var c := _foe(Vector3(0, 0, 2.5))
	for i in 5:
		_fxs(me).on_dodge()
	ok(_lost(b) > 0.0 and not p._stuck.has(c.uid), "a la quinta revienta para los de al lado")
	_clean(me, &"erizo")

func test_rosal_cementerio() -> void:
	var me := _start(&"rosal_cementerio", 2)
	var a := _foe(Vector3(0, 0, -3))
	me.add_shield(50.0)
	_blow(me, a, 20.0, &"arcano")
	eq(_lost(a), 16.0, "devuelve el 80 % de lo absorbido")
	_put(me, &"rosal_cementerio", 4)
	me.shield = 50.0
	var life := a.health
	_wait(me, 0.6)
	ok(a.health < life and a.has_status(&"helado"), "el rosal hiere y frena")
	_put(me, &"rosal_cementerio", 6)
	me.shield = 50.0
	_blow(me, a, 20.0, &"arcano")
	life = a.health
	me.add_shield(-me.shield)
	_wait(me, DT)
	eq(life - a.health, 50.0, "al terminar estalla por el 250 %")
	_clean(me, &"rosal_cementerio")

func test_rey_quieto() -> void:
	var me := _start(&"rey_quieto", 2)
	ok(GameSession.stats.get_stat(&"armadura") >= 20.0 and GameSession.stats.get_stat(&"bloqueo_pct") >= 50.0, "armadura y bloqueo")
	var p := _put(me, &"rey_quieto", 4)
	GameSession.add_buff(&"prueba", {&"espinas": 10.0}, 60.0)
	_wait(me, 1.2)
	eq(GameSession.stats.get_stat(&"espinas"), 20.0, "quieto, doble de espinas")
	_wait(me, 1.0)
	eq(GameSession.stats.get_stat(&"espinas"), 20.0, "sin seguir creciendo")
	eq(p.taken(HitInfo.new(), 100.0), 75.0, "y menos daño")
	me.body().position.x += 1.0
	_wait(me, DT)
	eq(p.taken(HitInfo.new(), 100.0), 100.0, "moverse lo corta")
	_put(me, &"rey_quieto", 6)
	var a := _foe(Vector3(0, 0, -3))
	var got := 0.0
	for i in 5:
		me.health = me.max_health() * 0.5
		var r := _blow(me, a, 20.0, &"arcano")
		got += r.final + r.absorbed
	ok(is_equal_approx(_lost(a), got * 3.0) and me.health > me.max_health() * 0.5 - 20.0, "el quinto devuelve todo: %.0f" % _lost(a))
	_clean(me, &"rey_quieto")

func test_primera_escarcha() -> void:
	var me := _start(&"primera_escarcha", 2)
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a)
	var full := _lost(a)
	a.apply_status(&"helado", 5.0, 30.0, me)
	var life := a.health
	_hit(me, a)
	ok(life - a.health >= full * 1.19, "más daño a los helados")
	_put(me, &"primera_escarcha", 4)
	var back := _foe(Vector3(0, 0, -9))
	for i in 3:
		_hit(me, a, 10.0)
	ok(_lost(back) > 0.0 and back.has_status(&"helado"), "el carámbano sigue de largo")
	var p := _put(me, &"primera_escarcha", 6)
	var c := _foe(Vector3(3, 0, -3), 5.0)
	c.apply_status(&"helado", 5.0, 30.0, me)
	_hit(me, c)
	eq(p._statues.size(), 1, "deja estatua")
	ok(not tree.get_nodes_in_group(&"decoys").is_empty(), "que atrae golpes")
	var d := _foe(Vector3(4, 0, -3))
	_wait(me, 4.3)
	ok(p._statues.is_empty() and _lost(d) > 0.0, "y estalla")
	_clean(me, &"primera_escarcha")

func test_lago_quieto() -> void:
	var me := _start(&"lago_quieto", 2)
	ok(GameSession.stats.get_stat(&"dano_hielo_pct") >= 20.0 and GameSession.stats.get_stat(&"duracion_pct") >= 10.0, "hielo y duración")
	_put(me, &"lago_quieto", 4)
	var a := _foe(Vector3(0, 0, -4))
	var far := _foe(Vector3(0, 0, -6.5))
	_wait(me, 1.0)
	ok(a.has_status(&"helado") and not far.has_status(&"helado"), "enfría a 5 m")
	var p := _put(me, &"lago_quieto", 6)
	_wait(me, 0.6)
	ok(a.has_status(&"congelado") and far.has_status(&"congelado"), "la helada congela a 7 m")
	eq(p.boost(a, HitInfo.new()), 1.3, "y reciben 30 % más")
	me.clock += 5.0
	eq(p.boost(a, HitInfo.new()), 1.0, "por 4 s")
	_clean(me, &"lago_quieto")

func test_reloj_parado() -> void:
	var me := _start(&"reloj_parado", 2)
	ok(GameSession.stats.get_stat(&"reduccion_enfriamiento") >= 10.0, "más recarga")
	var p := _put(me, &"reloj_parado", 4)
	me.mana = 0.0
	for i in 5:
		_fxs(me).caster.cooldowns[&"prueba"] = 3.0
		_fxs(me)._on_cast(_spell(), me)
	ok(me.mana == 10.0 and not _fxs(me).caster.cooldowns.has(&"prueba"), "el quinto es gratis y sin recarga")
	var pegan: Array[float] = []
	for i in 6:
		var s := _spell()
		_fxs(me).prepare(s)
		pegan.append(s.damage)
		_fxs(me)._on_cast(s, me)
	eq(pegan, [100.0, 100.0, 100.0, 100.0, 300.0, 100.0] as Array[float], "y solo él pega el triple")
	p = _put(me, &"reloj_parado", 6)
	var a := _foe(Vector3(0, 0, -8))
	me.health = me.max_health() * 0.2
	_wait(me, DT)
	ok(a.has_status(&"aturdido") and p._left > 0.0, "se para el tiempo")
	_hit(me, a, 100.0)
	var first := _lost(a)
	_wait(me, 3.2)
	ok(_lost(a) > first * 1.35 and _lost(a) <= first * 1.51, "y se repite la mitad: %.0f de %.0f" % [_lost(a), first])
	_clean(me, &"reloj_parado")

func test_la_pala() -> void:
	var me := _start(&"la_pala", 2)
	for i in 30:
		var f := _foe(Vector3(0, 0, -3), 1.0)
		_hit(me, f)
	ok(SummonAlly.of(me).size() >= 1, "algunos se levantan")
	var p := _put(me, &"la_pala", 2)
	p = _put(me, &"la_pala", 4)
	p.raise_anima(Vector3(1, 0, -2))
	var anima := p.animas()[0] as SummonAlly
	var life := anima.combatant.health
	eq(p.taken(HitInfo.make(null, 1.0, &"fisico", []), 100.0), 85.0, "las ánimas se llevan el 15 %")
	ok(anima.combatant.health < life, "y lo pagan")
	_put(me, &"la_pala", 6)
	me.procs.clear()
	_fxs(me).powers[&"la_pala"].raise_anima(Vector3(1, 0, -2))
	var a := _foe(Vector3(0, 0, -12))
	_hit(me, a, 10.0, [&"arma", &"melee", &"pesado"])
	ok(_lost(a) > 10.0 and (SummonAlly.of(me)[0] as SummonAlly).global_position.distance_to(a.world_position()) <= 2.0, "el pesado las manda encima")
	life = a.health
	_hit(me, _foe(Vector3(1, 0, -12)), 10.0, [&"arma", &"melee", &"pesado"])
	eq(a.health, life, "una vez por golpe, no por enemigo tocado")
	_clean(me, &"la_pala")

func test_titiritero() -> void:
	var me := _start(&"titiritero", 2)
	_wait(me, 0.3)
	eq(SummonAlly.of(me).size(), 1, "siempre hay un ánima")
	eq(SummonAlly.cap_of(me), 4, "y una más de tope")
	_put(me, &"titiritero", 4)
	_wait(me, 0.3)
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a, 100.0)
	eq(_lost(a), 125.0, "cada ánima pega el 25 %")
	var p := _put(me, &"titiritero", 6)
	_wait(me, 0.3)
	var extra := p.raise_anima(Vector3(1, 0, -1))
	_wait(me, 0.3)
	extra.expire()
	_wait(me, 3.2)
	eq(SummonAlly.of(me).size(), 2, "la que cae vuelve")
	(SummonAlly.of(me)[1] as SummonAlly).expire()
	_wait(me, 3.2)
	eq(SummonAlly.of(me).size(), 1, "una sola vez")
	_clean(me, &"titiritero")
	eq(SummonAlly.of(me).size(), 0, "sin el conjunto se va")

func test_corona_nadie() -> void:
	var me := _start(&"corona_nadie", 2)
	ok(GameSession.stats.get_stat(&"poder_invocacion_pct") >= 40.0, "invocación")
	var p := _put(me, &"corona_nadie", 4)
	for i in 7:
		_hit(me, _foe(Vector3(0, 0, -3), 1.0))
	_wait(me, 0.3)
	eq(GameSession.buff_stacks(&"cj_corona_nadie_4"), 5, "crecen hasta cinco veces")
	ok(SummonAlly.of(me).size() >= 1 and is_equal_approx((SummonAlly.of(me)[0] as SummonAlly).might, 1.5), "y se levantan")
	p = _put(me, &"corona_nadie", 6)
	p.raise_anima(Vector3(1, 0, -1))
	p.raise_anima(Vector3(-1, 0, -1))
	_wait(me, 5.2)
	eq(SummonAlly.of(me).size(), 1, "se juntan en una")
	var giant := SummonAlly.of(me)[0] as SummonAlly
	ok(giant.might >= 3.0 and giant.splash > 0.0, "enorme y en área")
	_wait(me, 8.3)
	eq(SummonAlly.of(me).size(), 0, "por 8 s")
	_clean(me, &"corona_nadie")

func test_pararrayos() -> void:
	var me := _start(&"pararrayos", 2)
	ok(GameSession.stats.get_stat(&"dano_electricidad_pct") >= 15.0, "electricidad")
	var p := _put(me, &"pararrayos", 4)
	var a := _foe(Vector3(0, 0, -3))
	var b := _foe(Vector3(3, 0, -2))
	for i in 5:
		_hit(me, a, 10.0)
	ok(_lost(b) > 0.0 and b.has_status(&"aturdido") and b.has_status(&"electrizado"), "al quinto, onda")
	p = _put(me, &"pararrayos", 6)
	var life := b.health
	eq(p.taken(HitInfo.new(), 100.0), 80.0, "parte del daño va a los electrizados")
	ok(b.health < life, "que lo sufren")
	_clean(me, &"pararrayos")

func test_dinamo() -> void:
	var me := _start(&"dinamo", 2)
	ok(GameSession.stats.get_stat(&"vel_ataque") >= 108.0, "más velocidad")
	var p := _put(me, &"dinamo", 4)
	var a := _foe(Vector3(0, 0, -3))
	var base := GameSession.stats.get_stat(&"vel_ataque")
	for i in 12:
		_hit(me, a, 10.0)
	eq(GameSession.stats.get_stat(&"vel_ataque"), base + 30.0, "Corriente hasta 10")
	GameSession._tick_buffs(2.1)
	_wait(me, DT)
	eq(p._current, 0, "se corta sin pegar")
	p = _put(me, &"dinamo", 6)
	var b := _foe(Vector3(2, 0, -3))
	for i in 11:
		_hit(me, a, 10.0)
	ok(_lost(b) > 0.0, "con 10 los golpes saltan")
	var life := a.health + b.health
	_wait(me, 1.1)
	ok(a.health + b.health < life, "y caen rayos solos")
	_clean(me, &"dinamo")

func test_nube_negra() -> void:
	var me := _start(&"nube_negra", 2)
	ok(GameSession.stats.get_stat(&"dano_electricidad_pct") >= 25.0, "electricidad")
	var p := _put(me, &"nube_negra", 4)
	var a := _foe(Vector3(0, 0, -3))
	_wait(me, 2.2)
	ok(_lost(a) > 0.0, "la nube fulmina sola")
	p = _put(me, &"nube_negra", 6)
	var b := _foe(Vector3(1.5, 0, -3))
	var r := HitResult.new()
	r.crit = true
	for i in 3:
		me.clock += 0.6
		p.raw_hit(a, HitInfo.new(), r)
	ok(p._count == 3 and _lost(b) > 0.0, "los críticos la disparan y el tercero es en área")
	_clean(me, &"nube_negra")

func test_tres_oficios() -> void:
	var me := _start(&"tres_oficios", 2)
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a, 100.0)
	var life := a.health
	_hit(me, a, 100.0, [&"hechizo"], &"fuego")
	eq(life - a.health, 120.0, "el hechizo después del arma pega más")
	_put(me, &"tres_oficios", 4)
	var b := _foe(Vector3(1, 0, -3))
	_hit(me, a, 10.0)
	_hit(me, a, 10.0, [&"hechizo"], &"hielo")
	_fxs(me).on_dodge()
	_wait(me, 0.3)
	ok(_lost(b) > 0.0, "arma, hechizo y esquive: explota")
	_put(me, &"tres_oficios", 6)
	me.clock += 9.0
	_hit(me, a, 10.0)
	_hit(me, a, 10.0, [&"hechizo"], &"hielo")
	_fxs(me).on_dodge()
	ok(GameSession.stats.get_stat(&"dano_total_pct") >= 30.0, "Maestría")
	_clean(me, &"tres_oficios")

func test_espejo_roto() -> void:
	var me := _start(&"espejo_roto", 2)
	var a := _foe(Vector3(0, 0, -3))
	for i in 40:
		_hit(me, a, 10.0, [&"hechizo"], &"arcano")
	ok(_lost(a) > 405.0, "a veces pega dos veces: %.0f" % _lost(a))
	var p := _put(me, &"espejo_roto", 4)
	for i in 8:
		_fxs(me)._on_cast(_spell(), me)
	eq(GameSession.buff_stacks(&"cj_espejo_roto_4"), 6, "seis esquirlas")
	ok(GameSession.stats.get_stat(&"dano_total_pct") >= 18.0, "+3 % cada una")
	p = _put(me, &"espejo_roto", 6)
	for i in 6:
		_fxs(me)._on_cast(_spell(), me)
	var life := a.health
	_hit(me, a, 10.0)
	ok(life - a.health > p.power() * 3.0 and p._shards.is_empty(), "las dispara todas")
	_clean(me, &"espejo_roto")

func test_la_veleta() -> void:
	var me := _start(&"la_veleta", 2)
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a, 100.0)
	ok(_lost(a) >= 120.0, "suma el elemento de turno: %.0f" % _lost(a))
	var p := _put(me, &"la_veleta", 4)
	var b := _foe(Vector3(4, 0, 0))
	_wait(me, 8.2)
	ok(_lost(b) > 0.0 and p._turn == 1, "al rotar estalla")
	p = _put(me, &"la_veleta", 6)
	var h := HitInfo.make(me, 1.0, &"fuego", [])
	eq(p.boost(a, h), 1.0, "con un elemento, nada")
	h.element = &"hielo"
	eq(p.boost(a, h), 1.25, "con dos, 25 % más")
	me.clock += 6.0
	eq(p.boost(a, h), 1.0, "en 5 s")
	_clean(me, &"la_veleta")

func test_nothing_touches_allies_or_neutrals() -> void:
	var me := _start(&"pararrayos", 6)
	var urn := actor(Combatant.Faction.NEUTRAL, 100.0, Vector3(1, 0, -2))
	var friend := actor(P, 100.0, Vector3(-1, 0, -2))
	var a := _foe(Vector3(0, 0, -2))
	for i in 10:
		_hit(me, a, 10.0)
	ok(urn.health == urn.max_health() and friend.health == friend.max_health(), "solo enemigos")
	_hit(me, urn, 1.0)
	ok(_power(me, &"pararrayos")._count < 5, "romper urnas no cuenta")

func test_pantalla() -> void:
	_start(&"erizo", 4)
	var screen: Control = (load("res://scenes/ui/conjuntos.tscn") as PackedScene).instantiate()
	tree.root.add_child(screen)
	_nodes.append(screen)
	eq(screen.find_children("set_*", "Button", true, false).size(), 43, "los treinta y dos y las once órdenes")
	eq(screen.selected, &"erizo", "arranca en el que llevás")
	screen._select(&"la_veleta")
	var texts: Array = screen._detail.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	ok(texts.has("La Veleta") and texts.count("Falta") == 7, "detalle con sus siete piezas")

## El tope de ánimas echa a las comunes: ni al gigante ni al títere.
func test_special_animas_keep_their_place() -> void:
	var me := _start(&"titiritero", 2)
	_wait(me, 0.5)
	var puppet: Variant = _power(me, &"titiritero")._puppet
	for i in 6:
		SummonAlly.summon(me, Vector3(i, 0, -2))
	eq(SummonAlly.of(me).size(), SummonAlly.cap_of(me), "respeta el tope")
	ok(is_instance_valid(puppet) and not (puppet as SummonAlly)._gone, "el títere sigue")
	(puppet as SummonAlly).global_position = Vector3(40, 0, 0)
	_wait(me, 0.5)
	ok((puppet as SummonAlly).global_position.distance_to(me.world_position()) < 3.0, "y si quedó lejos, vuelve")
	_clean(me, &"titiritero")

## Con un hechizo de escudo encima, el de sangre no pasa del tope ni queda huérfano.
func test_blood_shield_next_to_a_spell_shield() -> void:
	var me := _start(&"la_sed", 6)
	var p := _power(me, &"la_sed") as SetPower
	var a := _foe(Vector3(0, 0, -3))
	me.heal(1000.0)
	var blood := me.shield
	var spec := _spell()
	spec.shield = 100.0
	spec.duration = 8.0
	var sh := SpellShield.raise(me, spec)
	_blow(me, a, 60.0, &"arcano")
	_wait(me, DT)
	ok(absf(p._blood - minf(blood, me.shield - sh.remaining)) < 0.01, "la sangre es lo que no es del hechizo: %.0f de %.0f" % [p._blood, me.shield])
	sh._close()
	_wait(me, DT)
	ok(absf(me.shield - p._blood) < 0.01, "al irse el hechizo no queda escudo sin dueño")
	_clean(me, &"la_sed")
