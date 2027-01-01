class_name Passerby
extends AnimatableBody3D
## Uno de los que andan por la ciudad: camina a donde le dice CityLife, entra a los locales, charla y se corre si le cerrás el paso.
## No es un Npc: no tiene nombre, rutina ni misiones, y solo existe mientras hay alguien para verlo.

const STRIDE := 1.5 ## metros por ciclo del clip `walk` (tools/arte/personajes/andar.gd)
const NEAR := 1.05
const SEEN := 95.0
## Cuerpo -> mujer.
const BODIES := {&"aldeana": true, &"tabernera_lio": true, &"maga_circulo": true, &"exploradora_nara": true, &"ingeniera_liga": true,
	&"aldeano": false, &"mercader_tobias": false, &"erudito": false, &"herrero_bram": false, &"sacerdote_orden": false}
## Teñidos suaves de la ropa: el mismo vestido no se repite igual en dos personas.
const DYES: Array[Color] = [Color.WHITE, Color(0.72, 0.82, 1.0), Color(1.0, 0.78, 0.7), Color(0.76, 0.92, 0.72), Color(0.66, 0.62, 0.6), Color(1.0, 0.92, 0.7)]

static var _dyed: Dictionary = {}

var body: StringName
var aspect: Dictionary
var face: Rostro
var pace := 1.3
var busy := 0.0 ## segundos que se queda donde está
var look_at_point := Vector3.INF
var resting: StringName = &"idle"
var path := PackedVector3Array()
var inside := false
var _model: Node3D
var _anim: AnimationPlayer
var _shape: CollisionShape3D
var _speed := 0.0
var _neighbors := Vector3.ZERO
var _steer := Vector3.ZERO
var _scan_left := 0.0
var _phase := 0.0
var _step := 0
var _blocked := 0.0
var _aside := 0.0
var _drop := 0.0 ## la malla de navegación va por encima del piso: cuánto bajar para pisarlo
var _look_down := 0.0

func _init(kind: StringName, look: Dictionary, dye: int) -> void:
	body = kind
	aspect = look
	_phase = fposmod(float(get_instance_id() % 997) * 0.618034, 1.0)
	sync_to_physics = false
	collision_layer = 1
	collision_mask = 0
	_shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	_shape.shape = cap
	_shape.position.y = 0.85
	add_child(_shape)
	_model = (load("res://assets/models/chars/%s.tscn" % kind) as PackedScene).instantiate() as Node3D
	add_child(_model)
	_anim = _model.get_node(^"AnimationPlayer")
	face = Rostro.dress_npc(_model, kind, look)
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = SEEN
	for mi: MeshInstance3D in _model.find_children(String(kind), "MeshInstance3D", true, false):
		var key := "%s/%d" % [kind, dye]
		if not _dyed.has(key):
			var m := (mi.get_active_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
			m.albedo_color = DYES[dye]
			_dyed[key] = m
		mi.set_surface_override_material(0, _dyed[key])

func go(route: PackedVector3Array) -> void:
	_neighbors = Vector3.ZERO
	_steer = Vector3.ZERO
	_scan_left = _phase * 0.09
	path = route
	_step = 0
	_blocked = 0.0
	_look_down = 0.0
	look_at_point = Vector3.INF

func arrived() -> bool:
	return _step >= path.size()

func rest(seconds: float, clip: StringName, facing: Vector3) -> void:
	busy = seconds
	resting = clip
	look_at_point = facing

var _pose_left := 0.0

func _physics_process(delta: float) -> void:
	_pose_left = Encuadre.animar(_anim, Encuadre.ve(self, global_position), _pose_left, delta)
	var p := GameSession.player as Node3D
	var gap := p.global_position - global_position if is_instance_valid(p) else Vector3.INF
	_give_way(gap, delta)
	_walk(delta, gap)
	_stand(delta)

func _walk(delta: float, gap: Vector3) -> void:
	while not arrived() and (path[_step] - global_position).slide(Vector3.UP).length() < 0.22:
		_step += 1
	if arrived():
		busy = maxf(0.0, busy - delta)
		_speed = 0.0
		_play(resting)
		if face:
			face.talking = resting == &"talk"
		if look_at_point.is_finite():
			_turn(look_at_point - global_position, delta * 4.0)
		return
	if face:
		face.talking = false
	var to := path[_step] - global_position
	var flat := Vector3(to.x, 0, to.z)
	var dir := flat.normalized()
	if gap.length() < NEAR + 0.4 and dir.dot(Vector3(gap.x, 0, gap.z).normalized()) > 0.4 and _blocked < 2.0: # estás adelante: espera; si no te corrés, da la vuelta
		_blocked = 6.0 if _blocked + delta >= 2.0 else _blocked + delta
		_speed = 0.0
		_play(&"idle")
		_turn(gap, delta * 5.0)
		return
	_blocked = maxf(0.0, _blocked - delta)
	var push := Vector3.ZERO
	if gap.length() < NEAR + 0.3:
		push = (-Vector3(gap.x, 0, gap.z).normalized() * 0.6 + dir.cross(Vector3.UP) * 1.2)
	# El jugador se evalúa cada cuadro. Escalonamos la búsqueda de vecinos.
	_scan_left -= delta
	if _scan_left <= 0.0:
		_scan_left += 0.10 if gap.length_squared() < 225.0 else 0.18
		_neighbors = _separation(dir)
	_steer = _steer.lerp(_neighbors, 1.0 - exp(-14.0 * delta))
	push += _steer
	var go_to := (dir + push.limit_length(0.9)).normalized()
	# Girar los hombros antes de doblar sin recortar la ruta de navegación.
	var heading := go_to
	var target := pace * lerpf(0.22, 1.0, smoothstep(-0.5, 0.8, (-_model.global_basis.z).dot(go_to)))
	if _step == path.size() - 1:
		target *= lerpf(0.32, 1.0, smoothstep(0.22, 1.05, flat.length()))
	elif flat.length_squared() < 0.81:
		var ahead := (path[_step + 1] - path[_step]).slide(Vector3.UP).normalized()
		var anticipation := 1.0 - smoothstep(0.22, 0.9, flat.length())
		target *= 1.0 - 0.38 * anticipation * clampf(1.0 - dir.dot(ahead), 0.0, 1.0)
		heading = go_to.lerp(ahead, 0.42 * anticipation)
	_speed = move_toward(_speed, target, 4.0 * delta)
	var step := minf(_speed * delta, flat.length())
	global_position += go_to * step + Vector3.UP * clampf(to.y / maxf(flat.length(), 0.01), -1.2, 1.2) * step
	_turn(heading, 1.0 - exp(-8.0 * delta))
	_play(&"walk", step / delta / STRIDE * _anim.get_animation(&"walk").length)

func _separation(dir: Vector3) -> Vector3:
	var push := Vector3.ZERO
	for n: Node in get_tree().get_nodes_in_group(&"paseantes") + get_tree().get_nodes_in_group(&"npcs"):
		var away := global_position - (n as Node3D).global_position
		if n == self or absf(away.y) > 1.6:
			continue
		away.y = 0.0
		var d2 := away.length_squared()
		if d2 < NEAR * NEAR and d2 > 0.0001 and (n as Node3D).is_visible_in_tree():
			var d := sqrt(d2)
			push += (away / d + dir.cross(Vector3.UP)) * (1.0 - d / NEAR)
	return push.limit_length(0.9)

## Los pies en el piso de verdad, sea adoquín, escalón o vereda.
func _stand(delta: float) -> void:
	_look_down -= delta
	if _speed > 0.0 or _look_down <= 0.0:
		_look_down = 0.6
		var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.7, global_position + Vector3.DOWN * 1.0, 1, [get_rid()])
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty() and not hit.collider is CharacterBody3D and not hit.collider is AnimatableBody3D:
			_drop = float(hit.position.y) - global_position.y
	# Acompañar el escalón en el mismo paso y suavizar los últimos centímetros.
	var offset := clampf(_model.position.y - _drop, -0.08, 0.08)
	_model.position.y = _drop + move_toward(offset, 0.0, delta * 1.5)

## Cuánto le queda en el aire (para las pruebas).
func hover() -> float:
	return absf(_model.position.y - _drop)

## Parado en una puerta te taparía: si lo tenés encima un rato, se deja atravesar hasta que pases.
func _give_way(gap: Vector3, delta: float) -> void:
	if gap.length() < NEAR:
		_aside += delta
	elif gap.length() > NEAR + 0.6:
		_aside = 0.0
	if _shape.disabled != (_aside > 1.2):
		_shape.disabled = _aside > 1.2

func _turn(dir: Vector3, weight: float) -> void:
	if Vector2(dir.x, dir.z).length_squared() > 0.001:
		_model.rotation.y = rotate_toward(_model.rotation.y, atan2(-dir.x, -dir.z) - global_rotation.y, weight * 0.74)

func _play(clip: StringName, speed := 1.0) -> void:
	if clip in [&"talk", &"idle"]:
		Npc.prepare_speech(_anim)
		var social := &"conversar" if clip == &"talk" else &"escuchar"
		if _anim.has_animation(social):
			clip = social
	if _anim.current_animation != clip:
		ClipMatch.play(_anim, clip, 0.42 if clip in [&"talk", &"escuchar", &"conversar", &"idle"] else 0.24)
		if clip in [&"idle", &"escuchar", &"talk", &"conversar"]:
			_anim.seek(_phase * _anim.current_animation_length)
	if clip != &"walk":
		speed *= lerpf(0.93, 1.07, _phase)
	_anim.speed_scale = speed

func freeze(on: bool) -> void:
	if _anim.active == on:
		_anim.active = not on
		set_physics_process(not on)
		_shape.disabled = on or _aside > 1.2
