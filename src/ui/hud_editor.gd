class_name HudEditor
extends Control
## Modo "Mover HUD": arrastrá cada bloque, rueda o + y − para el tamaño. Se guarda al soltar.

var held: StringName
var _drag := false

func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	focus_mode = FOCUS_ALL
	resized.connect(queue_redraw)

func box(id: StringName) -> Rect2:
	var s := HudLayout.saved(id)
	return HudLayout.rect(id, size, HudLayout.inside(id, size, s.offset, s.scale), s.scale)

func block_at(at: Vector2) -> StringName:
	for id: StringName in HudLayout.BLOCKS:
		if box(id).has_point(at):
			return id
	return &""

func move(id: StringName, delta: Vector2) -> void:
	var s := HudLayout.saved(id)
	var from := HudLayout.inside(id, size, s.offset, s.scale)
	HudLayout.store(id, HudLayout.inside(id, size, from + delta / size, s.scale), s.scale)
	queue_redraw()

func grow(id: StringName, step: float) -> void:
	var s := HudLayout.saved(id)
	var k := clampf(snappedf(float(s.scale) + step, 0.1), HudLayout.MIN_SCALE, HudLayout.MAX_SCALE)
	HudLayout.store(id, HudLayout.inside(id, size, s.offset, k), k)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
		var bar := block_at(mb.position)
		if bar in HudLayout.EXTRA:
			held = bar
			HudLayout.rotate_bar(bar, size)
			queue_redraw()
			accept_event()
		return
	if mb and mb.button_index == MOUSE_BUTTON_LEFT:
		_drag = mb.pressed
		if mb.pressed:
			held = block_at(mb.position)
		queue_redraw()
	elif mb and mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var id := block_at(mb.position)
		if id != &"":
			held = id
			grow(id, 0.1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -0.1)
	var mm := event as InputEventMouseMotion
	if mm and _drag and held != &"":
		move(held, mm.relative)
	var k := event as InputEventKey
	if k and k.pressed and held != &"":
		if k.keycode in [KEY_PLUS, KEY_EQUAL, KEY_KP_ADD]:
			grow(held, 0.1)
			accept_event()
		elif k.keycode in [KEY_MINUS, KEY_KP_SUBTRACT]:
			grow(held, -0.1)
			accept_event()

func _draw() -> void:
	for id: StringName in HudLayout.BLOCKS:
		var r := box(id)
		var on := id == held
		draw_rect(r, Color(UiKit.SLATE_HI, 0.75 if on else 0.5))
		draw_rect(r, UiKit.BONE if on else UiKit.BRASS, false, 2.0)
		var label := "%s  %d %%" % [HudLayout.BLOCKS[id].name, roundi(float(HudLayout.saved(id).scale) * 100.0)]
		if id in HudLayout.EXTRA:
			label = HudLayout.BLOCKS[id].name
			draw_string(UiKit.bold(), r.get_center() + Vector2(-r.size.x / 2.0, 6), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 17, UiKit.BONE)
			continue
		draw_string(UiKit.bold(), r.position + Vector2(10, 30), label, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 20, UiKit.fs(21), UiKit.BONE)
