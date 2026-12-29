extends "res://tests/test_case.gd"
## HUD: ocultamiento, lugares vacíos, cartas en orden, números apilados y bloques movibles.

const Hud := preload("res://src/ui/hud.gd")

func _hud() -> Control:
	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate() as Control
	tree.root.add_child(hud)
	_nodes.append(hud)
	return hud

func test_calm_hides_and_returns() -> void:
	var calm := HudCalma.new()
	for i in 50:
		calm.tick(0.1, false, "explorar")
	eq(calm.alpha, 1.0, "a los 5 s sigue")
	for i in 30:
		calm.tick(0.1, false, "explorar")
	eq(calm.alpha, 0.12, "apagado casi del todo")
	calm.poke()
	eq(calm.tick(0.016, false, "explorar"), 1.0, "vuelve al instante")
	for i in 100:
		calm.tick(0.1, true, "minimo")
	eq(calm.alpha, 1.0, "en combate no se va")
	for i in 100:
		calm.tick(0.1, false, "minimo")
	eq(calm.alpha, 0.0, "mínimo")
	eq(calm.tick(0.1, false, "siempre"), 1.0, "siempre visible")

func test_walking_does_not_wake() -> void:
	var walk := InputEventKey.new()
	walk.physical_keycode = KEY_W
	walk.pressed = true
	ok(not Hud.wakes(walk), "caminar no")
	var bag := InputEventKey.new()
	bag.physical_keycode = KEY_I
	bag.pressed = true
	ok(Hud.wakes(bag), "otra tecla sí")

func test_empty_and_locked_slots_are_not_drawn() -> void:
	GameSession.character.loadout = {}
	GameSession.character.consumables.assign([&"", &"", &""])
	var hud := _hud()
	eq((hud.get(&"_skills") as Array).filter(func(s: Control) -> bool: return s.visible).size(), 0, "sin técnicas")
	ok(not (hud.get(&"_ultimate") as Control).visible or GameSession.stats.has_flag(&"def_meteoritos"), "definitiva bloqueada")
	var quick := UiQuickItem.new(0)
	_nodes.append(quick)
	quick._process(0.1)
	ok(not quick.visible, "consumible vacío")
	GameSession.character.loadout[&"q"] = &"fuego.proyectil.ninguno"
	hud.call(&"_refresh_skills")
	eq((hud.get(&"_skills") as Array).filter(func(s: Control) -> bool: return s.visible).size(), 1, "crece al asignar")

func test_cards_one_at_a_time_in_order() -> void:
	var cards := HudTarjetas.new()
	tree.root.add_child(cards)
	_nodes.append(cards)
	GameSession.character.quests[&"s2_herramientas"] = {&"state": &"activa", &"step": 0, &"progress": 0}
	cards.push({"quest": &"s2_herramientas", "done": false})
	cards.push({"title": "Nivel 2"})
	cards.tick(0.1)
	eq(cards.current.get("title"), (Database.get_def(&"quest", &"s2_herramientas") as QuestDefinition).display_name, "primero la misión")
	ok(String(cards.current.get("detail", "")).begins_with("Primero: "), "primer objetivo")
	ok(cards.current.get("line", "") != "", "por qué importa")
	cards.tick(1.0)
	eq(cards.queue.size(), 1, "la otra espera")
	cards.tick(HudTarjetas.SECONDS)
	ok(cards.current.is_empty(), "se fue")
	cards.tick(0.1)
	eq(cards.current.get("title"), "Nivel 2", "después la segunda")
	cards.push({"region": &"valle", "title": "Valle"})
	cards.push({"region": &"ciudad", "title": "Agujas"})
	eq(cards.queue.size(), 1, "las regiones no se apilan")
	var done := HudTarjetas.quest_card(&"s2_herramientas", true)
	ok(String(done.detail).begins_with("Recompensa: "), "recompensa al cumplir")

func test_tracker_shows_one_and_strikes_old_step() -> void:
	GameSession.character.quests[&"s2_herramientas"] = {&"state": &"activa", &"step": 0, &"progress": 0}
	GameSession.character.quests[&"s3_santuario"] = {&"state": &"activa", &"step": 0, &"progress": 0}
	var t := HudMision.new()
	tree.root.add_child(t)
	_nodes.append(t)
	t.refresh()
	var second := (Database.get_def(&"quest", &"s3_santuario") as QuestDefinition).display_name
	var texts := func() -> Array:
		return t.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return not l.is_queued_for_deletion()).map(func(l: Label) -> String: return l.text)
	ok(not texts.call().has(second), "solo una misión")
	var steps := (Database.get_def(&"quest", &"s2_herramientas") as QuestDefinition).steps
	GameSession.character.quests[&"s2_herramientas"][&"step"] = 1
	t.refresh()
	ok(texts.call().has(steps[0].text) and texts.call().has(steps[1].text), "viejo y nuevo")
	t._process(HudMision.GHOST + 0.1)
	ok(not texts.call().has(steps[0].text), "el viejo se va")

func test_numbers_stack_per_enemy() -> void:
	var n := HudNumeros.new()
	for i in 4:
		n.add(1, Vector3.ZERO, 10.0, "10", &"fuego", Color.WHITE)
	n.add(2, Vector3.ZERO, 10.0, "10", &"fuego", Color.WHITE)
	var lanes := n.list.filter(func(e: Dictionary) -> bool: return e.owner == 1).map(func(e: Dictionary) -> int: return e.lane)
	eq(lanes, [0, 1, 2, 3], "un carril cada uno")
	eq(n.list.back().lane, 0, "otro enemigo, su pila")
	n.add(3, Vector3.ZERO, 3.0, "3", &"veneno", Color.WHITE, false, true)
	n.add(3, Vector3.ZERO, 4.0, "4", &"veneno", Color.WHITE, false, true)
	eq(n.list.filter(func(e: Dictionary) -> bool: return e.owner == 3).map(func(e: Dictionary) -> String: return e.text), ["7"], "el daño continuo se suma")
	for i in 20:
		n.add(1, Vector3.ZERO, 1.0, "1", &"fisico", Color.WHITE)
	ok(n.list.filter(func(e: Dictionary) -> bool: return e.owner == 1).size() <= HudNumeros.LANES, "con tope")
	n.tick(HudNumeros.LIFE + 0.1)
	eq(n.list.size(), 0, "se van")

func test_layout_saved_loaded_and_safe() -> void:
	DirAccess.remove_absolute(SettingsService.path)
	SettingsService.load_settings()
	eq(SettingsService.get_value(&"gameplay", &"hud_hide"), "explorar", "cfg viejo: valor por defecto")
	eq(SettingsService.get_value(&"accessibility", &"ui_scale"), 1.0, "escala por defecto")
	HudLayout.store(&"radar", Vector2(-0.2, -0.1), 1.3)
	SettingsService.set_value(&"accessibility", &"ui_scale", 1.2)
	SettingsService.load_settings()
	eq(HudLayout.saved(&"radar").offset, Vector2(-0.2, -0.1), "posición")
	eq(HudLayout.saved(&"radar").scale, 1.3, "tamaño")
	eq(tree.root.content_scale_factor, 1.2, "escala aplicada")
	var screen := Vector2(1920, 1080)
	for id: StringName in HudLayout.BLOCKS:
		var at := HudLayout.inside(id, screen, Vector2(1, 1), 1.0)
		ok(Rect2(Vector2.ZERO, screen).grow(0.5).encloses(HudLayout.rect(id, screen, at, 1.0)), "no se sale: %s" % id)
	SettingsService.set_value(&"gameplay", &"hud_layout", {"radar": {"offset": "roto", "scale": 99.0}})
	eq(HudLayout.saved(&"radar").offset, Vector2.ZERO, "roto vuelve al original")
	eq(HudLayout.saved(&"radar").scale, HudLayout.MAX_SCALE, "tope")
	var editor := HudEditor.new()
	_nodes.append(editor)
	editor.size = screen
	HudLayout.reset()
	var before := editor.box(&"vitales").position
	editor.move(&"vitales", Vector2(100, -50))
	ok(editor.box(&"vitales").position.is_equal_approx(before + Vector2(100, -50)), "arrastrar mueve")
	HudLayout.reset()
	eq(HudLayout.saved(&"vitales").offset, Vector2.ZERO, "restablecer")
	DirAccess.remove_absolute(SettingsService.path)
	SettingsService.load_settings()

func test_options_move_mode() -> void:
	var s := (load("res://scenes/ui/opciones.tscn") as PackedScene).instantiate() as Control
	s.call(&"setup", {"tab": "juego"})
	tree.root.add_child(s)
	_nodes.append(s)
	s.call(&"move_hud", true)
	ok(s.find_child("editor_hud", true, false) != null, "editor")
	s.call(&"close")
	ok(not s.get(&"moving_hud"), "cerrar vuelve a opciones")

func test_rage_starts_empty_and_fades() -> void:
	GameSession.character.hero_class = "Guerrero"
	GameSession.world.flags[&"furia_cero"] = true # lo que deja new_game
	var player := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(player)
	_nodes.append(player)
	eq(player.combatant.mana, 0.0, "recién creado")
	ok(not GameSession.world.flags.has(&"furia_cero"), "una sola vez: al viajar o cargar no se vacía")
	player.combatant.mana = 50.0
	player.dead = true
	player.respawn()
	eq(player.combatant.mana, 0.0, "al reaparecer")
	var c := player.combatant
	var caster := player.get_node(^"SpellCaster") as SpellCaster
	c.mana = 50.0
	c.clock = 100.0
	c.procs[&"golpe"] = 99.0
	caster.step(1.0)
	eq(c.mana, 50.0, "recién golpeó")
	c.clock = 99.0 + SpellCaster.RAGE_CALM
	caster.step(1.0)
	ok(c.mana < 50.0 and c.mana > 40.0, "baja de a poco: %.1f" % c.mana)
	eq(caster.chain_next().idx, -1, "sin cadena")
	caster.set(&"_chain", 2)
	caster.set(&"_chain_end", c.clock + SpellCaster.CHAIN_SECONDS / 2.0)
	eq(caster.chain_next(), {"idx": 2, "left": 0.5}, "cadena")
