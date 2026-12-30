extends UiScreen
## Inventory: the dressed character between 10 slots, 40-slot grid, detail panel with instant comparison.

const U := preload("res://src/ui/ui2.gd")
const EQUIP_LEFT: Array[StringName] = [&"cabeza", &"torso", &"manos", &"piernas", &"botas"]
const EQUIP_RIGHT: Array[StringName] = [&"amuleto", &"anillo_1", &"anillo_2", &"arma_principal", &"arma_secundaria"]
const ERRORS := {&"nivel": "Todavía no tenés el nivel para usarlo.", &"inventario_lleno": "No hay lugar en el inventario.",
	&"clase": "Tu clase no puede equipar este tipo de arma.",
	&"mitico_unico": "Solo podés llevar un objeto mítico.", &"restriccion": "Un objeto mítico bloquea esa ranura.",
	&"ranura_invalida": "No va en esa ranura.", &"no_usable": "No se puede usar ahora."}
const TYPES := [["", "Todo"], ["arma_principal", "Armas"], ["arma_secundaria", "Escudos"], ["cabeza", "Cabeza"], ["torso", "Torso"],
	["manos", "Manos"], ["piernas", "Piernas"], ["botas", "Botas"], ["amuleto", "Amuletos"], ["anillo", "Anillos"]]

var _rarity: StringName
var _type: StringName
var _search := ""
var _status: StringName
var _results: Label
var _sort := &"rareza"
var _selected := ""
var _detail: VBoxContainer
var _grid: GridContainer
var _equip: Control
var _figure: UiFigure
var _sheet: VBoxContainer
var _overview: VBoxContainer
var _level: StringName
var _mine := false
var _sets := false
const LEVELS := [[&"", "Todo nivel"], [&"ya", "Ya los uso"], [&"pronto", "En 5 niveles"], [&"lejos", "Más adelante"]]
const CASTERS := ["Arcano", "Mentalista", "Druida"]

## Antes que la interfaz: con un cartel de ayuda a la vista, Godot se queda con el primer Esc.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_unhandled_input(event)

func _init() -> void:
	title = "Inventario"

func _ready() -> void:
	# Se ordena solo al abrir, según la última preferencia.
	_sort = StringName(GameSession.flag(&"orden_inventario", "rareza"))
	InventoryService.sort_inventory(_sort)
	super()
	EventBus.inventory_changed.connect(_refresh)
	EventBus.equipment_changed.connect(_on_equipment)
	EventBus.resource_changed.connect(_on_resource)
	EventBus.look_changed.connect(_refresh)
	EventBus.level_up.connect(_level_changed)
	EventBus.attributes_changed.connect(_refresh)
	EventBus.talents_changed.connect(_refresh)

func _exit_tree() -> void:
	super()
	EventBus.inventory_changed.disconnect(_refresh)
	EventBus.equipment_changed.disconnect(_on_equipment)
	EventBus.resource_changed.disconnect(_on_resource)
	EventBus.look_changed.disconnect(_refresh)
	EventBus.level_up.disconnect(_level_changed)
	EventBus.attributes_changed.disconnect(_refresh)
	EventBus.talents_changed.disconnect(_refresh)

func _level_changed(_level: int) -> void:
	_refresh()

func _on_equipment(_s: StringName) -> void:
	_refresh()

func _on_resource(_i: StringName, _t: int, _d: int) -> void:
	_refresh()

var _pending := false
func _refresh() -> void:
	if not _pending:
		_pending = true
		(func() -> void:
			_pending = false
			var ask := get_node_or_null(^"Confirmar") # el mundo sigue: no borrar la pregunta que estás por responder
			if ask and not ask.is_queued_for_deletion():
				ask.tree_exited.connect(_refresh, CONNECT_ONE_SHOT)
			elif is_inside_tree():
				rebuild()).call_deferred()

func _fill() -> void:
	var c := GameSession.character
	var small := U.compact(self)
	var cell := 72.0 if small else 90.0
	var gear := 60.0 if small else 82.0
	var wide := 340.0 if small else 430.0
	var row := UiKit.hbox(16 if small else 32)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var left := UiKit.vbox(5)
	row.add_child(left)
	_equip = Control.new()
	_equip.custom_minimum_size = Vector2(wide, 358 if small else 482)
	left.add_child(_equip)
	_overview = UiKit.vbox(4)
	_overview.name = "estadisticas"
	var stats_scroll := UiKit.scroll(_overview)
	stats_scroll.custom_minimum_size.y = 108
	left.add_child(stats_scroll)
	var figure := UiFigure.new(Vector2(wide, 350 if small else 476)) # debajo de los casilleros: las armas no se recortan
	figure.name = "figura"
	figure.body.set_look(c.look)
	figure.dress(c.equipment)
	if c.hero_class != "":
		figure.set_stance(c.hero_class)
	_figure = figure
	_equip.add_child(figure)
	var look := UiKit.button("Aspecto", UiManager.open.bind(&"aspecto"))
	look.name = "aspecto"
	look.tooltip_text = "Cara, peinado, barba y color de pelo"
	look.position = Vector2((wide - 170.0) / 2.0, 306 if small else 428)
	look.custom_minimum_size = Vector2(170, 0)
	_equip.add_child(look)
	for side in 2:
		var list := EQUIP_LEFT if side == 0 else EQUIP_RIGHT
		for i in list.size():
			var slot_id := list[i]
			var s := UiSlot.new(gear)
			s.name = "eq_" + slot_id
			s.item = c.equipment.get(slot_id)
			s.empty_glyph = StringName(String(slot_id).trim_suffix("_1").trim_suffix("_2"))
			if slot_id == &"arma_principal":
				s.empty_glyph = &"espada"
			elif slot_id == &"arma_secundaria":
				s.empty_glyph = &"escudo"
			s.tooltip_text = UiKit.SLOT_NAMES[slot_id] if s.item == null else ""
			s.position = Vector2(side * (wide - gear - 12) + 6, 6 + i * (gear + (8 if small else 12)))
			s.size = s.custom_minimum_size
			if s.item:
				s.drag_id = {"uid": s.item.uid, "from": slot_id}
			s.accepts = func(d: Dictionary) -> bool:
				var it := InventoryService.find(d.uid)
				return d.from == &"inv" and it != null and InventoryService.can_equip(it, slot_id) == &""
			s.dropped = func(d: Dictionary) -> void: _equip_item(d.uid, slot_id)
			s.activated.connect(func() -> void:
				if s.item:
					_report(InventoryService.unequip(slot_id)))
			_wire(s)
			_equip.add_child(s)

	var mid := UiKit.vbox(14)
	row.add_child(mid)
	var filters: Container = U.flow(6) if small else UiKit.hbox(6)
	var rarities := [[&"", "Rareza"]]
	for r in Formulas.RARITIES:
		rarities.append([r, UiKit.RARITY_NAMES[r]])
	var types: Array = TYPES.map(func(t: Array) -> Array: return [StringName(t[0]), "Tipo" if t[0] == "" else t[1]])
	var drops: Array = [
		["filtro_rareza", rarities, _rarity, func(v: StringName) -> void: _rarity = v],
		["filtro_tipo", types, _type, func(v: StringName) -> void: _type = v],
		["filtro_nivel", LEVELS, _level, func(v: StringName) -> void: _level = v],
		["filtro_estado", [[&"", "Estado"], [&"fav", "Favoritos"], [&"usable", "Equipables"], [&"junk", "Basura"]], _status, func(v: StringName) -> void: _status = v]]
	for d: Array in drops:
		var store: Callable = d[3]
		var o := UiKit.choice(d[1], d[2], func(v: StringName) -> void:
			store.call(v)
			_fill_grid())
		o.name = d[0]
		o.clip_text = true
		o.custom_minimum_size.x = 108 if small else 122
		o.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.SMALL - 3))
		filters.add_child(o)
	for t: Array in [["filtro_clase", &"mano", _mine, "Solo lo que mi clase puede usar", func(on: bool) -> void: _mine = on],
			["filtro_conjunto", &"anillo", _sets, "Solo piezas de conjunto", func(on: bool) -> void: _sets = on]]:
		var b := UiKit.button("")
		b.name = t[0]
		b.toggle_mode = true
		b.button_pressed = t[2]
		b.tooltip_text = t[3]
		b.custom_minimum_size = Vector2(52, 48)
		var shape: StringName = &"manos" if t[1] == &"mano" else &"amuleto"
		b.draw.connect(func() -> void:
			UiGlyphs.stroke(b, UiGlyphs.ITEMS[shape], b.size / 2.0, 13.0, UiKit.BONE if b.button_pressed else UiKit.ASH, 2.0))
		var store: Callable = t[4]
		b.toggled.connect(func(on: bool) -> void:
			store.call(on)
			_fill_grid())
		filters.add_child(b)
	var search := LineEdit.new()
	search.name = "buscar"
	search.placeholder_text = "Buscar"
	search.tooltip_text = "Nombre, rareza o atributo"
	search.text = _search
	search.clear_button_enabled = true
	search.size_flags_horizontal = SIZE_EXPAND_FILL
	search.custom_minimum_size.x = 120 if small else 0
	search.text_changed.connect(func(t: String) -> void:
		_search = t
		_fill_grid())
	filters.add_child(search)
	mid.add_child(filters)
	_grid = GridContainer.new()
	_grid.columns = 6 if small else 8
	_grid.add_theme_constant_override(&"h_separation", 8)
	_grid.add_theme_constant_override(&"v_separation", 8)
	if small:
		mid.custom_minimum_size.x = 6 * cell + 5 * 8 + 30
		mid.add_child(UiKit.scroll(_grid))
	else:
		mid.add_child(_grid)
	var under: Container = U.flow(8) if small else UiKit.hbox(16)
	_results = UiKit.label("", UiKit.SMALL, UiKit.ASH)
	under.add_child(_results)
	under.add_child(UiKit.spacer())
	var so := UiKit.choice([[&"rareza", "Por rareza"], [&"tipo", "Por tipo"], [&"nivel", "Por nivel"], [&"nombre", "Por nombre"]], _sort,
		func(v: StringName) -> void:
			_sort = v
			GameSession.set_flag(&"orden_inventario", String(v))
			InventoryService.sort_inventory(v))
	so.name = "orden"
	under.add_child(so)
	var reset := UiKit.button("Limpiar", func() -> void:
		_search = ""
		_rarity = &""
		_type = &""
		_status = &""
		_level = &""
		_mine = false
		_sets = false
		_refresh())
	reset.tooltip_text = "Quitar todos los filtros"
	under.add_child(reset)
	var junk := c.inventory.filter(func(i: ItemInstance) -> bool: return i.junk and not i.favorite).size()
	var jb := UiKit.button("Desmontar basura (%d)" % junk, func() -> void:
		UiKit.confirm(self, "¿Desmontar los %d objetos marcados como basura? No se puede deshacer." % junk, "Desmontar", func() -> void:
			_yield_toast(InventoryService.dismantle_junk())))
	jb.name = "desmontar_basura"
	jb.disabled = junk == 0
	under.add_child(jb)
	mid.add_child(under)

	var panel := UiFrame.new(26.0, 0.0, false)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	_detail = UiKit.vbox(8)
	var side_col := UiKit.vbox(8)
	_sheet = UiKit.vbox(2)
	_sheet.name = "hoja"
	side_col.add_child(UiKit.button("Dónde conseguir objetos", _catalogue))
	side_col.add_child(_sheet)
	side_col.add_child(UiKit.rule(UiKit.BRASS))
	side_col.add_child(UiKit.scroll(_detail))
	panel.add_child(side_col)
	row.add_child(panel)

	body.add_child(_resources())
	_fill_grid()
	hint("Enter", "Equipar o quitar")
	hint("F", "Favorito")
	hint("X", "Basura")
	hint("Supr", "Desmontar")

func _resources() -> Control:
	var c := GameSession.character
	var row := UiKit.hbox(6)
	var ids: Array = [&"oro", &"madera", &"mineral", &"hierba", &"esencia", &"fragmento_runa"]
	for id: StringName in c.resources:
		if not ids.has(id) and int(c.resources[id]) > 0:
			ids.append(id)
	for id: StringName in ids:
		var tile := UiMaterial.new(id, int(c.resources.get(id, 0)))
		tile.focus_entered.connect(_show_material.bind(id))
		tile.mouse_entered.connect(_show_material.bind(id))
		tile.mouse_exited.connect(func() -> void: _show(_selected))
		row.add_child(tile)
	var flow := ScrollContainer.new()
	flow.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	flow.follow_focus = true
	flow.custom_minimum_size.y = 78 + UiKit.fs(19) + 14
	flow.add_child(row)
	var col := UiKit.vbox(6)
	col.add_child(UiKit.title("Materiales", UiKit.BODY + 2))
	col.add_child(flow)
	return col

func _show_material(id: StringName) -> void:
	if not is_instance_valid(_detail):
		return
	for ch in _detail.get_children():
		_detail.remove_child(ch)
		ch.queue_free()
	var c := GameSession.character
	_detail.add_child(UiKit.wrap_label(UiKit.RESOURCE_NAMES.get(id, String(id).capitalize()), UiKit.H3 + 4, UiMaterial.color_of(id), 0.0, UiKit.display()))
	_detail.add_child(UiKit.label("Tenés %d. No ocupa lugar." % int(c.resources.get(id, 0)), UiKit.BODY))
	_detail.add_child(UiKit.rule())
	for text in UiMaterial.about(id):
		if text != "":
			_detail.add_child(UiKit.wrap_label(text, UiKit.BODY, UiKit.ASH))
	var risk := int(c.unsecured.get(id, 0))
	if risk > 0:
		_detail.add_child(UiKit.wrap_label("%d en riesgo hasta que vuelvas de la expedición." % risk, UiKit.BODY, UiKit.BAD))

func _matches(it: ItemInstance) -> bool:
	var d := it.definition()
	if (_status == &"fav" and not it.favorite) or (_status == &"junk" and not it.junk):
		return false
	var mine := GameSession.character.level
	var need := it.required_level()
	if (_level == &"ya" and need > mine) or (_level == &"pronto" and (need <= mine or need > mine + 5)) or (_level == &"lejos" and need <= mine + 5):
		return false
	if _mine and (d == null or d.slot == &"" or InventoryService.can_equip(it, InventoryService.target_slot(it)) == &"clase"):
		return false
	if _sets and U.sets_of(it).is_empty():
		return false
	if _status == &"usable" and (d == null or InventoryService.can_equip(it, InventoryService.target_slot(it)) != &""):
		return false
	if _rarity != &"" and it.rarity != _rarity:
		return false
	if _type != &"" and (d == null or d.slot != _type):
		return false
	if _search == "":
		return true
	var text := it.display_name() + " " + String(UiKit.RARITY_NAMES.get(it.rarity, ""))
	for s: StringName in it.stat_totals():
		text += " " + UiKit.stat_name(s)
	var haystack := _plain(text)
	for word in _plain(_search).split(" ", false):
		if not haystack.contains(word):
			return false
	return true

static func _plain(value: String) -> String:
	return value.to_lower().replace("á", "a").replace("é", "e").replace("í", "i").replace("ó", "o").replace("ú", "u")

func _fill_grid() -> void:
	for ch in _grid.get_children():
		_grid.remove_child(ch)
		ch.queue_free()
	var list := GameSession.character.inventory.filter(_matches)
	_results.text = "%d visibles · %d libres" % [list.size(), CharacterState.INVENTORY_SIZE - GameSession.character.inventory.size()]
	for i in CharacterState.INVENTORY_SIZE:
		var s := UiSlot.new(72.0 if _grid.columns == 6 else 90.0)
		s.name = "inv_%d" % i
		s.item = list[i] if i < list.size() else null
		if s.item:
			var uid: String = s.item.uid
			s.drag_id = {"uid": uid, "from": &"inv"}
			s.recommended = recommended(s.item)
			s.activated.connect(_use_or_equip.bind(uid))
		s.accepts = func(d: Dictionary) -> bool: return d.from != &"inv"
		s.dropped = func(d: Dictionary) -> void: _report(InventoryService.unequip(d.from))
		_wire(s)
		_grid.add_child(s)
	if not list.any(func(it: ItemInstance) -> bool: return it.uid == _selected):
		_selected = list[0].uid if not list.is_empty() else ""
	_show(_selected)

## Mejora real: la clase lo puede usar y sube su daño (o lo que recibe baja) sin perder por el otro lado.
static func recommended(it: ItemInstance) -> bool:
	var c := GameSession.character
	var d := it.definition()
	if d == null or d.slot == &"" or c.equipment.values().has(it):
		return false
	if d.slot in [&"arma_principal", &"arma_secundaria"] and not SpellFactory.Kit.accepts(c.hero_class, d.category):
		return false
	var slot_id := InventoryService.target_slot(it)
	if InventoryService.can_equip(it, slot_id) != &"":
		return false
	var now := DamageSheet.now(c)
	var next := DamageSheet.wearing(c, it, slot_id)
	var key := "hechizo" if c.hero_class in CASTERS else "segundo"
	var gain: float = (next[key] - now[key]) / maxf(1.0, now[key])
	var guard: float = (now.recibido - next.recibido) / maxf(1.0, now.recibido)
	return gain + guard > 0.01

## La figura se prueba el objeto mientras lo mirás.
func _try_on(it: ItemInstance) -> void:
	if not is_instance_valid(_figure):
		return
	var worn := GameSession.character.equipment.duplicate()
	var d := it.definition() if it else null
	if d and d.slot != &"":
		var slot_id := InventoryService.target_slot(it)
		worn[slot_id] = it
		if d.two_handed:
			worn.erase(&"arma_secundaria")
	_figure.dress(worn)

func _wire(s: UiSlot) -> void:
	s.focus_entered.connect(func() -> void:
		_selected = s.item.uid if s.item else ""
		_show(_selected)
		_try_on(s.item))
	s.mouse_entered.connect(func() -> void:
		if s.item:
			_show(s.item.uid)
			_try_on(s.item))
	s.mouse_exited.connect(func() -> void:
		_show(_selected)
		_try_on(null))

func _first_focus() -> Control:
	for n: Node in _grid.get_children():
		if (n as UiSlot).item and (n as UiSlot).item.uid == _selected:
			return n as Control
	return _grid.get_child(0) as Control

## Daño y defensa reales, siempre arriba; con un objeto a la vista, cómo quedarían.
func _summary(now: Dictionary, preview: Dictionary) -> void:
	U.clear(_overview)
	var c := GameSession.character
	var role: String = c.hero_class
	var resource := String(SpellFactory.Kit.RESOURCES.get(role, "Maná"))
	var caption := "%s · Nivel %d" % [role if role != "" else "Personaje", c.level]
	_overview.add_child(UiKit.label(caption, 18, UiKit.BRASS, UiKit.bold()))
	_overview.add_child(UiKit.rule())
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 12)
	grid.add_theme_constant_override(&"v_separation", 3)
	_overview.add_child(grid)
	_metric(grid, "Vida máx.", &"vida_max", now, preview)
	_metric(grid, resource, &"mana_max", now, preview)
	_metric(grid, "Daño / golpe", &"golpe", now, preview)
	_metric(grid, "Daño / s", &"segundo", now, preview)
	_metric(grid, "Armadura", &"armadura", now, preview)
	_metric(grid, "Crítico", &"critico_prob", now, preview, "%")
	_metric(grid, "Vida / s", &"vida_regen", now, preview)
	if role == "Arcano" or role == "":
		_metric(grid, "Maná / s", &"mana_regen", now, preview, "%")
	else:
		_metric(grid, "Robo de vida", &"robo_vida", now, preview, "%")
	_metric(grid, "Resistencia", &"resistencia_max", now, preview)
	_metric(grid, "Resist. / s", &"resistencia_regen", now, preview)
	_overview.add_child(UiKit.wrap_label(String(SpellFactory.Kit.SOURCES.get(role, "")), 15, UiKit.ASH))
	if not is_same(now, preview):
		_overview.add_child(UiKit.wrap_label("Los cambios indican qué ganarías o perderías al equipar la pieza.", 15, UiKit.ASH))

func _metric(grid: GridContainer, caption: String, key: StringName, now: Dictionary, preview: Dictionary, suffix := "") -> void:
	var value := snappedf(float(now[key]), 0.01)
	var change := snappedf(float(preview[key]), 0.01) - value
	var cell := UiKit.vbox(0)
	cell.size_flags_horizontal = SIZE_EXPAND_FILL
	grid.add_child(cell)
	var line := UiKit.hbox(5)
	var label := UiKit.label(caption, 16, UiKit.ASH)
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.clip_text = true
	cell.add_child(label)
	cell.add_child(line)
	var amount := String.num(value, 2).trim_suffix(".0") + suffix
	line.add_child(UiKit.label(amount, 16, UiKit.BONE, UiKit.bold()))
	cell.tooltip_text = caption + " · " + amount
	if not is_zero_approx(change):
		var delta := ("+" if change > 0.0 else "") + String.num(change, 2).trim_suffix(".0")
		line.add_child(UiKit.label(delta, 15, UiKit.GOOD if change > 0 else UiKit.BAD))
		cell.tooltip_text += " → " + String.num(value + change, 2).trim_suffix(".0") + suffix

func _show_sheet(it: ItemInstance) -> void:
	if not is_instance_valid(_sheet):
		return
	U.clear(_sheet)
	var c := GameSession.character
	var now := DamageSheet.now(c)
	var next := now
	var d := it.definition() if it else null
	if d and d.slot != &"" and not c.equipment.values().has(it):
		next = DamageSheet.wearing(c, it, InventoryService.target_slot(it))
	_summary(now, next)
	for q: Array in [["Daño por golpe", now.golpe, next.golpe, false], ["Daño por segundo", now.segundo, next.segundo, false],
			["Daño de hechizo", now.hechizo, next.hechizo, false], ["Armadura", now.armadura, next.armadura, false],
			["Recibís por cada 100", now.recibido, next.recibido, true]]:
		_sheet.add_child(DiffBar.new(q[0], q[1], q[2], str(roundi(q[1])), str(roundi(q[2])), q[3]))

## Destello la primera vez que mirás un legendario, mítico o ancestral.
func _reveal(it: ItemInstance) -> void:
	if not (it.ancestral or it.rarity in [&"legendario", &"mitico"]) or not is_inside_tree():
		return
	var flag := StringName("visto_" + it.uid)
	if GameSession.flag(flag, false):
		return
	GameSession.set_flag(flag, true)
	var show := Reveal.new(it)
	show.name = "revelacion"
	add_child(show)
	UiKit.sound(&"equipar")

class Reveal:
	extends Control
	var item: ItemInstance
	var t := 0.0

	func _init(it: ItemInstance) -> void:
		item = it
		mouse_filter = MOUSE_FILTER_IGNORE
		process_mode = Node.PROCESS_MODE_ALWAYS
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
		if t > 2.4:
			queue_free()

	func _draw() -> void:
		var color: Color = UiKit.FRACTURE if item.ancestral else UiKit.RARITY.get(item.rarity, UiKit.BONE)
		var at := size / 2.0
		var fade := smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(1.7, 2.4, t))
		var grow := 1.0 - pow(1.0 - minf(t / 0.7, 1.0), 3.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(UiKit.OBSIDIAN, 0.78 * fade))
		for k in 24:
			var a := TAU * k / 24.0 + t * 0.35
			var length := (520.0 if k % 2 == 0 else 330.0) * grow
			draw_colored_polygon(PackedVector2Array([at, at + Vector2.from_angle(a - 0.045) * length, at + Vector2.from_angle(a + 0.045) * length]), Color(color, 0.17 * fade))
		for k in 3:
			draw_arc(at, (110.0 + k * 38.0) * grow, 0, TAU, 72, Color(color, (0.8 - k * 0.25) * fade), 3.0, true)
		UiGlyphs.item(self, item.definition(), at, 64.0 * grow, Color(color.lerp(UiKit.BONE, 0.5), fade))
		var f := UiKit.display()
		var kind := "Ancestral" if item.ancestral else String(UiKit.RARITY_NAMES[item.rarity])
		draw_string_outline(f, Vector2(0, at.y + 230), item.display_name(), HORIZONTAL_ALIGNMENT_CENTER, size.x, UiKit.fs(UiKit.H2), 10, Color(UiKit.OBSIDIAN, fade))
		draw_string(f, Vector2(0, at.y + 230), item.display_name(), HORIZONTAL_ALIGNMENT_CENTER, size.x, UiKit.fs(UiKit.H2), Color(color, fade))
		draw_string(f, Vector2(0, at.y - 190), kind, HORIZONTAL_ALIGNMENT_CENTER, size.x, UiKit.fs(UiKit.H3), Color(UiKit.BONE, fade))

## Barra de un atributo: lo que tenés, más el tramo verde que ganás o rojo que perdés.
class DiffBar:
	extends Control
	var title: String
	var before: float
	var after: float
	var texts: Array
	var lower_is_better: bool

	func _init(what: String, a: float, b: float, a_text: String, b_text: String, inverted := false) -> void:
		title = what
		before = a
		after = b
		texts = [a_text, b_text]
		lower_is_better = inverted
		custom_minimum_size = Vector2(200, UiKit.fs(UiKit.SMALL) + 12)
		mouse_filter = MOUSE_FILTER_IGNORE

	func better() -> bool:
		return after < before if lower_is_better else after > before

	func _draw() -> void:
		var px := UiKit.fs(UiKit.SMALL - 2)
		var changed: bool = texts[0] != texts[1]
		var color := UiKit.GOOD if better() else UiKit.BAD
		var value: String = "%s → %s" % texts if changed else texts[0]
		draw_string(UiKit.font(), Vector2(0, px), title, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.62, px, UiKit.BONE)
		draw_string(UiKit.bold(), Vector2(0, px), value, HORIZONTAL_ALIGNMENT_RIGHT, size.x, px, color if changed else UiKit.ASH)
		var y := size.y - 5.0
		var top := maxf(maxf(absf(before), absf(after)), 0.001)
		var a := size.x * absf(before) / top
		var b := size.x * absf(after) / top
		draw_rect(Rect2(0, y, size.x, 3), Color(UiKit.BRASS_DIM, 0.3))
		draw_rect(Rect2(0, y, minf(a, b), 3), UiKit.BRASS)
		if changed:
			draw_rect(Rect2(minf(a, b), y - 1, absf(b - a), 5), color)

func _show(uid: String) -> void:
	if not is_instance_valid(_detail):
		return
	for ch in _detail.get_children():
		_detail.remove_child(ch)
		ch.queue_free()
	var it := InventoryService.find(uid) if uid != "" else null
	_show_sheet(it)
	if it:
		_reveal(it)
	if it == null:
		if not GameSession.character.inventory.is_empty() and not GameSession.character.inventory.any(_matches):
			_detail.add_child(UiKit.wrap_label("Sin coincidencias. Probá otra búsqueda o usá Limpiar.", UiKit.BODY, UiKit.ASH))
			return
		_detail.add_child(UiKit.wrap_label("Elegí un objeto para ver sus atributos y compararlo con lo que llevás puesto.", UiKit.BODY, UiKit.ASH))
		return
	var d := it.definition()
	var color: Color = UiKit.RARITY.get(it.rarity, UiKit.BONE)
	var leg := it.legendary()
	_detail.add_child(UiKit.wrap_label(it.display_name(), UiKit.H3 + 4, color, 0.0, UiKit.display()))
	U.item_header(_detail, it)
	if it.favorite or it.junk:
		_detail.add_child(UiKit.label("Favorito" if it.favorite else "Marcado como basura", UiKit.SMALL, UiKit.BRASS if it.favorite else UiKit.BAD))
	_detail.add_child(UiKit.rule())
	for text in UiMaterial.origin_of(it.base_id, it.legendary_id):
		var from := UiKit.wrap_label(text, UiKit.SMALL, UiKit.BRASS)
		from.add_to_group(&"origen")
		_detail.add_child(from)
	_detail.add_child(UiKit.rule())
	var totals := it.stat_totals()
	for s: StringName in totals:
		_detail.add_child(_line(UiKit.class_stat_name(s), UiKit.stat_value(s, totals[s], true), UiKit.BONE))
	if leg:
		_detail.add_child(UiKit.wrap_label(leg.description if leg.description != "" else "Efecto legendario.", UiKit.BODY, color, 0.0, UiKit.italic()))
	elif d and d.description != "":
		_detail.add_child(UiKit.wrap_label(d.description, UiKit.SMALL, UiKit.ASH, 0.0, UiKit.italic()))
	if d and d.max_durability > 0:
		var broken := it.broken()
		_detail.add_child(_line("Durabilidad", "Roto" if broken else "%d / %d" % [it.durability, d.max_durability], UiKit.BAD if broken else UiKit.ASH))
	var worn := GameSession.character.equipment.values().has(it)
	if d and d.slot != &"" and not worn:
		_detail.add_child(UiKit.spacer(Vector2(1, 6)))
		var slot_id := InventoryService.target_slot(it)
		var current: ItemInstance = GameSession.character.equipment.get(slot_id)
		_detail.add_child(UiKit.title("Si lo equipás", UiKit.BODY + 2))
		_detail.add_child(UiKit.wrap_label("En lugar de %s" % current.display_name() if current else "La ranura está vacía", UiKit.SMALL, UiKit.ASH))
		var diff := InventoryService.compare(it)
		var stats := CharacterStats.build(GameSession.character)
		var changed := false
		for s: StringName in diff:
			if absf(diff[s]) > 0.001:
				changed = true
				var have := stats.get_stat(s)
				_detail.add_child(DiffBar.new(UiKit.class_stat_name(s), have, have + diff[s], UiKit.stat_value(s, have), UiKit.stat_value(s, have + diff[s])))
		if not changed:
			_detail.add_child(UiKit.label("Sin cambios en tus atributos.", UiKit.SMALL, UiKit.ASH))
		var err := InventoryService.can_equip(it, slot_id)
		if err != &"" and err != &"nivel": # el nivel ya está dicho arriba
			_detail.add_child(UiKit.wrap_label(ERRORS.get(err, "No se puede equipar."), UiKit.SMALL, UiKit.BAD))
	elif worn:
		_detail.add_child(UiKit.label("Lo tenés puesto.", UiKit.SMALL, UiKit.BRASS))
	for owner_set: CollectionDefinition in U.sets_of(it):
		_detail.add_child(UiKit.spacer(Vector2(1, 4)))
		U.set_block(_detail, owner_set)
		_detail.add_child(UiKit.spacer(Vector2(1, 4)))
	if not GameSession.character.inventory.has(it) and not worn:
		return
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override(&"h_separation", 10)
	actions.add_theme_constant_override(&"v_separation", 10)
	var main := "Quitar" if worn else ("Usar" if d and not d.use_effects.is_empty() else "Equipar")
	var mb := UiKit.button(main, func() -> void:
		if worn:
			for slot_id: StringName in GameSession.character.equipment:
				if GameSession.character.equipment[slot_id] == it:
					_report(InventoryService.unequip(slot_id))
					return
		else:
			_use_or_equip(it.uid))
	mb.name = "accion"
	mb.disabled = not worn and d != null and d.slot == &"" and d.use_effects.is_empty()
	var fav := UiKit.button("Quitar favorito" if it.favorite else "Favorito", func() -> void: InventoryService.set_favorite(it.uid, not it.favorite))
	fav.name = "favorito"
	actions.add_child(mb)
	actions.add_child(fav)
	if not worn:
		var jk := UiKit.button("No es basura" if it.junk else "Basura", func() -> void: InventoryService.set_junk(it.uid, not it.junk))
		jk.name = "basura"
		jk.disabled = it.favorite
		var dm := UiKit.button("Desmontar", func() -> void: _ask_dismantle(it.uid))
		dm.name = "desmontar"
		dm.disabled = it.favorite or d == null or d.slot == &""
		actions.add_child(jk)
		actions.add_child(dm)
	_detail.add_child(UiKit.spacer(Vector2(1, 8)))
	_detail.add_child(actions)
	if _drinkable(it) and not worn:
		_detail.add_child(UiKit.label("Llevarlo a mano en la tecla", UiKit.SMALL, UiKit.ASH))
		var keys := UiKit.hbox(10)
		for i in 3:
			var kb := UiKit.button(UiKit.key_label(StringName("consumible_%d" % (i + 1))), func() -> void: InventoryService.set_quick(i, it.base_id))
			kb.name = "a_mano_%d" % (i + 1)
			kb.toggle_mode = true
			kb.button_pressed = GameSession.character.consumables[i] == it.base_id
			keys.add_child(kb)
		_detail.add_child(keys)

func _drinkable(it: ItemInstance) -> bool:
	return it.definition() != null and not it.definition().use_effects.is_empty()

func _line(what: String, value: String, color: Color) -> Control:
	var row := UiKit.hbox(12)
	row.add_child(UiKit.wrap_label(what, UiKit.SMALL + 1, UiKit.BONE))
	var v := UiKit.label(value, UiKit.SMALL + 1, color, UiKit.bold())
	v.size_flags_vertical = SIZE_SHRINK_BEGIN
	row.add_child(v)
	return row

func _use_or_equip(uid: String) -> void:
	var it := InventoryService.find(uid)
	if it == null:
		return
	var d := it.definition()
	if d and d.slot == &"" and not d.use_effects.is_empty():
		_report(InventoryService.use(uid))
	else:
		_equip_item(uid, &"")

func _equip_item(uid: String, slot_id: StringName) -> void:
	var err := InventoryService.equip(uid, slot_id)
	if err == &"nivel":
		UiKit.sound(&"error")
		EventBus.toast.emit(U.level_text(InventoryService.find(uid)) + ".", &"mal")
		return
	_report(err)
	if err == &"":
		UiKit.sound(&"equipar")

func _report(err: StringName) -> void:
	if err != &"" and err != &"no_equipable" and err != &"no_existe":
		UiKit.sound(&"error")
		EventBus.toast.emit(ERRORS.get(err, "No se puede."), &"mal")

func _ask_dismantle(uid: String) -> void:
	var it := InventoryService.find(uid)
	if it == null or it.favorite or not GameSession.character.inventory.has(it) or it.definition().slot == &"":
		UiKit.sound(&"error")
		return
	if it.rarity in [&"comun", &"magico"]:
		_yield_toast(InventoryService.dismantle(uid))
	else:
		UiKit.confirm(self, "¿Desmontar %s? No se puede deshacer." % it.display_name(), "Desmontar", func() -> void:
			_yield_toast(InventoryService.dismantle(uid)))

func _yield_toast(y: Dictionary) -> void:
	if y.is_empty():
		return
	var parts := PackedStringArray()
	for id: StringName in y:
		parts.append("%d %s" % [y[id], String(UiKit.RESOURCE_NAMES.get(id, id)).to_lower()])
	EventBus.toast.emit("Desmontaste: " + ", ".join(parts), &"botin")

func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if not k.pressed or k.echo or _selected == "":
		return
	var it := InventoryService.find(_selected)
	if it == null:
		return
	if _drinkable(it):
		for i in 3:
			if event.is_action_pressed(StringName("consumible_%d" % (i + 1))):
				InventoryService.set_quick(i, it.base_id)
				get_viewport().set_input_as_handled()
				return
	match k.physical_keycode if k.physical_keycode else k.keycode:
		KEY_F: InventoryService.set_favorite(_selected, not it.favorite)
		KEY_X: InventoryService.set_junk(_selected, not it.junk)
		KEY_DELETE: _ask_dismantle(_selected)
		_: return
	get_viewport().set_input_as_handled()

func _catalogue() -> void:
	for ch in _detail.get_children():
		_detail.remove_child(ch)
		ch.queue_free()
	var search_box := LineEdit.new()
	search_box.placeholder_text = "Buscar objeto, zona, jefe o comerciante"
	_detail.add_child(search_box)
	var list := UiKit.vbox(6)
	_detail.add_child(list)
	var records: Array[Dictionary] = []
	for kind: StringName in [&"item", &"legendary"]:
		for d: Def in Database.all(kind):
			var sources := UiMaterial.all_sources(d)
			var title_text := d.display_name
			if d is LegendaryDefinition:
				title_text += " · " + ("Mítico" if d.mythic else "Legendario")
			records.append({"title":title_text,"sources":sources,"query":_plain(title_text+" "+sources)})
	records.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.title < b.title)
	var pager := UiKit.hbox(6)
	var prev := UiKit.button("Anterior")
	var next := UiKit.button("Siguiente")
	var count := UiKit.label("",UiKit.SMALL)
	pager.add_child(prev)
	pager.add_child(count)
	pager.add_child(next)
	_detail.add_child(pager)
	_detail.move_child(pager,1)
	var page := {"start":0}
	var render := func(query: String) -> void:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
		var needle := _plain(query.strip_edges())
		var matches := 0
		for record in records:
			if not needle.is_empty() and not String(record.query).contains(needle):
				continue
			matches += 1
			if matches > page.start and matches <= page.start + 24:
				list.add_child(UiKit.wrap_label(record.title, UiKit.BODY, UiKit.BRASS))
				list.add_child(UiKit.wrap_label(record.sources, UiKit.SMALL, UiKit.BONE))
				list.add_child(UiKit.rule())
		if matches == 0:
			list.add_child(UiKit.label("Sin coincidencias",UiKit.SMALL))
		count.text = "%d / %d" % [mini(matches,page.start+24),matches]
		prev.disabled = page.start == 0
		next.disabled = page.start+24 >= matches
	search_box.text_changed.connect(func(query: String) -> void:
		page.start = 0
		render.call(query))
	prev.pressed.connect(func() -> void:
		page.start -= 24
		render.call(search_box.text))
	next.pressed.connect(func() -> void:
		page.start += 24
		render.call(search_box.text))
	render.call("")
	search_box.grab_focus()
