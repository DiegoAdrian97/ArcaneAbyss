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

## Además de lo suyo: cuánto suma a todo el daño, según el tramo de nivel en que se abre. Se junta un sexto con 2 piezas, la mitad
## con 4 y todo con 6.
const POWER: Array[float] = [0.0, 15.0, 35.0, 60.0, 95.0]

func power(pieces_worn: int) -> float:
	if not gear or pieces_worn < 2:
		return 0.0
	return roundf(POWER[LootService.band_of(min_level)] * (1.0 if pieces_worn >= 6 else 0.5 if pieces_worn >= 4 else 1.0 / 6.0))

## Qué hace con `need` piezas, dicho para el jugador.
func text(need: int) -> String:
	var t := String(texts.get(need, ""))
	return t + (" Además, todo tu daño +%d %%." % roundi(power(need)) if power(need) > 0.0 else "")

## Cantidades que activan algo, de menor a mayor.
func steps() -> Array:
	var out := {}
	for d: Dictionary in [bonuses, flag_bonuses]:
		for n: int in d:
			out[n] = true
	var list := out.keys()
	list.sort()
	return list

func def_kind() -> StringName:
	return &"collection"
