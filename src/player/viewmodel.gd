class_name Viewmodel
extends Node3D
## Manos y armas: clips horneados en Blender (ViewmodelClips) y, donde no hay, las tablas de ViewmodelPoses;
## arriba se suman por código balanceo, inercia, carrera, pared y golpes. Solo presentación.

const ARMS_GLB := "res://assets/models/fp/brazos.glb"
const WEAPONS_GLB := "res://assets/models/armas/%s.glb"
const BLEND := 0.07
const BLEND_MAX := 0.12
const INSPECT_AFTER := 3.0 ## segundos en calma para mirar el arma
const IMPACT_TIME := 0.28
const SHEATHE_AFTER := 10.0 ## segundos en calma (más los 5 de alerta) para guardar solo
const WALL_FAR := 1.0 ## desde acá el arma empieza a replegarse
const BRACE := 0.45
const SPENT := 1.3
## Corriendo, cada clase lleva los brazos a su modo: [corrimiento (x hacia afuera), grados, bombeo, balanceo de cámara].
const CARRERA := {
	"Guerrero": [Vector3(0.0, -0.03, 0.02), Vector3(18, 0, 10), 1.6, 1.35],
	"Asesino": [Vector3(-0.04, -0.09, 0.08), Vector3(-38, 0, 12), 0.55, 0.7],
	"Ninja": [Vector3(0.11, -0.12, 0.17), Vector3(-62, -22, -14), 0.12, 0.4],
	"Arcano": [Vector3(0.02, 0.03, 0.02), Vector3(24, 0, -6), 0.45, 0.8],
	"Mentalista": [Vector3(0.05, 0.04, 0.05), Vector3(8, 14, -20), 0.2, 0.45],
	"Druida": [Vector3(0.05, -0.07, -0.04), Vector3(-22, 0, 28), 1.9, 1.55],
}
const SIN_CARRERA := [Vector3.ZERO, Vector3(10, 0, 0), 1.0, 1.0]
const HOLD_AT := 0.5 ## Punto de un gesto de lanzar donde la mano está extendida.
const LISTO := 0.16 ## Instante de un gesto de técnica horneado en el que la mano ya está preparada.
const BUCLE_LENTO := 3.0 ## Las cargas se hornean con pocos cuadros: el bucle se estira.
const WRIST_LIMIT := deg_to_rad(18.0) ## Ángulo máximo entre el antebrazo y la mano.
const WRIST_SOFT := deg_to_rad(40.0) ## Cuánto tarda en llegar a ese máximo.
## Cuánto se acomoda la mano sobre el mango antes de mover el antebrazo: con un arma, y vacía (el gesto manda).
const GRIP_TILT := deg_to_rad(55.0)
const OPEN_TILT := deg_to_rad(26.0)
const GRIP_ROLL := deg_to_rad(35.0)
## El brazo se arma desde el hombro: posición (derecho), largo del brazo y del antebrazo, en espacio de cámara.
const SHOULDER := Vector3(0.21, -0.30, 0.06)
const UPPER_ARM := 0.31
const FOREARM := 0.29
const WRIST_AT := Vector3(0.022, -0.006, 0.076) ## muñeca respecto de la palma (derecha)
## Ajuste de ejes mano (tabla) -> hueso `mano` del GLB (Y a lo largo de los dedos).
const BONE_BASIS := Basis(Vector3(0, 1, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0))

class Arm:
	var side: float
	var key: String
	var hand: Node3D
	var forearm: Node3D
	var joints: Array
	var weapon: Node3D
	var clip: StringName = &""
	var keys: Array
	var t := 0.0
	var duration := 1.0
	var hold := 0.0 ## Con valor, el clip se queda en ese instante hasta que lo suelten.
	var blend := 1.0
	var transition := BLEND
	var from_pos := Vector3.ZERO
	var from_rot := Quaternion.IDENTITY
	var pos := Vector3.ZERO
	var rot := Quaternion.IDENTITY
	var fingers: StringName = &"relajada"
	var lib: StringName = &"" ## clip horneado que se está reproduciendo
	var held := 0.0 ## segundos sosteniendo la última pose (bucle)
	var bones := {} ## dedos del clip horneado: {hueso: Quaternion}
	var contact := 0.0 ## gesto de técnica: cuándo tiene que pegar (0 = clip sin reubicar)
	var from_t := 0.0 ## gesto de técnica: desde dónde arranca si venía cargando
	var amp := 1.0 ## maestría y especialización
	var vel := 1.0
	var shoulder := Vector3.ZERO
	var pole := Vector3.DOWN ## hacia dónde sale el codo
	var from_shoulder := Vector3.ZERO
	var from_pole := Vector3.DOWN
	var grip := Basis.IDENTITY ## orientación de la mano; la del arma es `hand`
	var wrist := Transform3D.IDENTITY ## la muñeca en el mundo, con esa orientación

var arms: Array[Arm] = []
var _kind: StringName = &""
var _shield := false
var _greatsword := false
var _wand_alt := false
var _chain := 0 ## alterna las variantes de un ataque a distancia
var _family: StringName = &"manos"
var _impact := 1.0 ## 0..1: sacudida de la guardia al recibir
var _inspected := false
var _variante: Dictionary[StringName, bool] = {}
var _rig := Node3D.new()
var _prop: Node3D
var _nocked: Node3D
var _sway := Vector2.ZERO
var _sway_vel := Vector2.ZERO
var _class := ""
var _heft := 1.0 ## peso del arma equipada
var _ready_up := 0.0 ## 0 = manos vacías fuera de cuadro
var _alert := 0.0
var _freeze := 0.0 ## pausa de impacto: solo se frena la animación
var _kick := Vector3.ZERO
var _kick_vel := Vector3.ZERO
var _swap := 0.0
var _spark: MeshInstance3D
var _last_look := Vector2.ZERO
var _sprint := 0.0
var _air := 0.0
var _dip := 0.0
var _flinch := 0.0
var _inertia := Vector3.ZERO
var _bob := 0.0
var _impact_velocity := 0.0
var _weight_shift := Vector2.ZERO
var _time := 0.0
var _trail: Trail3D
var _anclas := {}
var sheathed := false ## armas guardadas: a la vista quedan las manos vacías
var _sheath_left := 0.0 ## mientras baja el arma para guardarla
var _calm := 0.0
var _wall := 0.0 ## 0..1: cuánto se repliega el arma contra una pared
var _wall_goal := 0.0
var _brace := 0.0 ## aguantando un golpe fuerte en el bloqueo
var _spent := 0.0 ## recuperándose de un poder fuerte
var _spent_in := 0.0
var _skeleton: Skeleton3D
## Palma izquierda en el mundo: SpellCaster pone ahí el destello del conjuro.
var _mouth := Node3D.new()
## pose -> {índice de hueso: Quaternion}, leído de las animaciones de 1 cuadro del GLB.
var _finger_poses: Dictionary[StringName, Dictionary] = {}

@onready var player: Player = get_parent() as Player

func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 11
	add_child(_rig)
	for side: float in [1.0, -1.0]:
		var arm := Arm.new()
		arm.side = side
		arm.key = "r" if side > 0.0 else "l"
		var built := ViewmodelMeshes.hand(side)
		arm.hand = built[0]
		arm.joints = built[1]
		arm.shoulder = SHOULDER * Vector3(side, 1.0, 1.0)
		arm.pole = _default_pole(side)
		arm.forearm = ViewmodelMeshes.forearm()
		_rig.add_child(arm.hand)
		_rig.add_child(arm.forearm)
		arms.append(arm)
	_load_arms_glb()
	_build_trail()
	_mouth.name = "boca_conjuro"
	_attach_mouth.call_deferred()
	player.landed.connect(_on_landed)
	player.vaulted.connect(func() -> void: gesture_clip(&"vault", 0.45))
	player.skidded.connect(func(side: float) -> void: _kick_vel += Vector3(side * 0.9, -0.35, 0.3))
	refresh_weapons()
	for arm in arms:
		var base := _base(arm)
		arm.pos = base[0]
		arm.rot = Quaternion.from_euler(base[1] * (PI / 180.0))

# --- API ---

func _attach_mouth() -> void:
	if is_inside_tree() and is_instance_valid(_mouth) and not _mouth.get_parent():
		player.add_child(_mouth)

func _exit_tree() -> void:
	if is_instance_valid(_mouth) and not _mouth.get_parent():
		_mouth.free()

func play(clip: StringName, duration: float) -> void:
	_calm = 0.0
	var charged := arms.any(func(a: Arm) -> bool: return (a.clip == &"staff_charge" or a.clip == &"bow_draw") and a.t >= 0.99)
	if clip == &"ultimate":
		exert(duration)
	if clip == &"slash_2" and arms[1].weapon and not _shield and _kind == &"espada":
		clip = &"dual_cut"
	if clip == &"wand_flick":
		_wand_alt = not _wand_alt
		clip = &"wand_flick_b" if _wand_alt else &"wand_flick_a"
	elif _shield and clip in [&"guard", &"parry"]:
		clip = StringName(clip + "_shield")
	elif _kind == &"":
		clip = ViewmodelPoses.A_MANO.get(clip, clip)
	if clip.begins_with("cast_") and not ViewmodelPoses.gestures.has(clip):
		_variante[clip] = not _variante.get(clip, true)
	var data := _data(clip)
	var lib := _resolve(_lib_name(clip, charged), data)
	for arm in arms:
		var takes := data.has(arm.key) if lib == &"" else ViewmodelClips.takes(lib, arm.key) and (not data.has("lib") or data.has(arm.key))
		# Sosteniendo un rayo, ese brazo solo se mueve si el clip lo pide de verdad; pegando, no lo suelta.
		if takes and not (arm.hold > 0.0 and (clip.begins_with("punch_") or not data.has(arm.key))):
			_start(arm, clip, duration, lib)
		elif arm.clip != &"" and arm.hold <= 0.0: # la espada no baja la mano que sostiene un rayo
			_start(arm, &"", 1.0)
	_show_prop(clip == &"drink")
	if _nocked:
		_nocked.visible = clip == &"bow_draw"

## Gesto de acción (recoger, abrir, apoyarse): no pisa un golpe ni un conjuro en curso.
func gesture_clip(clip: StringName, duration: float) -> void:
	if busy():
		return
	play(clip, duration)

## Mirar el arma no cuenta: cualquier gesto o golpe lo corta.
func busy() -> bool:
	return arms.any(func(a: Arm) -> bool: return a.clip != &"" and a.clip != &"inspect")

## Familia de animaciones según lo que hay en las manos.
func family() -> StringName:
	return &"manos" if sheathed else _family

## El clip horneado: el de la técnica si lo tiene, si no el de la familia o el común.
func _resolve(clip: StringName, data: Dictionary) -> StringName:
	var own: StringName = data.get("lib", &"")
	return own if own != &"" and ViewmodelClips.has(own) else ViewmodelClips.resolve(family(), clip)

## Qué clip de la biblioteca toca: los ataques a distancia se encadenan, y a carga plena sale el pesado.
func _lib_name(clip: StringName, charged: bool) -> StringName:
	var chain: Array = []
	var heavy: StringName = &""
	if clip == &"ultimate" and player.caster: # cada clase desata cada definitiva a su modo
		var own := StringName("ult_%s_%s" % [_class.left(3).to_lower(), player.caster.current_ultimate()])
		return own if ViewmodelClips.has(own) else clip
	# Soltar una carga de elemento: cada familia de arma la lanza con la suya.
	if clip.begins_with("cast_") and not ViewmodelPoses.gestures.has(clip) \
			and arms.any(func(a: Arm) -> bool: return a.clip.begins_with("spell_charge_")) \
			and ViewmodelClips.has(StringName("%s__spell_release" % family())):
		return &"spell_release"
	if clip == &"staff_cast" and _family == &"baston":
		chain = [&"staff_cast", &"staff_cast_2", &"staff_cast_3"]
		heavy = &"staff_cast_pesado"
	elif clip.begins_with("wand_flick") and _family == &"varita":
		chain = [&"wand_flick_a", &"wand_flick_b", &"wand_flick_c"]
		heavy = &"staff_cast"
	elif clip == &"bow_release":
		chain = [&"bow_release", &"bow_release_2", &"bow_release_3"]
		heavy = &"bow_release_pesado"
	elif _variante.get(clip, false) and ViewmodelClips.has(StringName(clip + "__b")):
		return StringName(clip + "__b")
	if chain.is_empty():
		return clip
	if charged:
		return heavy
	_chain += 1
	return chain[_chain % chain.size()]

## Frena la animación `ms` al conectar; el juego sigue igual.
func hit_stop(ms: int) -> void:
	_freeze = maxf(_freeze, clampi(ms, 40, 90) / 1000.0)
	_kick_vel.z += 0.7 * _heft

## Arma contra arma o escudo: rebote seco.
func clash(strength := 1.0) -> void:
	_kick_vel += Vector3(1.1, -0.35, 1.5) * strength
	_shake_guard()
	if strength >= 1.2: # golpe fuerte contra la guardia: los brazos ceden y hay que rearmarse
		_brace = BRACE
	_freeze = maxf(_freeze, 0.06)

## `local` es la dirección del golpe en espacio del jugador (+z = venía de frente).
func hit_from(local: Vector3, strength: float) -> void:
	_alert = 5.0
	draw()
	_shake_guard()
	for arm in arms:
		if arm.clip == &"inspect":
			_start(arm, &"", 1.0)
	_kick_vel += Vector3(local.x * 2.0, -0.6, local.z * 1.4) * strength

func _shake_guard() -> void:
	if arms.any(func(a: Arm) -> bool: return a.clip.begins_with("guard")):
		_impact = 0.0

## Tecla de guardar: baja el arma, la cuelga en el cuerpo y deja las manos libres; otra vez, la saca.
func toggle_sheath() -> void:
	if sheathed:
		draw()
	else:
		sheathe()

func sheathe() -> void:
	if sheathed or _sheath_left > 0.0 or busy() or (arms[0].weapon == null and arms[1].weapon == null):
		return
	play(&"unequip", 0.3)
	_sheath_left = 0.3

func draw() -> void:
	_calm = 0.0
	if not sheathed and _sheath_left <= 0.0:
		return
	sheathed = false
	_sheath_left = 0.0
	player.body.sheathed = false
	_show_weapons(true)
	play(&"equip", 0.3)
	AudioService.play(&"ui_equipar", null, 0.08, -6.0)

func _show_weapons(on: bool) -> void:
	for arm in arms:
		if arm.weapon:
			arm.weapon.visible = on

## Un poder fuerte deja sin aire: los brazos caen, la vista se hunde y el cuerpo se dobla un momento.
func exert(after := 0.0) -> void:
	_spent_in = after
	_spent = SPENT

## 0..1, cuánto se nota ahora la recuperación.
func spent() -> float:
	return 0.0 if _spent_in > 0.0 else sin(PI * clampf(_spent / SPENT, 0.0, 1.0))

## 0..1, cuánto se sacude un bloqueo fuerte.
func braced() -> float:
	return sin(PI * _brace / BRACE)

## Cuánto echa atrás la cabeza el trago.
func swallow() -> float:
	var arm := arms[1]
	return sin(PI * smoothstep(0.3, 1.0, arm.t)) if arm.clip == &"drink" else 0.0

func running() -> float:
	return _sprint

func run_style() -> Array:
	return CARRERA.get(_class, SIN_CARRERA)

## Guarda lo que hay en las manos y saca lo nuevo.
func swap_weapons() -> void:
	draw()
	if (arms[0].weapon or arms[1].weapon) and visible:
		play(&"unequip", 0.16)
		_swap = 0.16
	else:
		refresh_weapons()
		play(&"equip", 0.3)

## Dirección de la hoja: invertida, apunta hacia abajo del puño.
func blade_axis() -> Vector3:
	var arm := arms[0]
	return arm.hand.global_basis.y * (-1.0 if arm.weapon and arm.weapon.rotation.x > 1.0 else 1.0)

func _on_landed(speed: float) -> void:
	_impact_velocity = clampf(speed / 14.0, 0.15, 1.0) * 26.0
	if speed >= Player.HARD_LANDING:
		gesture_clip(&"land", 0.55)

func stop() -> void:
	_freeze = 0.0
	for arm in arms:
		if arm.clip != &"":
			_start(arm, &"", 1.0)
	_show_prop(false)
	if _nocked:
		_nocked.visible = false

## Rayo mantenido: el brazo que lanza se queda extendido en ese gesto, y vuelve a él si algo lo interrumpió. &"" lo baja.
func hold_cast(clip: StringName) -> void:
	var data := _data(clip)
	for arm in arms:
		if clip == &"":
			arm.hold = 0.0
		elif data.has(arm.key):
			if arm.clip == &"":
				_start(arm, clip, 0.4, _resolve(clip, data))
			if arm.clip == clip:
				arm.hold = float(data.get("contacto", HOLD_AT))

## Dónde se ve la palma que lanza, en el mundo.
func palm(side := "l") -> Vector3:
	if side == "ambas":
		return palm("r").lerp(palm("l"), 0.5)
	var index := 1 if side == "l" or (side == "escudo" and _shield) else 0
	if player.body and not player.body.first_person:
		return player.body.grip(index)
	return _to_world_fov(arms[index].hand.global_transform * Vector3(0.0, 0.0, -0.06))

## Fija un clip en un instante (capturas y pruebas).
func pose(clip: StringName, t: float) -> void:
	play(clip, 1.0)
	for arm in arms:
		arm.t = t
		arm.blend = 1.0
		arm.duration = INF

func flinch(strength: float) -> void:
	_flinch = strength

func set_trail(on: bool) -> void:
	if _trail:
		if on and not _trail.emitting:
			_trail.clear()
		_trail.emitting = on and _kind == &"espada"

## Carga el GLB del arma equipada (o una malla provisoria).
func refresh_weapons() -> void:
	for arm in arms:
		if arm.weapon:
			arm.weapon.queue_free()
			arm.weapon = null
	_nocked = null
	var combat := (get_parent() as Player).get_node(^"Combat") as CombatController
	_kind = combat.weapon_kind()
	_shield = combat.has_shield()
	_class = GameSession.character.hero_class
	var main := combat.item_in(&"arma_principal")
	var category: StringName = main.definition().category if main else &""
	_greatsword = category == &"mandoble"
	if _shield and category not in [&"arco", &"baston", &"varita"]:
		_family = &"escudo"
	else:
		_family = {&"": &"manos", &"mandoble": &"mandoble", &"daga": &"daga", &"varita": &"varita",
			&"baston": &"baston", &"arco": &"arco", &"grimorio": &"orbe"}.get(category, &"espada")
	_trail.width = 0.26 if main and main.definition().category == &"daga" else 0.5
	if main:
		var arm := arms[1] if _kind == &"arco" else arms[0]
		arm.weapon = _weapon(main.definition(), _kind, combat.weapon_element())
		SetColors.tint_weapon(arm.weapon, main.definition())
		arm.hand.add_child(arm.weapon)
	var off := combat.item_in(&"arma_secundaria")
	if off and (_shield or off.definition().category == &"daga") and _kind != &"arco":
		arms[1].weapon = _weapon(off.definition(), &"escudo" if _shield else &"espada", &"")
		SetColors.tint_weapon(arms[1].weapon, combat.item_in(&"arma_secundaria").definition())
		arms[1].hand.add_child(arms[1].weapon)
	var def := main.definition() if main else null
	_heft = ViewmodelPoses.WEIGHT.get(def.category, 1.0) if def else 0.6
	if _class == "Asesino" and def and def.category == &"daga" and not _shield:
		# Dos dagas, hoja para abajo. La segunda es la misma: solo presentación.
		if arms[1].weapon == null:
			arms[1].weapon = _weapon(def, &"espada", &"")
			SetColors.tint_weapon(arms[1].weapon, def)
			arms[1].hand.add_child(arms[1].weapon)
		for arm in arms:
			arm.weapon.rotation.x = PI
	if _class == "Arcano" and _spark == null:
		_spark = ViewmodelMeshes.part(arms[1].hand, ViewmodelMeshes.sphere(0.012), ViewmodelMeshes.mat(Color("ff5ad0"), 0.5, 0.0, 4.0), Vector3(0.0, 0.01, -0.085))
	if _kind == &"arco":
		# La flecha calzada apunta al frente desde la mano de la cuerda.
		_nocked = ViewmodelMeshes.arrow(true)
		_nocked.rotation.x = -PI / 2.0
		_nocked.position = Vector3(-0.012, 0.01, -0.30)
		_nocked.visible = false
		arms[0].hand.add_child(_nocked)

# --- Interno ---

func _weapon(def: ItemDefinition, kind: StringName, element: StringName) -> Node3D:
	for path: String in [def.model_path, WEAPONS_GLB % def.id]:
		if path != "" and ResourceLoader.exists(path):
			var node := (load(path) as PackedScene).instantiate() as Node3D
			ViewmodelMeshes.adapt(node)
			return node
	return ViewmodelMeshes.weapon(kind, element, def.id)

func _show_prop(on: bool) -> void:
	if on and _prop == null:
		_prop = ViewmodelMeshes.weapon(&"frasco", &"")
		arms[1].hand.add_child(_prop)
	elif not on and _prop:
		_prop.queue_free()
		_prop = null
	if arms[1].weapon:
		arms[1].weapon.visible = not on

func _start(arm: Arm, clip: StringName, duration: float, lib: StringName = &"") -> void:
	var release := arm.clip.begins_with("spell_charge_") and clip.begins_with("cast_")
	var data := ViewmodelPoses.lookup(clip)
	var own: bool = lib != &"" and lib == data.get("lib", &"")
	arm.contact = float(data.contacto) if own and not data.hold else 0.0
	arm.from_t = LISTO * arm.t if release else 0.0
	arm.amp = float(data.get("amp", 1.0)) if own else 1.0
	arm.vel = float(data.get("vel", 1.0)) if own else 1.0
	arm.from_pos = arm.pos
	arm.from_rot = arm.rot
	arm.from_shoulder = arm.shoulder
	arm.from_pole = arm.pole
	var chaining := arm.clip != &"" and clip != &""
	arm.transition = clampf(duration * 0.23, BLEND, BLEND_MAX) if chaining else BLEND
	arm.blend = 0.0
	arm.clip = clip
	arm.lib = lib
	arm.held = 0.0
	if clip != &"" and lib == &"":
		arm.keys = _data(clip)[arm.key]
		if _variante.get(clip, false):
			arm.keys = ViewmodelPoses.variante(arm.keys)
		if release:
			# El lanzamiento empieza donde se solto la carga, incluso a medio gesto.
			arm.keys = arm.keys.duplicate()
			arm.keys[0] = [0.0, "inout", arm.from_pos, arm.from_rot.get_euler() * (180.0 / PI), arm.fingers]
			arm.keys[1] = (arm.keys[1] as Array).duplicate()
			arm.keys[1][1] = "inout"
			arm.blend = 1.0
	arm.t = 0.0
	arm.hold = 0.0
	arm.duration = maxf(0.05, duration)

## El clip ajustado a lo que hay en las manos: sin escudo pega el arma; con mandoble la izquierda acompaña sola.
func _data(clip: StringName) -> Dictionary:
	var data := ViewmodelPoses.lookup(clip)
	if data.has("sin_escudo") and not _shield:
		return _solo_derecha(data, data.sin_escudo)
	if data.has("dos") and _greatsword:
		return _solo_derecha(data, data.r)
	return data

static func _solo_derecha(data: Dictionary, keys: Array) -> Dictionary:
	var out := data.duplicate()
	out.erase("l")
	out.r = keys
	return out

## Marcador en el mundo sobre lo que de verdad pega: "r", "l", "ambas", "pie" o "escudo".
## +Y sigue el eje del arma; la meta "largo" es el largo de la hoja en metros.
func ancla(lado: String) -> Node3D:
	if not _anclas.has(lado):
		var n := Node3D.new()
		n.name = "ancla_" + lado
		player.add_child(n)
		_anclas[lado] = n
		_place_anchor(lado, n)
	return _anclas[lado]

func _place_anchor(lado: String, n: Node3D) -> void:
	if lado == "pie": # en el piso, adelante: los pies propios no se ven en primera persona
		var turn := Basis(Vector3.UP, player.look_yaw)
		n.global_transform = Transform3D(turn, player.global_position + turn * Vector3(0.3, 0.02, -2.3))
		n.set_meta(&"largo", 0.0)
		return
	if player.body and not player.body.first_person:
		n.global_transform = Transform3D(player.aim_basis(), palm(lado))
		n.set_meta(&"largo", 0.0)
		return
	var arm := arms[1 if lado == "l" or (lado == "escudo" and _shield) else 0]
	var basis_ := arm.hand.global_basis.orthonormalized()
	var at := arm.hand.global_position
	var length := 0.0
	if lado == "escudo" and _shield:
		at += player.aim_dir() * 0.06
	elif arm.weapon:
		var def := player.combat.weapon_def()
		length = float({&"mandoble": 1.05, &"daga": 0.3, &"baston": 0.9, &"varita": 0.25}.get(def.category if def else &"", 0.7))
		at += blade_axis() * length * 0.45 if arm == arms[0] else basis_.y * length * 0.45
		if arm == arms[0]:
			basis_ = basis_ if basis_.y.dot(blade_axis()) > 0.0 else basis_ * Basis(Vector3.BACK, PI)
	if lado == "ambas":
		at = arms[0].hand.global_position.lerp(arms[1].hand.global_position, 0.5)
	n.global_transform = Transform3D(basis_, _to_world_fov(at))
	n.set_meta(&"largo", length)

func stance() -> Dictionary:
	return ViewmodelPoses.STANCE.get(_class, ViewmodelPoses.NO_STANCE)

## Base del arma + guardia de la clase; con las manos vacías y en calma, casi fuera de cuadro.
func _base(arm: Arm) -> Array:
	var out := _weapon_base(arm).duplicate()
	var free := arm.weapon == null and not (arm.side < 0.0 and _shield)
	if arm.side > 0.0 or free or (not _shield and _kind == &"espada"):
		var extra: Array = stance()[arm.key]
		out[0] += extra[0]
		out[1] += extra[1]
		if extra.size() > 2 and free:
			out[2] = extra[2]
	if _kind == &"" or sheathed:
		out[0] += Vector3(arm.side * 0.04, -0.24, 0.03) * (1.0 - _ready_up)
	return out

func _weapon_base(arm: Arm) -> Array:
	if sheathed:
		return (ViewmodelPoses.BASE[&""] as Dictionary)[arm.key]
	if arm.side < 0.0 and arm.weapon and not _shield and _kind == &"espada":
		return [Vector3(-0.27, -0.20, -0.55), Vector3(-28, -8, -20), &"agarre"]
	if arm.side < 0.0 and _shield and _kind != &"arco":
		return ViewmodelPoses.SHIELD
	return (ViewmodelPoses.BASE.get(_kind, ViewmodelPoses.BASE[&""]) as Dictionary)[arm.key]

var _cast_sweep := Vector3.ZERO
var _cast_phase := 0.0
var _cast_timer := 0.0
var _cast_length := 0.0
var _cast_own := false

## En calma, las manos miran lo que llevan (no pasa por play: no corta la calma).
func _inspect() -> void:
	var lib := ViewmodelClips.resolve(family(), &"inspect")
	for arm in arms:
		if lib != &"" and ViewmodelClips.takes(lib, arm.key) and arm.hold <= 0.0:
			_start(arm, &"inspect", ViewmodelClips.length(lib), lib)

func gesture(s: SpellSpec) -> void:
	if s.tier >= 3 and not s.basic:
		exert(0.3)
	var profile := SpellVfx.Art.profile(s)
	_cast_own = Firma.tiene(s) # la firma trae su propio gesto, con la mano que pega
	if profile.is_empty():
		return
	_cast_phase = float(profile.phase)
	_cast_length = clampf(float(profile.time),0.30,0.62)
	_cast_timer = _cast_length
	_cast_sweep = Vector3(0.039*sin(_cast_phase),0.026*cos(_cast_phase),-0.025 if s.physical else -0.048)
	if s.form == &"escudo":
		_cast_sweep.z = 0.022

static func _default_pole(side: float) -> Vector3:
	return Vector3(0.35 * side, -1.0, 0.1).normalized()

## Cuánto corre una muestra horneada la mano respecto de su base: para sumarlo arriba de otra pose.
static func _offset(s: Dictionary) -> Array:
	return [(s.pos as Vector3) - (s.base_pos as Vector3), (s.rot as Quaternion) * (s.base_rot as Quaternion).inverse()]

## La muestra del clip horneado; sostenido y con bucle propio, sigue respirando en la última pose.
func _baked(arm: Arm, limit: float, delta: float) -> Dictionary:
	var loop := StringName(arm.lib + "_bucle")
	if arm.t >= limit and arm.duration != INF and ViewmodelClips.has(loop):
		arm.held += delta
		var slow := BUCLE_LENTO if loop.begins_with("tec__") or "__spell_charge_" in loop else 1.0
		return ViewmodelClips.sample(loop, arm.key, fposmod(arm.held / (ViewmodelClips.length(loop) * slow), 1.0))
	var t := arm.t
	if arm.contact > 0.0: # el contacto del clip cae en el de la técnica; después, a su velocidad
		var at: float = ViewmodelClips.sample(arm.lib, arm.key, 0.0, false).contact
		t = lerpf(arm.from_t, at, t / arm.contact) if t <= arm.contact else lerpf(at, 1.0, minf(1.0, (t - arm.contact) / (1.0 - arm.contact) * arm.vel))
	return ViewmodelClips.sample(arm.lib, arm.key, t)

func _animate(arm: Arm, delta: float) -> void:
	var base := _base(arm)
	var pos: Vector3 = base[0]
	var rot := Quaternion.from_euler(base[1] * (PI / 180.0))
	arm.fingers = base[2]
	arm.bones = {}
	var shoulder := SHOULDER * Vector3(arm.side, 1.0, 1.0)
	var pole := _default_pole(arm.side)
	if arm.clip != &"":
		var data := ViewmodelPoses.lookup(arm.clip)
		arm.t = minf(1.0, arm.t + delta / arm.duration) if arm.duration != INF else arm.t
		if arm.hold > 0.0:
			arm.t = minf(arm.t, arm.hold)
		if arm.lib != &"":
			var s := _baked(arm, arm.hold if arm.hold > 0.0 else 1.0, delta)
			var w: float = s.weight
			pos = (base[0] as Vector3).lerp((s.pos as Vector3) + (pos - (s.base_pos as Vector3)) * w, arm.amp)
			rot = Quaternion.IDENTITY.slerp(rot * (s.base_rot as Quaternion).inverse(), w) * (s.rot as Quaternion)
			arm.bones = s.fingers
			if arm.weapon and arm.lib.begins_with("tec__"): # el gesto no abre la mano que sostiene el arma
				arm.bones = {}
			shoulder = s.shoulder
			pole = pole.lerp(((s.elbow as Vector3) - shoulder).normalized(), 0.6).normalized()
		else:
			var s := ViewmodelPoses.sample(arm.keys, arm.t, base, data.get("add", false))
			pos = s[0]
			rot = s[1]
			arm.fingers = s[2]
		if arm.clip.begins_with("guard") and _impact < 1.0:
			var hit := ViewmodelClips.resolve(family(), &"impact")
			if hit != &"":
				var off := _offset(ViewmodelClips.sample(hit, arm.key, _impact, false))
				pos += off[0] as Vector3
				rot = (off[1] as Quaternion) * rot
		if arm.lib == &"" and arm.clip.begins_with("slash_"):
			var def := player.combat.weapon_def()
			var arc := sin(PI*arm.t)
			var weight := sin(TAU*arm.t)
			if def:
				match def.category:
					&"daga":
						pos += Vector3(-arm.side*arc*0.045,0.035*weight,-arc*0.115)
						rot = Quaternion(Vector3.UP,0.22*arm.side*weight)*rot
					&"katana":
						pos += Vector3(weight*0.095,-weight*0.056,-arc*0.04)
						rot = Quaternion(Vector3.BACK,weight*0.43)*rot
					&"mandoble":
						pos += Vector3(0,weight*0.105,-arc*0.055)
						rot = Quaternion(Vector3.RIGHT,weight*0.42)*rot
		if arm.clip.begins_with("spell_charge_"):
			var shake: Vector2 = ViewmodelPoses.TEMBLOR.get(StringName(arm.clip.get_slice("_", 2)), Vector2.ZERO)
			pos += Vector3(sin(_time * shake.y), sin(_time * shake.y * 1.37 + 1.7), 0.0) * shake.x * arm.t
		elif arm.hold > 0.0:
			var push: Vector2 = ViewmodelPoses.TEMBLOR.get(StringName(arm.clip.get_slice("_", 1)), Vector2.ZERO)
			pos += Vector3(sin(_time * push.y), sin(_time * push.y * 1.37 + 1.7), sin(_time * push.y * 0.7) * 1.5) * push.x * 0.6
		if arm.t >= 1.0 and not data.get("hold", false) and arm.duration != INF:
			_start(arm, &"", 1.0)
	else:
		var idle := ViewmodelClips.resolve(family(), &"reposo")
		if idle != &"":
			var off := _offset(ViewmodelClips.sample(idle, arm.key, fposmod(_time / ViewmodelClips.length(idle), 1.0), false))
			pos += off[0] as Vector3
			rot = (off[1] as Quaternion) * rot
	if arm.clip == &"drink":
		# Sale de la cintura y vuelve a ella.
		var away := 1.0 - smoothstep(0.0, 0.28, arm.t) + smoothstep(0.82, 1.0, arm.t)
		pos += Vector3(-0.12, -0.2, 0.05) * away
	if _cast_timer > 0 and arm.side < 0.0 and not _cast_own:
		var phase := 1.0-_cast_timer/_cast_length
		var envelope := sin(PI*phase)
		pos += _cast_sweep*envelope
		rot = Quaternion(Vector3.BACK,sin(_cast_phase+phase*TAU)*envelope*0.18)*rot
	arm.blend = minf(1.0, arm.blend + delta / arm.transition)
	var w := smoothstep(0.0, 1.0, arm.blend)
	arm.pos = arm.from_pos.lerp(pos, w)
	arm.rot = arm.from_rot.slerp(rot, w)
	arm.shoulder = arm.from_shoulder.lerp(shoulder, w)
	arm.pole = arm.from_pole.lerp(pole, w).normalized()

## Un solo rayo por tick: cuánto lugar hay delante de las manos.
func _physics_process(_delta: float) -> void:
	_wall_goal = 0.0
	if not visible:
		return
	var eye := player.eye_position()
	var ray := PhysicsRayQueryParameters3D.create(eye, eye + player.aim_dir() * WALL_FAR, 1, [player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		_wall_goal = wall_fold(eye.distance_to(hit.position))

## 0 lejos, 1 pegado a la pared.
static func wall_fold(distance: float) -> float:
	return 1.0 - smoothstep(0.45, WALL_FAR, distance)

func _process(delta: float) -> void:
	global_transform = player.head.global_transform
	visible = player.body.first_person and not player.transformed() and not player.dead and not player.riding.seated() # montado se ven las manos del cuerpo, en las riendas
	_time += delta
	_cast_timer = maxf(0.0,_cast_timer-delta)
	var k := 1.0 - exp(-12.0 * delta)

	var look := Vector2(player.look_yaw, player.look_pitch)
	var turn := Vector2(wrapf(look.x - _last_look.x, -PI, PI), look.y - _last_look.y) / maxf(delta, 0.001)
	_last_look = look
	var style := stance()
	# El arma se atrasa al girar y se pasa un poco al frenar: resorte amortiguado según el peso.
	var weight_total := _heft * float(style.weight)
	var stiff := 170.0 / weight_total
	var damp := 2.0 * sqrt(stiff) * 0.55
	var goal := turn.limit_length(6.0) * float(style.sway) * clampf(weight_total, 0.6, 1.6)
	var left_dt := minf(delta, 0.1)
	while left_dt > 0.0:
		var d := minf(left_dt, 0.008)
		left_dt -= d
		_sway_vel += ((goal - _sway) * stiff - _sway_vel * damp) * d
		_sway += _sway_vel * d
		_kick_vel += (-_kick * 220.0 - _kick_vel * 18.0) * d
		_kick += _kick_vel * d
	var local_vel := Basis(Vector3.UP, -player.look_yaw) * player.velocity
	_inertia = _inertia.lerp(local_vel, 1.0 - exp(-7.0 * delta))
	var acting := busy()
	_alert = 5.0 if acting or player.combatant.blocking or GameSession.in_combat else maxf(0.0, _alert - delta)
	var looking := player.interactor != null and player.interactor.target != null
	_ready_up = lerpf(_ready_up, 1.0 if _alert > 0.0 else (0.55 if looking else 0.0), 1.0 - exp(-7.0 * delta))
	if _swap > 0.0:
		_swap -= delta
		if _swap <= 0.0:
			refresh_weapons()
			play(&"equip", 0.3)
	if _sheath_left > 0.0:
		_sheath_left -= delta
		if _sheath_left <= 0.0:
			sheathed = true
			player.body.sheathed = true
			_show_weapons(false)
			for arm in arms:
				_start(arm, &"", 1.0)
			AudioService.play(&"ui_equipar", null, 0.08, -9.0)
	_calm = 0.0 if _alert > 0.0 or player.riding.active() or player.dead else _calm + delta
	if _calm >= SHEATHE_AFTER:
		sheathe()
	_inspected = _inspected and _calm > 0.0
	if _calm >= INSPECT_AFTER and not _inspected and visible and not busy() and player.velocity.length() < 0.2:
		_inspected = true
		_inspect()
	_impact = minf(1.0, _impact + delta / IMPACT_TIME)
	# Pegando o lanzando se repliega la mitad: el golpe tiene que seguir viéndose.
	_wall = lerpf(_wall, _wall_goal * (0.5 if acting else 1.0), 1.0 - exp(-12.0 * delta))
	_brace = maxf(0.0, _brace - delta)
	if _spent_in > 0.0:
		_spent_in -= delta
	else:
		_spent = maxf(0.0, _spent - delta)
	if _prop and arms[1].clip != &"drink": # guardar el frasco, también si se cortó el trago
		_show_prop(false)
	var frozen := _freeze > 0.0
	_freeze = maxf(0.0, _freeze - delta)
	_sprint = lerpf(_sprint, 1.0 if player.sprinting and player.is_on_floor() and not acting else 0.0, k * 0.8)
	_air = lerpf(_air, 0.0 if player.is_on_floor() else clampf(player.velocity.y / 8.0, -1.0, 1.0), k * 0.6)
	# Resorte amortiguado analítico para absorber el impacto sin saltos de cámara.
	var decay := exp(-10.0 * delta)
	var wave := sin(15.0 * delta) / 15.0
	var cosine := cos(15.0 * delta)
	var old_dip := _dip
	_dip = decay * (old_dip * cosine + (_impact_velocity + 10.0 * old_dip) * wave)
	_impact_velocity = decay * (_impact_velocity * cosine - (325.0 * old_dip + 10.0 * _impact_velocity) * wave)
	var lag := Vector2(local_vel.x - _inertia.x, local_vel.z - _inertia.z).limit_length(5.0)
	_weight_shift = _weight_shift.lerp(lag * (0.25 if acting else 1.0), k)
	_flinch = lerpf(_flinch, 0.0, 1.0 - exp(-10.0 * delta))
	var pace := Vector2(local_vel.x, local_vel.z).length()
	var weight := smoothstep(0.2, 3.6, pace) if player.is_on_floor() else 0.0
	_bob = lerpf(_bob, weight * (0.36 if acting else 1.0), 1.0 - exp(-8.0 * delta))
	var phase := player.stride * PI

	# La muñeca sigue al apoyo con un retraso corto y sin picos al cambiar de pie.
	var pulse := phase * 2.0 - 0.38
	var run: Array = run_style()
	var bob := Vector3(sin(phase) * 0.012, -0.007 * (1.0 + cos(pulse)), sin(pulse) * 0.005) * _bob * (1.0 + _sprint)
	bob *= float(style.bob)
	var breath: Vector2 = style.breath
	var breathe := Vector3(0, sin(_time * breath.x) * breath.y, cos(_time * breath.x) * breath.y * 0.6) * (1.0 - _bob)
	var fatigue := player.tiredness()
	var injury := (1.0-smoothstep(0.1,0.37,player.health_ratio())) * (0.35 + 0.65 * float(SettingsService.get_value(&"accessibility", &"shake")))
	breathe.y += fatigue*(0.017*sin(_time*7.0)-0.028)-injury*0.028
	breathe.x += injury*sin(_time*8.0)*0.004
	_rig.position = bob + breathe + Vector3(-_weight_shift.x * 0.003, 0, -_weight_shift.y * 0.004) + Vector3(
		_sway.x * 0.006 - _inertia.x * 0.0022,
		-_sway.y * 0.006 - _air * 0.028 - _dip * 0.085 - _sprint * 0.05 - _flinch * 0.04,
		_inertia.z * 0.0016 + _flinch * 0.06) + _kick * 0.11 + Vector3(0, -player.slope() * 0.04, 0)
	_rig.rotation = Vector3(-_sway.y * 0.012 - _dip * 0.12 + _flinch * 0.14 + _kick.z * 0.25, _sway.x * 0.012 + _kick.x * 0.2,
		-_inertia.x * 0.012 + sin(phase) * 0.008 * _bob - _kick.x * 0.3)
	var tired_arms := spent()
	var brace := braced()
	_rig.position += Vector3(0, -0.085 * tired_arms - 0.04 * brace - 0.07 * _wall, 0.10 * brace + 0.22 * _wall)
	_rig.rotation += Vector3(-0.22 * tired_arms + 0.2 * brace + 0.55 * _wall, 0, 0.09 * brace)
	if _spark:
		_spark.visible = arms[1].weapon == null and not acting
		_spark.scale = Vector3.ONE * (1.0 + 0.45 * sin(_time * 23.0) * sin(_time * 9.0))

	for arm in arms:
		_animate(arm, 0.0 if frozen else delta)
		if float(style["float"]) > 0.0 and arm.weapon == null and arm.clip == &"":
			arm.pos.y += sin(_time * 1.9 + arm.side * 1.4) * float(style["float"])
		if _greatsword and arm.side < 0.0 and arm.clip == &"" and _prop == null and arms[0].weapon and not sheathed:
			var support := arms[0].hand.transform * Vector3(0.0, -0.105, 0.0)
			arm.pos = arm.pos.lerp(support, 1.0 - exp(-40.0 * delta))
			arm.rot = arms[0].rot * Quaternion(Vector3.UP, PI)
			arm.fingers = &"agarre"
		if arm.side < 0.0 and arm.weapon:
			# El arco o escudo no debe torcer la mano que canaliza.
			arm.weapon.visible = not sheathed and _prop == null and ("firma_" in arm.clip or not (arm.clip.begins_with("spell_charge_") or arm.clip.begins_with("cast_") or arm.clip == &"ultimate"))
		# Corriendo el brazo bombea con el paso contrario y el arma queda para el mismo lado que siempre.
		var pump := cos(phase + 0.25 + (0.0 if arm.side > 0.0 else PI)) * _sprint * float(run[2])
		var tilt: Vector3 = run[1] * _sprint * Vector3(1.0, arm.side, arm.side)
		tilt.x += 7.0 * pump
		var shift: Vector3 = run[0] * _sprint * Vector3(arm.side, 1.0, 1.0)
		var rot := arm.rot * Quaternion.from_euler(tilt * (PI / 180.0))
		arm.hand.transform = Transform3D(Basis(rot), arm.pos + shift + Vector3(-0.015 * pump * arm.side, 0.035 * pump - 0.02 * _sprint, -0.06 * pump + 0.03 * _sprint))
		ViewmodelMeshes.pose_fingers(arm.joints, arm.side, ViewmodelPoses.FINGERS[arm.fingers], 1.0 - exp(-25.0 * delta))
		var elbow := _build_arm(arm)
		var wrist := arm.wrist.origin
		arm.wrist = _rig.global_transform * arm.wrist
		arm.forearm.transform = Transform3D(ViewmodelMeshes.along(wrist, elbow), wrist)
		if _skeleton:
			_drive_bones(arm, wrist, elbow)
			_pose_bones(arm, 1.0 - exp(-25.0 * delta))
	_update_trail()
	for lado: String in _anclas:
		_place_anchor(lado, _anclas[lado])
	if _mouth.is_inside_tree():
		_mouth.global_position = _to_world_fov(arms[1].hand.global_transform * Vector3(0.0, 0.02, -0.04))

## Del hombro al codo (abajo, un poco afuera) y del codo a la muñeca. La mano se acomoda sobre el mango para seguir al
## antebrazo; si no alcanza, cede el codo. La muñeca nunca se dobla más que WRIST_LIMIT. Devuelve el codo.
func _build_arm(arm: Arm) -> Vector3:
	var held := arm.weapon != null and arm.weapon.visible
	var offset := WRIST_AT * Vector3(arm.side, 1.0, 1.0)
	var hand := arm.hand.basis.orthonormalized()
	var shoulder := arm.shoulder
	var elbow := Vector3.ZERO
	var wrist := arm.hand.position + hand * offset
	for i in 2: # al girar la mano la muñeca se corre: dos vueltas alcanzan
		elbow = _elbow(shoulder, wrist, arm.pole)
		var fore := (elbow - wrist).normalized()
		hand = arm.hand.basis.orthonormalized()
		if held:
			var flat := fore.slide(hand.y)
			var roll := hand.z.signed_angle_to(flat, hand.y) * smoothstep(0.25, 0.7, flat.length())
			if absf(roll) > PI * 0.5: # del otro lado del mango: no se da vuelta la mano
				roll = signf(roll) * (PI - absf(roll))
			hand = Basis(hand.y, clampf(roll, -GRIP_ROLL, GRIP_ROLL)) * hand
		var bend := hand.z.angle_to(fore)
		if bend > 0.001:
			var give := minf(bend - WRIST_LIMIT * tanh(bend / WRIST_SOFT), GRIP_TILT if held else OPEN_TILT)
			hand = Basis(hand.z.cross(fore).normalized(), give) * hand
		wrist = arm.hand.position + hand * offset
	var back := hand.z
	var reach := elbow - wrist
	var left := back.angle_to(reach)
	if left > WRIST_LIMIT:
		elbow = wrist + back.slerp(reach.normalized(), WRIST_LIMIT / left) * reach.length()
	arm.grip = hand
	arm.wrist = Transform3D(hand, wrist)
	return elbow

static func _elbow(shoulder: Vector3, wrist: Vector3, toward: Vector3) -> Vector3:
	var to := wrist - shoulder
	var length := to.length()
	var k := maxf(1.0, length / (UPPER_ARM + FOREARM) * 1.02) # la mano llega adonde dice la tabla: si falta brazo, se estira
	var a := UPPER_ARM * k
	var b := FOREARM * k
	var dir := to / maxf(length, 0.001)
	var bend := acos(clampf((a * a + length * length - b * b) / (2.0 * a * maxf(length, 0.02)), -1.0, 1.0))
	var pole := toward.slide(dir).normalized()
	return shoulder + dir.rotated(dir.cross(pole).normalized(), bend) * a

## Cuánto tiene que copiar la sombra a cada mano (derecha, izquierda): lo que pelea o lanza, sí; la que cuelga, no.
func showing() -> Array[float]:
	var out: Array[float] = [0.0, 0.0]
	for i in 2:
		var arm := arms[i]
		if arm.clip != &"":
			out[i] = 1.0
		elif arm.weapon != null and arm.weapon.visible:
			out[i] = 1.0 - _sprint
	return out

## Los brazos se dibujan con su propio FOV: el punto del mundo que coincide en pantalla.
func _to_world_fov(at: Vector3) -> Vector3:
	var cam := player.head.camera
	var local := player.head.global_transform.affine_inverse() * at
	var k := tan(deg_to_rad(cam.fov) * 0.5) / tan(deg_to_rad(ViewmodelMeshes.FOV) * 0.5)
	return player.head.global_transform * Vector3(local.x * k, local.y * k, local.z)

# --- GLB de brazos (opcional) ---

func _load_arms_glb() -> void:
	if not ResourceLoader.exists(ARMS_GLB):
		return
	var scene := (load(ARMS_GLB) as PackedScene).instantiate()
	var found := scene.find_children("*", "Skeleton3D", true, false)
	if found.is_empty() or (found[0] as Skeleton3D).find_bone("mano.r") < 0:
		scene.free()
		return
	_rig.add_child(scene)
	ViewmodelMeshes.adapt(scene)
	_skeleton = found[0]
	# Los huesos se mueven lejos del reposo: sin margen, el recorte descarta los brazos.
	for mi: Node in scene.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).extra_cull_margin = 2.0
	_read_finger_poses(scene)
	ViewmodelOutfit.prepare(scene)
	var dress := func(_s: StringName = &"") -> void: ViewmodelOutfit.dress(scene, _skeleton, GameSession.character.equipment)
	EventBus.equipment_changed.connect(dress)
	EventBus.look_changed.connect(dress)
	scene.tree_exiting.connect(func() -> void:
		EventBus.equipment_changed.disconnect(dress)
		EventBus.look_changed.disconnect(dress))
	dress.call()
	for arm in arms:
		for mi: Node in arm.hand.find_children("*", "MeshInstance3D", true, false) + arm.forearm.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).visible = false

func _read_finger_poses(scene: Node) -> void:
	for node: Node in scene.find_children("*", "AnimationPlayer", true, false):
		var anims := node as AnimationPlayer
		for anim_name: StringName in anims.get_animation_list():
			var anim := anims.get_animation(anim_name)
			var pose_data := {}
			for t in anim.get_track_count():
				if anim.track_get_type(t) != Animation.TYPE_ROTATION_3D or anim.track_get_key_count(t) == 0:
					continue
				var bone_name := anim.track_get_path(t).get_concatenated_subnames()
				# El antebrazo y la mano los ubica _drive_bones: si la pose de dedos los toca, el brazo se corre del arma.
				var bone := -1 if bone_name.begins_with("antebrazo") or bone_name.begins_with("mano") else _skeleton.find_bone(bone_name)
				if bone >= 0:
					pose_data[bone] = anim.track_get_key_value(t, 0)
			_finger_poses[anim_name] = pose_data
	_mix_finger_poses()

func _mix_finger_poses() -> void:
	const DEDOS := ["indice", "medio", "anular", "menique", "pulgar"]
	for pose_name: StringName in ViewmodelPoses.MEZCLAS:
		var rows: Array = ViewmodelPoses.MEZCLAS[pose_name]
		var pose_data := {}
		for f in 5:
			var from: Dictionary = _finger_poses.get(StringName(rows[f][0]), {})
			var to: Dictionary = _finger_poses.get(StringName(rows[f][1]), {})
			for s in 3:
				for side: String in ["l", "r"]:
					var bone := _skeleton.find_bone("%s_%d.%s" % [DEDOS[f], s + 1, side])
					if from.has(bone) and to.has(bone):
						pose_data[bone] = (from[bone] as Quaternion).slerp(to[bone], rows[f][2 + s])
		_finger_poses[pose_name] = pose_data

func _pose_bones(arm: Arm, blend: float) -> void:
	for name: String in arm.bones:
		var i := _skeleton.find_bone(name)
		if i >= 0:
			_skeleton.set_bone_pose_rotation(i, _skeleton.get_bone_pose_rotation(i).slerp(arm.bones[name], blend))
	if not arm.bones.is_empty():
		return
	var pose_data: Dictionary = _finger_poses.get(arm.fingers, {})
	for bone: int in pose_data:
		if _skeleton.get_bone_name(bone).ends_with("." + arm.key):
			_skeleton.set_bone_pose_rotation(bone, _skeleton.get_bone_pose_rotation(bone).slerp(pose_data[bone], blend))

func _drive_bones(arm: Arm, wrist: Vector3, elbow: Vector3) -> void:
	var fore := _skeleton.find_bone("antebrazo." + arm.key)
	var hand := _skeleton.find_bone("mano." + arm.key)
	if fore < 0 or hand < 0:
		return
	var to_skeleton := _skeleton.global_transform.affine_inverse() * _rig.global_transform
	var y := (wrist - elbow).normalized()
	# La izquierda es el espejo de la derecha: su dorso mira a -X. Antebrazo y mano giran juntos.
	var z := (arm.grip.x * arm.side).slide(y).normalized()
	var bone := BONE_BASIS if arm.side > 0.0 else BONE_BASIS * Basis(Vector3.UP, PI)
	var length := _skeleton.get_bone_rest(hand).origin.length()
	_skeleton.set_bone_global_pose(fore, to_skeleton * Transform3D(Basis(y.cross(z), y, z), wrist - y * length))
	_skeleton.set_bone_global_pose(hand, to_skeleton * Transform3D(arm.grip * bone, wrist))

# --- Estela ---

func _build_trail() -> void:
	_trail = Trail3D.new()
	_trail.top_level = true
	_trail.lifetime = 0.13
	_trail.min_section_length = 0.02
	_trail.width = 0.5
	_trail.mesh_alignment = LineBase3D.MESH_ALIGNMENT_LOCAL
	_trail.material_mode = LineBase3D.MATERIAL_MODE_ADD
	var g := Gradient.new()
	g.set_color(0, Color(0.75, 0.85, 1.0, 0.55))
	g.set_color(1, Color(0.4, 0.55, 0.9, 0.0))
	_trail.color_gradient = g
	_trail.emitting = false
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_trail)

## El Trail3D usa el FOV del mundo: se corrige la posición para que coincida con la hoja.
func _update_trail() -> void:
	if arms[0].weapon == null or _kind != &"espada":
		return
	var cam := player.head.camera
	var center := 0.28 if _trail.width < 0.3 else 0.55
	var flip := -1.0 if arms[0].weapon.rotation.x > 1.0 else 1.0
	var mid := player.head.global_transform.affine_inverse() * _to_world_fov(arms[0].hand.global_transform * Vector3(0, center * flip, 0))
	var k := tan(deg_to_rad(cam.fov) * 0.5) / tan(deg_to_rad(ViewmodelMeshes.FOV) * 0.5)
	var blade := (player.head.global_transform.affine_inverse().basis * blade_axis()).normalized()
	blade = Vector3(blade.x * k, blade.y * k, blade.z).normalized()
	var x := blade
	var z := x.cross(Vector3.UP if absf(x.y) < 0.95 else Vector3.RIGHT).normalized()
	_trail.global_transform = player.head.global_transform * Transform3D(Basis(x, z.cross(x), z), mid)
