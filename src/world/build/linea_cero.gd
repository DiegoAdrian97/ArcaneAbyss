extends Node3D
## El coche de la Línea Cero: de noche pasa por el andén sin frenar y, desde que la parada tiene nombre, espera ahí.

const PUNTA := 27.0 ## hasta dónde se lo ve, a cada lado del andén
const VUELTA := 60.0 ## lo que anda fuera de la vista antes de volver a pasar
const PASO := 4.6

var coche: Node3D
var letras: Node3D ## lo que se pinta en el cartel
var nombres: Node3D ## los diecinueve descartados, si se decidió pintarlos también
var _x := -PUNTA
var _mallas: Array[Node] = []
var _topes: Array[Node] = []


func _ready() -> void:
	_mallas = coche.find_children("*", "MeshInstance3D", true, false)
	_topes = coche.find_children("*", "CollisionShape3D", true, false)
	EventBus.world_flag_changed.connect(_al_marcar)
	_al_marcar(&"parada_aca", null)

func _al_marcar(marca: StringName, _valor: Variant) -> void:
	if marca != &"parada_aca":
		return
	letras.visible = bool(GameSession.flag(&"parada_aca", false))
	nombres.visible = letras.visible and QuestService.check_conditions([{"type": "decision", "id": "pr3_aca", "value": "todos"}])
	for t: CollisionShape3D in _topes: # de paso no atropella a nadie: solo ocupa lugar cuando está parado
		t.set_deferred(&"disabled", not letras.visible)
	if letras.visible:
		_x = 0.0
	_ubicar()

func _process(delta: float) -> void:
	if letras.visible:
		return
	_x = wrapf(_x + PASO * delta, -PUNTA, PUNTA + VUELTA)
	_ubicar()

func _ubicar() -> void:
	coche.visible = letras.visible or (_x < PUNTA and Lantern.is_night(GameSession.world.hour))
	if not coche.visible:
		return
	coche.position.x = _x
	var niebla := clampf((absf(_x) - PUNTA + 7.0) / 7.0, 0.0, 1.0)
	for m: MeshInstance3D in _mallas:
		m.transparency = niebla
