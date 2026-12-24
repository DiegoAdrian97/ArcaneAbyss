extends UiScreen
## Attributes with live preview and every derived stat.

const ATTR := {&"vitalidad": ["Vitalidad", "Más vida."], &"intelecto": ["Intelecto", "Más poder mágico."],
	&"destreza": ["Destreza", "Más daño con armas y crítico."], &"voluntad": ["Voluntad", "Más maná y recuperación."],
	&"fortaleza": ["Fortaleza", "Más resistencia y armadura."]}
const GROUPS := {"Recursos": [&"vida_max", &"vida_regen", &"mana_max", &"mana_regen", &"resistencia_max", &"resistencia_regen"],
	"Ofensa": [&"poder_magico", &"dano_arma", &"dano_arma_pct", &"critico_prob", &"critico_dano", &"vel_ataque", &"vel_lanzamiento",
		&"reduccion_enfriamiento", &"reduccion_costo", &"dano_fuego_pct", &"dano_hielo_pct", &"dano_electricidad_pct",
		&"dano_oscuridad_pct", &"dano_arcano_pct", &"dano_gravedad_pct"],
	"Defensa": [&"armadura", &"bloqueo_pct", &"res_control", &"resist_fuego", &"resist_hielo", &"resist_electricidad",
		&"resist_oscuridad", &"resist_arcano", &"resist_gravedad", &"robo_vida", &"espinas"],
	"Exploración": [&"vel_mov", &"hallazgo_magico", &"oro_pct", &"xp_pct"]}

var _pending: Dictionary = {}

func _init() -> void:
	title = "Personaje"

func _left() -> int:
	var spent := 0
	for k: StringName in _pending:
		spent += _pending[k]
	return GameSession.character.attr_points - spent

func _preview() -> StatBlock:
	var copy := CharacterState.from_dict(GameSession.character.to_dict())
	for k: StringName in _pending:
		copy.attr[k] += _pending[k]
	return CharacterStats.build(copy)

func _fill() -> void:
	var c := GameSession.character
	var row := UiKit.hbox(48)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var left := UiKit.vbox(10)
	left.custom_minimum_size.x = 640
	row.add_child(UiKit.scroll(left))
	(row.get_child(0) as Control).size_flags_horizontal = SIZE_FILL
	(row.get_child(0) as Control).custom_minimum_size.x = 680
	left.add_child(UiKit.title("%s, nivel %d" % [c.name, c.level], UiKit.H2, UiKit.BONE))
	var need := Formulas.xp_to_next(c.level)
	var xp := UiBar.new(UiKit.BRASS, Vector2(600, 16), 10.0)
	xp.set_value(c.xp, need)
	xp.lag = xp.value
	left.add_child(xp)
	left.add_child(UiKit.label("%d de %d de experiencia para el nivel %d" % [c.xp, need, mini(c.level + 1, Formulas.MAX_LEVEL)], UiKit.SMALL, UiKit.ASH))
	left.add_child(UiKit.spacer(Vector2(1, 8)))
	var free := _left()
	left.add_child(UiKit.label("Puntos para repartir: %d" % free, UiKit.BODY, UiKit.GOOD if free > 0 else UiKit.ASH, UiKit.bold()))
	for a in Formulas.ATTRIBUTES:
		var line := UiKit.hbox(14)
		var names := UiKit.vbox(0)
		names.size_flags_horizontal = SIZE_EXPAND_FILL
		names.add_child(UiKit.title(ATTR[a][0]))
		names.add_child(UiKit.wrap_label(ATTR[a][1], UiKit.SMALL, UiKit.ASH))
		line.add_child(names)
		var extra: int = _pending.get(a, 0)
		var minus := UiKit.button("−", func() -> void:
			_pending[a] -= 1
			rebuild())
		minus.name = "menos_" + a
		minus.disabled = extra <= 0
		var val := UiKit.label(str(int(c.attr.get(a, 0)) + extra), UiKit.H3, UiKit.GOOD if extra > 0 else UiKit.BONE, UiKit.bold())
		val.custom_minimum_size.x = UiKit.fs(70)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var plus := UiKit.button("+", func() -> void:
			_pending[a] = _pending.get(a, 0) + 1
			rebuild())
		plus.name = "mas_" + a
		plus.disabled = free <= 0
		for b: Button in [minus, plus]:
			b.custom_minimum_size = Vector2(64, 56)
			b.size_flags_vertical = SIZE_SHRINK_CENTER
		line.add_child(minus)
		line.add_child(val)
		line.add_child(plus)
		left.add_child(line)
	var total := c.attr_points - free
	var ok := UiKit.button("Asignar %d puntos" % total if total != 1 else "Asignar 1 punto", func() -> void:
		for k: StringName in _pending:
			if _pending[k] > 0:
				GameSession.spend_attribute(k, _pending[k])
		_pending.clear()
		rebuild())
	ok.name = "asignar"
	ok.disabled = total <= 0
	left.add_child(UiKit.spacer(Vector2(1, 8)))
	left.add_child(ok)

	var panel := UiFrame.new(30.0, 0.0, false)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(panel)
	var cols := UiKit.hbox(48)
	var now := GameSession.stats
	var next := _preview()
	var columns := [UiKit.vbox(5), UiKit.vbox(5)]
	for v: VBoxContainer in columns:
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		cols.add_child(v)
	var i := 0
	for group: String in GROUPS:
		var col: VBoxContainer = columns[0 if i == 0 or i == 2 else 1]
		i += 1
		col.add_child(UiKit.title(group))
		col.add_child(UiKit.rule())
		for s: StringName in GROUPS[group]:
			var a := now.get_stat(s)
			var b := next.get_stat(s)
			if a == 0.0 and b == 0.0:
				continue
			var line := UiKit.hbox(10)
			line.add_child(UiKit.wrap_label(UiKit.stat_name(s), UiKit.SMALL + 1))
			line.add_child(UiKit.label(UiKit.stat_value(s, a), UiKit.SMALL + 1, UiKit.ASH if absf(b - a) > 0.001 else UiKit.BONE, UiKit.bold()))
			if absf(b - a) > 0.001:
				line.add_child(UiKit.label("pasa a " + UiKit.stat_value(s, b), UiKit.SMALL + 1, UiKit.GOOD, UiKit.bold()))
			col.add_child(line)
		col.add_child(UiKit.spacer(Vector2(1, 12)))
	panel.add_child(UiKit.scroll(cols))
