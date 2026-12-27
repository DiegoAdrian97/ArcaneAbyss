class_name UiLook
extends HBoxContainer
## Elegir cara, pelo, barba y color, con el personaje al lado. Lo usan la partida nueva, el inventario y el barbero.

signal changed(look: Dictionary)

var look: Dictionary
var _figure: UiFigure

func _init(start: Dictionary, equipment: Dictionary = {}, height := 640.0) -> void:
	look = Rostro.complete(start)
	add_theme_constant_override(&"separation", 32)
	size_flags_vertical = SIZE_EXPAND_FILL
	_figure = UiFigure.new(Vector2(height * 0.72, height))
	_figure.name = "figura_aspecto"
	_figure.close_up()
	_figure.body.show_weapons(false)
	_figure.dress(equipment.duplicate())
	_figure.body.set_look(look)
	add_child(_figure)
	var col := UiKit.vbox(14)
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	add_child(col)
	var faces: Array = Rostro.DEL_JUGADOR.map(func(id: StringName) -> Array: return [id, Rostro.CARAS[id][0]])
	_group(col, "Cara", &"cara", faces, 4)
	_group(col, "Peinado", &"pelo", Rostro.PELOS.keys().map(func(id: StringName) -> Array: return [id, Rostro.PELOS[id]]), 4)
	_group(col, "Barba", &"barba", Rostro.BARBAS.keys().map(func(id: StringName) -> Array: return [id, Rostro.BARBAS[id]]), 5)
	_group(col, "Color de pelo", &"color", Rostro.COLORES.keys().map(func(id: StringName) -> Array: return [id, Rostro.COLORES[id][0]]), 5)

func _group(col: VBoxContainer, text: String, key: StringName, options: Array, columns: int) -> void:
	col.add_child(UiKit.label(text, UiKit.BODY, UiKit.ASH))
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override(&"h_separation", 8)
	grid.add_theme_constant_override(&"v_separation", 8)
	col.add_child(grid)
	var all: Array[Button] = []
	for o: Array in options:
		var id: StringName = o[0]
		var b := UiKit.button(o[1])
		b.name = "%s_%s" % [key, id if id != &"" else &"nada"]
		b.toggle_mode = true
		b.button_pressed = look[key] == id
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 112
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.SMALL - (3 if key == &"color" else 0)))
		b.add_theme_constant_override(&"h_separation", 6)
		if key == &"color":
			b.icon = _swatch(Color(str(Rostro.COLORES[id][1])).lerp(Color(str(Rostro.COLORES[id][2])), 0.6))
		b.pressed.connect(func() -> void:
			for other in all:
				other.set_pressed_no_signal(other == b)
			look[key] = id
			_figure.body.set_look(look)
			changed.emit(look))
		all.append(b)
		grid.add_child(b)

static func _swatch(c: Color) -> ImageTexture:
	var img := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(c)
	return ImageTexture.create_from_image(img)
