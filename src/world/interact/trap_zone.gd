class_name TrapZone
extends Area3D
## Peligro del escenario contra el jugador: gas, lava, piso que se hunde o pinchos. Siempre avisa.

## [daño por golpe (fracción de vida), intervalo, aviso, elemento, estado]
const KINDS := {
	&"gas": [0.03, 1.0, 0.8, &"fisico", &"envenenado", Color(0.4, 0.8, 0.2, 0.25)],
	&"lava": [0.12, 0.5, 0.0, &"fuego", &"quemado", Color(1.0, 0.35, 0.05, 1.0)],
	&"piso_falso": [0.0, 1.0, 0.6, &"fisico", &"", Color(0.3, 0.26, 0.2, 1.0)],
	&"pinchos": [0.15, 1.6, 0.6, &"fisico", &"sangrado", Color(0.55, 0.55, 0.6, 1.0)],
}

## Altura de los pinchos: asomados, temblando durante el aviso y afuera.
const REST_Y := -0.66
const WARN_Y := -0.52

@export_enum("gas", "lava", "piso_falso", "pinchos") var kind: String = "gas"
@export var size: Vector3 = Vector3(3, 1, 3)
@export var disabled_flag: StringName

var _inside := false
var _time := 0.0
var _visual: MeshInstance3D
var _floor: StaticBody3D
var _spikes: Node3D
var _out := 0.0 ## Segundos que les quedan afuera a los pinchos.

func _ready() -> void:
	collision_layer = 1 << 7
	collision_mask = 1 << 1
	add_child(Props.shape(size, Vector3(0, size.y * 0.5, 0)))
	if kind == "pinchos":
		_build_spikes()
	else:
		_build_box()
	body_entered.connect(func(b: Node3D) -> void:
		if b is Player:
			enter())
	body_exited.connect(func(b: Node3D) -> void:
		if b is Player:
			_inside = false)

func _build_spikes() -> void:
	var fit := Vector3(size.x / 3.2, 1.0, size.z / 3.2)
	var plate := Props.model("trampa_placa", Vector3(3.2, 0.06, 3.2), Color("4f4d4b"))
	plate.scale = fit
	add_child(plate)
	_spikes = Props.model("trampa_pinchos", Vector3(3.0, 0.8, 3.0), Color("3d4046"))
	_spikes.scale = fit
	_spikes.position.y = REST_Y
	add_child(_spikes)
	MaterialLibrary.apply(self)

func _build_box() -> void:
	var color: Color = KINDS[StringName(kind)][5]
	var h := size.y if kind == "gas" else (0.12 if kind != "piso_falso" else 0.2)
	_visual = Props.box(Vector3(size.x, h, size.z), color, Vector3(0, h * 0.5 if kind != "piso_falso" else -h * 0.5, 0),
		2.0 if kind == "lava" else 0.0)
	add_child(_visual)
	if kind == "piso_falso":
		_floor = Props.solid(Vector3(size.x, 0.2, size.z))
		_floor.position.y = -0.2
		add_child(_floor)

func active() -> bool:
	return disabled_flag == &"" or not GameSession.flag(disabled_flag, false)

func enter() -> void:
	if not active():
		return
	_inside = true
	_time = float(KINDS[StringName(kind)][2])
	if _time > 0.0:
		_warn()

func _warn() -> void:
	AudioService.play(&"aviso_area", global_position)
	if _spikes:
		Telegraph.spawn(self, &"line", global_transform * Vector3(0, 0.05, size.z * 0.5), -global_basis.z, size.z, size.x, Color(1.0, 0.2, 0.12), _time)

func _physics_process(delta: float) -> void:
	if _spikes:
		_move_spikes(delta)
	if not _inside or not active():
		return
	var before := _time
	_time -= delta
	var notice := float(KINDS[StringName(kind)][2])
	if _spikes and before > notice and _time <= notice:
		_warn()
	if _time > 0.0:
		return
	_time = float(KINDS[StringName(kind)][1])
	strike()

func _move_spikes(delta: float) -> void:
	_out -= delta
	var goal := REST_Y
	var speed := 1.8
	if _out > 0.0:
		goal = 0.0
		speed = 14.0
	elif _inside and active() and _time <= float(KINDS[&"pinchos"][2]):
		goal = WARN_Y + randf_range(-0.025, 0.025)
	_spikes.position.y = move_toward(_spikes.position.y, goal, speed * delta)

func strike() -> void:
	var info: Array = KINDS[StringName(kind)]
	if kind == "piso_falso":
		_collapse()
		return
	_out = 0.4
	AudioService.play(&"impacto_fuego" if kind == "lava" else &"impacto_metal", global_position)
	hurt(GameSession.player_combatant(), float(info[0]), info[3], info[4])

static func hurt(c: Combatant, fraction: float, element: StringName, status: StringName) -> void:
	if c == null or not c.is_alive():
		return
	var h := HitInfo.make(null, c.max_health() * fraction, element, [&"trampa"])
	h.can_crit = false
	h.blockable = false
	c.receive(h)
	if status != &"":
		c.apply_status(status, 3.0, 4.0, null)

## El piso cede y vuelve a los 4 s.
func _collapse() -> void:
	_inside = false
	_floor.process_mode = Node.PROCESS_MODE_DISABLED
	_visual.visible = false
	AudioService.play(&"romper_urna", global_position)
	get_tree().create_timer(4.0, false).timeout.connect(restore)

func restore() -> void:
	_floor.process_mode = Node.PROCESS_MODE_INHERIT
	_visual.visible = true

## Estallido de una sola vez (cofres trampa): avisa y pega a los `delay` segundos.
static func burst(origin: Node3D, element: StringName, radius: float, delay: float) -> void:
	if not origin.is_inside_tree():
		return
	var at := origin.global_position
	Telegraph.spawn(origin, &"circle", at, Vector3.FORWARD, radius, 0.0, EnemyFx.color(element), delay)
	AudioService.play(&"aviso_area", at)
	origin.get_tree().create_timer(delay, false).timeout.connect(func() -> void:
		var p := GameSession.player
		if is_instance_valid(p) and p.global_position.distance_to(at) <= radius:
			hurt(GameSession.player_combatant(), 0.2, element, &"quemado"))
