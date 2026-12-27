extends UiScreen
## Inventory: the dressed character between 10 slots, 40-slot grid, detail panel with instant comparison.

const U := preload("res://src/ui/ui2.gd")
const EQUIP_LEFT: Array[StringName] = [&"cabeza", &"torso", &"manos", &"piernas", &"botas"]
const EQUIP_RIGHT: Array[StringName] = [&"amuleto", &"anillo_1", &"anillo_2", &"arma_principal", &"arma_secundaria"]
const ERRORS := {&"nivel": "Todavía no tenés el nivel para usarlo.", &"inventario_lleno": "No hay lugar en el inventario.",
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

func _init() -> void:
	title = "Inventario"

func _ready() -> void:
	super()
	EventBus.inventory_changed.connect(_refresh)
	EventBus.equipment_changed.connect(_on_equipment)
	EventBus.resource_changed.connect(_on_resource)
	EventBus.look_changed.connect(_refresh)

func _exit_tree() -> void:
	super()
	EventBus.inventory_changed.disconnect(_refresh)
	EventBus.equipment_changed.disconnect(_on_equipment)
	EventBus.resource_changed.disconnect(_on_resource)
	EventBus.look_changed.disconnect(_refresh)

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
	var row := UiKit.hbox(32)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	_equip = Control.new()
	_equip.custom_minimum_size = Vector2(430, 660)
	row.add_child(_equip)
	var figure := UiFigure.new(Vector2(430, 640)) # debajo de los casilleros: las armas no se recortan
	figure.name = "figura"
	figure.body.set_look(c.look)
	figure.dress(c.equipment)
	_equip.add_child(figure)
	var look := UiKit.button("Aspecto", UiManager.open.bind(&"aspecto"))
	look.name = "aspecto"
	look.tooltip_text = "Cara, peinado, barba y color de pelo"
	look.position = Vector2(130, 604)
	look.custom_minimum_size = Vector2(170, 0)
	_equip.add_child(look)
	for side in 2:
		var list := EQUIP_LEFT if side == 0 else EQUIP_RIGHT
		for i in list.size():
			var slot_id := list[i]
			var s := UiSlot.new(100.0)
			s.name = "eq_" + slot_id
			s.item = c.equipment.get(slot_id)
			s.empty_glyph = StringName(String(slot_id).trim_suffix("_1").trim_suffix("_2"))
			if slot_id == &"arma_principal":
				s.empty_glyph = &"espada"
			elif slot_id == &"arma_secundaria":
				s.empty_glyph = &"escudo"
			s.tooltip_text = UiKit.SLOT_NAMES[slot_id] if s.item == null else ""
			s.position = Vector2(side * 318 + 6, 12 + i * 122 + (0 if side == 0 else 0))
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
	var filters := UiKit.hbox(12)
	var rarities := [[&"", "Toda rareza"]]
	for r in Formulas.RARITIES:
		rarities.append([r, UiKit.RARITY_NAMES[r]])
	var fr := UiKit.choice(rarities, _rarity, func(v: StringName) -> void:
		_rarity = v
		_fill_grid())
	fr.name = "filtro_rareza"
	fr.size_flags_horizontal = SIZE_EXPAND_FILL
	var types: Array = TYPES.map(func(t: Array) -> Array: return [StringName(t[0]), t[1]])
	var ft := UiKit.choice(types, _type, func(v: StringName) -> void:
		_type = v
		_fill_grid())
	ft.name = "filtro_tipo"
	ft.size_flags_horizontal = SIZE_EXPAND_FILL
	var so := UiKit.choice([[&"rareza", "Por rareza"], [&"tipo", "Por tipo"], [&"nivel", "Por nivel"], [&"nombre", "Por nombre"]], _sort,
		func(v: StringName) -> void:
			_sort = v
			InventoryService.sort_inventory(v))
	so.name = "orden"
	so.size_flags_horizontal = SIZE_EXPAND_FILL
	for o: OptionButton in [fr, ft, so]:
		o.clip_text = true
		filters.add_child(o)
	mid.add_child(filters)
	var search := LineEdit.new()
	search.name = "buscar"
	search.placeholder_text = "Nombre, rareza o atributo"
	search.text = _search
	search.clear_button_enabled = true
	search.text_changed.connect(func(t: String) -> void:
		_search = t
		_fill_grid())
	var tools := UiKit.hbox(12)
	search.size_flags_horizontal = SIZE_EXPAND_FILL
	tools.add_child(search)
	var status := UiKit.choice([[&"", "Todos"], [&"fav", "Favoritos"], [&"usable", "Equipables"], [&"junk", "Basura"]], _status,
		func(v: StringName) -> void:
			_status = v
			_fill_grid())
	status.name = "filtro_estado"
	tools.add_child(status)
	var reset := UiKit.button("Limpiar", func() -> void:
		_search = ""
		_rarity = &""
		_type = &""
		_status = &""
		_refresh())
	reset.tooltip_text = "Quitar todos los filtros"
	tools.add_child(reset)
	mid.add_child(tools)
	_grid = GridContainer.new()
	_grid.columns = 8
	_grid.add_theme_constant_override(&"h_separation", 8)
	_grid.add_theme_constant_override(&"v_separation", 8)
	mid.add_child(_grid)
	var under := UiKit.hbox(16)
	_results = UiKit.label("", UiKit.SMALL, UiKit.ASH)
	under.add_child(_results)
	under.add_child(UiKit.spacer())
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
	panel.add_child(UiKit.scroll(_detail))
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
		var s := UiSlot.new(90.0)
		s.name = "inv_%d" % i
		s.item = list[i] if i < list.size() else null
		if s.item:
			var uid: String = s.item.uid
			s.drag_id = {"uid": uid, "from": &"inv"}
			s.activated.connect(_use_or_equip.bind(uid))
		s.accepts = func(d: Dictionary) -> bool: return d.from != &"inv"
		s.dropped = func(d: Dictionary) -> void: _report(InventoryService.unequip(d.from))
		_wire(s)
		_grid.add_child(s)
	if not list.any(func(it: ItemInstance) -> bool: return it.uid == _selected):
		_selected = list[0].uid if not list.is_empty() else ""
	_show(_selected)

func _wire(s: UiSlot) -> void:
	s.focus_entered.connect(func() -> void:
		_selected = s.item.uid if s.item else ""
		_show(_selected))
	s.mouse_entered.connect(func() -> void:
		if s.item:
			_show(s.item.uid))
	s.mouse_exited.connect(func() -> void: _show(_selected))

func _first_focus() -> Control:
	for n: Node in _grid.get_children():
		if (n as UiSlot).item and (n as UiSlot).item.uid == _selected:
			return n as Control
	return _grid.get_child(0) as Control

func _show(uid: String) -> void:
	if not is_instance_valid(_detail):
		return
	for ch in _detail.get_children():
		_detail.remove_child(ch)
		ch.queue_free()
	var it := InventoryService.find(uid) if uid != "" else null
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
	var totals := it.stat_totals()
	for s: StringName in totals:
		_detail.add_child(_line(UiKit.stat_name(s), UiKit.stat_value(s, totals[s], true), UiKit.BONE))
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
		U.damage_lines(_detail, it, slot_id)
		var diff := InventoryService.compare(it)
		var changed := false
		for s: StringName in diff:
			if absf(diff[s]) > 0.001:
				changed = true
				_detail.add_child(_line(UiKit.stat_name(s), UiKit.stat_value(s, diff[s], true), UiKit.GOOD if diff[s] > 0 else UiKit.BAD))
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
