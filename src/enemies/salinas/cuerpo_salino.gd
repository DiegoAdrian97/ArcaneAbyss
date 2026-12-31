extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Los depósitos de sal se parten por las juntas. Cada mitad puede abrirse
## para respirar, defender la perla o exponerla al descargar la salmuera.
const COSTRAS := {
	"cal": ["marmol_aguja", "f3f2dc", 0.79, 2.5, 1.0],
	"arcilla": ["revoque", "b44530", 0.77, 2.0, 1.0],
	"azul": ["cristal", "1250ae", 0.23, 1.5, 0.91],
	"nacar": ["colmillo", "f7c3bd", 0.25, 3.0, 1.0, 0.28],
	"plata": ["hierro", "c5dae8", 0.24, 2.1, 1.0, 0.85],
	"musgo": ["piel_bicho", "1f7059", 0.56, 2.0, 1.0],
	"coral": ["piedra_partida", "ea6860", 0.63, 3.0, 1.0],
}
const LAGRIMAS := {"agua": ["30e5fe", 3.0], "sol": ["ffaf3a", 3.0]}
@export var altura_nucleo := 0.8
@export var respiracion := 1.7
@export var piezas: Array[Dictionary] = []

func _pintura(key: String) -> Material:
	return _material(key, LAGRIMAS, COSTRAS, "salinas_")

func _piezas() -> Array:
	var l := []
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "nucleo", "raiz", Vector3.UP*altura_nucleo)
	for lado in ["izq", "der"]:
		_pz(l, lado, "nucleo", Vector3.ZERO)
	for i in piezas.size():
		var p := piezas[i]
		_pz(l, "sal%d" % i, p.padre, p.pos, p.rot, p.forma, p.tam, p.mat)
	return l

func _andares() -> Dictionary:
	var ritmos := {}
	for accion: String in ["idle", "walk", "run"]:
		var r := 1.0 if accion == "idle" else (1.7 if accion == "walk" else 2.4)
		ritmos[accion] = [respiracion/r, [
			["nucleo", "p", Vector3(0.025*r, 0.05*r, 0), 0.0, 2],
			["nucleo", Vector3(2, 5, 1)*r, 0.0, 1],
			["izq", Vector3(4*r, 0, 5*r), 0.25, 1],
			["der", Vector3(4*r, 0, 5*r), 0.75, 1]]]
	return ritmos

func _golpes() -> Dictionary:
	var a := {
		"attack_a": [1.2, [[0.0, {}], [0.38, {"izq": Vector3(12, 24, 8), "der": Vector3(12, -24, -8)}],
			[0.6, {"izq": Vector3(0, -27, 0), "der": Vector3(0, 27, 0), "p:nucleo": Vector3(0, 0, -0.29)}], [1.2, {}]]],
		"attack_b": [1.8, [[0.0, {}], [0.7, {"nucleo": Vector3(25, 0, 0), "p:nucleo": Vector3(0, -0.22, 0)}],
			[1.0, {"p:nucleo": Vector3(0, 0.26, 0), "p:izq": Vector3(-0.25, 0, 0), "p:der": Vector3(0.25, 0, 0)}], [1.8, {}]]]
	}
	return _comunes(a, "nucleo", Vector3(0, 0.19, 0), Vector3(75, 0, 15))
