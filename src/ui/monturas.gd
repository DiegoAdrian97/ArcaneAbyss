extends UiScreen
## Las monturas: qué hace cada una, cuál viene al silbar y cómo se consiguen las que faltan.

var selected: StringName
var _detail: VBoxContainer
var _stage: SubViewport
var _look: MountLook
var _cam: Camera3D

func _init() -> void:
	title = "Monturas"

func _fill() -> void:
	if selected == &"":
		selected = Mounts.chosen() if Mounts.any_owned() else Mounts.IDS[0]
	var row := UiKit.hbox(40)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var list := UiKit.vbox(6)
	list.custom_minimum_size.x = 420
	row.add_child(list)
	for id in Mounts.IDS:
		var def: Dictionary = Mounts.DEFS[id]
		var line := UiKit.hbox(12)
		var b := UiKit.button(def.kind, _select.bind(id), true)
		b.name = "montura_" + id
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.focus_entered.connect(_select.bind(id))
		line.add_child(b)
		var mine := Mounts.owned(id)
		line.add_child(UiKit.label("Viene al silbar" if mine and id == Mounts.chosen() else ("Tuya" if mine else "Falta"), UiKit.SMALL,
			UiKit.BRASS if mine else UiKit.ASH))
		list.add_child(line)
	var panel := UiFrame.new(30.0, 0.0, false)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(panel)
	var col := UiKit.vbox(10)
	panel.add_child(col)
	var frame := SubViewportContainer.new()
	frame.stretch = true
	frame.size_flags_vertical = SIZE_EXPAND_FILL
	frame.custom_minimum_size.y = 420
	col.add_child(frame)
	_stage = SubViewport.new()
	_stage.own_world_3d = true
	_stage.transparent_bg = true
	_stage.msaa_3d = Viewport.MSAA_2X
	frame.add_child(_stage)
	_cam = Camera3D.new()
	_cam.fov = 32.0
	_cam.rotation_degrees.x = -5.0
	_stage.add_child(_cam)
	for l: Array in [[Vector3(-35, 40, 0), Color(1.0, 0.86, 0.68), 2.2], [Vector3(-20, -150, 0), Color(0.62, 0.7, 1.0), 0.45], [Vector3(-12, -30, 0), Color(1.0, 0.9, 0.8), 0.7]]:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = l[0]
		lamp.light_color = l[1]
		lamp.light_energy = l[2]
		_stage.add_child(lamp)
	_detail = UiKit.vbox(8)
	col.add_child(_detail)
	_show_detail()
	hint("Enter", "Llamar")

func _first_focus() -> Control:
	return find_child("montura_" + selected, true, false) as Control

func _process(delta: float) -> void:
	if is_instance_valid(_look):
		_look.rotation.y += delta * 0.35

func _select(id: StringName) -> void:
	if id != selected:
		selected = id
		_show_detail()

func _show_detail() -> void:
	for c: Node in _detail.get_children():
		_detail.remove_child(c)
		c.queue_free()
	if is_instance_valid(_look):
		_look.queue_free()
	_look = MountLook.make(selected)
	_look.rotation.y = 2.4
	_stage.add_child(_look)
	_look.loop(&"idle")
	_cam.position = Vector3(0, 1.55, 6.6 if selected == &"grifo" else 5.4)
	var def: Dictionary = Mounts.DEFS[selected]
	var mine := Mounts.owned(selected)
	_detail.add_child(UiKit.wrap_label("%s, %s" % [def.name, String(def.kind).to_lower()] if mine else def.kind, UiKit.H2, UiKit.BONE, 0.0, UiKit.display()))
	_detail.add_child(UiKit.wrap_label(def.text, UiKit.BODY))
	_detail.add_child(UiKit.wrap_label("%s: %s" % [UiKit.key_label(&"esquivar"), def.trick], UiKit.SMALL + 1, UiKit.BRASS))
	if selected == &"grifo":
		_detail.add_child(UiKit.wrap_label("%s levanta vuelo y sube. En el aire va hacia donde mirás; %s frena y baja." % [
			UiKit.key_label(&"saltar"), UiKit.key_label(&"mover_atras")], UiKit.SMALL + 1, UiKit.ASH))
	if not mine:
		_detail.add_child(UiKit.wrap_label(def.how, UiKit.BODY, UiKit.ASH, 0.0, UiKit.italic()))
		return
	var id := selected
	var go := UiKit.button("Llamar a %s" % def.name, func() -> void:
		var p := GameSession.player as Player
		UiManager.close()
		if is_instance_valid(p):
			p.riding.step_off()
			if p.riding.active():
				p.riding.dismount()
			if not p.riding.active():
				p.riding.whistle(id))
	go.name = "llamar"
	_detail.add_child(go)
