extends UiScreen
## Quest diary: every quest grouped on the left, a big map that marks the chosen one, its detail on the right.
## With data.tablon it is the notice board: contracts only, no map.

const U := preload("res://src/ui/ui2.gd")
const UiMap := preload("res://src/ui/mapa.gd")
const IN_REGION := {&"valle": "el Valle de Ceniza", &"ciudad": "la Ciudad de las Agujas", &"marjal": "el Marjal de los Ecos",
	&"cordillera": "la Cordillera de Cristal", &"abismo": "el Abismo"}

var selected: StringName
var show_done := false
var _map: RegionMap
var _rows: Dictionary = {}
var _detail_col: VBoxContainer
var _actions: VBoxContainer
var _places: Dictionary = {}

func setup(d: Dictionary) -> void:
	super(d)
	if _board():
		title = "Tablón de contratos"
		return
	var active := QuestService.active_quests()
	if not active.is_empty():
		selected = active[0]

func _board() -> bool:
	return data.get("tablon", false)

## Diary sections in reading order: [{key, title, ids}].
func groups() -> Array[Dictionary]:
	var turn_in: Array[StringName] = []
	var doing: Array[StringName] = []
	var waiting: Array[StringName] = []
	var done: Array[StringName] = []
	for o: Dictionary in QuestPlaces.offers():
		waiting.append(o.quest)
	for id: StringName in GameSession.character.quests:
		if not Database.get_def(&"quest", id):
			continue
		if QuestService.state(id) != &"completada":
			(turn_in if QuestPlaces.is_turn_in(id) else doing).append(id)
		elif not waiting.has(id):
			done.append(id)
	var out: Array[Dictionary] = []
	for g: Array in [["entregar", "Para entregar", turn_in], ["curso", "En curso", doing], ["esperan", "Te esperan", waiting], ["terminadas", "Terminadas", done]]:
		if not (g[2] as Array).is_empty():
			out.append({"key": g[0], "title": g[1], "ids": g[2]})
	return out

## Quests in the order shown. Board: taken and offered contracts, then finished, then locked.
func listed() -> Array[StringName]:
	var out: Array[StringName] = []
	if not _board():
		for g in groups():
			out.append_array(g.ids)
		return out
	var done: Array[StringName] = []
	for id: StringName in GameSession.character.quests:
		var q := Database.get_def(&"quest", id) as QuestDefinition
		if q and q.repeatable:
			(done if QuestService.state(id) == &"completada" else out).append(id)
	for id: Variant in data.get("contratos", []):
		if not out.has(StringName(id)):
			done.erase(StringName(id))
			out.append(StringName(id))
	out.append_array(done)
	# El tablón muestra también lo que todavía no se puede tomar, para que no parezca roto.
	for q: QuestDefinition in Database.all(&"quest"):
		if q.repeatable and QuestPlaces.here(q) and not out.has(q.id) and QuestService.state(q.id) == &"":
			out.append(q.id)
	return out

## "" si se puede tomar; si no, qué falta.
static func locked_reason(q: QuestDefinition) -> String:
	for p: StringName in q.prerequisites:
		if QuestService.state(p) != &"completada":
			return "Todavía no: terminá «%s»." % (Database.get_def(&"quest", p) as QuestDefinition).display_name
	return ""

## The tracked quest is the first active one: the HUD shows it on top.
func track(id: StringName) -> void:
	var quests := GameSession.character.quests
	var rest := quests.duplicate()
	quests.clear()
	quests[id] = rest[id]
	quests.merge(rest)
	EventBus.quest_updated.emit(id)
	rebuild()

func accept(id: StringName) -> void:
	if QuestService.start(id):
		UiKit.sound(&"aceptar")
		rebuild()

func deliver_ore() -> void:
	if GameSession.resource(&"mineral") < 30:
		return
	GameSession.add_resource(&"mineral", -30, true)
	QuestService.notify(&"interact", &"entrega_mineral")
	UiKit.sound(&"aceptar")
	rebuild()

func _fill() -> void:
	_places = UiMap.places(World.current.level_root) if is_instance_valid(World.current) else {}
	_rows.clear()
	_map = null
	if _board():
		_fill_board()
	else:
		_fill_diary()

func _fill_board() -> void:
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var left := U.panel(0.55, 18.0)
	row.add_child(left[0])
	var right := U.panel(1.0, 36.0)
	row.add_child(right[0])
	var list := listed()
	if list.is_empty():
		left[1].add_child(U.empty("Sin contratos. Volvé más tarde."))
		return
	if not list.has(selected):
		selected = list[0]
	var active := QuestService.active_quests()
	for id in list:
		var q := Database.get_def(&"quest", id) as QuestDefinition
		var state := QuestService.state(id)
		var tag := ""
		if state == &"completada":
			tag = "  (hecha)"
		elif state == &"":
			tag = "  (disponible)" if locked_reason(q) == "" else "  (bloqueado)"
		elif not active.is_empty() and active[0] == id:
			tag = "  ◆"
		var b := UiKit.button(q.display_name + tag, func() -> void:
			selected = id
			rebuild(), true)
		b.name = "m_" + id
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_pressed = id == selected
		if state == &"completada" or (state == &"" and locked_reason(q) != ""):
			b.add_theme_color_override(&"font_color", UiKit.ASH)
		left[1].add_child(b)
	_detail(right[1], right[1], selected)

func _column(width: float) -> VBoxContainer:
	var col := UiKit.vbox(10)
	col.custom_minimum_size.x = width
	col.size_flags_vertical = SIZE_EXPAND_FILL
	return col

func _fill_diary() -> void:
	var row := UiKit.hbox(22)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var left := _column(410.0)
	row.add_child(left)
	left.add_child(UiKit.label("Diario", UiKit.H2 + 6, UiKit.BONE, UiKit.display()))
	left.add_child(UiKit.rule(UiKit.BRASS))
	var list := UiKit.vbox(2)
	left.add_child(UiKit.scroll(list))

	var frame := UiFrame.new(6.0, 0.6, false)
	frame.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(frame)
	_map = RegionMap.new()
	frame.add_child(_map)

	var right := _column(370.0)
	row.add_child(right)
	_detail_col = UiKit.vbox(10)
	right.add_child(UiKit.scroll(_detail_col))
	_actions = UiKit.vbox(8)
	right.add_child(_actions)

	var sections := groups()
	var shown: Array[StringName] = []
	for g in sections:
		if g.key == "terminadas":
			show_done = show_done or g.ids.has(selected)
		else:
			shown.append_array(g.ids)
	if not listed().has(selected):
		selected = shown[0] if not shown.is_empty() else &""
	var one := ButtonGroup.new()
	if shown.is_empty():
		list.add_child(U.empty("Nada pendiente."))
	for g in sections:
		if g.key == "terminadas":
			var fold := UiKit.button("%s %s (%d)" % ["▾" if show_done else "▸", g.title, g.ids.size()], func() -> void:
				show_done = not show_done
				if not show_done and g.ids.has(selected):
					selected = &""
				rebuild(), true)
			fold.name = "grupo_terminadas"
			list.add_child(fold)
			if not show_done:
				continue
		else:
			list.add_child(UiKit.title(g.title, UiKit.BODY + 2))
		for id: StringName in g.ids:
			list.add_child(_row(id, g.key, one))
	_map.quest_clicked.connect(func(id: StringName) -> void:
		if _rows.has(id):
			(_rows[id] as Button).grab_focus()
		select(id))
	_show(false)
	hint("Intro", "Seguirla")
	hint("Rueda  + −", "Acercar")
	hint("Arrastrar", "Mover")
	hint("C", "Centrar")

## Two-line entry: mark, name and what to do now. A button underneath takes the input.
func _row(id: StringName, group: String, one: ButtonGroup) -> Control:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	var box := PanelContainer.new()
	box.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	var b := Button.new()
	b.name = "m_" + id
	b.theme_type_variation = &"Flat"
	b.toggle_mode = true
	b.button_group = one
	b.button_pressed = id == selected
	b.focus_entered.connect(func() -> void:
		UiKit.sound(&"mover")
		select(id))
	b.pressed.connect(select.bind(id))
	b.gui_input.connect(func(e: InputEvent) -> void:
		var mb := e as InputEventMouseButton
		if (mb and mb.double_click and mb.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventKey and e.is_action_pressed(&"ui_accept")):
			_follow.call_deferred(id))
	box.add_child(b)
	_rows[id] = b

	var pad := MarginContainer.new()
	for side: String in ["left", "right"]:
		pad.add_theme_constant_override("margin_" + side, 6)
	for side: String in ["top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 8)
	var line := UiKit.hbox(12)
	var kind: StringName = {"entregar": &"entrega", "curso": &"mision", "esperan": &"ofrece"}.get(group, &"hecha")
	var icon := UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void:
		if kind == &"hecha":
			ci.draw_polyline([c + Vector2(-r, 0) * 0.6, c + Vector2(-r, r) * 0.2, c + Vector2(r, -r) * 0.6], UiKit.ASH, 2.5, true)
		else:
			UiGlyphs.mark(ci, kind, c, r * 0.6), 30.0)
	icon.size_flags_vertical = SIZE_SHRINK_BEGIN
	line.add_child(icon)
	var text := UiKit.vbox(0)
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.add_child(UiKit.wrap_label(q.display_name, UiKit.BODY, UiKit.ASH if group == "terminadas" else UiKit.BONE, 0.0, UiKit.bold()))
	var now := _now(id, group)
	if now != "":
		text.add_child(UiKit.wrap_label(now, UiKit.SMALL - 2, UiKit.ASH))
	var active := QuestService.active_quests()
	if not active.is_empty() and active[0] == id:
		text.add_child(UiKit.wrap_label("La estás siguiendo", UiKit.SMALL - 2, UiKit.BRASS.lightened(0.2), 0.0, UiKit.italic()))
	line.add_child(text)
	pad.add_child(line)
	for c: Control in [pad, line, icon, text]:
		c.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_child(pad)
	return box

## One line: what to do now.
func _now(id: StringName, group: String) -> String:
	match group:
		"curso":
			var step := QuestService.current_step(id)
			if step == null:
				return ""
			return _keys(step.text) + ("  %d/%d" % [QuestService.progress(id), step.count] if step.count > 1 else "")
		"entregar":
			if QuestService.state(id) == &"eleccion":
				return "Elegí tu recompensa"
			return "Entregale a %s" % QuestPlaces.objective(id).get("name", "quien te la dio")
		"esperan":
			var marks := RegionMap.marks_of(id)
			if marks.is_empty():
				return ""
			var near := _near(marks[0].pos)
			return marks[0].label + (" (%s)" % near if near != "" else "")
	return ""

## Name of the place a point belongs to, if any is close.
func _near(pos: Vector2) -> String:
	var best := 60.0
	var out := ""
	for p: Dictionary in _places.values():
		if p.poi and (p.pos as Vector2).distance_to(pos) < best:
			best = (p.pos as Vector2).distance_to(pos)
			out = p.name
	return out

## Why the map marks nothing for this quest; "" if it does mark it.
func map_note(id: StringName) -> String:
	if id == &"":
		return ""
	if QuestService.state(id) == &"completada" and not QuestService.can_start(id):
		return "Terminada"
	if RegionMap.marks_of(id).any(func(m: Dictionary) -> bool: return not m.later):
		return ""
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if not RegionDefinition.playable(q.region):
		return "Esa región llega en una próxima versión."
	var where: String = IN_REGION.get(q.region, "otra región")
	if is_instance_valid(World.current) and World.current.level_root and World.current.level_root.has_method(&"layout_map"):
		var step := QuestService.current_step(id)
		if step and step.marker == &"":
			return "No tiene un lugar fijo: podés hacerlo en cualquier parte."
		return "Está en %s. Salí de la cripta para verlo en el mapa." % where
	if q.region != &"" and q.region != GameSession.world.region:
		return "Está en %s. Viajá hasta ahí para verlo en el mapa." % where
	var step := QuestService.current_step(id)
	if step and step.marker == &"":
		return "No tiene un lugar fijo: podés hacerlo en cualquier parte."
	return "Todavía no se ve dónde. Recorré la zona."

func select(id: StringName) -> void:
	if id == selected:
		return
	selected = id
	if _rows.has(id):
		(_rows[id] as Button).button_pressed = true
	_show(true)

func _show(animate: bool) -> void:
	_map.caption = map_note(selected)
	if animate:
		_map.focus_quest(selected)
	else:
		# Recién abierto: sin viaje; se encuadra cuando el lienzo tiene tamaño.
		_map.focus = selected
		_map.refresh()
		_map.recenter()
	U.clear(_detail_col)
	U.clear(_actions)
	if selected == &"":
		_detail_col.add_child(UiKit.wrap_label("No tenés ningún encargo", UiKit.H3, UiKit.BONE, 0.0, UiKit.display()))
		_detail_col.add_child(UiKit.wrap_label("Acercate al tablón de Rescoldo y tomá un contrato, o hablá con la gente del pueblo.", UiKit.BODY, UiKit.ASH))
		return
	_detail(_detail_col, _actions, selected)

func _follow(id: StringName) -> void:
	if QuestService.state(id) in [&"activa", &"eleccion"] and QuestService.active_quests()[0] != id:
		track(id)

func _detail(col: VBoxContainer, actions: VBoxContainer, id: StringName) -> void:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	var state := QuestService.state(id)
	col.add_child(UiKit.wrap_label(q.display_name, UiKit.H2 if _board() else UiKit.H3 + 2, UiKit.BONE, 0.0, UiKit.display()))
	var meta := PackedStringArray()
	if q.region != &"":
		var region := Database.get_def(&"region", q.region) as RegionDefinition
		meta.append(region.display_name if region else String(q.region).capitalize())
	meta.append("nivel sugerido %d" % q.level)
	col.add_child(UiKit.wrap_label(", ".join(meta), UiKit.SMALL, UiKit.ASH))
	if not _board() and state == &"completada" and not QuestService.can_start(id):
		col.add_child(UiKit.wrap_label("Terminada", UiKit.BODY, UiKit.GOOD))
	var offer := not _board() and not q.repeatable and state == &""
	if offer:
		for m in RegionMap.marks_of(id):
			col.add_child(UiKit.wrap_label("%s (%s) para empezarla." % [m.label, UiKit.key_label(&"interactuar")], UiKit.BODY, UiGlyphs.QUEST_GOLD))
	col.add_child(UiKit.wrap_label(q.description, UiKit.BODY, UiKit.BONE, 0.0, UiKit.italic()))
	col.add_child(UiKit.rule())
	var current := int(GameSession.character.quests.get(id, {}).get(&"step", 0))
	if state == &"completada":
		current = q.steps.size()
	for i in q.steps.size():
		# Future steps stay unwritten.
		if state == &"" or i > current:
			break
		var s := q.steps[i]
		var now := i == current and state == &"activa"
		var count := ""
		if s.count > 1:
			count = "  %d/%d" % [QuestService.progress(id) if now else s.count, s.count]
		col.add_child(UiKit.wrap_label(("◇ " if now else "◆ ") + _keys(s.text) + count, UiKit.BODY, UiKit.BONE if now else UiKit.ASH))
		if now and s.count > 1:
			var bar := UiBar.new(UiKit.BRASS, Vector2(200, 12), 1.0)
			col.add_child(bar)
			bar.set_value(QuestService.progress(id), s.count)
		if now and s.hint != "":
			col.add_child(UiKit.wrap_label(_keys(s.hint), UiKit.SMALL, UiKit.BRASS))
		if now and s.type == &"choice":
			col.add_child(UiKit.wrap_label("Se decide hablando, y no se deshace.", UiKit.SMALL, UiKit.ASH))
			for o: Dictionary in s.options:
				actions.add_child(_wrapped(U.action("op_%s" % o.id, String(o.get("text", o.id)), _choose.bind(id, StringName(o.id), String(o.get("text", o.id))))))
	_choice_made(col, q)
	col.add_child(UiKit.title("Recompensa", UiKit.BODY + 2))
	col.add_child(UiKit.wrap_label(reward_text(QuestService.pay(q)), UiKit.SMALL + 1, UiKit.BONE))
	_reward_icons(col, QuestService.pay(q))
	if state == &"eleccion":
		actions.add_child(UiKit.wrap_label("Elegí una:", UiKit.BODY, UiKit.BRASS))
		for o: Dictionary in q.reward_choices:
			actions.add_child(_wrapped(U.action("premio_%s" % o.id, "%s (%s)" % [o.get("text", o.id), reward_text(o.get("rewards", {}))], func() -> void:
				QuestService.claim_reward(id, StringName(o.id))
				rebuild())))
	elif state == &"activa":
		var step := QuestService.current_step(id)
		if _board() and step and step.target == &"entrega_mineral":
			actions.add_child(U.action("entregar", "Entregar 30 de mineral", deliver_ore,
				"" if GameSession.resource(&"mineral") >= 30 else "Te falta mineral."))
		var tracked := QuestService.active_quests()[0] == id
		actions.add_child(_wrapped(U.action("seguir", "Siguiéndola" if tracked else "Seguir esta misión", track.bind(id), "Ya la estás siguiendo." if tracked else "")))
	elif (state == &"" and not offer) or (q.repeatable and _board() and QuestService.can_start(id)):
		var why := locked_reason(q)
		if why != "":
			col.add_child(UiKit.wrap_label(why, UiKit.BODY, UiKit.ASH))
		actions.add_child(_wrapped(U.action("aceptar", "Tomar el contrato", accept.bind(id), why)))

static func _wrapped(b: Button) -> Button:
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return b

func _first_focus() -> Control:
	if _rows.has(selected):
		return _rows[selected]
	return super()

## Only the board keeps the corner fracture: here it would cross the text.
func _backdrop() -> void:
	if _board():
		super()
		return
	var veil := ColorRect.new()
	veil.color = Color(UiKit.OBSIDIAN, 0.96)
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(veil)

func _choose(id: StringName, option: StringName, text: String) -> void:
	UiKit.confirm(self, "%s. No se puede deshacer." % text, "Elegir", func() -> void:
		QuestService.choose(id, option)
		rebuild())

func _choice_made(col: VBoxContainer, q: QuestDefinition) -> void:
	var picked := StringName(GameSession.character.decisions.get(q.id, &""))
	var prize := StringName(GameSession.character.decisions.get(StringName(q.id + ":recompensa"), &""))
	for s in q.steps:
		for o: Dictionary in s.options:
			if StringName(o.id) == picked:
				col.add_child(UiKit.wrap_label("Elegiste: %s" % o.get("text", picked), UiKit.SMALL + 1, UiKit.FRACTURE.lightened(0.35)))
	for o: Dictionary in q.reward_choices:
		if StringName(o.id) == prize:
			col.add_child(UiKit.wrap_label("Te quedaste con: %s" % o.get("text", prize), UiKit.SMALL + 1, UiKit.FRACTURE.lightened(0.35)))

static func _keys(text: String) -> String:
	for a: StringName in SettingsService.ACTIONS:
		text = text.replace("{%s}" % a, UiKit.key_label(a))
	return text

## Los objetos concretos del premio, dibujados.
static func _reward_icons(col: Container, r: Dictionary) -> void:
	var row := UiKit.hbox(8)
	for i: Variant in r.get("items", []):
		var d := Database.get_def(&"item", StringName(i)) as ItemDefinition
		if d:
			row.add_child(UiIcon.item(d, 64.0))
	if row.get_child_count() > 0:
		col.add_child(row)
	else:
		row.free()

static func reward_text(r: Dictionary) -> String:
	var parts := PackedStringArray()
	if r.has("xp"):
		parts.append("%d de experiencia" % int(r.xp))
	for id: Variant in r.get("resources", {}):
		parts.append("%d %s" % [int(r.resources[id]), U.res_name(StringName(id)).to_lower()])
	var pieces: int = r.get("items", []).count("conjunto")
	if pieces > 0:
		parts.append("una pieza de conjunto" if pieces == 1 else "%d piezas de conjunto" % pieces)
	for i: Variant in r.get("items", []):
		if String(i) == "conjunto":
			continue
		if String(i) == "abismo":
			parts.append("una pieza de tu conjunto de El Abismo")
			continue
		if String(i) == "abismo_entero":
			parts.append("todo lo que le falte a tu conjunto de El Abismo")
			continue
		var d := Database.get_def(&"item", StringName(i)) as ItemDefinition
		if d == null:
			d = Database.get_def(&"legendary", StringName(i)) as Def
		parts.append(d.display_name if d else String(i).capitalize())
	for i: Variant in r.get("runes", []):
		var d := Database.get_def(&"rune", StringName(i)) as RuneDefinition
		parts.append(d.display_name if d else "una runa")
	for f: Variant in r.get("reputation", {}):
		parts.append("%+d de reputación (%s)" % [int(r.reputation[f]), String(f).replace("_", " ")])
	if not r.get("recipes", []).is_empty():
		parts.append("una receta")
	return ", ".join(parts) if not parts.is_empty() else "Solo las gracias."
