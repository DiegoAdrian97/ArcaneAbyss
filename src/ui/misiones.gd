extends UiScreen
## Quest diary: main, side and contracts; steps, progress, tracking, choices. Also the notice board.

const U := preload("res://src/ui/ui2.gd")
const TABS := [[&"principales", "Principales"], [&"secundarias", "Secundarias"], [&"contratos", "Contratos"]]

var tab := &"principales"
var selected: StringName

func _init() -> void:
	title = "Diario"

func setup(d: Dictionary) -> void:
	super(d)
	if d.get("tablon", false):
		title = "Tablón de contratos"
		tab = &"contratos"
	else:
		var active := QuestService.active_quests()
		if not active.is_empty():
			selected = active[0]
			tab = _kind(Database.get_def(&"quest", selected) as QuestDefinition)
	tab = StringName(d.get("tab", tab))

static func _kind(q: QuestDefinition) -> StringName:
	if q == null:
		return &"secundarias"
	return &"contratos" if q.repeatable else (&"principales" if q.main else &"secundarias")

## Quests listed in the current tab: active first, then offered contracts, then finished.
func listed() -> Array[StringName]:
	var active: Array[StringName] = []
	var done: Array[StringName] = []
	for id: StringName in GameSession.character.quests:
		var q := Database.get_def(&"quest", id) as QuestDefinition
		if q and _kind(q) == tab:
			(done if QuestService.state(id) == &"completada" else active).append(id)
	if tab == &"contratos":
		for id: Variant in data.get("contratos", []):
			if not active.has(StringName(id)):
				done.erase(StringName(id))
				active.append(StringName(id))
	active.append_array(done)
	# El tablón muestra también lo que todavía no se puede tomar, para que no parezca roto.
	if tab == &"contratos" and data.get("tablon", false):
		for q: QuestDefinition in Database.all(&"quest"):
			if q.repeatable and not active.has(q.id) and QuestService.state(q.id) == &"":
				active.append(q.id)
	return active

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
	if GameSession.resource(&"mineral") < 30:
		return
	GameSession.add_resource(&"mineral", -30, true)
	QuestService.notify(&"interact", &"entrega_mineral")
	UiKit.sound(&"aceptar")
	rebuild()

func _fill() -> void:
	body.add_child(U.tabs(TABS, tab, func(t: StringName) -> void:
		tab = t
		selected = &""
		rebuild()))
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var left := U.panel(0.55, 18.0)
	row.add_child(left[0])
	var right := U.panel(1.0, 36.0)
	row.add_child(right[0])
	var list := listed()
	if list.is_empty():
		left[1].add_child(U.empty({&"principales": "La historia todavía no te encontró.",
			&"secundarias": "Nadie te pidió nada. Disfrutalo.", &"contratos": "Sin contratos. Mirá el tablón."}[tab]))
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
	_detail(right[1], selected)

func _detail(col: VBoxContainer, id: StringName) -> void:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	var state := QuestService.state(id)
	col.add_child(UiKit.wrap_label(q.display_name, UiKit.H2, UiKit.BONE, 0.0, UiKit.display()))
	var meta := PackedStringArray()
	if q.region != &"":
		meta.append(UiKit.REGION_NAMES.get(q.region, String(q.region).capitalize()))
	meta.append("nivel sugerido %d" % q.level)
	col.add_child(UiKit.label(", ".join(meta), UiKit.SMALL, UiKit.ASH))
	col.add_child(UiKit.wrap_label(q.description, UiKit.BODY, UiKit.BONE, 0.0, UiKit.italic()))
	col.add_child(UiKit.rule())
	var current := int(GameSession.character.quests.get(id, {}).get(&"step", 0))
	if state == &"completada":
		current = q.steps.size()
	for i in q.steps.size():
		# Future steps stay unwritten.
		if state == &"" or i > current:
			break
		var s := q.steps[i]
		var now := i == current and state == &"activa"
		var count := ""
		if s.count > 1:
			count = "  %d/%d" % [QuestService.progress(id) if now else s.count, s.count]
		col.add_child(UiKit.wrap_label(("◇ " if now else "◆ ") + _keys(s.text) + count, UiKit.BODY, UiKit.BONE if now else UiKit.ASH))
		if now and s.hint != "":
			col.add_child(UiKit.wrap_label(_keys(s.hint), UiKit.SMALL, UiKit.BRASS))
		if now and s.type == &"choice":
			col.add_child(UiKit.wrap_label("Se decide hablando, y no se deshace.", UiKit.SMALL, UiKit.ASH))
			for o: Dictionary in s.options:
				col.add_child(U.action("op_%s" % o.id, String(o.get("text", o.id)), _choose.bind(id, StringName(o.id), String(o.get("text", o.id)))))
	_choice_made(col, q)
	col.add_child(UiKit.title("Recompensa", UiKit.BODY + 2))
	col.add_child(UiKit.wrap_label(reward_text(q.rewards), UiKit.SMALL + 1, UiKit.BONE))
	if state == &"eleccion":
		col.add_child(UiKit.wrap_label("Elegí una:", UiKit.BODY, UiKit.BRASS))
		for o: Dictionary in q.reward_choices:
			col.add_child(U.action("premio_%s" % o.id, "%s (%s)" % [o.get("text", o.id), reward_text(o.get("rewards", {}))], func() -> void:
				QuestService.claim_reward(id, StringName(o.id))
				rebuild()))
	elif state == &"activa":
		var step := QuestService.current_step(id)
		if data.get("tablon", false) and step and step.target == &"entrega_mineral":
			col.add_child(U.action("entregar", "Entregar 30 de mineral", deliver_ore,
				"" if GameSession.resource(&"mineral") >= 30 else "Te falta mineral."))
		var tracked := QuestService.active_quests()[0] == id
		col.add_child(U.action("seguir", "Siguiéndola" if tracked else "Seguir esta misión", track.bind(id), "Ya la estás siguiendo." if tracked else ""))
	elif state == &"" or (q.repeatable and data.get("tablon", false) and QuestService.can_start(id)):
		var why := locked_reason(q)
		if why != "":
			col.add_child(UiKit.wrap_label(why, UiKit.BODY, UiKit.ASH))
		col.add_child(U.action("aceptar", "Tomar el contrato", accept.bind(id), why))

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

static func reward_text(r: Dictionary) -> String:
	var parts := PackedStringArray()
	if r.has("xp"):
		parts.append("%d de experiencia" % int(r.xp))
	for id: Variant in r.get("resources", {}):
		parts.append("%d %s" % [int(r.resources[id]), U.res_name(StringName(id)).to_lower()])
	for i: Variant in r.get("items", []):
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
