extends "res://tests/test_case.gd"

func test_boss_seals() -> void:
	var dice := LootService.seeded(902)
	for id: StringName in [&"custodio", &"madre_ecos", &"coloso_prismatico", &"gran_inquisidor", &"primer_arcanista"]:
		var seals := 0
		for i in 80:
			var drop := LootService.drop({"id": id, "level": 40, "boss": true}, dice, &"valle")
			for it: ItemInstance in drop.items:
				if it.base_id.begins_with("sello_") and it.base_id in [&"sello_custodio", &"sello_madre_ecos", &"sello_coloso_prismatico", &"sello_gran_inquisidor", &"sello_primer_arcanista"]:
					eq(it.base_id, StringName("sello_" + id), "procedencia")
					seals += 1
		ok(seals > 0 and seals < 80, "probabilidad " + id)

func test_class_loot() -> void:
	var table := LootTable.new()
	table.entries = [{"item":"espada_hierro"}, {"item":"escudo_madera"}]
	for role: String in ["Asesino", "Mentalista", ""]:
		var rng := LootService.seeded(553)
		var counts := {}
		for i in 1200:
			var it := LootService.roll_item(table, 1, rng, 0, 0.0, &"bandolero", [], null, role)
			if it:
				var cat := it.definition().category
				counts[cat] = counts.get(cat, 0) + 1
		ok(counts.get(&"escudo", 0) > 0 and counts.get(&"espada", 0) > 0, "otras clases conservan chances")
		if role == "":
			ok(not counts.has(&"daga") and not counts.has(&"varita"), "sin autor no hay preferencia")
		else:
			var best := &"daga" if role == "Asesino" else &"varita"
			ok(counts.get(best, 0) > counts[&"espada"] and counts.get(best, 0) > counts[&"escudo"], str(counts))

func test_distribution_200k() -> void:
	var rng := LootService.seeded(12345)
	var n := 200000
	var count := {}
	for i in n:
		var r := LootService.roll_rarity(rng)
		count[r] = count.get(r, 0) + 1
	for r: StringName in LootService.ODDS:
		var expected: float = LootService.ODDS[r]
		var got: float = count.get(r, 0) * 100.0 / n
		var tol := 4.0 * sqrt(expected * (100.0 - expected) / n)
		ok(absf(got - expected) <= tol, "%s: %.3f vs %.3f" % [r, got, expected])

func test_pity_and_magic_find() -> void:
	eq(LootService.odds(0)[&"legendario"], 1.9, "base")
	eq(LootService.odds(4)[&"legendario"], 3.9, "+0.5 por expedición")
	for o: Dictionary in [LootService.odds(4), LootService.odds(3, 80.0), LootService.odds(500)]:
		var total := 0.0
		for r: StringName in o:
			total += o[r]
			ok(o[r] >= 0.0, "no negativa")
		eq(total, 100.0, "suman 100")
	ok(LootService.odds(0, 100.0)[&"raro"] > 13.0, "hallazgo")
	EventBus.expedition_ended.emit({}, true)
	eq(GameSession.character.pity, 1, "sube")
	InventoryService.loot(LootService.make_item(&"anillo_cobre", 1, &"legendario", LootService.seeded(1)))
	eq(GameSession.character.pity, 0, "legendario la reinicia")

func _drops(seed_value: int) -> Array:
	var rng := LootService.seeded(seed_value)
	var out: Array = []
	for i in 200:
		var d := LootService.drop({"id": "acechador", "level": 5, "elite": i % 10 == 0, "boss": i % 50 == 0}, rng, &"valle")
		out.append([d["items"].map(func(it: ItemInstance) -> Dictionary: return it.to_dict()), d["resources"]])
	return out

func test_reproducible_and_frequency() -> void:
	eq(str(_drops(7)), str(_drops(7)), "misma semilla")
	ok(str(_drops(7)) != str(_drops(8)), "otra semilla")
	var rng := LootService.seeded(99)
	var items := 0
	for i in 20000:
		items += LootService.drop({"id": "acechador", "level": 1}, rng)["items"].size()
	ok(absf(items / 20000.0 - 0.12) < 0.01, "común 12 %%: %d" % items)
	eq(LootService.drop({"id": "acechador", "level": 1, "elite": true}, rng)["items"].size(), 1, "élite 1")
	eq(LootService.drop({"id": "acechador", "level": 1, "boss": true}, rng)["items"].size(), 3, "jefe 3")

func test_affix_counts_and_legendary() -> void:
	var rng := LootService.seeded(3)
	for i in 200:
		var m := LootService.make_item(&"espada_hierro", 10, &"magico", rng)
		var r := LootService.make_item(&"espada_hierro", 10, &"raro", rng)
		ok(m.affixes.size() >= 1 and m.affixes.size() <= 2, "mágico 1–2")
		ok(r.affixes.size() >= 3 and r.affixes.size() <= 4, "raro 3–4")
		var stats := {}
		for a: Dictionary in r.affixes:
			stats[a.id] = true
		eq(stats.size(), r.affixes.size(), "sin repetidos")
	var leg := LootService.make_item(&"anillo_cobre", 1, &"legendario", rng)
	eq(leg.legendary_id, &"anillo_invierno", "legendario")
	eq(LootService.make_item(&"espada_hierro", 1, &"legendario", rng).rarity, &"raro", "sin definición baja a raro")

func test_exclusive_drops() -> void:
	var rng := LootService.seeded(37)
	var valley := LootService.zone_table(&"valle")
	var other := LootService.zone_table(&"ciudad")
	for id: StringName in LootService.ORIGINS:
		var leg := Database.get_def(&"legendary", id) as LegendaryDefinition
		var home := Database.get_def(&"loot", LootService.ORIGINS[id]) as LootTable
		var outside := other if home == valley else valley
		var seen := false
		for i in 75:
			var local := LootService._pick_legendary(leg.mythic, 100, &"cofre", leg.item_base, rng, home)
			var remote := LootService._pick_legendary(leg.mythic, 100, &"cofre", leg.item_base, rng, outside)
			seen = seen or (local != null and local.id == id)
			ok(remote == null or remote.id != id, "exclusividad de " + id)
		ok(seen, "obtenible en " + home.id)
	eq(LootService._pick_legendary(false, 35, &"cofre", &"escudo_custodio", rng, valley), null, "sin premio de jefe en cofres")
	ok(LootService._pick_legendary(false, 35, &"custodio", &"escudo_custodio", rng, valley) != null, "premio del Custodio")

func test_levels_follow_encounter() -> void:
	var rng := LootService.seeded(5)
	var zone := LootService.zone_table(&"ciudad")
	var chest := Database.get_def(&"loot", &"cofre_jefe") as LootTable
	for pair: Array in [[1, 1], [10, 12], [10, 35], [35, 1], [35, 35], [60, 60], [1, 100]]:
		GameSession.character.level = pair[0]
		var enemy: int = pair[1]
		var bounds := Vector2i(maxi(1, enemy - 2), mini(Formulas.MAX_LEVEL, enemy + 2))
		eq(LootService.level_range(enemy, zone), bounds, "rango de %d" % enemy)
		var gear := 0
		for i in 50:
			var loot := LootService.drop({"id": "guardian", "level": enemy, "boss": true}, rng, &"ciudad")
			var extra := LootService.roll_item(chest, enemy, rng, 0, 0.0, &"", [], zone)
			ok(extra != null, "cofre con recompensa")
			if extra:
				loot.items.append(extra)
			for it: ItemInstance in loot.items:
				var d := it.definition()
				if d.slot == &"":
					continue
				gear += 1
				ok(it.level >= bounds.x and it.level <= bounds.y, "%s: nivel %d" % [it.base_id, it.level])
				eq(it.required_level(), it.level, "potencia y requisito")
				if it.level > GameSession.character.level:
					eq(InventoryService.can_equip(it, InventoryService.target_slot(it)), &"nivel", "espera en la bolsa")
				if it.rarity != &"conjunto" and it.legendary_id == &"":
					eq(LootService.tier_of(d.id, it.level), d.id, "versión de su nivel")
		ok(gear > 0, "equipo disponible")
	var seen := {}
	for i in 9000:
		var l := LootService.roll_level(35, rng)
		seen[l] = int(seen.get(l, 0)) + 1
	eq(seen.size(), 5, "cinco niveles posibles")
	ok(seen[35] > seen[34] and seen[34] > seen[33] and seen[35] > seen[36] and seen[36] > seen[37], "predomina el nivel del enemigo")

## Cada conjunto que se puede juntar tiene al menos un lugar donde buscarlo, y cada zona dice qué da.
func test_every_zone_has_its_loot() -> void:
	for id: StringName in [&"valle", &"ciudad", &"marjal", &"cordillera", &"abismo", &"estrato_1", &"estrato_2", &"estrato_3", &"estrato_4", &"estrato_5"]:
		var t := Database.get_def(&"loot", id) as LootTable
		ok(t.entries.size() > 15 and not t.sets.is_empty(), "%s tiene su botín" % id)
		for e: Dictionary in t.entries:
			ok(Database.get_def(&"item", StringName(e.item)) != null, "%s: %s existe" % [id, e.item])
		for s: StringName in t.sets:
			ok(Database.get_def(&"collection", s) != null, "%s: %s existe" % [id, s])
	for col: CollectionDefinition in Database.all(&"collection"):
		if col.gear and col.min_level >= 15:
			ok(not LootService.places_of(col.id).is_empty(), "%s: se sabe dónde buscarlo" % col.id)

func test_monsters_stop_growing_at_the_zone_ceiling() -> void:
	GameSession.character.level = 60
	GameSession.world.region = &"valle"
	eq(EnemyFactory.level_for(3), 25, "El Abismo llega hasta 25")
	GameSession.world.region = &"ciudad"
	eq(EnemyFactory.level_for(20), 50, "la ciudad, hasta 50")
	GameSession.character.level = 1
	GameSession.world.region = &"valle"
