extends Node
## Todo pasa por InputEventKey -> PlayerInput / UI, como en la PC. Solo se teletransporta y se apunta a mano.

const SLOT := 1
const CLEARINGS: Array[Vector2] = [Vector2(-74, -22), Vector2(-42, -8)]

var fails := 0
## Botones que llegaron al jugador desde la última puesta a cero.
var sent := 0
var player: Player:
	get:
		return World.current.player if World.current else null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SettingsService.set(&"path", "user://test/settings.cfg")
	SaveService.dir = "user://test/saves_teclas"
	SaveService.autosave_enabled = false
	SaveService.delete(SLOT)
	_run.call_deferred()


func _run() -> void:
	await SceneRouter.start_game(SLOT)
	await frames(30)
	QuestService.skip(&"m1_despertar")
	GameSession.character.attr[&"vitalidad"] = 400
	GameSession.rebuild_stats()
	player.combatant.refill()
	await loot_in_clearings()
	await quests()
	print("teclas: %d fallas" % fails)
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)


func _physics_process(_delta: float) -> void:
	if player and not get_tree().paused and UiManager.current == &"":
		sent |= int(player.get("_buttons"))


func check(ok: bool, what: String, why: String = "") -> bool:
	if ok:
		print("OK    ", what)
	else:
		fails += 1
		print("FALLA ", what, "  ", why)
	return ok


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func key(code: Key, held: int = 3) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await frames(held)


func teleport(x: float, z: float) -> void:
	var y: float = World.current.level_root.call(&"height_at", x, z)
	player.global_position = Vector3(x, y + 0.2, z)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	await frames(20)


func face(point: Vector3) -> void:
	var to := point - player.eye_position()
	player.look_yaw = atan2(-to.x, -to.z)
	player.look_pitch = atan2(to.y, Vector2(to.x, to.z).length())


## El salto del botín es al azar: si cayó fuera del alcance, se da un paso hacia él.
func approach(n: Node3D) -> void:
	var away := Vector2(player.global_position.x - n.global_position.x, player.global_position.z - n.global_position.z)
	if away.length() > 2.0:
		var near := Vector2(n.global_position.x, n.global_position.z) + away.normalized() * 1.7
		await teleport(near.x, near.y)

func prompt() -> String:
	var hud: Node = UiManager.get("_hud")
	return (hud.get("_prompt_text") as Label).text if (hud.get("_prompt") as Control).visible else ""


func drops() -> Array:
	return World.current.drops.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())


## Camina (teletransporte) al lado de cada botín y lo junta: los objetos con F, el resto solo.
func collect_all(what: String) -> void:
	var lost: PackedStringArray = []
	var stuck := 0
	var total := drops().size()
	for entry: Variant in drops():
		if not is_instance_valid(entry) or (entry as Node).is_queued_for_deletion():
			continue
		var d := entry as LootDrop
		var at := d.global_position
		var got := false
		var info := "%s en %s (suelo %.2f)" % [d.item.base_id if d.item else d.resource, at.snapped(Vector3.ONE * 0.1),
			World.current.level_root.call(&"height_at", at.x, at.z)]
		for side in 8:
			var around := at + Vector3(1.7, 0, 0).rotated(Vector3.UP, TAU * side / 8.0)
			await teleport(around.x, around.z)
			if not is_instance_valid(d) or d.is_queued_for_deletion():
				got = true
				break
			face(d.global_position + Vector3.UP * 0.2)
			await frames(5)
			if d.item and player.interactor.target == d:
				await key(KEY_F)
				await frames(5)
				got = not is_instance_valid(d) or d.is_queued_for_deletion()
			elif d.item == null:
				await frames(90)
				got = not is_instance_valid(d) or d.is_queued_for_deletion()
			if got:
				break
		if not got:
			lost.append(info)
		await frames(3)
		if prompt().begins_with("Recoger") and not is_instance_valid(player.interactor.target):
			stuck += 1
	check(lost.is_empty(), "%s: se juntan los %d botines" % [what, total], "; ".join(lost))
	check(stuck == 0, "%s: ningún cartel trabado" % what, str(stuck))


func loot_in_clearings() -> void:
	for spot in CLEARINGS:
		var tag := "claro %d,%d" % [spot.x, spot.y]
		await teleport(spot.x, spot.y)
		# El caso reportado: oro y un objeto a 2 m, F, y el cartel se va.
		var gold := GameSession.resource(&"oro")
		var before := GameSession.character.inventory.size()
		var at := player.global_position + Vector3(0, 0.6, -2.0)
		var made := World.spill(World.current.drops, World.current.drops.to_local(at),
			{"items": [LootService.make_item(&"espada_hierro", 1)], "resources": {&"oro": 7}})
		await frames(90)
		var item := made[0]
		if is_instance_valid(item):
			await approach(item)
			face(item.global_position + Vector3.UP * 0.2)
			await frames(10)
			check(prompt().begins_with("Recoger"), tag + ": cartel del objeto", "cartel '%s', objeto en %s, jugador %s" % [prompt(),
				item.global_position, player.global_position])
			await key(KEY_F)
			await frames(20)
		check(GameSession.character.inventory.size() == before + 1, tag + ": F mete el objeto")
		check(prompt() == "", tag + ": el cartel se va", "quedó '%s'" % prompt())
		await collect_all(tag + " (suelto)")
		check(GameSession.resource(&"oro") >= gold + 7, tag + ": sube el oro")
		# Acechadores de verdad, en varias posiciones.
		for i in 6:
			var p := spot + Vector2.from_angle(TAU * i / 6.0) * (3.0 + i)
			var y: float = World.current.level_root.call(&"height_at", p.x, p.y)
			EnemyFactory.spawn(&"acechador", 2, Vector3(p.x, y + 0.1, p.y))
		await teleport(spot.x, spot.y)
		await frames(90)
		var killed := 0
		for n: Node in get_tree().get_nodes_in_group(&"enemies"):
			var e := n as Enemy
			if e and e.def.id == &"acechador" and Vector2(e.global_position.x, e.global_position.z).distance_to(spot) < 30.0:
				var h := HitInfo.make(player.combatant, 99999.0, &"fisico", [])
				e.combatant.receive(h)
				# El botín es azar: cada cadáver suelta además un objeto y oro seguros.
				World.spill(World.current.drops, World.current.drops.to_local(e.global_position + Vector3.UP * 0.6),
					{"items": [LootService.make_item(&"anillo_cobre", 1)], "resources": {&"oro": 3}})
				killed += 1
		check(killed >= 6, tag + ": acechadores muertos", str(killed))
		GameSession.character.inventory.clear()
		await frames(200)
		await collect_all(tag + " (acechadores)")
	# Sembrado por todo el bosque: pendientes, troncos, rocas, desniveles.
	var rng := LootService.seeded(7)
	for i in 40:
		var p := CLEARINGS[i % 2] + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(4.0, 35.0)
		var y: float = World.current.level_root.call(&"height_at", p.x, p.y)
		World.spill(World.current.drops, World.current.drops.to_local(Vector3(p.x, y + 0.6, p.y)),
			{"items": [LootService.make_item(&"anillo_cobre", 1)], "resources": {&"oro": 1}})
	await frames(200)
	GameSession.character.inventory.clear()
	await collect_all("sembrado en el bosque")
	# Un enemigo que pierde al jugador no deja el pueblo en combate.
	await teleport(CLEARINGS[0].x, CLEARINGS[0].y)
	var hunter := EnemyFactory.spawn(&"acechador", 2, player.global_position + Vector3(4, 0.3, 0))
	for i in 600:
		player.combatant.health = player.combatant.max_health()
		if GameSession.in_combat:
			break
		await frames(1)
	check(GameSession.in_combat, "el acechador entra en combate")
	await teleport(-20.0, 140.0)
	await frames(60 * 20)
	check(not GameSession.in_combat, "al perderlo se sale del combate", str(hunter.state) if is_instance_valid(hunter) else "-")
	# Inventario lleno: el cartel sigue y avisa.
	await teleport(CLEARINGS[0].x, CLEARINGS[0].y)
	GameSession.character.inventory.clear()
	while GameSession.character.inventory.size() < CharacterState.INVENTORY_SIZE:
		GameSession.character.inventory.append(LootService.make_item(&"espada_hierro", 1))
	var full := World.spill(World.current.drops, World.current.drops.to_local(player.global_position + Vector3(0, 0.6, -2.0)),
		{"items": [LootService.make_item(&"espada_hierro", 1)]})[0]
	await frames(90)
	await approach(full)
	face(full.global_position + Vector3.UP * 0.2)
	await frames(10)
	var said := [false]
	var on_toast := func(t: String, _k: StringName) -> void:
		if t == "Inventario lleno":
			said[0] = true
	EventBus.toast.connect(on_toast)
	await key(KEY_F)
	check(said[0] and is_instance_valid(full) and prompt().begins_with("Recoger"), "inventario lleno: avisa y el cartel sigue", prompt())
	EventBus.toast.disconnect(on_toast)
	GameSession.character.inventory.clear()
	await key(KEY_F)
	await frames(10)
	check(prompt() == "", "con lugar: se junta y el cartel se va", prompt())


func npc(id: StringName) -> Npc:
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		if (n as Npc).npc_id == id:
			return n as Npc
	return null


## Se para cerca, apunta y aprieta F hasta que abra la pantalla.
func use(node: Interactable, screen: StringName) -> bool:
	if node == null:
		return false
	for side in 8:
		var at := node.global_position + Vector3(1.6, 0, 0).rotated(Vector3.UP, TAU * side / 8.0)
		await teleport(at.x, at.z)
		face(node.global_position + Vector3.UP * minf(node.use_size.y * 0.5, 1.0))
		await frames(5)
		if player.interactor.target == node:
			await key(KEY_F)
			await frames(5)
			if UiManager.current == screen:
				return true
	return false


func buttons() -> Array:
	var screen: Node = UiManager.get("_screen")
	return screen.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return not b.is_queued_for_deletion())


## Elige con la tecla numérica la opción que contiene el texto. marked: debe llevar "!" o "?".
func say(text: String, mark: String = "") -> bool:
	var screen: Node = UiManager.get("_screen")
	if UiManager.current != &"dialogo":
		return check(false, "opción " + text, "no hay diálogo")
	if screen.call(&"revealing"):
		await key(KEY_1)
	for b: Button in buttons():
		if b.text.contains(text):
			var n := int(b.text.get_slice(".", 0))
			if mark != "":
				check(b.text.contains(mark + "  "), "marca %s en '%s'" % [mark, text], b.text)
			sent = 0
			# Mantenida un rato, como una tecla de verdad.
			await key((KEY_0 + n) as Key, 15)
			await frames(5)
			return true
	return check(false, "opción " + text, str(buttons().map(func(b: Button) -> String: return b.text)))


func talk(id: StringName, path: Array, mark: String, marked: int = 2) -> void:
	if not check(await use(npc(id).talk_area, &"dialogo"), "F abre el diálogo de " + id, "ánimo %s, combate %s" % [npc(id).mood(), GameSession.in_combat]):
		return
	for i in path.size():
		# Las primeras llevan a la misión y van marcadas.
		await say(path[i], mark if i < marked else "")
	# La última opción cierra: la tecla no tiene que gastar poción ni reabrir.
	await frames(20)
	check(UiManager.current == &"", id + ": cerrado y no se reabre", UiManager.current)
	var slots := PlayerCommand.SLOT_1 | PlayerCommand.SLOT_2 | PlayerCommand.SLOT_3 | PlayerCommand.SLOT_4
	check(sent & slots == 0, id + ": la tecla que cerró no llega al juego", str(sent))


func press_button(match_: Callable, what: String) -> bool:
	for b: Button in buttons():
		if match_.call(b):
			b.grab_focus()
			await key(KEY_ENTER)
			await frames(5)
			return true
	return check(false, what, str(buttons().map(func(b: Button) -> String: return "%s:%s" % [b.name, b.text])))


func quests() -> void:
	GameSession.character.inventory.clear()
	await teleport(-20.0, 140.0)
	await frames(60 * 20)
	check(not GameSession.in_combat, "fuera de combate tras la pelea")
	await talk(&"lio", ["¿Algún problema cerca?", "Busco a Nara.", "Se lo digo."], "!")
	check(QuestService.state(&"s1_nara") == &"activa", "s1_nara tomada")
	await talk(&"bram", ["Sobre tus herramientas.", "Te las traigo.", "Lo encuentro."], "!")
	check(QuestService.state(&"s2_herramientas") == &"activa", "s2_herramientas tomada")
	await talk(&"ysra", ["¿Precisás algo?", "Junto lo del invierno.", "Hecho."], "!")
	check(QuestService.state(&"s4_materiales") == &"activa", "s4_materiales tomada")
	var hud: Node = UiManager.get("_hud")
	await frames(70)
	for id: StringName in [&"campamento_nara", &"mina_vieja", &"nara", &"bram", &"tablon", &"cofre_ysra"]:
		hud.set("_places_age", 0.0)
		check(hud.call(&"_place_of", id) != null, "brújula encuentra " + id)

	GameSession.character.quests[&"m2_fractura"] = {&"state": &"completada", &"step": 6, &"progress": 0}
	var board: NoticeBoard = null
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		if n is NoticeBoard:
			board = n
	if check(await use(board, &"misiones"), "F abre el tablón"):
		await press_button(func(b: Button) -> bool: return b.name == "m_contrato_mineral", "contrato de mineral listado")
		await press_button(func(b: Button) -> bool: return b.name == "aceptar", "botón tomar")
		check(QuestService.state(&"contrato_mineral") == &"activa", "contrato tomado")
		await key(KEY_ESCAPE)
	GameSession.add_resource(&"mineral", 30, true)
	await frames(5)
	if check(await use(board, &"misiones"), "F vuelve a abrir el tablón"):
		await press_button(func(b: Button) -> bool: return b.name == "m_contrato_mineral", "contrato en la lista")
		await press_button(func(b: Button) -> bool: return b.name == "entregar", "botón entregar")
		check(QuestService.state(&"contrato_mineral") == &"completada", "contrato entregado en el tablón")
		await key(KEY_ESCAPE)
