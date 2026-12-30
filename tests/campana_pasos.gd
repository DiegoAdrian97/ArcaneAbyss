extends "res://tests/agujas_pasos.gd"
## La historia principal desde las Agujas hasta el final, en el mundo de verdad: tools/gd manos -- campana [circulo] [dominar|limitar]
## Habla siguiendo las marcas «?» del diálogo, toca los objetos con la mira y pelea con cada jefe.

var _side := "sello"
var _end := "sellar"

## Comandos directos y no el mouse: así corre también sin ventana.
func _physics_process(delta: float) -> void:
	if player and not get_tree().paused and not UiManager.is_open():
		player.get_node(^"PlayerInput").set_physics_process(false)
		cmd.tick += 1
		player.apply_command(cmd, delta)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("circulo"):
		_side = "circulo"
	for e: String in ["dominar", "limitar"]:
		if args.has(e):
			_end = e
	GameSession.new_game(SLOT, "Campaña", &"normal")
	GameSession.world.region = &"ciudad"
	GameSession.character.quests.clear()
	for q in DONE + VALLEY:
		GameSession.character.quests[q] = {&"state": &"completada", &"step": 9, &"progress": 0}
	for r: RuneDefinition in Database.all(&"rune"):
		GameSession.unlock_rune(r.id)
	GameSession.world.flags[&"paso_agujas"] = true
	GameSession.world.opened[&"custodio"] = true
	GameSession.character.level = 20
	GameSession.character.hero_class = "Guerrero"
	await SceneRouter.start_game(SLOT)
	await loaded()
	_strong()
	InventoryService.add(LootService.make_item(&"espada_acero", 20))
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == &"espada_acero":
			InventoryService.equip(it.uid)
			break

	const M6 := &"m6_agujas"
	check(step_id(M6) == "ordenes", "m6: llegar cuenta solo", step_id(M6))
	for who: StringName in [&"aurelio", &"selene", &"vera"]:
		await _marked(who, M6)
	await _closed(M6)

	const M7 := &"m7_ecos"
	check(bool(GameSession.flag(&"puerta_oeste", false)), "m7: la puerta oeste está abierta")
	await _travel(&"marjal")
	await passed(M7, "llegar")
	await _things(M7, &"piedra_eco")
	await _fight(M7, "arbol_madre")
	await _travel(&"ciudad")
	await _marked(&"vera", M7)
	await _closed(M7)

	const M8 := &"m8_cristal"
	check(bool(GameSession.flag(&"puerta_este", false)), "m8: la puerta este está abierta")
	await _travel(&"cordillera")
	await passed(M8, "llegar")
	await _things(M8, &"cristal_afinar")
	await _fight(M8, "corona_prismatica")
	await _travel(&"ciudad")
	await _marked(&"vera", M8)
	await _closed(M8)

	const M9 := &"m9_ruptura"
	await _marked(&"vera", M9)
	await _marked(&"aurelio" if _side == "sello" else &"selene", M9)
	check(step_id(M9) == "rival", "m9: elegido", step_id(M9))
	var mark := QuestPlaces.objective(M9)
	check(not mark.is_empty(), "m9: el mapa marca la arena")
	await teleport(zone("arena_campeones") + Vector3(3, 0.3, 3))
	await frames(40)
	check(UiManager.current == &"dialogo", "m9: el rival habla antes de pelear", String(UiManager.current))
	if step_id(M9) == "rival":
		check(not npc(DueloRuptura.rival()).visible, "m9: y no está en la plaza a la vez")
	UiManager.close()
	await frames(60)
	await _boss_down(M9)
	await _marked(&"aurelio" if _side == "sello" else &"selene", M9)
	await _closed(M9)

	const M10 := &"m10_descenso"
	check(ExpeditionGate.open_strata().size() == 5, "m10: el ascensor baja a los cinco estratos")
	await _down(1)
	await passed(M10, "estrato1")
	await _floor_boss(M10)
	await _up()
	await _down(2)
	await passed(M10, "estrato2")
	await _floor_boss(M10)
	await _up()
	await _marked(&"erudito", M10)
	await _closed(M10)

	const M11 := &"m11_origen"
	await _down(3)
	await passed(M11, "forja")
	await use(interactable("inscripcion_forja"), "m11: la placa de la forja")
	check(UiManager.current == &"dialogo", "m11: se lee")
	UiManager.close()
	await passed(M11, "inscripcion")
	await _up()
	await _down(4)
	await passed(M11, "invertida")
	await _marked(&"eco_arcanista", M11)
	await _closed(M11)
	await _up()

	const M12 := &"m12_arcanista"
	await _down(5)
	await passed(M12, "vacio")
	await _floor_boss(M12)
	await _closed(M12)

	const M13 := &"m13_decision"
	check(step_id(M13) == "decidir", "m13: empieza sola", step_id(M13))
	await frames(30)
	await clear_around(player.global_position, 30.0)
	await use(interactable("nucleo_hechizo"), "m13: tocar el núcleo")
	await _pick_marked(["sellar", "dominar", "limitar"].find(_end))
	await _closed(M13)
	check(String(GameSession.flag(&"final", "")) == _end, "m13: el final elegido", String(GameSession.flag(&"final", "")))
	check(UiManager.current == &"epilogo", "m13: se abre el epílogo", String(UiManager.current))

	print("campaña %s/%s: %d bien, %d fallas" % [_side, _end, passes, fails.size()])
	for f in fails:
		print("  - ", f)
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)


func _strong() -> void:
	buff()
	GameSession.character.attr[&"destreza"] = 1500
	GameSession.rebuild_stats()
	player.combatant.refill()


func _closed(q: StringName) -> void:
	await frames(5)
	check(QuestService.state(q) == &"completada", "%s: completa" % q, step_id(q))


func _travel(id: StringName) -> void:
	await SceneRouter.goto_region(id)
	await loaded()
	_strong()
	check(GameSession.world.region == id, "viajar a %s" % id, String(GameSession.world.region))


func _marked(who: StringName, q: StringName) -> void:
	var step := step_id(q)
	if npc(who) == null:
		check(false, "%s/%s: hablar" % [q, step], "no está %s" % who)
		return
	for i in 1800: # va caminando a su puesto
		if not npc(who).walking:
			break
		await frames(1)
	await _visit(who)
	await clear_around(player.global_position, 36.0)
	if not await use(npc(who).talk_area, "%s/%s: hablar con %s" % [q, step, who]):
		return
	await _pick_marked()


## Sigue las marcas del diálogo como un jugador. `first`: cuál de las marcadas del primer menú.
func _pick_marked(first := 0) -> void:
	await frames(3)
	for turn in 8:
		if UiManager.current != &"dialogo":
			break
		var screen: Node = UiManager.get("_screen")
		var good: Array = screen.call(&"options").filter(func(o: Dictionary) -> bool: return screen.call(&"mark_of", o) == "?")
		if good.is_empty():
			break
		screen.call(&"pick", good[first if turn == 0 else 0])
	if UiManager.current == &"dialogo":
		UiManager.close()
	await frames(3)


## Toca todo lo que el paso pide con ese id.
func _things(q: StringName, target: StringName) -> void:
	var step := step_id(q)
	for turn in 30:
		if step_id(q) != step:
			break
		var left := get_tree().get_nodes_in_group(&"interactable").filter(func(n: Node) -> bool:
			var i := n as Interactable
			return i.quest_id == target and i.enabled and not i.is_done())
		if left.is_empty():
			break
		await teleport((left[0] as Node3D).global_position + Vector3(1.7, 0.3, 0.6))
		await frames(40)
		await clear_around((left[0] as Node3D).global_position, 25.0)
		if not await use(left[0], "%s: %s" % [q, target]):
			break
	await passed(q, step)


func _fight(q: StringName, place: String) -> void:
	await teleport(zone(place) + Vector3(5, 0.3, 5))
	await frames(150)
	await _boss_down(q)


func _boss_down(q: StringName) -> void:
	var step := step_id(q)
	var found: Array = []
	for i in 400: # el modelo llega de un hilo, y sin ventana los cuadros corren más rápido que el disco
		found = get_tree().get_nodes_in_group(&"enemies").filter(func(n: Node) -> bool:
			return n is Boss and not (n as Boss).is_dead() and (n as Boss).global_position.distance_to(player.global_position) < 80.0)
		if not found.is_empty():
			break
		OS.delay_msec(25)
		await frames(3)
	if check(not found.is_empty(), "%s: aparece el jefe" % q):
		print("      ", (found[0] as Boss).display_name, " nivel ", (found[0] as Boss).level)
		await kill(found[0], 200.0)
	await passed(q, step, 8.0)
	await frames(200)


func _down(floor_: int) -> void:
	await SceneRouter.goto_dungeon(Expedition.start(StringName("estrato_%d" % floor_), 1, []))
	await loaded()
	_strong()


func _floor_boss(q: StringName) -> void:
	await teleport(room_center(dungeon.layout.boss) + Vector3.UP * 0.3)
	await frames(60)
	await _boss_down(q)


func _up() -> void:
	Expedition.extract()
	await _travel(&"ciudad")
