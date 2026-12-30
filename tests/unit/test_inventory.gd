extends "res://tests/test_case.gd"

var _rng := LootService.seeded(5)

func test_dual_and_runes() -> void:
	var c := GameSession.character
	c.hero_class = "Asesino"
	var a := _give(&"daga_hierro")
	var b := _give(&"daga_hierro")
	eq(InventoryService.equip(a.uid), &"", "mano principal")
	var one := DamageSheet.now(c)
	eq(InventoryService.target_slot(b), &"arma_secundaria", "segunda mano")
	eq(InventoryService.equip(b.uid), &"", "doble daga")
	ok(DamageSheet.now(c).segundo > one.segundo, "daño adicional")
	c.resources[&"oro"] = 1000
	eq(CraftingService.enchant(b.uid, &"dano_arma_pct"), &"", "runa")
	eq(ItemInstance.from_dict(b.to_dict()).enchant, &"dano_arma_pct", "persistencia")
	eq(InventoryService.unequip(&"arma_principal"), &"", "retirar")
	eq(c.equipment[&"arma_principal"].uid, b.uid, "promover")

func test_orders() -> void:
	var c := GameSession.character
	c.level = 20
	for role: String in LootService.PREFERRED:
		var piece := LootService.special_piece(role, 20, _rng)
		c.hero_class = role
		eq(InventoryService.can_equip(piece, piece.definition().slot), &"", role)
		c.hero_class = "Ninja" if role != "Ninja" else "Druida"
		eq(InventoryService.can_equip(piece, piece.definition().slot), &"clase", "exclusividad")
	for region: String in ["valle", "marjal", "cordillera", "ciudad", "abismo"]:
		var piece := LootService.special_piece(region, 20, _rng)
		eq(piece.definition().collection, StringName("orden_" + region), "región")
		ok(DamageSheet.wearing(c, piece, piece.definition().slot).recibido < DamageSheet.now(c).recibido, "defensa")

func test_dagger() -> void:
	var it := _give(&"daga_hierro")
	for role: String in SpellFactory.Kit.ROLES:
		GameSession.character.hero_class = role
		eq(InventoryService.can_equip(it, &"arma_principal"), &"" if role == "Asesino" else &"clase", role)
	eq(LootService.tier_of(it.definition().id, 65), &"daga_abismo", "nivel de daga")
	var model := (load(it.definition().model_path) as PackedScene).instantiate()
	ok(model.get_child_count() >= 4, "modelo")
	model.free()

func test_bag_filters() -> void:
	var sword := _give(&"espada_hierro")
	var potion := _give(&"pocion_vida")
	var screen := (load("res://src/ui/inventario.gd") as GDScript).new() as UiScreen
	tree.root.add_child(screen)
	_nodes.append(screen)
	screen.set(&"_selected", sword.uid)
	screen.set(&"_search", "pocion")
	screen.call(&"_fill_grid")
	eq(screen.get(&"_selected"), potion.uid, "selección visible sin tilde")
	screen.set(&"_search", "")
	screen.set(&"_status", &"fav")
	screen.call(&"_fill_grid")
	eq(screen.get(&"_selected"), "", "sin resultados, sin selección oculta")
	InventoryService.set_favorite(sword.uid, true)
	screen.call(&"_fill_grid")
	eq(screen.get(&"_selected"), sword.uid, "favorito")

func _give(id: StringName, rarity: StringName = &"comun", legendary: StringName = &"") -> ItemInstance:
	var it := LootService.make_item(id, 1, rarity, _rng, legendary)
	InventoryService.add(it)
	return it

func _count() -> int:
	var c := GameSession.character
	return c.inventory.size() + c.stash.size() + c.equipment.size()

func test_capacity_and_stacks() -> void:
	var potion := _give(&"pocion_vida")
	var more := LootService.make_item(&"pocion_vida", 1, &"comun", _rng)
	more.count = 12
	InventoryService.add(more)
	eq(InventoryService.count_of(&"pocion_vida"), 13, "total")
	eq(potion.count, 10, "pila llena")
	eq(_count(), 2, "dos pilas")
	while _count() < 40:
		_give(&"espada_hierro")
	ok(not InventoryService.add(LootService.make_item(&"espada_hierro", 1, &"comun", _rng)), "lleno")
	ok(InventoryService.add(LootService.make_item(&"pocion_vida", 1, &"comun", _rng)), "apila aún lleno")
	eq(_count(), 40, "tope")

func test_equip_two_handed() -> void:
	var sword := _give(&"espada_hierro")
	var shield := _give(&"escudo_madera")
	var staff := _give(&"baston_aprendiz")
	eq(InventoryService.equip(sword.uid), &"", "espada")
	eq(InventoryService.equip(shield.uid), &"", "escudo")
	eq(InventoryService.equip(staff.uid), &"", "bastón")
	ok(not GameSession.character.equipment.has(&"arma_secundaria"), "bastón libera escudo")
	eq(_count(), 3, "no se pierde nada")
	eq(InventoryService.equip(shield.uid), &"", "escudo otra vez")
	ok(not GameSession.character.equipment.has(&"arma_principal"), "escudo libera bastón")
	eq(InventoryService.equip(shield.uid), &"no_existe", "ya equipado")

func test_equip_stats_and_broken() -> void:
	var sword := _give(&"espada_hierro")
	eq(GameSession.stats.get_stat(&"dano_arma"), 6.0, "desarmado")
	InventoryService.equip(sword.uid)
	eq(GameSession.stats.get_stat(&"dano_arma"), 14.0, "arma")
	eq(InventoryService.compare(LootService.make_item(&"baston_aprendiz", 1, &"comun", _rng))[&"dano_arma"], -6.0, "comparar")
	sword.durability = 0
	GameSession.rebuild_stats()
	eq(GameSession.stats.get_stat(&"dano_arma"), 6.0, "rota no suma")
	GameSession.character.resources[&"oro"] = 1000
	eq(CraftingService.repair(sword.uid), &"", "reparar")
	eq(sword.durability, 100, "durabilidad")

func test_rings_and_mythic() -> void:
	var a := _give(&"anillo_cobre")
	var m1 := _give(&"anillo_cobre", &"mitico", &"corazon_abismo")
	var m2 := _give(&"anillo_cobre", &"mitico", &"corazon_abismo")
	eq(InventoryService.equip(a.uid), &"", "anillo 1")
	eq(InventoryService.equip(m1.uid), &"restriccion", "un solo anillo")
	InventoryService.unequip(&"anillo_1")
	eq(InventoryService.equip(m1.uid), &"", "mítico")
	ok(GameSession.stats.has_flag(&"furia_baja_vida"), "flag")
	eq(InventoryService.equip(a.uid), &"restriccion", "no otro anillo")
	eq(InventoryService.equip(m2.uid, &"anillo_2"), &"mitico_unico", "un mítico")
	eq(InventoryService.equip(m2.uid, &"anillo_1"), &"", "reemplazar sí")

func test_dismantle_favorite_junk_sell() -> void:
	var a := _give(&"espada_hierro", &"raro")
	var b := _give(&"espada_hierro")
	var c := _give(&"escudo_madera")
	InventoryService.set_favorite(a.uid, true)
	eq(InventoryService.dismantle(a.uid), {}, "favorito protegido")
	eq(InventoryService.sell(a.uid), 0, "no se vende")
	InventoryService.set_junk(b.uid, true)
	eq(InventoryService.dismantle_junk(), {&"mineral": 1}, "desmontar basura")
	eq(InventoryService.sell(c.uid), 5, "25 %")
	eq(GameSession.resource(&"oro"), 5, "oro")
	eq(InventoryService.filtered(&"raro").size(), 1, "filtro")
	_give(&"tunica_gastada", &"magico")
	InventoryService.set_favorite(a.uid, false)
	InventoryService.sort_inventory(&"rareza")
	eq(GameSession.character.inventory[0].rarity, &"raro", "orden")

func test_stash() -> void:
	var a := _give(&"espada_hierro")
	eq(InventoryService.move_to_stash(a.uid), &"", "al baúl")
	eq(GameSession.character.stash.size(), 1, "en baúl")
	eq(InventoryService.move_from_stash(a.uid), &"", "vuelve")
	eq(GameSession.character.inventory.size(), 1, "en inventario")

func test_resources_and_death_penalty() -> void:
	var before_settings: Dictionary = SettingsService._values.duplicate(true)
	SettingsService._values[&"gameplay"][&"death_penalty"] = true
	GameSession.add_resource(&"madera", 10)
	GameSession.world.expedition[&"active"] = true
	GameSession.add_resource(&"madera", 8)
	EventBus.player_died.emit()
	eq(GameSession.resource(&"madera"), 14, "pierde la mitad de lo no asegurado")
	ok(not GameSession.spend_resources({&"madera": 15}), "no alcanza")
	ok(GameSession.spend_resources({&"madera": 14}), "alcanza")
	SettingsService._values = before_settings

func test_wear_by_use() -> void:
	var sword := _give(&"espada_hierro")
	InventoryService.equip(sword.uid)
	var me := _player()
	var foe := actor(Combatant.Faction.ENEMY, 10000)
	for i in GameSession.WEAPON_HITS_PER_WEAR:
		foe.receive(HitInfo.make(me, 5, &"fisico", [&"arma", &"melee"]))
	eq(sword.durability, 99, "desgaste")

func test_percent_stats_and_shield_block() -> void:
	var shield := LootService.make_item(&"escudo_madera", 30, &"comun", _rng)
	eq(shield.stat_totals()[&"bloqueo_pct"], 45.0, "% no escala")
	eq(shield.stat_totals()[&"armadura"], 2.0 * Formulas.item_level_mult(30), "plano escala")
	InventoryService.add(shield)
	GameSession.character.level = 30
	InventoryService.equip(shield.uid)
	eq(GameSession.stats.get_stat(&"bloqueo_pct"), 45.0, "reemplaza el bloqueo base")

func _player() -> Combatant:
	var body := CharacterBody3D.new()
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(GameSession.stats, 1, Combatant.Faction.PLAYER)
	body.add_child(c)
	tree.root.add_child(body)
	_nodes.append(body)
	GameSession.player = body
	return c

func test_use_consumables() -> void:
	var c := _player()
	var potion := _give(&"pocion_vida")
	eq(InventoryService.use(potion.uid), &"sin_efecto", "vida llena no gasta")
	c.health = 10.0
	eq(InventoryService.use(potion.uid), &"", "cura")
	eq(c.health, 60.0, "+50")
	eq(InventoryService.count_of(&"pocion_vida"), 0, "gastada")
	var cure := _give(&"antidoto")
	eq(InventoryService.use(cure.uid), &"sin_efecto", "sin veneno")
	c.apply_status(&"envenenado", 6.0, 1.0)
	eq(InventoryService.use(cure.uid), &"", "antídoto")
	ok(not c.has_status(&"envenenado"), "curado")
	var brew := _give(&"pocion_resist_fuego")
	eq(InventoryService.use(brew.uid), &"", "buff")
	eq(GameSession.stats.get_stat(&"resist_fuego"), 30.0, "resistencia")
	GameSession.rebuild_stats()
	eq(GameSession.stats.get_stat(&"resist_fuego"), 30.0, "sobrevive al recálculo")
	GameSession._process(299.0)
	eq(GameSession.stats.get_stat(&"resist_fuego"), 30.0, "sigue")
	GameSession._process(2.0)
	eq(GameSession.stats.get_stat(&"resist_fuego"), 0.0, "vence")
	GameSession.player = null

func test_merchant_no_repeats_and_potions() -> void:
	GameSession.character.level = 30
	var bases := func(npc_id: StringName) -> Array:
		return InventoryService.merchant_stock(npc_id).map(func(i: ItemInstance) -> StringName: return i.base_id)
	var bad: Array[String] = []
	for npc: NpcDefinition in Database.all(&"npc"):
		for day in range(1, 31):
			if npc.stock.is_empty():
				break
			GameSession.world.day = day
			var sold: Array = bases.call(npc.id)
			var repeated := sold.any(func(b: StringName) -> bool: return sold.count(b) > 1)
			var missing := npc.stock.any(func(b: StringName) -> bool:
				return (b.begins_with("pocion_vida") or b.begins_with("pocion_mana")) and not sold.has(b))
			if sold.is_empty() or repeated or missing:
				bad.append("%s día %d %s" % [npc.id, day, sold])
	eq(bad, [] as Array[String], "sin repetidos y con todas las pociones")

	GameSession.character.resources[&"oro"] = 100000
	var offer := func(npc_id: StringName, base: StringName) -> ItemInstance:
		for i: ItemInstance in InventoryService.merchant_stock(npc_id):
			if i.base_id == base:
				return i
		return null
	var potion: ItemInstance = offer.call(&"lio", &"pocion_vida")
	var gold := GameSession.resource(&"oro")
	for i in 3:
		eq(InventoryService.buy(&"lio", potion.uid), &"", "compra %d" % i)
	eq(gold - GameSession.resource(&"oro"), 3 * InventoryService.market_price(&"lio", potion), "cobra 3 veces")
	eq(InventoryService.count_of(&"pocion_vida"), 3, "3 unidades")
	ok(offer.call(&"lio", &"pocion_vida") != null, "sigue en venta")
	# Con la pila llena, la compra siguiente abre otra con uid propio.
	for i in 9:
		InventoryService.buy(&"lio", potion.uid)
	var uids := GameSession.character.inventory.map(func(i: ItemInstance) -> String: return i.uid)
	eq(uids.size(), 2, "dos pilas")
	ok(uids[0] != uids[1] and not uids.has(potion.uid), "uids propios")

	var blade := LootService.tier_of(&"espada_hierro", 30) # a nivel 30 el herrero vende la de tu nivel
	ok(blade != &"espada_hierro", "la mercadería crece")
	var weapon: ItemInstance = offer.call(&"olmo", blade)
	eq(InventoryService.buy(&"olmo", weapon.uid), &"", "arma")
	eq(offer.call(&"olmo", blade), null, "el arma se agota")
