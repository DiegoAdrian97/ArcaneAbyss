class_name Encuadre
extends RefCounted
## Descarte por cámara (frustum culling) para lo que el motor no resuelve solo: Godot ya no dibuja lo que queda
## fuera del cuadro, pero sigue animando los esqueletos.
## Medido: partir ríos y acantilados en pedazos más chicos no conviene (2 % menos triángulos, el doble de dibujos).

const RADIO := 8.0 ## deja lugar al cuerpo y a su sombra larga
const POSE := 0.2 ## segundos entre poses de alguien que no se ve

static var _cuadro := -1
static var _vista: Viewport
static var _planos: Array[Plane] = []


## ¿La esfera toca lo que ve la cámara? Sin cámara, sí.
static func ve(nodo: Node3D, at: Vector3, radio := RADIO) -> bool:
	var cuadro := Engine.get_process_frames()
	var vista := nodo.get_viewport()
	if cuadro != _cuadro or vista != _vista:
		_cuadro = cuadro
		_vista = vista
		var cam := vista.get_camera_3d()
		_planos = cam.get_frustum() if cam != null else ([] as Array[Plane])
	return toca(_planos, at, radio)


static func toca(planos: Array[Plane], at: Vector3, radio: float) -> bool:
	for p in planos:
		if p.distance_to(at) > radio:
			return false
	return true


## Llamar una vez por cuadro de física. A la vista anima el motor; fuera, una pose cada POSE. Devuelve lo acumulado.
static func animar(anim: AnimationPlayer, visto: bool, pendiente: float, delta: float) -> float:
	var manual := anim.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if visto:
		if manual:
			anim.advance(pendiente)
			anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
		return 0.0
	if not manual:
		anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	pendiente += delta
	if pendiente >= POSE:
		anim.advance(pendiente)
		return 0.0
	return pendiente
