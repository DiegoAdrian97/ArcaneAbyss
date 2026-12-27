class_name CollectionDefinition
extends Def
## Conjunto con bonus por cantidad de piezas puestas: reliquias legendarias, o ropa y armas que caen como conjunto (gear).

## IDs de ItemDefinition o LegendaryDefinition del conjunto.
@export var pieces: Array[StringName] = []
## {cantidad: {stat: valor}}.
@export var bonuses: Dictionary = {}
## {cantidad: flag}.
@export var flag_bonuses: Dictionary = {}
## {cantidad: qué hace, dicho para el jugador}.
@export var texts: Dictionary = {}
## Sus piezas caen con rareza "conjunto", desde min_level.
@export var gear: bool = false
@export var min_level: int = 1
## Tipo (veneno, sangrado, fuego, espinas, hielo, animas, rayo, mezcla): agrupa en la pantalla Conjuntos.
@export var kind: StringName

## Bonus total, no acumulativo entre umbrales.
const POWER: Array[float] = [12.0, 22.0, 38.0, 60.0, 95.0]
const COMPLETE_FIND := 25.0
const SPECIALTY := {
	&"veneno": [&"vel_ataque", 12.0, "+12 % de velocidad de ataque"],
	&"sangrado": [&"robo_vida", 3.0, "+3 % de robo de vida"],
	&"fuego": [&"critico_dano", 25.0, "+25 puntos de daño crítico"],
	&"espinas": [&"resistencia_regen", 6.0, "+6 de resistencia por segundo"],
	&"hielo": [&"reduccion_enfriamiento", 10.0, "−10 % de enfriamiento"],
	&"animas": [&"mana_regen", 2.0, "+2 % de maná por segundo"],
	&"rayo": [&"vel_lanzamiento", 15.0, "+15 % de velocidad de lanzamiento"],
	&"mezcla": [&"critico_prob", 6.0, "+6 puntos de probabilidad crítica"]
}

func power(pieces_worn: int) -> float:
	if not gear or pieces_worn < 2:
		return 0.0
	return roundf(POWER[LootService.band_of(min_level)] * (1.0 if pieces_worn >= 6 else 0.55 if pieces_worn >= 4 else 0.25))

## Qué hace con `need` piezas, dicho para el jugador.
func text(need: int) -> String:
	var t := String(texts.get(need, ""))
	if gear and need == 7:
		return "Conjunto completo. +%d de hallazgo mágico." % roundi(COMPLETE_FIND)
	if gear and need == 4 and SPECIALTY.has(kind):
		t += " " + String(SPECIALTY[kind][2]) + "."
	return t + (" Daño total del conjunto: +%d %%." % roundi(power(need)) if power(need) > 0.0 else "")

## Cantidades que activan algo, de menor a mayor.
func steps() -> Array:
	var out := {}
	if gear and pieces.size() == 7:
		out[7] = true
	for d: Dictionary in [bonuses, flag_bonuses]:
		for n: int in d:
			out[n] = true
	var list := out.keys()
	list.sort()
	return list

func def_kind() -> StringName:
	return &"collection"
