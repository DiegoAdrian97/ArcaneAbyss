extends "res://tests/test_case.gd"
## Regresiones de la revisión del núcleo (numeradas como el informe).

const P := Combatant.Faction.PLAYER
const E := Combatant.Faction.ENEMY

var _rng := LootService.seeded(11)

func _player(body: CharacterBody3D = null) -> Combatant:
	if body == null:
		body = CharacterBody3D.new()
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(GameSession.stats, 1, P)
	body.add_child(c)
	tree.root.add_child(body)
	_nodes.append(body)
	GameSession.player = body
	return c

func _hit(src: Combatant, amount: float, tags: Array[StringName] = []) -> HitInfo:
	var h := HitInfo.make(src, amount, &"fisico", tags)
	h.can_crit = false
	return h

func test_01_player_died_only_for_player() -> void:
	var me := _player()
	var deaths := [0]
	var count := func() -> void: deaths[0] += 1
	EventBus.player_died.connect(count)
	actor(P, 1).receive(_hit(null, 50))
	eq(deaths[0], 0, "ánima")
	me.receive(_hit(null, 5000))
	eq(deaths[0], 1, "jugador")
	EventBus.player_died.disconnect(count)

func test_02_craft_never_eats_the_best() -> void:
	var r := RecipeDefinition.new()
	r.id = &"t_mejora"
	r.profession = &"herreria"
	r.input_item = &"anillo_cobre"
	r.output_item = &"anillo_plata"
	Database.register(r)
	var keep: Array[ItemInstance] = [LootService.make_item(&"anillo_cobre", 1, &"legendario", _rng),
		LootService.make_item(&"anillo_cobre", 1, &"raro", _rng), LootService.make_item(&"anillo_cobre", 1, &"comun", _rng)]
	keep[2].favorite = true
	var plain := LootService.make_item(&"anillo_cobre", 1, &"comun", _rng)
	for it in keep + [plain]:
		InventoryService.add(it)
	eq(CraftingService.can_craft(&"t_mejora", &"", keep[0].uid), &"falta_objeto", "legendario ni a mano")
	eq(CraftingService.craft(&"t_mejora"), &"", "fabrica")
	ok(InventoryService.find(plain.uid) == null, "usa el peor")
	eq(CraftingService.craft(&"t_mejora"), &"", "luego el raro")
	eq(CraftingService.can_craft(&"t_mejora"), &"falta_objeto", "quedan protegidos")

func test_03_exit_always_saves() -> void:
	GameSession.new_game(2, "Salida")
	var me := _player()
	me.receive(_hit(null, 5000))
	GameSession.set_in_combat(true)
	SaveService.autosave_enabled = true
	eq(SaveService.save_on_exit(), OK, "guarda")
	SaveService.autosave_enabled = false
	ok(me.is_alive() and SaveService.has_save(2), "revivido y guardado")
	SaveService.delete(2)
	eq(GameSession.slot, 0, "4: borrar la activa la suelta")
	GameSession.player = null

func test_05_consumables_level_one_no_gold_loop() -> void:
	var potion := LootService.make_item(&"pocion_vida", 60, &"raro", _rng)
	eq([potion.level, potion.rarity], [1, &"comun"], "común nivel 1")
	for d: ItemDefinition in Database.all(&"item"):
		var it := LootService.make_item(d.id, 100, &"comun", _rng)
		ok(InventoryService.sell_value(it) <= it.buy_price(), "venta <= compra " + d.id)

func test_06_tmp_before_bak() -> void:
	GameSession.new_game(3, "Tmp")
	GameSession.add_resource(&"oro", 1)
	SaveService.save(3)
	SaveService.save(3)
	GameSession.add_resource(&"oro", 1)
	var f := FileAccess.open(SaveService.path(3) + ".tmp", FileAccess.WRITE)
	f.store_string(JSON.stringify(SaveService.snapshot()))
	f.close()
	DirAccess.remove_absolute(SaveService.path(3))
	eq(SaveService.load(3), OK, "carga")
	eq(GameSession.resource(&"oro"), 2, "el .tmp es más nuevo que el .bak")
	SaveService.delete(3)

func test_07_09_json_and_difficulty() -> void:
	eq(JsonUtil.from_json(2000000.5), 2000000.5, "no redondea decimales")
	eq(JsonUtil.from_json(3.0), 3, "entero")
	var w := WorldState.new()
	w.flags[&"dificultad"] = &"dificil"
	GameSession.set_in_combat(true)
	GameSession.load_state(1, CharacterState.new(), w)
	eq(SettingsService.get_value(&"gameplay", &"difficulty"), "dificil", "ajuste sincronizado")
	ok(not GameSession.in_combat, "sin combate")
	SettingsService.set_value(&"gameplay", &"difficulty", "normal")

func test_08_10_loot_copy_and_junk() -> void:
	InventoryService.add(LootService.make_item(&"pocion_vida", 1, &"comun", _rng))
	var seen := [0]
	var on_loot := func(it: ItemInstance) -> void: seen[0] = it.count
	EventBus.item_looted.connect(on_loot)
	var more := LootService.make_item(&"pocion_vida", 1, &"comun", _rng)
	more.count = 3
	InventoryService.loot(more)
	eq(seen[0], 3, "cantidad correcta")
	EventBus.item_looted.disconnect(on_loot)
	var sword := LootService.make_item(&"espada_hierro", 1, &"comun", _rng)
	InventoryService.add(sword)
	InventoryService.set_junk(sword.uid, true)
	InventoryService.equip(sword.uid)
	ok(not sword.junk, "equipar quita basura")

func test_11_pity_needs_effort() -> void:
	EventBus.expedition_ended.emit({}, false)
	eq(GameSession.character.pity, 0, "abandono sin pelear")
	GameSession.world.expedition[&"kills"] = 10
	EventBus.expedition_ended.emit({}, false)
	eq(GameSession.character.pity, 1, "10 bajas")

func test_13_16_combat_details() -> void:
	var me := actor(P)
	var removed := [0]
	me.status_removed.connect(func(_id: StringName) -> void: removed[0] += 1)
	me.apply_status(&"marcado")
	me.refill()
	eq(removed[0], 1, "13: avisa estados quitados")
	me.stats.add_flag(&"t", &"parada_explosiva")
	me.set_blocking(true)
	var foe := actor(E, 100, Vector3(0, 0, -2))
	var h := _hit(foe, 20)
	h.direction = Vector3(0, 0, 1)
	me.receive(h)
	eq(foe.health, 70.0, "14: la parada golpea al atacante")
	me.set_blocking(false)
	me.spend_mana(50)
	advance(me, 0.8)
	me.spend_stamina(10)
	me.stats.set_base(&"mana_regen", 6.0)
	advance(me, 0.4)
	ok(me.mana > 50.0, "15: gastar resistencia no frena el maná")
	me.health = 10.0
	me.stats.set_base(&"robo_vida", 100.0)
	actor(E, 5).receive(_hit(me, 500))
	eq(me.health, 15.0, "16: roba como mucho la vida que había")

func test_17_flags_tolerant() -> void:
	QuestService.apply_effects([{"type": "flag", "id": "t_f"}])
	eq(GameSession.flag(&"t_f"), true, "sin value = true")
	ok(QuestService.check_conditions([{"type": "flag", "id": "t_f", "value": 1}]), "true == 1")
	ok(QuestService.check_conditions([{"type": "flag", "id": "t_f"}, {"type": "flag", "id": "nada", "value": false}]), "defecto")
	ok(not QuestService.check_conditions([{"type": "flag", "id": "t_f", "value": "x"}]), "texto distinto")

func test_18_21_specialization_and_discount() -> void:
	ok(CraftingService.set_specialization(&"alquimia"), "primera gratis")
	ok(not CraftingService.set_specialization(&"herreria"), "sin oro")
	GameSession.add_resource(&"oro", 1500)
	GameSession.world.region = &"pantano"
	ok(not CraftingService.set_specialization(&"herreria"), "fuera de la aldea")
	GameSession.world.region = &"valle"
	ok(CraftingService.set_specialization(&"herreria"), "cambia")
	eq(GameSession.resource(&"oro"), 1000, "500")
	eq(CraftingService.specialization_cost(), 1000, "creciente")
	CraftingService.set_specialization(&"herreria")
	GameSession.character.specialization = &""
	GameSession.set_flag(&"descuento_bram", true)
	eq(CraftingService.effective_cost({&"oro": 100}, &"herreria"), {&"oro": 85}, "Bram")
	eq(CraftingService.effective_cost({&"oro": 100}, &"alquimia"), {&"oro": 100}, "solo herrería")

func test_19_wear_once() -> void:
	var sword := LootService.make_item(&"espada_hierro", 1, &"comun", _rng)
	InventoryService.add(sword)
	InventoryService.equip(sword.uid)
	var me := _player()
	me.set_blocking(true)
	me.block_started = -10.0
	for i in GameSession.BLOCKS_PER_WEAR:
		var h := _hit(actor(E), 5)
		h.direction = Vector3(0, 0, 1)
		me.receive(h)
	eq(sword.durability, 99, "bloquear sin escudo gasta el arma")
	GameSession.player = null

func test_22_burn_kill_counts() -> void:
	GameSession.unlock_rune(&"fuego") # lo prestado no se anota
	var me := actor(P)
	var spec := SpellFactory.build(&"fuego", &"proyectil")
	var foe := actor(E, spec.damage + 1.0)
	foe.receive(spec.make_hit(me))
	advance(foe, 3.0)
	ok(not foe.is_alive(), "muere quemado")
	eq(GameSession.character.grimoire[spec.key][&"kills"], 1, "suma al grimorio")

func test_23_reach_and_item_remove() -> void:
	var step := QuestStep.new()
	step.type = &"reach"
	step.target = &"t_poi"
	var q := QuestDefinition.new()
	q.id = &"t_reach"
	q.steps = [step]
	Database.register(q)
	GameSession.world.pois[&"t_poi"] = true
	QuestService.start(&"t_reach")
	eq(QuestService.state(&"t_reach"), &"completada", "ya visitado")
	var potion := LootService.make_item(&"pocion_vida", 1, &"comun", _rng)
	potion.count = 3
	InventoryService.add(potion)
	QuestService.apply_effects([{"type": "item_remove", "id": "pocion_vida", "value": 2}])
	eq(InventoryService.count_of(&"pocion_vida"), 1, "quita")
