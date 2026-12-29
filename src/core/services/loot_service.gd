class_name LootService
extends RefCounted
## Generación de botín, reproducible: el que llama pone la semilla/RNG.

## Probabilidad (%) por objeto elegible.
const ODDS := {&"comun": 50.0, &"magico": 29.0, &"raro": 13.0, &"conjunto": 6.0, &"legendario": 1.9, &"mitico": 0.1}
## Puntos porcentuales de legendario por expedición sin destacado.
const PITY_STEP := 0.5
const ELITE_SET := 0.18
const NAMED_SET := 0.28
const BOSS_SET := 0.48
const QUEST_SET := 0.25
const AFFINITY := 0.70
const MISSING_CHANCE := 0.64
## Familias de botín. Se filtran por la potencia sorteada, incluso en expediciones.
const HUNTS := {
	&"custodio": [&"yunque_martillo", &"pararrayos", &"erizo", &"rey_quieto"],
	&"madre_ecos": [&"coro_animas", &"enjambre", &"titiritero", &"lodo_viejo"],
	&"coloso_prismatico": [&"cinco_colores", &"dinamo", &"espejo_roto", &"la_veleta", &"nube_negra"],
	&"gran_inquisidor": [&"carnicero", &"penitente", &"polvora_mojada", &"pluma_fenix"],
	&"primer_arcanista": [&"cielo_partido", &"lago_quieto", &"reloj_parado", &"corona_nadie", &"muda_serpiente"],
	&"capitan_ferro": [&"la_sed", &"tres_oficios"],
	&"archimaga_selene": [&"vela_invierno", &"cielo_partido"],
	&"acechador": [&"primera_escarcha"],
	&"acechador_colmillo": [&"primera_escarcha", &"la_sed"],
	&"fiera_monte": [&"la_sed", &"carnicero"],
	&"guardian": [&"yunque_martillo", &"pararrayos", &"erizo"],
	&"hechicero": [&"ceniza_viva", &"dinamo", &"polvora_mojada"],
	&"hechicero_hielo": [&"vela_invierno", &"lago_quieto"],
	&"acechador_pantano": [&"botica_negra", &"enjambre"],
	&"espectro_pantano": [&"coro_animas", &"la_pala"],
	&"esbirro_oseo": [&"coro_animas", &"la_pala", &"rosal_cementerio"],
	&"guardian_musgo": [&"botica_negra", &"zarza"],
	&"guardian_vacio": [&"zarza", &"rey_quieto", &"nube_negra"],
	&"acechador_vacio": [&"ultimo_oficio", &"muda_serpiente"],
	&"invocador_vacio": [&"titiritero", &"corona_nadie"],
	&"espectro_vacio": [&"rosal_cementerio", &"reloj_parado"],
	&"hechicero_vacio": [&"espejo_roto", &"pluma_fenix"],
	&"bandolero": [&"yunque_martillo", &"la_sed", &"tres_oficios"],
	&"invocador": [&"ceniza_viva", &"coro_animas", &"cinco_colores"]
}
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
	var role: String = GameSession.character.hero_class if GameSession.character else ""
	var foreign: Array = SpellFactory.ELEMENTS.filter(func(e: StringName) -> bool: return not e in TalentService.elements_of(role)) \
		.map(func(e: StringName) -> StringName: return StringName("dano_%s_pct" % e)) # daño de un elemento que tu clase no usa
	var pool: Array = Database.all(&"affix").filter(func(a: AffixDefinition) -> bool:
		return not a.stat in foreign and a.min_level <= level and (a.slots.is_empty() or a.slots.has(d.slot)) and not exclude.has(a.stat))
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

## Exclusividad del botín aleatorio. No cambia premios fijos ni objetos ya creados.
const ORIGINS := {
	&"arco_largo_luto": &"valle",
	&"filo_escriba": &"ciudad",
	&"calavera_confesora": &"estrato_1", &"corona_inconclusa": &"estrato_5",
	&"cosecha_sombria": &"estrato_2", &"huellas_escarcha": &"estrato_4", &"ojo_pozo": &"estrato_5"
}
## Su región de siempre, además del estrato de ORIGINS (hasta que sea jugable solo se consiguen en la expedición).
const HOME_REGION := {&"cosecha_sombria": &"marjal", &"huellas_escarcha": &"cordillera", &"ojo_pozo": &"abismo"}
## Regiones sin escena todavía: su ropa de orden cae en el estrato de tema parecido (pantano, hielo, vacío).
const STRATUM_ORDERS := {&"estrato_2": &"marjal", &"estrato_4": &"cordillera", &"estrato_5": &"abismo"}

## Objeto propio de cada jefe: solo lo suelta él, 20 % por victoria y seguro a la quinta sin verlo.
const UNIQUES := {
	&"custodio": &"corazon_pira", &"capitan_ferro": &"filo_desertor", &"coloso_prismatico": &"prisma_coloso",
	&"coloso_lunar": &"lagrima_lunar", &"gran_inquisidor": &"juramento_voss", &"archimaga_selene": &"noche_selene",
	&"madre_ecos": &"cuaderno_ecos", &"primer_arcanista": &"ultima_silaba", &"devorador_estrellas": &"estrella_masticada"
}
const UNIQUE_CHANCE := 0.2
const UNIQUE_PITY := 5

static func stratum_of(region: StringName) -> StringName:
	var found: Variant = STRATUM_ORDERS.find_key(region)
	return found if found else &""

## El propio del jefe, o null. La racha queda en la partida.
static func boss_unique(boss: StringName, level: int, rng: RandomNumberGenerator) -> ItemInstance:
	if not UNIQUES.has(boss):
		return null
	var key := "racha_unico_%s" % boss
	var misses := int(GameSession.world.flags.get(key, 0))
	if misses + 1 < UNIQUE_PITY and rng.randf() >= UNIQUE_CHANCE:
		GameSession.world.flags[key] = misses + 1
		return null
	GameSession.world.flags[key] = 0
	var id: StringName = UNIQUES[boss]
	var leg := Database.get_def(&"legendary", id) as LegendaryDefinition
	var it := make_item(leg.item_base, level, &"legendario", rng, id)
	it.ancestral = it.level >= ANCESTRAL_LEVEL and rng.randf() < ANCESTRAL_CHANCE
	return it

const ANCESTRAL_LEVEL := 30
const ANCESTRAL_CHANCE := 0.1

## Siempre algo de la región: su ropa de orden si ya te da el nivel; si no, una pieza de su tabla.
static func regional_piece(level: int, rng: RandomNumberGenerator) -> ItemInstance:
	var zone := zone_table()
	if zone:
		var own := special_piece(String(STRATUM_ORDERS.get(zone.id, zone.id)), level, rng)
		if own:
			return own
	if zone == null or zone.entries.is_empty():
		zone = Database.get_def(&"loot", &"cofre_oculto") as LootTable
	var ids: Array[StringName] = []
	for entry: Dictionary in zone.entries:
		var id := tier_of(StringName(entry.item), level, rng)
		var d := Database.get_def(&"item", id) as ItemDefinition
		if d and d.slot != &"" and d.level_req <= level:
			ids.append(id)
	if ids.is_empty():
		ids.append(&"anillo_cobre")
	return make_item(ids[rng.randi() % ids.size()], level, &"magico", rng)

## base_id != "" limita a legendarios de ese objeto.
const PREFERRED := {
	"Druida": &"baston_aprendiz",
	"Asesino": &"daga_hierro", "Guerrero": &"espada_hierro", "Ninja": &"katana",
	"Arcano": &"baston_aprendiz", "Mentalista": &"varita_roble"
}

static func affinity(id: StringName, role: String) -> float:
	if not PREFERRED.has(role):
		return 1.0
	var d := Database.get_def(&"item", id) as ItemDefinition
	if not d:
		return 1.0
	if d.slot in [&"arma_principal", &"arma_secundaria"]:
		var preferred := Database.get_def(&"item", PREFERRED[role]) as ItemDefinition
		if d.category == preferred.category:
			return 4.0
		return 1.8 if SpellFactory.Kit.accepts(role, d.category) else 0.4
	if d.category == &"armadura":
		var material := "placas" if role == "Guerrero" else ("cuero" if role in ["Ninja", "Asesino"] else "tunica")
		if id.begins_with(material + "_"):
			return 1.6
	return 1.0

static func _pick_legendary(mythic: bool, level: int, source: StringName, base_id: StringName,
		rng: RandomNumberGenerator, zone: LootTable = null, role := "") -> LegendaryDefinition:
	var pool: Array = Database.all(&"legendary").filter(func(l: LegendaryDefinition) -> bool:
		if l.id in UNIQUES.values():
			return false
		if source != &"" and ORIGINS.has(l.id) and (zone == null or zone.id != ORIGINS[l.id] and zone.id != HOME_REGION.get(l.id, &"")):
			return false
		return l.mythic == mythic and l.min_level <= level and (base_id == &"" or l.item_base == base_id) \
			and (source == &"" or l.sources.is_empty() or l.sources.has(source)))
	if pool.is_empty():
		return null
	# Los de tu altura, antes que los que te quedaron chicos.
	return _weighted(pool, pool.map(func(l: LegendaryDefinition) -> float: return l.weight * pow(0.94, level - l.min_level) * affinity(l.item_base, role)), rng)

static func set_of(d: ItemDefinition) -> CollectionDefinition:
	var c := Database.get_def(&"collection", d.collection) as CollectionDefinition if d and d.collection != &"" else null
	return c if c and c.gear else null

## En la mercadería de un vecino: trae piezas de los conjuntos del día.
const SETS_OF_DAY := &"conjuntos_del_dia"

## Tres piezas de cada uno de los `n` conjuntos que tocan ese día, entre los que ya podés usar: ayuda a terminar uno, no lo regala.
static func sets_of_day(day: int, level: int, n: int = 2) -> Array[StringName]:
	var rng := seeded(hash("conjuntos:%d" % day))
	var pool := Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return c.gear and not c.id.begins_with("orden_") and c.min_level <= level)
	pool.sort_custom(func(a: CollectionDefinition, b: CollectionDefinition) -> bool: return String(a.id) < String(b.id))
	var out: Array[StringName] = []
	while n > 0 and not pool.is_empty():
		var pieces := (pool.pop_at(rng.randi() % pool.size()) as CollectionDefinition).pieces.duplicate()
		pieces = pieces.filter(_not_weapon)
		for i in mini(3, pieces.size()):
			out.append(pieces.pop_at(rng.randi() % pieces.size()))
		n -= 1
	return out

## Los conjuntos se abren por tramos de nivel: tres para empezar, y cada tramo suma más y más fuertes que el anterior.
## Cuantos más hay dando vueltas, más cuesta juntar uno entero; por eso baja también la ayuda para completar lo empezado.
const BANDS: Array[int] = [1, 15, 30, 45, 60]
const FOCUS: Array[float] = [0.75, 0.67, 0.58, 0.50, 0.45]
const LOCAL_CHANCE := 0.70
const REGION_ORDER := 0.06 ## pieza de la orden de la región: más alto y no se llega a completar el conjunto propio

static func band_of(level: int) -> int:
	var b := 0
	for i in BANDS.size():
		if level >= BANDS[i]:
			b = i
	return b

## Los conjuntos de ropa y armas de ese tramo.
static func sets_in(band: int) -> Array:
	return Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool: return c.gear and not c.id.begins_with("orden_") and band_of(c.min_level) == band)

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

static func _not_weapon(id: StringName) -> bool:
	return (Database.get_def(&"item", id) as ItemDefinition).slot != &"arma_principal"

static func hunters_of(id: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	for enemy: StringName in HUNTS:
		if HUNTS[enemy].has(id):
			out.append((Database.get_def(&"enemy", enemy) as EnemyDefinition).display_name)
	return out

static func _eligible(ids: Array, level: int) -> Array:
	var out: Array = []
	for id: StringName in ids:
		var col := Database.get_def(&"collection", id) as CollectionDefinition
		if col and col.gear and col.min_level <= level and not col.id.begins_with("orden_"):
			out.append(col)
	return out

## Una tirada elige la procedencia, otra el conjunto y otra la pieza.
## Siempre queda una posibilidad de repetir, incluso cuando falta una sola.
static func special_piece(key: String, level: int, rng: RandomNumberGenerator) -> ItemInstance:
	var col := Database.get_def(&"collection", StringName("orden_" + key.to_lower())) as CollectionDefinition
	if not col or level < col.min_level:
		return null
	return make_item(col.pieces[rng.randi() % col.pieces.size()], level, &"conjunto", rng)

static func make_set_piece(level: int, rng: RandomNumberGenerator, which: StringName = &"", dropped: Array[ItemInstance] = [],
		zone: LootTable = null, source: StringName = &"", role := "") -> ItemInstance:
	var own := owned_pieces(dropped)
	if which == &"" and level >= 4 and not HUNTS.has(source):
		var roll := rng.randf()
		if roll < 0.24 and PREFERRED.has(role):
			return special_piece(role, level, rng)
		if roll >= 0.24 and roll < 0.24 + REGION_ORDER and zone and (STRATUM_ORDERS.has(zone.id) or zone.id in [&"valle", &"marjal", &"cordillera", &"abismo", &"ciudad"]):
			return special_piece(String(STRATUM_ORDERS.get(zone.id, zone.id)), level, rng)
	var pool: Array = []
	if which != &"":
		pool = _eligible([which], level)
	else:
		var preferred := _eligible(HUNTS.get(source, []), level)
		if not preferred.is_empty() and rng.randf() < AFFINITY:
			pool = preferred
		else:
			var started := closest_set(own, _eligible(own.keys(), level))
			if started and rng.randf() < FOCUS[band_of(started.min_level)]:
				pool = [started]
			elif zone and rng.randf() < LOCAL_CHANCE:
				pool = _eligible(zone.sets, level)
			if pool.is_empty():
				pool = sets_in(band_of(level)).filter(func(c: CollectionDefinition) -> bool: return c.min_level <= level)
	if pool.is_empty():
		return null
	var near := closest_set(own, pool)
	var col := near if near and rng.randf() < FOCUS[band_of(near.min_level)] else pool[rng.randi() % pool.size()] as CollectionDefinition
	var candidates: Array = col.pieces
	if source in [&"cofre", &"mision"]:
		candidates = candidates.filter(_not_weapon)
	if candidates.is_empty():
		return null
	var held: Dictionary = own.get(col.id, {})
	var missing := candidates.filter(func(id: StringName) -> bool: return not held.has(id))
	if not missing.is_empty() and rng.randf() < MISSING_CHANCE:
		candidates = missing
	if PREFERRED.has(role):
		var weights := candidates.map(func(id: StringName) -> float: return affinity(id, role))
		return make_item(_weighted(candidates, weights, rng), level, &"conjunto", rng)
	return make_item(candidates[rng.randi() % candidates.size()], level, &"conjunto", rng)

# ---------------- El conjunto de El Abismo ----------------

## Identificadores históricos de las tiradas de misión.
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

## Una misión nunca regala un conjunto completo ni su arma.
static func quest_roll(id: StringName, level: int, rng: RandomNumberGenerator) -> ItemInstance:
	if level >= 4 and rng.randf() < QUEST_SET:
		var which := &"" if id == &"conjunto" else abyss_set().id
		return make_set_piece(level, rng, which, [], zone_table(), &"mision")
	var base: StringName = [&"espada_hierro", &"arco_caza", &"cuero_torso_0", &"anillo_cobre"][rng.randi() % 4]
	return make_item(tier_of(base, level, rng), level, &"raro", rng)

static func table_for(enemy_id: StringName, region: StringName, level: int) -> LootTable:
	var e := Database.get_def(&"enemy", enemy_id) as EnemyDefinition
	if e and e.loot_table != &"":
		return Database.get_def(&"loot", e.loot_table) as LootTable
	for t: LootTable in Database.all(&"loot"):
		if t.region == region and level >= t.min_level and level <= t.max_level:
			return t
	return LootTable.new()

# ---------------- Nivel de lo que cae ----------------

## El nivel real del enemigo o cofre fija la potencia. La región define el catálogo.
const REACH := 2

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

## Ni el nivel del personaje ni los límites de otra región alteran una victoria.
static func level_range(level: int, _zone: LootTable = null) -> Vector2i:
	var center := clampi(level, 1, Formulas.MAX_LEVEL)
	return Vector2i(maxi(1, center - REACH), mini(Formulas.MAX_LEVEL, center + REACH))

static func roll_level(level: int, rng: RandomNumberGenerator, zone: LootTable = null) -> int:
	var bounds := level_range(level, zone)
	# Distribución triangular centrada en el encuentro, sin sesgo por división entera.
	var offset := rng.randi_range(0, REACH) - rng.randi_range(0, REACH)
	return clampi(level + offset, bounds.x, bounds.y)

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
		magic_find: float = 0.0, source: StringName = &"", dropped: Array[ItemInstance] = [], zone: LootTable = null, role := "") -> ItemInstance:
	level = roll_level(level, rng, zone)
	var rarity := roll_rarity(rng, pity, magic_find)
	if rarity == &"legendario" or rarity == &"mitico":
		var leg := _pick_legendary(rarity == &"mitico", level, source if source else &"cofre", &"", rng, zone, role)
		if leg:
			var unique := make_item(leg.item_base, level, rarity, rng, leg.id)
			unique.ancestral = rarity == &"legendario" and level >= ANCESTRAL_LEVEL and rng.randf() < ANCESTRAL_CHANCE
			return unique
		rarity = &"raro"
	if rarity == &"conjunto":
		var piece := make_set_piece(level, rng, &"", dropped, zone, source if source else &"cofre", role)
		if piece:
			return piece
		rarity = &"raro"
	var ids: Array = []
	var weights: Array = []
	# La región aporta identidad y el enemigo conserva su propia tabla.
	if zone and not zone.entries.is_empty() and (table.entries.is_empty() or rng.randf() < LOCAL_CHANCE):
		table = zone
	if table.entries.is_empty():
		for d: ItemDefinition in Database.all(&"item"):
			if d.droppable and d.level_req <= level:
				ids.append(d.id)
				weights.append(1.0)
	else:
		for entry: Dictionary in table.entries:
			var d := Database.get_def(&"item", StringName(entry.item)) as ItemDefinition
			if d:
				ids.append(d.id)
				weights.append(float(entry.get("weight", 1.0)))
	# Las tablas con armas comunes pueden incluir la familia preferida que falte.
	if PREFERRED.has(role):
		var families := {}
		var preferred := Database.get_def(&"item", PREFERRED[role]) as ItemDefinition
		for i in ids.size():
			var factor := affinity(ids[i], role)
			var item := Database.get_def(&"item", ids[i]) as ItemDefinition
			if item.droppable and item.slot == &"arma_principal":
				families[item.category] = float(families.get(item.category, 0.0)) + float(weights[i])
			weights[i] *= factor
		if not families.is_empty():
			if role == "Guerrero" and not families.has(&"mandoble"):
				ids.append(&"mandoble")
				weights.append(float(families.values().max()) * 2.0)
			var gap := float(families.values().max()) - float(families.get(preferred.category, 0.0))
			if gap > 0.0:
				ids.append(preferred.id)
				weights.append(gap * affinity(preferred.id, role))
	while not ids.is_empty():
		var picked: StringName = _weighted(ids, weights, rng)
		var base := tier_of(picked, level, rng)
		var def := Database.get_def(&"item", base) as ItemDefinition
		if def.level_req <= level:
			return make_item(base, level, rarity, rng)
		var index := ids.find(picked)
		ids.remove_at(index)
		weights.remove_at(index)
	return null

## info = datos de EventBus.enemy_killed. Devuelve {items: Array[ItemInstance], resources: {id: n}}.
## Común 12 % suelta objeto, élite 1 seguro, jefe 3.
static func drop(info: Dictionary, rng: RandomNumberGenerator, region: StringName = &"", pity: int = 0,
		magic_find: float = 0.0, gold_pct: float = 0.0) -> Dictionary:
	var level := int(info.get("level", 1))
	var role := String(info.get("killer_class", ""))
	var id := StringName(info.get("id", ""))
	var boss: bool = info.get("boss", false)
	var elite: bool = info.get("elite", false)
	var table := table_for(id, region, level)
	var zone := zone_table(region)
	var n := 3 if boss else (1 if elite or rng.randf() < table.drop_chance else 0)
	# Bonificación relativa sobre las rarezas superior o igual a raro.
	var bonus := 100.0 if boss else (50.0 if elite else (25.0 if info.get("named", false) else 0.0))
	var items: Array[ItemInstance] = []
	for i in n:
		var it := roll_item(table, level, rng, pity, magic_find + bonus, id, items, zone, role)
		if it:
			items.append(it)
	if boss and id in [&"custodio", &"madre_ecos", &"coloso_prismatico", &"gran_inquisidor", &"primer_arcanista"] and rng.randf() < 0.12:
		items.append(make_item(StringName("sello_" + id), level, &"raro", rng))
	if boss:
		var own := boss_unique(id, roll_level(level, rng, zone), rng)
		if own:
			items.append(own)
	# Tirada adicional independiente, sin contador ni premio obligatorio.
	var chance := BOSS_SET if boss else (NAMED_SET if info.get("named", false) else (ELITE_SET if elite else 0.0))
	if level >= 4 and chance > 0.0 and rng.randf() < chance:
		var piece := make_set_piece(maxi(4, roll_level(level, rng, zone)), rng, &"", items, zone, id, role)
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
