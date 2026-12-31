extends Node
## El bot juega con PlayerCommand sobre las escenas reales: camina por la navmesh, usa con F,
## pelea con sus armas y habla eligiendo opciones. Para ahorrar tiempo se teletransporta por el
## camino hasta unos metros antes de cada destino (y exige que el camino exista).

const SLOT := 1
const NEAR := 9.0
## Los mismos dados en cada corrida: una falla se busca con la misma cripta y los mismos golpes. Lo que depende
## del reloj (cargas en hilo) puede variar igual; otras criptas las recorre cripta_semillas.
const SEMILLA := 7

var player: Player:
	get:
		return World.current.player if World.current else null
var cmd := PlayerCommand.new()
var fails: PackedStringArray = []
var passes := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -100
	SettingsService.set(&"path", "user://test/settings.cfg")
	SaveService.dir = "user://test/saves_bot"
	SaveService.delete(SLOT)
	seed(SEMILLA)
	CombatResolver.rng.seed = SEMILLA
	print("semilla ", SEMILLA)
	_run.call_deferred()


func _physics_process(delta: float) -> void:
	if player and not get_tree().paused and not UiManager.is_open():
		player.get_node(^"PlayerInput").set_physics_process(false)
		cmd.tick += 1
		player.apply_command(cmd, delta)


# ------------------------------------------------------------------ reporte

func check(ok: bool, what: String, why: String = "") -> bool:
	if ok:
		passes += 1
		print("OK    ", what)
	else:
		fails.append(what)
		print("FALLA ", what, "  ", why, "  [jugador ", str(player.global_position.round()) if player else "-", "]")
	return ok


func step_id(q: StringName) -> String:
	var s := QuestService.current_step(q)
	return String(s.id) if s else String(QuestService.state(q))


## El paso actual de la misión cambió (o la misión terminó).
func passed(q: StringName, step: String, seconds: float = 3.0, why: String = "") -> bool:
	for i in int(seconds * 60):
		if done_step(q, step):
			break
		await frames(1)
	var ok := check(done_step(q, step), "%s/%s" % [q, step], why if why != "" else "sigue en '%s'" % step_id(q))
	await _foto_paso("%s_%s" % [q, step])
	return ok


var _fotos := 0

## Recorrido (tools/recorrido): con una carpeta de argumento y ventana, una foto por paso de misión.
func _foto_paso(nombre: String) -> void:
	var a := OS.get_cmdline_user_args()
	if a.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	_fotos += 1
	var img := get_tree().root.get_texture().get_image()
	if img == null: # driver dummy: no hay nada dibujado
		return
	img.save_jpg(a[0].path_join("%02d_%s.jpg" % [_fotos, nombre]), 0.85)


func done_step(q: StringName, step: String) -> bool:
	if QuestService.state(q) == &"completada":
		return true
	if QuestService.state(q) != &"activa":
		return false
	var steps := (Database.get_def(&"quest", q) as QuestDefinition).steps
	for i in steps.size():
		if String(steps[i].id) == step:
			return int(GameSession.character.quests[q][&"step"]) > i
	return false


# ------------------------------------------------------------------ primitivas

func frames(n: int) -> void:
	for i in n:
		_wait_models()
		await get_tree().physics_frame


## Con --fixed-fps el juego corre más rápido que el reloj, pero los modelos se cargan en hilo: un enemigo tardaba
## en aparecer muchos más cuadros que jugando. Mientras falte alguno, el cuadro lo espera (con tope).
func _wait_models() -> void:
	var left := 10
	for path: String in Streaming._asked:
		if Streaming._held.has(path):
			continue
		while left > 0 and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			OS.delay_msec(5)
			left -= 1


func press(bit: int, held: int = 2) -> void:
	cmd.buttons |= bit
	await frames(held)
	cmd.buttons &= ~bit
	await frames(2)


func face(point: Vector3) -> void:
	var to := point - player.eye_position()
	cmd.yaw = atan2(-to.x, -to.z)
	cmd.pitch = atan2(to.y, Vector2(to.x, to.z).length())


func flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func route(from: Vector3, to: Vector3) -> PackedVector3Array:
	var query := NavigationPathQueryParameters3D.new()
	query.map = player.get_world_3d().navigation_map
	query.start_position = from
	query.target_position = to
	query.path_search_max_polygons = 0
	var result := NavigationPathQueryResult3D.new()
	NavigationServer3D.query_path(query, result)
	return result.path


func teleport(at: Vector3) -> void:
	player.global_position = at + Vector3.UP * 0.1
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	await frames(3)


## Camina en línea hacia un punto; salta si se traba. true = llegó a `near` metros.
func walk_line(to: Vector3, near: float, seconds: float = 6.0) -> bool:
	var last := player.global_position
	for i in int(seconds * 60):
		if flat_dist(player.global_position, to) <= near:
			cmd.move = Vector2.ZERO
			return true
		var d := to - player.global_position
		cmd.yaw = atan2(-d.x, -d.z)
		cmd.pitch = 0.0
		cmd.move = Vector2(0, 1)
		await frames(1)
		if i % 30 == 29:
			if flat_dist(player.global_position, last) < 0.5:
				cmd.buttons |= PlayerCommand.JUMP
				await frames(2)
				cmd.buttons &= ~PlayerCommand.JUMP
			last = player.global_position
	cmd.move = Vector2.ZERO
	return flat_dist(player.global_position, to) <= near


func walk_path(path: PackedVector3Array, near: float) -> bool:
	for i in range(1, path.size()):
		var goal := near if i == path.size() - 1 else 0.5
		if await walk_line(path[i], goal, 3.0 + flat_dist(player.global_position, path[i]) / 3.0):
			continue
		# Trabado: rodear de costado (una urna o un escombro puesto después de la navmesh).
		# Ocho direcciones con salto: lo que haría un jugador. Si ninguna libra, es una trampa real.
		var through := false
		var was := player.global_position
		for n in 8:
			await press(PlayerCommand.ATTACK)
			cmd.yaw = TAU * n / 8.0
			cmd.move = Vector2(0, 1)
			cmd.buttons |= PlayerCommand.JUMP
			await frames(20)
			cmd.buttons &= ~PlayerCommand.JUMP
			await frames(20)
			if await walk_line(path[i], maxf(goal, 0.9), 2.5):
				through = true
				break
		if not through:
			bump()
			return false
	return true


## Qué traba: el nodo chocado y su interactuable, si es uno.
func bump() -> void:
	for c in player.get_slide_collision_count():
		var hit := player.get_slide_collision(c)
		var node := hit.get_collider() as Node
		var owner_ := node
		while owner_ and not (owner_ is Interactable or owner_ is RoomTemplate):
			owner_ = owner_.get_parent()
		var what := ""
		if owner_ is Interactable:
			what = "%s %s en %s" % [(owner_.get_script() as Script).get_global_name(), (owner_ as Interactable).uid, (owner_ as Node3D).global_position]
		elif owner_:
			what = "sala %s" % owner_.name
		print("      choca en ", hit.get_position(), " normal ", hit.get_normal(), " con ", node.name, " [", what, "]")


## Peleando se puede quedar parado arriba de un mueble (un sarcófago): la tapa es una isla de la navmesh, sin camino a ningún lado.
## Se baja caminando, como un jugador. Un corte de verdad en la sala sigue fallando: no hay camino tampoco desde abajo.
func get_down(to: Vector3) -> void:
	for n in 3:
		var path := route(player.global_position, to)
		if path.is_empty() or flat_dist(path[-1], to) <= 3.5 or flat_dist(path[-1], player.global_position) > 3.0:
			return
		var top := player.global_position
		var away := Vector3(to.x - top.x, 0.0, to.z - top.z).normalized().rotated(Vector3.UP, TAU * n / 3.0)
		await walk_line(top + away * 4.0, 0.5, 1.5)
		await frames(20)
		if player.global_position.y < top.y - 0.3:
			print("      estaba arriba de algo en ", top.round(), ", bajó a ", player.global_position.round())


## Va hasta `near` metros de un punto: camino completo por navmesh, salto al tramo final y caminata.
func go(to: Vector3, near: float = 1.6, what: String = "") -> bool:
	# La navmesh no entra a lo de Ysra: se sale y se entra por la puerta, como el jugador.
	var inside := in_house(to)
	if in_house(player.global_position) and not inside:
		await door(false)
	elif inside:
		if not in_house(player.global_position):
			await go(house_point(1.1, -4.6, to.y), 0.6, what)
			await door(true)
		return await walk_line(to, near) or check(false, "caminar " + what, "trabado dentro de la casa")
	await get_down(to)
	var path := route(player.global_position, to)
	if path.is_empty() or flat_dist(path[-1], to) > 3.5:
		return check(false, "camino " + what, "sin camino a %s (corta en %s)%s" % [to.round(), "-" if path.is_empty() else str(path[-1].round()),
			", cripta %s" % dungeon.layout.get("seed", "?") if dungeon else ""])
	var left := 0.0
	for i in range(path.size() - 1, 0, -1):
		var seg := path[i].distance_to(path[i - 1])
		if left + seg > NEAR:
			await teleport(path[i].lerp(path[i - 1], (NEAR - left) / seg))
			path = route(player.global_position, to)
			break
		left += seg
	if not await walk_path(path, near) and flat_dist(player.global_position, to) > near + 0.6:
		return check(false, "caminar " + what, "trabado yendo a %s" % to.round())
	return true


func house_point(x: float, z: float, y: float) -> Vector3:
	var at := PoiRescoldo.ysra_point(x, z)
	return Vector3(at.x, y, at.y)


func in_house(p: Vector3) -> bool:
	var v := Vector3(p.x - PoiRescoldo.YSRA.x, 0, p.z - PoiRescoldo.YSRA.y).rotated(Vector3.UP,
		-RegionKit.face(PoiRescoldo.YSRA.x, PoiRescoldo.YSRA.y, PoiRescoldo.C.x, PoiRescoldo.C.y)) / PoiRescoldo.YSRA_SCALE
	return absf(v.x) < 3.2 and absf(v.z) < 2.8


func door(entering: bool) -> void:
	var points: Array = [Vector2(1.1, -1.6), Vector2(1.1, -4.2)]
	if entering:
		points.reverse()
	for p: Vector2 in points:
		if not await walk_line(house_point(p.x, p.y, player.global_position.y), 0.35, 5.0):
			check(false, "puerta de lo de Ysra", "trabado al %s" % ("entrar" if entering else "salir"))


func interactable(uid: String) -> Interactable:
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		var a := n as Interactable
		if a and (String(a.uid) == uid or String(a.uid) == "%s/%s" % [GameSession.world.region, uid]):
			return a
	return null


## Enfoca el objeto con la mira (como el jugador) y aprieta F.
func use(node: Interactable, what: String) -> bool:
	if node == null:
		return check(false, what, "no existe el interactuable")
	var center := node.global_position + Vector3.UP * minf(node.use_size.y * 0.5, 0.8)
	if flat_dist(player.global_position, center) > 2.2 or in_house(center) != in_house(player.global_position):
		if not await go(node.global_position, 1.9, what):
			return false
	for attempt in 9:
		if attempt > 0:
			var around := node.global_position + Vector3(1.9, 0, 0).rotated(Vector3.UP, TAU * attempt / 8.0)
			await walk_line(around, 0.3, 2.0)
		if attempt == 1:
			# Puede haber quedado una pared en el medio: seguir el camino hasta pegarse.
			if in_house(node.global_position):
				await walk_line(node.global_position, 1.2, 3.0)
			else:
				await walk_path(route(player.global_position, node.global_position), 0.9)
		if flat_dist(player.global_position, node.global_position) > 2.6: # un vecino que va caminando
			await walk_line(node.global_position, 1.6, 4.0)
		if node is Shrine or node is Portal: # en pleno combate no atienden
			await calm()
		center = node.global_position + Vector3.UP * minf(node.use_size.y * 0.5, 0.8)
		face(center)
		await frames(3)
		if player.interactor.target == node:
			await press(PlayerCommand.INTERACT)
			return true
	var t := player.interactor.target
	var path := route(player.global_position, node.global_position)
	return check(false, what, "no se puede enfocar (enabled=%s, foco=%s, a %.1f m, objeto en %s, camino termina en %s)" % [node.enabled,
		t.name if t else "nada", player.global_position.distance_to(node.global_position), node.global_position,
		"-" if path.is_empty() else str(path[-1])])


func npc(id: StringName) -> Npc:
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		if (n as Npc).npc_id == id:
			return n as Npc
	return null


## Habla con el NPC y elige, en orden, las opciones cuyo texto se pasa.
func talk(id: StringName, choices: Array, what: String) -> bool:
	var who := npc(id)
	if who == null:
		return check(false, what, "no está el NPC " + id)
	for i in 900:
		if GameSession.in_combat and i % 120 == 0: # puede llegar otro mientras espera
			await clear_around(player.global_position, 36.0)
		if not who.walking and not GameSession.in_combat:
			break
		await frames(1)
	if not await use(who.talk_area, what):
		return false
	await frames(2)
	if UiManager.current != &"dialogo":
		return check(false, what, "no se abrió el diálogo (%s, ánimo %s, combate %s, lejos %.1f)" % [UiManager.current, who.mood(), GameSession.in_combat,
			who.global_position.distance_to(player.global_position)])
	var screen: Node = UiManager.get("_screen")
	for text: String in choices:
		var options: Array = screen.call(&"options")
		var found := options.filter(func(o: Dictionary) -> bool: return String(o.text) == text)
		if found.is_empty():
			var seen := options.map(func(o: Dictionary) -> String: return o.text)
			UiManager.close()
			return check(false, what, "falta la opción '%s' (hay %s)" % [text, seen])
		screen.call(&"pick", found[0])
		if UiManager.current != &"dialogo":
			break
	UiManager.close()
	await frames(3)
	return true


func enemies(id: StringName, around: Vector3, radius: float) -> Array:
	return get_tree().get_nodes_in_group(&"enemies").filter(func(n: Node) -> bool:
		var e := n as Enemy
		return e != null and not e.is_dead() and not e.is_queued_for_deletion() \
			and (id == &"" or e.def.id == id) and e.global_position.distance_to(around) < radius)


## Quién hay cerca y qué hace, para el registro de una falla.
func foes_at(at: Vector3, radius: float) -> Array:
	return enemies(&"", at, radius).map(func(e: Enemy) -> String: return "%s %s a %.1f m, %s vida %.0f" % [e.def.id, e.state, e.global_position.distance_to(at), e.global_position.round(), e.combatant.health])


## Ataca con el arma hasta que el enemigo muera.
func kill(e: Enemy, seconds: float = 40.0) -> bool:
	var ticks := 0
	var stuck := 0
	while is_instance_valid(e) and not e.is_dead() and ticks < seconds * 60:
		if player.dead:
			return false
		var at := e.global_position
		if flat_dist(player.global_position, at) > 2.0:
			if flat_dist(player.global_position, at) > 14.0 or absf(at.y - player.global_position.y) > 1.5 or stuck > 3:
				await teleport(route(player.global_position, at)[-1] if route(player.global_position, at).size() > 0 else at)
				stuck = 0
			var was := player.global_position
			await walk_line(at, 1.7, 0.5)
			stuck = stuck + 1 if flat_dist(player.global_position, was) < 0.3 else 0 # una pared o el marco de una puerta
			ticks += 30
		if not is_instance_valid(e):
			break
		# Stats generosas: acá se prueba el recorrido, no la dificultad (la muerte se prueba con el jefe).
		player.combatant.health = player.combatant.max_health()
		face(e.combatant.aim_point())
		await press(PlayerCommand.ATTACK, 2)
		await frames(14)
		ticks += 18
	return not is_instance_valid(e) or e.is_dead()


## Mata enemigos (del tipo dado) hasta que avance el paso.
func hunt(q: StringName, id: StringName, around: Vector3, radius: float = 45.0) -> bool:
	var step := step_id(q)
	await frames(20)
	for n in 12:
		if step_id(q) != step:
			break
		var list := enemies(id, around, radius)
		if list.is_empty():
			await frames(60)
			continue
		list.sort_custom(func(a: Enemy, b: Enemy) -> bool:
			return a.global_position.distance_to(player.global_position) < b.global_position.distance_to(player.global_position))
		if not await kill(list[0]):
			print("      no pude matar a ", (list[0] as Enemy).def.id if is_instance_valid(list[0]) else "?")
	return await passed(q, step, 2.0, "quedan %d %s cerca" % [enemies(id, around, radius).size(), id])


func pos_of(uid: String) -> Vector3:
	var a := interactable(uid)
	return a.global_position if a else Vector3.ZERO


func zone(id: String) -> Vector3:
	for n: Node in World.current.level_root.find_children("Zona_" + id, "Area3D", true, false):
		var at := (n as Node3D).global_position
		return Vector3(at.x, World.current.level_root.call(&"height_at", at.x, at.z), at.z)
	return Vector3.ZERO


func reach(q: StringName, id: String) -> bool:
	var step := step_id(q)
	await go(zone(id), 3.0, id)
	return await passed(q, step)


func cast_q() -> void:
	player.combatant.mana = player.combatant.max_mana()
	cmd.pitch = 0.0
	await press(PlayerCommand.SKILL_Q, 3)
	await frames(60)


func buff() -> void:
	# Estadísticas generosas: el bot prueba el recorrido, no la dificultad.
	GameSession.character.attr[&"vitalidad"] = 400
	GameSession.character.attr[&"destreza"] = 120
	GameSession.character.attr[&"intelecto"] = 120
	GameSession.character.attr[&"voluntad"] = 100
	GameSession.character.attr[&"fortaleza"] = 100
	GameSession.rebuild_stats()
	player.combatant.refill()


func loaded() -> void:
	for i in 3000:
		if not SceneRouter.busy and player:
			break
		await get_tree().process_frame
	World.current.rng.seed = SEMILLA
	# Las emboscadas y los jefes errantes caen al azar encima de cualquier paso; el resto del ciclo sigue andando.
	if World.current.continent:
		var cycles := World.current.continent.get_node(^"Ciclos")
		cycles.set(&"event_wait", INF)
		(cycles.get(&"rng") as RandomNumberGenerator).seed = SEMILLA
	await frames(20)
	# La navmesh se sincroniza en otro hilo; sin ventana el juego corre más rápido que eso.
	var map := player.get_world_3d().navigation_map
	for i in 600:
		if NavigationServer3D.map_get_closest_point(map, player.global_position) != Vector3.ZERO:
			break
		OS.delay_msec(100)
		await get_tree().physics_frame


# ------------------------------------------------------------------ recorrido

func _run() -> void:
	await get_tree().process_frame
	GameSession.new_game(SLOT, "Bot", &"normal")
	GameSession.character.hero_class = "Guerrero" # como sale del menú: clase elegida y Q vacía
	await SceneRouter.start_game(SLOT)
	await loaded()
	var t0 := Time.get_ticks_msec()
	await m1()
	await m2()
	await m3()
	await save_reload()
	await s1()
	await s2()
	await s3()
	await s4()
	await s5()
	await m4_m5()
	print("BOT %s: %d pasos bien, %d fallas (%.0f s)" % ["OK" if fails.is_empty() else "MAL", passes, fails.size(),
		(Time.get_ticks_msec() - t0) / 1000.0])
	for f in fails:
		print("  - ", f)
	SaveService.delete(SLOT)
	get_tree().quit(0 if fails.is_empty() else 1)


func m1() -> void:
	var house := PoiRescoldo.ysra_point(0, 0)
	var ysra := npc(&"ysra")
	check(Vector2(player.global_position.x, player.global_position.z).distance_to(house) < 3.0, "despertar dentro de la casa")
	check(ysra != null and ysra.global_position.distance_to(player.global_position) < 3.2, "Ysra al lado al despertar",
		"a %.1f m" % (ysra.global_position.distance_to(player.global_position) if ysra else -1.0))
	for i in 20:
		cmd.yaw += 0.15
		await frames(1)
	await passed(&"m1_despertar", "mirar")
	for side: Vector2 in [Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(0, -1)]:
		cmd.move = side
		await frames(30)
	cmd.move = Vector2.ZERO
	await passed(&"m1_despertar", "mover")
	await talk(&"ysra", ["¿Dónde estoy?", "Voy a caminar."], "m1 hablar con Ysra")
	await passed(&"m1_despertar", "hablar")
	await use(interactable("espada_mesa"), "m1 espada de la mesa")
	await passed(&"m1_despertar", "agarrar")
	check(player.combat.weapon_kind() == &"espada", "la espada queda en la mano")
	await go(Vector3(-35.2, World.current.level_root.call(&"height_at", -35.2, 160.0), 160.0), 1.0, "patio")
	await passed(&"m1_despertar", "salir")
	# La prueba de clase se saltea desde el instructor: recién ahí arranca m2.
	await talk(StringName("instructor_" + GameSession.character.hero_class.to_lower()), ["Ya sé pelear. Salteemos la prueba."], "omitir la prueba")
	check(QuestService.tutorial_done() and GameSession.character.loadout.has(&"q"), "tutorial hecho y técnica en Q")
	buff()


func m2() -> void:
	const Q := &"m2_fractura"
	await reach(Q, "primera_fractura")
	await hunt(Q, &"acechador", zone("primera_fractura"))
	await use(interactable("fractura_primera_toque"), "m2 tocar la fractura")
	await passed(Q, "tocar")
	check(GameSession.character.runes.has(&"fuego") and GameSession.character.runes.has(&"proyectil"), "runas fuego y proyectil")
	await talk(&"ysra", ["Sobre lo del bosque.", "La fractura me dio algo.", "No sé cómo lo hice.", "La traigo."], "m2 informar")
	await passed(Q, "informar")


## La mesa de frascos (opcional, solo Arcano): se pide cada elemento, se tira de verdad contra el muñeco y el cartel vuelve solo.
func flasks() -> void:
	var table := interactable("frascos_ysra") as ElementTable
	check(table != null and table.enabled, "los frascos están en la mesa")
	await use(table, "abrir los frascos")
	var had := GameSession.character.runes.duplicate()
	var loadout := GameSession.character.loadout.duplicate()
	var mine := TalentService.elements_of(GameSession.character.hero_class)
	for n in mine.size():
		var screen := UiManager._screen.find_child("probar", true, false) as Button
		if n > 0:
			(UiManager._screen.find_child("seguir", true, false) as Button).pressed.emit()
			await frames(5)
			screen = UiManager._screen.find_child("probar", true, false) as Button
		check(screen != null and UiManager.current == &"elementos", "cartel %d abierto" % n)
		screen.pressed.emit()
		await frames(5)
		var element := table.lent
		check(element == mine[n] and not UiManager.is_open(), "prestado: %s" % element)
		var dummy := interactable("muneco_practica")
		await teleport(dummy.global_position + Vector3(-1.5, 0.2, -4.0))
		for shot in 8:
			if ElementTable.tried(element):
				break
			player.look_yaw = atan2(player.global_position.x - dummy.global_position.x, player.global_position.z - dummy.global_position.z)
			cmd.yaw = player.look_yaw
			player.combatant.mana = 0.0
			cmd.pitch = -0.06
			await press(PlayerCommand.SKILL_Q, 3)
			await frames(45)
		check(ElementTable.tried(element), "%s llegó al muñeco sin gastar maná" % element)
		await frames(170)
	check(GameSession.character.runes == had and GameSession.character.loadout == loadout, "nada de lo prestado queda")
	check(UiManager.current == &"elementos", "el último cartel")
	(UiManager._screen.find_child("seguir", true, false) as Button).pressed.emit()
	await frames(5)
	check(not UiManager.is_open() and player.combat.loan == &"", "se cierra y se devuelve")


func m3() -> void:
	const Q := &"m3_runa"
	await reach(Q, "atalaya_rota")
	await hunt(Q, &"guardian", zone("atalaya_rota"))
	await climb_tower()
	await passed(Q, "tomar")
	check(GameSession.character.runes.has(&"hielo"), "runa de hielo")
	await cast_q() # la clase estrena con su técnica en Q (el banco es solo del Arcano sin clase)
	await passed(Q, "probar")
	await talk(&"ysra", ["Sobre lo del bosque.", "Traje el frío de la atalaya.", "Voy a bajar."], "m3 informar")
	await passed(Q, "informar")


## La runa está arriba: se sube por las rampas de la torre, caminando.
func climb_tower() -> void:
	var rune := interactable("runa_hielo_atalaya")
	var base := Vector3(135, World.current.level_root.call(&"height_at", 135.0, -25.0), -25)
	# Escalera interior de torre.glb, en coordenadas del modelo: puerta, seis tramos y mirador.
	var tower := World.current.level_root.find_child("torre", true, false) as Node3D
	var loop: Array[Vector2] = [Vector2(-1.8, -1.8), Vector2(1.8, -1.8), Vector2(1.8, 1.8), Vector2(-1.8, 1.8)]
	var steps: Array[Vector2] = [Vector2(-1.75, -4.5), loop[0]]
	for i in 7:
		var a := loop[i % 4]
		var b := loop[(i + 1) % 4]
		steps.append_array([a.move_toward(b, 0.6), b.move_toward(a, 0.6), b])
	steps.resize(steps.size() - 2)
	await go(tower.to_global(Vector3(-1.75, 0, -4.5)), 0.8, "pie de la atalaya")
	for p: Vector2 in steps:
		var at := tower.to_global(Vector3(p.x, 0, p.y))
		if not await walk_line(at, 0.35, 5.0):
			check(false, "subir la atalaya", "trabado yendo a %s (altura %.1f)" % [p, player.global_position.y - base.y])
			return
	await walk_line(rune.global_position, 1.6, 5.0)
	check(player.global_position.y - base.y > 10.5, "subir la atalaya", "altura %.1f" % (player.global_position.y - base.y))
	await use(rune, "m3 tomar la runa")


func state_digest() -> String:
	var c := GameSession.character.to_dict()
	c.erase("stats_log")
	var w := GameSession.world.to_dict()
	for k: String in ["position", "yaw", "hour", "weather", "day"]:
		w.erase(k)
	return JSON.stringify(rounded(JSON.parse_string(JSON.stringify([c, w]))))


## La última cifra de un float no sobrevive al guardado y no importa.
func rounded(v: Variant) -> Variant:
	if v is float:
		return snappedf(v, 0.001)
	if v is Array:
		return (v as Array).map(rounded)
	if v is Dictionary:
		var out := {}
		for k: Variant in v:
			out[k] = rounded(v[k])
		return out
	return v


func save_reload() -> void:
	await frames(400)
	var at := player.global_position
	check(SaveService.save(SLOT) == OK, "guardar a mitad de partida")
	var before := state_digest()
	GameSession.new_game(0, "Otro", &"normal")
	check(SaveService.load(SLOT) == OK, "cargar la ranura")
	var after := state_digest()
	var diff := 0
	while diff < mini(before.length(), after.length()) and before[diff] == after[diff]:
		diff += 1
	check(before == after, "estado igual tras cargar", "difiere en …%s / …%s" % [before.substr(maxi(0, diff - 80), 160), after.substr(maxi(0, diff - 80), 160)])
	await SceneRouter.start_game(SLOT)
	await loaded()
	check(player.global_position.distance_to(at) < 3.0, "reaparecés donde guardaste", "%.1f m" % player.global_position.distance_to(at))
	buff()


func s1() -> void:
	const Q := &"s1_nara"
	await talk(&"lio", ["¿Algún problema cerca?", "Busco a Nara.", "Se lo digo."], "s1 pedido de Lio")
	await reach(Q, "campamento_nara") if step_id(Q) == "campamento" else check(true, "s1/campamento")
	await clear_around(zone("campamento_nara"), 30.0)
	await talk(&"nara", ["Te buscan en Rescoldo.", "Los espanto yo."], "s1 hablar con Nara")
	await passed(Q, "encontrar")
	await hunt(Q, &"acechador", zone("campamento_nara"))
	await talk(&"nara", ["Listo, se fueron.", "El anillo."], "s1 elegir")
	await passed(Q, "decidir")


func s2() -> void:
	const Q := &"s2_herramientas"
	await talk(&"bram", ["Sobre tus herramientas.", "Te las traigo.", "Lo encuentro."], "s2 pedido de Bram")
	await reach(Q, "mina_vieja")
	await hunt(Q, &"esbirro_oseo", zone("mina_vieja"))
	await use(interactable("herramientas_mina"), "s2 herramientas")
	await passed(Q, "tomar")
	await talk(&"bram", ["Sobre tus herramientas.", "Acá las tenés.", "Queda entre nosotros."], "s2 entregar")
	await passed(Q, "entregar")


func s3() -> void:
	const Q := &"s3_santuario"
	await talk(&"aldeana", ["¿Oír qué?", "Voy a mirarla.", "Sin vueltas."], "s3 pedido de Dina")
	await reach(Q, "santuario_mudo")
	await clear_around(pos_of("santuario_mudo_runa"), 25.0)
	await use(interactable("santuario_mudo_runa"), "s3 mirar la campana")
	await passed(Q, "badajo")
	await talk(&"aldeana", ["Encontré algo en la campana.", "No estabas loca."], "s3 contar a Dina")
	await passed(Q, "contar")


func clear_around(at: Vector3, radius: float) -> void:
	for e: Variant in enemies(&"", at, radius):
		if is_instance_valid(e):
			await kill(e)


## Espera a salir del combate peleando con quien lo mantiene (los mismos que cuenta World.enemy_engaged) y vuelve al lugar.
## A los que patrullan no los busca: pueden estar detrás de una reja.
func calm() -> void:
	var from := player.global_position
	for i in 900:
		if not GameSession.in_combat:
			return
		if i % 60 == 59:
			for e: Variant in enemies(&"", player.global_position, World.AGGRO_RANGE):
				if is_instance_valid(e) and _engaged(e):
					await kill(e)
			if player.global_position.distance_to(from) > 1.0:
				await teleport(from)
		await frames(1)
	print("      sigue el combate: ", foes_at(player.global_position, 40.0))


func _engaged(e: Enemy) -> bool:
	return e.state in [&"persecucion", &"ataque", &"recuperacion"] and (e.global_position.distance_to(player.global_position) < World.CLOSE_RANGE
		or EnemyFx.clear_line(player.get_world_3d(), player.eye_position(), e.combatant.aim_point()))


func pick_up(kind: StringName) -> void:
	await frames(60)
	for d: Node in World.current.drops.get_children():
		var drop := d as LootDrop if is_instance_valid(d) else null
		if drop and drop.resource == kind and not drop.is_queued_for_deletion():
			await walk_line(drop.global_position, 0.4, 3.0)
			await frames(20)


## Tala árboles comunes del decorado, a golpes.
func chop_wood(want: int) -> void:
	var woods := World.current.level_root.find_children("*", "Vegetation", true, false)[0] as Vegetation
	for cell: Vector2i in woods.get("_trees"):
		if GameSession.resource(&"madera") >= want:
			break
		var tree: Dictionary = woods.get("_trees")[cell][0]
		var trunk: Vector3 = (tree["xf"] as Transform3D).origin
		var stand := trunk + Vector3(1.8, 0, 0.4)
		stand.y = World.current.level_root.call(&"height_at", stand.x, stand.z)
		if absf(trunk.x) > 200.0 or absf(trunk.z) > 200.0 or absf(stand.y - trunk.y) > 0.8:
			continue
		await teleport(stand)
		await frames(30)
		await clear_around(player.global_position, 12.0)
		if flat_dist(player.global_position, trunk) > 2.2:
			await teleport(stand)
		for i in 6:
			if woods.is_felled(tree):
				break
			face(trunk + Vector3.UP * 1.2)
			await press(PlayerCommand.ATTACK)
			await frames(45)
		await pick_up(&"madera")
	check(GameSession.resource(&"madera") >= want, "s4 juntar madera", "tengo %d de %d" % [GameSession.resource(&"madera"), want])


func s4() -> void:
	const Q := &"s4_materiales"
	await talk(&"ysra", ["¿Precisás algo?", "Junto lo del invierno.", "Hecho."], "s4 pedido de Ysra")
	await chop_wood(20)
	var herbs := get_tree().get_nodes_in_group(&"interactable").filter(func(n: Node) -> bool:
		return n is ResourceNode and (n as ResourceNode).kind == "hierba" and not Region.of(n) is Sector)
	for n: ResourceNode in herbs:
		if GameSession.resource(&"hierba") >= 8:
			break
		if n.depleted() or not await go(n.global_position, 1.6, "recurso " + String(n.uid)):
			continue
		await clear_around(player.global_position, 12.0)
		await use(n, "s4 juntar hierba")
		await pick_up(&"hierba")
	check(GameSession.resource(&"hierba") >= 8, "s4 juntar hierba", "tengo %d" % GameSession.resource(&"hierba"))
	await talk(&"ysra", ["¿Precisás algo?", "Acá está la leña y la hierba.", "La capucha."], "s4 entregar")
	await passed(Q, "elegir")


func s5() -> void:
	const Q := &"s5_luces"
	await talk(&"lio", ["¿Algún problema cerca?", "Miro esas luces.", "Las miro lo justo."], "s5 pedido de Lio")
	await reach(Q, "cueva_luces")
	await clear_around(zone("cueva_luces"), 30.0)
	for i in 3:
		await use(interactable("luz_cueva_%d" % (i + 1)), "s5 apagar luz %d" % (i + 1))
	await passed(Q, "luces")
	await use(interactable("runa_gravedad_cueva"), "s5 runa")
	await passed(Q, "runa")
	check(GameSession.character.runes.has(&"gravedad"), "runa de gravedad")


# ------------------------------------------------------------------ cripta

var dungeon: DungeonBuilder:
	get:
		return World.current.level_root as DungeonBuilder


func room_center(id: int) -> Vector3:
	var room := dungeon.rooms[id]
	return room.transform * room.markers(&"centro")[0].position


## Pasos de sala en sala respetando cerraduras. Devuelve los enlaces a cruzar.
func room_path(from: int, to: int) -> Array:
	var prev := {from: []}
	var queue := [from]
	while not queue.is_empty():
		var at: int = queue.pop_front()
		for l: Dictionary in dungeon.layout.links:
			var next: int = l.b if l.a == at else (l.a if l.b == at else -1)
			if next < 0 or prev.has(next):
				continue
			var shut := dungeon.locks.any(func(s: ShortcutDoor) -> bool:
				return s.get_meta(&"link") == l and not s.is_open() and s.key_flag == &"")
			if shut or (l.lock == "llave" and not GameSession.flag(StringName(dungeon.get("_uid") + "_llave"), false)):
				continue
			prev[next] = prev[at] + [[l, next]]
			queue.append(next)
	return prev.get(to, [null])


func fight_room(id: int) -> void:
	var enc := dungeon.encounters.get(id) as DungeonEncounter
	if enc == null or enc.boss:
		return
	enc.activate(World.current.actors)
	await frames(10)
	for n in 30:
		var alive := enc.alive.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not (e as Enemy).is_dead())
		if alive.is_empty():
			return
		await kill(alive[0], 30.0)
	check(false, "limpiar sala %s" % enc.name, "semilla %s, quedan %s" % [dungeon.layout.get("seed", "?"), enc.alive.map(func(e: Variant) -> String:
		return "%s %s vida %.0f en %s" % [e.def.id, e.state, e.combatant.health, e.global_position.round()] if is_instance_valid(e) else "borrado")])


## Camina sala por sala hasta `target`, peleando en cada una.
func to_room(target: int) -> bool:
	var from := dungeon.room_at(player.global_position)
	if from == target:
		return true
	var path := room_path(maxi(from, 0), target)
	if path == [null]:
		return check(false, "cripta: ruta a la sala %d" % target, "cerrada desde %d" % from)
	var at := maxi(from, 0)
	for hop: Array in path:
		var l: Dictionary = hop[0]
		var socket: int = l.sa if l.a == at else l.sb
		var mouth := dungeon.socket_transform(at, socket)
		var inside := mouth.origin + mouth.basis.z * 1.3
		var beyond := mouth.origin - mouth.basis.z * 1.5
		for again in 6: # recién llegado, la navegación de la sala puede no estar lista: el camino sale vacío o cortado
			var way := route(player.global_position, inside)
			if way.size() > 1 and flat_dist(way[-1], inside) < 1.5:
				break
			await frames(20)
		await get_down(inside)
		if not await walk_path(route(player.global_position, inside), 0.6) or flat_dist(player.global_position, inside) > 2.5:
			return check(false, "cripta: llegar a la puerta %d→%d" % [at, hop[1]], "%s" % inside.round())
		for s: ShortcutDoor in dungeon.locks:
			if s.get_meta(&"link") == l and not s.is_open():
				face(s.global_position + Vector3.UP * 1.2)
				await frames(3)
				await press(PlayerCommand.INTERACT)
				await frames(120)
				check(s.is_open(), "cripta: abrir la reja con la llave")
		var was := player.global_position
		var crossed: bool = await walk_line(beyond, 0.6, 8.0)
		# Los de la sala que sigue salen a esperarte a la boca y la tapan: se los pelea, como cualquier jugador.
		for again in 2:
			if crossed or enemies(&"", mouth.origin, 4.0).is_empty():
				break
			await clear_around(mouth.origin, 4.0)
			await walk_path(route(player.global_position, inside), 0.6)
			crossed = await walk_line(beyond, 0.6, 8.0)
		if not crossed:
			bump()
			print("      en la boca: ", foes_at(mouth.origin, 8.0))
			print("      boca ", mouth.origin, " mira ", mouth.basis.z, " link ", l.a, "(", l.sa, ")-", l.b, "(", l.sb, ") roles ", dungeon.layout.rooms[l.a].get("role"), "/", dungeon.layout.rooms[l.b].get("role"), " tpl ", dungeon.layout.rooms[l.a].get("template"), "/", dungeon.layout.rooms[l.b].get("template"), " venía de ", was)
			return check(false, "cripta: cruzar %d→%d" % [at, hop[1]], "trabado en %s" % player.global_position.round())
		at = hop[1]
		await frames(20)
		await fight_room(at)
	await walk_path(route(player.global_position, room_center(target)), 1.5)
	return true


func dungeon_node(match_: Callable) -> Node:
	for n: Node in dungeon.find_children("*", "Area3D", true, false):
		if n is Interactable and match_.call(n):
			return n
	return null


func boss_enc() -> DungeonEncounter:
	return dungeon.encounters.get(dungeon.layout.boss) as DungeonEncounter


func boss() -> Boss:
	var enc := boss_enc()
	return enc.alive[0] as Boss if enc and not enc.alive.is_empty() and is_instance_valid(enc.alive[0]) else null


func m4_m5() -> void:
	const Q := &"m4_cripta"
	await reach(Q, "cripta_fractura")
	await clear_around(pos_of("cripta_portal"), 20.0)
	await frames(400)
	await use(interactable("cripta_portal"), "entrar a la cripta")
	var fighting := GameSession.in_combat
	await frames(10)
	await loaded()
	if not check(dungeon != null and not dungeon.layout.is_empty(), "cripta generada", "en combate %s, misión %s, cerca %s" % [fighting, QuestService.state(Q),
			enemies(&"", player.global_position, 40.0).map(func(e: Enemy) -> String: return "%s %s a %.1f m" % [e.def.id, e.state, e.global_position.distance_to(player.global_position)])]):
		return
	buff()
	var ids: Dictionary = dungeon.layout.ids
	await to_room(ids[9])
	await fight_room(ids[9])
	var chest := dungeon_node(func(n: Node) -> bool: return (n as Interactable).quest_id == &"cripta_cofre_bifurcacion") as Interactable
	await use(chest, "m4 cofre de la bifurcación")
	await passed(Q, "bifurcacion")
	check(GameSession.character.runes.has(&"encadenamiento"), "runa de encadenamiento")
	var rest := dungeon_node(func(n: Node) -> bool: return n is Shrine) as Interactable
	# Caminando sala por sala: la navmesh no sabe de rejas cerradas.
	var there := dungeon.room_at(rest.global_position)
	await to_room(dungeon.room_at(rest.global_position))
	await clear_around(rest.global_position, 7.0)
	if dungeon.room_at(player.global_position) != there: # persiguiendo a un enemigo el bot salta por la navmesh, que cruza las rejas cerradas
		await teleport(room_center(there))
	await use(rest, "santuario de la cripta")
	await frames(10)
	check(GameSession.world.shrines.has(&"cripta/santuario"), "santuario de la cripta activado", "en combate %s, santuarios %s, cerca %s" % [GameSession.in_combat, GameSession.world.shrines.keys(),
		enemies(&"", player.global_position, 40.0).map(func(e: Enemy) -> String: return "%s %s a %.1f m, %s vida %.0f%%, sala %d" % [e.def.id, e.state, e.global_position.distance_to(player.global_position), e.global_position.round(), 100.0 * e.combatant.health / e.combatant.max_health(), dungeon.room_at(e.global_position)])])
	if UiManager.current != &"":
		UiManager.close()
	await to_room(ids[12])
	var key := dungeon_node(func(n: Node) -> bool: return n is DungeonKey) as Interactable
	await use(key, "tomar la llave")
	await to_room(ids[7])
	await fight_room(ids[7])
	await passed(Q, "elite")
	check(GameSession.character.runes.has(&"area") and QuestService.state(Q) == &"completada", "m4 completa")
	await boss_fight()


func boss_fight() -> void:
	const Q := &"m5_custodio"
	await frames(400)
	await to_room(dungeon.layout.boss)
	await frames(60)
	var b := boss()
	if b:
		await walk_line(b.home, 7.0)
		await frames(10)
	if not check(b != null and b.fighting, "el Custodio empieza la pelea", "sala %d (jefe %d), jefe %s en %s, centro %s" % [
			dungeon.room_at(player.global_position), dungeon.layout.boss, b != null, b.home if b else Vector3.ZERO, room_center(dungeon.layout.boss)]):
		return
	await frames(150)
	await walk_path(route(player.global_position, b.home), 3.0)
	await frames(10)
	check(not dungeon.get("_seals").is_empty(), "la arena se cierra")
	# Morir a propósito: se vuelve al santuario y la pelea empieza de cero.
	b.combatant.health = b.combatant.max_health() * 0.5
	await frames(120)
	player.combatant.health = 1.0
	var hit := HitInfo.make(b.combatant, 100000.0, &"fisico", [&"melee"])
	hit.blockable = false
	hit.dodgeable = false
	player.combatant.dodge_time = 0.0
	player.combatant.receive(hit)
	await frames(150)
	check(player.dead and UiManager.current == &"muerte", "morir contra el jefe")
	if UiManager.current == &"muerte":
		(UiManager.get("_screen") as Node).call(&"_respawn")
	await frames(400)
	b = boss()
	var shrine := dungeon_node(func(n: Node) -> bool: return n is Shrine) as Node3D
	check(not player.dead and player.global_position.distance_to(shrine.global_position) < 4.0, "reaparecés en el santuario",
		"a %.1f m" % player.global_position.distance_to(shrine.global_position))
	check(b != null and not b.fighting and b.phase == 1 and b.combatant.health == b.combatant.max_health(), "jefe reiniciado")
	check(dungeon.get("_seals").is_empty(), "la arena se vuelve a abrir")
	buff()
	await to_room(dungeon.layout.boss)
	await walk_line(boss().home, 7.0)
	var seen := {}
	var braziers := 0
	for i in 2000:
		b = boss()
		if b == null or b.is_dead() or player.dead:
			break
		seen[b.phase] = true
		braziers = maxi(braziers, (b as BossCustodio).lit_braziers())
		player.combatant.health = player.combatant.max_health()
		player.combatant.stamina = player.combatant.max_stamina()
		if flat_dist(player.global_position, b.global_position) > 2.6:
			await walk_line(b.global_position, 2.3, 1.0)
		face(b.combatant.aim_point())
		await press(PlayerCommand.ATTACK)
		await frames(12)
	check(boss() == null or boss().is_dead(), "Custodio derrotado", "vida %.0f%%" % (100.0 * boss().combatant.health / boss().combatant.max_health()) if boss() else "")
	check(seen.has(2) and seen.has(3), "fases 65 % y 30 %", str(seen.keys()))
	check(braziers == 2, "aparecen los braseros", str(braziers))
	await passed(Q, "jefe")
	check(GameSession.character.runes.has(&"explosion"), "runa de explosión")
	check(dungeon.get("_seals").is_empty(), "la arena se abre al ganar")
	await frames(400)
	var portal := dungeon_node(func(n: Node) -> bool: return n is Portal) as Interactable
	await use(portal, "portal de salida")
	var fighting := GameSession.in_combat
	await frames(10)
	await loaded()
	check(World.current.level_root is Region and GameSession.world.region == &"valle", "de vuelta en el valle", "en combate %s, región %s, portal en %s, cerca %s" % [fighting, GameSession.world.region,
		portal.global_position if is_instance_valid(portal) else null, enemies(&"", player.global_position, 40.0).map(func(e: Enemy) -> String: return "%s %s a %.1f m" % [e.def.id, e.state, e.global_position.distance_to(player.global_position)])])
	await talk(&"ysra", ["Sobre lo del bosque.", "El Custodio cayó.", "Voy a volver."], "m5 contar a Ysra")
	await passed(Q, "informar")
	check(QuestService.state(Q) == &"completada", "Acto I completo")
