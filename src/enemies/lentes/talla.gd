extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Cuerpos de las copias del Mirador de las Lentes (Cordillera de Cristal). Lo que la Gran Lente miró y quedó adentro:
## un núcleo de cuarzo tallado, una cabeza con su lente y, según la especie, patas de vidrio o nada (flotan).
## Las facetas de cada especie vienen en su escena (`facetas`); las patas y la lente las arma este script.

const VIDRIOS := {
	"cuarzo": ["cristal", "e6f2ff", 0.05, 1.4, 0.7], "humo": ["cristal", "6a6478", 0.1, 1.4, 0.62],
	"aurora": ["cristal", "5fe3b8", 0.05, 1.6, 0.55], "lila": ["cristal", "b58cf0", 0.06, 1.6, 0.6],
	"laton": ["bronce", "c99a4a", 0.25, 2.0, 1.0, 0.85], "marco": ["madera_viga", "2a2420", 0.5, 3.0, 1.0],
	"escarcha": ["hielo", "d8ecf7", 0.2, 2.0, 0.85], "pelo": ["pelaje", "dfe6ea", 0.8, 2.5, 1.0],
	"pluma": ["plumas", "cfd9e0", 0.5, 2.2, 1.0], "tela": ["tela", "8c7a68", 0.85, 3.0, 1.0],
	"piedra": ["piedra_partida", "8f96a0", 0.7, 2.4, 1.0], "hierro": ["hierro", "3a3c42", 0.4, 4.0, 1.0, 0.8],
}
const DESTELLOS := {"luz": ["e8fbff", 3.2], "verde": ["6dffc4", 3.0], "violeta": ["c79bff", 3.0], "ambar": ["ffc46a", 2.6]}

@export var altura := 1.0 ## a cuánto del piso va el núcleo
@export var cabeza := Vector3(0, 0.45, -0.15) ## dónde va la cabeza, desde el núcleo
@export var patas := 0 ## 0 flota; 2, 4 o 6 camina
@export var abre := 0.3 ## qué tan separadas salen las patas
@export var paso := 1.6 ## segundos de un ciclo de quieto
@export var vidrio := "cuarzo" ## material de patas y lente
@export var facetas: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key, DESTELLOS, VIDRIOS, "lentes_")

func _piezas() -> Array:
	var l := []
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "nucleo", "raiz", Vector3.UP * altura)
	_pz(l, "cabeza", "nucleo", cabeza)
	_pz(l, "lente", "cabeza", Vector3(0, 0, -0.16), Vector3(90, 0, 0), "toro", [0.07, 0.11], "laton")
	_pz(l, "pupila", "lente", Vector3.ZERO, Vector3.ZERO, "cono", [0.075, 0.075, 0.02, 12], "luz")
	for i in patas:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var fila := floorf(i / 2.0) - (patas * 0.5 - 1.0) * 0.5 if patas > 2 else 0.0
		var cadera := Vector3(lado * abre, -0.05, fila * abre * 1.4)
		_pz(l, "pata%d" % i, "nucleo", cadera, Vector3(0, 0, lado * 8.0), "cono", [0.025, 0.07, altura, 6], vidrio, Vector3(0, -altura * 0.5, 0))
	for i in facetas.size():
		var f := facetas[i]
		_pz(l, "faceta%d" % i, f.padre, f.pos, f.get("rot", Vector3.ZERO), f.forma, f.tam, f.mat)
	return l

func _andares() -> Dictionary:
	var ciclos := {}
	for nombre: String in ["idle", "walk", "run"]:
		var brio := 0.0 if nombre == "idle" else (1.0 if nombre == "walk" else 1.7)
		var o: Array = [["lente", Vector3(0, 0, 50), 0.0, 1], ["cabeza", Vector3(4, 18, 0), 0.25, 1],
			["nucleo", "p", Vector3(0, 0.05 + 0.04 * brio, 0), 0.0, 2 if brio > 0.0 else 1]]
		if patas == 0: # flota: se inclina hacia donde va y se mece
			o.append(["nucleo", Vector3(-10 * brio, 0, 6), 0.0, 1])
		for i in patas:
			o.append(["pata%d" % i, Vector3(28 * brio + 2, 0, 0), 0.5 * ((i + floori(i / 2.0)) % 2), 1])
		ciclos[nombre] = [paso / (1.0 + brio * 0.9), o]
	return ciclos

func _golpes() -> Dictionary:
	var poses := {
		# De cerca: se echa atrás, la lente se abre y la cabeza va adelante como un golpe de luz.
		"attack_a": [1.1, [[0.0, {}], [0.4, {"nucleo": Vector3(16, 0, 0), "e:lente": Vector3.ONE * 1.3}],
			[0.55, {"nucleo": Vector3(-22, 0, 0), "p:cabeza": Vector3(0, -0.05, -0.3), "e:lente": Vector3.ONE * 1.8}], [1.1, {}]]],
		# Lejos: se para alto, mira al cielo y apunta la lente como quien enfoca.
		"attack_b": [1.7, [[0.0, {}], [0.7, {"p:nucleo": Vector3(0, 0.35, 0), "cabeza": Vector3(-35, 0, 0), "e:lente": Vector3.ONE * 2.0}],
			[1.0, {"p:nucleo": Vector3(0, 0.2, 0), "cabeza": Vector3(10, 0, 0), "e:pupila": Vector3.ONE * 1.6}], [1.7, {}]]],
	}
	return _comunes(poses, "nucleo", Vector3(0, -altura * 0.75, 0), Vector3(0, 0, -78))
