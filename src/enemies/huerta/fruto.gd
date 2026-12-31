extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## La carga sube por el tallo. Los órganos laterales se repliegan
## antes de la descarga y el fruto se hincha al iniciar un salto.
const COSECHA := {
	"brote": ["musgo", "5a9a31", 0.8, 3.0, 1.0],
	"calabaza": ["cuero", "e67a21", 0.58, 2.0, 1.0],
	"raiz": ["corteza_muerta", "9e633a", 0.82, 2.0, 1.0],
	"ciruela": ["piel_bicho", "692676", 0.47, 1.8, 1.0],
	"paja": ["paja", "dfb342", 0.8, 2.5, 1.0],
	"nube": ["tela", "ebffff", 0.9, 1.6, 0.86],
	"loza": ["revoque", "e3ecec", 0.24, 2.0, 1.0],
	"cobre": ["bronce", "ce7534", 0.31, 2.4, 1.0, 0.8],
}
const RAYOS := {"luz": ["affff7", 3.5], "jugo": ["fff534", 2.9]}
@export var altura := 0.85
@export var pulso := 2.25
@export var injertos: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key, RAYOS, COSECHA, "huerta_")

func _piezas() -> Array:
	var l := []
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "fruto", "raiz", Vector3.UP*altura)
	_pz(l, "oeste", "fruto", Vector3.ZERO)
	_pz(l, "este", "fruto", Vector3.ZERO)
	for i in injertos.size():
		var p := injertos[i]
		_pz(l, "injerto%d" % i, p.padre, p.pos, p.rot, p.forma, p.tam, p.mat)
	return l

func _andares() -> Dictionary:
	var ciclos := {}
	for nombre: String in ["idle", "walk", "run"]:
		var salto := 0.035 if nombre == "idle" else (0.14 if nombre == "walk" else 0.34)
		ciclos[nombre] = [pulso/(1.0+salto*4), [["fruto", "p", Vector3(0, salto, 0), 0.0, 1],
			["fruto", "e", 0.08, 0.0, 2], ["fruto", Vector3(5, 0, 8), 0.2, 1],
			["oeste", Vector3(14, 8, 12), 0.0, 2], ["este", Vector3(14, 8, 12), 0.5, 2]]]
	return ciclos

func _golpes() -> Dictionary:
	var g := {
		"attack_a": [1.15, [[0.0, {}], [0.34, {"fruto": Vector3(18, 0, -12)}],
			[0.54, {"fruto": Vector3(-27, 0, 9), "p:fruto": Vector3(0, 0.1, -0.31)}], [1.15, {}]]],
		"attack_b": [2.0, [[0.0, {}], [0.79, {"e:fruto": Vector3(1.35, 0.85, 1.35), "oeste": Vector3(0, 0, -33), "este": Vector3(0, 0, 33)}],
			[1.06, {"p:fruto": Vector3(0, 0.47, 0), "e:fruto": Vector3(0.91, 1.27, 0.91)}], [2.0, {}]]]
	}
	return _comunes(g, "fruto", Vector3(0, 0.24, 0), Vector3(-85, 0, 30))
