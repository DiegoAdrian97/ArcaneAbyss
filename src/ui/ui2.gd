extends RefCounted
## Helpers shared by the grimoire/bench/quest/trade/talent screens. Use with `const U := preload(...)`.

const ELEMENT_NAMES := {&"fuego": "Fuego", &"hielo": "Hielo", &"electricidad": "Electricidad", &"oscuridad": "Oscuridad",
	&"arcano": "Arcano", &"gravedad": "Gravedad"}

static func res_name(id: StringName) -> String:
	return UiKit.RESOURCE_NAMES.get(id, String(id).capitalize())

## "5 madera, 3 mineral"
static func cost_text(cost: Dictionary) -> String:
	var parts := PackedStringArray()
	for id: StringName in cost:
		parts.append("%d %s" % [cost[id], res_name(id).to_lower()])
	return ", ".join(parts)

## One "Madera 3/5" per resource, red when short.
static func cost_row(cost: Dictionary) -> Control:
	var row := HFlowContainer.new()
	row.add_theme_constant_override(&"h_separation", 24)
	for id: StringName in cost:
		var have := GameSession.resource(id)
		row.add_child(UiKit.label("%s %d/%d" % [res_name(id), have, cost[id]], UiKit.SMALL,
			UiKit.GOOD if have >= int(cost[id]) else UiKit.BAD, UiKit.bold()))
	return row

static func line(what: String, value: String, color := UiKit.BONE, size := UiKit.SMALL + 1) -> Control:
	var row := UiKit.hbox(12)
	row.add_child(UiKit.wrap_label(what, size, UiKit.ASH))
	var v := UiKit.label(value, size, color, UiKit.bold())
	v.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(v)
	return row

## Row of flat toggle buttons. options: [[id, text], ...]
static func tabs(options: Array, current: Variant, cb: Callable) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override(&"h_separation", 10)
	for o: Array in options:
		var b := UiKit.button(o[1], cb.bind(o[0]), true)
		b.name = "tab_%s" % o[0]
		b.toggle_mode = true
		b.button_pressed = o[0] == current
		row.add_child(b)
	return row

static func panel(stretch := 1.0, pad := 24.0) -> Array:
	var frame := UiFrame.new(pad, 0.0, false)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.size_flags_stretch_ratio = stretch
	var col := UiKit.vbox(10)
	frame.add_child(UiKit.scroll(col))
	return [frame, col]

static func empty(text: String) -> Label:
	return UiKit.wrap_label(text, UiKit.BODY, UiKit.ASH, 0.0, UiKit.italic())

static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

static func fail(text: String) -> void:
	UiKit.sound(&"error")
	EventBus.toast.emit(text, &"mal")

## [label, value] pairs with the real numbers of a composed spell.
static func spell_numbers(s: SpellSpec) -> Array:
	var out: Array = []
	if s.damage > 0.0 and s.form != &"escudo":
		if s.form == &"area" and s.modifier == &"explosion":
			out.append(["Daño de la nova", str(roundi(s.damage * SpellArea.NOVA_MULT))])
		else:
			out.append(["Daño por impacto", str(roundi(s.damage))])
	if s.shield > 0.0:
		out.append(["Escudo", str(roundi(s.shield))])
		out.append(["Daño de la runa", str(roundi(s.damage))])
	out.append(["Maná", str(roundi(s.cost))])
	out.append(["Recarga", _num(s.cooldown) + " s"])
	if SpellFactory.shared_cooldown(s) > 0.0:
		out.append(["Otras variantes elementales", _num(SpellFactory.shared_cooldown(s)) + " s"])
	if s.range > 0.0:
		out.append(["Alcance", _num(s.range) + " m"])
	if s.radius > 0.0:
		out.append(["Radio", _num(s.radius) + " m"])
	if s.duration > 0.0:
		out.append(["Duración", _num(s.duration) + " s"])
	if s.jumps > 0:
		out.append(["Saltos", "%d (−%d %% cada uno)" % [s.jumps, roundi(s.jump_falloff * 100.0)]])
	if s.absorb > 0.0:
		out.append(["Absorbe", "%d %%" % roundi(s.absorb * 100.0)])
	for st: Dictionary in s.statuses:
		var d := Database.get_def(&"status", st.id) as StatusDefinition
		out.append(["Aplica " + (d.display_name.to_lower() if d and d.display_name != "" else String(st.id)), _num(st.seconds) + " s"])
	return out

static func _num(v: float) -> String:
	return ("%.1f" % v).trim_suffix(".0").replace(".", ",")

## Spec for `key` with the current character's numbers.
static func spec(key: StringName) -> SpellSpec:
	var p := String(key).split(".")
	if p.size() != 3:
		return null
	return SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2]), GameSession.player_combatant())

## Name, kind and real totals of an item, plain text (tooltips).
static func item_tip(it: ItemInstance) -> String:
	var lines := PackedStringArray([it.display_name(), "%s, potencia %d" % [UiKit.RARITY_NAMES[it.rarity], it.level]])
	if level_text(it) != "":
		lines.append(level_text(it))
	var totals := it.stat_totals()
	for s: StringName in totals:
		lines.append("%s %s" % [UiKit.class_stat_name(s), UiKit.stat_value(s, totals[s], true)])
	for owner_set: CollectionDefinition in sets_of(it):
		lines.append("%s, %d de %d" % [owner_set.display_name, pieces_worn(owner_set), owner_set.pieces.size()])
	if it.broken():
		lines.append("Roto")
	return "\n".join(lines)

## "Pide nivel 12 (tenés 7)"; "" si no es para ponerse.
static func level_text(it: ItemInstance) -> String:
	var d := it.definition()
	if d == null or d.slot == &"":
		return ""
	var mine := GameSession.character.level
	return "Pide nivel %d" % it.required_level() + (" (tenés %d)" % mine if it.required_level() > mine else "")

## Rareza, tipo y potencia; debajo, qué nivel pide, en rojo si no llegás.
static func item_header(col: Container, it: ItemInstance) -> void:
	var d := it.definition()
	var kind: String = UiKit.SLOT_NAMES.get(d.slot, String(d.category).capitalize()) if d else ""
	var worn_kind := d != null and d.slot != &""
	if d:
		var big := UiIcon.item(d, 132.0, UiKit.RARITY.get(it.rarity, UiKit.BONE))
		big.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(big)
	col.add_child(UiKit.wrap_label("%s, %s" % [UiKit.RARITY_NAMES[it.rarity], kind.to_lower()] + (", potencia %d" % it.level if worn_kind else ""), UiKit.SMALL, UiKit.ASH))
	if worn_kind:
		var short := it.required_level() > GameSession.character.level
		col.add_child(UiKit.label(level_text(it), UiKit.SMALL + 1, UiKit.BAD if short else UiKit.GOOD, UiKit.bold()))

## Conjuntos a los que pertenece un objeto, por su base o por su legendario.
static func sets_of(it: ItemInstance) -> Array:
	return Database.all(&"collection").filter(func(c: CollectionDefinition) -> bool:
		return c.pieces.has(it.base_id) or (it.legendary_id != &"" and c.pieces.has(it.legendary_id)))

static func pieces_worn(col: CollectionDefinition) -> int:
	var worn := CharacterStats.worn_ids(GameSession.character)
	return col.pieces.filter(func(p: StringName) -> bool: return worn.has(p)).size()

## Nombre, cuántas llevás, qué piezas y qué hace con cada cantidad. Encendido = ya lo tenés.
static func set_block(box: Container, col: CollectionDefinition, list_pieces := true) -> void:
	var worn := CharacterStats.worn_ids(GameSession.character)
	var n := pieces_worn(col)
	var tint: Color = UiKit.RARITY[&"conjunto" if col.gear else &"legendario"]
	box.add_child(UiKit.wrap_label("%s, %d de %d" % [col.display_name, n, col.pieces.size()], UiKit.BODY, tint, 0.0, UiKit.bold()))
	if list_pieces:
		var missing := PackedStringArray()
		for p: StringName in col.pieces:
			if worn.has(p):
				continue
			var d: Def = Database.get_def(&"item", p)
			if d == null:
				d = Database.get_def(&"legendary", p)
			missing.append(d.display_name if d else String(p))
		if not missing.is_empty():
			box.add_child(UiKit.wrap_label("Faltan: " + ", ".join(missing), UiKit.SMALL, UiKit.ASH))
	set_steps(box, col)

## Qué hace con cada cantidad. Encendido = ya lo tenés.
static func set_steps(box: Container, col: CollectionDefinition) -> void:
	var n := pieces_worn(col)
	var tint: Color = UiKit.RARITY[&"conjunto" if col.gear else &"legendario"]
	for need: int in col.steps():
		var on := n >= need
		var row := UiKit.hbox(10)
		var tag := UiKit.label(str(need), UiKit.SMALL + 1, tint if on else UiKit.ASH, UiKit.bold())
		tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(tag)
		row.add_child(UiKit.wrap_label(col.text(need), UiKit.SMALL, UiKit.BONE if on else UiKit.ASH))
		box.add_child(row)

## Cuánto pega el personaje ahora y cuánto pegaría con `it` puesto.
static func damage_lines(box: Container, it: ItemInstance, slot: StringName) -> void:
	var now := DamageSheet.now(GameSession.character)
	var next := DamageSheet.wearing(GameSession.character, it, slot)
	if not is_equal_approx(now.recibido, next.recibido):
		box.add_child(line("Daño por 100 físico · igual nivel", "%.1f → %.1f" % [now.recibido, next.recibido], UiKit.GOOD if next.recibido < now.recibido else UiKit.BAD))
	for q: Array in [["golpe", "Golpe"], ["segundo", "Daño por segundo"], ["hechizo", "Hechizo"]]:
		var a := roundi(now[q[0]])
		var b := roundi(next[q[0]])
		if a != b:
			box.add_child(line(q[1], "%d a %d" % [a, b], UiKit.GOOD if b > a else UiKit.BAD))

## Item header and stats into `col`; with `compare`, what would change on equipping it.
static func item_card(col: Container, it: ItemInstance, compare := true) -> void:
	var d := it.definition()
	var color: Color = UiKit.RARITY.get(it.rarity, UiKit.BONE)
	var title := it.display_name() + (" ×%d" % it.count if it.count > 1 else "")
	col.add_child(UiKit.wrap_label(title, UiKit.H3, color, 0.0, UiKit.display()))
	item_header(col, it)
	if it.enchant != &"":
		col.add_child(UiKit.label("Runa · " + UiKit.class_stat_name(it.enchant) + " +5", UiKit.SMALL, UiKit.BRASS))
	col.add_child(UiKit.rule())
	var totals := it.stat_totals()
	for s: StringName in totals:
		col.add_child(line(UiKit.class_stat_name(s), UiKit.stat_value(s, totals[s], true)))
	if d and d.description != "":
		col.add_child(UiKit.wrap_label(d.description, UiKit.SMALL, UiKit.ASH, 0.0, UiKit.italic()))
	if d and d.max_durability > 0:
		col.add_child(line("Durabilidad", "%d / %d" % [it.durability, d.max_durability], UiKit.BAD if it.broken() else UiKit.BONE))
	if compare and d and d.slot != &"" and not GameSession.character.equipment.values().has(it):
		col.add_child(UiKit.title("Si lo equipás", UiKit.BODY))
		damage_lines(col, it, InventoryService.target_slot(it))
		var diff := InventoryService.compare(it)
		var any := false
		for s: StringName in diff:
			if absf(diff[s]) > 0.001:
				any = true
				col.add_child(line(UiKit.class_stat_name(s), UiKit.stat_value(s, diff[s], true), UiKit.GOOD if diff[s] > 0 else UiKit.BAD))
		if not any:
			col.add_child(UiKit.label("Sin cambios.", UiKit.SMALL, UiKit.ASH))
	for owner_set: CollectionDefinition in sets_of(it):
		col.add_child(UiKit.spacer(Vector2(1, 6)))
		set_block(col, owner_set)

## Fixed-column slot grid. `focus` is called with the item (or null) on focus and hover, `activate` on Enter.
static func item_grid(items: Array, prefix: String, columns: int, slots: int, focus: Callable, activate: Callable) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override(&"h_separation", 8)
	grid.add_theme_constant_override(&"v_separation", 8)
	for i in maxi(slots, items.size()):
		var s := UiSlot.new(88.0)
		s.name = "%s_%d" % [prefix, i]
		var it: ItemInstance = items[i] if i < items.size() else null
		s.item = it
		s.focus_entered.connect(focus.bind(it))
		if it:
			s.tooltip_text = item_tip(it)
			s.mouse_entered.connect(focus.bind(it))
			s.activated.connect(activate.bind(it))
		grid.add_child(s)
	return grid

## Button that reports why it is disabled in its tooltip.
static func action(id: String, text: String, cb: Callable, why_not := "") -> Button:
	var b := UiKit.button(text, cb)
	b.name = id
	b.disabled = why_not != ""
	b.tooltip_text = why_not
	return b

static func flow(sep := 10) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override(&"h_separation", sep)
	f.add_theme_constant_override(&"v_separation", sep)
	return f

## Con la interfaz agrandada (escala 1,1 a 1,3) el lienzo se achica: márgenes y título menores. A escala 1 no toca nada.
static func compact(screen: UiScreen) -> bool:
	var view := screen.get_viewport_rect().size
	if view.x >= 1800.0 and view.y >= 1000.0:
		return false
	var col := screen.body.get_parent() as VBoxContainer
	var margin := col.get_parent() as MarginContainer
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	margin.add_theme_constant_override(&"margin_top", 10)
	margin.add_theme_constant_override(&"margin_bottom", 10)
	col.add_theme_constant_override(&"separation", 8)
	screen.body.add_theme_constant_override(&"separation", 8)
	if screen._title_label:
		screen._title_label.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H2))
	return true
