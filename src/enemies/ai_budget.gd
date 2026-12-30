class_name AiBudget
extends RefCounted
## Tiempo por cuadro que se reparten las decisiones de los enemigos. Si se acaba, los que faltan deciden en el cuadro
## siguiente; el jefe, el que ataca y el que ya esperó demasiado pasan siempre. Con el juego justo, el tope baja.

const MAX_US := 1500.0
const MIN_US := 400.0
## Nadie espera más que esto por su turno, haya o no tiempo.
const LONGEST := 0.4

static var limit := MAX_US
static var spent := 0.0
static var deferred := 0 ## cuántos quedaron para después en este cuadro
static var pressure := 0.0 ## 0 holgado, 1 siempre pasado: las bandas lejanas deciden más espaciado
## Lo que llevaba esperando el más postergado del cuadro anterior: los recién atendidos le ceden el lugar.
static var _oldest := 0.0
static var _behind := 0.0
static var _frame := -1
static var _started := 0


static func _roll(frame: int) -> void:
	if frame == _frame:
		return
	pressure = lerpf(pressure, 1.0 if deferred > 0 else 0.0, 0.05)
	_frame = frame
	_behind = _oldest
	_oldest = 0.0
	spent = 0.0
	deferred = 0
	limit = limit_for(Engine.get_frames_per_second())


## Con 60 cuadros o más, todo; a 30, el mínimo.
static func limit_for(fps: float) -> float:
	return MAX_US if fps <= 1.0 else lerpf(MIN_US, MAX_US, clampf((fps - 30.0) / 30.0, 0.0, 1.0))


## ¿Le toca pensar ahora? `waited`: segundos desde la última vez.
static func grant(urgent: bool, waited: float, frame := Engine.get_physics_frames()) -> bool:
	_roll(frame)
	if urgent or waited >= LONGEST or spent < limit and waited >= _behind * 0.6:
		_started = Time.get_ticks_usec()
		return true
	deferred += 1
	_oldest = maxf(_oldest, waited)
	return false


static func done() -> void:
	spent += Time.get_ticks_usec() - _started


## Cuánto se estira la pausa entre decisiones de una banda.
static func stretch(band: int) -> float:
	return 1.0 if band < 1 else 1.0 + pressure
