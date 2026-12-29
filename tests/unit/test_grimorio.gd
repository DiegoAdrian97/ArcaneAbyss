extends "res://tests/test_case.gd"
## Árbol de técnicas, barra, elección de clase y filtros del inventario.

const Arbol := preload("res://src/ui/arbol_tecnicas.gd")
const Kit := preload("res://src/magic/class_kit.gd")

func _screen(id: String, d: Dictionary = {}) -> UiScreen:
	var s := (load("res://scenes/ui/%s.tscn" % id) as PackedScene).instantiate() as UiScreen
	s.setup(d)
	tree.root.add_child(s)
	_nodes.append(s)
	return s

func test_layout_without_overlap() -> void:
	for role: String in Kit.ROLES:
		var data := Arbol.layout(role)
		eq(data.pos.size(), 30, role)
		var clashes := 0
		for a in 30:
			ok(Arbol.node_size(role, a) >= 56.0 and Arbol.node_size(role, a) <= 84.0, "tamaño")
			for b in range(a + 1, 30):
				var d: Vector2 = (data.pos[a] - data.pos[b]).abs()
				if d.x < 126.0 and d.y < 126.0:
					clashes += 1
		eq(clashes, 0, role + ": nodos pisados")
		var groups := Arbol.branches(role)
		eq(groups[0].size() + groups[1].size() + groups[2].size(), 30, role + ": ramas")
		ok(groups[1].size() >= 3 and groups[2].size() >= 3, "%s: ramas con contenido %s" % [role, [groups[0].size(), groups[1].size(), groups[2].size()]])
		var signs := {}
		for i in 30:
			signs[str(UiGlyphs.technique_sign(role, i))] = true
			ok(not Arbol.categories(role, i).is_empty(), "%s %d sin categoría" % [role, i])
		eq(signs.size(), 30, role + ": íconos distintos")

func test_search_filters_zoom() -> void:
	var c := GameSession.character
	c.hero_class = "Guerrero"
	c.level = 12
	var t := Arbol.new(c)
	tree.root.add_child(t)
	_nodes.append(t)
	t.size = Vector2(1100, 700)
	t.center()
	t.apply_filter("torbellino", [])
	ok(t.matches(4) and not t.matches(0), "buscar")
	ok(t.node_of(0).visible and t.node_of(0).modulate.a < 0.5, "se apaga, no desaparece")
	t.apply_filter("", [&"defensa"])
	ok(t.matches(2) and not t.matches(0), "filtro defensa")
	t.apply_filter("", [])
	ok(t.matches(0), "sin filtro")
	for i in 30:
		t.zoom_at(Vector2(300, 200), 1.3)
	eq(t.zoom, Arbol.ZOOM_MAX, "tope de zoom")
	var under: Vector2 = (Vector2(500, 300) - t.pan) / t.zoom
	t.zoom_at(Vector2(500, 300), 0.8)
	ok(((Vector2(500, 300) - t.pan) / t.zoom).distance_to(under) < 1.0, "zoom hacia el puntero")
	for i in 30:
		t.zoom_at(Vector2(300, 200), 0.7)
	eq(t.zoom, Arbol.ZOOM_MIN, "mínimo")
	t.move_by(Vector2(99999, 99999))
	var mid: Vector2 = (t.size / 2.0 - t.pan) / t.zoom
	ok(t.bounds.grow(1).has_point(mid), "no se pierde al arrastrar")
	ok(t.neighbor(0, Vector2.UP) >= 0 or t.neighbor(0, Vector2.DOWN) >= 0, "flechas")

func test_drag_respects_locks() -> void:
	var c := GameSession.character
	c.hero_class = "Ninja"
	c.level = 2
	var book := _screen("grimorio")
	var bar := book.find_child("barra_q", true, false) as Button
	var open := Kit.key("Ninja", 1)
	var closed := Kit.key("Ninja", 8)
	ok(book.arbol.node_of(8)._get_drag_data(Vector2.ZERO) == null, "lo bloqueado no se arrastra")
	bar._drop_data(Vector2.ZERO, {"tech": closed})
	ok(c.loadout.get(&"q") != closed, "bloqueada no entra")
	ok(bar._can_drop_data(Vector2.ZERO, {"tech": open}), "se puede soltar")
	bar._drop_data(Vector2.ZERO, {"tech": open})
	eq(c.loadout[&"q"], open, "asignada")
	book.assign(&"rapido_1", open)
	ok(c.loadout.get(&"rapido_1") != open, "lugar cerrado")
	eq(GameSession.flag(&"arbol_visto_Ninja"), 2, "visita guardada")

func test_every_class_screen_opens() -> void:
	var c := GameSession.character
	for role: String in Kit.ROLES:
		c.hero_class = role
		c.level = 30
		for tab: String in ["hechizos", "ramas", "escuela", "definitivas"]:
			var s := _screen("grimorio", {"tab": tab})
			ok(s.body.get_child_count() > 0, role + " " + tab)
		var book := _screen("grimorio", {"key": String(Kit.key(role, 4))})
		ok(book.find_child("vista", true, false) != null, "vista previa " + role)
		for i in 30:
			book.arbol.pick(i)
		ok(book.arbol.selected == 29, "panel de cada técnica")

func test_resource_names() -> void:
	GameSession.character.hero_class = "Guerrero"
	eq(UiKit.class_stat_name(&"mana_max"), "Furia", "Guerrero sin maná")
	GameSession.character.hero_class = "Arcano"
	eq(UiKit.class_stat_name(&"mana_max"), "Maná", "Arcano")

func test_new_game_class_screen() -> void:
	var menu := _screen("menu")
	menu.set("panel", "nueva")
	menu.rebuild()
	eq(menu.find_children("clase_*", "Button", true, false).size(), 6, "seis figuras")
	eq(menu.get("_bodies").size(), 6, "seis cuerpos")
	for role: String in Kit.ROLES:
		menu.call("_show_role", role)
		var worn: Dictionary = menu.call("showcase_equipment", role)
		ok(worn.has(&"torso") and worn.has(&"arma_principal"), role + " equipado")
	menu.call("_process", 0.1)
	menu.call("_confirm_role", "Ninja")
	eq(menu.get("panel"), "datos", "a los datos")
	ok(menu.find_child("ranura_1", true, false) != null, "ranuras")
	eq(menu.get("_slot"), menu.call("first_empty"), "ranura vacía por defecto")

func test_inventory_filters_and_preview() -> void:
	var c := GameSession.character
	c.hero_class = "Guerrero"
	var rng := LootService.seeded(3)
	var sword := LootService.make_item(&"espada_acero", 1, &"legendario", rng)
	sword.rarity = &"legendario" # sin id de legendario make_item no lo garantiza
	InventoryService.add(sword)
	InventoryService.add(LootService.make_item(&"baston_aprendiz", 1, &"comun", rng))
	var screen := _screen("inventario")
	screen.set("_mine", true)
	screen.call("_fill_grid")
	eq(screen.get("_selected"), sword.uid, "solo lo de mi clase")
	ok(screen.call("recommended", sword), "recomendada")
	ok(screen.find_child("revelacion", true, false) != null, "destello del legendario")
	ok(GameSession.flag(StringName("visto_" + sword.uid)), "visto una vez")
	screen.call("_try_on", sword)
	var figure := screen.get("_figure") as UiFigure
	ok(figure.body.visible_pieces().size() > 0, "vista previa")
	screen.call("_try_on", null)
