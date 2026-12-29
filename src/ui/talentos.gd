extends UiScreen
## Los árboles de talentos de tu clase: hermana del árbol de técnicas (mismo aire de fondo), un color y un
## emblema por árbol, y el antes y después de cada talento.

const U := preload("res://src/ui/ui2.gd")
const Kit := preload("res://src/magic/class_kit.gd")
const Tree_ := preload("res://src/ui/arbol_tecnicas.gd")
## árbol -> [nombre, color, de qué va, emblema de fondo]
const TREES := {
	&"arsenal": ["Acero", "c9b28a", "Arma, guardia y remate. El oficio de siempre.", &"espada"],
	&"berserker": ["Berserker", "e0522f", "Pegar más fuerte cuanto peor vas.", &"rugido"],
	&"centinela": ["Centinela", "7fa7c9", "La Guardia alta es tu mejor golpe.", &"muralla"],
	&"filo": ["Filo", "b9c47a", "El contrato: marcar, entrar y cobrar.", &"daga"],
	&"destripador": ["Destripador", "c83c4e", "Que sangren. Después, rematá.", &"garra"],
	&"alquimia": ["Alquimista oscuro", "8ccf3a", "Veneno que debilita y se contagia.", &"gota"],
	&"senda": ["Senda", "b7c6d9", "Estrellas, bombas y trampas.", &"estrella"],
	&"sombra": ["Sombra", "8b83c9", "Un golpe desde donde no te ven.", &"luna"],
	&"ilusion": ["Maestro de ilusiones", "55c2b0", "El que golpean nunca sos vos.", &"mascara"],
	&"arcana": ["Arcana", "d9a8ff", "La gramática de todos los saberes.", &"vacio"],
	&"piromancia": ["Piromancia", "ff7a1a", "Quemar, propagar, estallar.", &"llama"],
	&"criomancia": ["Criomancia", "4fe3ff", "Frenar, congelar, romper.", &"copo"],
	&"electromancia": ["Electromancia", "a56bff", "Cadenas y críticos.", &"rayo"],
	&"mente": ["Mente", "d98aa6", "Pulso, barrera y pozo de presión.", &"ojo"],
	&"dominio": ["Dominador", "c95fd0", "Ilusiones, miedo y un rival a tus órdenes.", &"mascara"],
	&"gravitomancia": ["Gravitatorio", "8f9bff", "Levantar, empujar y juntar.", &"espiral"],
	&"raiz": ["Raíz", "8fbf5a", "Semillas, zarzales y formas del bosque.", &"raiz"],
	&"savia": ["Curación y Soporte", "6fd8a0", "La Savia vital sostiene al grupo.", &"corazon"],
	&"corteza": ["Tanque", "b58a5a", "Corteza, rugido y aguante.", &"monte"],
	&"nigromancia": ["Nigromancia", "7d6a9a", "Ánimas y maldiciones.", &"calavera"],
}
const WHY := {&"maximo": "Ya está al máximo.", &"sin_puntos": "No te quedan puntos.", &"escalon": "Te faltan puntos en este árbol.",
	&"requisito": "Primero aprendé el talento anterior.", &"exclusivo": "Elegiste el otro del par.", &"otra_clase": "No es de tu clase."}
const NODE := 58.0

var school: StringName
var selected: StringName
var _detail: VBoxContainer
var _sky: Control
var _view: ScrollContainer
var _nodes: Dictionary = {}

## Antes que la interfaz: con un cartel de ayuda a la vista, Godot se queda con el primer Esc.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_unhandled_input(event)

func _init() -> void:
	title = "Talentos"

func setup(d: Dictionary) -> void:
	super(d)
	TalentService.refund_foreign()
	school = StringName(d.get("tab", school))

func trees() -> Array:
	return TalentService.trees_for(GameSession.character.hero_class)

func talents() -> Array:
	var out := Database.all(&"talent").filter(func(t: TalentDefinition) -> bool: return t.school == school)
	out.sort_custom(func(a: TalentDefinition, b: TalentDefinition) -> bool:
		return [a.tier, String(a.exclusive_group), String(a.id)] < [b.tier, String(b.exclusive_group), String(b.id)])
	return out

func _color() -> Color:
	return Color(String(TREES[school][1]))

func _fill() -> void:
	if school not in trees():
		school = trees()[0]
		selected = &""
	var tabs: Array = trees().map(func(s: StringName) -> Array:
		var n := TalentService.points_in(s)
		return [s, "%s %d" % [TREES[s][0], n] if n > 0 else String(TREES[s][0])])
	var small := U.compact(self)
	body.add_child(U.tabs(tabs, school, func(s: StringName) -> void:
		school = s
		selected = &""
		rebuild()))
	var head := UiKit.hbox(24)
	var free := GameSession.character.talent_points
	head.add_child(UiKit.label("Puntos libres: %d" % free, UiKit.BODY, UiKit.GOOD if free > 0 else UiKit.ASH, UiKit.bold()))
	head.add_child(UiKit.label(String(TREES[school][2]), UiKit.BODY, _color().lightened(0.3), UiKit.italic()))
	head.add_child(UiKit.spacer())
	head.add_child(U.action("reasignar", "Reasignar todo", _ask_respec,
		"" if TalentService.can_respec() else "Solo en la aldea, fuera de combate."))
	body.add_child(head)
	var row := UiKit.hbox(24)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var stage := Control.new()
	stage.clip_contents = true
	stage.size_flags_horizontal = SIZE_EXPAND_FILL
	stage.size_flags_stretch_ratio = 2.2
	row.add_child(stage)
	stage.add_child(_air())
	_nodes.clear()
	_sky = Control.new()
	_sky.size_flags_horizontal = SIZE_EXPAND_FILL
	_sky.size_flags_vertical = SIZE_EXPAND_FILL
	_sky.custom_minimum_size = Vector2(700 if small else 1000, 5.0 * _min_row())
	_sky.draw.connect(_draw_sky)
	_view = UiKit.scroll(_sky)
	_view.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	stage.add_child(_view)
	var list := talents()
	for t: TalentDefinition in list:
		_sky.add_child(_star(t))
		var name_l := UiKit.label(t.display_name, UiKit.SMALL - 4, UiKit.BONE if TalentService.rank(t.id) > 0 else UiKit.ASH)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_l.name = "n_" + t.id
		# El borde corta las líneas que pasan por detrás de un nombre.
		name_l.add_theme_color_override(&"font_outline_color", UiKit.OBSIDIAN)
		name_l.add_theme_constant_override(&"outline_size", 9)
		_sky.add_child(name_l)
	_sky.resized.connect(_place)
	_place.call_deferred()

	var p := U.panel(1.0, 22.0)
	_detail = p[1]
	row.add_child(p[0])
	if selected == &"" and not list.is_empty():
		selected = list[0].id
	_show(selected)
	hint("Enter", "Aprender")

## El mismo aire de la clase que en el árbol de técnicas, teñido con el color del árbol.
func _air() -> ColorRect:
	var bg := ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/ui/constelacion.gdshader")
	mat.set_shader_parameter(&"modo", Tree_.CLASES.get(GameSession.character.hero_class, {}).get("modo", 3))
	mat.set_shader_parameter(&"tinte", _color())
	bg.material = mat
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return bg

func _min_row() -> float:
	return NODE + 14.0 + UiKit.fs(UiKit.SMALL - 4) * 1.5

func _row_h() -> float:
	return maxf(_min_row(), _sky.size.y / 5.0)

func _center(id: StringName) -> Vector2:
	return (_nodes[id] as Control).position + Vector2(NODE, NODE) / 2.0

func _place() -> void:
	var per_tier: Dictionary = {}
	for t: TalentDefinition in talents():
		per_tier.get_or_add(t.tier, []).append(t)
	for tier: int in per_tier:
		var line: Array = per_tier[tier]
		var step := (_sky.size.x - 64.0) / line.size()
		for i in line.size():
			var at := Vector2(64.0 + step * (i + 0.5), tier * _row_h() + 6.0 + NODE / 2.0)
			var b: Control = _nodes[line[i].id]
			b.position = at - Vector2(NODE, NODE) / 2.0
			b.size = Vector2(NODE, NODE)
			var l := _sky.get_node("n_" + line[i].id) as Label
			l.position = at + Vector2(-step / 2.0, NODE / 2.0 + 4.0)
			l.size = Vector2(step, 0)
	_sky.queue_redraw()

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
	b.draw.connect(func() -> void: _draw_node(b, t))
	return b

## Aprendido: rombo lleno del color del árbol. Disponible: borde claro. Bloqueado: apagado.
func _draw_node(b: Control, t: TalentDefinition) -> void:
	var c := b.size / 2.0
	var rank := TalentService.rank(t.id)
	var why := TalentService.can_learn(t.id)
	var col := _color()
	var r := NODE * 0.54
	if rank > 0:
		b.draw_circle(c, NODE * 0.66, Color(col, 0.22))
		UiGlyphs.diamond(b, c, r, col.darkened(0.45))
		UiGlyphs.diamond(b, c, r, col, false)
		UiGlyphs.diamond(b, c, r - 4.0, Color(col, 0.6), false)
	else:
		UiGlyphs.diamond(b, c, r, UiKit.OBSIDIAN)
		UiGlyphs.diamond(b, c, r, UiKit.BONE if why == &"" else Color(UiKit.BRASS_DIM, 0.8), false)
	var ink := Color.WHITE if rank > 0 else (col.lightened(0.35) if why in [&"", &"sin_puntos"] else Color(UiKit.ASH, 0.35))
	UiGlyphs.motif(b, t.motif, c, NODE * 0.26, ink, 2.2)
	for i in t.max_rank:
		if t.max_rank > 1:
			UiGlyphs.diamond(b, Vector2(c.x + NODE * 0.62, c.y + (i - (t.max_rank - 1) / 2.0) * 10.0), 4.0, col if i < rank else UiKit.BRASS_DIM, i < rank)
	if b.has_focus():
		b.draw_arc(c, NODE * 0.68, 0, TAU, 40, UiKit.BONE, 2.0, true)

func _draw_sky() -> void:
	var col := _color()
	UiGlyphs.motif(_sky, TREES[school][3], _sky.size / 2.0 + Vector2(32, 0), minf(_sky.size.x, _sky.size.y) * 0.42, Color(col, 0.09), 10.0)
	for tier in 5:
		var y := tier * _row_h() + 6.0 + NODE / 2.0
		var need := TalentService.points_needed(tier)
		var met := TalentService.points_in(school) >= need
		_sky.draw_string(UiKit.display(), Vector2(8, y + 9), str(need), HORIZONTAL_ALIGNMENT_LEFT, 56, UiKit.fs(UiKit.H3), col if met else UiKit.BRASS_DIM)
	var groups: Dictionary = {}
	for t: TalentDefinition in talents():
		if t.exclusive_group != &"":
			groups.get_or_add(t.exclusive_group, []).append(t)
		for r: StringName in t.requires:
			if _nodes.has(r):
				var a := _center(r)
				var b := _center(t.id)
				var d := (b - a).normalized() * NODE * 0.6
				if TalentService.rank(r) > 0:
					_sky.draw_line(a + d, b - d, Color(col, 0.25), 9.0, true)
					_sky.draw_line(a + d, b - d, col, 2.5, true)
				else:
					_sky.draw_line(a + d, b - d, Color(UiKit.BRASS_DIM, 0.8), 1.5, true)
	for g: StringName in groups:
		var pair: Array = groups[g]
		if pair.size() < 2:
			continue
		var a := _center(pair[0].id)
		var b := _center(pair[1].id)
		var d := (b - a).normalized() * NODE * 0.7
		_sky.draw_dashed_line(a + d, b - d, Color(UiKit.FRACTURE, 0.75), 2.0, 9.0)
		var mid := (a + b) / 2.0
		_sky.draw_string(UiKit.italic(), mid + Vector2(-30, -6), "uno u otro", HORIZONTAL_ALIGNMENT_CENTER, 60, UiKit.fs(UiKit.SMALL - 6), UiKit.FRACTURE.lightened(0.35))

static func _label_of(stat: StringName) -> String:
	return "Daño de técnicas" if stat == &"dano_hechizo_pct" else UiKit.class_stat_name(stat)

## Tus números hoy y con un rango más.
func _stat_changes(t: TalentDefinition) -> Array:
	var copy := CharacterState.from_dict(GameSession.character.to_dict())
	var now := CharacterStats.build(copy)
	copy.talents[t.id] = TalentService.rank(t.id) + 1
	var next := CharacterStats.build(copy)
	var out: Array = []
	for s: StringName in t.stats_per_rank:
		out.append([_label_of(s), "%s → %s" % [UiKit.stat_value(s, now.get_stat(s)), UiKit.stat_value(s, next.get_stat(s))]])
	return out

## La primera técnica tuya que el talento cambia, sin él y con él.
func _technique_changes(t: TalentDefinition) -> Array:
	var role := GameSession.character.hero_class
	if not Kit.SKILLS.has(role):
		return []
	for f: StringName in t.flags:
		var r: Dictionary = TalentHooks.HOOKS.get(f, {})
		if r.get("on", "") != "cast" or not (r.has("t") or r.has("e")):
			continue
		for i in Kit.LEVELS.size():
			var p := String(Kit.key(role, i)).split(".")
			var s := SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2]))
			if (r.has("t") and s.technique not in r.t) or (r.has("e") and s.effect not in r.e) or (r.has("el") and s.element not in r.el):
				continue
			var after := MagicUtil.copy_spec(s)
			TalentHooks.shape(f, after)
			var out: Array = []
			for q: Array in [["damage", "daño", "%.0f"], ["shield", "barrera", "%.0f"], ["cooldown", "recarga", "%.1f s"],
					["radius", "radio", "%.1f m"], ["count", "proyectiles", "%d"], ["jumps", "saltos", "%d"], ["stealth", "sigilo", "%.1f s"]]:
				if s.get(q[0]) != after.get(q[0]) and float(s.get(q[0])) > 0.0:
					out.append([String(q[1]).capitalize(), "%s → %s" % [q[2] % s.get(q[0]), q[2] % after.get(q[0])]])
			return [s.name, out] if not out.is_empty() else []
	return []

func _show(id: StringName) -> void:
	var t := Database.get_def(&"talent", id) as TalentDefinition
	if t == null or not is_instance_valid(_detail):
		return
	U.clear(_detail)
	var rank := TalentService.rank(id)
	_detail.add_child(UiKit.wrap_label(t.display_name, UiKit.H3, _color().lightened(0.35), 0.0, UiKit.display()))
	_detail.add_child(UiKit.label("Rango %d de %d" % [rank, t.max_rank], UiKit.SMALL, UiKit.BRASS))
	_detail.add_child(UiKit.wrap_label(t.description, UiKit.BODY - 1))
	if rank < t.max_rank:
		var changes := _stat_changes(t)
		var technique := _technique_changes(t) if rank == 0 else []
		if not changes.is_empty() or not technique.is_empty():
			_detail.add_child(UiKit.title("Si lo aprendés", UiKit.BODY))
		for e: Array in changes:
			_detail.add_child(U.line(e[0], e[1]))
		if not technique.is_empty():
			_detail.add_child(UiKit.label(technique[0], UiKit.SMALL, UiKit.ASH))
			for e: Array in technique[1]:
				_detail.add_child(U.line(e[0], e[1], UiKit.GOOD))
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
	UiKit.confirm(self, "¿Devolver todos tus puntos de talento?", "Reasignar", func() -> void:
		TalentService.respec()
		rebuild())
