extends UiScreen
## Death: what you lost and the way back. data: {lost: {resource: amount}, shrine: String}.

var _frame: UiFrame

func _init() -> void:
	closable = false
	dim = 0.86

func _fill() -> void:
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	_frame = UiFrame.new(48.0, 1.0)
	_frame.custom_minimum_size.x = 820
	_frame.size_flags_horizontal = SIZE_SHRINK_CENTER
	var col := UiKit.vbox(18)
	_frame.add_child(col)
	body.add_child(_frame)
	var head := UiKit.label("Caíste", 120, UiKit.BONE, UiKit.display())
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	col.add_child(UiKit.rule(UiKit.FRACTURE))
	var lost: Dictionary = data.get("lost", {})
	var text := "No perdiste nada: tus recursos estaban a salvo."
	if not lost.is_empty():
		var parts := PackedStringArray()
		for id: StringName in lost:
			parts.append("%d de %s" % [lost[id], String(UiKit.RESOURCE_NAMES.get(id, id)).to_lower()])
		text = "Perdiste " + ", ".join(parts) + "."
	for t: Array in [[text, UiKit.BONE if lost.is_empty() else UiKit.BAD], ["El equipo se desgastó un poco. El conjuro, en cambio, todavía no termina con vos.", UiKit.ASH]]:
		var l := UiKit.wrap_label(t[0], UiKit.BODY, t[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(l)
	col.add_child(UiKit.spacer(Vector2(1, 10)))
	var go := UiKit.button("Volver al santuario", _respawn)
	go.name = "volver"
	var out := UiKit.button("Salir al menú", func() -> void: SceneRouter.to_menu(), true)
	out.name = "salir"
	out.alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(go)
	col.add_child(out)

func _respawn() -> void:
	UiManager.close()
	var p := GameSession.player
	if is_instance_valid(p) and p.has_method(&"respawn"):
		p.call(&"respawn")
	else:
		SceneRouter.goto_region(GameSession.world.region, GameSession.character.last_shrine)
