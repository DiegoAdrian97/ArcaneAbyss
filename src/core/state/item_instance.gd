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
var ancestral := false
var enchant: StringName

func definition() -> ItemDefinition:
	return Database.get_def(&"item", base_id) as ItemDefinition

## El nivel mostrado en el equipo es el requisito para usarlo.
func required_level() -> int:
	var d := definition()
	return level if d and d.slot != &"" else 1

## Poder que suma un ancestral según dónde se pone: [flag, texto]. El segundo de cada par es el de repuesto.
const ANCESTRAL_POWER := {
	&"arma_principal": [&"leg_rayo_extra", "cada tercer rayo salta una vez más"],
	&"arma_secundaria": [&"leg_reflejo_escudo", "devolvés proyectiles con la guardia"],
	&"cabeza": [&"leg_mana_critico", "tus críticos devuelven maná"],
	&"torso": [&"leg_espinas_quieto", "quieto, te rodean espinas arcanas"],
	&"manos": [&"leg_anima_critico", "tus críticos pueden levantar un ánima"],
	&"piernas": [&"leg_parpadeo", "al esquivar parpadeás hacia adelante"],
	&"botas": [&"leg_estela_escarcha", "al moverte dejás escarcha"],
	&"": [&"leg_nova_muerte", "al matar, estalla una nova"],
	&"repuesto": [&"leg_perforante", "tus proyectiles atraviesan"],
}
static var _ancestral: Dictionary = {}

func legendary() -> LegendaryDefinition:
	if legendary_id == &"":
		return null
	var leg := Database.get_def(&"legendary", legendary_id) as LegendaryDefinition
	return _ancient(leg) if ancestral and leg else leg

## La misma definición con un poder más (no toca la original). Sale de `ancestral`, así que vale para partidas viejas.
static func _ancient(leg: LegendaryDefinition) -> LegendaryDefinition:
	if not _ancestral.has(leg.id):
		var base := Database.get_def(&"item", leg.item_base) as ItemDefinition
		var power: Array = ANCESTRAL_POWER.get(base.slot if base else &"", ANCESTRAL_POWER[&""])
		if leg.flags.has(power[0]):
			power = ANCESTRAL_POWER[&"repuesto"]
		var copy := leg.duplicate() as LegendaryDefinition
		var flags: Array[StringName] = leg.flags.duplicate()
		flags.append(power[0])
		copy.flags = flags
		copy.description = "%s\nAncestral: %s." % [leg.description, power[1]]
		_ancestral[leg.id] = copy
	return _ancestral[leg.id]

func display_name() -> String:
	var leg := legendary()
	var d := definition()
	var n := leg.display_name if leg else (d.display_name if d else String(base_id))
	if not leg and not affixes.is_empty():
		var a := Database.get_def(&"affix", affixes[0].id) as AffixDefinition
		if a:
			n += " " + a.display_name
	return ("Ancestral · " if ancestral else "") + n + (" +%d" % upgrade if upgrade > 0 else "")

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
	if ancestral and leg:
		for stat in out:
			out[stat] *= 1.2
	if enchant != &"":
		out[enchant] = out.get(enchant, 0.0) + 5.0
	return out

## Potencia por rareza y tramo.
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
		"ancestral": ancestral, "enchant": String(enchant),
		"affixes": aff, "legendary_id": String(legendary_id), "upgrade": upgrade,
		"durability": durability, "count": count, "favorite": favorite, "junk": junk, "rerolls": rerolls}

static func from_dict(d: Dictionary) -> ItemInstance:
	var it := ItemInstance.new()
	it.ancestral = bool(d.get("ancestral", false))
	it.enchant = StringName(d.get("enchant", ""))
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
