class_name LootService
extends RefCounted
## Generación de botín, reproducible: el que llama pone la semilla/RNG.

## Probabilidad (%) por objeto elegible.
const ODDS := {&"comun": 50.0, &"magico": 29.0, &"raro": 13.0, &"conjunto": 6.0, &"legendario": 1.9, &"mitico": 0.1}
## Puntos porcentuales de legendario por expedición sin destacado.
const PITY_STEP := 0.5
const ELITE_SET := 0.34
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
	# Los de tu altura, antes que los que te quedaron chicos.
	return _weighted(pool, pool.map(func(l: LegendaryDefinition) -> float: return l.weight * pow(0.94, level - l.min_level)), rng)

static func set_of(d: ItemDefinition) -> CollectionDefinition:
	var c := Database.get_def(&"collection", d.collection) as CollectionDefinition if d and d.collection != &"" else null
	return c if c and c.gear else null

## En la mercadería de un vecino: trae piezas de los conjuntos del día.
const SETS_OF_DAY := &"conjuntos_del_dia"

## Tres piezas de cada uno de los `n` conjuntos que tocan ese día, entre los que ya podés usar: ayuda a terminar uno, no lo regala.
static func sets_of_day(day: int, level: int, n: int = 2) -> Array[StringName]:
	var rng := seeded(hash("conjuntos:%d" % day))
	var pool := Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return c.gear and c.min_level <= level)
	pool.sort_custom(func(a: CollectionDefinition, b: CollectionDefinition) -> bool: return String(a.id) < String(b.id))
	var out: Array[StringName] = []
	while n > 0 and not pool.is_empty():
		var pieces := (pool.pop_at(rng.randi() % pool.size()) as CollectionDefinition).pieces.duplicate()
		for i in 3:
			out.append(pieces.pop_at(rng.randi() % pieces.size()))
		n -= 1
	return out

## Los conjuntos se abren por tramos de nivel: tres para empezar, y cada tramo suma más y más fuertes que el anterior.
## Cuantos más hay dando vueltas, más cuesta juntar uno entero; por eso baja también la ayuda para completar lo empezado.
const BANDS: Array[int] = [1, 15, 30, 45, 60]
const FOCUS: Array[float] = [0.65, 0.5, 0.4, 0.32, 0.32]
const STRAY := 0.15 ## de otro tramo: la sorpresa

static func band_of(level: int) -> int:
	var b := 0
	for i in BANDS.size():
		if level >= BANDS[i]:
			b = i
	return b

## Los conjuntos de ropa y armas de ese tramo.
static func sets_in(band: int) -> Array:
	return Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return c.gear and band_of(c.min_level) == band)

## Qué piezas de cada conjunto tiene el personaje, puestas o guardadas: conjunto -> {pieza: true}.
static func owned_pieces(extra: Array[ItemInstance] = []) -> Dictionary:
	var out := {}
	var c := GameSession.character
	if c:
		for it: ItemInstance in c.equipment.values() + c.inventory + c.stash + extra:
			var col := set_of(it.definition())
			if col:
				if not out.has(col.id):
					out[col.id] = {}
				out[col.id][it.base_id] = true
	return out

## El conjunto sin terminar que está más cerca de completarse, o null.
static func closest_set(own: Dictionary, among: Array = Database.all(&"collection")) -> CollectionDefinition:
	var best: CollectionDefinition = null
	var most := 0
	for col: CollectionDefinition in among:
		var n: int = (own.get(col.id, {}) as Dictionary).size()
		if col.gear and n > most and n < col.pieces.size():
			best = col
			most = n
	return best

static func _missing(col: CollectionDefinition, own: Dictionary) -> Array:
	return col.pieces.filter(func(p: StringName) -> bool: return not (own.get(col.id, {}) as Dictionary).has(p))

## Una pieza de conjunto para ese nivel, o null. Parte de las veces (FOCUS) sigue el conjunto más avanzado; si no, sale uno del
## tramo de ese nivel (la mitad de las veces de los de `zone`), y cada tanto uno de otro. Repetida solo si no queda ninguna que le falte.
static func make_set_piece(level: int, rng: RandomNumberGenerator, which: StringName = &"", dropped: Array[ItemInstance] = [],
		zone: LootTable = null) -> ItemInstance:
	var own := owned_pieces(dropped)
	var band := band_of(level)
	var pool: Array = []
	if which != &"":
		pool = [Database.get_def(&"collection", which)]
	else:
		var near := closest_set(own)
		if near and rng.randf() < FOCUS[band]:
			pool = [near]
		else:
			pool = sets_in(band).filter(func(c: CollectionDefinition) -> bool: return c.min_level <= level)
			if rng.randf() < STRAY:
				var other: Array = sets_in(band - 1 if band > 0 and rng.randf() < 0.5 else mini(band + 1, BANDS.size() - 1)) \
					.filter(func(c: CollectionDefinition) -> bool: return c.min_level <= level + REACH)
				if not pool.is_empty() and not other.is_empty():
					pool = other
			var local: Array = pool.filter(func(c: CollectionDefinition) -> bool: return zone != null and zone.sets.has(c.id))
			if not local.is_empty() and rng.randf() < 0.5:
				pool = local
	if pool.is_empty():
		return null
	var ids: Array = []
	for col: CollectionDefinition in pool:
		ids.append_array(_missing(col, own))
	if ids.is_empty() and which == &"": # los del tramo ya están enteros: de los que se pueda
		for col: CollectionDefinition in Database.all(&"collection"):
			if col.gear and col.min_level <= level:
				ids.append_array(_missing(col, own))
	if ids.is_empty():
		for col: CollectionDefinition in pool:
			ids.append_array(col.pieces)
	var piece: StringName = ids[rng.randi() % ids.size()]
	return make_item(piece, maxi(level, set_of(Database.get_def(&"item", piece) as ItemDefinition).min_level), &"conjunto", rng)

# ---------------- El conjunto de El Abismo ----------------

## Premios de misión que no son un objeto fijo: "conjunto", una pieza que tire a completar; "abismo", la que sigue de tu conjunto
## de El Abismo; "abismo_entero", todo lo que le falte. Se sale del valle con uno completo, con sus armas.
const GIFTS: Array[StringName] = [&"conjunto", &"abismo", &"abismo_entero"]

## El que lleves más avanzado de los tres primeros; si no empezaste ninguno, el que va con el arma que usás.
static func abyss_set() -> CollectionDefinition:
	var first := sets_in(0)
	var own := owned_pieces()
	for col: CollectionDefinition in first:
		if _missing(col, own).is_empty():
			return col
	var near := closest_set(own, first)
	if near:
		return near
	var held: ItemInstance = GameSession.character.equipment.get(&"arma_principal")
	var kind: StringName = held.definition().category if held else &"espada"
	for col: CollectionDefinition in first:
		for p: StringName in col.pieces:
			var d := Database.get_def(&"item", p) as ItemDefinition
			if d.slot == &"arma_principal" and (d.category == kind or (kind == &"baston" and d.category == &"varita")):
				return col
	return Database.get_def(&"collection", &"yunque_martillo") as CollectionDefinition

## Las piezas que toca dar. Lo que ya tenías de ese conjunto sube a tu nivel: crece con vos hasta que te vas.
static func abyss_gift(level: int, whole: bool, rng: RandomNumberGenerator) -> Array[ItemInstance]:
	var col := abyss_set()
	var own := owned_pieces()
	var c := GameSession.character
	for it: ItemInstance in c.equipment.values() + c.inventory + c.stash:
		if it.definition() and it.definition().collection == col.id:
			it.level = maxi(it.level, level)
	var out: Array[ItemInstance] = []
	for p: StringName in _missing(col, own):
		out.append(make_item(p, level, &"conjunto", rng))
		if not whole:
			break
	if out.is_empty():
		out.append(make_set_piece(level, rng))
	return out

static func table_for(enemy_id: StringName, region: StringName, level: int) -> LootTable:
	var e := Database.get_def(&"enemy", enemy_id) as EnemyDefinition
	if e and e.loot_table != &"":
		return Database.get_def(&"loot", e.loot_table) as LootTable
	for t: LootTable in Database.all(&"loot"):
		if t.region == region and level >= t.min_level and level <= t.max_level:
			return t
	return LootTable.new()

# ---------------- Nivel de lo que cae ----------------

## Un enemigo suelta cosas de hasta REACH niveles por debajo y por encima del suyo; nada más de BEHIND niveles por detrás del
## personaje, y siempre dentro de lo que da la zona. Cada nivel de más es FADE veces menos probable que el anterior.
const REACH := 10
const BEHIND := 5
const FADE := 0.82

## La tabla de la zona donde está el personaje: el estrato si está de expedición, y si no la región.
static func zone_table(region: StringName = &"") -> LootTable:
	if Expedition.active():
		var s := Database.get_def(&"loot", StringName(GameSession.world.expedition.get(&"stratum_id", ""))) as LootTable
		if s:
			return s
	return Database.get_def(&"loot", region if region != &"" else GameSession.world.region) as LootTable

## Nombres de los lugares donde ese conjunto aparece más seguido.
static func places_of(set_id: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	for t: LootTable in Database.all(&"loot"):
		var where: Def = Database.get_def(&"stratum", t.id)
		if where == null and RegionDefinition.playable(t.id):
			where = Database.get_def(&"region", t.id)
		if where and t.sets.has(set_id):
			out.append(where.display_name)
	return out

## Entre qué niveles está lo que suelta un enemigo (o un cofre) de `level` en esa zona.
static func level_range(level: int, zone: LootTable = null) -> Vector2i:
	var mine := GameSession.character.level if GameSession.character else 1
	var lo := maxi(level - REACH, mine - BEHIND)
	var hi := level + mini(REACH, 2 + level / 2) # al principio, sin saltos
	if zone:
		lo = maxi(lo, zone.loot_min)
		if zone.loot_max > 0:
			hi = mini(hi, zone.loot_max)
	hi = clampi(hi, 1, Formulas.MAX_LEVEL)
	return Vector2i(clampi(lo, 1, hi), hi)

static func roll_level(level: int, rng: RandomNumberGenerator, zone: LootTable = null) -> int:
	var r := level_range(level, zone)
	var span := r.y - r.x + 1
	# Geométrica recortada: u uniforme -> cuántos niveles por encima del piso.
	return r.x + mini(span - 1, int(log(1.0 - rng.randf() * (1.0 - pow(FADE, span))) / log(FADE)))

## Las versiones de cada cosa: casco de cuero, de cuero curtido, de cuero negro... Lo que cae es siempre la de su nivel.
static var _families: Dictionary = {}

static func _family(d: ItemDefinition) -> String:
	var id := String(d.id)
	var stuff := "" if d.category != &"armadura" else ("cuero" if id.begins_with("capucha") else id.get_slice("_", 0))
	return "%s/%s/%s" % [d.slot, d.category, stuff]

## La versión de ese objeto que corresponde a `level`. Lo que no viene en versiones queda como está.
static func tier_of(base_id: StringName, level: int, rng: RandomNumberGenerator = null) -> StringName:
	var d := Database.get_def(&"item", base_id) as ItemDefinition
	if d == null or d.slot == &"" or not d.droppable:
		return base_id
	if _families.is_empty():
		for o: ItemDefinition in Database.all(&"item"):
			if o.slot != &"" and o.droppable:
				var key := _family(o)
				if not _families.has(key):
					_families[key] = []
				_families[key].append(o)
	var best: Array[StringName] = []
	var top := 0
	for o: ItemDefinition in _families.get(_family(d), []):
		if o.level_req > level or o.level_req < top:
			continue
		if o.level_req > top:
			best.clear()
			top = o.level_req
		best.append(o.id)
	if best.is_empty() or best.has(base_id):
		return base_id
	return best[rng.randi() % best.size()] if rng else best[0]

## Un objeto elegible según tabla, nivel y rareza. `level` es el del enemigo o el cofre; el del objeto se sortea.
static func roll_item(table: LootTable, level: int, rng: RandomNumberGenerator, pity: int = 0,
		magic_find: float = 0.0, source: StringName = &"", dropped: Array[ItemInstance] = [], zone: LootTable = null) -> ItemInstance:
	level = roll_level(level, rng, zone)
	var rarity := roll_rarity(rng, pity, magic_find)
	if rarity == &"legendario" or rarity == &"mitico":
		var leg := _pick_legendary(rarity == &"mitico", level, source, &"", rng)
		if leg:
			return make_item(leg.item_base, level, rarity, rng, leg.id)
		rarity = &"raro"
	if rarity == &"conjunto":
		var piece := make_set_piece(level, rng, &"", dropped, zone)
		if piece:
			return piece
		rarity = &"raro"
	var ids: Array = []
	var weights: Array = []
	# Lo de la zona, y la mitad de las veces lo propio del que lo suelta.
	if zone and not zone.entries.is_empty() and (table.entries.is_empty() or rng.randf() < 0.5):
		table = zone
	if table.entries.is_empty():
		for d: ItemDefinition in Database.all(&"item"):
			if d.droppable and d.level_req <= level + 2:
				ids.append(d.id)
				weights.append(1.0)
	else:
		for entry: Dictionary in table.entries:
			var d := Database.get_def(&"item", StringName(entry.item)) as ItemDefinition
			if d:
				ids.append(d.id)
				weights.append(float(entry.get("weight", 1.0)))
	if ids.is_empty():
		return null
	return make_item(tier_of(_weighted(ids, weights, rng), level, rng), level, rarity, rng)

## info = datos de EventBus.enemy_killed. Devuelve {items: Array[ItemInstance], resources: {id: n}}.
## Común 12 % suelta objeto, élite 1 seguro, jefe 3.
static func drop(info: Dictionary, rng: RandomNumberGenerator, region: StringName = &"", pity: int = 0,
		magic_find: float = 0.0, gold_pct: float = 0.0) -> Dictionary:
	var level := int(info.get("level", 1))
	var id := StringName(info.get("id", ""))
	var boss: bool = info.get("boss", false)
	var elite: bool = info.get("elite", false)
	var table := table_for(id, region, level)
	var zone := zone_table(region)
	var n := 3 if boss else (1 if elite or rng.randf() < table.drop_chance else 0)
	var items: Array[ItemInstance] = []
	for i in n:
		var it := roll_item(table, level, rng, pity, magic_find, id, items, zone)
		if it:
			items.append(it)
	# Los que tienen nombre siempre dejan una pieza de conjunto; los de élite, una de cada tres.
	if boss or info.get("named", false) or (elite and rng.randf() < ELITE_SET):
		var piece := make_set_piece(roll_level(level, rng, zone), rng, &"", items, zone)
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
