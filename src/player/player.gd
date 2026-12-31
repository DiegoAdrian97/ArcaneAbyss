class_name Player
extends CharacterBody3D
## Jugador: simulación de movimiento dirigida por PlayerCommand. Ver GDD 04.

signal footstep(surface: StringName)
signal jumped()
signal dodged()
signal landed(speed: float)
signal vaulted()
signal skidded(side: float) ## cambio brusco de dirección: +1 derecha, -1 izquierda

const WALK := 3.2
const SPRINT := 5.0
## Desde acá deja de caminar y trota.
const JOG := 2.3
const BLOCK_MOVE := 0.55
const WATER_MOVE := 0.6
const ACCEL := 55.0
const FRICTION := 48.0
const AIR_ACCEL := 14.0
const JUMP_SPEED := 6.3
const COYOTE := 0.12
const JUMP_BUFFER := 0.12
const STEP_HEIGHT := 0.45
const DODGE_TIME := 0.32
const DODGE_SPEED := 13.0
const DODGE_IFRAMES := 0.28
const GLIDE_FALL := 2.5
## Desde esta velocidad de caída se aterriza pesado y cuesta un instante arrancar.
const HARD_LANDING := 9.0
const FALL_SAFE_SPEED := 14.0
## Fracción de vida máxima por cada m/s por encima del umbral.
const FALL_DAMAGE := 0.05
const EYE_HEIGHT := 1.62
const RESPAWN_DELAY := 4.0
const KNOCK_FRICTION := 30.0
const PULL_MAX := 8.0

## Mirada (radianes). La escriben PlayerInput (cada frame) o el último comando.
var look_yaw: float = 0.0
var look_pitch: float = 0.0
## Forma elemental: vuelo libre en la dirección de la mirada.
var modo_vuelo := false
var dead := false
var respawn_point := Transform3D.IDENTITY
var sprinting := false
var dodge_left := 0.0
## Pasos dados (uno por pie; para atrás restan): cámara, manos, piernas, sombra y pisadas van al mismo compás.
var stride := 0.0

var caster: SpellCaster
var riding: Riding
const Discipline := preload("res://src/player/class_action.gd")
var discipline: Discipline
var body: PlayerBody ## lo que uno ve de sí mismo al mirar abajo, y la sombra
## Para el HUD.
var ultimate_charge: float:
	get:
		return caster.ult_charge if caster else 0.0
var ultimate_element: StringName:
	get:
		return caster.ultimate_element() if caster else &""
## Lo que pesa cada clase al pisar: [volumen de las pisadas (dB), cuánto se hunde al caer].
const PESO := {"Guerrero": [3.0, 1.35], "Asesino": [-8.0, 0.55], "Ninja": [-9.0, 0.45], "Arcano": [-1.0, 1.0],
	"Mentalista": [-3.0, 0.8], "Druida": [1.0, 1.15]}
const Breath := preload("res://src/player/breath.gd")
var _buttons: int = 0
var _turning := false
var winded := 0.0 ## 0..1, sube corriendo
var _recover := 0.0
var _skid := 0.0
var _coyote := 0.0
var _buffer := 0.0
var _air_jumps := 0
var _dodge_dir := Vector3.ZERO
var _fall_speed := 0.0
var _was_on_floor := true
var _air := 0.0 ## segundos sin pisar
var _water: int = 0
var current_drift := Vector3.ZERO
var _death_left := 0.0
var _knock := Vector3.ZERO
var _firm := Transform3D.IDENTITY ## último lugar con suelo
## Acumulados para el tutorial. Se avisa cada vez que se completan: el paso puede empezar más tarde.
var _tick_look := Vector2.ZERO
var _looked := 0.0
var _walked := 0.0

var velo: VeloSigilo ## aspecto de fantasma en sigilo
@onready var combatant: Combatant = $Combatant
@onready var head: PlayerCamera = $Head
@onready var viewmodel: Viewmodel = $Viewmodel
@onready var interactor: Interactor = $Interactor
@onready var combat: CombatController = $Combat

const DUEL_LAYER := 30

func _ready() -> void:
	set_collision_mask_value(DUEL_LAYER,true)
	add_to_group(&"player")
	GameSession.player = self
	combatant.setup(GameSession.stats, GameSession.character.level, Combatant.Faction.PLAYER)
	combatant.hero_class = GameSession.character.hero_class
	GameSession.rebuild_stats()
	combatant.refill()
	if GameSession.world.flags.erase(&"furia_cero") and combatant.hero_class == "Guerrero":
		combatant.mana = 0.0 # la furia se gana peleando
	caster = SpellCaster.new()
	caster.name = "SpellCaster"
	add_child(caster)
	riding = Riding.new()
	riding.name = "Riding"
	add_child(riding)
	add_child(preload("res://src/player/local_duo.gd").new())
	add_child(Breath.new())
	velo = VeloSigilo.new(self)
	add_child(velo)
	# Lo que se puede usar cambia al subir y al bajar: el cartel se vuelve a escribir.
	riding.mounted.connect(func(_id: StringName) -> void: interactor.refocus())
	riding.dismounted.connect(interactor.refocus)
	body = PlayerBody.new()
	body.name = "Body"
	body.top_level = true
	body.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	body.first_person = true
	body.show_weapons(true)
	add_child(body)
	body.manual_animation()
	if combatant.hero_class != "":
		discipline = preload("res://src/player/class_action.gd").new()
		add_child(discipline)
	_dress()
	EventBus.equipment_changed.connect(_dress)
	EventBus.look_changed.connect(_dress)
	look_yaw = rotation.y
	_tick_look = Vector2(look_yaw, look_pitch)
	respawn_point = global_transform
	_firm = global_transform
	($WaterSensor as Area3D).area_entered.connect(_on_area.bind(1))
	($WaterSensor as Area3D).area_exited.connect(_on_area.bind(-1))
	EventBus.player_died.connect(_on_died)
	combatant.damaged.connect(_on_hurt)
	EventBus.shrine_activated.connect(func(_id: StringName) -> void: respawn_point = global_transform)

func _exit_tree() -> void:
	if GameSession.player == self:
		GameSession.player = null

func _dress(_slot: StringName = &"") -> void:
	body.set_look(GameSession.character.look)
	body.dress(GameSession.character.equipment)

var _body_yaw := 0.0
var _pivot := 0.0
var _pivot_phase := 0.0
var _stride_speed := 0.0

## 0..1 de agitación: sin resistencia o recién corrido un buen rato.
func tiredness() -> float:
	return maxf(1.0 - smoothstep(0.08, 0.33, stamina_ratio()), smoothstep(0.6, 1.0, winded))

## Pendiente real hacia donde se mira: positiva cuesta arriba.
func slope() -> float:
	if not is_on_floor():
		return 0.0
	return clampf(-get_floor_normal().dot(Basis(Vector3.UP, look_yaw) * Vector3.FORWARD), -0.7, 0.7)

func _process(_delta: float) -> void:
	winded = move_toward(winded, 1.0 if sprinting and velocity.length_squared() > 9.0 else 0.0, _delta * (0.18 if sprinting else 0.22))
	body.visible = not dead and not transformed()
	if dead or riding.seated(): # montado lo ubica Riding, en la silla
		return
	body.looking_back = false
	var difference := wrapf(look_yaw-_body_yaw,-PI,PI)
	var stationary := velocity.length_squared()<0.16
	var amount := minf(absf(difference),_delta*(8.0 if stationary else 14.0))
	if not is_on_floor() or not (stationary or not body.first_person):
		amount = absf(difference)
		_turning = false
	elif body.first_person:
		# Quieto, las piernas esperan y después dan los pasos: mirando abajo se las ve girar.
		_turning = turning(difference, _turning)
		amount = minf(absf(difference), _delta * 5.0) if _turning else 0.0
	else:
		_turning = false
	_body_yaw += signf(difference)*amount
	_pivot = lerpf(_pivot,clampf(difference,-0.6,0.6),1-exp(-15*_delta))
	_pivot_phase += amount*3.1
	body.turn_bias = _pivot
	body.global_transform = Transform3D(Basis(Vector3.UP, _body_yaw), head.body_position())
	var go := Basis(Vector3.UP, -look_yaw) * velocity
	var v := Vector2(go.x, go.z).length()
	_stride_speed = move_toward(_stride_speed,v,_delta*(22.0 if v>_stride_speed else 15.0))
	if not is_on_floor() and _air > 0.12:
		body.play(&"jump")
		body.stand()
	elif v < 0.4 and (_turning or (absf(_pivot)>0.13 and not body.first_person)):
		body.walk(&"walk",0.0 if body.captured() else 1.4,_pivot_phase,0.0 if body.captured() else signf(_pivot)*0.46,signf(difference)*amount/maxf(_delta,0.001),_delta)
	elif v < 0.4 and _stride_speed < 0.45:
		body.play(&"idle")
		body.stand()
	else:
		var back := _backwards(go)
		if v < 0.4:
			_pivot_phase += _delta*_stride_speed*1.25
			body.walk(&"walk",_stride_speed,_pivot_phase,0.0,0.0,_delta)
			return
		_pivot_phase = stride
		var aside := clampf(atan2(-go.x, -go.z) if not back else atan2(go.x, go.z), -PlayerBody.DE_COSTADO, PlayerBody.DE_COSTADO)
		body.walk(&"walk" if _stride_speed < JOG else &"run", -_stride_speed if back else _stride_speed, stride, aside, signf(difference) * amount / maxf(_delta, 0.001), _delta)

## Arranca a girar los pies pasado el límite y no para hasta quedar de frente.
static func turning(difference: float, already: bool) -> bool:
	return absf(difference) > (0.05 if already else 0.75)

func weight() -> Array:
	return PESO.get(combatant.hero_class if combatant else "", [0.0, 1.0])

func transformed() -> bool:
	return discipline != null and discipline.form != ""

func _backwards(go: Vector3) -> bool:
	return go.z > absf(go.x) * 0.5

## Largo de un paso: el del clip que está puesto; montado, el del animal.
func step_length() -> float:
	if riding.active():
		return riding.beat()
	if body.captured():
		return MotionMatch.cycle(Vector2(velocity.x, velocity.z).length()) * 0.5
	return float(PlayerBody.CICLO[&"walk" if Vector2(velocity.x, velocity.z).length() < JOG else &"run"]) * 0.5

## La llama la cámara al terminar su cuadro: primero la animación, después el cuerpo bajo el ojo.
func place_body(delta: float) -> void:
	body.motion(delta, velocity, is_on_floor() and not riding.seated() and not dead)
	body.advance(delta)
	if not dead and not riding.seated():
		body.follow_eye(head.global_position, look_yaw)
		if not body.first_person and is_on_floor():
			body.plant_feet(delta, get_rid())
		body.follow_hands(viewmodel.arms, viewmodel.showing(), delta)

# --- Exposición para HUD ---

func health_ratio() -> float:
	return combatant.health / combatant.max_health()

func mana_ratio() -> float:
	return combatant.mana / maxf(1.0, combatant.max_mana())

func stamina_ratio() -> float:
	return combatant.stamina / maxf(1.0, combatant.max_stamina())

# --- Puntería (no depende de la cámara: sirve a bots y red) ---

func eye_position() -> Vector3:
	return global_position + Vector3.UP * (riding.eye_height() if riding else EYE_HEIGHT)

func aim_basis() -> Basis:
	return Basis.from_euler(Vector3(look_pitch, look_yaw, 0.0))

func aim_dir() -> Vector3:
	return -aim_basis().z

## Primer combatiente dueño de un collider (cuerpo o hurtbox).
static func find_combatant(node: Object) -> Combatant:
	var n := node as Node
	for i in 3:
		if n == null:
			return null
		var c := n.get_node_or_null(^"Combatant") as Combatant
		if c:
			return c
		n = n.get_parent()
	return null

# --- Simulación ---

func apply_command(cmd: PlayerCommand, delta: float) -> void:
	if not dead and (Coop.rescue.blocked() or Coop.trade.locked()):
		_buttons = cmd.buttons
		combat.cancel()
		caster.stop_channel()
		velocity.x = 0.0
		velocity.z = 0.0
		velocity += get_gravity()*delta
		move_and_slide()
		return
	var pressed := cmd.buttons & ~_buttons
	var released := _buttons & ~cmd.buttons
	_buttons = cmd.buttons
	if dead:
		_dash_left = 0.0
		_tick_dead(delta)
		return
	# Contra el tick anterior: el mouse ya movió look_yaw antes de llegar acá.
	_looked += absf(wrapf(cmd.yaw - _tick_look.x, -PI, PI)) + absf(cmd.pitch - _tick_look.y)
	_tick_look = Vector2(cmd.yaw, cmd.pitch)
	if _looked > 1.5:
		_looked = 0.0
		QuestService.notify(&"tutorial_action", &"mirar")
	look_yaw = cmd.yaw
	look_pitch = clampf(cmd.pitch, riding.lowest(), PlayerInput.PITCH_LIMIT)
	rotation.y = look_yaw
	riding.sync_seat()
	riding.key(pressed & PlayerCommand.MOUNT != 0, released & PlayerCommand.MOUNT != 0, cmd.has(PlayerCommand.MOUNT), delta)
	riding.check_shelter(delta)
	var hands := riding.hands(cmd)
	if hands.buttons & Riding.FIGHT:
		viewmodel.draw()
	_side_input = cmd.move.x
	combat.update(hands, pressed & hands.buttons, released, delta)
	if riding.carried():
		_dash_left = 0.0
		riding.ride_along()
		_fall_speed = 0.0
	elif riding.active():
		_dash_left = 0.0
		_ride(cmd, pressed, delta)
	else:
		_move(cmd, pressed, delta)
	if pressed & PlayerCommand.INTERACT:
		interactor.interact()

func _ride(cmd: PlayerCommand, pressed: int, delta: float) -> void:
	riding.drive(cmd, pressed, delta)
	if not is_on_floor():
		_fall_speed = maxf(_fall_speed, -velocity.y) if not riding.flying else 0.0
	move_and_slide()
	if riding.id == &"buey":
		_knock = Vector3.ZERO
	_apply_forces(delta)
	if riding.active():
		riding.moved(delta)
	_after_move(delta)
	if not riding.flying:
		_rescue()

var _dash_left := 0.0
var _dash_velocity := Vector3.ZERO
var _side_input := 0.0

func can_dash() -> bool:
	return not dead and not riding.seated() and is_on_floor() and dodge_left <= 0.0 and _dash_left <= 0.0 and combatant.speed_mult() > 0.0

func start_dash(distance: Vector2) -> void:
	if not can_dash():
		return
	_dash_left = 0.22 if combatant.hero_class == "Asesino" else 0.3
	var side := -1.0 if _side_input < -0.1 else 1.0
	_dash_velocity = Basis(Vector3.UP, look_yaw) * Vector3(distance.x * side, 0, -distance.y) / _dash_left

func _move(cmd: PlayerCommand, pressed: int, delta: float) -> void:
	var control := combatant.speed_mult()
	var wish := Basis(Vector3.UP, look_yaw) * Vector3(cmd.move.x, 0.0, -cmd.move.y)
	wish = wish.limit_length(1.0)
	var on_floor := is_on_floor()
	_coyote = COYOTE if on_floor else maxf(0.0, _coyote - delta)
	_buffer = JUMP_BUFFER if pressed & PlayerCommand.JUMP else maxf(0.0, _buffer - delta)
	if on_floor:
		_air_jumps = 1 if combatant.stats.has_flag(&"doble_salto") else 0
	sprinting = cmd.has(PlayerCommand.SPRINT) and cmd.move.y > 0.1 and not combatant.blocking and control > 0.0
	if pressed & PlayerCommand.DODGE and control > 0.0 and _dash_left <= 0.0:
		_start_dodge(wish)

	var speed := (SPRINT if sprinting else WALK) * combatant.stats.get_stat(&"vel_mov") / 100.0 * control
	speed *= combat.move_mult()
	_recover = maxf(0.0, _recover - delta)
	_skid = maxf(0.0, _skid - delta)
	if _recover > 0.0:
		speed *= 0.45
	var run := Vector3(velocity.x, 0.0, velocity.z)
	if on_floor and _skid <= 0.0 and dodge_left <= 0.0 and run.length() > 3.6 and wish.length() > 0.5 and run.normalized().dot(wish.normalized()) < 0.1:
		_skid = 0.5
		var side := signf(run.cross(wish).y)
		skidded.emit(-side if side != 0.0 else 1.0)
		EnemyFx.impact(self, global_position + Vector3.UP * 0.08, -run.normalized(), &"tierra")
		AudioService.play(&"aterrizaje", null, 0.1, -14.0)
	if transformed():
		match discipline.form:
			"Lobo": speed *= 1.35
			"Oso": speed *= 0.84
			"Árbol ancestral": speed *= 0.35
	if combatant.hero_class == "Asesino":
		speed *= 1.18
	elif combatant.hero_class == "Ninja":
		speed *= 1.1
	if _water > 0:
		speed *= WATER_MOVE

	var dashing := _dash_left > 0.0
	if dashing:
		var impulse := _dash_velocity * minf(1.0, _dash_left / delta) * minf(control, 1.0)
		velocity.x = impulse.x
		velocity.z = impulse.z
		velocity += get_gravity() * delta
		_dash_left = maxf(0.0, _dash_left - delta)
		_buffer = 0.0
	elif modo_vuelo or combatant.stats.has_flag(&"vuelo") or (transformed() and discipline.form == "Águila"):
		var fly := aim_basis() * Vector3(cmd.move.x, 0.0, -cmd.move.y)
		fly.y += 1.0 if cmd.has(PlayerCommand.JUMP) else 0.0
		velocity = velocity.move_toward(fly.limit_length(1.0) * SPRINT * 1.4 * control, ACCEL * delta)
		dodge_left = maxf(0.0, dodge_left - delta)
	elif dodge_left > 0.0:
		dodge_left -= delta
		var t := clampf(1.0 - dodge_left / DODGE_TIME, 0.0, 1.0)
		var v := _dodge_dir * lerpf(DODGE_SPEED, WALK, t * t)
		velocity.x = v.x
		velocity.z = v.z
		velocity += get_gravity() * delta * 0.5
	else:
		var flat := Vector3(velocity.x, 0.0, velocity.z)
		var rate := AIR_ACCEL
		if on_floor:
			rate = ACCEL if wish.length_squared() > 0.01 else FRICTION
		# En el aire sin input se conserva el impulso.
		if on_floor or wish.length_squared() > 0.01:
			flat = flat.move_toward(wish * speed, rate * delta)
		velocity.x = flat.x
		velocity.z = flat.z
		velocity += get_gravity() * delta
		if _buffer > 0.0 and control > 0.0:
			if _coyote > 0.0:
				_jump()
			elif _air_jumps > 0:
				_air_jumps -= 1
				_jump()
		if cmd.has(PlayerCommand.JUMP) and velocity.y < -GLIDE_FALL and combatant.stats.has_flag(&"planeo"):
			velocity.y = -GLIDE_FALL

	if not is_on_floor():
		_fall_speed = maxf(_fall_speed, -velocity.y)
	if on_floor and velocity.y <= 0.0:
		_step_up(delta)
	move_and_slide()
	if dashing:
		if is_on_wall() or not is_on_floor() or control <= 0.0:
			_dash_left = 0.0
		if _dash_left <= 0.0:
			velocity.x = 0.0
			velocity.z = 0.0
	_apply_forces(delta)
	_after_move(delta)
	_rescue()

func _on_hurt(hit: HitInfo, result: HitResult) -> void:
	if result.final > 0 and not hit.tags.has(&"dot") and is_instance_valid(body):
		var strength := clampf(result.final / maxf(combatant.max_health(), 1.0) * 2.5, 0.05, 0.28)
		body.recoil(hit.direction, strength)
		var local := Basis(Vector3.UP, -look_yaw) * hit.direction.slide(Vector3.UP).normalized()
		head.hit_from(local, strength)
		viewmodel.hit_from(local, strength * 3.0)
	if hit.knockback == 0.0 or hit.tags.has(&"dot"):
		return
	# Negativo: arrastre hacia el que pega (sin dar vuelta la dirección, para que el escudo siga mirando bien).
	_knock = hit.direction.slide(Vector3.UP).normalized() * clampf(hit.knockback, -24.0, 8.0) * (0.4 if result.blocked else 1.0)

## Empuje recibido y atracción (gravedad), aparte de la velocidad propia.
func _apply_forces(delta: float) -> void:
	var push := _knock
	_knock = _knock.move_toward(Vector3.ZERO, KNOCK_FRICTION * delta)
	if is_on_floor() and _dash_left <= 0.0:
		push += current_drift
	if combatant.has_status(&"atraido"):
		var status: Dictionary = combatant.statuses[&"atraido"]
		var to: Vector3 = ((status.position as Vector3) - global_position).slide(Vector3.UP)
		if status.position != Vector3.ZERO and to.length() > 0.3:
			push += to.normalized() * minf(status.potency, PULL_MAX)
	if push != Vector3.ZERO:
		move_and_collide(push * delta)

func _jump() -> void:
	velocity.y = JUMP_SPEED
	_buffer = 0.0
	_coyote = 0.0
	_fall_speed = 0.0
	jumped.emit()
	QuestService.notify(&"tutorial_action", &"saltar")
	AudioService.play(&"salto")
	EventBus.noise_made.emit(global_position, 6.0, self)

func _start_dodge(wish: Vector3) -> void:
	if dodge_left > 0.0 or modo_vuelo:
		return
	var cost := Formulas.DODGE_COST * maxf(0.2, 1.0 + combatant.stats.get_stat(&"costo_esquiva_pct") / 100.0)
	if not combatant.spend_stamina(cost):
		return
	_dodge_dir = wish.normalized() if wish.length_squared() > 0.01 else Basis(Vector3.UP, look_yaw).z
	dodge_left = DODGE_TIME
	combatant.dodge_time = DODGE_IFRAMES
	combat.cancel()
	dodged.emit()
	QuestService.notify(&"tutorial_action", &"esquivar")
	AudioService.play(&"esquiva")

## Sube escalones de hasta STEP_HEIGHT: prueba arriba-adelante-abajo antes de mover.
func _step_up(delta: float, height := STEP_HEIGHT) -> void:
	var motion := Vector3(velocity.x, 0.0, velocity.z) * delta
	if motion.length_squared() < 0.000001:
		return
	var from := global_transform
	var hit := KinematicCollision3D.new()
	if not test_move(from, motion, hit) or hit.get_normal().y > cos(floor_max_angle):
		return
	var up := from.translated(Vector3.UP * height)
	# Avanzar al menos el radio para apoyar sobre el escalón y no sobre su canto.
	var forward := motion.normalized() * maxf(motion.length(), 0.12)
	if test_move(from, Vector3.UP * height) or test_move(up, forward):
		return
	var down := KinematicCollision3D.new()
	if not test_move(up.translated(forward), Vector3.DOWN * height, down) or down.get_normal().y < 0.7:
		return
	var rise := height + down.get_travel().y
	if rise > 0.02:
		global_position.y += rise
		head.on_step(rise)
		if rise > 0.28:
			vaulted.emit()

func _after_move(delta: float) -> void:
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		_land(_fall_speed)
	if on_floor:
		_fall_speed = 0.0
	_air = 0.0 if on_floor else _air + delta
	_was_on_floor = on_floor
	var flat := Vector2(velocity.x, velocity.z).length()
	if on_floor and dodge_left <= 0.0 and flat > 0.6:
		var before := floorf(stride)
		var go := Basis(Vector3.UP, -look_yaw) * velocity
		stride += flat * delta / step_length() * (-1.0 if not riding.active() and _backwards(go) else 1.0)
		_walked += flat * delta
		if _walked > 4.0:
			_walked = 0.0
			QuestService.notify(&"tutorial_action", &"mover")
		if riding.active(): # los pasos son del animal
			return
		if floorf(stride) != before:
			_footstep()

func _land(speed: float) -> void:
	if combatant.clock < combatant.procs.get(&"pluma",0.0):
		combatant.procs.erase(&"pluma")
		return
	if speed < 3.0:
		return
	if speed >= HARD_LANDING and _water == 0:
		_recover = clampf((speed - HARD_LANDING) * 0.05 + 0.2, 0.2, 0.6)
		EnemyFx.impact(self, global_position + Vector3.UP * 0.08, Vector3.UP, &"tierra", true)
	landed.emit(speed)
	AudioService.play(&"aterrizaje", null, 0.06, linear_to_db(clampf(speed / 10.0, 0.3, 1.0)))
	EventBus.noise_made.emit(global_position, clampf(speed, 4.0, 16.0), self)
	var safe := FALL_SAFE_SPEED + (0.0 if not riding.active() else (100.0 if riding.id in [&"pantera", &"grifo"] else 5.0))
	if speed > safe and _water == 0:
		var hit := HitInfo.make(null, combatant.max_health() * (speed - safe) * FALL_DAMAGE, &"fisico", [&"dot", &"caida"])
		hit.can_crit = false
		hit.blockable = false
		hit.dodgeable = false
		combatant.receive(hit)

func _footstep() -> void:
	var surface := surface_type()
	footstep.emit(surface)
	AudioService.play(StringName("paso_%s" % surface), null, 0.08, (-4.0 if sprinting else -9.0) + float(weight()[0]))
	if combatant.clock >= combatant.procs.get(&"velo_ninja", 0.0):
		EventBus.noise_made.emit(global_position, 10.0 if sprinting else 5.0, self)

## Metadato `superficie` del collider pisado; si no, Region.surface_at(x, z).
func surface_type() -> StringName:
	if _water > 0:
		return &"agua"
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var body := c.get_collider() as Node
		if body == null or c.get_normal().y < 0.5:
			continue
		if body.has_meta(&"superficie"):
			return StringName(body.get_meta(&"superficie"))
		var n := body
		while n:
			if n.has_method(&"surface_at"):
				return StringName(n.call(&"surface_at", global_position.x, global_position.z))
			n = n.get_parent()
	return &"piedra"

## Las áreas de agua van en la capa 8 (gatillo) y en el grupo "agua".
func _on_area(area: Area3D, change: int) -> void:
	if area.is_in_group(&"agua"):
		_water = maxi(0, _water + change)

# --- Muerte y reaparición ---

func _on_died() -> void:
	if discipline:
		discipline.end_form()
		discipline.chain = 0
		discipline.active_until = 0
		discipline.requested = false
	if dead or not combatant.dead:
		return
	dead = true
	combat.cancel()
	dodge_left = 0.0
	modo_vuelo = false
	velocity = Vector3.ZERO
	GameSession.set_in_combat(false)
	_death_left = RESPAWN_DELAY
	var ui := get_node_or_null(^"/root/UiManager")
	if ui and ResourceLoader.exists("res://scenes/ui/muerte.tscn"):
		_death_left = -1.0
		# Con HUD la abre él (con lo perdido) tras un instante; abrirla dos veces la reabría ya vivo.
		if ui.get("_hud") == null:
			ui.call(&"open", &"muerte", {})

func _tick_dead(delta: float) -> void:
	velocity += get_gravity() * delta
	velocity.x = 0.0
	velocity.z = 0.0
	move_and_slide()
	if _death_left > 0.0:
		_death_left -= delta
		if _death_left <= 0.0:
			respawn()

## Aparece en un lugar nuevo, quieto: la caída que traía no cuenta al llegar.
func place(at: Transform3D) -> void:
	global_transform = at
	look_yaw = rotation.y
	velocity = Vector3.ZERO
	_fall_speed = 0.0
	_was_on_floor = true
	_knock = Vector3.ZERO
	combat.cancel()
	reset_physics_interpolation()
	_body_yaw = look_yaw
	_pivot = 0.0
	head.snap()
	_firm = at

## Red de seguridad: si algo te deja bajo tierra o cayendo sin fin, volvés al último lugar firme. No mata.
func _rescue() -> void:
	if modo_vuelo:
		return
	if is_on_floor() and velocity.length() < 12.0:
		if global_position.distance_to(_firm.origin) > 4.0:
			_firm = global_transform
		return
	var ground := World.ground_y(global_position)
	var lost := global_position.y < ground - 2.0 if ground > -INF else global_position.y < _firm.origin.y - 40.0
	if lost:
		# Bajo el terreno se sale por arriba; si el último lugar firme quedó cerca, ahí.
		var to := _firm
		if ground > -INF and Vector2(global_position.x - to.origin.x, global_position.z - to.origin.z).length() > 12.0:
			to.origin = Vector3(global_position.x, ground + 0.1, global_position.z)
		place(to)

## La penalización de recursos ya la aplicó GameSession al morir.
func respawn() -> void:
	if not dead:
		return
	dead = false
	place(respawn_point)
	look_pitch = 0.0
	combatant.refill()
	if combatant.hero_class == "Guerrero":
		combatant.mana = 0.0
	EventBus.player_respawned.emit()
