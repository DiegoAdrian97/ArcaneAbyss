extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Las piezas del astillero flotan alrededor de un centro de gravedad
## invertido. El vaivén de los costados se invierte cuando se arma el tiro.
const ACABADOS := {
	"casco": ["madera_viga", "582c49", 0.65, 2.0, 1.0],
	"hueso": ["hueso", "f6ddac", 0.63, 3.0, 1.0],
	"remache": ["bronce", "ffbc72", 0.33, 2.5, 1.0, 0.75],
	"alga": ["cuero", "176370", 0.5, 2.0, 1.0],
	"vela": ["tela", "ece2ff", 0.7, 2.0, 0.84],
	"brea": ["obsidiana", "271639", 0.24, 2.5, 1.0, 0.52],
}
const FUEGOS := {"norte": ["64fff4", 3.7], "sur": ["ef6bff", 3.4]}
@export var calado := 1.0
@export var periodo := 2.5
@export var planos: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key, FUEGOS, ACABADOS, "astillero_")

func _piezas() -> Array:
	var lista := []
	_pz(lista, "raiz", "", Vector3.ZERO)
	_pz(lista, "quilla", "raiz", Vector3.UP*calado)
	_pz(lista, "babor", "quilla", Vector3.LEFT*0.18)
	_pz(lista, "estribor", "quilla", Vector3.RIGHT*0.18)
	for i in planos.size():
		var parte := planos[i]
		_pz(lista, "pieza%d" % i, parte.padre, parte.pos, parte.rot, parte.forma, parte.tam, parte.mat)
	return lista

func _andares() -> Dictionary:
	var ciclos := {}
	for modo: String in ["idle", "walk", "run"]:
		var aire := 1.0 if modo == "idle" else (1.6 if modo == "walk" else 2.2)
		ciclos[modo] = [periodo/aire, [
			["quilla", "p", Vector3(0, 0.09, 0), 0.0, 1],
			["quilla", Vector3(3, 7, 4)*aire, 0.25, 1],
			["babor", Vector3(6, 7, 12)*aire, 0.0, 2],
			["estribor", Vector3(-6, 7, 12)*aire, 0.5, 2]]]
	return ciclos

func _golpes() -> Dictionary:
	var giro := 40.0*calado
	var golpes := {
		"attack_a": [1.15, [[0.0, {}], [0.44, {"babor": Vector3(0, 0, -giro), "estribor": Vector3(0, 0, giro)}],
			[0.59, {"p:quilla": Vector3(0, 0, -0.53), "quilla": Vector3(-18, 0, 0)}], [1.15, {}]]],
		"attack_b": [1.9, [[0.0, {}], [0.89, {"p:quilla": Vector3(0, 0.42, 0), "quilla": Vector3(10, giro, 0)}],
			[1.12, {"quilla": Vector3(-14, -giro, 0), "babor": Vector3(0, 0, 50), "estribor": Vector3(0, 0, -50)}], [1.9, {}]]]
	}
	return _comunes(golpes, "quilla", Vector3(0, 0.27, 0), Vector3(0, 0, 88))
