extends "res://tests/agujas_pasos.gd"
## Bajar por el ascensor de la ciudad, guardar y morir adentro, vencer, volver, y cruzar al valle y de vuelta a pie: tools/gd manos -- ascensor

func _run() -> void:
	GameSession.new_game(SLOT, "Ascensor", &"normal")
	GameSession.world.region = &"ciudad"
	GameSession.character.quests.clear()
	for q in DONE + VALLEY + ([&"m6_agujas", &"s12_liga_ascensor", &"a12_ferro"] as Array[StringName]):
		GameSession.character.quests[q] = {&"state": &"completada", &"step": 9, &"progress": 0}
	GameSession.world.flags[&"paso_agujas"] = true
	GameSession.world.flags[&"ascensor_reparado"] = true
	GameSession.world.opened[&"custodio"] = true # ya cayó en el Acto I: no puede contar por el de abajo
	GameSession.character.level = 30
	await SceneRouter.start_game(SLOT)
	await loaded()
	buff()
	GameSession.character.attr[&"destreza"] = 1500
	GameSession.rebuild_stats()
	player.combatant.refill()
	InventoryService.add(LootService.make_item(&"espada_acero", 30))
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == &"espada_acero":
			InventoryService.equip(it.uid)
			break
	check(ExpeditionGate.open_strata().size() == 1, "por ahora solo el primer estrato")
	await _ask(&"vera", &"a13_bajada", "¿El ascensor aguanta?", "Bajo yo.")
	await _down()
	check(step_id(&"a13_bajada") == "jefe", "bajar cumple solo el primer paso", step_id(&"a13_bajada"))
	check(int(GameSession.world.expedition.get(&"stratum", 0)) == 1, "es el primer estrato")

	await save_reload()
	await SceneRouter.start_game(SLOT)
	await loaded()
	check(dungeon != null and GameSession.world.region == &"abismo", "cargar adentro devuelve al estrato")

	await _die()
	check(not player.dead and World.current != null, "revive en algún lado sano")
	print("      tras morir: ", World.current.level_root.name, " región ", GameSession.world.region, " expedición ", Expedition.active())
	if dungeon == null or World.current.level_root is Region:
		check(GameSession.world.region == &"abismo", "y si es afuera, en el Umbral")
		await _down()
	await _leave()
	await _down()
	buff()
	await teleport(room_center(dungeon.layout.boss))
	await frames(60)
	var b := boss()
	if check(b != null, "hay jefe abajo"):
		await teleport(b.home + Vector3(0, 0.4, 5))
		await kill(b, 120.0)
	await passed(&"a13_bajada", "jefe")
	await frames(400)
	await _calm()
	await use(dungeon_node(func(n: Node) -> bool: return n is Portal) as Interactable, "portal de salida")
	await frames(10)
	await loaded()
	check(World.current.level_root is Region and GameSession.world.region == &"abismo", "el portal devuelve al Umbral", String(GameSession.world.region))
	check(not Expedition.active(), "la expedición terminó")
	await _calm()
	await teleport(pos_of("subir_ciudad") + Vector3(0, 0.3, -1.5))
	await use(interactable("subir_ciudad"), "subir a las Agujas")
	await frames(10)
	await loaded()
	check(GameSession.world.region == &"ciudad", "se sube a la ciudad", String(GameSession.world.region))
	check(flat_dist(player.global_position, pos_of("ascensor_portal")) < 30.0, "en la plaza del pozo", str(player.global_position.round()))
	await _tell(&"vera", &"a13_bajada", "Anda. Rechina un poco.", "La próxima bajás vos.")

	print("ascensor: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

func _down() -> void:
	await _lift()
	if not check(UiManager.current == &"expedicion", "pantalla de expedición", str(UiManager.current)):
		return
	(UiManager.get("_screen") as Node).call(&"enter")
	await frames(10)
	await loaded()
	check(dungeon != null and Expedition.active(), "adentro del estrato")
	buff()

func _calm() -> void:
	for i in 40:
		if not GameSession.in_combat:
			return
		await clear_around(player.global_position, 30.0)
		await frames(60)

## Pausa, «Abandonar expedición», confirmar: de vuelta en la plaza sin haber vencido a nadie.
func _leave() -> void:
	await _calm()
	UiManager.open(&"pausa")
	await frames(10)
	var screen := UiManager.get("_screen") as Node
	for label: String in ["Abandonar expedición", "Abandonar"]:
		var found := screen.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return (b as Button).text == label)
		if not check(not found.is_empty(), "botón «%s»" % label):
			return
		(found[-1] as Button).pressed.emit()
		await frames(5)
	await loaded()
	check(World.current.level_root is Region and GameSession.world.region == &"abismo" and not Expedition.active(), "abandonar devuelve al Umbral")
	check(Shrine.travel_list().all(func(s: Dictionary) -> bool: return not String(s.id).begins_with("exp")), "los santuarios de abajo no quedan en el mapa")

func _die() -> void:
	player.combatant.health = 1.0
	var hit := HitInfo.make(null, 1000000.0, &"fisico", [])
	hit.blockable = false
	hit.dodgeable = false
	player.combatant.dodge_time = 0.0
	player.combatant.receive(hit)
	await frames(150)
	check(player.dead and UiManager.current == &"muerte", "morir adentro")
	if UiManager.current == &"muerte":
		(UiManager.get("_screen") as Node).call(&"_respawn")
	await frames(60)
	await loaded()
	await frames(300)
