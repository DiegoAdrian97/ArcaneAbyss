extends UiScreen
## Crafting by station, work on your own gear, and professions.

const U := preload("res://src/ui/ui2.gd")
const STATIONS := {&"yunque": "Forja", &"mesa_encantamiento": "Encantamiento", &"mesa_alquimia": "Alquimia",
	&"banco_carpintero": "Carpintería"}
const SERVICE_STATION := {&"herreria": &"yunque", &"encantamiento": &"mesa_encantamiento", &"alquimia": &"mesa_alquimia",
	&"reparar": &"reparar", &"mejoras": &"yunque"}
const PROF_NAMES := {&"herreria": "Herrería", &"encantamiento": "Encantamiento", &"alquimia": "Alquimia", &"construccion": "Construcción"}
const ERRORS := {&"bloqueada": "Todavía no sabés hacerlo.", &"estacion": "Se hace en otra estación.", &"nivel_oficio": "Te falta nivel de oficio.",
	&"ya_conocida": "Ya tenés esa runa.", &"falta_objeto": "Te falta el objeto base.", &"recursos": "No te alcanzan los materiales.",
	&"inventario_lleno": "No hay lugar en el inventario.", &"maximo": "Ya está al máximo.", &"sin_opciones": "No hay otro afijo posible.",
	&"sano": "No está dañado."}

var tab: StringName = &"yunque"
## Stations usable here; empty = all (opened without a place).
var here: Array[StringName] = []
var _recipe: StringName
var _uid := ""
var _detail: VBoxContainer

func _init() -> void:
	title = "Artesanía"

func setup(d: Dictionary) -> void:
	super(d)
	if d.has("station"):
		here = [StringName(d.station)]
		if here[0] == &"yunque":
			here.append(&"reparar")
	for s: Variant in d.get("servicios", []):
		if SERVICE_STATION.has(StringName(s)):
			here.append(SERVICE_STATION[StringName(s)])
	if not here.is_empty() and STATIONS.has(here[0]):
		tab = here[0]
	elif not here.is_empty():
		tab = &"equipo"
	if d.get("servicios", []).any(func(s: Variant) -> bool: return StringName(s) == &"mejoras"): # el que mejora armaduras va derecho a tu equipo
		tab = &"equipo"
	tab = StringName(d.get("tab", tab))

func _can_use(station: StringName) -> bool:
	return here.is_empty() or here.has(station)

func _fill() -> void:
	var tabs: Array = []
	for s: StringName in STATIONS:
		tabs.append([s, STATIONS[s]])
	tabs.append([&"equipo", "Tu equipo"])
	tabs.append([&"oficios", "Oficios"])
	body.add_child(U.tabs(tabs, tab, func(t: StringName) -> void:
		tab = t
		rebuild()))
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	match tab:
		&"equipo": _gear(row)
		&"oficios": _professions(row)
		_: _recipes(row)
	body.add_child(_purse())

func _purse() -> Control:
	var row := U.flow(24)
	for id: StringName in GameSession.character.resources:
		if GameSession.resource(id) > 0:
			row.add_child(UiKit.label("%s %d" % [U.res_name(id), GameSession.resource(id)], UiKit.SMALL, UiKit.ASH, UiKit.bold()))
	return row

func recipes() -> Array:
	var out := Database.all(&"recipe").filter(func(r: RecipeDefinition) -> bool: return r.station == tab and CraftingService.is_unlocked(r))
	out.sort_custom(func(a: RecipeDefinition, b: RecipeDefinition) -> bool: return [a.level_req, a.display_name] < [b.level_req, b.display_name])
	return out

func _station_of(r: RecipeDefinition) -> StringName:
	return r.station if _can_use(r.station) else &"ninguna"

func _recipes(row: HBoxContainer) -> void:
	var left := U.panel(0.75, 16.0)
	row.add_child(left[0])
	var right := U.panel(1.0, 30.0)
	row.add_child(right[0])
	_detail = right[1]
	var list := recipes()
	if list.is_empty():
		left[1].add_child(U.empty("Ninguna receta para esta estación."))
		return
	if not list.any(func(r: RecipeDefinition) -> bool: return r.id == _recipe):
		_recipe = list[0].id
	for r: RecipeDefinition in list:
		var b := UiKit.button(r.display_name, func() -> void:
			_recipe = r.id
			_show_recipe(), true)
		b.name = "r_" + r.id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if CraftingService.can_craft(r.id, _station_of(r)) != &"":
			b.add_theme_color_override(&"font_color", UiKit.ASH)
		b.focus_entered.connect(func() -> void:
			_recipe = r.id
			_show_recipe())
		left[1].add_child(b)
	_show_recipe()

func _show_recipe() -> void:
	var r := Database.get_def(&"recipe", _recipe) as RecipeDefinition
	if r == null:
		return
	U.clear(_detail)
	_detail.add_child(UiKit.wrap_label(r.display_name, UiKit.H2, UiKit.BONE, 0.0, UiKit.display()))
	_detail.add_child(UiKit.label("%s nivel %d, da %d de experiencia" % [PROF_NAMES[r.profession], r.level_req, r.xp], UiKit.SMALL, UiKit.ASH))
	if r.description != "":
		_detail.add_child(UiKit.wrap_label(r.description, UiKit.SMALL + 1, UiKit.ASH, 0.0, UiKit.italic()))
	var item := Database.get_def(&"item", r.output_item) as ItemDefinition
	if item:
		var big := UiIcon.item(item, 112.0)
		big.size_flags_horizontal = SIZE_SHRINK_CENTER
		_detail.add_child(big)
		_detail.add_child(U.line("Produce", "%s%s, %s" % [item.display_name, " ×%d" % r.output_count if r.output_count > 1 else "",
			String(UiKit.RARITY_NAMES[r.output_rarity]).to_lower()], UiKit.RARITY[r.output_rarity]))
		for s: StringName in item.base_stats:
			_detail.add_child(U.line(UiKit.stat_name(s), UiKit.stat_value(s, item.base_stats[s], true) + " de base"))
	var base := Database.get_def(&"item", r.input_item) as ItemDefinition
	if base:
		_detail.add_child(U.line("Consume", base.display_name, UiKit.GOOD if InventoryService.count_of(r.input_item) > 0 else UiKit.BAD))
	_detail.add_child(UiKit.title("Necesitás", UiKit.BODY))
	_detail.add_child(U.cost_row(CraftingService.effective_cost(r.cost, r.profession)))
	var err := CraftingService.can_craft(r.id, _station_of(r))
	var why: String = "" if err == &"" else ERRORS.get(err, "No se puede.")
	if not _can_use(r.station):
		why = "Se hace en: %s." % STATIONS.get(r.station, r.station)
	_detail.add_child(U.action("fabricar", "Fabricar", craft.bind(r.id), why))
	if why != "":
		_detail.add_child(UiKit.wrap_label(why, UiKit.SMALL, UiKit.BAD))

func craft(id: StringName) -> void:
	var r := Database.get_def(&"recipe", id) as RecipeDefinition
	_report(CraftingService.craft(id, _station_of(r)), "Hecho: " + r.display_name)

func _report(err: StringName, done: String) -> void:
	if err != &"":
		U.fail(ERRORS.get(err, "No se puede."))
		return
	UiKit.sound(&"equipar")
	EventBus.toast.emit(done, &"bien")
	rebuild()

## Equipped first, then whatever in the bag has a slot.
func gear() -> Array:
	var out: Array = GameSession.character.equipment.values()
	out.append_array(GameSession.character.inventory.filter(func(i: ItemInstance) -> bool:
		return i.definition() and i.definition().slot != &""))
	return out

func _gear(row: HBoxContainer) -> void:
	var list := gear()
	var left := UiKit.vbox(12)
	left.custom_minimum_size.x = 6 * 96 + 16
	row.add_child(left)
	if not list.is_empty():
		left.add_child(UiKit.scroll(U.item_grid(list, "g", 6, 0, func(i: ItemInstance) -> void:
			if i:
				_uid = i.uid
				_show_gear(), func(i: ItemInstance) -> void:
			_uid = i.uid
			_show_gear())))
	var total := CraftingService.repair_all_cost()
	var why := "" if _can_use(&"reparar") else "Se repara en la forja o con un herrero."
	if total == 0:
		why = "No hay nada roto ni gastado."
	left.add_child(U.action("reparar_todo", "Reparar todo (%d oro)" % total, func() -> void:
		_report(CraftingService.repair_all(), "Todo reparado"), why))
	var p := U.panel(1.0, 26.0)
	_detail = p[1]
	row.add_child(p[0])
	if list.is_empty():
		_detail.add_child(U.empty("Ni una pieza de equipo para trabajar."))
		return
	if not list.any(func(i: ItemInstance) -> bool: return i.uid == _uid):
		_uid = list[0].uid
	_show_gear()

func _show_gear() -> void:
	var it := InventoryService.find(_uid)
	if it == null or not is_instance_valid(_detail):
		return
	U.clear(_detail)
	U.item_card(_detail, it, false)
	var uid := it.uid
	_detail.add_child(UiKit.rule())
	_detail.add_child(UiKit.title("Mejorar a +%d" % mini(it.upgrade + 1, Formulas.MAX_UPGRADE), UiKit.BODY))
	var why := "" if _can_use(&"yunque") else "Se mejora en la forja."
	if it.upgrade >= Formulas.MAX_UPGRADE:
		why = ERRORS[&"maximo"]
	else:
		var cost := CraftingService.effective_cost(Formulas.upgrade_cost(it.upgrade, it.level), &"herreria")
		_detail.add_child(U.cost_row(cost))
		if why == "" and not GameSession.can_afford(cost):
			why = ERRORS[&"recursos"]
	_detail.add_child(U.action("mejorar", "Mejorar", func() -> void: _report(CraftingService.upgrade(uid), "Mejorado"), why))
	if not CraftingService.runes(it).is_empty():
		_detail.add_child(UiKit.title("Encantar · una runa por pieza", UiKit.BODY))
		_detail.add_child(U.cost_row({&"oro": 50 + it.level * 5}))
		for stat: StringName in CraftingService.runes(it):
			var reason := "" if _can_use(&"mesa_encantamiento") else "Requiere mesa de encantamiento"
			if stat == it.enchant:
				reason = "Ya aplicada"
			var caption := ("Reemplazar por " if it.enchant != &"" else "Aplicar ") + UiKit.stat_name(stat) + " +5"
			_detail.add_child(U.action("runa_" + stat, caption, func() -> void: _report(CraftingService.enchant(uid, stat), "Encantado"), reason))
	if not it.affixes.is_empty():
		_detail.add_child(UiKit.title("Reforjar un afijo", UiKit.BODY))
		var cost := CraftingService.effective_cost(Formulas.reroll_cost(it.level, it.rerolls), &"encantamiento")
		_detail.add_child(U.cost_row(cost))
		var no := "" if _can_use(&"mesa_encantamiento") else "Se reforja en la mesa de encantamiento."
		if no == "" and not GameSession.can_afford(cost):
			no = ERRORS[&"recursos"]
		for i in it.affixes.size():
			var a := Database.get_def(&"affix", it.affixes[i].id) as AffixDefinition
			var label := "%s %s" % [UiKit.stat_name(a.stat), UiKit.stat_value(a.stat, float(it.affixes[i].get("value", 0.0)), true)]
			_detail.add_child(U.action("afijo_%d" % i, label, func() -> void:
				_report(CraftingService.reroll(uid, i), "Afijo reforjado"), no))
	var actions := U.flow()
	var fix := CraftingService.repair_cost(it)
	if fix > 0:
		actions.add_child(U.action("reparar", "Reparar (%d oro)" % fix, func() -> void:
			_report(CraftingService.repair(uid), "Reparado"),
			"" if _can_use(&"reparar") and GameSession.resource(&"oro") >= fix else "No acá, o no te alcanza el oro."))
	if GameSession.character.inventory.has(it):
		actions.add_child(U.action("desmontar", "Desmontar", func() -> void:
			UiKit.confirm(self, "¿Desmontar %s? No se puede deshacer." % it.display_name(), "Desmontar", func() -> void:
				var y := InventoryService.dismantle(uid)
				_report(&"" if not y.is_empty() else &"no", "Desmontaste: " + U.cost_text(y))),
			"Es un favorito." if it.favorite else ""))
	_detail.add_child(actions)

func _professions(row: HBoxContainer) -> void:
	var p := U.panel(1.0, 36.0)
	row.add_child(p[0])
	var col: VBoxContainer = p[1]
	var c := GameSession.character
	var fee := CraftingService.specialization_cost()
	col.add_child(UiKit.wrap_label("La especialización abarata un 25 %% los materiales de un oficio. Se elige en la aldea; %s." %
		("la primera es gratis" if fee == 0 else "cambiar cuesta %d de oro" % fee), UiKit.SMALL + 1, UiKit.ASH))
	for prof: StringName in CraftingService.PROFESSIONS:
		var level := CraftingService.profession_level(prof)
		var line := UiKit.hbox(20)
		var name_l := UiKit.title(PROF_NAMES[prof])
		name_l.custom_minimum_size.x = 340
		line.add_child(name_l)
		var xp := "máximo" if level >= Formulas.MAX_PROFESSION else "%d / %d" % [c.professions[prof][&"xp"], Formulas.profession_xp_to_next(level)]
		var info := UiKit.label("Nivel %d, experiencia %s" % [level, xp], UiKit.BODY, UiKit.BONE, UiKit.bold())
		info.size_flags_horizontal = SIZE_EXPAND_FILL
		line.add_child(info)
		var mine := c.specialization == prof
		var why := "Es tu especialización." if mine else ""
		if not mine and not TalentService.can_respec():
			why = "Solo en la aldea, fuera de combate."
		elif not mine and GameSession.resource(&"oro") < fee:
			why = "No te alcanza el oro."
		line.add_child(U.action("esp_" + prof, "Especialidad" if mine else "Especializarte", specialize.bind(prof), why))
		col.add_child(line)

func specialize(prof: StringName) -> void:
	if not CraftingService.set_specialization(prof):
		U.fail("No se puede ahora.")
		return
	rebuild()
