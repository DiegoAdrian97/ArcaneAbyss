class_name LootService
extends RefCounted
## Generación de botín, reproducible: el que llama pone la semilla/RNG.

## Probabilidad (%) por objeto elegible.
const ODDS := {&"comun": 50.0, &"magico": 29.0, &"raro": 13.0, &"conjunto": 6.0, &"legendario": 1.9, &"mitico": 0.1}
## Puntos porcentuales de legendario por expedición sin destacado.
const PITY_STEP := 0.5
const ELITE_SET := 0.34
const SET_FOCUS := 0.6
const SET_NEAR := 4.0 ## niveles por debajo que bajan a la mitad el peso de un conjunto
const AFFIX_COUNT := {&"comun": Vector2i(0, 0), &"magico": Vector2i(1, 2), &"raro": Vector2i(3, 4),
	&"conjunto": Vector2i(2, 3), &"legendario": Vector2i(2, 3), &"mitico": Vector2i(3, 4)}

static func seeded(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

## Probabilidades finales en %; suman 100. La piedad sale de "común".
static func odds(pity: int = 0, magic_find: float = 0.0) -> Dictionary:
	var o := ODDS.duplicate()
	var bonus := minf(pity * PITY_STEP, o[&"comun"])
	o[&"legendario"] += bonus
	o[&"comun"] -= bonus
	if magic_find > 0.0:
		var total := 0.0
		for r: StringName in o:
			if r == &"raro" or r == &"conjunto" or r == &"legendario" or r == &"mitico":
				o[r] *= 1.0 + magic_find / 100.0
			total += o[r]
		for r: StringName in o:
			o[r] *= 100.0 / total
	return o

static func roll_rarity(rng: RandomNumberGenerator, pity: int = 0, magic_find: float = 0.0) -> StringName:
	var o := odds(pity, magic_find)
	var x := rng.randf() * 100.0
	for r: StringName in o:
		x -= o[r]
		if x < 0.0:
			return r
	return &"comun"

static func new_uid(rng: RandomNumberGenerator = null) -> String:
	if rng == null:
		return "%08x%08x" % [randi(), randi()]
	return "%08x%08x" % [rng.randi(), rng.randi()]

## Instancia un objeto. Legendario/mítico elige una definición elegible; si no hay, baja a raro.
static func make_item(base_id: StringName, level: int = 1, rarity: StringName = &"comun",
		rng: RandomNumberGenerator = null, legendary_id: StringName = &"") -> ItemInstance:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	if rarity == &"legendario" or rarity == &"mitico":
		var leg: LegendaryDefinition = Database.get_def(&"legendary", legendary_id) as LegendaryDefinition if legendary_id else null
		if leg == null:
			leg = _pick_legendary(rarity == &"mitico", level, &"", base_id, rng)
		if leg:
			legendary_id = leg.id
			base_id = leg.item_base
		else:
			rarity = &"raro"
			legendary_id = &""
	var d := Database.get_def(&"item", base_id) as ItemDefinition
	if d == null:
		push_error("Objeto inexistente: " + base_id)
		return null
	if set_of(d): # una pieza de conjunto lo es siempre
		rarity = &"conjunto"
	elif rarity == &"conjunto":
		rarity = &"raro"
	# Consumibles y materiales: siempre comunes de nivel 1 (apilan y su precio no escala).
	if d.slot == &"":
		rarity = &"comun"
		legendary_id = &""
		level = 1
	var it := ItemInstance.new()
	it.uid = new_uid(rng)
	it.base_id = base_id
	it.level = clampi(level, 1, Formulas.MAX_LEVEL)
	it.rarity = rarity
	it.legendary_id = legendary_id
	it.durability = d.max_durability
	if d.slot != &"":
		var range_v: Vector2i = AFFIX_COUNT[rarity]
		it.affixes = roll_affixes(d, it.level, rng.randi_range(range_v.x, range_v.y), rng)
	return it

static func roll_affixes(d: ItemDefinition, level: int, n: int, rng: RandomNumberGenerator, exclude: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pool: Array = Database.all(&"affix").filter(func(a: AffixDefinition) -> bool:
		return a.min_level <= level and (a.slots.is_empty() or a.slots.has(d.slot)) and not exclude.has(a.stat))
	while out.size() < n and not pool.is_empty():
		var a: AffixDefinition = _weighted(pool, pool.map(func(x: AffixDefinition) -> float: return x.weight), rng)
		var value := rng.randf_range(a.min_value, a.max_value) * (1.0 + a.per_level * (level - 1))
		out.append({"id": a.id, "value": roundf(value * 10.0) / 10.0})
		pool = pool.filter(func(x: AffixDefinition) -> bool: return x.stat != a.stat)
	return out

static func _weighted(pool: Array, weights: Array, rng: RandomNumberGenerator) -> Variant:
	var total := 0.0
	for w: float in weights:
		total += w
	var x := rng.randf() * total
	for i in pool.size():
		x -= weights[i]
		if x < 0.0:
			return pool[i]
	return pool.back()

## base_id != "" limita a legendarios de ese objeto.
static func _pick_legendary(mythic: bool, level: int, source: StringName, base_id: StringName,
		rng: RandomNumberGenerator) -> LegendaryDefinition:
	var pool: Array = Database.all(&"legendary").filter(func(l: LegendaryDefinition) -> bool:
		return l.mythic == mythic and l.min_level <= level and (base_id == &"" or l.item_base == base_id) \
			and (source == &"" or l.sources.is_empty() or l.sources.has(source)))
	if pool.is_empty():
		return null
	return _weighted(pool, pool.map(func(l: LegendaryDefinition) -> float: return l.weight), rng)

static func set_of(d: ItemDefinition) -> CollectionDefinition:
	var c := Database.get_def(&"collection", d.collection) as CollectionDefinition if d and d.collection != &"" else null
	return c if c and c.gear else null

## En la mercadería de un vecino: trae enteros los conjuntos del día.
const SETS_OF_DAY := &"conjuntos_del_dia"

## Las piezas de los `n` conjuntos que tocan ese día, entre los que ya podés usar.
static func sets_of_day(day: int, level: int, n: int = 2) -> Array[StringName]:
	var rng := seeded(hash("conjuntos:%d" % day))
	var pool := Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return c.gear and c.min_level <= level)
	pool.sort_custom(func(a: CollectionDefinition, b: CollectionDefinition) -> bool: return String(a.id) < String(b.id))
	var out: Array[StringName] = []
	while n > 0 and not pool.is_empty():
		out.append_array((pool.pop_at(rng.randi() % pool.size()) as CollectionDefinition).pieces)
		n -= 1
	return out

## Una pieza de conjunto para ese nivel, o null. SET_FOCUS de las veces sale de un conjunto ya empezado; si no, de
## cualquiera que le toque, pesando más los de nivel cercano. Repetida solo si no queda ninguna que le falte.
static func make_set_piece(level: int, rng: RandomNumberGenerator, which: StringName = &"", dropped: Array[ItemInstance] = []) -> ItemInstance:
	var own := {}
	var mine := {}
	var c := GameSession.character
	if c:
		for it: ItemInstance in c.equipment.values() + c.inventory + c.stash + dropped:
			var d := it.definition()
			if d and d.collection != &"":
				own[it.base_id] = true
				mine[d.collection] = true
	var ids: Array = []
	var weights: Array = []
	var started: Array = [] ## lo que falta de los conjuntos empezados
	for col: CollectionDefinition in Database.all(&"collection"):
		if not col.gear or col.min_level > level or (which != &"" and col.id != which):
			continue
		for p: StringName in col.pieces:
			ids.append(p)
			weights.append(1.0 / (1.0 + (level - col.min_level) / SET_NEAR))
			if mine.has(col.id) and not own.has(p):
				started.append(p)
	if not started.is_empty() and rng.randf() < SET_FOCUS:
		return make_item(started[rng.randi() % started.size()], level, &"conjunto", rng)
	if ids.any(func(p: StringName) -> bool: return not own.has(p)):
		for i in range(ids.size() - 1, -1, -1):
			if own.has(ids[i]):
				ids.remove_at(i)
				weights.remove_at(i)
	return make_item(_weighted(ids, weights, rng), level, &"conjunto", rng) if not ids.is_empty() else null

static func table_for(enemy_id: StringName, region: StringName, level: int) -> LootTable:
	var e := Database.get_def(&"enemy", enemy_id) as EnemyDefinition
	if e and e.loot_table != &"":
		return Database.get_def(&"loot", e.loot_table) as LootTable
	for t: LootTable in Database.all(&"loot"):
		if t.region == region and level >= t.min_level and level <= t.max_level:
			return t
	return LootTable.new()

## Un objeto elegible según tabla, nivel y rareza.
static func roll_item(table: LootTable, level: int, rng: RandomNumberGenerator, pity: int = 0,
		magic_find: float = 0.0, source: StringName = &"", dropped: Array[ItemInstance] = []) -> ItemInstance:
	var rarity := roll_rarity(rng, pity, magic_find)
	if rarity == &"legendario" or rarity == &"mitico":
		var leg := _pick_legendary(rarity == &"mitico", level, source, &"", rng)
		if leg:
			return make_item(leg.item_base, level, rarity, rng, leg.id)
		rarity = &"raro"
	if rarity == &"conjunto":
		var piece := make_set_piece(level, rng, &"", dropped)
		if piece:
			return piece
		rarity = &"raro"
	var ids: Array = []
	var weights: Array = []
	if table.entries.is_empty():
		for d: ItemDefinition in Database.all(&"item"):
			if d.droppable and d.level_req <= level + 2:
				ids.append(d.id)
				weights.append(1.0)
	else:
		for entry: Dictionary in table.entries:
			var d := Database.get_def(&"item", StringName(entry.item)) as ItemDefinition
			if d and d.level_req <= level + 2:
				ids.append(d.id)
				weights.append(float(entry.get("weight", 1.0)))
	if ids.is_empty():
		return null
	return make_item(_weighted(ids, weights, rng), level, rarity, rng)

## info = datos de EventBus.enemy_killed. Devuelve {items: Array[ItemInstance], resources: {id: n}}.
## Común 12 % suelta objeto, élite 1 seguro, jefe 3.
static func drop(info: Dictionary, rng: RandomNumberGenerator, region: StringName = &"", pity: int = 0,
		magic_find: float = 0.0, gold_pct: float = 0.0) -> Dictionary:
	var level := int(info.get("level", 1))
	var id := StringName(info.get("id", ""))
	var boss: bool = info.get("boss", false)
	var elite: bool = info.get("elite", false)
	var table := table_for(id, region, level)
	var n := 3 if boss else (1 if elite or rng.randf() < table.drop_chance else 0)
	var items: Array[ItemInstance] = []
	for i in n:
		var it := roll_item(table, level, rng, pity, magic_find, id, items)
		if it:
			items.append(it)
	# Los que tienen nombre siempre dejan una pieza de conjunto; los de élite, una de cada tres.
	if boss or info.get("named", false) or (elite and rng.randf() < ELITE_SET):
		var piece := make_set_piece(level, rng, &"", items)
		if piece:
			items.append(piece)
	var res := {}
	var gold := rng.randi_range(table.gold_min, table.gold_max) * Formulas.price_level_mult(level)
	res[&"oro"] = roundi(gold * (10.0 if boss else (3.0 if elite else 1.0)) * (1.0 + gold_pct / 100.0))
	if elite:
		res[&"esencia"] = rng.randi_range(1, 2)
	if boss:
		res[&"esencia"] = rng.randi_range(3, 5)
		res[&"fragmento_runa"] = rng.randi_range(1, 2)
	for m: Dictionary in table.materials:
		if rng.randf() < float(m.get("chance", 1.0)):
			var mid := StringName(m.id)
			res[mid] = int(res.get(mid, 0)) + rng.randi_range(int(m.get("min", 1)), int(m.get("max", 1)))
	return {"items": items, "resources": res}
