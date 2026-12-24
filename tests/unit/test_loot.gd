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
