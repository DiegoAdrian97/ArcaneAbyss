extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
const PIGMENTOS := {
	"papel":["tela","efdeb9",0.92,2.2,1.0],
	"plomo":["hierro","536478",0.34,2.1,1.0,0.78],
	"tinta":["hierro","151933",0.28,1.8,1.0,0.19],
	"carmesi":["tela","9e2739",0.87,2.3,1.0],
	"lente":["cristal","8fdaf7",0.17,1.2,0.66],
	"cobre":["hierro","d38e41",0.38,2.7,1.0,0.69],
	"pelo":["pelaje","786966",0.91,2.5,1.0],
	"tabla":["madera_viga","613329",0.82,2.4,1.0]
}
const BRILLO_IR := {"rojo":["ff4448",2.6],"azul":["85eaff",2.1]}
@export var altura := 1.0
@export var pulso := 1.8
@export var partes: Array[Dictionary] = []
@export var paso: Array = []
@export var poses: Array = []

func _pintura(key: String) -> Material:
	return _material(key,BRILLO_IR,PIGMENTOS,"imprenta_")

func _piezas() -> Array:
	var lista := []
	_pz(lista,"raiz","",Vector3.ZERO)
	_pz(lista,"pecho","raiz",Vector3.UP*altura)
	for lado in ["iz","de","testa","cola"]:
		_pz(lista,lado,"pecho",Vector3.ZERO)
	for i in partes.size():
		var p := partes[i]
		_pz(lista,"tipo%d" % i,p.padre,p.pos,p.rot,p.forma,p.tam,p.mat)
	return lista

func _andares() -> Dictionary:
	var resultado := {}
	for marcha: String in ["idle","walk","run"]:
		var impulso := 0.21 if marcha == "idle" else (0.68 if marcha == "walk" else 1.0)
		var pistas := []
		for receta: Array in paso:
			var pista := receta.duplicate()
			var idx := 2 if receta[1] is String else 1
			pista[idx] = receta[idx]*impulso
			pistas.append(pista)
		resultado[marcha] = [pulso/(impulso+0.74),pistas]
	return resultado

func _golpes() -> Dictionary:
	return _comunes({
		"attack_a":[1.24,[[0.0,{}],[0.37,poses[0]],[0.54,poses[1]],[1.24,{}]]],
		"attack_b":[1.81,[[0.0,{}],[0.71,poses[2]],[0.96,poses[3]],[1.81,{}]]]
	},"pecho",Vector3(0,0.14,0.15),Vector3(8,36,98))
