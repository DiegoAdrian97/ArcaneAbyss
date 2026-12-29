class_name Boss
extends Enemy
## Base de jefes: intro, fases por % de vida, arena, reinicio al morir el jugador y señales boss_*.
## opts de EnemyFactory: alternate (modificador de fin de juego), arena_radius.

## Tope de daño por golpe (fracción de la vida máxima): ningún golpe saltea una fase.
const HIT_CAP := 0.06
const INTRO_TIME := 2.2
const TRANSITION_TIME := 1.2
const WINDOW_MULT := 1.5

var phase: int = 1
var fighting: bool = false
var alternate: bool = false
var arena_radius: float = 20.0
var intro_line: String = ""
var phase_lines: Dictionary = {}

var _invulnerable: float = 0.0
var _window: float = 0.0
var _props: Array[Node] = []

func configure(opts: Dictionary) -> void:
	alternate = opts.get("alternate", false)
	arena_radius = opts.get("arena_radius", arena_radius)

func _ready() -> void:
	super()
	leash = arena_radius + 6.0
	turn_speed = 4.0
	if alternate:
		apply_alternate()
	EventBus.player_died.connect(reset_fight)
	EventBus.player_respawned.connect(reset_fight)

## Modificador alternativo de fin de juego; cada jefe agrega lo suyo.
func apply_alternate() -> void:
	display_name += " · Despierto"
	damage_mult *= 1.2
	cooldown_factor *= 0.8
	tint = Color(0.55, 0.05, 0.2)

func start_fight(c: Combatant) -> void:
	if fighting or is_dead():
		return
	fighting = true
	target = c
	_invulnerable = INTRO_TIME
	_set_state(&"aparicion")
	play(&"taunt")
	EnemyFx.sound(self, sound_id("alerta"), global_position)
	if intro_line != "":
		EventBus.subtitle.emit(display_name, intro_line, 3.5)
	EventBus.boss_started.emit(self)

func engage(c: Combatant) -> void:
	if not fighting:
		start_fight(c)

func alert(_at: Vector3, _source: Combatant = null) -> void:
	pass

func can_use(a: Dictionary) -> bool:
	if phase < int(a.get("phase", 1)) or phase > int(a.get("max_phase", 9)):
		return false
	if a.get("alt", false) and not alternate:
		return false
	return super(a)

func attack_damage(a: Dictionary) -> float:
	return super(a) * (1.15 if phase >= 4 else 1.0)

func filter_hit(hit: HitInfo) -> bool:
	if not fighting:
		# Un golpe desde afuera también despierta al jefe.
		if is_instance_valid(hit.source):
			start_fight(hit.source)
		return false
	if _invulnerable > 0.0:
		return false
	if hit.spell and SchoolSeals.is_sealed(hit.source, hit.element):
		return false
	if _window > 0.0:
		hit.amount *= WINDOW_MULT
	if not super(hit):
		return false
	hit.amount = minf(hit.amount, combatant.max_health() * HIT_CAP)
	return true

## Queda expuesto: no actúa y recibe más daño.
func open_window(seconds: float) -> void:
	_cancel_attack()
	_set_state(&"aturdido")
	stagger_time = seconds
	_window = seconds
	EnemyFx.sound(self, sound_id("dolor"), global_position)
	EnemyFx.burst(self, combatant.aim_point(), Color(1.0, 0.9, 0.4), 40, 5.0)

func on_phase(_new_phase: int) -> void:
	pass

func boss_tick(_delta: float) -> void:
	pass

func tick_extra(delta: float) -> void:
	_invulnerable -= delta
	_window -= delta
	if not fighting:
		return
	if not is_instance_valid(target) or target.dead: # empezó con un ánima y ya no está: sigue con vos
		target = GameSession.player_combatant()
		if target == null or target.dead:
			reset_fight()
			return
		_returning = false
		if state in [&"retirada", &"patrulla"]:
			_set_state(&"persecucion")
	# A cielo abierto te podés ir caminando: lejos de la arena, la pelea se termina y vuelve a empezar de cero.
	if target.world_position().distance_to(home) > arena_radius * 2.0 + 10.0:
		reset_fight()
		return
	if phase - 1 < def.phases.size() and combatant.health <= combatant.max_health() * def.phases[phase - 1]:
		_enter_phase(phase + 1)
	boss_tick(delta)

func _enter_phase(p: int) -> void:
	phase = p
	model.scale = Vector3.ONE * def.model_scale * (1.0 + 0.045 * (phase - 1))
	EnemyFx.burst(self, combatant.aim_point(), Color("efa85a"), 25, 2.0 + phase)
	_window = 0.0
	_cancel_attack()
	_invulnerable = TRANSITION_TIME
	_set_state(&"aparicion")
	play(&"taunt")
	EnemyFx.sound(self, "aviso_area", global_position)
	EventBus.screen_shake.emit(0.5, 0.8)
	if phase_lines.has(p):
		EventBus.subtitle.emit(display_name, phase_lines[p], 3.0)
	on_phase(p)
	EventBus.boss_phase.emit(self, p)

## El jefe no patrulla: espera quieto a que entren en la arena.
func _patrol(_delta: float) -> void:
	_desired = Vector3.ZERO
	play(&"idle")
	for c: Combatant in EnemyAttacks.hostiles(get_tree()):
		if c.world_position().distance_to(home) < arena_radius * 0.8:
			start_fight(c)
			return

func _chase(delta: float) -> void:
	if target == null:
		return
	var tp := target.world_position()
	var dist := global_position.distance_to(tp)
	last_seen = tp
	_turn_to(tp, delta)
	if _global_cd <= 0.0 and _try_attack(dist):
		return
	_reposition(tp, dist, true)

func _move(delta: float) -> void:
	super(delta)
	var off := global_position - home
	off.y = 0.0
	if off.length() > arena_radius:
		var p := home + off.normalized() * arena_radius
		global_position = Vector3(p.x, global_position.y, p.z)

func _forget() -> void:
	reset_fight()

func _player_distance() -> float:
	return 0.0 if fighting else super()

## Los adds y objetos de la pelea se registran acá para limpiarlos.
func keep(n: Node) -> Node:
	_props.append(n)
	return n

func arena_point(angle: float, dist: float) -> Vector3:
	return EnemyFx.ground_point(get_world_3d(), home + Vector3(cos(angle), 0, sin(angle)) * dist)

func cleanup() -> void:
	for n: Variant in _props:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_props.clear()
	for e: Enemy in _summons:
		if is_instance_valid(e) and not e.is_dead():
			e.queue_free()
	_summons.clear()
	for group: StringName in [&"enemy_hazards", &"enemy_projectiles"]:
		for n: Node in get_tree().get_nodes_in_group(group):
			n.queue_free()
	if target and is_instance_valid(target):
		SchoolSeals.clear(target)

func reset_fight() -> void:
	if not fighting or is_dead():
		return
	cleanup()
	fighting = false
	phase = 1
	model.scale = Vector3.ONE * def.model_scale
	target = null
	_window = 0.0
	_cooldowns.clear()
	_cancel_attack()
	global_position = home
	velocity = Vector3.ZERO
	combatant.refill()
	_set_state(&"patrulla")
	EventBus.boss_ended.emit(self, false)

## Si se lo llevan en plena pelea (descansaste cerca, cambiaste de región), se van también su barra y los suyos.
func _exit_tree() -> void:
	super()
	if fighting:
		cleanup()
		fighting = false
		EventBus.boss_ended.emit(self, false)

func _on_died(hit: HitInfo) -> void:
	cleanup()
	fighting = false
	super(hit)
	EventBus.screen_shake.emit(0.8, 1.5)
	EventBus.boss_ended.emit(self, true)
