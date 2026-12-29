extends "res://tests/test_case.gd"
## Every screen of the second batch opens with an empty and with a loaded character, at 100 % and 150 %.

const SCREENS := {"mapa": [{}], "misiones": [{}, {"tab": "contratos"}, {"tablon": true, "contratos": [&"contrato_elite"]}],
	"talentos": [{}, {"tab": "arsenal"}], "comercio": [{"npc": &"bram"}, {"npc": &"bram", "tab": "vender"}, {"tab": "recomprar"}],
	"artesania": [{}, {"station": &"mesa_alquimia"}, {"tab": "equipo"}, {"tab": "oficios"}], "baul": [{}], "expedicion": [{}],
	"construccion": [{}], "epilogo": [{"value": "sellar"}], "grimorio": [{}], "ayuda": [{}, {"tab": "elementos"}, {"tab": "bestiario"}]}

func _open(id: String, d: Dictionary) -> Control:
	var s := (load("res://scenes/ui/%s.tscn" % id) as PackedScene).instantiate() as Control
	s.call(&"setup", d.duplicate())
	tree.root.add_child(s)
	return s

func _close(s: Control) -> void:
	tree.root.remove_child(s)
	s.free()

func test_grimoire_tree() -> void:
	var c := GameSession.character
	for role: String in SpellFactory.Kit.DISCIPLINES:
		c.hero_class = role
		c.level = 1
		var screen := _open("grimorio", {})
		var canvas := screen.find_child("Arbol",true,false)
		ok(canvas != null,role)
		if canvas:
			eq(canvas.get_child_count(),30,"técnicas de " + role)
			var last := canvas.get_child(29) as Button
			last.pressed.emit()
			eq(screen.get("selected"),SpellFactory.Kit.key(role,29),"vista previa")
			ok(not screen.find_child("slot_q",true,false),"bloqueada")
			(canvas.get_child(0) as Button).pressed.emit()
			ok(screen.find_child("slot_q",true,false) != null,"disponible")
		_close(screen)

func test_chronicles() -> void:
	GameSession.character.level = 100
	var s := _open("misiones", {})
	s.set("chronicles", true)
	for i in range(-1,10):
		s.call("_choose_job", i)
		eq(GameSession.flag(&"encargo"), i, "encargo")
	s.call("_choose_job", 1)
	s.call("_resolve", "Liga")
	eq(GameSession.flag(&"trato_Liga"), 8, "pacto")
	eq(GameSession.flag(&"encargo"), -1, "cerrado")
	_close(s)

func _stock() -> void:
	var c := GameSession.character
	var rng := LootService.seeded(7)
	c.level = 30
	c.talent_points = 4
	c.resources = {&"oro": 9000, &"madera": 80, &"mineral": 80, &"esencia": 40, &"hierba": 30, &"fragmento_runa": 9}
	for base: StringName in [&"espada_hierro", &"anillo_cobre", &"tunica_gastada", &"pocion_vida"]:
		var it := LootService.make_item(base, 12, &"raro", rng)
		it.count = 3 if base == &"pocion_vida" else 1
		InventoryService.add(it)
		c.stash.append(LootService.make_item(base, 8, &"magico", rng))
	InventoryService.equip(c.inventory[0].uid)
	c.runes = [&"fuego", &"proyectil"]
	QuestService.check_auto_start()

func _smoke(full: bool) -> void:
	GameSession.new_game(0, "Ana", &"normal")
	if full:
		_stock()
	for size: float in [1.0, 1.5]:
		SettingsService.set_value(&"accessibility", &"text_size", size)
		for id: String in SCREENS:
			for d: Dictionary in SCREENS[id]:
				var s := _open(id, d)
				ok(s.get_child_count() > 0, "%s %s vacía" % [id, d])
				_close(s)
	SettingsService.set_value(&"accessibility", &"text_size", 1.0)

func test_screens_empty() -> void:
	_smoke(false)

func test_screens_full() -> void:
	_smoke(true)

func test_talent_learn_and_respec() -> void:
	GameSession.new_game(0, "Ana", &"normal")
	GameSession.character.talent_points = 2
	var s := _open("talentos", {})
	var first: TalentDefinition = s.call(&"talents")[0]
	s.call(&"press", first.id)
	eq(TalentService.rank(first.id), 1, "rango")
	_close(s)

func test_shop_sell_and_buy_back() -> void:
	GameSession.new_game(0, "Ana", &"normal")
	_stock()
	var s := _open("comercio", {"npc": &"bram", "tab": "vender"})
	var it: ItemInstance = GameSession.character.inventory.filter(func(i: ItemInstance) -> bool: return i.base_id == &"pocion_vida")[0]
	var gold := GameSession.resource(&"oro")
	s.call(&"_pick", it)
	s.set(&"quantity", 2)
	s.call(&"trade")
	eq(InventoryService.count_of(&"pocion_vida"), 1, "pociones")
	ok(GameSession.resource(&"oro") > gold, "vender paga")
	s.set(&"tab", &"recomprar")
	s.set(&"_picked", null)
	s.call(&"rebuild")
	s.call(&"trade")
	eq(InventoryService.count_of(&"pocion_vida"), 3, "pociones")
	eq(GameSession.resource(&"oro"), gold, "oro")
	_close(s)

func test_stash_and_tracking() -> void:
	GameSession.new_game(0, "Ana", &"normal")
	_stock()
	var s := _open("baul", {})
	var carried := GameSession.character.inventory.size()
	s.call(&"move", GameSession.character.inventory[0])
	eq(GameSession.character.inventory.size(), carried - 1, "guardado")
	_close(s)
	QuestService.start(&"contrato_elite")
	GameSession.character.quests[&"contrato_elite"] = {&"state": &"activa", &"step": 0, &"progress": 0}
	var m := _open("misiones", {})
	m.call(&"track", &"contrato_elite")
	eq(QuestService.active_quests()[0], &"contrato_elite", "seguida")
	_close(m)

func test_epilogue_and_help_read_data() -> void:
	GameSession.new_game(0, "Ana", &"normal")
	var s := _open("epilogo", {"value": "dominar"})
	ok((s.get(&"pages") as PackedStringArray)[0].begins_with("Tomaste la palabra"), "final dominar primero")
	_close(s)
	ok((load("res://src/ui/ayuda.gd") as GDScript).call(&"tabs").size() > 3, "pestañas del json")
