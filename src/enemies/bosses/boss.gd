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

## Primera mecánica de cada fase y cada cuánto vuelve a usar el escenario.
const MOVE_DELAY := 3.5
const MOVE_EVERY := 13.0

var body: BossBody
var covers: Array[Destructible] = []
var devices: Array[Destructible] = []
var parts: Array[Destructible] = []
var broken: Array[String] = [] ## ataques que perdió por un punto débil roto
var cast: Dictionary = {} ## lo que está preparando: {kind, left, …}
var strikes: Array[Dictionary] = [] ## golpes avisados en el piso: {at, radius, left}
var _move_left := 0.0
var _move_turn := 0
var _phase_lock := 0.0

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
	body = make_body()

## Cuerpo que se va transformando; quien arma el suyo devuelve null.
func make_body() -> BossBody:
	return BossBody.new(def.id, model, float(get_meta(&"height", 2.0)) / maxf(model.scale.y, 0.01))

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
	grow_covers()
	grow_parts()

func engage(c: Combatant) -> void:
	if not fighting:
		start_fight(c)

func alert(_at: Vector3, _source: Combatant = null) -> void:
	pass

func can_use(a: Dictionary) -> bool:
	if phase < int(a.get("phase", 1)) or phase > int(a.get("max_phase", 9)):
		return false
	if broken.has(String(a.get("id", ""))) or a.get("alt", false) and not alternate:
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
	if phase - 1 < def.phases.size(): # nunca se pasa de largo el umbral de la fase que viene
		var gap := combatant.health - combatant.max_health() * def.phases[phase - 1]
		hit.amount = minf(hit.amount, maxf(gap, 0.0) + combatant.max_health() * 0.02)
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
	_phase_lock -= delta
	if _phase_lock <= 0.0 and phase - 1 < def.phases.size() and combatant.health <= combatant.max_health() * def.phases[phase - 1]:
		_enter_phase(phase + 1)
	_tick_strikes(delta)
	_tick_moves(delta)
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
	EventBus.screen_flash.emit(Color(1.0, 0.75, 0.4), 0.25)
	if phase_lines.has(p):
		EventBus.subtitle.emit(display_name, phase_lines[p], 3.0)
	EventBus.toast.emit("%s: fase %d de %d" % [display_name, p, def.phases.size() + 1], &"mal")
	_phase_lock = TRANSITION_TIME
	cast.clear()
	strikes.clear()
	_clear(devices)
	_move_left = MOVE_DELAY
	_move_turn = BossKit.moves(p).size() - 1 # primero la mecánica nueva
	if body:
		body.set_phase(p)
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
	if not cast.is_empty(): # mientras prepara algo grande no se mueve
		_desired = Vector3.ZERO
		_turn_to(target.world_position(), delta)
		play(&"idle")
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
	covers.clear()
	devices.clear()
	parts.clear()
	cast.clear()
	strikes.clear()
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
	broken.clear()
	_phase_lock = 0.0
	model.scale = Vector3.ONE * def.model_scale
	if body:
		body.reset()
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
	if body:
		body.shed()
	cleanup()
	fighting = false
	super(hit)
	EventBus.screen_shake.emit(0.8, 1.5)
	EventBus.boss_ended.emit(self, true)

# --- Escenario: coberturas, aparatos, puntos débiles y golpes avisados ---

## Tres pilares de piedra para esconderse. No frenan a nadie: solo tapan los ataques grandes (y se rompen).
func grow_covers() -> void:
	_alive(covers)
	for i in range(covers.size(), 3):
		var at := arena_point(TAU * i / 3.0 + 1.0, minf(arena_radius * 0.45, 7.0))
		_prop(covers, at, 70.0, 0.8, 2.6, BossKit.cover())

func _prop(list: Array[Destructible], at: Vector3, hp: float, radius: float, tall: float, visual: Node3D) -> void:
	var d := Destructible.create(get_parent(), at, hp, level, radius, tall, visual, false)
	d.remove_from_group(&"enemies") # no es un enemigo: ni radar, ni barra, ni música
	list.append(d)
	keep(d)

func _alive(list: Array[Destructible]) -> Array[Destructible]:
	for i in range(list.size() - 1, -1, -1):
		if not is_instance_valid(list[i]) or list[i].is_queued_for_deletion() or list[i].combatant.dead:
			list.remove_at(i)
	return list

func _clear(list: Array[Destructible]) -> void:
	for d in _alive(list):
		d.queue_free()
	list.clear()

## Extremidades con vida propia: brillan, reciben daño extra y al romperlas el jefe pierde algo.
func grow_parts() -> void:
	var h: float = get_meta(&"height", 3.0)
	var r: float = get_meta(&"hit_radius", 0.8)
	for info: Array in BossKit.of(def.id).parts:
		var off: Vector3 = info[1]
		var d := WeakPoint.create(self, Vector3(off.x * r, off.y * h, off.z * r), def.base_hp * 0.05, info[3])
		d.destroyed.connect(_on_part_broken.bind(info))
		parts.append(d)
		keep(d)

func _on_part_broken(_part: Destructible, info: Array) -> void:
	broken.append(info[2])
	EventBus.toast.emit("¡Rompiste %s! Quedó expuesto." % String(info[0]).to_lower(), &"bien")
	if fighting:
		cast.clear()
		_clear(devices)
		open_window(3.5)

func _tick_moves(delta: float) -> void:
	if not cast.is_empty():
		_tick_cast(delta)
		return
	if phase < 2:
		return
	_move_left -= delta
	if _move_left > 0.0 or state == &"ataque" or target == null:
		return
	var open := BossKit.moves(phase)
	var move := open[_move_turn % open.size()]
	_move_turn += 1
	_move_left = MOVE_EVERY
	match move:
		&"ritual": start_ritual()
		&"cover": start_cover()
		&"pattern": start_pattern()

func _announce(line: String, seconds: float) -> void:
	EventBus.subtitle.emit(display_name, line, seconds)
	EventBus.toast.emit(line, &"mal")
	EnemyFx.sound(self, "aviso_fuerte", global_position)
	play(&"cast_big", 1.2 / maxf(seconds, 0.6))

func _move_color() -> Color:
	return EnemyFx.color(BossKit.of(def.id).cover[1])

## Ataque de escenario: hay que romper los aparatos antes de que termine.
func start_ritual() -> void:
	var info: Array = BossKit.of(def.id).ritual
	_cancel_attack()
	_clear(devices)
	var count := 3 if def.id == &"primer_arcanista" else (1 if def.id == &"devorador_estrellas" else 2)
	for i in count:
		var at := arena_point(TAU * i / count + rng.randf() * 0.6 + 2.2, minf(arena_radius * 0.55, 8.0))
		_prop(devices, at, 25.0, 0.7, 2.0, BossKit.device(info[0], _move_color()))
		Telegraph.spawn(self, &"circle", at, Vector3.FORWARD, 1.3, 0.0, Color(1.0, 0.85, 0.2), BossKit.RITUAL_TIME, true)
	cast = {"kind": &"ritual", "device": info[0], "left": BossKit.RITUAL_TIME}
	_announce(info[1], 4.0)

## Ataque que solo se esquiva detrás de una cobertura.
func start_cover() -> void:
	var info: Array = BossKit.of(def.id).cover
	_cancel_attack()
	grow_covers()
	var from := global_position
	cast = {"kind": &"cover", "from": from, "left": BossKit.COVER_WARN}
	Telegraph.spawn(self, &"circle", from, Vector3.FORWARD, arena_radius + 2.0, 0.0, _move_color(), BossKit.COVER_WARN, true)
	for c in covers:
		var safe := c.global_position + (c.global_position - from).slide(Vector3.UP).normalized() * 1.6
		Telegraph.spawn(self, &"circle", safe, Vector3.FORWARD, 1.0, 0.0, Color(0.2, 1.0, 0.4), BossKit.COVER_WARN, true)
	_announce("¡%s! Ponete detrás de un pilar." % info[0], BossKit.COVER_WARN)

func start_pattern() -> void:
	var info: Array = BossKit.of(def.id).pattern
	var who := target.world_position() - home if target else Vector3.ZERO
	who.y = 0.0
	for s: Dictionary in BossKit.pattern(info[0], who, arena_radius, rng.randf()):
		add_strike(EnemyFx.ground_point(get_world_3d(), home + s.at), s.radius, s.delay)
	_announce(info[1], BossKit.STRIKE_WARN)

func add_strike(at: Vector3, radius: float, delay: float) -> void:
	Telegraph.spawn(self, &"circle", at, Vector3.FORWARD, radius, 0.0, _move_color(), delay, true)
	strikes.append({"at": at, "radius": radius, "left": delay})

func _tick_cast(delta: float) -> void:
	cast.left -= delta
	if cast.kind == &"ritual" and _alive(devices).is_empty():
		var kind: StringName = cast.device
		cast.clear()
		_ritual_broken(kind)
		return
	if cast.left > 0.0:
		return
	var done := cast.duplicate()
	cast.clear()
	EventBus.screen_flash.emit(_move_color(), 0.55)
	EventBus.screen_shake.emit(0.7, 0.7)
	EnemyFx.sound(self, "aviso_area", global_position)
	_alive(covers)
	var used: Array[Destructible] = []
	for c: Combatant in EnemyAttacks.hostiles(get_tree()):
		var shield: Destructible = null
		if done.kind == &"cover":
			for p in covers:
				if BossKit.shadowed(done.from, c.world_position(), [p.global_position]):
					shield = p
		if shield:
			used.append(shield)
		else:
			_blast(c, 2.2)
	for p in used: # el pilar que te salvó se deshace
		if is_instance_valid(p) and not p.is_queued_for_deletion():
			EnemyFx.burst(self, p.global_position + Vector3.UP * 1.4, Color(0.6, 0.55, 0.5), 30, 6.0)
			Rotos.romper(p.visual_node)
			p.queue_free()
			covers.erase(p)
	_clear(devices)

func _ritual_broken(kind: StringName) -> void:
	_clear(devices)
	EventBus.toast.emit("¡Cortaste el ritual! Pegale ahora.", &"bien")
	open_window(4.0)
	if kind == &"pilar": # los pilares se le vienen encima
		var fall := HitInfo.make(target, combatant.max_health() * 0.05, &"fisico", [&"dot"])
		fall.can_crit = false
		combatant.receive(fall)
		EnemyFx.burst(self, combatant.aim_point() + Vector3.UP, Color(0.6, 0.55, 0.5), 40, 7.0)

func _blast(c: Combatant, mult: float) -> void:
	var h := HitInfo.make(combatant, attack_damage({}) * mult, BossKit.of(def.id).cover[1], [&"area"])
	h.dodgeable = false
	h.blockable = false
	h.position = c.aim_point()
	c.receive(h)
	EnemyFx.burst(self, c.aim_point(), _move_color(), 20, 3.0)

func _tick_strikes(delta: float) -> void:
	for i in range(strikes.size() - 1, -1, -1):
		var s: Dictionary = strikes[i]
		s.left -= delta
		if s.left > 0.0:
			continue
		strikes.remove_at(i)
		EnemyFx.burst(self, s.at + Vector3.UP * 0.3, _move_color(), 14, 5.0)
		for c: Combatant in EnemyAttacks.hostiles(get_tree()):
			var d: Vector3 = c.world_position() - s.at
			if Vector2(d.x, d.z).length() <= s.radius + 0.3 and absf(d.y) <= 2.0:
				_blast(c, 1.0)
