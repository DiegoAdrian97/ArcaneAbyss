extends UiScreen
## Attributes with live preview and every derived stat.

const ATTR := {&"vitalidad": ["Vitalidad", "Más vida."], &"intelecto": ["Intelecto", "Técnicas y magia más fuertes."],
	&"destreza": ["Destreza", "Más daño con armas y crítico."], &"voluntad": ["Voluntad", "Más reserva y recuperación."],
	&"fortaleza": ["Fortaleza", "Más resistencia y armadura."]}
const U := preload("res://src/ui/ui2.gd")
const GROUPS := {"Recursos": [&"vida_max", &"vida_regen", &"mana_max", &"mana_regen", &"resistencia_max", &"resistencia_regen"],
	"Ofensa": [&"poder_magico", &"dano_hechizo_pct", &"dano_arma", &"dano_arma_pct", &"critico_prob", &"critico_dano", &"vel_ataque", &"vel_lanzamiento",
		&"reduccion_enfriamiento", &"reduccion_costo", &"dano_fuego_pct", &"dano_hielo_pct", &"dano_electricidad_pct",
		&"dano_oscuridad_pct", &"dano_arcano_pct", &"dano_gravedad_pct", &"dano_total_pct", &"golpe_fuego", &"golpe_hielo",
		&"golpe_electricidad", &"golpe_veneno", &"golpe_sangrado", &"dano_veneno_pct", &"dano_sangrado_pct"],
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
	var legend := c.level >= Formulas.MAX_LEVEL
	var earned := int(c.stats_log.get(&"renombre",0))%10000 if legend else c.xp
	var need := 10000 if legend else Formulas.xp_to_next(c.level)
	var xp := UiBar.new(UiKit.BRASS, Vector2(600, 16), 10.0)
	xp.set_value(earned,need)
	xp.lag = xp.value
	left.add_child(xp)
	if legend:
		left.add_child(UiKit.title("Legados · elegí uno fuera de combate",UiKit.BODY))
		for i in CharacterStats.LEGACIES.size():
			var perk: Array = CharacterStats.LEGACIES[i]
			var unlocked := CharacterStats.legacy_unlocked(c,i)
			var selected := int(c.stats_log.get(&"legado",0))==i
			var choice := UiKit.button(("✓ " if selected else "")+String(perk[0])+("" if unlocked else " · Rango %d"%perk[1]),func() -> void:
				if GameSession.in_combat or not CharacterStats.legacy_unlocked(c,i):
					return
				c.stats_log[&"legado"] = i
				GameSession.rebuild_stats()
				rebuild())
			choice.disabled = not unlocked or selected or GameSession.in_combat
			left.add_child(choice)
		left.add_child(UiKit.wrap_label("Cacerías diarias · Colmillo de Escarcha en el bosque de día, la Voz sin Rostro de noche y el Custodio de Bronce fuera de las murallas de las Agujas.",UiKit.SMALL))
		left.add_child(UiKit.label("%s - Renombre %d (%d / 10000)"%[Expedition.TITLES[Expedition.title_index()],Expedition.renown_rank(),earned],UiKit.SMALL,UiKit.BRASS))
	else:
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
	var sets := UiKit.button("Conjuntos", func() -> void: UiManager.open(&"conjuntos", {"back": &"personaje"}))
	sets.name = "conjuntos"
	left.add_child(sets)

	var panel := UiFrame.new(30.0, 0.0, false)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(panel)
	var cols := UiKit.hbox(48)
	var now := CharacterStats.build(GameSession.character) # sin los bonos del momento, como el inventario
	var next := _preview()
	var columns := [UiKit.vbox(5), UiKit.vbox(5)]
	for v: VBoxContainer in columns:
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		cols.add_child(v)
	_damage(columns[0], now, next)
	var i := 0
	for group: String in GROUPS:
		var col: VBoxContainer = columns[0 if i == 0 or i == 2 else 1]
		i += 1
		col.add_child(UiKit.title(group))
		col.add_child(UiKit.rule())
		for s: StringName in GROUPS[group]:
			if _foreign(s):
				continue
			var a := now.get_stat(s)
			var b := next.get_stat(s)
			if a == 0.0 and b == 0.0:
				continue
			var line := UiKit.hbox(10)
			line.add_child(UiKit.wrap_label(_stat_label(s), UiKit.SMALL + 1))
			line.add_child(UiKit.label(UiKit.stat_value(s, a), UiKit.SMALL + 1, UiKit.ASH if absf(b - a) > 0.001 else UiKit.BONE, UiKit.bold()))
			if absf(b - a) > 0.001:
				line.add_child(UiKit.label("pasa a " + UiKit.stat_value(s, b), UiKit.SMALL + 1, UiKit.GOOD, UiKit.bold()))
			col.add_child(line)
		col.add_child(UiKit.spacer(Vector2(1, 12)))
	_sets(columns[1])
	panel.add_child(UiKit.scroll(cols))

## El daño de un elemento que tus técnicas no usan no se lista.
static func _foreign(s: StringName) -> bool:
	for e: StringName in SpellFactory.ELEMENTS:
		if s == StringName("dano_%s_pct" % e):
			return e not in TalentService.elements_of(GameSession.character.hero_class)
	return false

static func _stat_label(s: StringName) -> String:
	if GameSession.character.hero_class not in ["", "Arcano"]:
		var mine := {&"poder_magico": "Poder de técnicas", &"dano_hechizo_pct": "Daño de técnicas", &"vel_lanzamiento": "Velocidad de técnicas"}
		if mine.has(s):
			return mine[s]
	return UiKit.class_stat_name(s)

## Cuánto pegás en total y cuánto de eso viene de cada cosa que llevás puesta.
func _damage(col: VBoxContainer, now: StatBlock, next: StatBlock) -> void:
	var c := GameSession.character
	var worn: ItemInstance = c.equipment.get(&"arma_principal")
	var weapon := worn.definition() if worn and not worn.broken() else null
	var a := DamageSheet.of(now, weapon)
	var b := DamageSheet.of(next, weapon)
	col.add_child(UiKit.title("Daño"))
	col.add_child(UiKit.rule())
	var rows: Array = [["golpe", "Golpe de tu arma"], ["segundo", "Por segundo"]]
	if weapon == null or c.hero_class not in ["Guerrero", "Asesino", "Ninja"] or weapon.category in [&"baston", &"varita", &"grimorio"]:
		rows.append(["hechizo", "Hechizo básico"])
	for q: Array in rows:
		var line := UiKit.hbox(10)
		line.add_child(UiKit.wrap_label(q[1], UiKit.SMALL + 1))
		var same := roundi(a[q[0]]) == roundi(b[q[0]])
		line.add_child(UiKit.label(str(roundi(a[q[0]])), UiKit.SMALL + 1, UiKit.BONE if same else UiKit.ASH, UiKit.bold()))
		if not same:
			line.add_child(UiKit.label("pasa a %d" % roundi(b[q[0]]), UiKit.SMALL + 1, UiKit.GOOD, UiKit.bold()))
		col.add_child(line)
	var parts := DamageSheet.by_piece(c).filter(func(p: Dictionary) -> bool: return p.golpe >= 0.5 or p.hechizo >= 0.5)
	if not parts.is_empty():
		col.add_child(UiKit.spacer(Vector2(1, 4)))
		col.add_child(UiKit.label("Qué suma cada cosa (golpe / magia)" if c.hero_class in ["", "Arcano"] else "Qué suma cada cosa (golpe / técnica)", UiKit.SMALL, UiKit.ASH))
		for p: Dictionary in parts:
			var it: ItemInstance = p.item
			var line := UiKit.hbox(10)
			line.add_child(UiKit.wrap_label(it.display_name(), UiKit.SMALL, UiKit.RARITY.get(it.rarity, UiKit.BONE)))
			line.add_child(UiKit.label("+%d / +%d" % [maxi(0, roundi(p.golpe)), maxi(0, roundi(p.hechizo))], UiKit.SMALL, UiKit.BONE, UiKit.bold()))
			col.add_child(line)
	col.add_child(UiKit.spacer(Vector2(1, 12)))

func _sets(col: VBoxContainer) -> void:
	var mine: Array = Database.all(&"collection").filter(func(s: CollectionDefinition) -> bool: return U.pieces_worn(s) > 0)
	if mine.is_empty():
		return
	mine.sort_custom(func(a: CollectionDefinition, b: CollectionDefinition) -> bool: return U.pieces_worn(a) > U.pieces_worn(b))
	col.add_child(UiKit.title("Conjuntos"))
	col.add_child(UiKit.rule())
	for s: CollectionDefinition in mine:
		U.set_block(col, s, false)
		col.add_child(UiKit.spacer(Vector2(1, 8)))
