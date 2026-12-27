extends "res://tests/conjuntos_case.gd"
## El equipo suma al daño, los conjuntos caen, se activan por cantidad y cada efecto hace lo que dice.

func test_armor_and_weapons_add_damage() -> void:
	var c := GameSession.character
	c.level = 10
	c.equipment.clear()
	var bare := DamageSheet.now(c)
	var sword := LootService.make_item(&"espada_acero", 10)
	c.equipment[&"arma_principal"] = sword
	var armed := DamageSheet.now(c)
	ok(armed.golpe > bare.golpe * 2.0, "la espada suma: %.0f a %.0f" % [bare.golpe, armed.golpe])
	for id: StringName in [&"placas_torso_1", &"cuero_torso_1", &"cuero_manos_0", &"placas_manos_0"]:
		var it := LootService.make_item(id, 10)
		var after := DamageSheet.wearing(c, it, it.definition().slot)
		ok(after.golpe > armed.golpe, "%s suma al golpe" % id)
	var robe := LootService.make_item(&"tunica_torso_1", 10)
	ok(DamageSheet.wearing(c, robe, &"torso").hechizo > armed.hechizo, "la túnica suma al hechizo")
	var staff := LootService.make_item(&"baston_aprendiz", 10)
	ok(DamageSheet.wearing(c, staff, &"arma_principal").golpe > DamageSheet.wearing(c, staff, &"arma_principal").hechizo, "el bastón también pega con su daño de arma")
	c.equipment[&"torso"] = LootService.make_item(&"placas_torso_1", 10)
	var parts := DamageSheet.by_piece(c)
	ok(parts.size() == 2 and parts[0].slot == &"arma_principal" and parts[1].golpe > 0.0, "cuánto suma cada pieza")

func test_elemental_hits() -> void:
	var me := actor(P)
	for q: Array in [[&"golpe_fuego", &""], [&"golpe_hielo", &"helado"], [&"golpe_electricidad", &""], [&"golpe_veneno", &"envenenado"], [&"golpe_sangrado", &"sangrado"]]:
		var foe := _foe(Vector3(0, 0, -2))
		me.stats.set_base(q[0], 10.0)
		_hit(me, foe)
		var lost := foe.max_health() - foe.health
		if q[1] in [&"envenenado", &"sangrado"]:
			eq(foe.statuses[q[1]].potency, 2.0, "%s: 10 en 5 s" % q[0])
			_hit(me, foe)
			eq(foe.statuses[q[1]].potency, 4.0, "%s: se acumula" % q[0])
			for i in 9:
				_hit(me, foe)
			eq(foe.statuses[q[1]].potency, 10.0, "%s: hasta cinco veces" % q[0])
		else:
			eq(lost, 110.0, "%s: +10 de una" % q[0])
			ok(q[1] == &"" or foe.has_status(q[1]), "%s deja %s" % q)
		me.stats.set_base(q[0], 0.0)

func test_sets_are_complete_and_drop() -> void:
	eq(_sets().size(), 32, "treinta y dos conjuntos")
	var kinds := {}
	for col: CollectionDefinition in _sets():
		kinds[col.kind] = int(kinds.get(col.kind, 0)) + 1
	eq(kinds.size(), 8, "ocho tipos")
	ok(kinds.values().all(func(v: int) -> bool: return v == 4), "cuatro por tipo: %s" % kinds)
	for col: CollectionDefinition in _sets():
		eq(col.pieces.size(), 7, "%s: siete piezas" % col.id)
		eq(col.steps(), [2, 4, 6], "%s: 2, 4 y 6" % col.id)
		var slots := {}
		for p: StringName in col.pieces:
			var d := Database.get_def(&"item", p) as ItemDefinition
			ok(d != null and d.collection == col.id and not d.droppable, "%s: pieza %s" % [col.id, p])
			slots[d.slot] = true
			ok(d.model_path == "" or ResourceLoader.exists(d.model_path), "%s: modelo" % p)
		eq(slots.size(), 6 + int(slots.size() == 7), "%s: armadura, arma y algo más" % col.id)
		ok(slots.size() >= 6 and slots.has(&"arma_principal"), "%s: tiene arma y no repite casi nada" % col.id)
		var two := col.pieces.any(func(p: StringName) -> bool: return (Database.get_def(&"item", p) as ItemDefinition).two_handed)
		ok(not (two and slots.has(&"arma_secundaria")), "%s: a dos manos sin escudo ni grimorio" % col.id)
		for n: int in col.steps():
			ok(String(col.texts.get(n, "")) != "", "%s: dice qué hace con %d" % [col.id, n])
			if col.flag_bonuses.has(n):
				ok(SetEffects.P.has(StringName(col.flag_bonuses[n])) or n == 2 or ResourceLoader.exists(SetEffects.SETS % col.id), "%s: %s existe" % [col.id, col.flag_bonuses[n]])
	var rng := LootService.seeded(11)
	eq(LootService.make_set_piece(1, rng), null, "a nivel 1 no hay conjuntos")
	var it := LootService.make_set_piece(6, rng)
	ok(it.rarity == &"conjunto", "a nivel 6 salen los primeros")
	eq(LootService.make_item(&"cj_zarza_torso", 9, &"comun").rarity, &"conjunto", "una pieza de conjunto siempre lo es")
	var named := LootService.drop({"id": &"acechador_colmillo", "level": 10, "elite": false, "named": true}, rng)
	ok(named.items.any(func(i: ItemInstance) -> bool: return i.rarity == &"conjunto"), "los que tienen nombre dejan una pieza")
	# Tramos: pocos al principio, cada vez más.
	eq(range(5).map(func(i: int) -> int: return LootService.sets_in(i).size()), [3, 5, 8, 10, 6], "conjuntos por tramo")
	for q: Array in [[8, 0], [20, 1], [35, 2], [50, 3], [70, 4]]:
		GameSession.character.inventory.clear()
		GameSession.character.equipment.clear()
		var own_band := 0
		for i in 400:
			own_band += int(LootService.band_of((Database.get_def(&"collection", LootService.make_set_piece(q[0], rng).definition().collection) as CollectionDefinition).min_level) == q[1])
		ok(own_band >= 320 and own_band < 400, "nivel %d: casi todo de su tramo, y alguna sorpresa (%d de 400)" % [q[0], own_band])
	# Lo empezado tira, y no se repite nada mientras falte algo.
	_wear(&"yunque_martillo", 3, 10)
	var same := 0
	var repeated := 0
	for i in 600:
		var p := LootService.make_set_piece(10, rng)
		same += int(p.definition().collection == &"yunque_martillo")
		repeated += int(GameSession.character.equipment.values().any(func(w: ItemInstance) -> bool: return w.base_id == p.base_id))
	ok(same > 390 and repeated == 0, "tira a completar: %d de 600, %d repetidas" % [same, repeated])
	# Con un conjunto entero en la bolsa, pedirlo a él todavía da algo.
	var full := Database.get_def(&"collection", &"erizo") as CollectionDefinition
	GameSession.character.inventory.clear()
	for p: StringName in full.pieces.slice(0, 6):
		GameSession.character.inventory.append(LootService.make_item(p, 15, &"conjunto"))
	eq(LootService.make_set_piece(15, rng, &"erizo").base_id, full.pieces[6], "la que falta")

## Cuántas piezas hacen falta en promedio para juntar uno entero: se puede siempre, y cada tramo cuesta más.
func test_each_band_takes_longer() -> void:
	var rng := LootService.seeded(3)
	var needed: Array[float] = []
	for level: int in [10, 20, 35, 50]:
		var total := 0
		for run in 12:
			GameSession.character.equipment.clear()
			GameSession.character.inventory.clear()
			for n in 400:
				GameSession.character.inventory.append(LootService.make_set_piece(level, rng))
				total += 1
				var own := LootService.owned_pieces()
				if own.values().any(func(d: Dictionary) -> bool: return d.size() == 7):
					break
		needed.append(total / 12.0)
	for i in 3:
		ok(needed[i + 1] > needed[i], "cada tramo cuesta más: %s" % [needed])
	ok(needed[0] < 12.0 and needed[3] < 40.0, "y ninguno es imposible: %s" % [needed])

func test_abyss_gives_one_whole_set() -> void:
	var c := GameSession.character
	for bow: bool in [false, true]:
		c.equipment.clear()
		c.inventory.clear()
		c.stash.clear()
		c.level = 8
		c.equipment[&"arma_principal"] = LootService.make_item(&"arco_caza" if bow else &"espada_acero", 8)
		for q: StringName in [&"m5_custodio", &"v1_costuras", &"v3_colmillo", &"v6_camposanto", &"v7_cabezas", &"v8_letra", &"v10_campanero", &"v11_noche", &"v12_primero", &"e4_heraldo"]:
			var items: Array = (Database.get_def(&"quest", q) as QuestDefinition).rewards.items
			ok(items.any(func(i: String) -> bool: return i.begins_with("abismo")), "%s da su parte" % q)
			for i: String in items:
				if i.begins_with("abismo"):
					QuestService._give_item(StringName(i))
			c.level += 1
		var col := LootService.abyss_set()
		eq(col.id, &"primera_escarcha" if bow else &"yunque_martillo", "va con el arma que usás")
		eq((LootService.owned_pieces()[col.id] as Dictionary).size(), 7, "%s: entero al salir de El Abismo" % col.id)
		for it: ItemInstance in c.equipment.values() + c.inventory + c.stash:
			if it.definition().collection == col.id:
				ok(it.level >= 17, "%s creció con vos (%d)" % [it.base_id, it.level])

func test_later_sets_add_more() -> void:
	var last := -1.0
	for band in 5:
		var col := LootService.sets_in(band)[0] as CollectionDefinition
		_wear(col.id, 6, 65)
		GameSession.rebuild_stats()
		var plus := GameSession.stats.get_stat(&"dano_total_pct")
		ok(plus > last, "%s: +%.0f %% de todo el daño" % [col.id, plus])
		ok(band == 0 or col.text(6).contains("+%d %%" % roundi(CollectionDefinition.POWER[band])), "%s: lo dice" % col.id)
		last = plus

func test_rarer_is_stronger() -> void:
	var last := 0.0
	for r: StringName in Formulas.RARITIES:
		if r in [&"conjunto", &"legendario", &"mitico"]:
			continue
		var it := LootService.make_item(&"espada_acero", 20, r, LootService.seeded(4))
		it.affixes.clear()
		var d: float = it.stat_totals()[&"dano_arma"]
		ok(d > last, "%s: %.1f" % [r, d])
		last = d
	eq(Formulas.RARITY_POWER.keys(), Formulas.RARITIES as Array, "todas las rarezas, en orden")
	var steps: Array = Formulas.RARITY_POWER.values()
	for i in steps.size() - 1:
		ok(steps[i + 1] > steps[i], "cada rareza rinde más")
	ok(LootService.make_item(&"cj_la_veleta_torso", 60).power() > LootService.make_item(&"cj_yunque_martillo_torso", 60).power() * 1.4, "un conjunto de los últimos rinde más")

func test_bonus_steps() -> void:
	for col: CollectionDefinition in _sets():
		for n in 8:
			_wear(col.id, n)
			for need: int in col.flag_bonuses:
				eq(GameSession.stats.has_flag(StringName(col.flag_bonuses[need])), n >= need, "%s con %d piezas: %s" % [col.id, n, col.flag_bonuses[need]])
	_wear(&"botica_negra", 2)
	GameSession.character.equipment[&"torso"].durability = 0
	GameSession.rebuild_stats()
	ok(not GameSession.stats.has_flag(&"cj_veneno_2"), "una pieza rota no cuenta")

func test_poison_set() -> void:
	_wear(&"botica_negra", 6)
	var me := _me()
	var a := _foe(Vector3(0, 0, -3))
	var b := _foe(Vector3(1, 0, -3))
	_hit(me, a)
	ok(a.has_status(&"envenenado"), "envenena")
	for i in 3:
		_hit(me, a)
	var before := a.health
	var owed: float = a.statuses[&"envenenado"].potency * a.statuses[&"envenenado"].time
	_hit(me, a)
	_hit(me, a)
	ok(before - a.health > 200.0 + owed, "cobra el veneno de una vez: %.0f, debía %.0f" % [before - a.health, owed])
	a.health = 1.0
	_hit(me, a)
	_wait(me, 0.3)
	ok(not a.is_alive() and b.has_status(&"envenenado") and b.health < b.max_health(), "la nube envenena al de al lado")

func test_fire_set() -> void:
	_wear(&"ceniza_viva", 6)
	var me := _me()
	var a := _foe(Vector3(0, 0, -3))
	var b := _foe(Vector3(1, 0, -3))
	for i in 3:
		_hit(me, a)
	ok(a.has_status(&"quemado") and b.health == b.max_health(), "quema, todavía sin explosión")
	_hit(me, a)
	ok(b.health < b.max_health(), "el cuarto golpe explota")
	var c := _foe(Vector3(0, 0, -4), 60.0)
	c.apply_status(&"quemado", 4.0, 1.0, me)
	_hit(me, c, 100.0)
	_wait(me, 0.3)
	eq(GameSession.buff_stacks(&"cj_brasa"), 1, "matar a un quemado suma Brasa")
	ok(GameSession.stats.get_stat(&"dano_total_pct") >= 5.0, "y sube todo el daño")
	var one := 100.0 * 0.3 / 4.0
	ok(a.statuses[&"quemado"].potency >= one * 3.0, "la quemadura se acumula")
	_wear(&"ceniza_viva", 4)
	_wait(me, 0.6)
	ok(GameSession.buffs[&"cj_brasa"].left <= 0.0, "sin las seis piezas, la Brasa se apaga")

func test_ice_set() -> void:
	_wear(&"vela_invierno", 6)
	var me := _me()
	me.mana = 0.0
	var a := _foe(Vector3(0, 0, -3))
	var b := _foe(Vector3(1.5, 0, -3))
	for i in 9:
		if a.has_status(&"congelado"):
			break
		_hit(me, a, 10.0)
	ok(a.has_status(&"congelado"), "de tanto enfriar, congela")
	ok(me.mana > 0.0 and me.shield > 0.0, "congelar devuelve maná y da escudo")
	_hit(me, a, 10.0)
	_wait(me, 0.3)
	ok(b.health < b.max_health() and b.has_status(&"helado"), "las esquirlas alcanzan al de al lado")

func test_storm_set() -> void:
	_wear(&"cielo_partido", 6)
	var me := _me()
	var a := _foe(Vector3(0, 0, -3))
	var b := _foe(Vector3(3, 0, -3))
	me.clock += 1.0
	GameSession.stats.set_base(&"critico_prob", 1000.0)
	a.receive(HitInfo.make(me, 100.0, &"fisico", [&"arma", &"melee"]))
	ok(b.health < b.max_health(), "el crítico salta")
	GameSession.stats.set_base(&"critico_prob", 0.0)
	var life := b.health
	_hit(me, a)
	eq(b.health, life, "sin carga no hay rayo")
	for i in 40:
		me.body().position.x += 0.8 * (1 if i % 2 == 0 else -1)
		_fxs(me).step(DT)
	_hit(me, a)
	ok(a.has_status(&"aturdido"), "cargado, el golpe llama un rayo que aturde")

func test_blood_set() -> void:
	_wear(&"carnicero", 6)
	var me := _me()
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a)
	ok(a.has_status(&"sangrado"), "sangra")
	me.health = me.max_health() * 0.5
	var life := a.health
	_hit(me, a, 100.0, [&"arma", &"melee", &"pesado"])
	ok(life - a.health >= 149.0 and me.health > me.max_health() * 0.5, "el pesado pega más y cura: %.0f" % (life - a.health))
	for i in 10:
		_hit(me, _foe(Vector3(0, 0, -5), 1.0))
	eq(GameSession.buff_stacks(&"cj_frenesi"), 8, "Frenesí hasta 8")
	ok(GameSession.stats.get_stat(&"vel_ataque") > 120.0, "y más velocidad")

func test_thorn_set() -> void:
	_wear(&"zarza", 6)
	var me := _me()
	me.health = me.max_health()
	var a := _foe(Vector3(0, 0, -2))
	var h := HitInfo.make(a, 50.0, &"arcano", [])
	h.can_crit = false
	me.receive(h)
	var back := a.max_health() - a.health
	ok(back > 20.0, "devuelve parte del daño: %.0f" % back)
	_wait(me, 8.2)
	ok(a.max_health() - a.health > back + 60.0, "el rencor estalla a los 8 s: %.0f" % (a.max_health() - a.health))
	me.blocking = true
	me.block_started = me.clock - 5.0
	me.stamina = 100.0
	var life := a.health
	h = HitInfo.make(a, 10.0, &"fisico", [])
	h.direction = Vector3(0, 0, 1)
	me.receive(h)
	ok(life - a.health > 20.0, "bloquear hace brotar zarzas: %.0f" % (life - a.health))

func test_choir_set() -> void:
	_wear(&"coro_animas", 6)
	var me := _me()
	var a := _foe(Vector3(0, 0, -3))
	_hit(me, a, 10.0)
	ok(a.has_status(&"maldito"), "maldice")
	a.health = 1.0
	_hit(me, a)
	eq(SummonAlly.of(me).size(), 1, "el maldito se levanta")
	_wait(me, 0.6)
	eq(GameSession.stats.get_stat(&"dano_total_pct") - CollectionDefinition.POWER[1], 8.0, "cada ánima suma daño")
	var b := _foe((SummonAlly.of(me)[0] as SummonAlly).global_position)
	(SummonAlly.of(me)[0] as SummonAlly).expire()
	_wait(me, 0.8)
	ok(b.health < b.max_health(), "al irse estalla")

func test_prism_set() -> void:
	_wear(&"cinco_colores", 6)
	var me := _me()
	var a := _foe(Vector3(0, 0, -3))
	var n := 0
	for e: StringName in [&"fuego", &"hielo", &"electricidad"]:
		n += 1
		_hit(me, a, 10.0, [&"hechizo"], e)
		eq(GameSession.buff_stacks(&"cj_prisma"), n, "Prisma %d" % n)
	var b := _foe(Vector3(1, 0, -3))
	_hit(me, a, 10.0, [&"hechizo"], &"arcano")
	eq(GameSession.stats.get_stat(&"dano_total_pct") - CollectionDefinition.POWER[2], 40.0, "+10 % por color")
	_wait(me, 0.8)
	ok(b.health < b.max_health(), "con cuatro cae un meteoro")

func test_review_cases() -> void:
	# El cobro del veneno que mata también deja la nube.
	_wear(&"botica_negra", 6)
	var me := _me()
	var a := _foe(Vector3(0, 0, -3), 120.0)
	var b := _foe(Vector3(1.5, 0, -3))
	a.apply_status(&"envenenado", 5.0, 200.0, me)
	for i in 5:
		_hit(me, a, 1.0)
	_wait(me, 0.3)
	ok(a.dead and b.has_status(&"envenenado"), "cobrar el veneno mata y la nube sale igual")
	# Con espada sola, el frío del conjunto alcanza para congelar aunque se vaya yendo.
	_wear(&"vela_invierno", 2)
	me.stats = GameSession.stats
	var c := _foe(Vector3(0, 0, -3))
	var n := 0
	while not c.has_status(&"congelado") and n < 20:
		n += 1
		_hit(me, c, 10.0)
		advance(c, 0.5)
	ok(n <= 6, "congela a los %d golpes de espada" % n)
	# Congelados que caen juntos estallan todos.
	_wear(&"vela_invierno", 4)
	me.stats = GameSession.stats
	for x: float in [0.0, 1.0, 2.0]:
		var f := _foe(Vector3(x, 0, -9), 10.0)
		f.apply_status(&"congelado", 2.0, 0.0, me)
		_hit(me, f, 500.0)
	eq(_fxs(me)._queue.size(), 3, "tres congelados, tres estallidos")
	# Romper urnas no es pelear.
	_wear(&"carnicero", 6)
	me.stats = GameSession.stats
	_hit(me, actor(Combatant.Faction.NEUTRAL, 1.0, Vector3(0, 0, -2)))
	eq(GameSession.buff_stacks(&"cj_frenesi"), 0, "una urna no da Frenesí")

func test_pace_orders_weapons() -> void:
	var s := StatBlock.new()
	s.set_base(&"vel_ataque", 100.0)
	s.set_base(&"dano_arma", 10.0)
	var sword := DamageSheet.of(s, Database.get_def(&"item", &"espada_hierro"))
	var bow := DamageSheet.of(s, Database.get_def(&"item", &"arco_caza"))
	ok(sword.segundo > sword.golpe * 1.5, "la espada pega más de un golpe por segundo: %.1f" % (sword.segundo / sword.golpe))
	ok(bow.segundo < sword.segundo, "a igual daño, el arco es más lento")

# ---------------- Balance ----------------

const SIM := 18.0

var _was: Dictionary = {} ## vida que tenía cada enemigo en el paso anterior

## Medio minuto de pelea a su nivel: espada cada 0,8 s (cada cuarta pesada), un hechizo de elemento rotado cada 1,6 s,
## una esquiva cada 3 s, un bloqueo cada 4 s y un escudo cada 6 s. La vida sube y baja y el maná se acaba a ratos. Contra tandas de cuatro
## (la siguiente llega a los 2 s de caer la anterior) o contra un jefe solo. Devuelve vida quitada por segundo con alguien enfrente.
func _brawl(level: int, set_id: StringName, n: int, elements: Array, boss := false) -> float:
	var c := GameSession.character
	c.level = level
	c.equipment.clear()
	GameSession.buffs.clear()
	var slots: Array[StringName] = [&"cabeza", &"torso", &"manos", &"piernas", &"botas"]
	c.equipment[&"arma_principal"] = LootService.make_item(&"espada_acero", level, &"raro", LootService.seeded(2))
	for i in slots.size():
		c.equipment[slots[i]] = LootService.make_item(StringName("cuero_%s_2" % slots[i]), level, &"raro", LootService.seeded(10 + i))
	c.equipment[&"anillo_1"] = LootService.make_item(&"anillo_cobre", level, &"raro", LootService.seeded(20))
	if n > 0:
		for p: StringName in (Database.get_def(&"collection", set_id) as CollectionDefinition).pieces.slice(0, n):
			var it := LootService.make_item(p, level, &"conjunto", LootService.seeded(30))
			var slot := &"anillo_1" if it.definition().slot == &"anillo" else it.definition().slot
			if c.equipment.has(slot):
				it.affixes = c.equipment[slot].affixes # mismas propiedades: se compara solo lo que da el conjunto
			c.equipment[slot] = it
	GameSession.rebuild_stats()
	cleanup() # los de la pelea anterior se quedarían recibiendo rayos
	var me := _me()
	me.stats = GameSession.stats
	me.refill()
	var hp := Formulas.enemy_hp(90.0, level) * (100.0 if boss else 1.0)
	var foes: Array[Combatant] = []
	var spots := [Vector3(0, 0, -2)] if boss else [Vector3(0, 0, -2), Vector3(1.8, 0, -3), Vector3(-1.8, 0, -3.5), Vector3(0.5, 0, -5.5)]
	var total := 0.0
	var fighting := 0.0
	var rest := 0.0
	var t := 0.0
	var next_swing := 0.0
	var next_spell := 0.4
	var next_hurt := 1.0
	var turn := 0
	var fx := _fxs(me)
	var next_dodge := 1.5
	var next_block := 2.2
	var next_shield := 0.5
	var swings := 0
	var hurts := 0
	while t < SIM:
		t += DT
		GameSession._tick_buffs(DT)
		var st := GameSession.stats
		me.stats = st
		CombatResolver.tick(me, DT)
		fx.step(DT)
		for a: SummonAlly in SummonAlly.of(me):
			a.step(DT)
		if fmod(t, 5.0) < 3.0: # camina tres segundos y planta los pies dos
			me.body().position.x = sin(t * 2.0) * 2.0
		var alive := foes.filter(func(f: Combatant) -> bool: return not f.dead)
		if alive.is_empty():
			rest -= DT
			if rest <= 0.0:
				rest = 2.0
				foes.clear()
				for s: Vector3 in spots:
					foes.append(actor(E, hp, s, level))
			continue
		fighting += DT
		var target: Combatant = alive[0]
		if t >= next_swing:
			var rhythm := (c.equipment[&"arma_principal"] as ItemInstance).definition()
			var caster_pace := 1.0 # la varita tira más seguido que la espada: la misma proporción que en el juego
			if rhythm.category in [&"baston", &"varita"]:
				caster_pace = DamageSheet.pace(st, Database.get_def(&"item", &"espada_acero")).x / DamageSheet.pace(st, rhythm).x
			next_swing = t + 0.8 * caster_pace * 100.0 / st.get_stat(&"vel_ataque")
			swings += 1
			var weapon := (c.equipment[&"arma_principal"] as ItemInstance).definition()
			var tags: Array[StringName] = [&"arma", &"melee"]
			if swings % 4 == 0:
				tags.append(&"pesado")
			var amount := st.get_stat(&"dano_arma")
			var element: StringName = &"fisico"
			if weapon.category in [&"baston", &"varita"]: # tiran su hechizo básico, no un tajo
				tags = [&"hechizo", &"proyectil"]
				element = weapon.element if weapon.element != &"" else &"arcano"
				amount = DamageSheet.basic_spell(st, Formulas.BASE_POWER * (1.0 + st.get_stat(&"poder_magico") / 100.0) * (1.0 + st.get_stat(&"dano_hechizo_pct") / 100.0), weapon.category) * (1.0 + st.get_stat(StringName("dano_%s_pct" % element)) / 100.0)
			var shot: SpellSpec = null
			if tags.has(&"hechizo"): # el básico también cuenta como hechizo lanzado
				shot = SpellSpec.new()
				shot.element = element
				shot.form = &"proyectil"
				shot.key = &"basico"
				shot.basic = true
				shot.damage = amount
				if me.gear:
					me.gear.prepare(shot)
				amount = shot.damage
			target.receive(HitInfo.make(me, amount, element, tags))
			if shot:
				EventBus.spell_cast.emit(shot, me)
		if t >= next_spell:
			next_spell = t + 1.6 * 100.0 / st.get_stat(&"vel_lanzamiento")
			var el: StringName = elements[turn % elements.size()]
			turn += 1
			var spec := SpellSpec.new()
			spec.element = el
			spec.form = &"proyectil"
			spec.key = &"sim"
			spec.spent = 10.0
			spec.damage = Formulas.BASE_POWER * (1.0 + st.get_stat(&"poder_magico") / 100.0) * (1.0 + st.get_stat(&"dano_hechizo_pct") / 100.0) * (1.0 + st.get_stat(StringName("dano_%s_pct" % el)) / 100.0)
			if me.gear:
				me.gear.prepare(spec)
			if turn % 2 == 0 and me.gear and me.gear.can_pay_blood(): # sin maná: paga con vida
				spec = me.gear.pay_blood(spec, 10.0)
			var s := HitInfo.make(me, spec.damage, el, [&"hechizo"] as Array[StringName])
			s.statuses.assign(spec.statuses)
			if el == &"hielo":
				s.statuses.append({"id": &"helado", "seconds": 4.0, "potency": 40.0})
			fx.caster.cooldowns[spec.key] = 1.6
			target.receive(s) # primero sale y pega, después se avisa: como en SpellCaster.cast
			EventBus.spell_cast.emit(spec, me)
			if not fx.caster.cooldowns.has(spec.key): # recargado al instante
				next_spell = t + 0.3
		if t >= next_shield:
			next_shield = t + 6.0
			me.add_shield(me.max_health() * 0.25 - me.shield)
		if t >= next_dodge:
			next_dodge = t + 3.0
			fx.on_dodge()
			me.dodge_time = 0.4
		if t >= next_block:
			next_block = t + 4.0
			me.blocking = true
			me.block_started = me.clock - 1.0
			me.stamina = me.max_stamina()
			me.receive(HitInfo.make(target, Formulas.enemy_damage(9.0, level), &"fisico", [&"melee"] as Array[StringName]))
			me.blocking = false
		if t >= next_hurt:
			next_hurt = t + 2.0
			hurts += 1
			me.health = me.max_health() * [1.0, 0.7, 0.45, 0.25][hurts % 4]
			me.receive(HitInfo.make(target, Formulas.enemy_damage(9.0, level), &"fisico", [&"melee"] as Array[StringName]))
		for f: Combatant in alive:
			CombatResolver.tick(f, DT)
			total += _was.get(f, hp) - maxf(0.0, f.health)
			_was[f] = maxf(0.0, f.health)
	_was.clear()
	return total / fighting

func test_set_balance() -> void:
	var table := ""
	var els := [&"fuego", &"hielo", &"electricidad", &"oscuridad"]
	for level: int in [8, 20, 32, 48, 64]:
		var group := _brawl(level, &"", 0, els)
		var single := _brawl(level, &"", 0, els, true)
		table += "nv%d sin conjunto: tanda %.0f/s, jefe %.0f/s\n" % [level, group, single]
		for col: CollectionDefinition in _sets():
			if col.min_level > level:
				continue
			table += "  %-16s" % col.id
			for n: int in [2, 4, 6]:
				var g := _brawl(level, col.id, n, els) / group
				var s := _brawl(level, col.id, n, els, true) / single
				table += "  %d: %.2f / %.2f" % [n, g, s]
				if n == 6:
					var top := 4.3 * (1.0 + CollectionDefinition.POWER[LootService.band_of(col.min_level)] / 100.0) # los que se abren más tarde pueden más
					ok(maxf(g, s) >= 1.35 and maxf(g, s) <= top, "%s completo nv%d: tanda %.2f, jefe %.2f veces lo normal" % [col.id, level, g, s])
			table += "\n"
	if OS.get_cmdline_user_args().has("tabla"):
		print(table)
