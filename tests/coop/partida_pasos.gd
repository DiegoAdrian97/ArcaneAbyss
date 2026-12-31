extends "res://tests/partida_bot_pasos.gd"
## Uno crea la sala y se para al lado de un enemigo; el otro entra con el código, lo ve, le pega y lo mata; después se corta y vuelve.

func _run() -> void:
	var who := OS.get_cmdline_user_args()[0]
	var code := OS.get_cmdline_user_args()[1]
	GameSession.new_game(SLOT, who.capitalize(), &"normal")
	GameSession.set_flag(&"tutorial_pendiente", false)
	GameSession.character.level = 12
	await SceneRouter.start_game(SLOT)
	while SceneRouter.busy or World.current == null or player == null:
		await frames(1)
	await frames(30)
	player.combatant.benchmark_protected = true
	if who == "anfitrion":
		await _host(code)
	else:
		await _guest(code)
	SaveService.delete(SLOT)
	print("%s: %d bien, %d fallas" % [who, passes, fails.size()])
	get_tree().quit(1 if fails else 0)

func _prey() -> Enemy:
	for n in get_tree().get_nodes_in_group(&"enemies"):
		var e := n as Enemy
		if e and not e.def.boss and not e.combatant.dead and e.is_visible_in_tree():
			return e
	return null

func _host(code: String) -> void:
	Coop.slot = GameSession.slot
	await Coop.link.host(Coop._profile(), "", 4, code)
	_listen()
	check(Coop.net.local_id == 1, "abre la sala", Coop.net.status)
	UiManager.open(&"cooperativo")
	await frames(5)
	UiManager.close_all()
	var e: Enemy = null
	for spot: Vector3 in [Vector3(-97, 0, -40), Vector3(20, 0, 20), Vector3(174, 0, -160)]:
		await teleport(Vector3(spot.x, World.ground_y(spot), spot.z))
		for i in 240:
			e = _prey()
			if e:
				break
			await frames(1)
		if e:
			break
	if e == null: # de día y con las patrullas lejos puede no haber ninguno
		e = EnemyFactory.spawn(&"guardian", 10, player.global_position + Vector3(4, 0.5, 0), {"parent": World.current.actors})
	if not check(e != null, "hay un enemigo"):
		return
	await teleport(e.global_position + Vector3(4, 0.3, 0))
	# En proporción: cuando entra el invitado, la vida de los enemigos sube a la mitad más y en puntos parecería intacto.
	var full := e.combatant.health / e.combatant.max_health()
	print("      enemigo ", e.def.id, " vida ", e.combatant.health, " de ", e.combatant.max_health())
	var t := Time.get_ticks_msec()
	var least := full
	var hurt := false
	while Time.get_ticks_msec() - t < 90000 and not (hurt and _heard == "volvi"):
		await frames(2)
		if is_instance_valid(e) and not e.combatant.dead:
			e.global_position = _far() # lejos y quieto, para apuntarle
			least = minf(least, e.combatant.health / e.combatant.max_health())
		else:
			least = 0.0
		hurt = hurt or least < full - 0.001
	print("      al enemigo le quedó %.2f, ahora %s" % [least, "%.0f de %.0f" % [e.combatant.health, e.combatant.max_health()] if is_instance_valid(e) else "ya no está"])
	check(hurt, "el invitado lastima al enemigo de verdad", "%.2f de %.2f" % [least, full])
	await _story_host()
	Coop.link.leave()
	await frames(80)

func _guest(code: String) -> void:
	UiManager.open(&"cooperativo")
	await frames(5)
	Coop.enter(code, "")
	for i in 60 * 40:
		await frames(1)
		if Coop.net.local_id > 1 and Coop.net.poses.has(1):
			break
	if not check(Coop.net.local_id > 1, "entra con el código", Coop.net.status):
		return
	check(UiManager.is_open(), "la pantalla sigue abierta con la sala adentro")
	UiManager.close_all()
	await frames(200)
	var at: Vector3 = Coop.net.poses[1][2]
	await teleport(at + Vector3(0, 0.2, 2))
	await frames(60)
	check(Coop.actors.has(1), "ve al anfitrión")
	Coop.net.watch(true)
	for i in 60 * 40:
		await frames(1)
		var there: Vector3 = Coop.net.poses[1][2] if Coop.net.poses.has(1) else player.global_position
		if there.distance_to(player.global_position) > 8.0:
			await teleport(there + Vector3(0, 0.2, 2))
		if not Coop.shared.replicas.is_empty():
			break
	if not check(not Coop.shared.replicas.is_empty(), "ve a los enemigos del anfitrión", "%s %s" % [Coop.shared.region, Coop.zone]):
		return
	print("      réplicas ", Coop.shared.replicas.size())
	var hit := [0]
	Coop.net.combat_fx.connect(func(_w: int, _z: String, kind: String, _a: Vector3, _b: Vector3, _c: Color, _s: float, amount: float) -> void:
		if kind == "impact" and amount > 0:
			hit[0] += 1)
	for i in 12:
		var near := Vector3.INF
		var bait: Vector3 = Coop.net.poses[1][2] + FAR # el que sostiene el anfitrión, no otro que ande a la misma distancia
		for r: Node3D in Coop.shared.replicas.values():
			if not near.is_finite() or flat_dist(r.global_position, bait) < flat_dist(near, bait):
				near = r.global_position
		if not near.is_finite():
			print("      sin réplicas, vence en ", Coop.shared.expires - Time.get_ticks_msec(), " a ", player.global_position.distance_to(Coop.net.poses[1][2]))
			await frames(60)
			continue
		await teleport(near + Vector3(1.4, 0.1, 0))
		face(near + Vector3.UP)
		await press(PlayerCommand.ATTACK, 4)
		await frames(30)
	print("      golpes ", hit[0])
	check(hit[0] > 0, "sus golpes pegan", str(hit[0]))
	check(player.global_position.distance_to(Coop.net.poses[1][2]) > 50.0, "a más de 50 m del anfitrión", str(player.global_position.distance_to(Coop.net.poses[1][2])))
	Coop.net.peer.host.destroy()
	Coop.net._lost()
	for i in 60 * 40:
		await frames(1)
		if Coop.net.local_id > 1:
			break
	await frames(60)
	check(Coop.net.local_id > 1 and Coop.net.viewing, "vuelve solo y sigue combatiendo", Coop.net.status)
	await _story_guest()
	Coop.link.leave()
	await frames(80)
	check(get_tree().get_nodes_in_group(&"enemies").all(func(n: Node) -> bool: return not n is Enemy or not (n as Enemy).combatant.has_meta("coop_suspended")), "sus enemigos vuelven a ser suyos")

const FAR := Vector3(-62, 0, 0)

## A 62 m del anfitrión, sobre el suelo.
func _far() -> Vector3:
	var p := player.global_position + FAR
	return Vector3(p.x, World.ground_y(p), p.z)

var _heard := ""

func _hear(what: String, seconds := 60) -> bool:
	for i in seconds * 60:
		if _heard == what:
			return true
		await frames(1)
	return false

func _listen() -> void:
	Coop.net.message.connect(func(id: int, line: String) -> void:
		if id != Coop.net.local_id:
			_heard = line)

## Ataque a un invitado, muerte compartida, mazmorra con jefe y salida.
func _story_host() -> void:
	var guest := 0
	for id: int in Coop.net.members:
		if id != 1:
			guest = id
	for i in 600:
		if Coop.native.get_caster(guest):
			break
		await frames(1)
	var ally: SpellCaster = Coop.native.get_caster(guest)
	if not check(ally != null, "el invitado tiene cuerpo en el mundo del anfitrión"):
		return
	var spot := player.global_position + Vector3(3, 0, 0)
	spot.y = World.ground_y(spot) + 0.6
	var e := EnemyFactory.spawn(&"acechador", 10, spot, {"parent": World.current.actors})
	e.engage(ally.combatant)
	check(e.target == ally.combatant, "un enemigo lo elige de blanco")
	Coop.net.say("pegame")
	await _hear("dolio", 60)
	check(_heard == "dolio", "el enemigo le pega al invitado")
	for i in 600: # si se alejó un momento, su cuerpo se arma de nuevo
		ally = Coop.native.get_caster(guest)
		if ally:
			break
		await frames(1)
	var before := GameSession.character.stats_log.get(&"enemigos", 0) as int
	var h := HitInfo.make(ally.combatant, 99999.0, &"fisico", [&"arma"])
	e.combatant.receive(h)
	check(e.is_dead() and int(GameSession.character.stats_log.get(&"enemigos", 0)) == before + 1, "lo que mata el invitado le cuenta al anfitrión")
	await _hear("cobre", 20)
	check(_heard == "cobre", "el invitado cobra lo suyo")
	var params := Expedition.start(&"estrato_1" if Database.get_def(&"stratum", &"estrato_1") else (Database.all(&"stratum")[0] as StratumDefinition).id, 1, [], 1234)
	await SceneRouter.goto_dungeon(params)
	await frames(30)
	player.combatant.benchmark_protected = true
	check(await _hear("adentro", 90), "el invitado lo sigue a la mazmorra")
	var dungeon := World.current.level_root as DungeonBuilder
	await teleport(dungeon.rooms[dungeon.layout.boss].transform * dungeon.rooms[dungeon.layout.boss].markers(&"centro")[0].position + Vector3(0, 0.3, 0))
	Coop.net.say("jefe")
	check(await _hear("vi", 40), "el invitado ve y lastima al jefe")
	var boss: Enemy = null
	for n in get_tree().get_nodes_in_group(&"enemies"):
		if n is Boss:
			boss = n
	check(boss != null and boss.combatant.health < boss.combatant.max_health(), "el jefe perdió vida", str(boss.combatant.health / boss.combatant.max_health()) if boss else "")
	await frames(60)
	Expedition.extract()
	await SceneRouter.goto_region(&"valle", &"inicio")
	check(await _hear("afuera", 90), "salen juntos")
	await frames(60)
	GameSession.set_flag(&"montura_caballo", true)
	await teleport(Vector3(-24, World.ground_y(Vector3(-24, 0, 154)) + 0.2, 154)) # la plaza: la entrada es bajo techo y ahí no se monta
	await frames(10)
	await calm() # la pelea con el jefe dura 6 s más después del último golpe
	player.riding.mount(&"caballo")
	check(player.riding.active(), "el anfitrión monta", "pelea %s, %s" % [GameSession.in_combat, player.riding.why_not()])
	Coop.net.say("monto")
	check(await _hear("te veo", 30), "el invitado ve la montura")
	player.riding.dismount()

func _story_guest() -> void:
	_listen()
	await Coop.trip.go()
	await frames(60)
	check(player.global_position.distance_to(Coop.net.poses[1][2]) < 8.0, "el botón me lleva con él")
	Coop.net.say("volvi")
	check(await _hear("pegame"), "sigue la partida")
	player.combatant.benchmark_protected = false
	var life := player.combatant.health
	for i in 60 * 35:
		await frames(1)
		if player.combatant.health < life:
			break
		var near := _near()
		if near.is_finite() and near.distance_to(player.global_position) > 3.0 and i % 90 == 0:
			await teleport(near + Vector3(1.5, 0.2, 0))
	check(player.combatant.health < life, "me lastimaron", "%.0f de %.0f" % [player.combatant.health, life])
	player.combatant.benchmark_protected = true
	var xp := int(GameSession.character.stats_log.get(&"enemigos", 0))
	Coop.net.say("dolio")
	for i in 60 * 15:
		await frames(1)
		if int(GameSession.character.stats_log.get(&"enemigos", 0)) > xp:
			break
	check(int(GameSession.character.stats_log.get(&"enemigos", 0)) > xp, "cobro experiencia por la muerte")
	await frames(60)
	check(String(Coop.net.tale.get("zona", "")) != "", "sé dónde anda", str(Coop.net.tale))
	await Coop.trip.go()
	Coop.net.say("cobre")
	var home := Vector3(player.global_position)
	for i in 60 * 80:
		await frames(1)
		if Coop.trip.helping() and not SceneRouter.busy and not Coop.trip._going:
			break
	await frames(30)
	player.combatant.benchmark_protected = true
	check(Coop.trip.helping() and player.global_position.distance_to(Coop.net.poses[1][2]) < 20.0, "entro con él a la mazmorra")
	Coop.net.say("adentro")
	check(await _hear("jefe"), "va al jefe")
	for i in 300:
		await frames(1)
		if player.global_position.distance_to(Coop.net.poses[1][2]) > 4.0:
			await Coop.trip.go()
			player.combatant.benchmark_protected = true
		if Coop.shared.replicas.values().any(func(r: Node3D) -> bool: return r.get_meta("life_label").get_meta("who") != ""):
			break
	check(Coop.shared.replicas.values().any(func(r: Node3D) -> bool: return r.get_meta("life_label").get_meta("who") != ""), "veo al jefe")
	for i in 25:
		for r: Node3D in Coop.shared.replicas.values():
			if r.get_meta("life_label").get_meta("who") != "":
				await teleport(r.global_position + Vector3(1.8, 0.1, 0))
				face(r.global_position + Vector3.UP)
				break
		await press(PlayerCommand.ATTACK, 4)
		await frames(20)
	Coop.net.say("vi")
	for i in 60 * 80:
		await frames(1)
		if not Coop.trip.helping() and not SceneRouter.busy and not Coop.trip._going:
			break
	await frames(30)
	check(not Expedition.active() and player.global_position.distance_to(Coop.net.poses[1][2]) < 20.0, "salgo con él", "%s y él en %s %s" % [Expedition.active(), Coop.net.poses[1], Coop.zone])
	Coop.net.say("afuera")
	check(await _hear("monto", 30), "avisa que montó")
	await frames(60)
	var rider: PlayerBody = Coop.actors.get(1)
	var seen := rider != null and rider.has_meta("mount") and rider.reins
	check(seen and (rider.get_meta("mount") as MountLook).global_position.distance_to(Coop.net.poses[1][2]) < 4.0, "ve al anfitrión montado")
	if seen: # el anfitrión está en primera persona: el jinete va en la silla y no sobre la cruz
		var look := rider.get_meta("mount") as MountLook
		var at: Vector3 = look.global_transform.affine_inverse() * rider.global_position
		var sent: Vector3 = Coop.net.poses[1][7][3].origin
		check(at.distance_to(sent) < 0.1, "el jinete en su lugar", "%s y %s" % [at, sent])
	Coop.net.say("te veo")
	var own := Expedition.start(&"estrato_1", 1, [], 77)
	check(not Coop.trip.helping() and not own.get(&"coop", false), "su próxima expedición es suya")
	Expedition.extract()

func _near() -> Vector3:
	var out := Vector3.INF
	for r: Node3D in Coop.shared.replicas.values():
		if r.global_position.distance_to(player.global_position) < out.distance_to(player.global_position):
			out = r.global_position
	return out
