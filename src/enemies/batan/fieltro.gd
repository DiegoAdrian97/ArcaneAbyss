extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Los extremos libres de los tejidos se estiran con la carrera. La fibra
## se aprieta al recibir el impulso, luego suelta de golpe la tensión.
const TINTURAS := {
	"lana": ["pelaje","dfd2b8",0.98,3.0,1.0],
	"pardo": ["pelaje","6f4131",0.93,2.0,1.0],
	"tinte": ["tela","183e99",0.92,2.7,1.0],
	"junco": ["madera_viga","796b2c",0.84,2.0,1.0],
	"carda": ["hierro","acb3b1",0.28,2.2,1.0,0.8],
	"hilo": ["tela","bc4c47",0.81,3.5,1.0],
	"niebla": ["tela","d1ffee",0.95,2.5,0.52],
}
const DESTELLOS := {"verde":["71ffac",2.9],"fuego":["ffb661",2.4]}
@export var nivel := 1.0
@export var tension := 1.8
@export var fibras: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key, DESTELLOS, TINTURAS, "batan_")

func _piezas() -> Array:
	var l := []
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "trama", "raiz", Vector3.UP*nivel)
	for lado in ["cabo_a","cabo_b"]:
		_pz(l, lado, "trama", Vector3.ZERO)
	for i in fibras.size():
		var f := fibras[i]
		_pz(l,"vellon%d" % i,f.padre,f.pos,f.rot,f.forma,f.tam,f.mat)
	return l

func _andares() -> Dictionary:
	var pasos := {}
	for nombre: String in ["idle","walk","run"]:
		var fuerza := 0.25 if nombre == "idle" else (0.7 if nombre == "walk" else 1.0)
		pasos[nombre] = [tension/(fuerza+0.46),[
			["trama","p",Vector3(0.12*fuerza,0.08*fuerza,0),0.0,1],
			["trama",Vector3(3,5,9)*fuerza,0.2,1],
			["cabo_a",Vector3(29,4,8)*fuerza,0.0,2],
			["cabo_b",Vector3(29,4,8)*fuerza,0.5,2]]]
	return pasos

func _golpes() -> Dictionary:
	var g := {
		"attack_a": [1.28,[[0.0,{}],[0.38,{"trama":Vector3(23,0,0)}],
			[0.61,{"trama":Vector3(-31,0,0),"p:cabo_a":Vector3(0,0,-0.34)}],[1.28,{}]]],
		"attack_b": [1.8,[[0.0,{}],[0.71,{"e:trama":Vector3(0.67,1.34,0.67)}],
			[0.98,{"e:trama":Vector3(1.54,0.76,1.12),"p:cabo_a":Vector3(-0.3,0,0),"p:cabo_b":Vector3(0.3,0,0)}],[1.8,{}]]]
	}
	return _comunes(g,"trama",Vector3(0,0.23,0),Vector3(0,0,102))
