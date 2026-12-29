extends "res://tests/test_case.gd"
## Quest diary and its map over a stand-in level with the people and places the quests point at.

var _world: World
var _was: World

func _level() -> void:
	_was = World.current
	_world = World.new()
	World.current = _world
	var root := Node3D.new()
	_world.level_root = root
	tree.root.add_child(root)
	for p: Array in [[&"bram", Vector3(10, 0, 0)], [&"ysra", Vector3(-10, 0, 0)], [&"lio", Vector3(0, 0, 30)]]:
		var npc := Npc.new()
		npc.npc_id = p[0]
		npc.position = p[1]
		root.add_child(npc)
	var mine := TriggerZone.new()
	mine.reach_id = &"mina_vieja"
	mine.title = "Mina Vieja"
	mine.position = Vector3(80, 0, -40)
	root.add_child(mine)

func _unload() -> void:
	_world.level_root.free()
	_world.free()
	World.current = _was

func _put(id: StringName, state: StringName, step := 0, progress := 0) -> void:
	GameSession.character.quests[id] = {&"state": state, &"step": step, &"progress": progress}

func _open(d: Dictionary = {}) -> Control:
	var s := (load("res://scenes/ui/misiones.tscn") as PackedScene).instantiate() as Control
	s.call(&"setup", d)
	tree.root.add_child(s)
	return s

func _close(s: Control) -> void:
	tree.root.remove_child(s)
	s.free()

func _group(s: Control, key: String) -> Array:
	for g: Dictionary in s.call(&"groups"):
		if g.key == key:
			return g.ids
	return []

func _kinds(map: RegionMap, id: StringName) -> Array:
	return map.marks.filter(func(m: Dictionary) -> bool: return m.quest == id).map(func(m: Dictionary) -> StringName: return m.kind)

func _text(n: Node) -> String:
	var out := (n as Label).text + "\n" if n is Label else ""
	for c in n.get_children():
		out += _text(c)
	return out

## One quest in each state.
func _stock() -> void:
	GameSession.character.quests.clear()
	_put(&"m1_despertar", &"completada", 11) # requisito de las secundarias
	_put(&"s2_herramientas", &"activa") # ir a la mina
	_put(&"s3_santuario", &"completada", 3)
	_put(&"s5_luces", &"activa", 2) # lugar que no está en este nivel

func test_groups_and_marks() -> void:
	_level()
	_stock()
	var s := _open()
	var map := s.find_child("lienzo", true, false) as RegionMap
	ok(_group(s, "curso").has(&"s2_herramientas"), "en curso")
	eq(_group(s, "terminadas"), [&"m1_despertar", &"s3_santuario"], "terminadas")
	ok(_group(s, "esperan").has(&"s1_nara"), "te esperan: %s" % [_group(s, "esperan")])
	ok(s.find_child("m_s3_santuario", true, false) == null, "terminadas plegadas")

	s.call(&"select", &"s2_herramientas")
	eq(map.focus, &"s2_herramientas", "foco")
	eq(_kinds(map, &"s2_herramientas"), [&"mision", &"entrega"], "hacer y entregar después")
	eq(map.marks[0].pos, Vector2(80, -40), "en la mina")
	eq(map.caption, "", "sin aviso")

	s.call(&"select", &"s1_nara")
	eq(_kinds(map, &"s1_nara"), [&"ofrece"], "ofrecer")
	eq(map.marks[0].label, "Hablá con %s" % (Database.get_def(&"npc", &"lio") as NpcDefinition).display_name, "quién")

	_put(&"s2_herramientas", &"activa", 3) # volver con Bram
	s.call(&"rebuild")
	map = s.find_child("lienzo", true, false) as RegionMap
	eq(_group(s, "entregar"), [&"s2_herramientas"], "para entregar")
	s.call(&"select", &"s2_herramientas")
	eq(_kinds(map, &"s2_herramientas"), [&"entrega"], "entregar")
	eq(map.marks[0].pos, Vector2(10, 0), "a Bram")

	s.call(&"select", &"s5_luces")
	eq(_kinds(map, &"s5_luces").has(&"mision"), false, "no está en este nivel")
	ok(map.caption != "", "se explica")
	s.call(&"select", &"s3_santuario")
	eq(_kinds(map, &"s3_santuario"), [], "terminada sin marca")
	eq(map.caption, "Terminada", "aviso")
	_close(s)
	_unload()

func test_counter_and_follow() -> void:
	_level()
	_stock()
	_put(&"s4_materiales", &"activa", 0, 24)
	var step := (Database.get_def(&"quest", &"s4_materiales") as QuestDefinition).steps[0]
	var was := step.count
	step.count = 50
	var s := _open()
	ok(_text(s.find_child("m_s4_materiales", true, false).get_parent()).contains("24/50"), "contador en la lista")
	s.call(&"select", &"s4_materiales")
	ok(_text(s).count("24/50") >= 2, "contador en el detalle")
	step.count = was
	eq(QuestService.active_quests()[0], &"s2_herramientas", "seguida antes")
	(s.find_child("seguir", true, false) as Button).pressed.emit()
	eq(QuestService.active_quests()[0], &"s4_materiales", "seguida después")
	_close(s)
	_unload()

func test_click_on_map_selects() -> void:
	_level()
	_stock()
	var s := _open()
	var map := s.find_child("lienzo", true, false) as RegionMap
	map.size = Vector2(900, 900)
	s.call(&"select", &"s1_nara")
	map.focus = &""
	map.refresh()
	map.recenter()
	var mine: Dictionary = map.marks.filter(func(m: Dictionary) -> bool: return m.quest == &"s2_herramientas")[0]
	map.click(map.call(&"_to_px", mine.pos))
	eq(s.get(&"selected"), &"s2_herramientas", "clic en la marca")
	_close(s)
	_unload()

func test_board_unchanged() -> void:
	GameSession.character.quests.clear()
	_put(&"m2_fractura", &"completada", 6) # habilita el contrato de mineral
	var s := _open({"tablon": true, "contratos": [&"contrato_mineral"]})
	ok(s.find_child("lienzo", true, false) == null, "tablón sin mapa")
	ok(s.find_child("m_contrato_mineral", true, false) != null, "contrato listado")
	var locked: Array = s.call(&"listed").filter(func(id: StringName) -> bool: return s.call(&"locked_reason", Database.get_def(&"quest", id)) != "")
	ok(not locked.is_empty(), "hay bloqueados con motivo")
	s.call(&"accept", &"contrato_mineral")
	eq(QuestService.state(&"contrato_mineral"), &"activa", "tomado")
	GameSession.add_resource(&"mineral", 60)
	var before := GameSession.resource(&"mineral")
	s.call(&"deliver_ore")
	s.call(&"deliver_ore")
	eq(QuestService.state(&"contrato_mineral"), &"completada", "entregado")
	eq(GameSession.resource(&"mineral"), before - 30, "no cobra dos veces")
	_close(s)

func test_nothing_to_do() -> void:
	GameSession.character.quests.clear()
	var s := _open()
	ok(_text(s).contains("tablón"), "qué hacer ahora")
	_close(s)

func test_jobs() -> void:
	GameSession.character.stats_log["renombre"] = 10000
	GameSession.set_flag(&"encargo", 0)
	var s := _open()
	s.set(&"chronicles", true)
	s.call(&"rebuild")
	var labels := func() -> Array:
		return s.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion()).map(func(b: Button) -> String: return b.text)
	eq(labels.call().filter(func(t: String) -> bool: return t.begins_with("Inspeccionar")).size(), 3, "tres pistas")
	ok("Abandonar encargo" in labels.call(), "se puede abandonar")
	var job: String = s.get_script().JOBS[4]
	GameSession.set_flag(&"encargo_dia_4", GameSession.world.day)
	s.call(&"_choose_job", -1)
	ok(job not in labels.call(), "cobrado hoy no se ofrece")
	GameSession.world.day += 1
	s.call(&"rebuild")
	ok(job in labels.call(), "al otro día vuelve")
	_close(s)
