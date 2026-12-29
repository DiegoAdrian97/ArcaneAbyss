extends "res://tests/test_case.gd"

func test_real_gear_bonuses() -> void:
	var c := GameSession.character
	c.level = 70
	var rng := LootService.seeded(571)
	for col: CollectionDefinition in Database.all(&"collection"):
		if not col.gear or String(col.id).begins_with("orden_"):
			continue
		c.equipment.clear()
		for id in col.pieces:
			var piece := LootService.make_item(id, 70, &"conjunto", rng)
			piece.affixes.clear()
			var slot := piece.definition().slot
			if slot == &"anillo":
				slot = &"anillo_2" if c.equipment.has(&"anillo_1") else &"anillo_1"
			c.equipment[slot] = piece
		var stats := CharacterStats.build(c)
		var extra: Array = CollectionDefinition.SPECIALTY[col.kind]
		var before := stats.get_stat(extra[0])
		var damage := stats.get_stat(&"dano_total_pct")
		stats.remove_source(StringName("tramo:" + col.id))
		eq(before - stats.get_stat(extra[0]), extra[1], "especialidad " + col.id)
		eq(damage - stats.get_stat(&"dano_total_pct"), col.power(6), "daño " + col.id)
		var find := stats.get_stat(&"hallazgo_magico")
		stats.remove_source(StringName("coleccion:" + col.id))
		ok(find - stats.get_stat(&"hallazgo_magico") >= 25.0, "séptima pieza " + col.id)

func test_progression() -> void:
	var c := GameSession.character
	var valley := Database.get_def(&"loot", &"valle") as LootTable
	var city := Database.get_def(&"loot", &"ciudad") as LootTable
	var counts := [0, 0, 0]
	var distinct := 0
	c.stash.clear()
	c.equipment.clear()
	for seed_id in 100:
		var rng := LootService.seeded(seed_id + 401)
		c.inventory.clear()
		for level: int in [6, 8, 11, 13, 15, 16, 17, 18, 19, 20]:
			c.level = level
			c.inventory.append(LootService.make_set_piece(level, rng, &"", [], valley if level < 18 else city))
		var owned := LootService.owned_pieces()
		distinct += owned.size()
		var largest := 0
		for pieces: Dictionary in owned.values():
			largest = maxi(largest, pieces.size())
		for i in 3:
			counts[i] += int(largest >= 5 + i)
	print("100 partidas, 10 piezas: 5/6/7 únicas o más ", counts, ", conjuntos distintos en total ", distinct)

	ok(counts[1] >= 75, "al menos seis piezas distintas del mismo conjunto en 75 de 100 partidas")

func test_hunts() -> void:
	var rng := LootService.seeded(936)
	var all_sets := {}
	for enemy: StringName in LootService.HUNTS:
		ok(Database.get_def(&"enemy", enemy) != null, "enemigo existente: " + enemy)
		for id: StringName in LootService.HUNTS[enemy]:
			var col := Database.get_def(&"collection", id) as CollectionDefinition
			ok(col != null and col.gear, "conjunto existente: " + id)
			all_sets[id] = true
	eq(all_sets.size(), 32, "todos tienen fuente preferente")
	for piece in LootService.sets_of_day(3, 65):
		ok(LootService._not_weapon(piece), "el mercader no vende armas de conjunto")
	var runs: Array[int] = []
	var empty := 0
	var attempts := 0
	var c := GameSession.character
	c.level = 26
	c.equipment.clear()
	c.stash.clear()
	for run in 40:
		c.inventory.clear()
		var seen := {}
		for kill in range(1, 301):
			var loot := LootService.drop({"id": "custodio", "level": 26, "boss": true}, rng, &"estrato_1")
			var got := false
			attempts += 1
			for it: ItemInstance in loot.items:
				if it.rarity != &"conjunto":
					continue
				got = true
				if not seen.has(it.base_id):
					seen[it.base_id] = true
					c.inventory.append(it)
			empty += int(not got)
			var pieces: Dictionary = LootService.owned_pieces().get(&"pararrayos", {})
			if pieces.size() == 7:
				runs.append(kill)
				break
	runs.sort()
	print("Custodio 26, Pararrayos: ", runs, " sin conjunto ", empty, "/", attempts)
	eq(runs.size(), 40, "las 40 semillas permiten completar Pararrayos")
	ok(empty > 0 and empty < attempts, "el jefe puede soltar piezas o ninguna")

func test_orders() -> void:
	var orders := Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return String(c.id).begins_with("orden_"))
	eq(orders.size(), 11, "órdenes")
	for col: CollectionDefinition in orders:
		eq(col.pieces.size(), 4, "piezas " + col.id)
		eq(col.steps(), [2, 4], "tramos " + col.id)
		for text: String in col.texts.values():
			ok(not "_" in text and not " pct" in text, "texto legible " + text)
