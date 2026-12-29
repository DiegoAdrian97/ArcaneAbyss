extends UiScreen
## Two panes: what you carry and what stays home. Enter or double click moves an item across.

const U := preload("res://src/ui/ui2.gd")

var _detail: VBoxContainer
var _picked: ItemInstance

## Con un cartel de ayuda a la vista, Esc igual cierra.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_unhandled_input(event)

func _init() -> void:
	title = "Baúl"

func _fill() -> void:
	var c := GameSession.character
	var row := UiKit.hbox(24)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	for side: Array in [["Encima", c.inventory, "inv", 5, CharacterState.INVENTORY_SIZE], ["En el baúl", c.stash, "baul", 8, CharacterState.STASH_SIZE]]:
		var col := UiKit.vbox(10)
		col.custom_minimum_size.x = side[3] * 96 + 16
		col.add_child(UiKit.title("%s  %d / %d" % [side[0], side[1].size(), side[4]]))
		var list: Array = side[1]
		col.add_child(UiKit.scroll(U.item_grid(list, side[2], side[3], side[4], _pick, move)))
		row.add_child(col)
	var p := U.panel(1.0, 22.0)
	_detail = p[1]
	row.add_child(p[0])
	if _picked == null or InventoryService.find(_picked.uid) == null:
		_picked = c.inventory[0] if not c.inventory.is_empty() else (c.stash[0] if not c.stash.is_empty() else null)
	_show()
	hint("Enter", "Pasar al otro lado")

func _pick(it: ItemInstance) -> void:
	if it:
		_picked = it
		_show()

func _show() -> void:
	if not is_instance_valid(_detail):
		return
	U.clear(_detail)
	if _picked == null:
		_detail.add_child(U.empty("Nada encima y nada guardado."))
		return
	U.item_card(_detail, _picked)
	_detail.add_child(U.action("mover", "Sacar del baúl" if GameSession.character.stash.has(_picked) else "Guardar", move.bind(_picked)))

func move(it: ItemInstance) -> void:
	var stored := GameSession.character.stash.has(it)
	var err := InventoryService.move_from_stash(it.uid) if stored else InventoryService.move_to_stash(it.uid)
	if err == &"lleno":
		U.fail("El inventario está lleno." if stored else "El baúl está lleno.")
		return
	UiKit.sound(&"equipar")
	_picked = null
	rebuild()
