class_name PlayerCamera
extends Node3D
## Cámara de primera persona: interpolada por frame, con FOV, balanceo, retroceso, sacudida y hit-stop.

const BOB_Y := 0.028
const BOB_X := 0.018
const SPRING := 190.0
const DAMP := 20.0
const HITSTOP_SCALE := 0.08

## Reducción de FOV al apuntar (grados), la fija CombatController.
var aim_zoom := 0.0
var third_person := false
var _reach := 0.0
var _probe := SphereShape3D.new()

var _prev := Vector3.ZERO
var _curr := Vector3.ZERO
var _step_offset := 0.0
var _level := 0.0
var _dip := 0.0
var _dip_vel := 0.0
var _recoil := Vector2.ZERO
var _recoil_vel := Vector2.ZERO
var _trauma := 0.0
var _trauma_decay := 2.0
var _fov_kick := 0.0
var _fov_extra := 0.0
var _roll := 0.0
var _bob := 0.0
var _time := 0.0
var _noise := FastNoiseLite.new()
var _stopping := false

@onready var player: Player = get_parent() as Player
@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 10
	_noise.frequency = 1.0
	camera.current = true
	snap.call_deferred()
	EventBus.screen_shake.connect(_on_shake)
	EventBus.hit_stop.connect(_on_hit_stop)
	player.landed.connect(func(speed: float) -> void: _dip_vel -= clampf(speed * 0.09, 0.2, 1.6))
	player.dodged.connect(func() -> void: _fov_kick = 9.0)

func _exit_tree() -> void:
	if _stopping:
		Engine.time_scale = 1.0

func snap() -> void:
	_curr = player.global_position
	_prev = _curr
	_step_offset = 0.0

func on_step(rise: float) -> void:
	_step_offset -= rise
	_curr.y += rise

## Dónde está el cuerpo en este cuadro, entre un paso de física y el siguiente.
func body_position() -> Vector3:
	return _prev.lerp(_curr, Engine.get_physics_interpolation_fraction()) + Vector3.UP * _step_offset

func add_recoil(pitch_deg: float, yaw_deg: float = 0.0) -> void:
	_recoil_vel += Vector2(yaw_deg, pitch_deg) * 0.3

func _physics_process(delta: float) -> void:
	_prev = _curr
	_curr = player.global_position
	# Al galope cada piedra del terreno sería un golpe: el alto se sigue con un resorte corto, y animal y ojos van juntos.
	if player.riding.active() and not player.riding.flying and player.is_on_floor():
		_level = clampf(lerpf(_level, _curr.y, 1.0 - exp(-14.0 * delta)), _curr.y - 0.3, _curr.y + 0.12)
	else:
		_level = lerpf(_level, _curr.y, 1.0 - exp(-30.0 * delta)) if absf(_level - _curr.y) < 0.3 else _curr.y
	if player.riding.active() and not player.riding.flying:
		_curr.y = _level
	if _prev.distance_squared_to(_curr) > 4.0:
		_prev = _curr

func _process(delta: float) -> void:
	_time += delta
	_step_offset = move_toward(_step_offset, 0.0, delta * maxf(2.0, absf(_step_offset) * 14.0))
	# En pasos cortos: con un tirón largo el resorte se dispara y la cámara sale volando.
	var left := minf(delta, 0.3)
	while left > 0.0:
		var d := minf(left, 0.02)
		left -= d
		_dip_vel += (-_dip * 140.0 - _dip_vel * 16.0) * d
		_dip += _dip_vel * d
		_recoil_vel += (-_recoil * SPRING - _recoil_vel * DAMP) * d
		_recoil += _recoil_vel * d
	_fov_kick = move_toward(_fov_kick, 0.0, delta * 30.0)

	var local_vel := Basis(Vector3.UP, -player.look_yaw) * player.velocity
	var moving := player.is_on_floor() and player.dodge_left <= 0.0
	var amount := clampf(Vector2(local_vel.x, local_vel.z).length() / Player.WALK, 0.0, 1.4) if moving else 0.0
	if player.riding.active():
		amount = 0.0 # montado mueve el lomo, no los pasos
	_bob = lerpf(_bob, amount, 1.0 - exp(-10.0 * delta))
	var phase := player.stride * PI
	_roll = lerpf(_roll, -local_vel.x / Player.SPRINT * deg_to_rad(1.6) if not player.riding.active() else player.riding.bank() * 0.45, 1.0 - exp(-8.0 * delta))

	var shake_scale: float = SettingsService.get_value(&"accessibility", &"shake")
	_trauma = maxf(0.0, _trauma - _trauma_decay * delta)
	var s := _trauma * _trauma * shake_scale
	var shake := Vector3(_noise.get_noise_2d(_time * 25.0, 0.0), _noise.get_noise_2d(_time * 25.0, 40.0),
		_noise.get_noise_2d(_time * 25.0, 80.0)) * s * 0.11

	var eye := player.riding.eye_height() if not player.dead else 0.35
	_fov_extra = lerpf(_fov_extra, (0.0 if not player.sprinting else (3.0 if player.riding.active() and not player.riding.flying else 6.0)) - aim_zoom, 1.0 - exp(-9.0 * delta))
	var pos := _prev.lerp(_curr, Engine.get_physics_interpolation_fraction())
	var basis_now := Basis.from_euler(Vector3(
		player.look_pitch + deg_to_rad(_recoil.y) + shake.x,
		player.look_yaw + deg_to_rad(_recoil.x) + shake.y,
		_roll + shake.z + (0.5 if player.dead else 0.0)))
	var bob := basis_now.x * sin(phase) * BOB_X * _bob + Vector3.UP * (absf(cos(phase)) - 0.6) * BOB_Y * _bob
	pos.y += _step_offset + _dip * 0.35 + player.riding.dip()
	var target_eye := lerpf(position.y - pos.y, eye, 1.0 - exp(-4.0 * delta)) if player.dead else eye
	global_transform = Transform3D(basis_now, pos + Vector3.UP * target_eye + bob)
	camera.fov = clampf(float(SettingsService.get_value(&"video", &"fov")) + _fov_extra + _fov_kick, 30.0, 120.0)
	_update_view(delta)
	player.place_body(delta)

# El origen de los ataques sigue en los ojos, incluso cuando la cámara retrocede.
func _update_view(delta: float) -> void:
	var offset := Vector3.ZERO
	if third_person and not player.dead:
		var mounted := player.riding.active()
		var length := 6.6 if mounted else (2.6 if aim_zoom > 0.0 else 4.0)
		var arm := Vector3(0.0, 1.1 if mounted else 0.48, length)
		var query := PhysicsShapeQueryParameters3D.new()
		_probe.radius = 0.22
		query.shape = _probe
		query.collision_mask = 1
		query.exclude = [player.get_rid()]
		query.transform = Transform3D(Basis.IDENTITY, global_position)
		query.motion = global_basis * arm
		var space := get_world_3d().direct_space_state
		var limit := space.cast_motion(query)[0] * arm.length()
		_reach = minf(limit, lerpf(_reach, arm.length(), 1.0 - exp(-10.0 * delta)))
		if _reach > (0.85 if player.body.first_person else 0.68):
			offset = arm.normalized() * _reach
	else:
		_reach = 0.0
	camera.transform = Transform3D(Basis.IDENTITY, offset)
	if offset != Vector3.ZERO:
		var eye := player.eye_position()
		var end := eye + player.aim_dir() * 100.0
		var ray := PhysicsRayQueryParameters3D.create(eye, end, 1 | CombatController.MASK_TARGETS, [player.get_rid()])
		ray.collide_with_areas = true
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		var target: Vector3 = hit.get("position", end)
		camera.basis = Basis.looking_at(to_local(target) - offset, Vector3.UP)
	var close := offset == Vector3.ZERO
	if player.body.first_person != close:
		player.body.first_person = close
		player.viewmodel.visible = close and not player.dead and not player.riding.active()

func _on_shake(strength: float, seconds: float) -> void:
	_trauma = clampf(maxf(_trauma, strength), 0.0, 1.0)
	_trauma_decay = _trauma / maxf(seconds, 0.05)

func _on_hit_stop(ms: int) -> void:
	# null = ajuste todavía inexistente en SettingsService.
	if _stopping or SettingsService.get_value(&"accessibility", &"hit_stop") == false:
		return
	_stopping = true
	Engine.time_scale = HITSTOP_SCALE
	await get_tree().create_timer(ms / 1000.0, true, false, true).timeout
	Engine.time_scale = 1.0
	_stopping = false
