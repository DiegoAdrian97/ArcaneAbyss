class_name UiIcon
extends Control
## Square control that draws a spell sigil, a rune or an item silhouette.

var _paint: Callable

func _init(paint: Callable, px: float) -> void:
	_paint = paint
	custom_minimum_size = Vector2(px, px)
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	_paint.call(self, size / 2.0, minf(size.x, size.y) / 2.0)

static func spell(key: StringName, px := 64.0) -> UiIcon:
	return UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void: UiGlyphs.spell(ci, key, c, r - 2.0), px)

static func rune(id: StringName, px := 48.0, color := Color("b0905a")) -> UiIcon:
	return UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void: UiGlyphs.rune(ci, id, c, r - 3.0, color), px)

static func item(def: ItemDefinition, px := 64.0, color := Color("e8e0cc")) -> UiIcon:
	return UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void: UiGlyphs.item(ci, def, c, r * 0.7, color), px)
