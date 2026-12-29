extends UiScreen
## Expedition briefing: stratum, depth and modifiers, with every rule and reward before going in.

const U := preload("res://src/ui/ui2.gd")

var stratum: StringName
var depth := 1
var rank := 0
var ritual := 0
var modifiers: Array[StringName] = []

func _init() -> void:
	title = "Expedición"

func setup(d: Dictionary) -> void:
	super(d)
	var list := strata()
	if stratum == &"" and not list.is_empty():
		stratum = list[0].id
	depth = max_depth()

func strata() -> Array:
	var out: Array = data.get("estratos", Database.all(&"stratum")).duplicate()
	out.sort_custom(func(a: StratumDefinition, b: StratumDefinition) -> bool: return a.index < b.index)
	return out

func max_depth() -> int:
	return maxi(1, int(data.get("profundidad_max", GameSession.world.max_depth + 1)))

func reward_mult() -> float:
	var total := float(Expedition.REWARD[rank])
	for m in Expedition.modifier_defs(modifiers):
		total += m.reward_mult - 1.0
	return total

func _fill() -> void:
	var row := UiKit.hbox(24)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var left := U.panel(0.7, 18.0)
	row.add_child(left[0])
	left[1].add_child(UiKit.title("Estrato"))
	for s: StratumDefinition in strata():
		var b := UiKit.button("%d. %s" % [s.index, s.display_name], func() -> void:
			stratum = s.id
			rebuild(), true)
		b.name = "s_" + s.id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.toggle_mode = true
		b.button_pressed = s.id == stratum
		left[1].add_child(b)
	left[1].add_child(UiKit.title("Profundidad"))
	var step := UiKit.hbox(14)
	step.add_child(U.action("menos", "−", _deeper.bind(-1), "Ya es la primera." if depth <= 1 else ""))
	step.add_child(UiKit.label(str(depth), UiKit.H2, UiKit.BONE, UiKit.bold()))
	step.add_child(U.action("mas", "+", _deeper.bind(1), "Primero salí con vida de la anterior." if depth >= max_depth() else ""))
	left[1].add_child(step)
	left[1].add_child(UiKit.button("Dificultad · " + Expedition.TIERS[rank], func() -> void:
		rank = (rank + 1) % 4
		rebuild()))
	left[1].add_child(UiKit.wrap_label("Vida ×%.2f · Daño ×%.2f" % [Expedition.HEALTH[rank] * Expedition.scaling(0, depth, rank), Expedition.DAMAGE[rank] * sqrt(Expedition.scaling(0, depth, rank))], UiKit.SMALL))
	left[1].add_child(UiKit.button(["Jefe habitual · cambiar", "Ritual · 3 fragmentos de runa", "Ritual · 8 esencias"][ritual], func() -> void:
		ritual = (ritual + 1) % Expedition.RITUALS.size()
		rebuild()))
	var history: Array = GameSession.character.stats_log.get(&"runs", [])
	if history.size():
		left[1].add_child(UiKit.title("Historial", UiKit.BODY))
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size.y = 100
		left[1].add_child(scroll)
		var log_box := UiKit.vbox(5)
		scroll.add_child(log_box)
		for run: Array in history:
			log_box.add_child(UiKit.label("%s · %s · %s\n%ds · %d muertes · %d daño" % [run[0], run[1], "Victoria" if run[5] else "Salida", run[2], run[3], run[4]], UiKit.SMALL))

	var mid := U.panel(1.0, 18.0)
	row.add_child(mid[0])
	mid[1].add_child(UiKit.title("Condiciones"))
	var defs: Array = data.get("modificadores", Database.all(&"modifier"))
	for m: ExpeditionModifierDefinition in defs:
		var on := modifiers.has(m.id)
		if m.id == Expedition.weekly():
			mid[1].add_child(UiKit.wrap_label("Semanal · activá esta condición y vencé sin morir en Heroica o superior para ganar el Sello del Cénit.", UiKit.SMALL, UiKit.BRASS))
		var b := UiKit.button("%s %s  +%d %%" % ["◆" if on else "◇", m.display_name, roundi((m.reward_mult - 1.0) * 100.0)], toggle.bind(m.id), true)
		b.name = "mod_" + m.id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.toggle_mode = true
		b.button_pressed = on
		b.tooltip_text = m.description
		mid[1].add_child(b)
		mid[1].add_child(UiKit.wrap_label(m.description, UiKit.SMALL - 2, UiKit.BONE if on else UiKit.ASH))

	var right := UiKit.vbox(12)
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.0
	row.add_child(right)
	var p := U.panel(1.0, 24.0)
	right.add_child(p[0])
	var col: VBoxContainer = p[1]
	var s := Database.get_def(&"stratum", stratum) as StratumDefinition
	if s == null:
		col.add_child(U.empty("El Abismo no responde."))
		return
	col.add_child(UiKit.title("Reglas"))
	for rule in Expedition.rules(stratum, depth, modifiers):
		col.add_child(UiKit.wrap_label(rule, UiKit.SMALL + 1))
	col.add_child(UiKit.rule())
	col.add_child(UiKit.title("Recompensas"))
	col.add_child(U.line("Oro y materiales", "×%s" % ("%.2f" % reward_mult()).replace(".", ","), UiKit.GOOD))
	if not s.resources.is_empty():
		col.add_child(UiKit.wrap_label("Se junta: " + ", ".join(s.resources.map(func(r: StringName) -> String:
			return U.res_name(r).to_lower())), UiKit.SMALL, UiKit.ASH))
	var boss := Database.get_def(&"enemy", Expedition.RITUALS[ritual] if ritual else s.boss) as EnemyDefinition
	col.add_child(U.line("Al fondo", boss.display_name if boss else "Algo sin nombre"))
	var go := U.action("entrar", "Entrar", enter, "" if data.has("portal") else "Necesitás un umbral.")
	go.add_theme_font_override(&"font", UiKit.display())
	go.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H3))
	right.add_child(go)
	if GameSession.character.level >= 100 and data.get("portal") is ExpeditionGate:
		var floor_id := Expedition.next_floor()
		var title_id := Expedition.title_index()
		var points := int(GameSession.character.stats_log.get(&"renombre",0))
		right.add_child(UiKit.button("Renombre %d · %s"%[Expedition.renown_rank(),Expedition.TITLES[title_id]],func() -> void:
			Expedition.change_title()
			rebuild()))
		right.add_child(UiKit.wrap_label("%d / 10 000 · Pulsá para cambiar de título. Rangos 1, 3, 6 y 10. Cacería nocturna en la Arboleda de las Ofrendas."%(points%10000),UiKit.SMALL))
		var scale_factor := Expedition.scaling(floor_id, depth, 3)
		right.add_child(UiKit.button("Torre infinita · Piso %d" % floor_id, func() -> void:
			data.portal.begin(stratum, depth, modifiers.duplicate(), 3, 0, true)))
		right.add_child(UiKit.wrap_label("Abismal · Jefe habitual · Vida ×%.2f · Daño ×%.2f. Derrotalo y salí con vida para habilitar el siguiente piso." % [Expedition.HEALTH[3] * scale_factor, Expedition.DAMAGE[3] * sqrt(scale_factor)], UiKit.SMALL))

func _deeper(by: int) -> void:
	depth = clampi(depth + by, 1, max_depth())
	rebuild()

func toggle(id: StringName) -> void:
	if modifiers.has(id):
		modifiers.erase(id)
	else:
		modifiers.append(id)
	rebuild()

func enter() -> void:
	var gate: Object = data.get("portal")
	if is_instance_valid(gate):
		if gate is ExpeditionGate:
			gate.call(&"begin", stratum, depth, modifiers.duplicate(), rank, ritual)
		else:
			gate.call(&"begin", stratum, depth, modifiers.duplicate())
