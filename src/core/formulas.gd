class_name Formulas
extends RefCounted
## Todas las fórmulas y tablas numéricas. Puras y testeadas.

const MAX_LEVEL := 100
const BASE_POWER := 25.0
const BASE_COST := 12.0
const BASE_LIFE := 100.0
const BASE_MANA := 100.0
const BASE_STAMINA := 100.0
const LIFE_PER_LEVEL := 6.0
const MANA_PER_LEVEL := 2.0
const ATTR_PER_LEVEL := 3
const TALENT_PER_LEVEL := 1
## Alcance máximo de cualquier habilidad (m).
const MAX_CAST_RANGE := 24.0
const REGEN_DELAY := 1.0
## Curación en reposo del jugador: arranca tras tantos segundos sin recibir daño y de 0 a 100 % tarda cinco minutos.
const REST_HEAL_DELAY := 30.0
const REST_HEAL_SECONDS := 300.0
const MANA_REGEN_PCT := 3.25
const ARCANE_DELAY := 1.25

## Porcentaje efectivo por segundo. La recuperación por golpe y por absorción
## se liquida aparte, sin aplicarle esta curva de rendimientos decrecientes.
static func arcane_regen(raw: float) -> float:
	var points := maxf(0.0, raw)
	return 5.0 * points / (points + 4.5)

## Ningún ataque básico gasta maná, y cada uno que acierta devuelve este % del total: pegar paga las habilidades.
## La varita pega mucho más seguido y el bastón más lento, así que por segundo todas devuelven parecido.
const BASIC_MANA := {&"varita": 3.5, &"baston": 6.0}
const BASIC_MANA_PCT := 5.0
## Cargar sube el costo casi tanto como el daño: +10 % de daño cuesta +7 % de maná.
const CHARGE_COST := 0.7
const STAMINA_REGEN := 22.0
const DODGE_COST := 20.0
const RES_MIN := -0.5
const RES_MAX := 0.6
const CONTROL_WINDOW := 10.0
const CONTROL_IMMUNITY := 6.0
const BOSS_CONTROL_MULT := 0.35
const MAX_UPGRADE := 5
const MAX_PROFESSION := 10
const SELL_FACTOR := 0.25

const ATTRIBUTES: Array[StringName] = [&"vitalidad", &"intelecto", &"destreza", &"voluntad", &"fortaleza"]
## Bonos planos por punto de atributo.
const ATTR_FLAT := {
	&"vitalidad": {&"vida_max": 8.0},
	&"intelecto": {&"poder_magico": 2.0},
	&"destreza": {&"dano_arma_pct": 1.5, &"critico_prob": 0.2},
	&"voluntad": {&"mana_max": 4.0},
	&"fortaleza": {&"resistencia_max": 3.0, &"armadura": 2.0},
}
## Bonos porcentuales (modo PCT) por punto.
const ATTR_PCT := {&"voluntad": {&"mana_regen": 1.2}}

const DIFFICULTIES: Array[StringName] = [&"historia", &"normal", &"dificil", &"pesadilla"]
const DIFF_DAMAGE_TAKEN := {&"historia": 0.74, &"normal": 1.0, &"dificil": 1.25, &"pesadilla": 1.6}
const DIFF_ENEMY_HP := {&"historia": 1.06, &"normal": 1.16, &"dificil": 1.23, &"pesadilla": 1.30}

static func encounter_hp(base: float, level: int, difficulty: StringName, boss: bool) -> float:
	# El equipo gana sinergias a medida que se desbloquean runas y talentos.
	var progress := clampf((level - 1.0) / 34.0, 0.0, 1.0)
	var factor := float(DIFF_ENEMY_HP.get(difficulty, 1.0)) * (1.0 + 0.14 * progress)
	return enemy_hp(base, level) * (lerpf(1.0, factor, 0.5) if boss else factor)

const RARITIES: Array[StringName] = [&"comun", &"magico", &"raro", &"conjunto", &"legendario", &"mitico"]
## Cuánto más rinde lo mismo según la rareza (daño, armadura, vida: lo que no es porcentaje).
const RARITY_POWER := {&"comun": 1.0, &"magico": 1.08, &"raro": 1.17, &"conjunto": 1.27, &"legendario": 1.42, &"mitico": 1.65}
const TIER_POWER := 1.12 ## por tramo de nivel, para conjuntos y legendarios: los que se abren más tarde son mejores
const BUY_PRICE := {&"comun": 20, &"magico": 60, &"raro": 200, &"conjunto": 500, &"legendario": 900, &"mitico": 3000}
const RESOURCE_PRICE := {&"madera": 4, &"mineral": 6, &"hierba": 5, &"esencia": 25, &"fragmento_runa": 80,
	&"fragmento_fuego": 90, &"fragmento_hielo": 90, &"fragmento_electricidad": 90,
	&"fragmento_oscuridad": 90, &"fragmento_arcano": 90, &"fragmento_gravedad": 90}
const DISMANTLE := {
	&"comun": {&"mineral": 1},
	&"magico": {&"mineral": 2, &"esencia": 1},
	&"raro": {&"esencia": 3, &"fragmento_runa": 1},
	&"conjunto": {&"esencia": 5, &"fragmento_runa": 1},
	&"legendario": {&"esencia": 10, &"fragmento_runa": 3},
	&"mitico": {&"esencia": 25, &"fragmento_runa": 8},
}

## Stats en %: no crecen con el nivel del objeto.
static func is_percent_stat(stat: StringName) -> bool:
	var s := String(stat)
	return s.ends_with("_pct") or s.begins_with("reduccion_") or s.begins_with("vel_") or s.begins_with("resist_") \
		or stat in [&"critico_prob", &"critico_dano", &"robo_vida", &"mana_regen", &"hallazgo_magico", &"res_control"]

static func xp_to_next(level: int) -> int:
	return roundi(100.0 * pow(level, 1.35))

static func spell_damage(form_mult: float, mod_mult: float, spell_power: float, bonus_mult: float = 1.0, mitigation: float = 1.0, base: float = BASE_POWER) -> float:
	return base * form_mult * mod_mult * (1.0 + spell_power / 100.0) * bonus_mult * mitigation

## reduction en fracción (0.15 = 15 %), tope 75 %.
static func spell_cost(form_mult: float, mod_mult: float, reduction: float = 0.0, base: float = BASE_COST) -> float:
	return base * form_mult * mod_mult * (1.0 - clampf(reduction, 0.0, 0.75))

static func armor_mitigation(armor: float, attacker_level: int) -> float:
	var k := 1.0 + 0.12 * (attacker_level - 1)
	return 100.0 * k / (100.0 * k + maxf(armor, 0.0))

## res en fracción; nunca inmunidad.
static func resist_mult(res: float) -> float:
	return 1.0 - clampf(res, RES_MIN, RES_MAX)

static func enemy_hp(base: float, level: int) -> float:
	return base * (1.0 + 0.20 * (level - 1))

static func enemy_damage(base: float, level: int) -> float:
	return base * (1.0 + 0.14 * (level - 1))

static func enemy_xp(base: float, level: int) -> int:
	return roundi(base * (1.0 + 0.35 * (level - 1)))

## previous = controles ya recibidos en la ventana. 0 = inmune.
static func control_mult(previous: int, boss: bool = false) -> float:
	if previous >= 3:
		return 0.0
	return pow(0.5, previous) * (BOSS_CONTROL_MULT if boss else 1.0)

static func item_level_mult(level: int) -> float:
	return 1.0 + 0.08 * (level - 1)

static func upgrade_mult(upgrade: int) -> float:
	return 1.0 + 0.10 * upgrade

static func price_level_mult(level: int) -> float:
	return 1.0 + 0.15 * (level - 1)

static func buy_price(rarity: StringName, level: int, base_value: int = 0) -> int:
	var base: float = base_value if base_value > 0 else BUY_PRICE.get(rarity, 20)
	if base_value > 0:
		base *= float(BUY_PRICE.get(rarity, 20)) / BUY_PRICE[&"comun"]
	return roundi(base * price_level_mult(level))

static func sell_price(buy: int) -> int:
	return maxi(1, roundi(buy * SELL_FACTOR))

static func repair_cost(price: int, durability: int, max_durability: int) -> int:
	if max_durability <= 0 or durability >= max_durability:
		return 0
	return maxi(1, roundi(price * 0.3 * (1.0 - float(durability) / max_durability)))

## Costo de subir de +current a +current+1.
static func upgrade_cost(current: int, level: int) -> Dictionary:
	var n := current + 1
	return {&"oro": roundi(40 * n * price_level_mult(level)), &"mineral": 2 * n, &"esencia": n}

static func reroll_cost(level: int, times: int) -> Dictionary:
	return {&"oro": roundi(60 * price_level_mult(level) * (1 + times)), &"esencia": 3}

static func profession_xp_to_next(level: int) -> int:
	return roundi(50.0 * pow(level, 1.5))

## Costo de un ataque cargado, en múltiplos del costo normal.
static func charge_cost(damage_mult: float) -> float:
	return 1.0 + maxf(0.0, damage_mult - 1.0) * CHARGE_COST

static func basic_mana_back(max_mana: float, weapon: StringName = &"") -> float:
	return max_mana * float(BASIC_MANA.get(weapon, BASIC_MANA_PCT)) / 100.0
