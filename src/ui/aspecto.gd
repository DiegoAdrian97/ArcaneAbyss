extends UiScreen
## Cambiarse la cara, el peinado, la barba y el color: desde el inventario o en lo de Narciso, el barbero.

var _picked: Dictionary

func _init() -> void:
	title = "Tu aspecto"

func _fill() -> void:
	var c := GameSession.character
	if _picked.is_empty():
		_picked = Rostro.complete(c.look)
	var bare := c.equipment.duplicate()
	bare.erase(&"cabeza") # el casco taparía lo que se está eligiendo
	var pick := UiLook.new(_picked, bare, 700.0)
	pick.changed.connect(func(l: Dictionary) -> void: _picked = l.duplicate())
	body.add_child(pick)
	var row := UiKit.hbox(16)
	row.add_child(UiKit.spacer())
	var ok := UiKit.button("Quedarse así", func() -> void:
		c.look = _picked.duplicate()
		EventBus.look_changed.emit()
		UiManager.close())
	ok.name = "aceptar"
	ok.custom_minimum_size.x = 320
	row.add_child(ok)
	body.add_child(row)
	hint("Arrastrar", "Girar")

func _first_focus() -> Control:
	return find_child("cara_" + _picked[&"cara"], true, false) as Control
