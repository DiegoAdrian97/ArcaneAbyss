extends UiScreen
## Quest diary: every quest grouped on the left, a big map that marks the chosen one, its detail on the right.
## With data.tablon it is the notice board: contracts only, no map.

const U := preload("res://src/ui/ui2.gd")
const UiMap := preload("res://src/ui/mapa.gd")
const IN_REGION := {&"valle": "el Valle de Ceniza", &"ciudad": "la Ciudad de las Agujas", &"marjal": "el Marjal de los Ecos",
	&"cordillera": "la Cordillera de Cristal", &"abismo": "el Abismo"}

var selected: StringName
var show_done := false
var chronicles := false
const JOBS := ["La tinta delatora · Investigación", "Un sello para tres · Decisión", "Última línea · Defensa", "Carga frágil · Escolta", "Manos ligeras · Persecución", "Garras de bronce · Cacería", "Silenciar el eco · Exterminio", "La ciudad sepultada · Exploración", "El último maestro · Clase", "Sin tregua · Nivel 100"]

func _choose_job(id: int) -> void:
	GameSession.set_flag(&"encargo", id)
	GameSession.set_flag(&"bajas_eco", 0)
	rebuild()

func _title(title: String) -> void:
	GameSession.set_flag(&"titulo_leyenda", title)
	rebuild()

func _cases() -> void:
	var col := UiKit.vbox(8)
	body.add_child(UiKit.scroll(col))
	col.add_child(UiKit.button("Volver al diario", func() -> void:
		chronicles = false
		rebuild()))
	var f := GameSession.world.flags
	var fame := int(GameSession.character.stats_log.get("renombre", 0))
	col.add_child(UiKit.wrap_label("Renombre %d · %d/10000   |   Liga %+d · Orden %+d · Círculo %+d" % [floori(fame / 10000.0), fame % 10000, f.get("trato_Liga",0), f.get("trato_Orden",0), f.get("trato_Círculo",0)], UiKit.SMALL))
	if fame >= 10000:
		col.add_child(UiKit.label("Título · " + String(f.get("titulo_leyenda", "Sin título")), UiKit.H3))
		var titles := ["Caminante del umbral", "Voz del eclipse", "Leyenda de las Agujas", "Corona del vacío"]
		for i in titles.size():
			if fame >= (i+1)*10000:
				col.add_child(UiKit.button(titles[i], _title.bind(titles[i])))
	var job := int(f.get("encargo", -1))
	if job < 0:
		col.add_child(UiKit.wrap_label("Elegí un encargo. Salí a terreno abierto a pie para iniciarlo. Alejarte o cambiar de mapa reinicia el encuentro.", UiKit.SMALL))
		for i in JOBS.size():
			if i == 9 and GameSession.character.level < 100:
				continue
			if i in [0,1,7,8] and f.get("hecho_%d" % i, false):
				continue
			if int(f.get("encargo_dia_%d" % i, -1)) == GameSession.world.day: # uno por día
				continue
			col.add_child(UiKit.button(JOBS[i], _choose_job.bind(i)))
		return
	col.add_child(UiKit.label(JOBS[job], UiKit.H2))
	if job == 0:
		var clues := ["El cadáver del escribano tiene tinta azul en la palma.", "La escribana usa tinta negra. El tintorero perdió su guante azul.", "En el puño del guante hay sangre y el sello del tintorero."]
		for i in clues.size():
			var evidence := UiKit.wrap_label(clues[i], UiKit.SMALL)
			evidence.visible = false
			col.add_child(UiKit.button("Inspeccionar " + ["la víctima","el taller","el guante"][i], evidence.show))
			col.add_child(evidence)
		for suspect in ["la escribana", "el tintorero"]:
			col.add_child(UiKit.button("Acusar a " + suspect, _resolve.bind(suspect)))
	elif job == 1:
		col.add_child(UiKit.wrap_label("Cedé el sello de aduanas. Los mercaderes aliados rebajan 8 %, sus rivales suben 4 %. La decisión es permanente.", UiKit.SMALL))
		for faction in ["Liga","Orden","Círculo"]:
			col.add_child(UiKit.button(faction, _resolve.bind(faction)))
	elif job == 6:
		col.add_child(UiKit.label("Espectros eliminados %d/20 · Cualquier región" % f.get("bajas_eco",0), UiKit.H3))
	else:
		col.add_child(UiKit.wrap_label("Buscá un claro fuera de la ciudad. Seguí las indicaciones en pantalla. " + ("Derrotá al maestro para potenciar la tercera técnica de tu combo." if job == 8 else ""), UiKit.SMALL))
	col.add_child(UiKit.button("Abandonar encargo", _choose_job.bind(-1)))

func _resolve(answer: String) -> void:
	if answer == "la escribana":
		EventBus.toast.emit("La tinta no coincide. Revisá el guante.", &"mal")
		return
	if answer != "el tintorero":
		GameSession.set_flag(&"pacto", answer)
		for bloc in ["Liga","Orden","Círculo"]:
			GameSession.set_flag(StringName("trato_" + bloc), 8 if bloc == answer else -4)
	GameSession.set_flag(StringName("hecho_%d" % int(GameSession.flag(&"encargo"))), true)
	GameSession.add_resource(&"oro", 50)
	_choose_job(-1)
## Secciones por tipo, en orden de lectura, con su ícono (trazos en un cuadro de -10 a 10).
const KINDS := [[&"historia", "Historia"], [&"clase", "Clase"], [&"encargo", "Encargos"], [&"caceria", "Cacerías"], [&"mundo", "Mundo"]]
const KIND_ICONS := {
	&"historia": [[0,-6, -4,-8, -9,-7, -9,7, -4,6, 0,8, 4,6, 9,7, 9,-7, 4,-8, 0,-6, 0,8]],
	&"clase": [[0,-10, 2,-7, 2,3, -2,3, -2,-7, 0,-10], [-6,3, 6,3], [0,3, 0,9]],
	&"encargo": [[-9,-6, 9,-6, 9,7, -9,7, -9,-6], [-9,-6, 0,2, 9,-6]],
	&"caceria": [[-8,-9, -3,-1, -2,8, 1,-2, -8,-9], [8,-9, 3,-1, 2,8, -1,-2, 8,-9]],
	&"mundo": [[0,-10, 3,-3, 10,0, 3,3, 0,10, -3,3, -10,0, -3,-3, 0,-10], [0,-3, 3,0, 0,3, -3,0, 0,-3]],
}
var map_open := false
var _map: RegionMap
var _map_frame: Control
var _detail_scroll: Control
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

static func kind_of(q: QuestDefinition) -> StringName:
	var id := String(q.id)
	if q.repeatable:
		return &"caceria"
	if id.begins_with("clase_") or id.begins_with("prueba_"):
		return &"clase"
	# Las aventuras sueltas del mundo: e*, v10 en adelante y a20 en adelante.
	var n := id.get_slice("_", 0).substr(1).to_int()
	if id.begins_with("e") or (id.begins_with("v") and n >= 10) or (id.begins_with("a") and n >= 20):
		return &"mundo"
	return &"historia" if q.main else &"encargo"

## Lo pendiente agrupado por tipo; las terminadas van aparte, plegadas.
func by_kind() -> Array[Dictionary]:
	var pending: Array[StringName] = []
	for g in groups():
		if g.key != "terminadas":
			pending.append_array(g.ids)
	var out: Array[Dictionary] = []
	for k: Array in KINDS:
		var ids := pending.filter(func(id: StringName) -> bool: return kind_of(Database.get_def(&"quest", id)) == k[0])
		if not ids.is_empty():
			out.append({"key": k[0], "title": k[1], "ids": ids})
	for g in groups():
		if g.key == "terminadas":
			out.append(g)
	return out

## "entregar", "curso", "esperan" o "terminadas".
func _status(id: StringName) -> String:
	for g in groups():
		if (g.ids as Array).has(id):
			return g.key
	return ""

## Quests in the order shown. Board: taken and offered contracts, then finished, then locked.
func listed() -> Array[StringName]:
	var out: Array[StringName] = []
	if not _board():
		for g in by_kind():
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
	var step := QuestService.current_step(&"contrato_mineral")
	if not _board() or step == null or step.target != &"entrega_mineral" or GameSession.resource(&"mineral") < 30:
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
	elif chronicles:
		_cases()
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
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var left := _column(450.0)
	row.add_child(left)
	left.add_child(UiKit.button("Crónicas y encargos", func() -> void:
		chronicles = true
		rebuild()))
	left.add_child(UiKit.label("Diario", UiKit.H2 + 6, UiKit.BONE, UiKit.display()))
	left.add_child(UiKit.rule(UiKit.BRASS))
	var list := UiKit.vbox(2)
	left.add_child(UiKit.scroll(list))

	var right := _column(0.0)
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(right)
	_detail_col = UiKit.vbox(12)
	_detail_scroll = UiKit.scroll(_detail_col)
	right.add_child(_detail_scroll)
	_map_frame = UiFrame.new(6.0, 0.6, false)
	_map_frame.size_flags_vertical = SIZE_EXPAND_FILL
	right.add_child(_map_frame)
	_map = RegionMap.new()
	_map_frame.add_child(_map)
	_actions = UiKit.vbox(8)
	_actions.custom_minimum_size.x = 460
	_actions.size_flags_horizontal = SIZE_SHRINK_BEGIN
	right.add_child(_actions)

	var sections := by_kind()
	var shown: Array[StringName] = []
	for g in sections:
		if str(g.key) == "terminadas":
			show_done = show_done or g.ids.has(selected)
		else:
			shown.append_array(g.ids)
	if not listed().has(selected):
		selected = shown[0] if not shown.is_empty() else &""
	var one := ButtonGroup.new()
	if shown.is_empty():
		list.add_child(U.empty("Nada pendiente."))
	for g in sections:
		if str(g.key) == "terminadas":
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
			list.add_child(UiKit.rule())
		for id: StringName in g.ids:
			list.add_child(_row(id, _status(id), one))
	_map.quest_clicked.connect(func(id: StringName) -> void:
		if _rows.has(id):
			(_rows[id] as Button).grab_focus()
		select(id))
	_show(false)
	hint("Intro", "Seguirla")

## El mapa ocupa el lugar del detalle hasta que lo cerrás.
func show_map(on: bool) -> void:
	map_open = on
	_show(false)
	var target := _actions.find_child("ver_mapa", true, false) as Button
	if target:
		target.grab_focus.call_deferred()
	if on:
		_map.recenter.call_deferred()

## Ícono del tipo, nombre, nivel y distancia. A button underneath takes the input.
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
	var done := group == "terminadas"
	var kind := kind_of(q)
	var icon := UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void:
		UiGlyphs.stroke(ci, KIND_ICONS[kind], c, r * 0.75, UiKit.ASH if done else UiKit.BRASS.lightened(0.2), 2.0), 32.0)
	icon.size_flags_vertical = SIZE_SHRINK_BEGIN
	line.add_child(icon)
	var text := UiKit.vbox(0)
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.add_child(UiKit.wrap_label(q.display_name, UiKit.BODY, UiKit.ASH if done else UiKit.BONE, 0.0, UiKit.bold()))
	var meta := PackedStringArray(["Nivel %d" % q.level])
	var meters := distance(id)
	if meters >= 0:
		meta.append("a %d m" % meters)
	var step := QuestService.current_step(id)
	if step and step.count > 1:
		meta.append("%d/%d" % [QuestService.progress(id), step.count])
	if group == "entregar":
		meta.append("para entregar")
	elif group == "esperan":
		meta.append("te esperan")
	text.add_child(UiKit.wrap_label(", ".join(meta), UiKit.SMALL - 2,
		UiGlyphs.QUEST_GOLD if group in ["entregar", "esperan"] else UiKit.ASH))
	var active := QuestService.active_quests()
	if not active.is_empty() and active[0] == id:
		text.add_child(UiKit.wrap_label("La estás siguiendo", UiKit.SMALL - 2, UiKit.BRASS.lightened(0.2), 0.0, UiKit.italic()))
	line.add_child(text)
	pad.add_child(line)
	for c: Control in [pad, line, icon, text]:
		c.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_child(pad)
	return box

## Metros hasta el objetivo (o hasta quien la ofrece); -1 si no está en este nivel.
func distance(id: StringName) -> int:
	var p := GameSession.player
	if not is_instance_valid(p) or QuestService.state(id) == &"completada":
		return -1
	var place := QuestPlaces.objective(id)
	if QuestService.state(id) == &"":
		var q := Database.get_def(&"quest", id) as QuestDefinition
		place = QuestPlaces.find(q.giver)
	if place.is_empty() or not is_instance_valid(place.node):
		return -1
	return roundi(p.global_position.distance_to((place.node as Node3D).global_position))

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
	_detail_scroll.visible = not map_open
	_map_frame.visible = map_open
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
	var toggle := U.action("ver_mapa", "Volver al detalle" if map_open else "Ver en el mapa", show_map.bind(not map_open))
	_actions.add_child(_wrapped(toggle))

func _follow(id: StringName) -> void:
	if QuestService.state(id) in [&"activa", &"eleccion"] and QuestService.active_quests()[0] != id:
		track(id)

func _detail(col: VBoxContainer, actions: VBoxContainer, id: StringName) -> void:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	var state := QuestService.state(id)
	col.add_child(UiKit.wrap_label(q.display_name, UiKit.H2, UiKit.BONE, 0.0, UiKit.display()))
	var meta := PackedStringArray()
	for k: Array in KINDS:
		if k[0] == kind_of(q):
			meta.append(k[1])
	if q.region != &"":
		var region := Database.get_def(&"region", q.region) as RegionDefinition
		meta.append(region.display_name if region else String(q.region).capitalize())
	meta.append("nivel sugerido %d" % q.level)
	col.add_child(UiKit.wrap_label(", ".join(meta), UiKit.SMALL, UiKit.ASH))
	if not _board() and state == &"completada" and not QuestService.can_start(id):
		col.add_child(UiKit.wrap_label("Terminada", UiKit.BODY, UiKit.GOOD))
	col.add_child(UiKit.wrap_label(q.description, UiKit.BODY, UiKit.BONE, 0.0, UiKit.italic()))
	var offer := not _board() and not q.repeatable and state == &""
	var step := QuestService.current_step(id)
	var now := PanelContainer.new()
	now.add_theme_stylebox_override(&"panel", UiInkBox.make(Color(UiKit.SLATE_HI, 0.9), UiGlyphs.QUEST_GOLD, 22.0, 22.0))
	var focus := UiKit.vbox(8)
	now.add_child(focus)
	if offer:
		for m in RegionMap.marks_of(id):
			focus.add_child(UiKit.wrap_label("%s (%s) para empezarla." % [m.label, UiKit.key_label(&"interactuar")], UiKit.H3, UiGlyphs.QUEST_GOLD))
	elif state == &"eleccion":
		focus.add_child(UiKit.wrap_label("Elegí tu recompensa acá abajo.", UiKit.H3, UiGlyphs.QUEST_GOLD))
	elif step:
		var count := "  %d/%d" % [QuestService.progress(id), step.count] if step.count > 1 else ""
		focus.add_child(UiKit.wrap_label(_keys(step.text) + count, UiKit.H3, UiKit.BONE, 0.0, UiKit.bold()))
		if step.count > 1:
			var bar := UiBar.new(UiKit.BRASS, Vector2(200, 12), 1.0)
			focus.add_child(bar)
			bar.set_value(QuestService.progress(id), step.count)
		if step.hint != "":
			focus.add_child(UiKit.wrap_label(_keys(step.hint), UiKit.SMALL, UiKit.BRASS.lightened(0.25)))
		if step.type == &"choice":
			focus.add_child(UiKit.wrap_label("Se decide hablando, y no se deshace.", UiKit.SMALL, UiKit.ASH))
			for o: Dictionary in step.options:
				actions.add_child(_wrapped(U.action("op_%s" % o.id, String(o.get("text", o.id)), _choose.bind(id, StringName(o.id), String(o.get("text", o.id))))))
	if focus.get_child_count() > 0:
		col.add_child(now)
	else:
		now.free()
	# Solo lo ya hecho, tachado; los pasos que faltan no se escriben.
	var current := int(GameSession.character.quests.get(id, {}).get(&"step", 0))
	if state == &"completada" or state == &"eleccion":
		current = q.steps.size()
	for i in mini(current if state != &"" else 0, q.steps.size()):
		var s := q.steps[i]
		var l := UiKit.wrap_label(_keys(s.text) + ("  %d/%d" % [s.count, s.count] if s.count > 1 else ""), UiKit.BODY, UiKit.ASH)
		l.draw.connect(_strike.bind(l))
		col.add_child(l)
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
		if _board() and step and step.target == &"entrega_mineral":
			actions.add_child(U.action("entregar", "Entregar 30 de mineral", deliver_ore,
				"" if GameSession.resource(&"mineral") >= 30 else "Te falta mineral."))
		var tracked := QuestService.active_quests()[0] == id
		actions.add_child(_wrapped(U.action("seguir", "Siguiéndola" if tracked else "Seguir", track.bind(id), "Ya la estás siguiendo." if tracked else "")))
	elif (state == &"" and not offer) or (q.repeatable and _board() and QuestService.can_start(id)):
		var why := locked_reason(q)
		if why != "":
			col.add_child(UiKit.wrap_label(why, UiKit.BODY, UiKit.ASH))
		actions.add_child(_wrapped(U.action("aceptar", "Tomar el contrato", accept.bind(id), why)))

static func _strike(l: Label) -> void:
	var f := l.get_theme_font(&"font")
	var full := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size(&"font_size")).x
	for i in l.get_line_count():
		var y := l.get_line_height() * (i + 0.55)
		l.draw_line(Vector2(0, y), Vector2(minf(l.size.x, full), y), Color(UiKit.BRASS, 0.8), 1.5)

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
	if r.has("xp"):
		row.add_child(UiIcon.new(func(ci: CanvasItem, c: Vector2, rad: float) -> void:
			UiGlyphs.stroke(ci, KIND_ICONS[&"mundo"], c, rad * 0.6, UiKit.MANA.lightened(0.4), 2.5), 48.0))
	for res: Variant in r.get("resources", {}):
		var key := StringName(res)
		var glyph: Array = UiGlyphs.MATERIALS.get(key, UiGlyphs.MATERIALS[&"fragmento"])
		row.add_child(UiIcon.new(func(ci: CanvasItem, c: Vector2, rad: float) -> void:
			UiGlyphs.stroke(ci, glyph, c, rad * 0.6, UiKit.ELEMENT.get(StringName(String(key).trim_prefix("fragmento_")), UiKit.BRASS.lightened(0.3)), 2.0), 48.0))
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
	for i: Variant in r.get("items", []):
		if StringName(i) in LootService.GIFTS:
			parts.append("equipo raro o pieza de conjunto (25 % desde nivel 4)")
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
