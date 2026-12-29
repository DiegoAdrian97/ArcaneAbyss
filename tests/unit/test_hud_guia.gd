extends "res://tests/test_case.gd"
## Guía en pantalla: seguimiento de misión, opciones del radar, consejos de teclas y la tecla del diario.

func _labels(n: Node) -> Array[Label]:
	var out: Array[Label] = []
	for c in n.find_children("*", "Label", true, false):
		if not c.is_queued_for_deletion():
			out.append(c as Label)
	return out

func test_tracker_counter_order_and_turn_in() -> void:
	var step := (Database.get_def(&"quest", &"contrato_mineral") as QuestDefinition).steps[0]
	var was := step.count
	step.count = 50
	GameSession.character.quests[&"contrato_mineral"] = {&"state": &"activa", &"step": 0, &"progress": 24}
	GameSession.character.quests[&"s2_herramientas"] = {&"state": &"eleccion", &"step": 9, &"progress": 0}
	var t := HudMision.new()
	tree.root.add_child(t)
	_nodes.append(t)
	t.refresh()
	var texts := _labels(t).map(func(l: Label) -> String: return l.text)
	ok(texts.has("24/50"), "contador grande: %s" % [texts])
	var first := (Database.get_def(&"quest", &"contrato_mineral") as QuestDefinition).display_name
	eq(texts[0], first, "la primera activa va arriba")
	var other := (Database.get_def(&"quest", &"s2_herramientas") as QuestDefinition).display_name
	ok(not texts.has(other), "las otras solo en el diario")
	GameSession.character.quests.erase(&"contrato_mineral")
	t.refresh()
	var gold := _labels(t).filter(func(l: Label) -> bool: return l.text.begins_with("Elegí tu recompensa"))
	eq(gold.size(), 1, "entrega")
	eq(gold[0].get_theme_color(&"font_color") if gold else Color.BLACK, UiGlyphs.QUEST_GOLD, "en dorado")
	step.count = was

func test_radar_options() -> void:
	var r := HudRadar.new()
	_nodes.append(r)
	SettingsService.set_value(&"gameplay", &"radar", false)
	SettingsService.set_value(&"gameplay", &"radar_size", 1.5)
	r.apply()
	ok(not r.visible, "apagado")
	eq(r.size.x, HudRadar.BASE * 1.5, "tamaño")
	SettingsService.reset_section(&"gameplay")
	r.apply()
	ok(r.visible, "prendido")

func test_tip_only_once() -> void:
	var hud := Control.new()
	var script := GDScript.new()
	script.source_code = "extends Control\nvar _hint := PanelContainer.new()\n"
	script.reload()
	hud.set_script(script)
	var panel: PanelContainer = hud.get(&"_hint")
	hud.add_child(panel)
	tree.root.add_child(hud)
	_nodes.append(hud)
	var tips := HudConsejos.new(hud)
	tips.offer(&"mapa")
	tips.tick(0.1)
	ok(panel.visible, "se muestra")
	tips.tick(HudConsejos.SECONDS + 1.0)
	ok(not panel.visible, "se va")
	tips.offer(&"mapa")
	tips.tick(0.1)
	ok(not panel.visible, "una sola vez por personaje")

func _load_cfg(binds: Dictionary) -> void:
	var cfg := ConfigFile.new()
	for action: String in binds:
		cfg.set_value("binds", action, binds[action])
	DirAccess.make_dir_recursive_absolute(SettingsService.path.get_base_dir())
	cfg.save(SettingsService.path)
	SettingsService.load_settings()

func test_diary_key_moves_from_j_to_l() -> void:
	DirAccess.remove_absolute(SettingsService.path)
	_load_cfg({"misiones": "k:J"})
	eq(SettingsService.binding(&"misiones"), "k:L", "cfg viejo")
	_load_cfg({"misiones": "k:J", "luz": "k:L"})
	eq(SettingsService.binding(&"misiones"), "k:J", "la L ya era de otra cosa")
	eq(SettingsService.binding(&"luz"), "k:L", "no se pisa")
	_load_cfg({"misiones": "k:P"})
	eq(SettingsService.binding(&"misiones"), "k:P", "remapeado")
	# Ya migrado: si el jugador vuelve a elegir J, se respeta.
	_load_cfg({"misiones": "k:J"})
	SettingsService.save_settings()
	var cfg := ConfigFile.new()
	cfg.load(SettingsService.path)
	cfg.set_value("binds", "misiones", "k:J")
	cfg.save(SettingsService.path)
	SettingsService.load_settings()
	eq(SettingsService.binding(&"misiones"), "k:J", "una sola vez")
	DirAccess.remove_absolute(SettingsService.path)
	SettingsService.load_settings()
