extends UiScreen
## Seven talent trees drawn as constellations: tiers top to bottom, exclusive pairs tied by the fracture.

const U := preload("res://src/ui/ui2.gd")
const SCHOOLS := [[&"piromancia", "Piromancia", &"fuego"], [&"criomancia", "Criomancia", &"hielo"],
	[&"electromancia", "Electromancia", &"electricidad"], [&"nigromancia", "Nigromancia", &"oscuridad"],
	[&"arcana", "Arcana", &"arcano"], [&"gravitomancia", "Gravitomancia", &"gravedad"], [&"arsenal", "Arsenal", &"fisico"]]
const WHY := {&"maximo": "Ya está al máximo.", &"sin_puntos": "No te quedan puntos.", &"escalon": "Te faltan puntos en este árbol.",
	&"requisito": "Primero aprendé el talento anterior.", &"exclusivo": "Elegiste el otro del par."}
const NODE := 64.0

var school := &"piromancia"
var selected: StringName
var _detail: VBoxContainer
var _sky: Control
var _nodes: Dictionary = {}

## Antes que la interfaz: con un cartel de ayuda a la vista, Godot se queda con el primer Esc.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_unhandled_input(event)

func _init() -> void:
	title = "Talentos"

func setup(d: Dictionary) -> void:
	super(d)
	school = StringName(d.get("tab", school))

func talents() -> Array:
	var out := Database.all(&"talent").filter(func(t: TalentDefinition) -> bool: return t.school == school)
	out.sort_custom(func(a: TalentDefinition, b: TalentDefinition) -> bool:
		return [a.tier, String(a.exclusive_group), String(a.id)] < [b.tier, String(b.exclusive_group), String(b.id)])
	return out

func _color() -> Color:
	for s: Array in SCHOOLS:
		if s[0] == school:
			return UiKit.ELEMENT[s[2]]
	return UiKit.BONE

func _fill() -> void:
	var tabs: Array = SCHOOLS.map(func(s: Array) -> Array:
		var n := TalentService.points_in(s[0])
		return [s[0], "%s %d" % [s[1], n] if n > 0 else s[1]])
	var small := U.compact(self)
	body.add_child(U.tabs(tabs, school, func(s: StringName) -> void:
		school = s
		selected = &""
		rebuild()))
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	_nodes.clear()
	_sky = Control.new()
	_sky.size_flags_horizontal = SIZE_EXPAND_FILL
	_sky.custom_minimum_size = Vector2(760 if small else 1180, 5.0 * _row_h())
	_sky.draw.connect(_draw_sky)
	var sc := UiKit.scroll(_sky)
	sc.size_flags_stretch_ratio = 2.2
	row.add_child(sc)
	var list := talents()
	for t: TalentDefinition in list:
		_sky.add_child(_star(t))
		var name_l := UiKit.wrap_label(t.display_name, UiKit.SMALL - 3, UiKit.BONE if TalentService.rank(t.id) > 0 else UiKit.ASH)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_l.name = "n_" + t.id
		# The outline cuts the constellation lines that pass behind a name.
		name_l.add_theme_color_override(&"font_outline_color", UiKit.OBSIDIAN)
		name_l.add_theme_constant_override(&"outline_size", 10)
		_sky.add_child(name_l)
	_sky.resized.connect(_place)
	_place.call_deferred()
	var p := U.panel(1.0, 28.0)
	_detail = p[1]
	row.add_child(p[0])
	if selected == &"" and not list.is_empty():
		selected = list[0].id
	_show(selected)
	var under := UiKit.hbox(24)
	var free := GameSession.character.talent_points
	under.add_child(UiKit.label("Puntos libres: %d" % free, UiKit.BODY, UiKit.BONE if free > 0 else UiKit.ASH, UiKit.bold()))
	under.add_child(UiKit.label("Gastados en el árbol: %d" % TalentService.points_in(school), UiKit.BODY, UiKit.ASH))
	under.add_child(UiKit.spacer())
	under.add_child(U.action("reasignar", "Reasignar todo", _ask_respec,
		"" if TalentService.can_respec() else "Solo en la aldea, fuera de combate."))
	body.add_child(under)
	hint("Enter", "Aprender")

func _place() -> void:
	var per_tier: Dictionary = {}
	for t: TalentDefinition in talents():
		per_tier.get_or_add(t.tier, []).append(t)
	for tier: int in per_tier:
		var line: Array = per_tier[tier]
		var step := (_sky.size.x - 110.0) / line.size()
		for i in line.size():
			var at := Vector2(110.0 + step * (i + 0.5), tier * _row_h() + 14.0 + NODE / 2.0)
			var b: Control = _nodes[line[i].id]
			b.position = at - Vector2(NODE, NODE) / 2.0
			b.size = Vector2(NODE, NODE)
			var l := _sky.get_node("n_" + line[i].id) as Label
			var w := minf(step - 12.0, 260.0)
			l.position = at + Vector2(-w / 2.0, NODE / 2.0 + 14.0)
			l.size = Vector2(w, 0)
	_sky.queue_redraw()

func _row_h() -> float:
	return 92.0 + UiKit.fs(UiKit.SMALL - 3) * 2.7

func _first_focus() -> Control:
	return _nodes.get(selected) as Control

func _star(t: TalentDefinition) -> Button:
	var b := UiKit.button("", press.bind(t.id), true)
	b.name = "t_" + t.id
	b.tooltip_text = "%s\n%s\nRango %d de %d" % [t.display_name, t.description, TalentService.rank(t.id), t.max_rank]
	_nodes[t.id] = b
	b.focus_entered.connect(func() -> void:
		selected = t.id
		_show(t.id))
	b.mouse_entered.connect(_show.bind(t.id))
	b.mouse_exited.connect(func() -> void: _show(selected))
	b.draw.connect(func() -> void:
		var c := b.size / 2.0
		var rank := TalentService.rank(t.id)
		var open := rank > 0 or TalentService.can_learn(t.id) in [&"", &"sin_puntos"]
		var col := _color() if rank > 0 else (UiKit.BRASS if open else Color(UiKit.BRASS_DIM, 0.7))
		if rank > 0:
			b.draw_circle(c, 34.0, Color(col, 0.16))
		UiGlyphs.diamond(b, c, 24.0, UiKit.OBSIDIAN)
		UiGlyphs.diamond(b, c, 24.0, col, false)
		UiGlyphs.diamond(b, c, 10.0, col, rank > 0)
		for i in t.max_rank:
			UiGlyphs.diamond(b, Vector2(c.x + (i - (t.max_rank - 1) / 2.0) * 11.0, b.size.y + 5), 4.5, col, i < rank)
		if b.has_focus():
			b.draw_arc(c, 37.0, 0, TAU, 40, UiKit.BONE, 2.0, true))
	return b

func _draw_sky() -> void:
	for tier in 5:
		var y := tier * _row_h() + 14.0 + NODE / 2.0
		var need := TalentService.points_needed(tier)
		var met := TalentService.points_in(school) >= need
		_sky.draw_string(UiKit.display(), Vector2(8, y + 9), str(need), HORIZONTAL_ALIGNMENT_LEFT, 60, UiKit.fs(UiKit.H3), UiKit.BRASS if met else UiKit.BRASS_DIM)
		_sky.draw_dashed_line(Vector2(70, y), Vector2(_sky.size.x, y), Color(UiKit.BRASS_DIM, 0.18), 1.0, 3.0)
	var groups: Dictionary = {}
	for t: TalentDefinition in talents():
		if t.exclusive_group != &"":
			groups.get_or_add(t.exclusive_group, []).append(t)
		for r: StringName in t.requires:
			if _nodes.has(r):
				var a: Vector2 = _nodes[r].position + _nodes[r].size / 2.0
				var b: Vector2 = _nodes[t.id].position + _nodes[t.id].size / 2.0
				var d := (b - a).normalized() * 36.0
				var lit := TalentService.rank(r) > 0
				_sky.draw_line(a + d, b - d, Color(_color(), 0.8) if lit else Color(UiKit.BRASS_DIM, 0.8), 1.5, true)
	for g: StringName in groups:
		var pair: Array = groups[g]
		if pair.size() < 2:
			continue
		var a: Vector2 = _nodes[pair[0].id].position + Vector2(NODE, NODE) / 2.0
		var b: Vector2 = _nodes[pair[1].id].position + Vector2(NODE, NODE) / 2.0
		var d := (b - a).normalized() * 38.0
		_sky.draw_dashed_line(a + d, b - d, Color(UiKit.FRACTURE, 0.75), 2.0, 9.0)

## Numbers of `id` at `rank`, one line per stat.
static func effect_lines(t: TalentDefinition, rank: int) -> Array:
	var out: Array = []
	for s: StringName in t.stats_per_rank:
		out.append([UiKit.stat_name(s), UiKit.stat_value(s, t.stats_per_rank[s] * rank, true)])
	for s: StringName in t.pct_per_rank:
		out.append([UiKit.stat_name(s), "%+d %%" % roundi(t.pct_per_rank[s] * rank)])
	return out

func _show(id: StringName) -> void:
	var t := Database.get_def(&"talent", id) as TalentDefinition
	if t == null or not is_instance_valid(_detail):
		return
	U.clear(_detail)
	var rank := TalentService.rank(id)
	_detail.add_child(UiKit.wrap_label(t.display_name, UiKit.H3 + 4, UiKit.BONE, 0.0, UiKit.display()))
	_detail.add_child(UiKit.label("Rango %d de %d" % [rank, t.max_rank], UiKit.SMALL, UiKit.BRASS))
	_detail.add_child(UiKit.wrap_label(t.description, UiKit.BODY))
	for pair: Array in [["Ahora", rank], ["Con un rango más", rank + 1]]:
		if pair[1] < 1 or pair[1] > t.max_rank or effect_lines(t, 1).is_empty():
			continue
		_detail.add_child(UiKit.title(pair[0], UiKit.BODY))
		for e: Array in effect_lines(t, pair[1]):
			_detail.add_child(U.line(e[0], e[1]))
	_detail.add_child(UiKit.rule())
	if t.tier > 0:
		_detail.add_child(U.line("Puntos en el árbol", "%d / %d" % [mini(TalentService.points_in(school), TalentService.points_needed(t.tier)),
			TalentService.points_needed(t.tier)]))
	for r: StringName in t.requires:
		var before := Database.get_def(&"talent", r) as TalentDefinition
		if before:
			_detail.add_child(U.line("Requiere", before.display_name, UiKit.GOOD if TalentService.rank(r) > 0 else UiKit.BAD))
	if t.exclusive_group != &"":
		for o: TalentDefinition in talents():
			if o.id != id and o.exclusive_group == t.exclusive_group:
				_detail.add_child(U.line("Excluye", o.display_name, UiKit.FRACTURE.lightened(0.35)))
	var why := TalentService.can_learn(id)
	if why != &"":
		_detail.add_child(UiKit.wrap_label(WHY.get(why, "No se puede."), UiKit.SMALL, UiKit.BAD if why != &"maximo" else UiKit.BRASS))

func press(id: StringName) -> void:
	selected = id
	var err := TalentService.learn(id)
	if err == &"":
		UiKit.sound(&"equipar")
		rebuild()
	else:
		U.fail(WHY.get(err, "No se puede."))

func _ask_respec() -> void:
	UiKit.confirm(self, "¿Devolver todos los puntos de talento de los siete árboles?", "Reasignar", func() -> void:
		TalentService.respec()
		rebuild())
