extends Node3D
## Arena plana con navmesh. Con `-- auto` corre la suite; si no, muestra `muestra` para capturas.

const REGULAR: Array[StringName] = [&"acechador", &"guardian", &"hechicero", &"invocador", &"espectro", &"esbirro_oseo", &"guardia_orden", &"adepto_circulo"]
const BOSSES: Array[StringName] = [&"custodio", &"madre_ecos", &"coloso_prismatico", &"gran_inquisidor", &"archimaga_selene", &"primer_arcanista"]

## Ids a mostrar en la captura.
@export var muestra: String = "acechador,guardian,hechicero,invocador,espectro,esbirro_oseo"
## Si es jefe, dispara su ataque indicado para ver el aviso.
@export var ataque: String = ""
@export var elite: bool = false

var dummy: Node3D
var player: Combatant
var actors: Node3D
var fails: PackedStringArray = []
var checks := 0

func _ready() -> void:
	_build_arena()
	if "auto" in OS.get_cmdline_user_args():
		_run.call_deferred()
	else:
		_show.call_deferred()

func _build_arena() -> void:
	var region := NavigationRegion3D.new()
	var nm := NavigationMesh.new()
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	nm.vertices = PackedVector3Array([Vector3(-40, 0, -40), Vector3(40, 0, -40), Vector3(40, 0, 40), Vector3(-40, 0, 40)])
	nm.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	region.navigation_mesh = nm
	add_child(region)
	var floor_body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80, 1, 80)
	cs.shape = box
	floor_body.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = box.size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.19, 0.18)
	bm.material = mat
	mi.mesh = bm
	floor_body.add_child(mi)
	floor_body.position.y = -0.5
	add_child(floor_body)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.05, 0.08)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.45, 0.47, 0.6)
	e.ambient_light_energy = 0.8
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.glow_enabled = true
	env.environment = e
	add_child(env)
	actors = Node3D.new()
	add_child(actors)

# --- Capturas ---

func _show() -> void:
	var ids := muestra.split(",")
	_spawn_dummy(Vector3(0, 0, 40))
	for i in ids.size():
		var e := spawn(StringName(ids[i]), Vector3((i - (ids.size() - 1) * 0.5) * 2.6, 0, 0), {"elite": elite})
		e.rotation.y = PI
		if ataque != "":
			await get_tree().physics_frame
			e.target = player
			for a: Dictionary in e.def.attacks:
				if a.id == ataque:
					dummy.position = Vector3(0, 0, 6)
					if e is Boss:
						(e as Boss).fighting = true
					e.start_attack(a)
					e.state_time = EnemyAttacks.windup(a) * 0.6
		e.set_physics_process(ataque != "")

# --- Utilidades ---

func _spawn_dummy(pos: Vector3, hp: float = 1.0e7) -> void:
	dummy = Node3D.new()
	dummy.add_to_group(&"player")
	var c := Combatant.new()
	c.name = "Combatant"
	var s := StatBlock.new()
	s.set_base(&"vida_max", hp)
	s.set_base(&"mana_max", 100.0)
	c.setup(s, 1, Combatant.Faction.PLAYER)
	dummy.add_child(c)
	dummy.position = pos
	add_child(dummy)
	player = c

func spawn(id: StringName, pos: Vector3, opts: Dictionary = {}) -> Enemy:
	opts["parent"] = actors
	return EnemyFactory.spawn(id, int(opts.get("level", 1)), pos, opts)

func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails.append(msg)
		print("FALLA ", msg)

func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

## Corre hasta que cond sea verdadera o pasen `seconds` de juego.
func until(cond: Callable, seconds: float) -> bool:
	for i in ceili(seconds * 60.0):
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()

func clear() -> void:
	for c in actors.get_children():
		c.queue_free()
	for g: StringName in [&"enemy_hazards", &"enemy_projectiles"]:
		for n: Node in get_tree().get_nodes_in_group(g):
			n.queue_free()
	AttackTokens.reset()
	if dummy:
		dummy.queue_free()
		dummy = null
	await frames(3)

func bolt(amount: float = 25.0, dir: Vector3 = Vector3.FORWARD) -> HitInfo:
	var h := HitInfo.make(player, amount, &"fuego", [&"hechizo", &"proyectil"])
	h.can_crit = false
	h.direction = dir
	return h

# --- Suite ---

func _run() -> void:
	await frames(3)
	GameSession.new_game(0, "Prueba", &"normal")
	CombatResolver.rng.seed = 1
	_data()
	await _senses()
	await _tokens()
	await _combat_cycles()
	await _rules()
	await _spawner()
	await _bosses()
	print("ENEMIGOS %s: %d chequeos, %d fallas" % ["OK" if fails.is_empty() else "MAL", checks, fails.size()])
	get_tree().quit(0 if fails.is_empty() else 1)

func _data() -> void:
	ok(Array(Database.validate()).filter(func(s: String) -> bool: return s.begins_with("enemy")).is_empty(), "referencias de enemigos")
	for def: EnemyDefinition in Database.all(&"enemy"):
		ok(not def.attacks.is_empty(), "%s sin ataques" % def.id)
		for a: Dictionary in def.attacks:
			var label := "%s/%s" % [def.id, a.get("id", "?")]
			if EnemyAttacks.is_strong(a):
				ok(EnemyAttacks.windup(a) >= 0.6 and float(a.windup) >= 0.6, label + " aviso corto")
			var dmg := def.base_damage * float(a.damage_mult)
			ok(dmg == 0.0 or (dmg >= 4.0 and dmg <= 22.0), "%s daño %s" % [label, dmg])
	for base: String in ["acechador", "guardian", "hechicero", "invocador", "espectro", "esbirro_oseo"]:
		for v: String in ["pantano", "hielo", "vacio"]:
			var d := Database.get_def(&"enemy", StringName(base + "_" + v)) as EnemyDefinition
			var b := Database.get_def(&"enemy", StringName(base)) as EnemyDefinition
			ok(d != null and d.attacks.size() > b.attacks.size(), "variante %s_%s con patrón propio" % [base, v])

func _senses() -> void:
	await clear()
	_spawn_dummy(Vector3(0, 0, 12))
	var e := spawn(&"guardian", Vector3.ZERO)
	e.def = e.def
	await frames(30)
	ok(e.state == &"patrulla", "de espaldas no ve: " + e.state)
	EventBus.noise_made.emit(Vector3(0, 0, 8), 12.0, dummy)
	ok(e.state == &"alerta", "el ruido alerta: " + e.state)
	ok(await until(func() -> bool: return e.state in [&"persecucion", &"ataque"], 6.0), "alerta → persecución: " + e.state)
	await clear()
	_spawn_dummy(Vector3(0, 0, -10))
	var wall := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(10, 4, 0.5)
	cs.shape = box
	wall.add_child(cs)
	wall.position = Vector3(0, 2, -5)
	actors.add_child(wall)
	var hidden := spawn(&"guardian", Vector3.ZERO)
	await frames(30)
	ok(not hidden.can_see(player), "la pared tapa la visión")
	wall.queue_free()
	ok(await until(func() -> bool:
		if hidden.state == &"patrulla":
			hidden.rotation.y = 0.0
		return hidden.state != &"patrulla", 2.0), "sin pared lo ve")
	await clear()
	_spawn_dummy(Vector3(0, 0, -9))
	var a := spawn(&"esbirro_oseo", Vector3.ZERO, {"group": &"g"})
	var b := spawn(&"esbirro_oseo", Vector3(4, 0, 12), {"group": &"g"})
	await frames(30)
	ok(a.target != null and b.target != null, "la alerta se propaga al grupo")
	dummy.position = Vector3(0, 0, 55)
	ok(await until(func() -> bool: return a.state == &"retirada", 12.0), "correa: retirada: " + a.state)
	await clear()

func _tokens() -> void:
	for diff: StringName in [&"historia", &"normal", &"pesadilla"]:
		await clear()
		GameSession.set_flag(&"dificultad", diff)
		_spawn_dummy(Vector3.ZERO)
		var list: Array[Enemy] = []
		for i in 6:
			var a := TAU * i / 6.0
			var e := spawn(&"esbirro_oseo", Vector3(cos(a), 0, sin(a)) * 3.0)
			e.engage(player)
			list.append(e)
		var peak := 0
		for f in 360:
			await get_tree().physics_frame
			peak = maxi(peak, list.filter(func(e: Enemy) -> bool: return e.state == &"ataque").size())
		ok(peak == AttackTokens.limit(&"melee"), "fichas %s: pico %d, límite %d" % [diff, peak, AttackTokens.limit(&"melee")])
	GameSession.set_flag(&"dificultad", &"normal")

## Cada enemigo completa ciclos de ataque contra un blanco quieto.
func _combat_cycles() -> void:
	var ids: Array = Database.all(&"enemy").filter(func(d: EnemyDefinition) -> bool: return not d.boss).map(func(d: EnemyDefinition) -> StringName: return d.id)
	for id: StringName in ids:
		await clear()
		seed(hash(String(id))) # hay golpes con hueco al azar: que cada corrida mida lo mismo
		_spawn_dummy(Vector3.ZERO)
		var e := spawn(id, Vector3(0, 0, 8))
		e.engage(player)
		var done := await until(func() -> bool: return _total(e) >= 3, 40.0)
		ok(done, "%s: %d ciclos (estado %s)" % [id, _total(e), e.state])
		ok(player.health < player.max_health(), "%s no hizo daño" % id)

func _total(e: Enemy) -> int:
	var n := 0
	for k: Variant in e.attacks_done:
		n += int(e.attacks_done[k])
	return n

func _hits_to_kill(id: StringName, dir: Vector3 = Vector3.BACK) -> int:
	var e := spawn(id, Vector3.ZERO)
	# Comprobar la vida de la arena y aislar las resistencias del multiplicador de dificultad.
	var factor := float(Formulas.DIFF_ENEMY_HP[GameSession.difficulty])
	ok(e.combatant.max_health() == roundf(Formulas.enemy_hp(e.def.base_hp, 1) * factor), "vida por dificultad " + id)
	var n := 0
	while not e.is_dead() and n < 50:
		e.combatant.receive(bolt(25.0 * factor, dir))
		n += 1
	e.queue_free()
	return n

func _rules() -> void:
	await clear()
	_spawn_dummy(Vector3(0, 0, 30))
	# El enemigo mira a -Z: un tiro que viaja hacia +Z le pega de frente.
	for pair: Array in [[&"acechador", 3], [&"esbirro_oseo", 2], [&"hechicero", 3], [&"invocador", 4], [&"espectro", 4], [&"guardian", 11]]:
		var n := _hits_to_kill(pair[0])
		ok(n == pair[1], "%s muere en %d golpes, esperaba %d" % [pair[0], n, pair[1]])
	ok(_hits_to_kill(&"guardian", Vector3.FORWARD) <= 3, "el núcleo trasero del guardián rinde más")
	var g := spawn(&"guardian", Vector3.ZERO) as Guardian
	await frames(2)
	dummy.position = Vector3(0, 0, 4)
	g.engage(player)
	await frames(30)
	ok(absf(angle_difference(g.rotation.y, PI)) > 0.8, "el guardián gira lento")
	g.queue_free()
	var s := spawn(&"espectro", Vector3(5, 0, 0)) as Espectro
	s.engage(player)
	ok(await until(func() -> bool: return s.ethereal, 8.0), "espectro pasa a etéreo")
	var before := s.combatant.health
	s.combatant.receive(bolt())
	ok(before - s.combatant.health < 8.0, "etéreo casi no recibe daño")
	ok(await until(func() -> bool: return not s.ethereal, 6.0), "vuelve vulnerable")
	s.queue_free()
	# Control: rendimientos decrecientes y nunca aturdido para siempre.
	var e := spawn(&"acechador", Vector3(-5, 0, 0))
	var applied := 0
	for i in 6:
		if e.combatant.apply_status(&"aturdido", 1.0):
			applied += 1
		e.combatant.remove_status(&"aturdido")
	ok(applied == 3, "resistencia a control: %d aplicaciones" % applied)
	var staggers := [0]
	e.state_changed.connect(func(st: StringName) -> void:
		if st == &"aturdido":
			staggers[0] += 1)
	e.combatant.stats.set_base(&"vida_max", 100000.0)
	e.combatant.refill()
	e.engage(player)
	for i in 240:
		if i % 6 == 0:
			e.combatant.receive(bolt())
		await get_tree().physics_frame
	ok(staggers[0] >= 1 and staggers[0] <= 1, "tambaleo sin encadenar: %d en 4 s" % staggers[0])
	for affix: StringName in EliteAffixes.ALL:
		var el := spawn(&"esbirro_oseo", Vector3(10, 0, 0), {"affixes": [affix]})
		el.engage(player)
		await frames(420)
		ok(el.elite and el.find_child("aura_*", false, false) != null, "élite %s con aura" % affix)
		el.combatant.receive(bolt(100000.0))
		await frames(90)
	var auto := spawn(&"esbirro_oseo", Vector3(12, 0, 0), {"elite": true, "level": 25})
	ok(auto.affixes.size() == 2, "élite de nivel alto con 2 afijos")
	auto.combatant.receive(bolt(100000.0))
	var corpse: WeakRef = weakref(auto)
	ok(await until(func() -> bool: return corpse.get_ref() == null, 5.0), "el cadáver se limpia")

func _spawner() -> void:
	await clear()
	_spawn_dummy(Vector3(0, 0, 38))
	GameSession.world.killed_unique.clear()
	var sp := EnemySpawner.new()
	sp.spawner_id = &"prueba"
	sp.enemy_ids = [&"acechador"]
	sp.count = 3
	sp.region_tag = &"hielo"
	actors.add_child(sp)
	sp.spawn_group()
	ok(sp.alive.size() == 3 and sp.alive[0].def.id == &"acechador_hielo", "grupo con variante regional")
	sp.alive[0].combatant.receive(bolt(100000.0))
	ok(GameSession.world.killed_unique.has(&"prueba/0"), "la muerte persiste")
	ok(sp.is_dead_slot(0), "no reaparece antes de descansar")
	EventBus.shrine_activated.emit(&"x")
	await frames(3)
	sp.spawn_group()
	ok(sp.alive.size() == 3 and not GameSession.world.killed_unique.has(&"prueba/0"), "descansar repuebla")
	await clear()
	_spawn_dummy(Vector3.ZERO)
	var dir := EncounterDirector.new()
	dir.waves = [[&"esbirro_oseo"], [&"esbirro_oseo"]]
	actors.add_child(dir)
	var finished := [false]
	dir.finished.connect(func() -> void: finished[0] = true)
	dir.start()
	for w in 2:
		await frames(5)
		for en: Enemy in dir.alive.duplicate():
			en.combatant.receive(bolt(100000.0))
	ok(await until(func() -> bool: return finished[0], 2.0), "las oleadas terminan")

## Bot que pega cada 0,25 s. No toca los braseros: el jefe tiene que caer igual.
func _bosses() -> void:
	for id: StringName in BOSSES:
		await clear()
		GameSession.character.grimoire = {&"hielo.proyectil.explosion": {}, &"fuego.area.persistencia": {}}
		GameSession.character.runes = [&"fuego", &"hielo"]
		var alternate := id == &"primer_arcanista" or id == &"custodio"
		_spawn_dummy(Vector3(0, 0, 30))
		var boss := spawn(id, Vector3.ZERO, {"alternate": alternate}) as Boss
		var phases: Array[int] = []
		var ends: Array[bool] = []
		var started := [false]
		var on_phase := func(b: Node, p: int) -> void:
			if b == boss:
				phases.append(p)
		var on_end := func(b: Node, v: bool) -> void:
			if b == boss:
				ends.append(v)
		var on_start := func(b: Node) -> void: started[0] = started[0] or b == boss
		EventBus.boss_phase.connect(on_phase)
		EventBus.boss_ended.connect(on_end)
		EventBus.boss_started.connect(on_start)
		await frames(5)
		ok(not boss.fighting, "%s espera fuera de la arena" % id)
		dummy.position = Vector3(0, 0, 6)
		ok(await until(func() -> bool: return boss.fighting, 2.0) and started[0], "%s empieza" % id)
		# Morir reinicia la pelea.
		await frames(200)
		boss.combatant.receive(bolt(200.0))
		EventBus.player_died.emit()
		await frames(2)
		ok(ends == [false] and boss.combatant.health == boss.combatant.max_health() and boss.phase == 1, "%s reinicia" % id)
		ends.clear()
		phases.clear()
		var used := {}
		var t := 0
		var seen_phase := 1
		var since := 0
		# Cada fase dura al menos 14 s antes de que el bot la rompa, para que use sus ataques.
		while is_instance_valid(boss) and not boss.is_dead() and t < 60 * 600:
			await get_tree().physics_frame
			t += 1
			if not boss.attack.is_empty():
				used[boss.attack.id] = true
			var floor_hp := boss.combatant.max_health() * (boss.def.phases[boss.phase - 1] if boss.phase <= boss.def.phases.size() else 0.0)
			if boss.phase != seen_phase:
				seen_phase = boss.phase
				since = t
			var hold := t - since < 60 * 14
			if t % 15 == 0 and (not hold or boss.combatant.health > floor_hp + boss.combatant.max_health() * 0.1):
				var at := dummy.position - boss.position
				boss.combatant.receive(bolt(200.0, -at.normalized()))
		var want: Array[int] = []
		for i in boss.def.phases.size():
			want.append(i + 2)
		ok(phases == want, "%s fases %s, esperaba %s" % [id, phases, want])
		ok(ends == [true], "%s termina con victoria %s" % [id, ends])
		ok(used.size() >= mini(4, boss.def.attacks.size()), "%s usa varios ataques: %s" % [id, used.keys()])
		print("jefe %s: %.0f s, ataques %s" % [id, t / 60.0, used.keys()])
		EventBus.boss_phase.disconnect(on_phase)
		EventBus.boss_ended.disconnect(on_end)
		EventBus.boss_started.disconnect(on_start)
	# Braseros: opcionales, potencian y al apagarlos se abre la ventana.
	await clear()
	_spawn_dummy(Vector3(0, 0, 6))
	var c := spawn(&"custodio", Vector3.ZERO) as BossCustodio
	await frames(180)
	var base := c.attack_damage(c.def.attacks[0])
	c.combatant.health = c.combatant.max_health() * 0.64
	await frames(5)
	ok(c.phase == 2 and c.lit_braziers() == 2, "dos braseros al 65 %")
	ok(c.attack_damage(c.def.attacks[0]) > base * 1.3, "los braseros potencian")
	await frames(120)
	for b: Destructible in c.braziers.duplicate():
		b.combatant.receive(bolt(100000.0))
	await frames(2)
	ok(c.lit_braziers() == 0 and c.state == &"aturdido", "sin braseros queda expuesto")
	await clear()
