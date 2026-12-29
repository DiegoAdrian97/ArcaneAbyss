extends Node3D
## Todos los interactuables en una fila. Con `-- auto` los usa un jugador de prueba y verifica
## persistencia, botín, mercader, construcción, rutina y fugas. Sin argumentos sirve para capturas.

var fails: PackedStringArray = []
var checks := 0
var world: World
var player: Player
var routed: Array = []

func _ready() -> void:
	if "auto" in OS.get_cmdline_user_args():
		_run.call_deferred()
	else:
		_show.call_deferred()

func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails.append(msg)
		print("FALLA ", msg)

func frames(n: int) -> void:
	for i in n:
		if not is_inside_tree(): # algo cambió de escena: sin esto la prueba queda colgada
			print("INTERACTIVOS MAL: la escena se fue")
			OS.kill(OS.get_process_id())
		await get_tree().physics_frame

func make(n: Node3D, id: String, pos: Vector3, props: Dictionary = {}) -> Node3D:
	n.name = id
	n.set(&"uid", StringName(id))
	for k: String in props:
		n.set(k, props[k])
	n.position = pos
	world.actors.add_child(n)
	return n

func _boot() -> void:
	world = (load("res://scenes/world/world.tscn") as PackedScene).instantiate() as World
	add_child(world)
	await world.load_region(&"prueba")
	player = world.player

func _show() -> void:
	await _boot()
	var list: Array[Node3D] = [Shrine.new(), Portal.new(), Chest.new(), ShortcutDoor.new(), Lever.new(), Fracture.new(),
		RunePedestal.new(), Inscription.new(), SecretWall.new(), Breakable.new(), ResourceNode.new(), CraftStation.new(),
		Stash.new(), NoticeBoard.new(), Bed.new(), TrainingDummy.new(), CrystalTuner.new(), ExpeditionGate.new()]
	for i in list.size():
		make(list[i], "n%d" % i, Vector3((i % 6) * 3.5 - 9.0, 0, -6.0 - 4.0 * (i / 6)))
	make(Lantern.new(), "farol", Vector3(-11, 0, -5))
	var glyphs := PuzzleGlyphs.new()
	make(glyphs, "glifos", Vector3(10, 0, -5))
	player.look_pitch = -0.18

func _run() -> void:
	SaveService.dir = "user://test/saves_mundo"
	SaveService.autosave_enabled = false
	SettingsService.set(&"path", "user://test/settings.cfg")
	SaveService.delete(1)
	GameSession.new_game(1, "Prueba")
	var routes := routed
	Portal.router = func(kind: StringName, id: Variant, entry: StringName) -> void: routes.append([kind, id, entry])
	var base_nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	await _boot()
	await frames(5)
	ok(player != null and World.current == world, "mundo con jugador")
	await _test_interactables()
	await _test_persistence()
	await _test_expedition()
	await _test_merchant_and_npc()
	await _test_build()
	remove_child(world)
	world.queue_free()
	# Las partículas sueltas se liberan solas al terminar (0,7 s).
	await frames(90)
	var left := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) - base_nodes
	# AudioService deja música/ambiente y sonidos terminando: se toleran esos pocos.
	for p: Node in AudioService.get_children():
		left -= 1
	ok(left <= 0, "sin fugas de nodos (%d de más)" % left)
	SaveService.delete(1)
	print("INTERACTIVOS %s: %d chequeos, %d fallas" % ["OK" if fails.is_empty() else "MAL", checks, fails.size()])
	get_tree().quit(0 if fails.is_empty() else 1)

func drops() -> Array:
	return world.drops.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())

func _test_interactables() -> void:
	var chest := make(Chest.new(), "cofre", Vector3(5, 0, 0), {"tier": "raro", "level": 3}) as Chest
	var predicted := chest.contents()
	chest.interact(player)
	ok(chest.is_done() and not chest.enabled, "cofre abierto")
	ok(drops().size() >= 2 and predicted.items.size() == 1 and chest.contents().items[0].uid == predicted.items[0].uid, "botín de cofre determinista")
	var locked := make(Chest.new(), "cerrado", Vector3(7, 0, 0), {"key_flag": &"llave", "trapped": true}) as Chest
	locked.interact(player)
	ok(not locked.is_done(), "cofre con llave no abre")
	GameSession.set_flag(&"llave", true)
	var hp := player.combatant.health
	locked.global_position = player.global_position
	locked.interact(player)
	await get_tree().create_timer(1.2).timeout
	ok(player.combatant.health < hp, "cofre trampa lastima")
	locked.global_position = Vector3(7, 0, 0)

	var drop := LootDrop.spawn(world.drops, Vector3(0, 0.5, 3), LootDrop.of_resource(&"oro", 9))
	await frames(90)
	ok(not is_instance_valid(drop) or drop.is_in_group(&"pickup_auto"), "oro se recoge solo") # a veces el salto ya lo trajo
	# El botín del cofre trampa puede juntarse solo mientras tanto: se mide justo antes.
	var gold := GameSession.resource(&"oro")
	if is_instance_valid(drop):
		drop.collect(player)
		ok(GameSession.resource(&"oro") == gold + 9, "oro sumado")
	var it := LootService.make_item(&"espada_hierro", 2, &"legendario", LootService.seeded(3))
	var item_drop := LootDrop.spawn(world.drops, Vector3(1, 0.5, 3), LootDrop.of_item(it))
	await frames(60)
	ok(not item_drop.is_in_group(&"pickup_auto"), "objeto requiere F")
	item_drop.interact(player)
	ok(InventoryService.find(it.uid) != null, "objeto recogido")

	# El cofre trampa lo dejó "en combate" y así el santuario no deja descansar.
	GameSession.set_in_combat(false)
	var shrine := make(Shrine.new(), "santuario_a", Vector3(-5, 0, 0)) as Shrine
	player.combatant.health = 5.0
	shrine.interact(player)
	ok(shrine.is_active() and player.combatant.health == player.combatant.max_health(), "santuario cura y activa")
	ok(GameSession.character.last_shrine == &"santuario_a" and Shrine.travel_list().size() == 1, "lista de viaje")
	player.global_position = Vector3(3, 0.1, 3)
	ok(world.travel(&"santuario_a") and player.global_position.distance_to(Vector3(-5, 0, 0)) < 3.2, "viaje rápido")
	GameSession.set_in_combat(false)

	var portal := make(Portal.new(), "portal", Vector3(-7, 0, 0), {"unlock_flag": &"acto1", "target": &"marjal"}) as Portal
	portal.interact(player)
	ok(routed.is_empty(), "portal bloqueado")
	GameSession.set_flag(&"acto1", true)
	portal.interact(player)
	ok(routed.is_empty() or RegionDefinition.playable(&"marjal"), "sin región hecha, el portal no manda a la nada")
	routed.clear() # el Marjal ya existe: el intento anterior también viajó
	RegionDefinition.story_test = true
	portal.interact(player)
	RegionDefinition.story_test = false
	ok(routed.size() == 1 and routed[0][1] == &"marjal", "portal viaja")

	var gate := make(ShortcutDoor.new(), "reja", Vector3(9, 0, 0), {"kind": "reja", "inside_only": true}) as ShortcutDoor
	player.global_position = Vector3(9, 0.1, -2)
	gate.interact(player)
	ok(not gate.is_open(), "reja no abre desde afuera")
	player.global_position = Vector3(9, 0.1, 2)
	gate.interact(player)
	ok(gate.is_open(), "reja abre desde adentro")
	var door := make(ShortcutDoor.new(), "puerta", Vector3(11, 0, 0), {"remote_only": true}) as ShortcutDoor
	var hidden := make(Chest.new(), "oculto", Vector3(13, 0, 0), {"tier": "oculto", "hidden": true}) as Chest
	ok(not hidden.visible, "cofre oculto")
	var lever := make(Lever.new(), "palanca", Vector3(11, 0, 2), {"target": NodePath("../puerta")}) as Lever
	lever.reveals = [NodePath("../oculto")]
	door.interact(player)
	ok(not door.is_open(), "puerta remota")
	lever.interact(player)
	ok(door.is_open() and hidden.visible, "palanca abre y revela")
	for kind: String in ["arbol", "elevador"]:
		var s := make(ShortcutDoor.new(), "atajo_" + kind, Vector3(15, 0, 0 if kind == "arbol" else 4), {"kind": kind}) as ShortcutDoor
		s.interact(player)
		ok(s.is_open(), "atajo " + kind)

	var fracture := make(Fracture.new(), "fractura", Vector3(-9, 0, 0)) as Fracture
	fracture.interact(player)
	ok(GameSession.character.runes.has(&"fuego") and GameSession.character.runes.has(&"proyectil"), "fractura da runas")
	var pedestal := make(RunePedestal.new(), "pedestal", Vector3(-11, 0, 0)) as RunePedestal
	pedestal.interact(player)
	ok(GameSession.character.runes.has(&"hielo") and not pedestal.enabled, "pedestal")
	var book := make(Inscription.new(), "libro", Vector3(-13, 0, 0), {"text": "Nada termina.", "book": true, "sets_flag": &"leido"}) as Inscription
	book.interact(player)
	ok(GameSession.flag(&"leido", false) and GameSession.character.collections[&"inscripciones"].has("libro"), "inscripción")
	var wall := make(SecretWall.new(), "pared", Vector3(-15, 0, 0)) as SecretWall
	wall.interact(player)
	ok(wall.is_done() and GameSession.world.pois.has(&"pared"), "pared ilusoria")

	var urn := make(Breakable.new(), "urna", Vector3(0, 0, -5)) as Breakable
	var urn_c := urn.find_children("Combatant", "Node", true, false)[0] as Combatant
	urn_c.receive(HitInfo.make(player.combatant, 10.0, &"fisico", [&"arma"]))
	await frames(2)
	ok(urn.is_done() and not GameSession.in_combat, "urna rota a golpes, sin combate")
	var tree_node := make(ResourceNode.new(), "arbol", Vector3(3, 0, -5)) as ResourceNode
	var tree_c := tree_node.find_children("Combatant", "Node", true, false)[0] as Combatant
	for i in 2:
		tree_c.receive(HitInfo.make(player.combatant, 10.0, &"fisico", [&"arma"]))
	tree_node.interact(player)
	ok(tree_node.depleted() and not tree_node.enabled, "talar en 3 golpes")
	GameSession.world.day += 1
	EventBus.hour_changed.emit(GameSession.world.hour)
	ok(tree_node.enabled, "rebrota al día siguiente")
	for kind: String in ["mineral", "esencia", "hierba"]:
		var r := make(ResourceNode.new(), "nodo_" + kind, Vector3(5, 0, -5), {"kind": kind}) as ResourceNode
		for i in 3:
			r.interact(player)
		ok(r.depleted(), "recolectar " + kind)
		r.queue_free()

	for kind: String in ["forja", "mesa_encantamiento", "mesa_alquimia", "banco_carpintero", "banco_hechizos"]:
		var st := make(CraftStation.new(), "est_" + kind, Vector3(7, 0, -5), {"kind": kind}) as CraftStation
		var seen: Array = []
		st.used.connect(func(_p: Node) -> void: seen.append(1))
		st.interact(player)
		ok(seen.size() == 1, "estación " + kind)
		st.queue_free()
	for n: Interactable in [make(Stash.new(), "baul", Vector3(9, 0, -5)), make(NoticeBoard.new(), "tablon", Vector3(11, 0, -5)),
			make(ExpeditionGate.new(), "umbral", Vector3(13, 0, -5))]:
		var seen: Array = []
		n.used.connect(func(_p: Node) -> void: seen.append(1))
		n.interact(player)
		ok(seen.size() == 1, "usar " + n.name)
	UiManager.close_all()
	get_tree().paused = false
	var bed := make(Bed.new(), "cama", Vector3(-3, 0, -5)) as Bed
	GameSession.world.hour = 22.0
	var day := GameSession.world.day
	bed.interact(player)
	ok(GameSession.world.hour == 8.0 and GameSession.world.day == day + 1, "dormir")
	var lantern := make(Lantern.new(), "farol", Vector3(-5, 0, -5)) as Lantern
	lantern.update(12.0)
	ok(not lantern.light.visible, "farol apagado de día")
	lantern.update(20.0)
	ok(lantern.light.visible, "farol prendido de noche")

	var dummy := make(TrainingDummy.new(), "muneco", Vector3(-7, 0, -5)) as TrainingDummy
	var dc := dummy.find_children("Combatant", "Node", true, false)[0] as Combatant
	dc.receive(HitInfo.make(player.combatant, 40.0, &"fuego", [&"hechizo"]))
	ok(dummy.last_damage > 0.0 and dc.is_alive() and dc.health == dc.max_health(), "muñeco")
	GameSession.set_in_combat(false)

	var puzzle := make(PuzzleGlyphs.new(), "glifos", Vector3(0, 0, -9), {"sets_flag": &"ermita"}) as PuzzleGlyphs
	puzzle.glyphs[0].interact(player)
	ok(puzzle.step == 0, "glifo equivocado reinicia")
	for i: int in puzzle.order:
		puzzle.glyphs[i].interact(player)
	ok(puzzle.is_done() and GameSession.flag(&"ermita", false), "acertijo de glifos")
	var crystal := make(CrystalTuner.new(), "cristal", Vector3(4, 0, -9), {"target_tone": 2}) as CrystalTuner
	crystal.interact(player)
	ok(not crystal.is_done(), "cristal desafinado")
	crystal.interact(player)
	ok(crystal.is_done() and crystal.tone == 2 and CrystalTuner.note(440.0).data.size() > 0, "cristal afinado")

	var trigger := make(TriggerZone.new(), "zona", Vector3(20, 0, 20), {"reach_id": &"claro", "title": "Claro"}) as TriggerZone
	player.global_position = Vector3(20, 0.2, 20)
	await frames(5)
	ok(GameSession.world.pois.has(&"claro"), "gatillo descubre POI al pisarlo")
	trigger.enter()
	var trap := make(TrapZone.new(), "lava", Vector3(24, 0, 20), {"kind": "lava"}) as TrapZone
	hp = player.combatant.health
	player.global_position = Vector3(24, 0.3, 20)
	await frames(20)
	ok(player.combatant.health < hp, "lava quema")
	player.combatant.refill()
	for kind: String in ["gas", "pinchos", "piso_falso"]:
		var t := make(TrapZone.new(), "trampa_" + kind, Vector3(40, 0, 40), {"kind": kind}) as TrapZone
		t.strike()
		if kind == "piso_falso":
			t.restore()
		ok(t.active(), "trampa " + kind)
	player.combatant.refill()
	player.global_position = Vector3(0, 0.1, 0)
	GameSession.set_in_combat(false)

	var switch := FlagSwitch.new()
	var shown := Props.solid(Vector3.ONE)
	shown.name = "puente"
	world.actors.add_child(shown)
	switch.flag = &"puente_listo"
	switch.shown_when_true = [NodePath("../puente")]
	world.actors.add_child(switch)
	await frames(2)
	ok(not shown.visible and shown.process_mode == Node.PROCESS_MODE_DISABLED, "flag oculta")
	GameSession.set_flag(&"puente_listo", true)
	ok(shown.visible, "flag muestra")

	var drops_before := drops().size()
	EventBus.enemy_killed.emit({"id": &"guardian", "level": 3, "elite": true, "pos": Vector3(2, 0, 2)})
	ok(drops().size() > drops_before, "enemigo muerto suelta botín")

func _test_persistence() -> void:
	var pending := drops().size()
	ok(pending > 0, "hay botín pendiente")
	ok(SaveService.save(1) == OK, "guardar")
	GameSession.new_game(0, "otra")
	ok(SaveService.load(1) == OK, "cargar")
	await world.load_region(&"prueba", &"guardado")
	player = world.player
	await frames(3)
	ok(drops().size() == pending, "botín pendiente vuelve (%d/%d)" % [drops().size(), pending])
	var chest := make(Chest.new(), "cofre", Vector3(5, 0, 0), {"tier": "raro"}) as Chest
	ok(not chest.enabled, "cofre sigue abierto")
	ok((make(ShortcutDoor.new(), "reja", Vector3(9, 0, 0), {"kind": "reja"}) as ShortcutDoor).is_open(), "atajo persiste")
	ok((make(Shrine.new(), "santuario_a", Vector3(-5, 0, 0)) as Shrine).is_active(), "santuario persiste")
	ok(not (make(Fracture.new(), "fractura", Vector3(-9, 0, 0)) as Fracture).enabled, "fractura persiste")
	ok((make(PuzzleGlyphs.new(), "glifos", Vector3(0, 0, -9)) as PuzzleGlyphs).is_done(), "acertijo persiste")
	ok((make(CrystalTuner.new(), "cristal", Vector3(4, 0, -9), {"target_tone": 2}) as CrystalTuner).tone == 2, "cristal persiste")
	ok((make(Breakable.new(), "urna", Vector3(0, 0, -5)) as Breakable).is_done(), "urna persiste")
	ok((make(Chest.new(), "oculto", Vector3(13, 0, 0), {"hidden": true}) as Chest).visible, "revelado persiste")
	for d: LootDrop in drops():
		d.interact(player)
	await frames(2)
	ok((GameSession.world.flags[LootDrop.PENDING] as Dictionary).is_empty(), "pendientes limpios")

func _test_expedition() -> void:
	var rules := Expedition.rules(&"estrato_1", 2, [&"contrarreloj"])
	ok(rules.size() == 3, "reglas visibles")
	var events: Array = []
	var on_end := func(d: Dictionary, success: bool) -> void: events.append([d, success])
	EventBus.expedition_ended.connect(on_end)
	routed.clear()
	var umbral := make(ExpeditionGate.new(), "umbral2", Vector3(0, 0, 8)) as ExpeditionGate
	umbral.begin(&"estrato_1", 2, [&"contrarreloj"])
	ok(Expedition.active() and routed[0][0] == &"dungeon" and routed[0][1][&"depth"] == 2, "empieza expedición")
	var base := GameSession.resource(&"mineral")
	GameSession.add_resource(&"mineral", 10)
	ok(int(GameSession.character.unsecured.get(&"mineral", 0)) == 10, "sin asegurar")
	ok(SaveService.save(1) == OK and SaveService.load(1) == OK and Expedition.active(), "expedición persiste")
	ok(Expedition.reward_mult() > 1.0, "modificador paga más")
	Expedition.abandon()
	ok(GameSession.resource(&"mineral") == base + 5, "abandonar pierde la mitad")
	Expedition.start(&"estrato_1", 3, [&"contrarreloj"], 7)
	GameSession.add_resource(&"mineral", 10)
	var exit := make(Portal.new(), "salida", Vector3(2, 0, 8), {"kind": "salida", "target": &"ciudad"}) as Portal
	exit.interact(player)
	ok(not Expedition.active() and GameSession.character.unsecured.is_empty() and GameSession.resource(&"mineral") == base + 15, "extracción asegura")
	ok(events.size() == 2 and events[1][1] == true and events[1][0]["contrarreloj"] == true and GameSession.world.max_depth == 3, "resumen y contrarreloj")
	EventBus.expedition_ended.disconnect(on_end)

func _test_merchant_and_npc() -> void:
	var def := NpcDefinition.new()
	def.id = &"mercader_prueba"
	def.display_name = "Tobías"
	def.merchant = true
	def.stock = [&"espada_hierro", &"pocion_vida", &"anillo_cobre"]
	def.routine = [{"hour": 8, "point": "puesto", "anim": "work"}, {"hour": 20, "point": "casa_t", "anim": "idle"}]
	Database.register(def)
	var names := func() -> Array: return InventoryService.merchant_stock(def.id).map(func(i: ItemInstance) -> String: return i.uid)
	var today: Array = names.call()
	ok(not today.is_empty() and today == names.call(), "stock estable en el día")
	GameSession.world.day += 1
	ok(today != names.call(), "stock rota por día")

	ok(Npc.routine_entry(def.routine, 9.0).point == "puesto" and Npc.routine_entry(def.routine, 3.0).point == "casa_t", "rutina por hora")
	for s: Array in [["puesto", Vector3(-20, 0, -20)], ["casa_t", Vector3(-16, 0, -20)]]:
		var m := Marker3D.new()
		m.name = s[0]
		m.position = s[1]
		m.add_to_group(&"spots")
		world.actors.add_child(m)
	GameSession.world.hour = 9.0
	var npc := Npc.new()
	npc.npc_id = def.id
	npc.position = Vector3(-18, 0, -20)
	world.actors.add_child(npc)
	await frames(5)
	ok(npc.global_position.distance_to(Vector3(-20, 0, -20)) < 0.5 and npc.routine_anim == &"work", "en su puesto de día")
	GameSession.world.hour = 21.0
	EventBus.hour_changed.emit(21.0)
	await frames(30)
	ok(npc.walking and npc.talk(player), "interrumpir la marcha")
	UiManager.close_all()
	get_tree().paused = false
	await frames(240 + 240)
	ok(npc.global_position.distance_to(Vector3(-16, 0, -20)) < 1.0, "camina a casa de noche (%s)" % npc.global_position)
	GameSession.character.level = 1
	var low := npc.greeting()
	GameSession.character.level = 60
	ok(npc.greeting() != low and Npc.band(60) == 50, "saludo según nivel")
	GameSession.world.weather = &"despejado"
	GameSession.character.level = 80
	ok(npc.mood() == &"reverencia", "reverencia")
	player.global_position = npc.global_position + Vector3(2, 0.1, 0)
	GameSession.set_in_combat(true)
	ok(npc.mood() != &"miedo", "sin enemigos cerca, conversa")
	var foe := EnemyFactory.spawn(&"esbirro_oseo", 1, npc.global_position + Vector3(6, 0.2, 0), {"parent": world.actors}) as Enemy
	foe.engage(player.combatant)
	ok(npc.mood() == &"miedo" and not npc.talk(player), "miedo en combate")
	foe.queue_free()
	GameSession.set_in_combat(false)
	await frames(2)
	var asked: Array = []
	var on_said := func(speaker: String, _t: String, _s: float) -> void: asked.append(speaker)
	EventBus.subtitle.connect(on_said)
	ok(npc.talk_area.enabled and npc.talk(player) and asked.has("Tobías"), "hablar")
	EventBus.subtitle.disconnect(on_said)
	UiManager.close_all()
	get_tree().paused = false
	GameSession.character.level = 1

func _test_build() -> void:
	GameSession.character.house = {&"pieces": [], &"storage": {}}
	for r: StringName in [&"madera", &"mineral", &"esencia"]:
		GameSession.add_resource(r, 200, true)
	var house := PlayerHouse.new()
	house.position = Vector3(60, 0, 60)
	add_child(house)
	await frames(3)
	var floor_def := PlayerHouse.definition(&"piso_madera")
	var wall_def := PlayerHouse.definition(&"pared_madera")
	var floor_pos := PlayerHouse.snap(floor_def, Vector3(0.3, 0.1, 0.2), 0)
	ok(floor_pos == Vector3(0, 0, 0), "snap piso %s" % floor_pos)
	var wood := GameSession.resource(&"madera")
	ok(house.place(&"piso_madera", floor_pos, 0) == &"", "coloca piso")
	ok(GameSession.resource(&"madera") == wood - int(floor_def.cost[&"madera"]), "cobra")
	var wall_pos := PlayerHouse.snap(wall_def, Vector3(0, 0, -0.5), 0)
	ok(house.place(&"pared_madera", wall_pos, 0) == &"", "pared sobre piso")
	ok(house.can_place(&"pared_madera", wall_pos, 0) == &"ocupado", "no superpone")
	ok(house.can_place(&"pared_madera", Vector3(20, 0, 0), 0) == &"fuera", "fuera de parcela")
	ok(house.can_place(&"pared_madera", Vector3(3, 2, 3.5), 0) == &"sin_apoyo", "necesita apoyo")
	ok(house.can_place(&"forja", Vector3(3, 0, 3), 0) == &"nivel_oficio", "nivel de oficio")
	ok(house.can_place(&"pared_madera", PlayerHouse.snap(wall_def, Vector3(-6.5, 0, -6.5), 0), 0) == &"ocupado", "choca con el baúl fijo")
	ok(house.place(&"pared_madera", wall_pos + Vector3(0, 3, 0), 0) == &"", "segundo nivel")
	ok(house.remove(1) == &"sostiene", "no deja piezas flotando")
	ok(PlayerHouse.footprint(wall_def, 1) == Vector3(1, 3, 2), "rotación 90°")
	wood = GameSession.resource(&"madera")
	ok(house.undo() and house.entries().size() == 2 and GameSession.resource(&"madera") > wood, "deshacer devuelve")
	ok(house.piece_at(Vector3(0, 1, -0.5)) == 1, "apuntar pieza")
	ok(SaveService.save(1) == OK and SaveService.load(1) == OK and house.entries().size() == 2, "casa persiste")
	house.queue_free()
	await frames(2)
	var again := PlayerHouse.new()
	again.position = Vector3(60, 0, 60)
	add_child(again)
	ok(again.nodes.size() == 2, "piezas recreadas")
	ok(again.remove(1) == &"" and again.remove(0) == &"" and again.entries().is_empty(), "quitar todo")
	var spot := again.find_children("*", "Area3D", true, false).filter(func(n: Node) -> bool: return n is DecoSpot)[0] as DecoSpot
	spot.interact(player)
	ok(spot.current_piece() != &"", "decoración")

	player.global_position = Vector3(62, 0.1, 62)
	await frames(3)
	world.build_mode.set_active(true)
	await frames(5)
	ok(world.build_mode.active and world.build_mode.piece() != null, "modo construcción en la parcela")
	ok(not player.get_node(^"PlayerInput").is_physics_processing(), "sin atacar al construir")
	world.build_mode.cycle(1)
	await frames(3)
	world.build_mode.set_active(false)
	ok(player.get_node(^"PlayerInput").is_physics_processing(), "vuelve el control")
	player.global_position = Vector3(0, 0.1, 0)
	await frames(2)
	world.build_mode.set_active(true)
	ok(not world.build_mode.active, "no se construye fuera")
	again.queue_free()
