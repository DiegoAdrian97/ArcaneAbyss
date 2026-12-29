extends "res://tests/test_case.gd"
## Jefes: fases sin saltos, coberturas, rituales, puntos débiles, botín propio y bandas de simulación.

const BOSSES: Array[StringName] = [&"capitan_ferro", &"custodio", &"coloso_prismatico", &"coloso_lunar", &"gran_inquisidor",
	&"archimaga_selene", &"madre_ecos", &"primer_arcanista", &"devorador_estrellas"]

func _spawn(id: StringName) -> Array:
	var room := Node3D.new()
	tree.root.add_child(room)
	_nodes.append(room)
	var boss := EnemyFactory.spawn(id, 10, Vector3.ZERO, {"parent": room}) as Boss
	var hero := actor(Combatant.Faction.PLAYER, 100000.0, Vector3(0, 0, 6))
	hero.get_parent().add_to_group(&"player")
	hero.name = "Combatant"
	boss.start_fight(hero)
	return [boss, hero]

func _hit(c: Combatant, from: Combatant, amount: float) -> void:
	var h := HitInfo.make(from, amount, &"fisico", [&"melee"])
	h.can_crit = false
	c.receive(h)

func test_cuatro_fases_sin_saltos() -> void:
	for id in BOSSES:
		var pair := _spawn(id)
		var boss: Boss = pair[0]
		boss.tick_extra(3.0) # termina la entrada
		var seen: Array[int] = [boss.phase]
		for i in 300:
			if boss.is_dead():
				break
			_hit(boss.combatant, pair[1], 1.0e7)
			boss.tick_extra(2.0)
			if boss.phase != seen[-1]:
				seen.append(boss.phase)
		eq(seen, [1, 2, 3, 4] as Array[int], "%s: fases en orden" % id)
		cleanup()

## Ni pariente ni maniquí. Quedan dos préstamos de siempre: el Capitán usa la armadura de la guardia y el Devorador
## se arma por código sobre el esqueleto del Custodio.
const PRESTADOS: Array[StringName] = [&"capitan_ferro", &"devorador_estrellas"]
const CUERPOS_NUEVOS: Array[StringName] = [&"coloso_prismatico", &"coloso_lunar", &"gran_inquisidor", &"archimaga_selene",
	&"primer_arcanista"]

func test_cada_jefe_con_su_cuerpo() -> void:
	var clips := "idle walk run attack_a attack_b attack_c cast cast_big summon hit stagger block death spawn taunt dodge".split(" ")
	for id in BOSSES:
		var def := Database.get_def(&"enemy", id) as EnemyDefinition
		var path := EnemyFactory._model_path(def)
		ok(path != "", "%s: sin maniquí" % id)
		if id not in PRESTADOS:
			eq(path, EnemyFactory.MODEL % id, "%s: modelo propio" % id)
	for id in CUERPOS_NUEVOS:
		var model := EnemyFactory._model(Database.get_def(&"enemy", id) as EnemyDefinition, 2.0)
		var player := model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		for clip: String in clips:
			ok(player.has_animation(clip), "%s anima %s" % [id, clip])
		var sk := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for bone in ["head", "chest", "upperarm.l", "upperarm.r"]: # donde se enganchan las piezas de fase
			ok(sk.find_bone(bone) >= 0 or sk.find_bone(bone.replace(".", "_")) >= 0, "%s: hueso %s" % [id, bone])
		for marker in ["centro", "boca_conjuro", "mano_der", "mano_izq"]:
			ok(model.find_child(marker, true, false) != null, "%s: %s" % [id, marker])
		var tris := 0
		for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			for s in mi.mesh.get_surface_count():
				tris += (mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		ok(tris >= 25000 and tris <= 46000, "%s: %d triángulos" % [id, tris])
		model.free()

func test_escenario_puntos_debiles_y_transformacion() -> void:
	for id in BOSSES:
		var pair := _spawn(id)
		var boss: Boss = pair[0]
		eq(boss.covers.size(), 3, "%s: coberturas" % id)
		eq(boss.parts.size(), 2, "%s: puntos débiles" % id)
		ok(boss.covers.all(func(c: Destructible) -> bool: return c.collision_layer == 0), "%s: las coberturas no frenan" % id)
		boss.tick_extra(3.0)
		var lost := String(BossKit.of(id).parts[0][2])
		ok(boss.def.attacks.any(func(a: Dictionary) -> bool: return a.id == lost), "%s: el ataque %s existe" % [id, lost])
		var before := boss.combatant.health
		var part := boss.parts[0]
		_hit(part.combatant, pair[1], 10.0)
		ok(boss.combatant.health < before, "%s: el punto débil pasa daño" % id)
		_hit(part.combatant, pair[1], 1.0e7)
		ok(boss.broken.has(lost), "%s: pierde un ataque" % id)
		if boss.body:
			ok(not boss.body.armor.is_empty(), "%s: armadura puesta" % id)
			boss.body.set_phase(3)
			ok(boss.body.armor.is_empty() and not boss.body.growths.is_empty(), "%s: cambia de forma" % id)
			boss.body.reset()
			ok(boss.body.growths.is_empty() and not boss.body.armor.is_empty(), "%s: vuelve a su forma" % id)
		cleanup()

func test_cobertura_y_ritual() -> void:
	var pair := _spawn(&"gran_inquisidor")
	var boss: Boss = pair[0]
	var hero: Combatant = pair[1]
	boss.tick_extra(3.0)
	ok(BossKit.shadowed(Vector3.ZERO, Vector3(0, 0, 6), [Vector3(0, 0, 3)]), "detrás del pilar")
	ok(not BossKit.shadowed(Vector3.ZERO, Vector3(0, 0, 6), [Vector3(3, 0, 3)]), "al descubierto")
	ok(BossKit.COVER_WARN >= 2.0 and BossKit.RITUAL_TIME >= 2.0 and BossKit.STRIKE_WARN >= 2.0, "avisos de 2 s o más")
	boss.start_cover()
	var cover := boss.covers[0]
	(hero.get_parent() as Node3D).global_position = boss.global_position + (cover.global_position - boss.global_position) * 1.3
	var full := hero.health
	boss.tick_extra(BossKit.COVER_WARN + 0.1)
	eq(hero.health, full, "a cubierto no hay daño")
	boss.start_cover()
	(hero.get_parent() as Node3D).global_position = boss.global_position
	boss.tick_extra(BossKit.COVER_WARN + 0.1)
	ok(hero.health < full, "al descubierto sí")
	boss.start_ritual()
	ok(boss.devices.size() > 0, "aparatos del ritual")
	for d: Destructible in boss.devices.duplicate():
		_hit(d.combatant, hero, 1.0e7)
	boss.tick_extra(0.1)
	ok(boss.cast.is_empty() and boss.state == &"aturdido", "ritual cortado: expuesto")
	boss.reset_fight()
	ok(boss.covers.is_empty() and boss.strikes.is_empty() and boss.broken.is_empty(), "reinicio limpio")
	eq(BossKit.moves(4).size(), 3, "cada fase suma una mecánica")
	for kind: StringName in [&"wall", &"cross", &"meteor", &"closing", &"rings"]:
		var list := BossKit.pattern(kind, Vector3(2, 0, 2), 11.0)
		ok(list.size() > 3 and list.size() <= 30 and list.all(func(s: Dictionary) -> bool: return s.delay >= 2.0), "patrón %s" % kind)

func test_guardian_con_nucleo() -> void:
	var g := EnemyFactory.spawn(&"guardian", 5, Vector3.ZERO) as Guardian
	_nodes.append(g)
	ok(g.core != null and not g.core.is_in_group(&"enemies"), "núcleo marcado")
	var hero := actor(Combatant.Faction.PLAYER, 100.0, Vector3(0, 0, 4))
	_hit(g.core.combatant, hero, g.core.combatant.health + 1.0)
	ok(g.core_broken and g.state == &"aturdido", "romperlo lo desarma")
	ok(not g.can_use({"id": "pisoton"}), "sin pisotón")
	# Con las insignias (material propio) también se disuelve al morir.
	g.combatant.receive(HitInfo.make(hero, 1.0e9, &"fisico", [&"dot"]))
	for i in 20:
		g._tick_death(0.1)
	ok(EnemyFx.meshes(g.model).all(func(m: MeshInstance3D) -> bool: return m.has_meta(&"dissolve")), "se disuelve entero")

func test_objeto_propio_de_jefe() -> void:
	var rng := LootService.seeded(11)
	for boss: StringName in LootService.UNIQUES:
		var leg := Database.get_def(&"legendary", LootService.UNIQUES[boss]) as LegendaryDefinition
		ok(leg != null and leg.sources == ([boss] as Array[StringName]) and Database.get_def(&"item", leg.item_base) != null, "%s: definido" % boss)
		var dry := 0
		var worst := 0
		var got := 0
		for i in 60:
			var it := LootService.boss_unique(boss, 10, rng)
			if it:
				eq(it.legendary_id, leg.id, "%s: es el suyo" % boss)
				got += 1
				dry = 0
			else:
				dry += 1
				worst = maxi(worst, dry)
		ok(got > 0 and worst < LootService.UNIQUE_PITY, "%s: sin mala racha (%d)" % [boss, worst])
		for i in 40:
			var random := LootService._pick_legendary(false, 100, boss, leg.item_base, rng)
			ok(random == null or random.id != leg.id, "%s: no sale al azar" % boss)
	eq(LootService.boss_unique(&"acechador", 10, rng), null, "los comunes no")

func test_cofre_secreto_regional() -> void:
	var rng := LootService.seeded(3)
	for level: int in [1, 3, 8, 30]:
		var it := LootService.regional_piece(level, rng)
		ok(it != null and it.definition().slot != &"", "nivel %d: pieza de la región" % level)
	var chest := Chest.new()
	chest.tier = "oculto"
	chest.level = 3
	chest.uid = &"prueba/secreto"
	eq((chest.contents().items as Array).size() >= 3, true, "secreto con premio regional")
	chest.free()

func test_ancestral() -> void:
	var it := LootService.make_item(&"anillo_plata", 40, &"legendario", LootService.seeded(1), &"estrella_masticada")
	var plain: Array = it.legendary().flags.duplicate()
	it.ancestral = true
	var copy := ItemInstance.from_dict(it.to_dict())
	eq(copy.legendary().flags.size(), plain.size() + 1, "un poder más, también al cargar")
	ok("Ancestral" in copy.legendary().description, "lo dice en el inventario")
	eq((Database.get_def(&"legendary", &"estrella_masticada") as LegendaryDefinition).flags.size(), plain.size(), "no toca el original")
	ok(CharacterStats.build(GameSession.character) != null, "arma estadísticas")

func test_bandas() -> void:
	eq([Enemy.band_for(5.0), Enemy.band_for(30.0), Enemy.band_for(60.0), Enemy.band_for(120.0), Enemy.band_for(400.0)], [0, 1, 2, 3, 4], "bandas")
	eq(Enemy.band_for(19.0, 1), 1, "no salta en el borde")
	eq(Enemy.band_for(16.0, 1), 0, "vuelve adentro")
