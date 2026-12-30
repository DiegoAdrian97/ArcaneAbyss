extends UiScreen
var choices := {}
var amount: SpinBox
var summary: Label
var confirm_button: Button
var tx := ""

func _init() -> void:
	title = "Comercio entre compañeros"
	dim = 0.85

func _fill() -> void:
	choices.clear()
	var row := UiKit.hbox(32)
	body.add_child(row)
	var left := UiKit.vbox(8)
	left.custom_minimum_size.x = 450
	row.add_child(left)
	left.add_child(UiKit.title("Tu mochila"))
	left.add_child(UiKit.wrap_label("Elegí hasta 8 objetos. Se intercambia la pila completa. El equipo puesto y los objetos favoritos quedan protegidos.",UiKit.SMALL,UiKit.ASH,450))
	var list := UiKit.vbox(4)
	var scroll := UiKit.scroll(list)
	scroll.custom_minimum_size = Vector2(450,330)
	left.add_child(scroll)
	for it: ItemInstance in GameSession.character.inventory:
		if not Coop.trade._allowed_item(it):
			continue
		var check := CheckBox.new()
		var def := it.definition()
		check.text = "%s × %d" % [def.display_name,it.count]
		var details := PackedStringArray(["Nivel %d · %s" % [it.level,it.rarity]])
		for stat: StringName in it.stat_totals():
			details.append(UiKit.stat_name(stat)+" "+UiKit.stat_value(stat,it.stat_totals()[stat],false))
		check.tooltip_text = "\n".join(details)
		check.disabled = Coop.trade.locked()
		check.toggled.connect(func(on: bool) -> void:
			if on:
				if choices.size()>=8:
					check.set_pressed_no_signal(false)
					return
				choices[it.uid] = true
			else:
				choices.erase(it.uid))
		list.add_child(check)
	left.add_child(UiKit.label("Oro que ofrecés"))
	amount = SpinBox.new()
	amount.min_value = 0
	amount.max_value = GameSession.resource(&"oro")
	amount.step = 1
	amount.editable = not Coop.trade.locked()
	left.add_child(amount)
	left.add_child(UiKit.button("Actualizar mi oferta",_offer))
	var right := UiKit.vbox(12)
	right.custom_minimum_size.x = 450
	row.add_child(right)
	summary = UiKit.wrap_label("",UiKit.BODY,UiKit.BONE,450)
	right.add_child(summary)
	confirm_button = UiKit.button("Confirmar esta oferta",_confirm)
	right.add_child(confirm_button)
	right.add_child(UiKit.button("Cancelar intercambio",func() -> void: Coop.trade.cancel()))
	right.add_child(UiKit.button("Volver",close))
	if not Coop.trade.changed.is_connected(_refresh):
		Coop.trade.changed.connect(_refresh)
	_refresh()

func _offer() -> void:
	Coop.trade.offer(choices.keys(),int(amount.value))

func _confirm() -> void:
	Coop.trade.confirm()

func _describe(offer: Dictionary) -> String:
	var text := "%d de oro" % int(offer.get("gold",0))
	for row: Dictionary in offer.get("items",[]):
		var d := Database.get_def(&"item",StringName(row.base_id)) as ItemDefinition
		text += "\n%s × %d · Nv. %d · %s" % [d.display_name if d else row.base_id,row.count,row.level,row.rarity]
	return text

func _refresh() -> void:
	if not is_instance_valid(summary):
		return
	var t: Node = Coop.trade
	if t.locked():
		summary.text = "Confirmando y guardando el intercambio.\nSi se corta la conexión, volvé a entrar con el anfitrión original para recuperar la operación."
		confirm_button.disabled = true
		return
	if t.active.is_empty():
		summary.text = t.message if t.message!="" else "No hay un intercambio activo. Acercate a un compañero y elegí Comerciar desde Cooperativo."
		confirm_button.disabled = true
		return
	var d: Dictionary = t.active
	if tx!=d.id:
		tx = d.id
		amount.value = 0
		choices.clear()
	summary.text = "Entregás\n%s\n\nRecibís\n%s\n\n%s\n%s" % [_describe(d.mine),_describe(d.theirs),"Tu confirmación registrada" if d.accepted else "Revisá y confirmá la oferta","Compañero confirmó" if d.peer_accepted else "Esperando al compañero"]
	confirm_button.disabled = d.accepted or d.phase!="offer"
