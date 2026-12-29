class_name UiQuickItem
extends Control
## Cuadradito de consumible del HUD: silueta, cantidad que queda y tecla.

var index := 0
var _sig := ""
var _used := 0.0

func _init(i: int, px := 60.0) -> void:
	index = i
	custom_minimum_size = Vector2(px, px)
	mouse_filter = MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	var id: StringName = GameSession.character.consumables[index]
	var sig := "%s %d %s" % [id, InventoryService.count_of(id) if id != &"" else 0, UiKit.key_label(StringName("consumible_%d" % (index + 1)))]
	if sig != _sig:
		if _sig.begins_with(id + " ") and _sig != "":
			_used = 1.0
		_sig = sig
		# Lugar vacío: no se dibuja.
		visible = id != &"" and InventoryService.count_of(id) > 0
		queue_redraw()
	if _used > 0.0:
		_used = maxf(0.0, _used - delta * 2.5)
		queue_redraw()

## Color del frasco por lo que hace.
static func tint(d: ItemDefinition) -> Color:
	var e := d.use_effects
	if e.has("vida"):
		return UiKit.HEALTH.lightened(0.3)
	if e.has("mana"):
		return UiKit.MANA.lightened(0.3)
	if e.has("resistencia"):
		return UiKit.STAMINA.lightened(0.25)
	return UiKit.BRASS.lightened(0.25)

func _draw() -> void:
	var id: StringName = GameSession.character.consumables[index]
	var d := Database.get_def(&"item", id) as ItemDefinition
	var n := InventoryService.count_of(id) if d else 0
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(UiKit.OBSIDIAN, 0.82))
	# Mismo trazo de latón sin cerrar que el resto de los marcos.
	var b := size
	draw_polyline([Vector2(b.x - 12, 1), Vector2(1, 1), Vector2(1, b.y - 1), b - Vector2.ONE, Vector2(b.x - 1, 10)], Color(UiKit.BRASS, 0.9 if n > 0 else 0.45), 1.5)
	if d:
		var color := tint(d)
		draw_rect(r.grow(-4), Color(color, 0.12 + _used * 0.5))
		UiGlyphs.item(self, d, b / 2.0 + Vector2(0, -3), b.x * 0.28, color if n > 0 else Color(UiKit.ASH, 0.45))
		_tag(Vector2(6, b.y - 6), "%d" % n, HORIZONTAL_ALIGNMENT_RIGHT, UiKit.BONE if n > 0 else UiKit.BAD)
	_tag(Vector2(6, 6 + UiKit.fs(17) * 0.75), UiKit.key_label(StringName("consumible_%d" % (index + 1))), HORIZONTAL_ALIGNMENT_LEFT, UiKit.BONE if d else UiKit.ASH)

func _tag(at: Vector2, text: String, align: HorizontalAlignment, color: Color) -> void:
	draw_string_outline(UiKit.bold(), at, text, align, size.x - 12, UiKit.fs(17), 6, UiKit.OBSIDIAN)
	draw_string(UiKit.bold(), at, text, align, size.x - 12, UiKit.fs(17), color)
