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
		out.append(["Daño por impacto", str(roundi(s.damage))])
	if s.shield > 0.0:
		out.append(["Escudo", str(roundi(s.shield))])
		out.append(["Daño de la runa", str(roundi(s.damage))])
	out.append(["Maná", str(roundi(s.cost))])
	out.append(["Recarga", _num(s.cooldown) + " s"])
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
