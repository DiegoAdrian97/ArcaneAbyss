extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Cada títere cuelga de una cruceta. Sus dos hilos tiran de piezas
## diferentes según el instrumento, disfraz o mueble que cobró vida.
const TELAS := {
	"terciopelo": ["tela", "931434", 0.86, 2.8, 1.0],
	"marfil": ["colmillo", "f7eac7", 0.5, 2.3, 1.0],
	"laton": ["bronce", "d09739", 0.28, 2.0, 1.0, 0.72],
	"ebano": ["madera_viga", "221a29", 0.43, 3.0, 1.0],
	"lila": ["tela", "633487", 0.6, 2.4, 1.0],
	"velo": ["tela", "ac99d8", 0.7, 1.7, 0.61],
}
const FOCOS := {"ambar": ["ffac54", 2.65], "azul": ["84bcff", 2.8]}
@export var centro_y := 1.0
@export var compas := 1.7
@export var reparto: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key, FOCOS, TELAS, "teatro_")

func _piezas() -> Array:
	var l := []
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "tabla", "raiz", Vector3.UP*centro_y)
	_pz(l, "cruz", "tabla", Vector3(0, 1.18, 0.15), Vector3.ZERO, "caja", [1.13, 0.07, 0.12], "ebano")
	for signo: float in [-1.0, 1.0]:
		var lado := "mano_i" if signo < 0 else "mano_d"
		_pz(l, lado, "tabla", Vector3(signo*0.46, 0, 0.15))
		_pz(l, lado+"_hilo", lado, Vector3(0, 0.58, 0), Vector3.ZERO, "cono", [0.012, 0.012, 1.18, 5], "laton")
	for i in reparto.size():
		var p := reparto[i]
		_pz(l, "figura%d" % i, p.padre, p.pos, p.rot, p.forma, p.tam, p.mat)
	return l

func _andares() -> Dictionary:
	var musica := {}
	for nombre: String in ["idle", "walk", "run"]:
		var ritmo := 1.0 if nombre == "idle" else (1.65 if nombre == "walk" else 2.3)
		musica[nombre] = [compas/ritmo, [["cruz", Vector3(0, 0, 9)*ritmo, 0.0, 1],
			["mano_i", "p", Vector3(0, 0.14*ritmo, 0.12), 0.0, 1],
			["mano_d", "p", Vector3(0, 0.14*ritmo, 0.12), 0.5, 1],
			["tabla", Vector3(3, 10, 5)*ritmo, 0.1, 1], ["tabla", "p", Vector3(0, 0.07, 0), 0.25, 1]]]
	return musica

func _golpes() -> Dictionary:
	var poses := {
		"attack_a": [1.18, [[0.0, {}], [0.3, {"tabla": Vector3(10, 36, 0)}], [0.51, {"p:mano_i": Vector3(0, 0.2, -0.52),
			"tabla": Vector3(-18, -35, 0)}], [1.18, {}]]],
		"attack_b": [1.8, [[0.0, {}], [0.75, {"cruz": Vector3(0, 37, 30), "p:mano_d": Vector3(0, 0.61, 0)}],
			[1.05, {"tabla": Vector3(-32, 0, 0), "p:mano_d": Vector3(0, 0, -0.48)}], [1.8, {}]]]
	}
	return _comunes(poses, "tabla", Vector3(0, 0.24, 0), Vector3(0, 0, -87))
