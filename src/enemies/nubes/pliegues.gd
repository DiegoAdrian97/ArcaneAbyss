extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
const PIGMENTOS := {
	"lino":["tela","faf6ee",0.92,2.2,1.0],
	"zinc":["hierro","87a2aa",0.34,2.1,1.0,0.78],
	"anil":["hierro","172b72",0.28,1.8,1.0,0.19],
	"fresa":["tela","fa4167",0.87,2.3,1.0],
	"burbuja":["cristal","65ffcf",0.17,1.2,0.66],
	"cobre":["hierro","c26833",0.38,2.7,1.0,0.69],
	"lana":["pelaje","f6e0a3",0.91,2.5,1.0],
	"mimbre":["madera_viga","b98137",0.82,2.4,1.0]
}
const LUCES := {"rojo":["ff7444",2.6],"azul":["aaffff",2.1]}
@export var altura := 1.0
@export var pulso := 1.8
@export var partes: Array[Dictionary] = []
@export var paso: Array = []
@export var poses: Array = []

func _pintura(key: String) -> Material:
	return _material(key,LUCES,PIGMENTOS,"ln_")

func _piezas() -> Array:
	var lista := []
	_pz(lista,"raiz","",Vector3.ZERO)
	_pz(lista,"pecho","raiz",Vector3.UP*altura)
	for lado in ["iz","de","testa","cola"]:
		_pz(lista,lado,"pecho",Vector3.ZERO)
	for i in partes.size():
		var p := partes[i]
		_pz(lista,"pliegue%d" % i,p.padre,p.pos,p.rot,p.forma,p.tam,p.mat)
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
