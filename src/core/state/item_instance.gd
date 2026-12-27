class_name ItemInstance
extends RefCounted
## Instancia serializable de un objeto.

var uid: String = ""
var base_id: StringName
var rarity: StringName = &"comun"
var level: int = 1
## [{id: StringName, value: float}]
var affixes: Array[Dictionary] = []
var legendary_id: StringName
var upgrade: int = 0
var durability: int = 100
var count: int = 1
var favorite: bool = false
var junk: bool = false
var rerolls: int = 0

func definition() -> ItemDefinition:
	return Database.get_def(&"item", base_id) as ItemDefinition

## Cuántos niveles por encima del personaje puede estar lo que se pone.
const AHEAD := 5

## Nivel que hace falta para ponérselo. Nunca más que la potencia del objeto: lo que se compra o se fabrica a tu altura siempre
## te lo podés poner, y lo que cae muy por encima espera en la bolsa.
func required_level() -> int:
	var d := definition()
	return clampi(maxi(d.level_req, level - AHEAD), 1, maxi(1, level)) if d else 1

func legendary() -> LegendaryDefinition:
	if legendary_id == &"":
		return null
	return Database.get_def(&"legendary", legendary_id) as LegendaryDefinition

func display_name() -> String:
	var leg := legendary()
	var d := definition()
	var n := leg.display_name if leg else (d.display_name if d else String(base_id))
	if not leg and not affixes.is_empty():
		var a := Database.get_def(&"affix", affixes[0].id) as AffixDefinition
		if a:
			n += " " + a.display_name
	return n + (" +%d" % upgrade if upgrade > 0 else "")

func buy_price() -> int:
	var d := definition()
	return Formulas.buy_price(rarity, level, d.value if d else 0)

func broken() -> bool:
	var d := definition()
	return d != null and d.max_durability > 0 and durability <= 0

## Stats que aporta equipado (sin flags). Roto = nada.
func stat_totals() -> Dictionary[StringName, float]:
	var out: Dictionary[StringName, float] = {}
	var d := definition()
	if d == null or broken():
		return out
	var up := Formulas.upgrade_mult(upgrade)
	var by_level := Formulas.item_level_mult(level) * power()
	for s: StringName in d.base_stats:
		out[s] = out.get(s, 0.0) + d.base_stats[s] * up * (1.0 if Formulas.is_percent_stat(s) else by_level)
	for a: Dictionary in affixes:
		var def := Database.get_def(&"affix", a.id) as AffixDefinition
		if def:
			out[def.stat] = out.get(def.stat, 0.0) + float(a.value)
	var leg := legendary()
	if leg:
		for s: StringName in leg.stats:
			out[s] = out.get(s, 0.0) + leg.stats[s]
	return out

## Cuánto rinde por ser lo que es: la rareza, y en conjuntos y legendarios también de qué tramo de nivel son.
func power() -> float:
	var out: float = Formulas.RARITY_POWER.get(rarity, 1.0)
	var col := LootService.set_of(definition())
	var leg := legendary()
	if col or leg:
		out *= pow(Formulas.TIER_POWER, LootService.band_of(col.min_level if col else leg.min_level))
	return out

func to_dict() -> Dictionary:
	var aff: Array = []
	for a: Dictionary in affixes:
		aff.append({"id": String(a.id), "value": a.value})
	return {"uid": uid, "base_id": String(base_id), "rarity": String(rarity), "level": level,
		"affixes": aff, "legendary_id": String(legendary_id), "upgrade": upgrade,
		"durability": durability, "count": count, "favorite": favorite, "junk": junk, "rerolls": rerolls}

static func from_dict(d: Dictionary) -> ItemInstance:
	var it := ItemInstance.new()
	it.uid = String(d.get("uid", ""))
	it.base_id = StringName(d.get("base_id", ""))
	it.rarity = StringName(d.get("rarity", "comun"))
	it.level = int(d.get("level", 1))
	for a: Dictionary in d.get("affixes", []):
		it.affixes.append({"id": StringName(a.get("id", "")), "value": float(a.get("value", 0.0))})
	it.legendary_id = StringName(d.get("legendary_id", ""))
	it.upgrade = int(d.get("upgrade", 0))
	it.durability = int(d.get("durability", 100))
	it.count = int(d.get("count", 1))
	it.favorite = bool(d.get("favorite", false))
	it.junk = bool(d.get("junk", false))
	it.rerolls = int(d.get("rerolls", 0))
	return it
