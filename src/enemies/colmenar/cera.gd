extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
const FIBRAS := {
	"cera":["revoque","f5c567",0.58,2.4,1.0],
	"luto":["tela","282030",0.95,2.8,1.0],
	"ala":["cristal","dfebff",0.18,1.3,0.52],
	"musgo":["pelaje","547337",0.92,2.1,1.0],
	"cobre":["hierro","be663d",0.28,2.2,1.0,0.73],
	"rama":["madera_viga","75452a",0.88,1.7,1.0],
	"tul":["tela","e9e3ce",0.91,3.4,0.83],
	"brezo":["tela","aa4579",0.91,2.4,1.0]
}
const NECTAR := {"miel":["ffa81f",2.3],"luna":["9ff9ff",2.1]}
@export var altura := 1.0
@export var pulso := 1.8
@export var partes: Array[Dictionary] = []
@export var paso: Array = []
@export var poses: Array = []

func _pintura(key: String) -> Material:
	return _material(key,NECTAR,FIBRAS,"colmenar_")

func _piezas() -> Array:
	var lista := []
	_pz(lista,"raiz","",Vector3.ZERO)
	_pz(lista,"pecho","raiz",Vector3.UP*altura)
	for lado in ["iz","de","testa","cola"]:
		_pz(lista,lado,"pecho",Vector3.ZERO)
	for i in partes.size():
		var p := partes[i]
		_pz(lista,"celda%d" % i,p.padre,p.pos,p.rot,p.forma,p.tam,p.mat)
	return lista

func _andares() -> Dictionary:
	var ciclos := {}
	for marcha: String in ["idle","walk","run"]:
		var empuje := 0.24 if marcha == "idle" else (0.74 if marcha == "walk" else 1.0)
		var curvas := []
		for curva: Array in paso:
			var osc := curva.duplicate()
			var i := 2 if curva[1] is String else 1
			osc[i] = curva[i]*empuje
			curvas.append(osc)
		ciclos[marcha] = [pulso/(0.8+empuje),curvas]
	return ciclos

func _golpes() -> Dictionary:
	var a := {
		"attack_a":[1.17,[[0.0,{}],[0.29,poses[0]],[0.5,poses[1]],[1.17,{}]]],
		"attack_b":[1.74,[[0.0,{}],[0.66,poses[2]],[0.93,poses[3]],[1.74,{}]]]
	}
	return _comunes(a,"pecho",Vector3(0,0.18,0.07),Vector3(45,0,86))
