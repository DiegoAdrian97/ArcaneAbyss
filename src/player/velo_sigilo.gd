class_name VeloSigilo
extends Node
## Mientras dura el sigilo, el jugador se ve como un fantasma: manos y armas en primera persona, y el cuerpo entero
## en tercera. Atmosphere lee `cantidad` para nublar apenas la pantalla.

const TRANSPARENCIA := 0.55
const ENTRADA := 5.0 ## 1 / segundos que tarda en aparecer
const SALIDA := 3.5
const REPASO := 0.15 ## por si cambia de arma o de ropa en pleno sigilo

var cantidad := 0.0 ## 0 a la vista, 1 en sigilo
var player: Player
var _repaso := 0.0


static func activo(c: Combatant) -> bool:
	return c != null and not c.dead and c.clock < c.procs.get(&"velo_ninja", 0.0)


func _init(p: Player) -> void:
	player = p


func _process(delta: float) -> void:
	var meta := 1.0 if activo(player.combatant) else 0.0
	if cantidad == 0.0 and meta == 0.0:
		return
	var antes := cantidad
	cantidad = move_toward(cantidad, meta, delta * (ENTRADA if meta > cantidad else SALIDA))
	_repaso -= delta
	if cantidad == antes and _repaso > 0.0:
		return
	_repaso = REPASO
	for raiz: Node in [player.viewmodel, player.body]:
		if raiz == null:
			continue
		for mi: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
			mi.transparency = cantidad * TRANSPARENCIA
