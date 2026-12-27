class_name Viewmodel
extends Node3D
## Manos y armas animadas por código sobre las tablas de ViewmodelPoses. Solo presentación.

const ARMS_GLB := "res://assets/models/fp/brazos.glb"
const WEAPONS_GLB := "res://assets/models/armas/%s.glb"
const BLEND := 0.07
const HOLD_AT := 0.5 ## Punto de un gesto de lanzar donde la mano está extendida.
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
	var from_pos := Vector3.ZERO
	var from_rot := Quaternion.IDENTITY
	var pos := Vector3.ZERO
	var rot := Quaternion.IDENTITY
	var fingers: StringName = &"relajada"
	var grip := Basis.IDENTITY ## orientación de la mano; la del arma es `hand`
	var wrist := Transform3D.IDENTITY ## la muñeca en el mundo, con esa orientación

var arms: Array[Arm] = []
var _kind: StringName = &""
var _shield := false
var _wand_alt := false
var _variante: Dictionary[StringName, bool] = {}
var _rig := Node3D.new()
var _prop: Node3D
var _nocked: Node3D
var _sway := Vector2.ZERO
var _last_look := Vector2.ZERO
var _sprint := 0.0
var _air := 0.0
var _dip := 0.0
var _flinch := 0.0
var _inertia := Vector3.ZERO
var _bob := 0.0
var _time := 0.0
var _trail: Trail3D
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
		arm.forearm = ViewmodelMeshes.forearm()
		_rig.add_child(arm.hand)
		_rig.add_child(arm.forearm)
		arms.append(arm)
	_load_arms_glb()
	_build_trail()
	_mouth.name = "boca_conjuro"
	player.add_child.call_deferred(_mouth)
	player.landed.connect(func(speed: float) -> void: _dip = clampf(speed / 14.0, 0.15, 1.0))
	refresh_weapons()
	for arm in arms:
		var base := _base(arm)
		arm.pos = base[0]
		arm.rot = Quaternion.from_euler(base[1] * (PI / 180.0))

# --- API ---

func play(clip: StringName, duration: float) -> void:
	if clip == &"wand_flick":
		_wand_alt = not _wand_alt
		clip = &"wand_flick_b" if _wand_alt else &"wand_flick_a"
	elif _shield and clip in [&"guard", &"parry"]:
		clip = StringName(clip + "_shield")
	elif _kind == &"":
		clip = ViewmodelPoses.A_MANO.get(clip, clip)
	if clip.begins_with("cast_"):
		_variante[clip] = not _variante.get(clip, true)
	var data: Dictionary = ViewmodelPoses.CLIPS.get(clip, {})
	for arm in arms:
		if data.has(arm.key) and not (arm.hold > 0.0 and clip.begins_with("punch_")): # pegando, la otra no suelta su rayo
			_start(arm, clip, duration)
		elif arm.clip != &"" and arm.hold <= 0.0: # la espada no baja la mano que sostiene un rayo
			_start(arm, &"", 1.0)
	_show_prop(clip == &"drink")
	if _nocked:
		_nocked.visible = clip == &"bow_draw"

func stop() -> void:
	for arm in arms:
		if arm.clip != &"":
			_start(arm, &"", 1.0)
	_show_prop(false)
	if _nocked:
		_nocked.visible = false

## Rayo mantenido: el brazo que lanza se queda extendido en ese gesto, y vuelve a él si algo lo interrumpió. &"" lo baja.
func hold_cast(clip: StringName) -> void:
	var data: Dictionary = ViewmodelPoses.CLIPS.get(clip, {})
	for arm in arms:
		if clip == &"":
			arm.hold = 0.0
		elif data.has(arm.key):
			if arm.clip == &"":
				_start(arm, clip, 0.4)
			if arm.clip == clip:
				arm.hold = HOLD_AT

## Dónde se ve la palma que lanza, en el mundo.
func palm() -> Vector3:
	return _to_world_fov(arms[1].hand.global_transform * Vector3(0.0, 0.0, -0.06))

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
	var main := combat.item_in(&"arma_principal")
	if main:
		var arm := arms[1] if _kind == &"arco" else arms[0]
		arm.weapon = _weapon(main.definition(), _kind, combat.weapon_element())
		SetColors.tint_weapon(arm.weapon, main.definition())
		arm.hand.add_child(arm.weapon)
	if _shield and _kind != &"arco":
		arms[1].weapon = _weapon(combat.item_in(&"arma_secundaria").definition(), &"escudo", &"")
		SetColors.tint_weapon(arms[1].weapon, combat.item_in(&"arma_secundaria").definition())
		arms[1].hand.add_child(arms[1].weapon)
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

func _start(arm: Arm, clip: StringName, duration: float) -> void:
	var release := arm.clip.begins_with("spell_charge_") and clip.begins_with("cast_")
	arm.from_pos = arm.pos
	arm.from_rot = arm.rot
	arm.blend = 0.0
	arm.clip = clip
	if clip != &"":
		arm.keys = ViewmodelPoses.CLIPS[clip][arm.key]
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

func _base(arm: Arm) -> Array:
	if arm.side < 0.0 and _shield and _kind != &"arco":
		return ViewmodelPoses.SHIELD
	return (ViewmodelPoses.BASE.get(_kind, ViewmodelPoses.BASE[&""]) as Dictionary)[arm.key]

func _animate(arm: Arm, delta: float) -> void:
	var base := _base(arm)
	var pos: Vector3 = base[0]
	var rot := Quaternion.from_euler(base[1] * (PI / 180.0))
	arm.fingers = base[2]
	if arm.clip != &"":
		var data: Dictionary = ViewmodelPoses.CLIPS[arm.clip]
		arm.t = minf(1.0, arm.t + delta / arm.duration) if arm.duration != INF else arm.t
		if arm.hold > 0.0:
			arm.t = minf(arm.t, arm.hold)
		var s := ViewmodelPoses.sample(arm.keys, arm.t, base, data.get("add", false))
		pos = s[0]
		rot = s[1]
		arm.fingers = s[2]
		if arm.clip.begins_with("spell_charge_"):
			var shake: Vector2 = ViewmodelPoses.TEMBLOR[StringName(arm.clip.trim_prefix("spell_charge_"))]
			pos += Vector3(sin(_time * shake.y), sin(_time * shake.y * 1.37 + 1.7), 0.0) * shake.x * arm.t
		elif arm.hold > 0.0:
			var push: Vector2 = ViewmodelPoses.TEMBLOR[StringName(arm.clip.get_slice("_", 1))]
			pos += Vector3(sin(_time * push.y), sin(_time * push.y * 1.37 + 1.7), sin(_time * push.y * 0.7) * 1.5) * push.x * 0.6
		if arm.t >= 1.0 and not data.get("hold", false) and arm.duration != INF:
			_start(arm, &"", 1.0)
	arm.blend = minf(1.0, arm.blend + delta / BLEND)
	var w := smoothstep(0.0, 1.0, arm.blend)
	arm.pos = arm.from_pos.lerp(pos, w)
	arm.rot = arm.from_rot.slerp(rot, w)

func _process(delta: float) -> void:
	global_transform = player.head.global_transform
	visible = player.body.first_person and not player.dead and not player.riding.active() # montado se ven las manos del cuerpo, en las riendas
	_time += delta
	var k := 1.0 - exp(-12.0 * delta)

	var look := Vector2(player.look_yaw, player.look_pitch)
	var turn := Vector2(wrapf(look.x - _last_look.x, -PI, PI), look.y - _last_look.y) / maxf(delta, 0.001)
	_last_look = look
	_sway = _sway.lerp(turn.limit_length(6.0), 1.0 - exp(-9.0 * delta))
	var local_vel := Basis(Vector3.UP, -player.look_yaw) * player.velocity
	_inertia = _inertia.lerp(local_vel, 1.0 - exp(-7.0 * delta))
	var busy := arms[0].clip != &"" or arms[1].clip != &""
	_sprint = lerpf(_sprint, 1.0 if player.sprinting and player.is_on_floor() and not busy else 0.0, k * 0.8)
	_air = lerpf(_air, 0.0 if player.is_on_floor() else clampf(player.velocity.y / 8.0, -1.0, 1.0), k * 0.6)
	_dip = lerpf(_dip, 0.0, 1.0 - exp(-7.0 * delta))
	_flinch = lerpf(_flinch, 0.0, 1.0 - exp(-10.0 * delta))
	var pace := Vector2(local_vel.x, local_vel.z).length()
	var weight := smoothstep(0.2, 3.6, pace) if player.is_on_floor() else 0.0
	_bob = lerpf(_bob, weight * (0.36 if busy else 1.0), 1.0 - exp(-8.0 * delta))
	var phase := player.stride * PI

	# La muñeca sigue al apoyo con un retraso corto y sin picos al cambiar de pie.
	var pulse := phase * 2.0 - 0.38
	var bob := Vector3(sin(phase) * 0.012, -0.007 * (1.0 + cos(pulse)), sin(pulse) * 0.005) * _bob * (1.0 + _sprint)
	var breathe := Vector3(0, sin(_time * 1.6) * 0.0035, cos(_time * 1.6) * 0.002) * (1.0 - _bob)
	_rig.position = bob + breathe + Vector3(
		_sway.x * 0.006 - _inertia.x * 0.0022,
		-_sway.y * 0.006 - _air * 0.028 - _dip * 0.085 - _sprint * 0.05 - _flinch * 0.04,
		_inertia.z * 0.0016 + _flinch * 0.06)
	_rig.rotation = Vector3(-_sway.y * 0.012 - _dip * 0.12 + _flinch * 0.14, _sway.x * 0.012, -_inertia.x * 0.006 + sin(phase) * 0.008 * _bob)

	for arm in arms:
		_animate(arm, delta)
		if arm.side < 0.0 and arm.weapon:
			# El arco o escudo no debe torcer la mano que canaliza.
			arm.weapon.visible = _prop == null and not (arm.clip.begins_with("spell_charge_") or arm.clip.begins_with("cast_") or arm.clip == &"ultimate")
		# Corriendo el brazo bombea con el paso contrario y el arma queda para el mismo lado que siempre.
		var pump := cos(phase + 0.25 + (0.0 if arm.side > 0.0 else PI)) * _sprint
		var rot := arm.rot * Quaternion.from_euler(Vector3(deg_to_rad(10.0 * _sprint + 7.0 * pump), 0.0, 0.0))
		arm.hand.transform = Transform3D(Basis(rot), arm.pos + Vector3(-0.015 * pump * arm.side, 0.035 * pump - 0.02 * _sprint, -0.06 * pump + 0.03 * _sprint))
		ViewmodelMeshes.pose_fingers(arm.joints, arm.side, ViewmodelPoses.FINGERS[arm.fingers], 1.0 - exp(-25.0 * delta))
		var elbow := _build_arm(arm)
		var wrist := arm.wrist.origin
		arm.wrist = _rig.global_transform * arm.wrist
		arm.forearm.transform = Transform3D(ViewmodelMeshes.along(wrist, elbow), wrist)
		if _skeleton:
			_drive_bones(arm, wrist, elbow)
			_pose_bones(arm, 1.0 - exp(-25.0 * delta))
	_update_trail()
	if _mouth.is_inside_tree():
		_mouth.global_position = _to_world_fov(arms[1].hand.global_transform * Vector3(0.0, 0.02, -0.04))

## Del hombro al codo (abajo, un poco afuera) y del codo a la muñeca. La mano se acomoda sobre el mango para seguir al
## antebrazo; si no alcanza, cede el codo. La muñeca nunca se dobla más que WRIST_LIMIT. Devuelve el codo.
func _build_arm(arm: Arm) -> Vector3:
	var held := arm.weapon != null and arm.weapon.visible
	var offset := WRIST_AT * Vector3(arm.side, 1.0, 1.0)
	var hand := arm.hand.basis.orthonormalized()
	var shoulder := SHOULDER * Vector3(arm.side, 1.0, 1.0)
	var elbow := Vector3.ZERO
	var wrist := arm.hand.position + hand * offset
	for i in 2: # al girar la mano la muñeca se corre: dos vueltas alcanzan
		elbow = _elbow(arm.side, shoulder, wrist)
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

static func _elbow(side: float, shoulder: Vector3, wrist: Vector3) -> Vector3:
	var to := wrist - shoulder
	var length := to.length()
	var k := maxf(1.0, length / (UPPER_ARM + FOREARM) * 1.02) # la mano llega adonde dice la tabla: si falta brazo, se estira
	var a := UPPER_ARM * k
	var b := FOREARM * k
	var dir := to / maxf(length, 0.001)
	var bend := acos(clampf((a * a + length * length - b * b) / (2.0 * a * maxf(length, 0.02)), -1.0, 1.0))
	var pole := Vector3(0.35 * side, -1.0, 0.1).slide(dir).normalized()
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
	var mid := player.head.global_transform.affine_inverse() * _to_world_fov(arms[0].hand.global_transform * Vector3(0, 0.55, 0))
	var k := tan(deg_to_rad(cam.fov) * 0.5) / tan(deg_to_rad(ViewmodelMeshes.FOV) * 0.5)
	var blade := (player.head.global_transform.affine_inverse().basis * arms[0].hand.global_basis.y).normalized()
	blade = Vector3(blade.x * k, blade.y * k, blade.z).normalized()
	var x := blade
	var z := x.cross(Vector3.UP if absf(x.y) < 0.95 else Vector3.RIGHT).normalized()
	_trail.global_transform = player.head.global_transform * Transform3D(Basis(x, z.cross(x), z), mid)
