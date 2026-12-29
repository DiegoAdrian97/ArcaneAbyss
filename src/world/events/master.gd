extends Mission
## H09. Un maestro por clase: habla, pelea en tres fases con las técnicas de la clase y deja su secreto.

## tech: índices de class_kit, uno por fase. forma: círculo sobre vos, cono o línea desde él.
const MASTERS := {
	"Guerrero": {"name": "Maestro Aldric, el Yunque", "body": &"guardia_orden", "look": "guardia_muralla", "element": &"fisico", "tech": [0, 2, 4], "shape": [&"cone", &"circle", &"cone"],
		"hello": "Vi mil guardias como la tuya. Mostrame la que no vi.", "bye": "Buen brazo. El secreto es no soltarlo."},
	"Asesino": {"name": "Maestra Vesna, la Última Hoja", "body": &"bandolera", "look": "arquera_camino", "element": &"veneno", "tech": [3, 0, 7], "shape": [&"line", &"cone", &"line"],
		"hello": "Si me ves venir, ya fallé. No vas a verme venir.", "bye": "Me viste. Entonces ya sabés más que yo."},
	"Ninja": {"name": "Maestro Jiro, Sombra Quieta", "body": &"bandolero", "look": "salteador_camino", "element": &"oscuridad", "tech": [1, 4, 6], "shape": [&"line", &"circle", &"cone"],
		"hello": "Tu sombra hace ruido. Vamos a arreglarlo.", "bye": "Silencio. Así me gusta terminar."},
	"Arcano": {"name": "Archimaestro Belisario", "body": &"hechicero", "look": "hechicero", "element": &"fuego", "tech": [0, 3, 4], "shape": [&"circle", &"cone", &"circle"],
		"hello": "Demostración práctica. Los apuntes, después.", "bye": "Aprobado. Con quemaduras, pero aprobado."},
	"Mentalista": {"name": "Maestra Ilse, la Que Escucha", "body": &"invocador", "look": "invocador", "element": &"gravedad", "tech": [0, 1, 4], "shape": [&"line", &"circle", &"circle"],
		"hello": "Ya sé lo que vas a hacer. Sorprendeme igual.", "bye": "No lo vi venir. Hacía años."},
	"Druida": {"name": "Abuela Encina", "body": &"guardian_musgo", "look": "anciana_ysra", "element": &"veneno", "tech": [3, 2, 1], "shape": [&"circle", &"cone", &"circle"],
		"hello": "El bosque pelea despacio, gurí. Y no se cansa.", "bye": "Echaste raíz. Ya no te saco."},
}
const EVERY := 6.0

var _master: Enemy
var _greeter: Spot
var _phase := 0
var _cast_in := 3.0
var _pending: Array = [] ## [cuánto falta, forma, origen, frente]

static func phase_of(ratio: float) -> int:
	return 0 if ratio > 0.66 else (1 if ratio > 0.33 else 2)

func who() -> Dictionary:
	return MASTERS.get(GameSession.character.hero_class, MASTERS["Guerrero"])

func site() -> Vector2:
	return Vector2(128, -96)

func build() -> void:
	var m := who()
	for i in 10:
		var a := TAU * i / 10.0
		var post := Props.model("res://assets/models/env/ruinas/columna_b.glb", Vector3(0.6, 1.6, 0.6), Color("66606a"))
		post.scale = Vector3.ONE * 0.6
		put(post, ground(site() + Vector2(cos(a), sin(a)) * 11.0))
	_greeter = spot(ground(site()), "Desafiar a " + String(m.name), _challenge)
	var statue := (load("res://assets/models/chars/%s.tscn" % m.look) as PackedScene).instantiate() as Node3D
	_greeter.add_child(statue)
	var anim := statue.find_children("*", "AnimationPlayer", true, false)
	if not anim.is_empty() and (anim[0] as AnimationPlayer).has_animation(&"idle"):
		(anim[0] as AnimationPlayer).play(&"idle")
	sign_over(_greeter, String(m.name), 2.4)

func _challenge() -> void:
	var m := who()
	if is_instance_valid(_master):
		return
	say(String(m.name), String(m.hello), 5.0)
	_greeter.visible = false
	_greeter.enabled = false
	_master = foe(m.body, _greeter.global_position, false, String(m.name))
	if _master:
		var c := _master.combatant
		c.stats.set_base(&"vida_max", c.stats.get_stat(&"vida_max") * 4.0)
		c.refill()
		_master.engage(GameSession.player_combatant())
		_phase = 0

func technique() -> String:
	return SpellFactory.Kit.title(GameSession.character.hero_class, int(who().tech[_phase]))

func tick(delta: float, p: Player) -> void:
	var m := who()
	target = _greeter.global_position
	if not is_instance_valid(_master):
		objective = "Buscá a %s" % m.name
		bar = -1.0
		return
	var c := _master.combatant
	bar = c.health / c.max_health()
	target = _master.global_position
	if _master.is_dead():
		_win()
		return
	var phase := phase_of(bar)
	if phase != _phase:
		_phase = phase
		say(String(m.name), "Fase %d. Ahora: %s." % [phase + 1, technique()])
		EnemyFx.burst(self, _master.global_position + Vector3.UP, Color("ffd274"), 30, 3.0)
		match GameSession.character.hero_class:
			"Druida":
				c.heal(c.max_health() * 0.1)
			"Ninja", "Asesino": # aparece a tu espalda
				_master.global_position = floor_at(p.global_position + p.global_basis.z * 3.0)
			"Mentalista":
				foe(&"espectro", _master.global_position + Vector3(2, 0, 0))
			"Guerrero":
				_master.buff_damage = 1.0 + 0.2 * phase
	objective = "Duelo · fase %d de 3 · %s" % [_phase + 1, technique()]
	_cast_in -= delta
	if _cast_in <= 0.0 and _pending.is_empty():
		_cast_in = EVERY - _phase
		var shape: StringName = m.shape[_phase]
		var origin := floor_at(p.global_position) if shape == &"circle" else floor_at(_master.global_position)
		var facing := (p.global_position - _master.global_position) * Vector3(1, 0, 1)
		Telegraph.spawn(self, shape, origin, facing, 3.5 if shape == &"circle" else 10.0, 70.0 if shape == &"cone" else 2.2, Color("ff5a2a"), 1.3)
		say(String(m.name), technique() + "!", 1.5)
		_pending = [1.3, shape, origin, facing.normalized()]
	if not _pending.is_empty():
		_pending[0] -= delta
		if _pending[0] <= 0.0:
			if hits(_pending[1], _pending[2], _pending[3], p.global_position):
				var hit := HitInfo.make(c, p.combatant.max_health() * 0.18, m.element, [&"tecnica"])
				p.combatant.receive(hit)
			EnemyFx.burst(self, (_pending[2] as Vector3) + Vector3.UP * 0.5, Color("ff8a3a"), 30, 4.0)
			_pending = []

static func hits(shape: StringName, origin: Vector3, facing: Vector3, at: Vector3) -> bool:
	var to := (at - origin) * Vector3(1, 0, 1)
	match shape:
		&"circle":
			return to.length() <= 3.5
		&"cone":
			return to.length() <= 10.0 and facing.angle_to(to) <= deg_to_rad(35.0)
	var forward := to.dot(facing)
	return forward >= 0.0 and forward <= 10.0 and (to - facing * forward).length() <= 1.1

func _win() -> void:
	var m := who()
	say(String(m.name), String(m.bye), 6.0)
	GameSession.set_flag(StringName("maestria_" + GameSession.character.hero_class), true)
	GameSession.character.talent_points += 1
	EventBus.toast.emit("Técnica de maestro: +1 punto de talento y remate potenciado", &"bien")
	Jobs.complete()
