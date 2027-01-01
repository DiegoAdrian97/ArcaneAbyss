class_name Enemy
extends CharacterBody3D
## Enemigo genérico: sentidos, máquina de estados, navegación, ataques por datos, reacciones y muerte.
## Los arquetipos con reglas propias heredan y redefinen los ganchos (filter_hit, tick_extra…).

signal state_changed(state: StringName)

const TURBAL := preload("res://src/enemies/turbal_attacks.gd")
const VIDRIERA := preload("res://src/enemies/vidriera_attacks.gd")
const ASTILLERO := preload("res://src/enemies/astillero/maniobras.gd")
const SALINAS := preload("res://src/enemies/salinas/mareas.gd")
const TEATRO := preload("res://src/enemies/teatro/focos.gd")
const HUERTA := preload("res://src/enemies/huerta/circuito.gd")
const BATAN := preload("res://src/enemies/batan/recuerdos.gd")
const POZO := preload("res://src/enemies/pozo/minutero.gd")
const LENTES := preload("res://src/enemies/lentes/destellos.gd")
const ADUANA := preload("res://src/enemies/aduana/peaje.gd")
const CORONA := preload("res://src/enemies/corona/erupcion.gd")
const COLMENAR := preload("res://src/enemies/colmenar/enjambre.gd")
const IMPRENTA := preload("res://src/enemies/imprenta/plancha.gd")
const FARO := preload("res://src/enemies/faro/canto.gd")
const VIOLINES := preload("res://src/enemies/violines/tension.gd")
const NUBES := preload("res://src/enemies/nubes/colada.gd")
const CENIT := preload("res://src/enemies/cenit/optica.gd")
const JUNCO := preload("res://src/enemies/junco/coccion.gd")
const POSTAL := preload("res://src/enemies/eco/ataques_postales.gd")
const CALCINADA := preload("res://src/enemies/calcinada_attacks.gd")
const ALUD := preload("res://src/enemies/alud_attacks.gd")
const CONTRAFUERTE := preload("res://src/enemies/contrafuerte_attacks.gd")
const BLASON := preload("res://src/enemies/blason/particiones.gd")
const RESACA := preload("res://src/enemies/ultima_pieza/resaca.gd")
const MITAD := preload("res://src/enemies/reparto/mitad.gd")
const VIA := preload("res://src/enemies/rieles/via.gd")
const RECLAMO := preload("res://src/enemies/senuelos/reclamo.gd")
const HELADA := preload("res://src/enemies/hielo/helada.gd")
const MUDANZA := preload("res://src/enemies/andariega/mudanza.gd")
const SIEMBRA := preload("res://src/enemies/vivero/siembra.gd")
const ESTATUAS := preload("res://src/enemies/kermes/estatuas.gd")
const QUEMA := preload("res://src/enemies/fuego_viejo/quema.gd")
const PRONOSTICO := preload("res://src/enemies/manana/pronostico.gd")
const HELD := 0.15 ## Lo que camina un enemigo mientras la gravedad lo tiene agarrado.
const STATES: Array[StringName] = [&"aparicion", &"patrulla", &"alerta", &"persecucion", &"ataque", &"recuperacion", &"retirada", &"aturdido", &"muerte"]
const GRAVITY := 16.0
const SLEEP_DIST := 70.0
const FAR_DIST := 30.0
## Simulación por bandas de distancia: 0-20, 20-45, 45-90, 90-150 y 150+ m. A partir de SLEEP_DIST ya duerme.
const BAND_EDGES: Array[float] = [20.0, 45.0, 90.0, 150.0]
const BAND_SLACK := 3.0 ## para no saltar de banda yendo y viniendo sobre el borde
const BAND_THINK: Array[float] = [0.0, 0.075, 0.25, 0.5, 0.5] ## cada cuánto decide
const BAND_POSE: Array[float] = [0.0, 0.05, 0.12, 0.3, 0.3] ## cada cuánto se mueve el esqueleto (0 = siempre)
const BAND_MOVE: Array[int] = [1, 1, 3, 6, 6] ## cada cuántos cuadros resuelve la física
const BAND_REPATH: Array[float] = [0.2, 0.45, 1.0, 2.0, 2.0]
## Rutas nuevas por cuadro entre todos: pedirlas juntas era lo que trababa las oleadas.
const REPATHS_PER_FRAME := 3
const LEASH := 34.0
const GROUP_RADIUS := 14.0
var solitary := false
const STAGGER_TIME := 0.9
## Tras tambalear o ser interrumpido no se lo puede volver a cortar por este tiempo.
const STAGGER_GUARD := 4.0

var def: EnemyDefinition
var combatant: EnemyCombatant
var level: int = 1
var display_name: String = ""
## Id único persistente (spawner) o vacío.
var uid: StringName
var group_id: StringName
var affixes: Array[StringName] = []
var elite: bool = false
var home: Vector3
var leash: float = LEASH
var rng := RandomNumberGenerator.new()

var state: StringName = &"patrulla"
var state_time: float = 0.0
## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var target: Combatant:
	get:
		return target if is_instance_valid(target) else null
var last_seen: Vector3
var attack: Dictionary = {}
## Contador de ciclos de ataque completos (tests y telemetría).
var attacks_done: Dictionary = {}

## Multiplicadores de élites, jefes y auras.
var damage_mult: float = 1.0
var speed_factor: float = 1.0
var cooldown_factor: float = 1.0
## Estos dos los recalcula cada tick quien los otorga (comandante).
var buff_damage: float = 1.0
var buff_speed: float = 1.0
var turn_speed: float = 8.0
var stagger_time: float = STAGGER_TIME
var quadruped: bool = false
## De una oleada que ataca la aldea: las ciudades no lo frenan.
var raider: bool = false
var flying: bool = false

var model: Node3D
var anim: AnimationPlayer
var nav: NavigationAgent3D
var overlay: ShaderMaterial
var tint := Color.BLACK

var _cooldowns: Dictionary = {}
var _global_cd: float = 0.0
var _released: bool = false
var _locked: Vector3
var _lunge_dir: Vector3
var _lunge_hit: Dictionary = {}
var _telegraph: Telegraph
var _poise: float = 0.0
var _stagger_guard: float = 0.0
var _knock: Vector3
var _desired: Vector3
var _safe: Vector3
var _lod_acc: float = 0.0
var _band := 0
var _stride := 1
var _pace := 0.0 ## velocidad real, suavizada
var _shadows: Array[GeometryInstance3D] = []
var _repath_at := 0.0
var _routed := false
static var _repath_frame := -1
static var _repaths := 0
var _pose_elapsed := 0.0
var _last_glow := -1.0
var _last_tint := Color.TRANSPARENT
var _brain_step: float = 0.0
var _lost: float = 0.0
var _strafe: float = 1.0
var _patrol_goal: Vector3
var _patrol_pause := 0.0
var _steering_goal := Vector3.INF
var _steering_direct := false
var _steering_until := 0.0
var _stuck_time: float = 0.0
var _stuck_from: Vector3
var _sidestep: float = 0.0
var _retreated: bool = false
var _returning: bool = false
var _sense_cd: float = 0.0
var _bark_cd: float = 3.0
var _summons: Array[Enemy] = []
var _dead_time: float = 0.0
var _impact := Vector3.ZERO
var _visual_offset := Vector3.ZERO
var _tilt := Vector3.ZERO ## inclinación pedida por el último golpe (en espacio del enemigo)
var _tilt_now := Vector3.ZERO
var _wobble := 0.0 ## segundos de equilibrio perdido
var _death_element := &""
var _dissolving: Array[MeshInstance3D] = []

## Se ladea hacia donde lo empujan; tambaleando, además, busca el equilibrio.
func _lean(direction: Vector3, amount: float) -> void:
	var d := global_basis.inverse() * direction.slide(Vector3.UP).normalized()
	_tilt = Vector3(d.z, 0.0, -d.x) * amount

func _tilt_pose(delta: float) -> void:
	if not model or (_tilt.is_zero_approx() and _tilt_now.is_zero_approx() and _wobble <= 0.0):
		return
	model.basis = Basis.from_euler(_tilt_now).inverse() * model.basis
	_wobble = maxf(0.0, _wobble - delta)
	var sway := Vector3(sin(_wobble * 11.0), 0.0, cos(_wobble * 7.0)) * 0.13 * minf(_wobble, 1.0)
	_tilt_now = _tilt_now.lerp(_tilt + sway, 1.0 - exp(-16.0 * delta))
	_tilt *= exp(-(2.5 if _wobble > 0.0 else 8.0) * delta)
	if _wobble <= 0.0 and _tilt.length_squared() < 0.00001 and _tilt_now.length_squared() < 0.00001:
		_tilt = Vector3.ZERO
		_tilt_now = Vector3.ZERO
	model.basis = Basis.from_euler(_tilt_now) * model.basis

func _impact_pose(delta: float) -> void:
	_tilt_pose(delta)
	if not model or (_impact.is_zero_approx() and _visual_offset.is_zero_approx()):
		return
	model.position -= _visual_offset
	_visual_offset = _visual_offset.lerp(_impact,1.0-exp(-32.0*delta))
	_impact *= exp(-12.0*delta)
	if _visual_offset.length_squared() < 0.000001 and _impact.length_squared() < 0.000001:
		_visual_offset = Vector3.ZERO
		_impact = Vector3.ZERO
	model.position += _visual_offset

func _ready() -> void:
	add_to_group(&"enemies")
	collision_layer = 1 << 2
	collision_mask = 1 | 2 | 4 | SpellArea.BARRIER
	home = global_position
	_patrol_goal = home
	# Repartir las primeras decisiones en el tiempo sin alterar el RNG de botín.
	_patrol_pause = 0.2 + float(hash(uid) % 180) / 60.0
	_stuck_from = home
	_phase = posmod(hash([uid,home]), 60)
	rng.seed = hash([def.id, home, uid])
	_strafe = 1.0 if rng.randf() < 0.5 else -1.0
	EventBus.noise_made.connect(_on_noise)
	combatant.damaged.connect(_on_damaged)
	combatant.died.connect(_on_died)
	combatant.interrupted.connect(_on_interrupted)
	if state == &"aparicion":
		play(&"spawn")
		EnemyFx.burst(self, global_position + Vector3.UP * 0.3, Color(0.5, 0.4, 0.7), 20, 2.5)

# --- API ---

func facing() -> Vector3:
	return -global_basis.z

func cast_point() -> Vector3:
	var m: Node3D = model.find_child("boca_conjuro", true, false) as Node3D if model else null
	return m.global_position if m else global_position + Vector3.UP * 1.5 + facing() * 0.6

func attack_damage(a: Dictionary) -> float:
	return Formulas.enemy_damage(def.base_damage, level) * float(a.get("damage_mult", 1.0)) * damage_mult * buff_damage * (1.4 if affixes.has(&"berserker") and combatant.health < combatant.max_health() * 0.4 else 1.0)

func attack_statuses(a: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Dictionary in a.get("statuses", []):
		var d := s.duplicate()
		if d.has("dps"):
			d["potency"] = attack_damage(a) * float(d.dps)
		out.append(d)
	if affixes.has(&"glacial"):
		out.append({"id": &"helado", "seconds": 3.0, "potency": 35.0})
	return out

func is_dead() -> bool:
	return state == &"muerte"

## Fuerza el combate contra c (emboscadas, arenas).
func engage(c: Combatant) -> void:
	wake_simulation()
	if is_dead() or c == null or _out_of_reach(c):
		return
	target = c
	last_seen = c.world_position()
	_returning = false
	if state in [&"patrulla", &"alerta", &"retirada"]:
		_set_state(&"persecucion")

## A salvo: está adentro de una ciudad.
func _out_of_reach(c: Combatant) -> bool:
	if not combatant.boss and c.clock < c.procs.get(&"velo_ninja", 0.0):
		return true
	return not raider and Town.holds(c.world_position())

func alert(at: Vector3, source: Combatant = null) -> void:
	wake_simulation()
	if is_dead() or not raider and Town.holds(at) or state not in [&"patrulla", &"alerta"]:
		return
	last_seen = at
	if source:
		engage(source)
		return
	if state == &"patrulla":
		_set_state(&"alerta")
		EnemyFx.sound(self, sound_id("alerta"), global_position)

func play(logical: StringName, speed: float = 1.0) -> void:
	if anim == null:
		return
	if logical in [&"walk", &"run"]:
		logical = _gait(logical)
	var n: StringName = def.anim_map.get(logical, logical)
	if not anim.has_animation(n):
		return
	if anim.current_animation == n and anim.is_playing() and logical in [&"idle", &"walk", &"run"]:
		return
	if logical in [&"idle", &"walk", &"run"]:
		ClipMatch.play(anim, n, 0.2, speed)
	else:
		anim.play(n, 0.15, speed)

## Andar según lo que de verdad avanza (frenado, contra algo, empujado), con las patas a esa velocidad.
func _gait(asked: StringName) -> StringName:
	var mult := maxf(combatant.speed_mult(), 0.05)
	var moving := Vector2(velocity.x, velocity.z).length()
	_pace = lerpf(_pace, moving, 0.25)
	if combatant.boss or flying or def.move_speed <= 0.0 or def.run_speed <= 0.0 or _desired.is_zero_approx():
		return asked
	var natural := PackedFloat32Array([def.move_speed * mult, def.run_speed * mult])
	var pick := ClipMatch.gait(_pace, natural)
	var got: StringName = [&"walk", &"run"][pick]
	if not anim.has_animation(def.anim_map.get(got, got)):
		return asked
	var now := 1 if anim.current_animation == String(def.anim_map.get(&"run", &"run")) else 0
	if pick != now and absf(log(_pace / natural[0]) - log(natural[1] / natural[0]) * 0.5) < 0.12: # justo en el medio no va y viene
		pick = now
		got = [&"walk", &"run"][now]
	anim.speed_scale = mult * clampf(_pace / natural[pick], 0.6, 1.4)
	return got

## Voces prestadas: principio del id -> de quién es la voz.
const VOICES := {"devorador": "arcanista", "guardia": "inquisidor", "capitan": "inquisidor", "gran": "inquisidor", "adepto": "hechicero", "archimaga": "hechicero",
	"primer": "arcanista", "madre": "madre_ecos",
	"bandolero": "inquisidor", "bandolera": "inquisidor", "bruto": "inquisidor", "fiera": "acechador", "toro": "guardian"}

func sound_id(kind: String) -> String:
	var base := String(def.id).get_slice("_", 0)
	if not def.attacks.is_empty() and def.attacks[0].get("shape") == &"cenit":
		match base:
			"ciervo", "cabra", "centinela": base = "guardian"
			"medusa", "sierpe", "pez": base = "espectro"
			"lobo", "topo", "liebre", "mantis", "milano": base = "acechador"
			"custodio": pass
			_: base = "hechicero"
	base = VOICES.get(base, base)
	return "%s_%s" % [base, kind]

# --- Ganchos ---

## Devuelve false para anular el golpe. Puede modificar hit.amount.
func filter_hit(hit: HitInfo) -> bool:
	# Desde adentro de la ciudad no se caza a los de afuera, que no pueden responder.
	if is_instance_valid(hit.source) and not raider and Town.holds(hit.source.world_position()) and not Town.holds(global_position):
		return false
	if hit.tags.has(&"proyectil") and state == &"persecucion" and not def.boss and (quadruped or def.archetype == &"humano") and combatant.clock >= float(get_meta(&"dodge_cd", 0.0)) and rng.randf() < 0.12:
		var escape := global_position + facing().cross(Vector3.UP) * _strafe * 1.7
		if _clear_step(escape):
			set_meta(&"dodge_cd", combatant.clock + 7.0)
			_tactical_goal = escape
			_tactical_until = combatant.clock + 0.35
			return false
	if not hit.tags.has(&"dot") and _can_guard():
		hit.amount *= 0.7
		EnemyFx.burst(self,combatant.aim_point(),Color.LIGHT_SKY_BLUE,5,1.0)
	if def.tags.has(&"escudo") and not hit.tags.has(&"dot") and state != &"aturdido" and is_frontal(hit):
		hit.amount *= 0.55
	if affixes.has(&"acorazado") and not hit.tags.has(&"dot") and not has_meta(&"rota"):
		hit.amount *= 0.5
		var strikes := int(get_meta(&"placas", 0)) + 1
		set_meta(&"placas", strikes)
		if strikes >= 4:
			set_meta(&"rota", true)
			EnemyFx.burst(self, global_position + Vector3.UP, Color.SILVER, 16, 2.5)
	if affixes.has(&"blindado") and not hit.tags.has(&"dot"):
		hit.amount *= 0.65
	if affixes.has(&"espejado") and hit.tags.has(&"proyectil") and is_instance_valid(hit.source) and rng.randf() < 0.35:
		var dir := hit.source.aim_point() - combatant.aim_point()
		EnemyProjectile.fire(self, combatant, combatant.aim_point() + dir.normalized(), dir, 16.0,
			Formulas.enemy_damage(def.base_damage, level), hit.element)
		return false
	return true

func tick_extra(_delta: float) -> void:
	pass

func on_dealt(r: HitResult, c: Combatant, _a: Dictionary) -> void:
	if r.final > 0.0 and not r.killed and combatant.clock >= _interrupt_ready and EnemyAttacks.shape(_a) in [&"charge",&"lunge",&"arc"] and EnemyAttacks.is_strong(_a) and is_instance_valid(c) and c.body() is Player:
		var player := c.body() as Player
		if player.caster and is_instance_valid(player.caster.channel):
			player.caster.stop_channel()
			_interrupt_ready = combatant.clock + 10.0
	if affixes.has(&"vampirico") and r.final > 0.0:
		combatant.heal(r.final * 1.5)
	if r.parried and not combatant.boss and is_instance_valid(c):
		_stagger()

## "pressed": solo se usa si el objetivo está encima (parpadeo de escape).
func can_use(a: Dictionary) -> bool:
	if a.get("pressed", false):
		return target != null and global_position.distance_to(target.world_position()) < 4.5
	return true

## El golpe viene desde delante (por dirección de viaje o posición del atacante).
func is_frontal(hit: HitInfo) -> bool:
	var d := hit.direction
	if d == Vector3.ZERO and is_instance_valid(hit.source):
		d = global_position - hit.source.world_position()
	d.y = 0.0
	return d.length_squared() > 0.001 and facing().dot(-d.normalized()) > 0.3

# --- Bucle ---

var _mind_until := 0.0
var _mind_ready := 0.0
var _phantom := Vector3.ZERO
var _lifted := false

func controlled() -> bool:
	return combatant.clock < _mind_until and not is_dead()

func break_control() -> String:
	if combatant.clock >= _mind_until or is_dead():
		return ""
	_mind_until = combatant.clock
	if _lifted:
		velocity.y = -12.0
		return "slam"
	return "panic"

func mind_control(lift: bool, decoy := Vector3.INF) -> void:
	wake_simulation()
	if combatant.boss or is_dead() or combatant.clock < _mind_ready:
		return
	_cancel_attack()
	_set_state(&"alerta")
	_lifted = lift
	_mind_until = combatant.clock + (1.5 if lift else 3.0)
	_mind_ready = _mind_until + 4.0
	_phantom = global_position + global_basis.x * 3.0 if decoy == Vector3.INF else decoy
	if not lift:
		EnemyFx.burst(self, _phantom + Vector3.UP, Color(0.68, 0.28, 1.0), 24)

var sleep_since := -1.0
var sleep_queued := false
var _phase := 0

func can_sleep() -> bool:
	return state == &"patrulla" and not target and not raider and not combatant.boss and not combatant.dead and combatant.statuses.is_empty() and combatant.clock >= _mind_until and combatant.health >= combatant.max_health() and _knock.is_zero_approx()

func wake_simulation() -> void:
	if sleep_since < 0.0:
		return
	if is_instance_valid(World.current):
		combatant.clock += maxf(0.0, World.current._sim_clock - sleep_since)
	sleep_since = -1.0
	set_physics_process(true)
	combatant.set_physics_process(true)

func _physics_process(delta: float) -> void:
	var cam_dist := _player_distance()
	_impact_pose(delta)
	if is_dead():
		if anim and anim.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL:
			anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
		_tick_death(delta)
		return
	if combatant.clock < _mind_until:
		if _lifted:
			velocity = Vector3.UP * (4.0 if _mind_until - combatant.clock > 1.0 else 0.0)
			move_and_slide()
		else:
			_desired = (_phantom - global_position).slide(Vector3.UP).limit_length(1.0) * 2.0
			_move(delta)
		return
	if nav and not combatant.boss:
		var avoid := cam_dist <= SLEEP_DIST and (state != &"patrulla" or cam_dist < 28.0)
		if nav.avoidance_enabled != avoid:
			nav.avoidance_enabled = avoid
			_safe = Vector3.ZERO
	if cam_dist > SLEEP_DIST:
		if cam_dist > 80.0 and is_instance_valid(World.current) and is_instance_valid(World.current.player) and can_sleep():
			if anim:
				anim.active = false
			World.current.park_enemy(self)
			return
		if target or state in [&"alerta", &"retirada"]:
			_forget()
		if anim:
			anim.active = false # con velocidad 0 igual se evalúa el esqueleto en cada cuadro
		return
	# El jefe y el que te está pegando, siempre a pleno.
	var hot := combatant.boss or state == &"ataque" or state == &"recuperacion"
	_set_band(band_for(cam_dist, _band))
	var band := 0 if hot else _band
	if anim:
		var every := BAND_POSE[band]
		if not hot and not Encuadre.ve(self, global_position):
			every = maxf(every, Encuadre.POSE)
		if every > 0.0:
			_pose_elapsed += delta
			if anim.callback_mode_process != AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL:
				anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			if _pose_elapsed >= every:
				anim.advance(_pose_elapsed)
				_pose_elapsed = 0.0
		elif anim.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL:
			anim.advance(_pose_elapsed)
			anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
			_pose_elapsed = 0.0
		if not anim.active:
			anim.active = true
	_lod_acc += delta
	var resting := state == &"patrulla" and not target and not combatant.boss and not raider
	var interval := BAND_THINK[band] * AiBudget.stretch(band)
	if band == 0 and resting and cam_dist > 18.0:
		interval = 0.075
	# Escalonado: cada uno decide en su cuadro.
	var waiting := _lod_acc < interval
	if interval > 0.0:
		var stride := maxi(1, roundi(interval * Engine.physics_ticks_per_second))
		waiting = (Engine.get_physics_frames() + _phase) % stride != 0 and _lod_acc < interval * 1.5
	if not waiting and not AiBudget.grant(hot, _lod_acc):
		waiting = true
	_stride = BAND_MOVE[band]
	var moves := _stride == 1 or (Engine.get_physics_frames() + _phase) % _stride == 0
	if waiting:
		# Una patrulla inmóvil y apoyada no necesita resolver colisiones a 60 Hz.
		if not moves or state == &"patrulla" and is_on_floor() and _desired.is_zero_approx() and _knock.is_zero_approx() and not raider:
			return
		_move(delta * _stride)
		return
	_brain_step = _lod_acc
	_lod_acc = 0.0
	if anim:
		anim.speed_scale = combatant.speed_mult()
	_think(_brain_step)
	AiBudget.done()
	if moves:
		_move(delta * _stride)
	_update_overlay()

## Banda de una distancia; se vuelve a una más cercana recién `BAND_SLACK` metros adentro.
static func band_for(dist: float, was: int = 0) -> int:
	var band := 0
	while band < BAND_EDGES.size() and dist >= BAND_EDGES[band]:
		band += 1
	if band < was and dist > BAND_EDGES[was - 1] - BAND_SLACK:
		return was
	return band

## De lejos (45 m en adelante) no proyecta sombra.
func _set_band(band: int) -> void:
	if band == _band:
		return
	var far := band >= 2
	if far != (_band >= 2) and model:
		if _shadows.is_empty():
			for n: Node in model.find_children("*", "GeometryInstance3D", true, false):
				if (n as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
					_shadows.append(n)
		for g in _shadows:
			if is_instance_valid(g):
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if far else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_band = band

## Turno para pedir una ruta nueva: con tope por cuadro y una pausa según la banda.
func _may_repath() -> bool:
	if not _routed: # la primera no espera
		_routed = true
		return true
	if combatant.clock < _repath_at:
		return false
	var frame := Engine.get_physics_frames()
	if frame != _repath_frame:
		_repath_frame = frame
		_repaths = 0
	if _repaths >= REPATHS_PER_FRAME:
		return false
	_repaths += 1
	_repath_at = combatant.clock + BAND_REPATH[_band]
	return true

## El jugador quedó demasiado lejos para verlo: vuelve a su puesto sin simular el camino.
func _forget() -> void:
	_cancel_attack()
	target = null
	_returning = false
	global_position = home
	velocity = Vector3.ZERO
	combatant.refill()
	_set_state(&"patrulla")

func _think(delta: float) -> void:
	_tick_timers(delta)
	_apply_auras()
	if combatant.has_status(&"congelado") or combatant.has_status(&"aturdido"):
		_desired = Vector3.ZERO
		if state == &"ataque":
			_cancel_attack()
		if state != &"aturdido":
			_set_state(&"aturdido")
		return
	if target and (not is_instance_valid(target) or not target.is_alive()):
		target = null
		_cancel_attack()
		_set_state(&"retirada")
		_returning = true
	if target and _out_of_reach(target): # cruzó la entrada de una ciudad: lo pierde y vuelve a su puesto
		target = null
		_cancel_attack()
		_set_state(&"retirada")
		_returning = true
	EliteAffixes.tick(self, delta)
	tick_extra(delta)
	state_time += delta
	match state:
		&"aparicion":
			_desired = Vector3.ZERO
			if state_time >= 1.0:
				_set_state(&"persecucion" if target else &"patrulla")
		&"patrulla": _patrol(delta)
		&"alerta": _investigate(delta)
		&"persecucion": _chase(delta)
		&"ataque": _attacking(delta)
		&"recuperacion":
			_desired = Vector3.ZERO
			if state_time >= float(attack.get("recover", 0.8)):
				attacks_done[attack.get("id", "")] = int(attacks_done.get(attack.get("id", ""), 0)) + 1
				_set_state(&"persecucion" if target else &"patrulla")
		&"retirada": _retreat(delta)
		&"aturdido":
			_desired = Vector3.ZERO
			if state_time >= stagger_time and not combatant.has_status(&"aturdido"):
				_set_state(&"persecucion" if target else &"alerta")

func _tick_timers(delta: float) -> void:
	for k: Variant in _cooldowns:
		_cooldowns[k] -= delta
	_global_cd -= delta
	_stagger_guard -= delta
	_bark_cd -= delta
	_sense_cd -= delta
	_poise = maxf(0.0, _poise - def.poise * 0.25 * delta)

func _set_state(s: StringName) -> void:
	if state == s or state == &"muerte":
		return
	if state == &"ataque" and s != &"recuperacion":
		AttackTokens.release(self)
	state = s
	state_time = 0.0
	if s == &"aturdido":
		play(&"stagger")
	state_changed.emit(s)

# --- Sentidos ---

func can_see(c: Combatant) -> bool:
	var d := c.world_position() - global_position
	var dist := d.length()
	var night := Lantern.is_night(GameSession.world.hour)
	var nocturnal := quadruped or def.archetype == &"espectro"
	var visibility := 1.12 if night and nocturnal else (0.8 if night and not def.boss else 1.0)
	if dist > def.sight_range * visibility:
		return false
	if dist > 2.5 and facing().angle_to(Vector3(d.x, 0, d.z).normalized()) > deg_to_rad(def.sight_angle * 0.5):
		return false
	return EnemyFx.clear_line(get_world_3d(), global_position + Vector3.UP * 1.4, c.aim_point())

func _sense() -> void:
	if _sense_cd > 0.0:
		return
	_sense_cd = 0.2
	for c: Combatant in EnemyAttacks.hostiles(get_tree()):
		if not _out_of_reach(c) and can_see(c):
			_alert_group(c)
			return

func _alert_group(c: Combatant) -> void:
	var was_idle := state in [&"patrulla", &"alerta"]
	engage(c)
	if not was_idle:
		return
	EnemyFx.sound(self, sound_id("alerta"), global_position)
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		var e := n as Enemy
		if e and e != self and not e.is_dead() and e.state in [&"patrulla", &"alerta"]:
			var same := group_id != &"" and e.group_id == group_id
			if same or e.global_position.distance_to(global_position) <= (6.0 if solitary or e.solitary else GROUP_RADIUS):
				e.engage(c)

func _on_noise(pos: Vector3, radius: float, source: Node) -> void:
	if state not in [&"patrulla", &"alerta"] or source == self:
		return
	if global_position.distance_to(pos) <= minf(radius, def.hearing_range * 2.0) + def.hearing_range * 0.5:
		alert(pos)

# --- Estados ---

func _patrol(delta: float) -> void:
	if quadruped and not def.boss and GameSession.world.hour >= 11.0 and GameSession.world.hour < 15.0 and _player_distance() > 4.0:
		_desired = Vector3.ZERO
		play(&"idle")
		return
	_sense()
	if state != &"patrulla":
		return
	_patrol_pause = maxf(0.0, _patrol_pause - delta)
	if _patrol_pause <= 0.0 and (_flat_gap(_patrol_goal) < 1.0 or state_time > 8.0):
		state_time = 0.0
		if has_meta(&"camp"):
			var camp: Vector3 = get_meta(&"camp")
			var sentry := int(GameSession.world.hour / 4.0) % 2 == int(get_meta(&"watch"))
			var radius := 6.0 if sentry else 1.8
			var spot := camp + Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU) * radius
			_patrol_goal = spot if spot.distance_to(home) < leash and not Town.holds(spot) else home
			_patrol_pause = 0.0 if sentry else rng.randf_range(2.0, 5.0)
		elif rng.randf() < 0.6:
			var radius := minf(leash * 0.5, 9.0 if quadruped and Lantern.is_night(GameSession.world.hour) else 5.0)
			_patrol_goal = home + Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU) * rng.randf_range(1.0, radius)
		else:
			_patrol_goal = global_position
			_patrol_pause = rng.randf_range(1.5, 4.0)
	var goal := _patrol_pause <= 0.0 and _flat_gap(_patrol_goal) >= 1.0
	_go(_patrol_goal, def.move_speed if goal else 0.0)
	play(&"walk" if goal else &"idle")

func _investigate(_delta: float) -> void:
	_sense()
	if state != &"alerta":
		return
	var far := global_position.distance_to(last_seen) > 1.5
	_go(last_seen, def.move_speed * 1.4 if far else 0.0)
	_turn_to(last_seen, _brain_step)
	play(&"walk" if far else &"taunt")
	if state_time > 6.0:
		_set_state(&"patrulla")

var _protector: Enemy
var _guard_until := 0.0
var _interrupt_ready := 0.0

func _can_guard() -> bool:
	return combatant.clock < _guard_until and is_instance_valid(_protector) and _protector.state in [&"persecucion",&"ataque",&"recuperacion"] and not _protector.controlled() and _protector.target == target and global_position.distance_squared_to(_protector.global_position) < 9.0 and EnemyFx.clear_line(get_world_3d(),combatant.aim_point(),_protector.combatant.aim_point())

var _cover_until := 0.0
var _tactical_until := 0.0
var _tactical_goal := Vector3.ZERO
var _next_tactics := 0.0

func _tactics(tp: Vector3, dist: float) -> void:
	if combatant.clock < _next_tactics or def.boss or controlled():
		return
	_next_tactics = combatant.clock + rng.randf_range(1.4, 2.4)
	var away := (global_position - tp).slide(Vector3.UP).normalized()
	var side := away.cross(Vector3.UP) * _strafe
	var archer := def.id == &"bandolera" or String(def.atuendo.get("arma","")).begins_with("arco")
	var mage := def.archetype == &"hechicero" or def.id == &"adepto_circulo"
	var tank := def.archetype == &"guardian" or def.tags.has(&"escudo")
	var medic := def.id == &"adepto_circulo"
	var ward: Enemy
	var lowest := 0.8
	var flank := 0
	if tank or medic or (not solitary and def.attack_range < 4.0 and dist > 4.0 and dist < 9.0):
		for node in get_tree().get_nodes_in_group(&"enemies"):
			var other := node as Enemy
			if not other or other == self or other.is_dead() or other.def.boss or other.controlled() or other.global_position.distance_squared_to(global_position) > 100.0:
				continue
			if other.target != target:
				continue
			if not other.solitary and other.def.attack_range < 4.0 and other.get_instance_id() < get_instance_id():
				flank += 1
			if not (medic or tank):
				continue
			var ally := other.combatant
			var ratio := ally.health / maxf(1.0,ally.max_health())
			if ratio < lowest and EnemyFx.clear_line(get_world_3d(),combatant.aim_point(),ally.aim_point()):
				lowest = ratio
				ward = other
	if medic and ward and combatant.clock >= float(get_meta(&"heal_cd",0.0)):
		ward.combatant.heal(ward.combatant.max_health()*0.15)
		EnemyFx.burst(ward,ward.combatant.aim_point(),Color.SPRING_GREEN,16,1.8)
		set_meta(&"heal_cd",combatant.clock+9.0)
	if tank and ward and dist > 2.5 and ward.global_position.distance_to(tp) > 1.5:
		_tactical_goal = ward.global_position.move_toward(tp,1.25)
		ward._protector = self
		ward._guard_until = ward.combatant.clock + 2.6
	elif (mage or archer) and dist < minf(6.0,def.attack_range*0.65):
		_tactical_goal = EnemyFx.ground_point(get_world_3d(),global_position + away*3.5 + side)
		if absf(_tactical_goal.y-global_position.y)>1.35 or not EnemyFx.clear_line(get_world_3d(),global_position+Vector3.UP,_tactical_goal+Vector3.UP):
			return
	elif (archer or mage) and dist > 5.0:
		var retreating := (mage and (not _has_ready_attack() or combatant.health < combatant.max_health()*0.45)) or (combatant.health < combatant.max_health()*0.45 and _global_cd > 0.0)
		if mage and not retreating:
			return
		var best := -1.0
		for offset: Vector3 in [side, -side, away]:
			var ground := EnemyFx.ground_point(get_world_3d(), global_position + offset * 3.0)
			if absf(ground.y - global_position.y) > 1.4 or not EnemyFx.clear_line(get_world_3d(), global_position + Vector3.UP, ground + Vector3.UP):
				continue
			var covered := not EnemyFx.clear_line(get_world_3d(), ground + Vector3.UP, target.aim_point())
			if covered != retreating:
				continue
			var score := ground.y - global_position.y
			if score > best:
				best = score
				_tactical_goal = ground
		if best < 0.12 and not (retreating and best > -1.0):
			return
		if retreating and _tactical_goal.distance_to(home) < leash and (raider or not Town.holds(_tactical_goal)):
			_tactical_until = combatant.clock + clampf(_flat_gap(_tactical_goal)/maxf(def.run_speed,0.5),0.65,1.6)
			_cover_until = _tactical_until + 0.65
			return
	elif def.attack_range < 4.0 and dist > 4.0 and dist < 9.0 and not solitary:
		if flank == 0:
			return
		var wing := away.cross(Vector3.UP) * (1.0 if flank % 2 else -1.0)
		_tactical_goal = tp + wing * 2.5 + away * 0.8
	else:
		return
	if _tactical_goal.distance_to(home) < leash and (raider or not Town.holds(_tactical_goal)):
		_tactical_until = combatant.clock + 0.65

func _chase(delta: float) -> void:
	if target == null:
		_set_state(&"patrulla")
		return
	var tp := target.world_position()
	var dist := global_position.distance_to(tp)
	var sees := dist < def.sight_range * 1.3 and EnemyFx.clear_line(get_world_3d(), global_position + Vector3.UP * 1.4, target.aim_point())
	_lost = 0.0 if sees else _lost + delta
	if sees:
		last_seen = tp
	if global_position.distance_to(home) > leash or _lost > 8.0:
		target = null
		_returning = true
		_set_state(&"retirada")
		return
	if def.retreat_hp > 0.0 and not _retreated and combatant.health < combatant.max_health() * def.retreat_hp:
		_retreated = true
		for node in get_tree().get_nodes_in_group(&"enemies"):
			var helper := node as Enemy
			if helper and helper != self and helper.state == &"patrulla" and helper.global_position.distance_squared_to(global_position) < 144.0 and not helper.controlled():
				helper.engage(target)
				break
		_set_state(&"retirada")
		return
	_turn_to(tp, delta)
	if sees and combatant.clock >= _tactical_until:
		_tactics(tp, dist)
	if combatant.clock < _tactical_until and _flat_gap(_tactical_goal) > 0.45:
		_go(_tactical_goal, def.run_speed)
		play(&"run")
		return
	if not sees and combatant.clock < _cover_until and _flat_gap(_tactical_goal) < 0.8:
		_desired = Vector3.ZERO
		play(&"idle")
		return
	if sees and _global_cd <= 0.0 and _try_attack(dist):
		return
	_reposition(tp, dist, sees)

## Sin ficha o con todo en enfriamiento: rodea, se desplaza de costado y provoca, no se queda quieto.
func _reposition(tp: Vector3, dist: float, sees: bool) -> void:
	var want := def.attack_range
	var slack := 0.8
	if _has_ready_attack():
		# Con ficha libre entra hasta tener el golpe a tiro; sin ficha espera en un anillo más abierto.
		if AttackTokens.holders(_main_pool()).size() >= AttackTokens.limit(_main_pool()):
			want = maxf(def.attack_range + 2.0, 4.0)
		else:
			want = def.attack_range * 0.85
			slack = 0.1
	if not sees or dist > want + slack:
		_go(last_seen, def.run_speed)
		play(&"run")
		return
	var away := (global_position - tp)
	away.y = 0.0
	away = away.normalized()
	var side := away.cross(Vector3.UP) * _strafe
	var radial := away if dist < want - 1.0 else Vector3.ZERO
	_go(global_position + (side + radial * 1.4).normalized() * 2.0, def.move_speed * (1.5 if quadruped else 1.0))
	play(&"walk")
	if rng.randf() < 0.01:
		_strafe = -_strafe
	if _bark_cd <= 0.0:
		_bark_cd = rng.randf_range(3.0, 7.0)
		play(&"taunt")
		EnemyFx.sound(self, sound_id("idle"), global_position)

func _usable(a: Dictionary) -> bool:
	if Formulas.DIFFICULTIES.find(GameSession.difficulty) < int(a.get("min_diff", 0)):
		return false
	return _cooldowns.get(a.get("id", ""), 0.0) <= 0.0 and can_use(a)

func _has_ready_attack() -> bool:
	return def.attacks.any(func(a: Dictionary) -> bool: return _usable(a) and not EnemyAttacks.shape(a) in EnemyAttacks.SUPPORT_SHAPES)

func _main_pool() -> StringName:
	return EnemyAttacks.pool(def.attacks[0]) if not def.attacks.is_empty() else &"melee"

func _try_attack(dist: float) -> bool:
	var options: Array[Dictionary] = []
	var total := 0.0
	for a: Dictionary in def.attacks:
		if not _usable(a) or dist > float(a.get("range", 2.0)) or dist < float(a.get("min_range", 0.0)):
			continue
		if EnemyAttacks.shape(a) == &"summon" and _alive_summons() >= int(a.get("max", 3)):
			continue
		options.append(a)
		total += float(a.get("weight", 1.0))
	if options.is_empty():
		return false
	var roll := rng.randf() * total
	for a: Dictionary in options:
		roll -= float(a.get("weight", 1.0))
		if roll <= 0.0:
			return start_attack(a)
	return start_attack(options.back())

func start_attack(a: Dictionary) -> bool:
	if not combatant.boss and not EnemyAttacks.shape(a) in EnemyAttacks.SUPPORT_SHAPES:
		if not AttackTokens.acquire(self, EnemyAttacks.pool(a)):
			return false
	attack = a
	_released = false
	_lunge_hit.clear()
	_locked = target.world_position() if target else global_position + facing() * 2.0
	_set_state(&"ataque")
	var w := EnemyAttacks.windup(a)
	play(StringName(a.get("anim", "attack_a")), 1.0 / maxf(w, 0.3))
	var col := EnemyFx.color(StringName(a.get("element", "fisico")))
	overlay.set_shader_parameter(&"glow_color", col)
	if EnemyAttacks.is_strong(a):
		EnemyFx.sound(self, EnemyAttacks.warning_sound(a), global_position)
	_telegraph = _make_telegraph(a, col, w)
	return true

func _make_telegraph(a: Dictionary, col: Color, w: float) -> Telegraph:
	var to := _locked - global_position
	var reach := float(a.get("range", 2.0))
	match EnemyAttacks.shape(a):
		&"pantano":
			return PantanoAttacks.telegraph(self, a, to, col, w)
		&"turbal":
			return TURBAL.telegraph(self, a, to, col, w)
		&"vidriera":
			return VIDRIERA.telegraph(self, a, to, col, w)
		&"aparejo":
			return ASTILLERO.telegraph(self, a, to, col, w)
		&"marea":
			return SALINAS.telegraph(self, a, to, col, w)
		&"foco":
			return TEATRO.telegraph(self, a, to, col, w)
		&"circuito":
			return HUERTA.telegraph(self, a, to, col, w)
		&"recuerdo":
			return BATAN.telegraph(self, a, to, col, w)
		&"minutero":
			return POZO.telegraph(self, a, to, col, w)
		&"lente":
			return LENTES.telegraph(self, a, to, col, w)
		&"peaje":
			return ADUANA.telegraph(self, a, to, col, w)
		&"erupcion":
			return CORONA.telegraph(self, a, to, col, w)
		&"enjambre":
			return COLMENAR.telegraph(self, a, to, col, w)
		&"tipografia":
			return IMPRENTA.telegraph(self, a, to, col, w)
		&"sonar":
			return FARO.telegraph(self, a, to, col, w)
		&"cordaje":
			return VIOLINES.telegraph(self, a, to, col, w)
		&"colada":
			return NUBES.telegraph(self, a, to, col, w)
		&"cenit":
			return CENIT.telegraph(self, a, to, col, w)
		&"coccion":
			return JUNCO.telegraph(self, a, to, col, w)
		&"postal":
			return POSTAL.telegraph(self, a, to, col, w)
		&"calcinada":
			return CALCINADA.telegraph(self, a, to, col, w)
		&"alud":
			return ALUD.telegraph(self, a, to, col, w)
		&"contrafuerte":
			return CONTRAFUERTE.telegraph(self, a, to, col, w)
		&"blason":
			return BLASON.telegraph(self, a, to, col, w)
		&"resaca":
			return RESACA.telegraph(self, a, to, col, w)
		&"mitad":
			return MITAD.telegraph(self, a, to, col, w)
		&"via":
			return VIA.telegraph(self, a, to, col, w)
		&"reclamo":
			return RECLAMO.telegraph(self, a, to, col, w)
		&"helada":
			return HELADA.telegraph(self, a, to, col, w)
		&"mudanza":
			return MUDANZA.telegraph(self, a, to, col, w)
		&"siembra":
			return SIEMBRA.telegraph(self, a, to, col, w)
		&"estatuas":
			return ESTATUAS.telegraph(self, a, to, col, w)
		&"quema":
			return QUEMA.telegraph(self, a, to, col, w)
		&"pronostico":
			return PRONOSTICO.telegraph(self, a, to, col, w)
		&"arc":
			return Telegraph.spawn(self, &"cone", global_position, to, reach + 0.3, float(a.get("arc", 100.0)), col, w)
		&"lunge", &"charge":
			return Telegraph.spawn(self, &"line", global_position, to, reach, 1.2, col, w)
		&"beam":
			return Telegraph.spawn(self, &"line", global_position, to, reach, float(a.get("radius", 0.7)) * 2.0, col, w)
		&"area":
			return Telegraph.spawn(self, &"circle", _locked, to, float(a.get("radius", 3.0)), 0.0, col, w)
		&"nova":
			return Telegraph.spawn(self, &"circle", global_position, to, float(a.get("radius", 3.0)), 0.0, col, w)
		&"summon":
			return Telegraph.spawn(self, &"circle", global_position, to, 2.5, 0.0, col, w)
	return null

func _attacking(delta: float) -> void:
	var w := EnemyAttacks.windup(attack)
	var sh := EnemyAttacks.shape(attack)
	if not _released:
		_desired = Vector3.ZERO
		# La dirección se fija antes del impacto para que esquivar sirva.
		if state_time < w * 0.7 and sh in [&"arc", &"lunge", &"charge", &"projectile", &"pantano", &"turbal", &"vidriera", &"calcinada", &"alud", &"lente", &"contrafuerte",
				&"aparejo", &"marea", &"foco", &"circuito", &"recuerdo", &"minutero", &"peaje", &"erupcion", &"enjambre", &"tipografia", &"sonar", &"cordaje", &"colada", &"cenit", &"coccion", &"postal", &"blason", &"resaca", &"mitad", &"via", &"reclamo", &"helada", &"mudanza", &"siembra", &"estatuas", &"quema", &"pronostico"] and target:
			_locked = target.world_position()
			_turn_to(_locked, delta)
			if _telegraph and sh != &"projectile":
				var d := _locked - global_position
				_telegraph.rotation.y = atan2(-d.x, -d.z)
		if state_time >= w:
			_released = true
			state_time = 0.0
			_lunge_dir = Vector3(_locked.x - global_position.x, 0, _locked.z - global_position.z).normalized()
			EnemyFx.sound(self, sound_id("ataque"), global_position)
			EnemyAttacks.release(self, attack, _locked)
		return
	var active := float(attack.get("active", 0.0))
	if sh in [&"lunge", &"charge"]:
		active = maxf(active, 0.45 if sh == &"lunge" else 1.0)
		_desired = _lunge_dir * float(attack.get("speed", 11.0))
		for c: Combatant in EnemyAttacks.hostiles(get_tree()):
			if not _lunge_hit.has(c.uid) and c.world_position().distance_to(global_position) < 1.5:
				_lunge_hit[c.uid] = true
				EnemyAttacks.strike(self, attack, c)
		if sh == &"charge" and state_time > 0.15 and is_on_wall():
			_end_attack()
			_stagger()
			return
	if state_time >= active:
		_end_attack()

func _end_attack() -> void:
	_cooldowns[attack.get("id", "")] = float(attack.get("cooldown", 3.0)) * cooldown_factor
	_global_cd = 0.4
	_desired = Vector3.ZERO
	AttackTokens.release(self)
	_set_state(&"recuperacion")
	play(&"idle")

func _cancel_attack() -> void:
	if _telegraph and is_instance_valid(_telegraph):
		_telegraph.queue_free()
	_telegraph = null
	if state == &"ataque":
		_cooldowns[attack.get("id", "")] = float(attack.get("cooldown", 3.0)) * 0.5
	AttackTokens.release(self)

func _retreat(_delta: float) -> void:
	var goal := home
	if not _returning and target:
		goal = global_position + (global_position - target.world_position()).normalized() * 4.0
		if state_time > 2.5:
			_set_state(&"persecucion")
			return
	_go(goal, def.run_speed)
	_turn_to(goal, _brain_step)
	play(&"run")
	if _returning:
		if state_time > 1.0:
			_sense()
			if state != &"retirada" or global_position.distance_to(home) >= leash * 0.6:
				return
		if global_position.distance_to(home) < 1.5 or state_time > 15.0:
			_returning = false
			combatant.refill()
			_set_state(&"patrulla")

# --- Movimiento ---

func _flat_gap(goal: Vector3) -> float:
	return Vector2(goal.x - global_position.x, goal.z - global_position.z).length()

# Una maniobra lateral corta en terreno abierto no requiere buscar una ruta
# por toda la región. Ante obstáculos, desniveles o atascos vuelve al agente.
func _clear_step(goal: Vector3) -> bool:
	if not is_instance_valid(World.current) or World.current.continent == null or _sidestep > 0.0 or is_on_wall():
		return false
	if combatant.clock < _steering_until and goal.distance_squared_to(_steering_goal) < 0.36:
		return _steering_direct
	_steering_until = combatant.clock + 0.18
	_steering_goal = goal
	_steering_direct = false
	var gap := _flat_gap(goal)
	if gap > 8.0:
		return false
	var floor_y := World.ground_y(goal)
	var mid_y := World.ground_y(global_position.lerp(goal, 0.5))
	if absf(floor_y - global_position.y) > 0.7 or absf(mid_y - global_position.y) > 0.55:
		return false
	var end := Vector3(goal.x, floor_y, goal.z)
	_steering_direct = EnemyFx.clear_line(get_world_3d(), global_position + Vector3.UP * 0.45, end + Vector3.UP * 0.45)
	return _steering_direct

func _go(goal: Vector3, speed: float) -> void:
	if speed <= 0.0:
		_desired = Vector3.ZERO
		return
	var next := goal
	if nav and not flying and not _clear_step(goal) and NavigationServer3D.map_get_iteration_id(nav.get_navigation_map()) > 0:
		# Cuanto más lejos está el destino, más se tiene que correr para valer una ruta nueva.
		if nav.target_position.distance_squared_to(goal) > maxf(0.25, _flat_gap(goal) * _flat_gap(goal) * 0.004) and _may_repath():
			nav.navigation_layers = NavTiles.layers(global_position, goal)
			nav.target_position = goal
		var p := nav.get_next_path_position()
		if not nav.is_navigation_finished() and Vector2(p.x - global_position.x, p.z - global_position.z).length() > 0.2:
			next = p
	for n: Node in get_tree().get_nodes_in_group(&"spell_walls"): # no están en la navmesh
		var past := (n as SpellArea).around(global_position, goal, float(get_meta(&"hit_radius", 0.5)))
		if past != goal:
			next = past
	var dir := next - global_position
	dir.y = 0.0
	if dir.length() < 0.15:
		_desired = Vector3.ZERO
		return
	dir = dir.normalized()
	if _sidestep > 0.0:
		dir = dir.cross(Vector3.UP) * _strafe
	_desired = dir * speed
	if state in [&"patrulla", &"alerta"] or (state == &"persecucion" and dir.dot(facing()) > 0.7):
		_turn_to(global_position + dir, _brain_step)

func _turn_to(point: Vector3, delta: float) -> void:
	var d := point - global_position
	if Vector2(d.x, d.z).length_squared() < 0.01:
		return
	rotation.y = rotate_toward(rotation.y, atan2(-d.x, -d.z), turn_speed * combatant.speed_mult() * delta)

func _move(delta: float) -> void:
	var mult := combatant.speed_mult() * speed_factor * buff_speed
	var want := _desired * mult
	if combatant.has_status(&"atraido") and not combatant.boss: # el peso no lo deja avanzar por su cuenta
		want *= HELD
	if nav and nav.avoidance_enabled:
		nav.velocity = want
		if state != &"ataque" and _safe.length_squared() > 0.01 and want.length_squared() > 0.01:
			want = _safe
	_knock = _knock.move_toward(Vector3.ZERO, 14.0 * delta)
	velocity.x = want.x + _knock.x
	velocity.z = want.z + _knock.z
	velocity.y = 0.0 if flying or is_on_floor() else velocity.y - GRAVITY * delta
	if not raider:
		var inside := Town.depth(global_position)
		if inside > -1.5: # el borde de la ciudad es una pared para él, y si algo lo metió adentro, sale
			var out := Town.outward(global_position)
			var in_speed := -Vector3(velocity.x, 0, velocity.z).dot(out)
			velocity += out * (maxf(in_speed, 0.0) + (4.0 if inside > 0.0 else 0.0))
	velocity *= _stride # banda lejana: un paso vale por varios cuadros
	move_and_slide()
	velocity /= _stride
	_check_stuck(delta, want.length())
	if quadruped and model and is_on_floor():
		var n := global_basis.inverse() * get_floor_normal()
		var x := Vector3.FORWARD.cross(n)
		if x.length_squared() > 0.01:
			var z := x.cross(n).normalized()
			var b := Basis(n.cross(z), n, z).orthonormalized()
			model.basis = model.basis.orthonormalized().slerp(b, clampf(8.0 * delta, 0.0, 1.0)).scaled(Vector3.ONE * def.model_scale)

func _check_stuck(delta: float, wanted: float) -> void:
	_sidestep -= delta
	_stuck_time += delta
	if _stuck_time < 1.0:
		return
	var ground := World.ground_y(global_position)
	if global_position.y < ground - 1.5 or global_position.y < home.y - 30.0:
		global_position = Vector3(global_position.x, ground + 0.1, global_position.z) if ground > -INF else home
		velocity = Vector3.ZERO
		reset_physics_interpolation()
	if wanted > 0.5 and state != &"ataque" and global_position.distance_to(_stuck_from) < 0.3:
		_sidestep = 0.7
		_strafe = -_strafe
		_patrol_goal = global_position
		if nav:
			nav.target_position = global_position
	_stuck_time = 0.0
	_stuck_from = global_position

## Teletransporte a un punto libre alrededor del objetivo.
func blink(dist: float) -> void:
	var center := target.world_position() if target else global_position
	for i in 8:
		var p := center + Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU) * dist
		p = EnemyFx.ground_point(get_world_3d(), p)
		if absf(p.y - center.y) < 3.0 and p.distance_to(home) < leash and (raider or not Town.holds(p)) and EnemyFx.clear_line(get_world_3d(), center + Vector3.UP, p + Vector3.UP):
			EnemyFx.burst(self, global_position + Vector3.UP, Color(0.5, 0.2, 0.9), 24, 3.0)
			global_position = p
			reset_physics_interpolation()
			EnemyFx.burst(self, p + Vector3.UP, Color(0.5, 0.2, 0.9), 24, 3.0)
			return

func summon(a: Dictionary) -> void:
	if def.summons.is_empty() and not a.has("unit"):
		return
	var count := mini(int(a.get("count", 2)), int(a.get("max", 3)) - _alive_summons())
	for i in count:
		var p := global_position + Vector3.FORWARD.rotated(Vector3.UP, rotation.y + (i - (count - 1) * 0.5) * 1.3) * 2.2
		var unit: StringName = a.unit if a.has("unit") else def.summons[i % def.summons.size()]
		var e := EnemyFactory.spawn(unit, level, EnemyFx.free_spot(get_world_3d(), global_position, p),
			{"parent": get_parent(), "state": &"aparicion", "group": group_id, "summoned": true})
		if e:
			e.raider = raider
			if a.has("unit"):
				e.set_meta(&"elite_spawn", true)
			if a.get("weak", false):
				e.damage_mult *= 0.5
				e.combatant.health *= 0.4
			_summons.append(e)
			if target:
				e.engage(target)
			e.state = &"aparicion"

func _alive_summons() -> int:
	_summons = _summons.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not (e as Enemy).is_dead())
	return _summons.size()

## Atracción/empuje de la magia (MagicUtil.push). Los jefes no llegan acá.
func magic_push(offset: Vector3) -> void:
	if not is_dead():
		_knock = (_knock + offset * 6.0).limit_length(6.0)

# --- Reacciones ---

func _on_damaged(hit: HitInfo, r: HitResult) -> void:
	wake_simulation()
	if r.killed:
		return
	var src: Combatant = hit.source if is_instance_valid(hit.source) else null
	if src and src.faction != combatant.faction and state in [&"patrulla", &"alerta", &"retirada"]:
		_returning = false
		_alert_group(src)
	if hit.tags.has(&"dot"):
		return
	if r.final > 0 and model:
		_impact = global_basis.inverse()*hit.direction.normalized()*clampf(r.final / maxf(1,combatant.max_health()),0.04,0.18)
		_lean(hit.direction, clampf(r.final / maxf(1, combatant.max_health()) * 1.5 + hit.stagger * 0.004, 0.07, 0.32) * (0.35 if combatant.boss else 1.0))
	var kb := hit.knockback * (0.25 if combatant.boss or def.poise >= 60.0 else 1.0)
	if kb > 0.0:
		var dir := hit.direction
		dir.y = 0.0
		_knock = dir.normalized() * minf(kb, 6.0)
	_poise += r.final + hit.stagger
	if _poise >= def.poise * (1.0 + 0.2 * (level - 1)) * (2.0 if affixes.has(&"blindado") else 1.0):
		if _stagger_guard <= 0.0:
			_lean(hit.direction, 0.14 if combatant.boss else 0.42)
			_stagger()
	elif state != &"ataque" and r.final > 0.0:
		play(&"hit")
	if rng.randf() < 0.5:
		EnemyFx.sound(self, sound_id("dolor"), global_position)

func _stagger() -> void:
	if is_dead():
		return
	_poise = 0.0
	stagger_time = STAGGER_TIME
	_stagger_guard = STAGGER_GUARD
	_wobble = stagger_time * (0.5 if combatant.boss else 1.0)
	_cancel_attack()
	_set_state(&"aturdido")

## Micro-corte: solo interrumpe durante la preparación y con la misma guarda que el tambaleo.
func _on_interrupted() -> void:
	if state == &"ataque" and not _released and not combatant.boss and _stagger_guard <= 0.0:
		_stagger_guard = STAGGER_GUARD
		_cancel_attack()
		_set_state(&"persecucion")
		play(&"hit")

# --- Muerte ---

var _fallen := false

func _fall_physics(direction: Vector3) -> void:
	if is_inside_tree() and is_dead() and not is_queued_for_deletion():
		_fallen = preload("res://src/enemies/fall_rig.gd").begin(self,direction)

func _on_died(hit: HitInfo) -> void:
	wake_simulation()
	_cancel_attack()
	_set_state(&"muerte")
	_dead_time = 0.0
	_wobble = 0.0
	_tilt = Vector3.ZERO
	EnemyFx.shatter(self, EnemyFx.surface_of_def(def), hit.direction if hit else Vector3.ZERO, 1.7 * def.model_scale)
	collision_layer = 0
	collision_mask = 1
	remove_from_group(&"enemies")
	for n: Node in find_children("*", "Area3D", true, false):
		(n as Area3D).set_deferred(&"collision_layer", 0)
	_death_element = hit.element if hit else &""
	var speed := 1.0
	if hit and model:
		_impact = global_basis.inverse()*hit.direction.normalized()*0.24
		match _death_element:
			&"hielo":
				speed = 0.54
				_impact = Vector3.ZERO
			&"fuego":
				speed = 1.35
				EnemyFx.burst(self,global_position+Vector3.UP,Color("fc752c"),15,2.5)
			&"electricidad":
				speed = 1.18
				EnemyFx.burst(self,global_position+Vector3.UP,Color("84caff"),12,3.0)
	play(&"death", speed)
	if hit and _death_element != &"hielo" and _player_distance() < 24.0 and not def.boss and not flying:
		_fall_physics.call_deferred(hit.direction)
	EnemyFx.sound(self, sound_id("muerte"), global_position)
	if affixes.has(&"explosivo"):
		Hazard.spawn(self, null, global_position, {"radius": 3.5, "delay": 1.0, "element": &"fuego",
			"damage": Formulas.enemy_damage(def.base_damage, level) * 1.5})
	if has_meta(&"elite_spawn"):
		return
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var ally := node as Enemy
		if ally and ally.affixes.has(&"devorador") and not ally.controlled() and ally.global_position.distance_squared_to(global_position) < 100.0 and int(ally.get_meta(&"feast", 0)) < 4:
			ally.set_meta(&"feast", int(ally.get_meta(&"feast", 0)) + 1)
			ally.damage_mult *= 1.12
			EnemyFx.burst(ally, ally.global_position + Vector3.UP, Color.CRIMSON, 12, 2.0)
	var killer := hit.source if hit and is_instance_valid(hit.source) else null
	var role := GameSession.character.hero_class if killer and killer.faction == Combatant.Faction.PLAYER else ""
	EventBus.enemy_killed.emit({"id": def.id, "level": level, "elite": elite, "boss": def.boss, "pos": global_position,
		"killer_class": role,
		"uid": uid, "named": def.tags.has(&"con_nombre"), "archetype": def.archetype, "tags": def.tags})

func _tick_death(delta: float) -> void:
	_dead_time += delta
	if not flying and not _fallen:
		velocity = Vector3(0, velocity.y - GRAVITY * delta, 0)
		move_and_slide()
	if model and _death_element == &"electricidad" and _dead_time < 0.44:
		_impact.x = 0.08*sin(_dead_time*67.0)
	if model and _death_element == &"hielo" and _dead_time >= 0.8 and _dead_time-delta < 0.8:
		EnemyFx.burst(self,global_position+Vector3.UP*0.7,Color("9aeaff"),26,4.5)
		if anim:
			anim.speed_scale = 1.9
	if _dead_time > 1.2 and model:
		var k := clampf((_dead_time - 1.2) / 1.4, 0.0, 1.0)
		if _dissolving.is_empty():
			_dissolving.assign(EnemyFx.meshes(model))
		for m in _dissolving:
			if not is_instance_valid(m):
				continue
			if not m.material_override is ShaderMaterial or not m.has_meta(&"dissolve"):
				m.material_override = EnemyFx.material(EnemyFx.DISSOLVE)
				m.material_overlay = null
				m.set_meta(&"dissolve", true)
			(m.material_override as ShaderMaterial).set_shader_parameter(&"amount", k)
	if _dead_time > 2.7:
		queue_free()

func _exit_tree() -> void:
	wake_simulation()
	AttackTokens.release(self)

# --- Varios ---

func _player_distance() -> float:
	var p := GameSession.player as Node3D
	if not is_instance_valid(p) or not p.is_inside_tree():
		p = get_tree().get_first_node_in_group(&"player") as Node3D
	return Coop.nearest(global_position, global_position.distance_to(p.global_position)) if p else 0.0

func _apply_auras() -> void:
	buff_damage = 1.0
	buff_speed = 1.0
	if affixes.has(&"comandante"):
		return
	for n: Node in get_tree().get_nodes_in_group(&"comandantes"):
		var c := n as Enemy
		if c and c != self and not c.is_dead() and c.global_position.distance_to(global_position) < 10.0:
			buff_damage = 1.25
			buff_speed = 1.2
			return

func _update_overlay() -> void:
	var glow := 0.0
	if state == &"ataque" and not _released:
		glow = pow(clampf(state_time / EnemyAttacks.windup(attack), 0.0, 1.0), 2.0) * (1.0 if EnemyAttacks.is_strong(attack) else 0.4)
	if glow != _last_glow:
		_last_glow = glow
		overlay.set_shader_parameter(&"glow", glow)
	var t := tint
	if combatant.has_status(&"congelado"):
		t = Color(0.4, 0.8, 1.0)
	elif combatant.has_status(&"quemado"):
		t = tint.lerp(Color(1.0, 0.35, 0.05), 0.6)
	if t != _last_tint:
		_last_tint = t
		overlay.set_shader_parameter(&"tint", t)
