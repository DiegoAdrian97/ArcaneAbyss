extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
const PIGMENTOS := {
	"caña":["tela","d2b974",0.92,2.2,1.0],
	"alambre":["hierro","ae4349",0.34,2.1,1.0,0.78],
	"tizne":["hierro","261e23",0.28,1.8,1.0,0.19],
	"greda":["tela","3f5579",0.87,2.3,1.0],
	"esmalte":["cristal","9ae9ff",0.17,1.2,0.66],
	"ocre":["hierro","e09342",0.38,2.7,1.0,0.69],
	"pelo":["pelaje","ded9db",0.91,2.5,1.0],
	"junco":["madera_viga","788747",0.82,2.4,1.0]
}
const LUCES := {"rojo":["ff192a",2.6],"azul":["ffef91",2.1]}
@export var altura := 1.0
@export var pulso := 1.8
@export var partes: Array[Dictionary] = []
@export var paso: Array = []
@export var poses: Array = []

func _pintura(key: String) -> Material:
	return _material(key,LUCES,PIGMENTOS,"nr_")

func _piezas() -> Array:
	var lista := []
	_pz(lista,"raiz","",Vector3.ZERO)
	_pz(lista,"pecho","raiz",Vector3.UP*altura)
	for lado in ["iz","de","testa","cola"]:
		_pz(lista,lado,"pecho",Vector3.ZERO)
	for i in partes.size():
		var p := partes[i]
		_pz(lista,"astro%d" % i,p.padre,p.pos,p.rot,p.forma,p.tam,p.mat)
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
		"attack_a":[1.24,[[0.0,{}],[0.32,poses[0]],[0.51,poses[1]],[1.24,{}]]],
		"attack_b":[1.88,[[0.0,{}],[0.65,poses[2]],[0.93,poses[3]],[1.88,{}]]]
	},"pecho",Vector3(0,0.14,0.15),Vector3(8,36,98))
