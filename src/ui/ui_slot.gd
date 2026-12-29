class_name UiSlot
extends Button
## Item slot: rarity frame by shape and colour, stack count, favourite/junk/broken marks, drag & drop.

## Double click, Enter or right click.
signal activated()

var item: ItemInstance
## Silhouette shown when empty (item category or slot).
var empty_glyph: StringName
## (data) -> bool / (data) -> void for drag & drop.
var accepts: Callable
var dropped: Callable
var drag_id: Dictionary = {}
## Mejora real para la clase: se marca con una flecha.
var recommended := false

func _init(px := 92.0) -> void:
	custom_minimum_size = Vector2(px, px)
	theme_type_variation = &"Flat"
	focus_entered.connect(func() -> void: UiKit.sound(&"mover"))

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var c := size / 2.0
	if item == null:
		# Vacío: apenas un hueco, para que lo que hay se lea primero.
		var slotted := empty_glyph != &""
		draw_rect(r.grow(-1), Color(UiKit.OBSIDIAN, 0.8 if slotted else 0.35))
		draw_polyline([Vector2(size.x - 14, 1), Vector2(1, 1), Vector2(1, size.y - 1), size - Vector2.ONE, Vector2(size.x - 1, 9)], Color(UiKit.BRASS_DIM, 0.5 if slotted else 0.18), 1.0)
		if slotted:
			UiGlyphs.stroke(self, UiGlyphs.ITEMS.get(empty_glyph, []), c, size.x * 0.27, Color(UiKit.BRASS_DIM, 0.6), 2.0)
	else:
		draw_rect(r.grow(-1), Color(UiKit.OBSIDIAN, 0.9))
		var color: Color = UiKit.RARITY.get(item.rarity, UiKit.BONE)
		draw_rect(r.grow(-5), Color(color, 0.11))
		UiGlyphs.item(self, item.definition(), c, size.x * 0.3, color.lerp(UiKit.BONE, 0.55))
		UiGlyphs.rarity_frame(self, r, item.rarity)
		var f := UiKit.bold()
		if item.count > 1:
			draw_string(f, Vector2(8, size.y - 9), str(item.count), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, UiKit.fs(19), UiKit.BONE)
		if item.upgrade > 0:
			draw_string(f, Vector2(9, size.y - 9), "+%d" % item.upgrade, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(19), UiKit.GOOD)
		if item.favorite:
			var at := Vector2(size.x - 17, 17)
			UiGlyphs.diamond(self, at, 8, UiKit.BONE)
			UiGlyphs.diamond(self, at, 3, UiKit.OBSIDIAN)
		if item.junk:
			draw_line(Vector2(11, 11), Vector2(25, 25), UiKit.BAD, 3.0, true)
			draw_line(Vector2(25, 11), Vector2(11, 25), UiKit.BAD, 3.0, true)
		if item.definition() and item.definition().slot != &"" and item.required_level() > GameSession.character.level:
			draw_rect(r.grow(-5), Color(UiKit.BAD, 0.16))
			draw_string(f, Vector2(9, UiKit.fs(17) + 4), "nv %d" % item.required_level(), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(17), UiKit.BAD)
		if recommended:
			var tip := Vector2(14, 15)
			draw_circle(tip + Vector2(0, 2), 11, UiKit.OBSIDIAN)
			draw_polyline([tip + Vector2(-6, 3), tip + Vector2(0, -4), tip + Vector2(6, 3)], UiKit.GOOD, 3.0, true)
			draw_polyline([tip + Vector2(-6, 9), tip + Vector2(0, 2), tip + Vector2(6, 9)], UiKit.GOOD, 3.0, true)
		if item.broken():
			draw_polyline([Vector2(10, size.y - 10), Vector2(size.x * 0.4, size.y * 0.55), Vector2(size.x * 0.55, size.y * 0.62), Vector2(size.x - 12, 14)], UiKit.BAD, 2.0, true)
	if has_focus():
		draw_rect(r.grow(3), UiKit.BONE, false, 2.0)

func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if (mb and mb.pressed and (mb.button_index == MOUSE_BUTTON_RIGHT or (mb.button_index == MOUSE_BUTTON_LEFT and mb.double_click))) \
			or event.is_action_pressed(&"ui_accept"):
		accept_event()
		activated.emit()

func _get_drag_data(_at: Vector2) -> Variant:
	if item == null or drag_id.is_empty():
		return null
	var ghost := UiIcon.item(item.definition(), 72.0, UiKit.RARITY.get(item.rarity, UiKit.BONE))
	set_drag_preview(ghost)
	return drag_id

func _can_drop_data(_at: Vector2, d: Variant) -> bool:
	return accepts.is_valid() and d is Dictionary and accepts.call(d)

func _drop_data(_at: Vector2, d: Variant) -> void:
	dropped.call(d)
