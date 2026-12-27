extends "res://tests/test_case.gd"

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

## Un enemigo suelta cosas de diez niveles para abajo a diez para arriba, lo más alto con menos frecuencia, nada que ya
## le haya quedado chico al personaje y siempre dentro de lo que da la zona.
func test_levels_follow_enemy_player_and_zone() -> void:
	var c := GameSession.character
	c.inventory.clear()
	c.equipment.clear()
	c.level = 1
	eq(LootService.level_range(25), Vector2i(15, 35), "enemigo de 25")
	eq(LootService.level_range(40), Vector2i(30, 50), "enemigo de 40")
	c.level = 25
	eq(LootService.level_range(25), Vector2i(20, 35), "a nivel 25, nada de menos de 20")
	var land := Database.get_def(&"loot", &"valle") as LootTable
	eq(LootService.level_range(25, land).y, 35, "techo de El Abismo")
	c.level = 60
	eq(LootService.level_range(25, land), Vector2i(35, 35), "con el personaje pasado, lo mejor de la zona")
	c.level = 30
	var rng := LootService.seeded(5)
	var seen := {}
	for i in 20000:
		var l := LootService.roll_level(30, rng)
		seen[l] = int(seen.get(l, 0)) + 1
	ok(seen.keys().min() == 25 and seen.keys().max() == 40, "de 25 a 40: %s" % [seen.keys()])
	ok(seen[25] > seen[30] and seen[30] > seen[35] and seen[35] > seen[40], "cuanto más alto, más raro")
	for e: String in ["acechador", "guardian", "bandolero", "hechicero", "espectro", "esbirro_oseo"]:
		for i in 60:
			for it: ItemInstance in LootService.drop({"id": e, "level": 30, "elite": true}, rng, &"ciudad")["items"]:
				var d := it.definition()
				if d.slot == &"":
					continue
				ok(it.level >= 25 and it.level <= 45, "%s: nivel %d" % [it.base_id, it.level])
				ok(it.required_level() >= 20 and it.required_level() <= 40, "%s pide %d" % [it.base_id, it.required_level()])
				if it.rarity != &"conjunto" and it.legendary_id == &"":
					eq(LootService.tier_of(d.id, it.level), d.id, "%s es la versión de su nivel" % d.id)
	c.level = 1
	eq(LootService.level_range(1), Vector2i(1, 3), "al empezar, sin saltos")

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
