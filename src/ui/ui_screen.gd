class_name UiScreen
extends Control
## Base of every full screen: backdrop, title, body, footer hints, back/close, rebuild keeping focus.

var title := ""
## Screen to reopen on close (e.g. &"pausa").
var back: StringName
var data: Dictionary = {}
var body: VBoxContainer
var footer: HBoxContainer
## 0 = the world stays visible behind, 1 = opaque.
var dim := 0.93
var closable := true
var _title_label: Label

func setup(d: Dictionary) -> void:
	data = d
	back = StringName(d.get("back", ""))

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	UiKit.apply_gfx_overrides()
	SettingsService.changed.connect(_on_settings)
	rebuild()
	UiKit.sound(&"abrir")

func _exit_tree() -> void:
	if SettingsService.changed.is_connected(_on_settings):
		SettingsService.changed.disconnect(_on_settings)

func _on_settings(_section: StringName, key: StringName) -> void:
	if key == &"text_size":
		rebuild.call_deferred()

func rebuild() -> void:
	if not is_inside_tree():
		return
	var focused := get_viewport().gui_get_focus_owner()
	var keep := String(focused.name) if focused and is_ancestor_of(focused) else ""
	for c in get_children():
		remove_child(c)
		c.queue_free()
	theme = UiKit.theme()
	_backdrop()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 64)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	var col := UiKit.vbox(18)
	margin.add_child(col)
	if title != "":
		var head := UiKit.vbox(0)
		_title_label = UiKit.label(title, UiKit.H1 - 8, UiKit.BONE, UiKit.display())
		head.add_child(_title_label)
		head.add_child(UiKit.rule(UiKit.BRASS))
		col.add_child(head)
	body = UiKit.vbox(16)
	body.size_flags_vertical = SIZE_EXPAND_FILL
	col.add_child(body)
	footer = UiKit.hbox(34)
	col.add_child(footer)
	_fill()
	if closable:
		hint("Esc", "Volver")
	_restore_focus.call_deferred(keep)

func _restore_focus(keep: String) -> void:
	if not is_inside_tree():
		return
	var target: Control = find_child(keep, true, false) as Control if keep != "" else null
	if target == null or not target.is_visible_in_tree() or target.focus_mode == FOCUS_NONE:
		target = _first_focus()
	if target:
		target.grab_focus()

## Override to choose the initially focused control.
func _first_focus() -> Control:
	return _find_focusable(body)

func _find_focusable(n: Node) -> Control:
	for c in n.get_children():
		var ctl := c as Control
		if ctl and ctl.focus_mode == FOCUS_ALL and ctl.visible and not (ctl is BaseButton and ctl.disabled):
			return ctl
		var sub := _find_focusable(c)
		if sub:
			return sub
	return null

func _backdrop() -> void:
	var veil := ColorRect.new()
	veil.color = Color(UiKit.OBSIDIAN, dim)
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(veil)
	# The one loud accent: a fracture running off the top-right corner.
	var crack := UiKit.spacer(Vector2.ONE)
	crack.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	crack.draw.connect(func() -> void:
		var w := crack.size.x
		var pts := PackedVector2Array([Vector2(w - 250, 0), Vector2(w - 196, 38), Vector2(w - 205, 52), Vector2(w - 128, 77),
			Vector2(w - 106, 108), Vector2(w - 58, 112), Vector2(w - 34, 152), Vector2(w, 168)])
		crack.draw_polyline(pts, Color(UiKit.FRACTURE, 0.16), 11.0, true)
		crack.draw_polyline(pts, UiKit.FRACTURE, 2.0, true)
		crack.draw_polyline([pts[3], pts[3] + Vector2(-22, 34), pts[3] + Vector2(-18, 62)], Color(UiKit.FRACTURE, 0.6), 1.0, true))
	add_child(crack)

func hint(key: String, what: String) -> void:
	var row := UiKit.hbox(10)
	var k := PanelContainer.new()
	k.add_theme_stylebox_override(&"panel", UiInkBox.make(UiKit.SLATE, UiKit.BRASS_DIM, 10.0, 8.0))
	k.add_child(UiKit.label(key, UiKit.SMALL - 2, UiKit.BONE, UiKit.bold()))
	row.add_child(k)
	row.add_child(UiKit.label(what, UiKit.SMALL - 1, UiKit.ASH))
	footer.add_child(row)

## Build the screen content into `body`.
func _fill() -> void:
	pass

func close() -> void:
	UiKit.sound(&"cerrar")
	if UiManager.current != &"" and get_parent() == UiManager:
		if back != &"":
			UiManager.open(back)
		else:
			UiManager.close()
	else:
		queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if closable and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pausa")):
		get_viewport().set_input_as_handled()
		var veil := get_node_or_null(^"Confirmar")
		if veil:
			veil.queue_free()
			_restore_focus.call_deferred("")
		else:
			close()
