extends UiScreen
## Merchant: buy, sell (with quantity) and buy back.

const U := preload("res://src/ui/ui2.gd")

# shortcut: buyback lives for the session only; move it to WorldState if it has to survive a reload.
static var sold: Array[ItemInstance] = []

var tab := &"comprar"
var npc: StringName
var quantity := 1
var _picked: ItemInstance
var _detail: VBoxContainer

func _init() -> void:
	title = "Comercio"

func setup(d: Dictionary) -> void:
	super(d)
	npc = StringName(d.get("npc", ""))
	tab = StringName(d.get("tab", tab))
	var def := Database.get_def(&"npc", npc) as NpcDefinition
	if def:
		title = def.display_name

func items() -> Array:
	match tab:
		&"vender": return GameSession.character.inventory.duplicate()
		&"recomprar": return sold.duplicate()
	return InventoryService.merchant_stock(npc)

func _fill() -> void:
	var def := Database.get_def(&"npc", npc) as NpcDefinition
	var bar := U.tabs([[&"comprar", "Comprar"], [&"vender", "Vender"], [&"recomprar", "Recomprar"]], tab, func(t: StringName) -> void:
		tab = t
		_picked = null
		rebuild())
	if def and not def.services.is_empty():
		bar.add_child(U.action("tab_taller", "Taller", func() -> void:
			UiManager.open(&"artesania", {"npc": npc, "servicios": def.services})))
	body.add_child(bar)
	var bloc := InventoryService.merchant_bloc(npc)
	var mood := Market.says()
	if Factions.standing(bloc) != 0:
		mood += " La %s %s." % [bloc, "te hace precio" if Factions.standing(bloc) > 0 else "te cobra de más"]
	body.add_child(UiKit.wrap_label("«%s»" % mood, UiKit.SMALL, UiKit.ASH))
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var list := items()
	if _picked and not list.any(func(i: ItemInstance) -> bool: return i.uid == _picked.uid):
		_picked = null
	if _picked == null and not list.is_empty():
		_picked = list[0]
	elif _picked:
		for i: ItemInstance in list:
			if i.uid == _picked.uid:
				_picked = i
	var left := UiKit.vbox(12)
	left.custom_minimum_size.x = 8 * 96 + 16
	row.add_child(left)
	if list.is_empty():
		left.add_child(U.empty({&"comprar": "No queda nada. Volvé mañana.", &"vender": "No tenés nada para vender.",
			&"recomprar": "No vendiste nada todavía."}[tab]))
	else:
		left.add_child(UiKit.scroll(U.item_grid(list, "c", 8, 40, _pick, func(_i: ItemInstance) -> void: trade())))
	if tab == &"vender":
		var junk := list.filter(func(i: ItemInstance) -> bool: return i.junk and not i.favorite)
		if not junk.is_empty():
			var worth := 0
			for i: ItemInstance in junk:
				worth += InventoryService.sell_value(i) * i.count
			left.add_child(U.action("vender_basura", "Vender la basura (%d oro)" % worth, sell_junk))
	var p := U.panel(1.0, 26.0)
	_detail = p[1]
	row.add_child(p[0])
	_show()
	body.add_child(UiKit.label("Tu oro: %d · %s · Día %d" % [GameSession.resource(&"oro"), InventoryService.merchant_bloc(npc), GameSession.world.day], UiKit.BODY, UiKit.BONE, UiKit.bold()))
	hint("Enter", {&"comprar": "Comprar", &"vender": "Vender", &"recomprar": "Recomprar"}[tab])

func _pick(it: ItemInstance) -> void:
	if it == null:
		return
	if _picked == null or _picked.uid != it.uid:
		quantity = 1
	_picked = it
	_show()

## Gold for the current selection and quantity.
func price() -> int:
	if _picked == null:
		return 0
	match tab:
		&"comprar": return InventoryService.market_price(npc, _picked)
		&"vender": return InventoryService.sell_value(_picked) * quantity
	return InventoryService.sell_value(_picked) * _picked.count

func _why_not() -> String:
	if tab == &"vender":
		return "Es un favorito." if _picked.favorite else ""
	return "No te alcanza el oro." if GameSession.resource(&"oro") < price() else ""

func _show() -> void:
	if not is_instance_valid(_detail):
		return
	U.clear(_detail)
	if _picked == null:
		return
	quantity = clampi(quantity, 1, maxi(1, _picked.count))
	U.item_card(_detail, _picked, tab != &"vender")
	_detail.add_child(UiKit.rule())
	if tab == &"vender" and _picked.count > 1:
		var q := UiKit.hbox(12)
		q.add_child(UiKit.label("Cantidad", UiKit.BODY, UiKit.ASH))
		q.add_child(U.action("menos", "−", _step.bind(-1)))
		q.add_child(UiKit.label("%d / %d" % [quantity, _picked.count], UiKit.BODY, UiKit.BONE, UiKit.bold()))
		q.add_child(U.action("mas", "+", _step.bind(1)))
		_detail.add_child(q)
	_detail.add_child(U.line("Te pagan" if tab == &"vender" else "Precio", "%d oro" % price(), UiKit.BRASS, UiKit.BODY))
	var note := Market.note(_picked.definition().category)
	if note != "":
		var up := Market.percent(_picked.definition().category) > 0
		# subir es malo para comprar y bueno para vender
		_detail.add_child(UiKit.wrap_label(note, UiKit.SMALL, UiKit.BAD if up != (tab == &"vender") else UiKit.BRASS))
	var b := U.action("trato", {&"comprar": "Comprar", &"vender": "Vender", &"recomprar": "Recomprar"}[tab], trade, _why_not())
	_detail.add_child(b)
	if b.disabled:
		_detail.add_child(UiKit.wrap_label(b.tooltip_text, UiKit.SMALL, UiKit.BAD))

func _step(by: int) -> void:
	quantity = clampi(quantity + by, 1, _picked.count)
	_show()
	var b := _detail.find_child("mas" if by > 0 else "menos", true, false) as Control
	if b:
		b.grab_focus()

func trade() -> void:
	if _picked == null:
		return
	if _why_not() != "":
		U.fail(_why_not())
		return
	match tab:
		&"comprar":
			var err := InventoryService.buy(npc, _picked.uid)
			if err != &"":
				U.fail("No hay lugar en el inventario." if err == &"inventario_lleno" else "No se puede comprar.")
				return
		&"vender":
			_sell(_picked.uid, quantity)
		&"recomprar":
			var cost := price()
			var uid := _picked.uid
			var copy := ItemInstance.from_dict(_picked.to_dict())
			if not InventoryService.add(copy):
				U.fail("No hay lugar en el inventario.")
				return
			GameSession.spend_resources({&"oro": cost})
			sold = sold.filter(func(i: ItemInstance) -> bool: return i.uid != uid)
	UiKit.sound(&"equipar")
	quantity = 1
	rebuild()

func _sell(uid: String, count: int) -> void:
	var it := InventoryService.find(uid)
	if it == null or it.favorite:
		return
	var unit := InventoryService.sell_value(it)
	var out := InventoryService.remove(uid, count)
	if out:
		GameSession.add_resource(&"oro", unit * out.count, true)
		Market.note_sale(out, out.count)
		sold.push_front(out)
		sold.resize(mini(sold.size(), 16))

func sell_junk() -> void:
	for it: ItemInstance in GameSession.character.inventory.filter(func(i: ItemInstance) -> bool: return i.junk and not i.favorite):
		_sell(it.uid, it.count)
	rebuild()
