extends "res://tests/partida_bot_pasos.gd"
## Llamar, montar y andar en las dos; volar del valle a la ciudad, chocar con el borde del mapa, aterrizar, guardar en el aire.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/monturas.gd

var _peace := true ## el mundo abierto tiene enemigos sobre el camino: un golpe te baja y en pelea no viene nadie

func _calm(n: Node) -> void:
	if _peace and n is Enemy:
		n.queue_free.call_deferred()

func _run() -> void:
	get_tree().node_added.connect(_calm)
	GameSession.new_game(SLOT, "Monturas", &"normal")
	GameSession.character.level = 26
	GameSession.world.flags[&"paso_agujas"] = true
	await SceneRouter.start_game(SLOT)
	await loaded()
	for i in 3000:
		if World.current.continent.regions.size() == 2:
			break
		await get_tree().process_frame
	buff()
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		n.queue_free()
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 252)), 252))
	player.riding.tap()
	await frames(5)
	check(not player.riding.active() and not is_instance_valid(player.riding.actor), "sin montura no viene nadie")
	for id in Mounts.IDS:
		GameSession.set_flag(Mounts.flag(id), true)
	var speeds := {}
	check(Mounts.IDS == ([&"caballo", &"grifo", &"buey", &"pantera"] as Array[StringName]), "las cuatro monturas")
	for id: StringName in Mounts.IDS:
		await _get_on(id)
		speeds[id] = await _gallop(id)
		await _get_off(id)
	for id: StringName in speeds:
		check(speeds[id] > Player.SPRINT and speeds[id] <= Player.SPRINT * 1.4, "%s: apenas más que vos corriendo, aunque mantengas correr" % id, "%.1f m/s" % speeds[id])
	await _charge()
	await _no_fighting()
	await _thrown()
	await _fly()
	print("monturas: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

func _get_on(id: StringName) -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 314)), 314))
	GameSession.set_in_combat(false)
	player.riding.whistle(id)
	for i in 600:
		await frames(1)
		if is_instance_valid(player.riding.actor) and not player.riding.actor._coming:
			await frames(80)
			break
	var a := player.riding.actor
	check(is_instance_valid(a) and a.id == id and a.global_position.distance_to(player.global_position) < 5.0, "%s: viene al silbar" % id,
		"a %.1f m" % a.global_position.distance_to(player.global_position) if is_instance_valid(a) else "no hay: pelea %s, %s" % [GameSession.in_combat, player.riding.why_not()])
	if not is_instance_valid(a):
		return
	face(a.global_position + Vector3.UP * 1.0)
	await frames(4)
	var ready := player.interactor.target is Interactable and (player.interactor.target as Interactable).prompt.begins_with("Montar")
	check(ready, "%s: se puede montar con F" % id, "%s, animal en %s mira %.1f, jugador %s" % [player.interactor.target.get(&"prompt") if player.interactor.target else "nada", a.global_position, a.rotation.y, player.global_position])
	await press(PlayerCommand.INTERACT)
	await frames(40)
	check(player.riding.active() and player.riding.id == id, "%s: arriba" % id)
	check(absf(player.eye_position().y - player.global_position.y - Mounts.seat(id).y - Riding.EYE) < 0.1 or DisplayServer.get_name() == "headless" and player.riding.eye_height() > 1.7, "%s: se mira desde la silla" % id, str(player.riding.eye_height()))

func _get_off(id: StringName) -> void:
	await press(PlayerCommand.MOUNT)
	await frames(30)
	check(not player.riding.active() and player.is_on_floor(), "%s: abajo" % id)
	check(((player.get_node(^"Shape") as CollisionShape3D).shape as CapsuleShape3D).radius < 0.4, "%s: vuelve el cuerpo de a pie" % id)

func _gallop(id: StringName) -> float:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 252)), 252))
	var top := 0.0
	cmd.yaw = PI # por el camino al sur
	cmd.move = Vector2(0, 1)
	cmd.buttons |= PlayerCommand.SPRINT
	var from := player.global_position
	for i in 240:
		await frames(1)
		top = maxf(top, Vector2(player.velocity.x, player.velocity.z).length())
		if i == 90 and id != &"grifo": # con el grifo, saltar es levantar vuelo
			cmd.buttons |= PlayerCommand.JUMP
		elif i == 94:
			cmd.buttons &= ~PlayerCommand.JUMP
	cmd.buttons = 0
	cmd.move = Vector2.ZERO
	await frames(90)
	check(flat_dist(player.global_position, from) > 15.0, "%s: avanza" % id, "%.1f m" % flat_dist(player.global_position, from))
	check(absf(player.riding.pace) < 0.3, "%s: frena" % id, str(player.riding.pace))
	return top

## La embestida: un envión corto. Mantener la tecla no la estira ni la repite, y después vuelve a su paso.
func _charge() -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 252)), 252))
	await _get_on(&"caballo")
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 252)), 252))
	cmd.yaw = PI
	cmd.move = Vector2(0, 1)
	await frames(90)
	var fast := 0
	cmd.buttons |= PlayerCommand.DODGE
	for i in 200:
		await frames(1)
		fast += int(Vector2(player.velocity.x, player.velocity.z).length() > float(Mounts.DEFS[&"caballo"].speed) * 1.2)
	cmd.buttons = 0
	cmd.move = Vector2.ZERO
	check(fast > 12 and fast < 45, "embiste corto aunque la tecla siga apretada", "%d cuadros de 200" % fast)
	await frames(90)
	await _get_off(&"caballo")

## Atacar o usar algo desde la silla: baja solo y lo hace. Peleando no se monta.
func _no_fighting() -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 252)), 252))
	await _get_on(&"caballo")
	_peace = false
	var e := EnemyFactory.spawn(&"guardian", 20, player.global_position + Vector3(0, 0, 9))
	e.combatant.stats.set_base(&"vida_max", 100000.0)
	e.combatant.refill()
	e.process_mode = Node.PROCESS_MODE_DISABLED
	await frames(10)
	face(e.global_position + Vector3.UP)
	await press(PlayerCommand.ATTACK, 2)
	check(not player.riding.active() and player.combat.action != &"", "atacar montado te baja y ataca", String(player.combat.action))
	await frames(60)
	e.global_position = player.global_position + Vector3(0, 0, 60)
	GameSession.set_in_combat(false)
	await _get_on(&"caballo")
	var box := Chest.new()
	box.uid = &"prueba/cofre_montado"
	World.current.actors.add_child(box)
	box.global_position = player.global_position + Vector3(0, 0, 2.6)
	await frames(5)
	face(box.global_position + Vector3.UP * 0.4)
	await frames(6)
	await press(PlayerCommand.INTERACT)
	await frames(10)
	check(not player.riding.active() and box.is_done(), "abrir un cofre montado te baja y lo abre", str(player.interactor.target))
	box.queue_free()
	await frames(30)
	GameSession.set_in_combat(true)
	player.riding.whistle(&"caballo")
	await frames(20)
	check(not player.riding.active() and (not is_instance_valid(player.riding.actor) or player.riding.actor._coming == false), "peleando no viene nadie")
	if is_instance_valid(player.riding.actor):
		face(player.riding.actor.global_position + Vector3.UP)
		await press(PlayerCommand.INTERACT)
		await frames(20)
		check(not player.riding.active(), "ni te podés subir a la que está al lado")
	e.queue_free()
	_peace = true
	GameSession.set_in_combat(false)
	await frames(5)

## Cualquier daño te baja, por chico que sea.
func _thrown() -> void:
	await _get_on(&"caballo")
	var h := HitInfo.make(null, 1.0, &"arcano", [])
	h.dodgeable = false
	h.can_crit = false
	player.combatant.dodge_time = 0.0
	player.combatant.receive(h)
	await frames(40)
	check(not player.riding.active() and not is_instance_valid(player.riding.actor), "un rasguño te baja y guarda la montura")
	player.combatant.refill()
	GameSession.set_in_combat(false)
	await frames(90)

func _fly() -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 288)), 288))
	await _get_on(&"grifo")
	player.riding.look.once(&"land") # despegar de nuevo sin esperar el fin del aterrizaje
	await press(PlayerCommand.JUMP, 60)
	check(player.riding.flying, "el grifo levanta vuelo")
	player.head.third_person = true
	player.head._update_view(1.0)
	check(player.head.camera.position.z > 5.0 and not player.body.first_person, "tercera persona en vuelo")
	player.head.third_person = false
	player.head._update_view(1.0)
	var mount := player.riding.look
	check(mount.clip() == &"fly" and mount.anim.is_playing(), "del despegue al aleteo")
	var skeleton := mount._bones()
	for wing_side: String in ["l", "r"]:
		var wing := skeleton.find_bone("wing1_" + wing_side)
		var start := skeleton.get_bone_pose_rotation(wing)
		var sweep := 0.0
		for i in 9:
			await frames(4)
			sweep = maxf(sweep, start.angle_to(skeleton.get_bone_pose_rotation(wing)))
		check(sweep > deg_to_rad(10.0), "bate el ala " + wing_side, str(rad_to_deg(sweep)))
	await press(PlayerCommand.MOUNT)
	check(player.riding.active(), "no te podés bajar en el aire")
	var magic := player.combatant.mana
	await press(PlayerCommand.ATTACK, 8)
	await press(PlayerCommand.SKILL_Q, 8)
	check(player.combat.action in [&"", &"idle"] and player.combatant.mana >= magic, "en el aire no se pelea", "%s" % player.combat.action)
	var h := HitInfo.make(null, 5.0, &"arcano", [])
	h.dodgeable = false
	player.combatant.dodge_time = 0.0
	player.combatant.receive(h)
	await frames(10)
	check(player.riding.active() and player.riding.flying, "en el aire un golpe no te tira")
	GameSession.set_in_combat(false)
	player.combatant.refill()
	cmd.yaw = PI
	cmd.pitch = 0.25
	cmd.move = Vector2(0, 1) # sin Correr: en vuelo es planear
	var t := 0
	while t < 60 * 75 and player.global_position.z < 928.0:
		await frames(1)
		if player.global_position.y > 100.0:
			cmd.pitch = 0.0
		t += 1
	check(GameSession.world.region == &"ciudad", "volando se llega a la ciudad", "en %.0f s, %s" % [t / 60.0, player.global_position.round()])
	print("      %.0f s de vuelo" % (t / 60.0))
	var snap := SaveService.snapshot()
	var y: float = GameSession.world.position.y
	check(y < 40.0 and player.global_position.y > 60.0, "guardar volando guarda el piso", "%.0f y %.0f" % [y, player.global_position.y])
	# Contra los cuatro bordes del mundo, arrancando a 60 m de cada uno, y el techo.
	var lo := Vector2(MundoData.X0, MundoData.Z0) + Vector2.ONE * (Mundo.BORDE + Continent.EDGE)
	var hi := lo + Vector2.ONE * (MundoData.LADO - 2.0 * (Mundo.BORDE + Continent.EDGE))
	for side: Array in [[PI, "sur", Vector3(0, 0, hi.y)], [PI / 2.0, "oeste", Vector3(lo.x, 0, 928)],
			[-PI / 2.0, "este", Vector3(hi.x, 0, 928)], [0.0, "norte", Vector3(0, 0, lo.y)]]:
		var rim: Vector3 = side[2]
		rim.y = World.ground_y(rim) + 60.0 # en los bordes hay sierra: la ladera sube hacia afuera
		await _to_air(rim + Basis(Vector3.UP, side[0]).z * 60.0)
		cmd.yaw = side[0]
		cmd.pitch = 0.0
		cmd.buttons = 0
		cmd.move = Vector2(0, 1)
		await frames(60 * 15)
		var p := player.global_position
		var left: float = World.current.continent.edge(p).left
		check(left > -1.0 and left < 40.0, "no se sale por el %s" % side[1], str(p.round()))
	cmd.move = Vector2(0, 1)
	await _to_air(Vector3(0, 140, 878)) # sobre la ciudad: en la sierra el techo sube con el suelo
	cmd.pitch = 1.2
	cmd.buttons = PlayerCommand.JUMP | PlayerCommand.SPRINT
	await frames(60 * 12)
	check(player.global_position.y < Mounts.CEILING + 8.0, "ni por arriba", "%.0f m" % player.global_position.y)
	# Aterriza en la plaza y se baja.
	cmd.buttons = 0
	cmd.move = Vector2.ZERO
	cmd.pitch = 0.0
	await _to_air(Vector3(0, 60, 928 - 50))
	await _floor_ready()
	cmd.move = Vector2(0, -1)
	for i in 60 * 20:
		await frames(1)
		if not player.riding.flying:
			break
	cmd.move = Vector2.ZERO
	await frames(30)
	check(not player.riding.flying and player.is_on_floor() and not player.dead, "aterriza", str(player.global_position.round()))
	await _get_off(&"grifo")
	check(player.combatant.health > player.combatant.max_health() * 0.9, "sin un rasguño")
	# Ganarse un animal estando arriba de otro: queda uno solo.
	var gift := MountLook.make(&"caballo")
	World.current.actors.add_child(gift)
	World.current.actors.remove_child(gift)
	player.riding.adopt(&"caballo", gift, World.current.beside(player.global_position), 0.0)
	await frames(600) # el grifo que se va, se va volando
	var loose := World.current.actors.get_children().filter(func(n: Node) -> bool: return n is MountActor and not n.is_queued_for_deletion())
	check(not player.riding.active() and loose.size() == 1 and (loose[0] as MountActor).id == &"caballo", "el que se gana es el que queda", str(loose.size()))

## Volvemos de lejos: que se arme el piso. Se carga en otro hilo y sin ventana los cuadros corren más rápido que eso.
func _floor_ready() -> void:
	for i in 600:
		if World.current.continent.under(player.global_position) != null:
			break
		OS.delay_msec(50)
		await frames(1)
	await frames(30)

func _to_air(at: Vector3) -> void:
	player.global_position = at
	player.velocity = Vector3.ZERO
	player.riding.pace = 0.0
	player.riding.flying = true
	await frames(5)
