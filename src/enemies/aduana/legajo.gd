extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Un pliego central y dos solapas articuladas, suspendidos sobre el vacío.
const TINTAS := {
	"lacre":["revoque","982642",0.37,1.7,1.0],
	"papel":["tela","f6e2bf",0.94,3.0,1.0],
	"bronce":["hierro","ba863e",0.29,1.8,1.0,0.84],
	"sombra":["tela","2b173e",0.92,2.4,1.0],
	"tinta":["hierro","193743",0.41,1.6,1.0,0.43],
}
const MARCAS := {"firma":["f786ff",2.1],"luz":["fce26e",2.7]}
@export var alzada := 1.0
@export var vuelo := 1.8
@export var folios: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key,MARCAS,TINTAS,"aduana_")

func _piezas() -> Array:
	var partes := []
	_pz(partes,"raiz","",Vector3.ZERO)
	_pz(partes,"lomo","raiz",Vector3.UP*alzada)
	for lado in ["tapa","dorso"]:
		_pz(partes,lado,"lomo",Vector3.ZERO)
	for i in folios.size():
		var f := folios[i]
		_pz(partes,"folio%d" % i,f.padre,f.pos,f.rot,f.forma,f.tam,f.mat)
	return partes

func _andares() -> Dictionary:
	var ciclos := {}
	for movimiento: String in ["idle","walk","run"]:
		var f := 0.22 if movimiento == "idle" else (0.68 if movimiento == "walk" else 1.0)
		ciclos[movimiento] = [vuelo/(0.7+f),[
			["lomo","p",Vector3(0,0.13,0.1)*f,0.0,2],
			["lomo",Vector3(7,3,0)*f,0.25,2],
			["tapa",Vector3(14,9,18)*f,0.0,1],
			["dorso",Vector3(14,9,-18)*f,0.5,1]]]
	return ciclos

func _golpes() -> Dictionary:
	return _comunes({
		"attack_a":[1.15,[[0.0,{}],[0.32,{"tapa":Vector3(0,-42,0),"dorso":Vector3(0,42,0)}],
			[0.54,{"tapa":Vector3(0,39,0),"dorso":Vector3(0,-39,0),"p:lomo":Vector3(0,0,-0.36)}],[1.15,{}]]],
		"attack_b":[1.75,[[0.0,{}],[0.72,{"p:lomo":Vector3(0,0.59,0),"lomo":Vector3(-32,0,0)}],
			[0.96,{"lomo":Vector3(42,0,0),"e:lomo":Vector3(1.28,0.68,1.28)}],[1.75,{}]]]
	},"lomo",Vector3(0,0,0.32),Vector3(0,52,107))
