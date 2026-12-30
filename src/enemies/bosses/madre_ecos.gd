class_name BossMadreEcos
extends Boss
## Madre de los Ecos: clones que repiten tu último hechizo, charcos de veneno y un grito que se interrumpe a golpes.

const ECHO_HP := 45.0
const ECHO_DELAY := 1.4
## Daño (fracción de vida) durante el grito para cortarlo.
const SCREAM_BREAK := 0.06

var last_spell: SpellSpec
var echoes: Array[Destructible] = []
var _scream_taken: float = 0.0

func _ready() -> void:
	super()
	intro_line = "Decime algo… y te lo voy a devolver."
	phase_lines = {2: "Tu voz ya es mía.", 3: "Escuchate. ESCUCHATE."}
	EventBus.spell_cast.connect(_on_spell)
	combatant.damaged.connect(_on_scream_damage)

func apply_alternate() -> void:
	super()
	display_name = "Madre de los Ecos Ahogados"

func _on_spell(spec: SpellSpec, caster: Combatant) -> void:
	if caster and caster.faction == Combatant.Faction.PLAYER:
		last_spell = spec

func spawn_echoes(_a: Dictionary) -> void:
	var count := 1 + phase + (1 if alternate else 0)
	for i in mini(count, 3):
		var v := EnemyFactory._model(def, 1.6) # un eco es ella en chico
		v.scale = Vector3.ONE * (1.6 * def.model_scale / float(get_meta(&"height", 4.0)))
		for ap: AnimationPlayer in v.find_children("*", "AnimationPlayer", true, false):
			if ap.has_animation(&"idle"):
				ap.autoplay = "idle"
		for m in EnemyFx.meshes(v):
			m.transparency = 0.55
		var pos := arena_point(TAU * i / 3.0 + rng.randf(), arena_radius * 0.5)
		var echo := Destructible.create(get_parent(), pos, ECHO_HP, level, 0.6, 1.6, v)
		echoes.append(echo)
		keep(echo)
		var t := get_tree().create_timer(ECHO_DELAY + i * 0.3, false, true)
		t.timeout.connect(_echo_cast.bind(echo))

func _echo_cast(echo: Variant) -> void:
	if not is_instance_valid(echo) or not fighting or target == null:
		return
	var d := echo as Destructible
	var from := d.combatant.aim_point()
	var element: StringName = last_spell.element if last_spell else &"oscuridad"
	var dmg := Formulas.enemy_damage(def.base_damage, level) * 0.7 * damage_mult
	Telegraph.spawn(d, &"line", d.global_position, target.world_position() - d.global_position, 14.0, 0.6, EnemyFx.color(element), 0.7, true)
	EnemyFx.sound(d, "aviso_proyectil", from)
	var aim := target.aim_point()
	get_tree().create_timer(0.7, false, true).timeout.connect(func() -> void:
		if is_instance_valid(d) and fighting:
			if last_spell and last_spell.form == &"area":
				Hazard.spawn(d, combatant, EnemyFx.ground_point(get_world_3d(), aim), {"radius": 2.5, "damage": dmg, "element": element, "delay": 0.6})
			elif last_spell and last_spell.form == &"rayo":
				EnemyAttacks.beam_visual(d, from, aim, element, 0.2)
				if target and Geometry3D.get_closest_point_to_segment(target.aim_point(), from, aim).distance_to(target.aim_point()) < 0.8:
					target.receive(HitInfo.make(combatant, dmg, element, [&"rayo"]))
			else:
				EnemyProjectile.fire(d, combatant, from, aim - from, 14.0, dmg, element)
			d.queue_free())

func poison_pools(a: Dictionary) -> void:
	for i in 2 + phase:
		var p := _locked if i == 0 else arena_point(rng.randf() * TAU, rng.randf_range(2.0, arena_radius * 0.7))
		keep(Hazard.spawn(self, combatant, EnemyFx.ground_point(get_world_3d(), p), {"radius": 2.6, "damage": attack_damage(a) * 0.6,
			"element": &"veneno", "delay": 1.0, "linger": 6.0, "statuses": [{"id": &"envenenado", "seconds": 3.0, "potency": attack_damage(a) * 0.15}]}))

func start_attack(a: Dictionary) -> bool:
	_scream_taken = 0.0
	return super(a)

func is_screaming() -> bool:
	return state == &"ataque" and not _released and attack.get("fn", "") == "scream"

func _on_scream_damage(_hit: HitInfo, r: HitResult) -> void:
	if not is_screaming():
		return
	_scream_taken += r.final
	if _scream_taken >= combatant.max_health() * SCREAM_BREAK:
		EventBus.toast.emit("¡Cortaste el grito!", &"bien")
		open_window(3.5)

## Si nadie lo corta: onda por toda la arena.
func scream(a: Dictionary) -> void:
	EventBus.screen_shake.emit(0.7, 0.6)
	for c: Combatant in EnemyAttacks.hostiles(get_tree()):
		if c.world_position().distance_to(global_position) <= arena_radius:
			var h := EnemyAttacks.make_hit(self, a, c)
			h.blockable = false
			h.statuses.append({"id": &"aturdido", "seconds": 1.2})
			c.receive(h)
