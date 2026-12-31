extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Autómatas del pozo. El escape de la derecha se adelanta al izquierdo.
const ESMALTES := {
	"cobre":["hierro","bb6931",0.36,2.0,1.0,0.73],
	"oro":["hierro","ffd36a",0.24,2.0,1.0,0.86],
	"barro":["revoque","973728",0.89,2.4,1.0],
	"lona":["tela","205f72",0.91,2.1,1.0],
	"ala":["cristal","9fe5ff",0.12,1.4,0.58],
}
const LUCES := {"gota":["44ffed",2.4],"sol":["ffad33",3.0]}
@export var eje := 1.0
@export var periodo := 2.0
@export var engranes: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key,LUCES,ESMALTES,"pozo_")

func _piezas() -> Array:
	var piezas := []
	_pz(piezas,"raiz","",Vector3.ZERO)
	_pz(piezas,"volante","raiz",Vector3.UP*eje)
	for lado in ["tic","tac"]:
		_pz(piezas,lado,"volante",Vector3.ZERO)
	for i in engranes.size():
		var p := engranes[i]
		_pz(piezas,"pieza%d" % i,p.padre,p.pos,p.rot,p.forma,p.tam,p.mat)
	return piezas

func _andares() -> Dictionary:
	var ciclos := {}
	for marcha: String in ["idle","walk","run"]:
		var f := 0.32 if marcha == "idle" else (0.74 if marcha == "walk" else 1.0)
		ciclos[marcha] = [periodo/(0.6+f),[
			["volante",Vector3(0,13,3)*f,0.0,1],
			["volante","p",Vector3(0,0.13,-0.08)*f,0.25,2],
			["tic",Vector3(9,0,17)*f,0.46,3],
			["tac",Vector3(-9,0,17)*f,0.12,3]]]
	return ciclos

func _golpes() -> Dictionary:
	return _comunes({
		"attack_a":[1.25,[[0.0,{}],[0.46,{"volante":Vector3(-17,52,0)}],
			[0.58,{"volante":Vector3(21,-38,0),"p:tic":Vector3(0,0,-0.52)}],[1.25,{}]]],
		"attack_b":[1.9,[[0.0,{}],[0.84,{"tic":Vector3(0,0,-90),"tac":Vector3(0,0,90)}],
			[1.12,{"volante":Vector3(0,0,126)}],[1.9,{}]]]
	},"volante",Vector3(0,0.28,0),Vector3(88,0,7))
