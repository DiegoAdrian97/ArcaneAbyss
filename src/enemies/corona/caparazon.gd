extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## La ficha de cada cuerpo incluye la zancada y dos poses por ataque.
const COSTRAS := {
	"roca":["piedra_rustica","402f38",0.87,2.0,1.0],
	"laton":["hierro","e5a349",0.32,2.0,1.0,0.82],
	"negro":["hierro","27232f",0.49,2.5,1.0,0.73],
	"rojo":["revoque","b13a20",0.74,2.5,1.0],
	"marfil":["revoque","eacda3",0.69,3.0,1.0],
	"paño":["tela","762237",0.91,2.5,1.0]
}
const LUZ := {"ascua":["ff5d17",3.2],"gas":["c3fb45",2.3]}
@export var altura := 1.0
@export var pulso := 1.8
@export var partes: Array[Dictionary] = []
@export var paso: Array = []
@export var poses: Array = []

func _pintura(key: String) -> Material:
	return _material(key,LUZ,COSTRAS,"corona_")

func _piezas() -> Array:
	var lista := []
	_pz(lista,"raiz","",Vector3.ZERO)
	_pz(lista,"pecho","raiz",Vector3.UP*altura)
	for lado in ["iz","de","testa","cola"]:
		_pz(lista,lado,"pecho",Vector3.ZERO)
	for i in partes.size():
		var p := partes[i]
		_pz(lista,"costra%d" % i,p.padre,p.pos,p.rot,p.forma,p.tam,p.mat)
	return lista

func _andares() -> Dictionary:
	var ciclos := {}
	for modo: String in ["idle","walk","run"]:
		var fuerza := 0.18 if modo == "idle" else (0.62 if modo == "walk" else 1.0)
		var curvas := []
		for receta: Array in paso:
			var osc := receta.duplicate()
			var indice := 2 if osc[1] is String else 1
			osc[indice] = osc[indice]*fuerza
			curvas.append(osc)
		ciclos[modo] = [pulso/(0.65+fuerza),curvas]
	return ciclos

func _golpes() -> Dictionary:
	var ataques := {}
	for i in 2:
		var anticipo := 0.72 if i else 0.35
		var fin := 1.86 if i else 1.16
		ataques["attack_b" if i else "attack_a"] = [fin,[[0.0,{}],[anticipo,poses[i*2]],
				[anticipo+0.18,poses[i*2+1]],[fin,{}]]]
	return _comunes(ataques,"pecho",Vector3(0,0.2,0.14),Vector3(7,0,94))
