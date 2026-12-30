extends UiScreen
## Pause: actions on the left, where you stand on the right.

## Antes que la interfaz: con un cartel de ayuda a la vista, Godot se queda con el primer Esc.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_unhandled_input(event)

func _init() -> void:
	title = "Pausa"
	dim = 0.78

func _fill() -> void:
	var row := UiKit.hbox(64)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var col := UiKit.vbox(6)
	col.custom_minimum_size.x = 460
	var list: Array = [["Continuar", close], ["Inventario", _sub.bind(&"inventario")], ["Personaje", _sub.bind(&"personaje")],
		["Ayuda", _sub.bind(&"ayuda")], ["Opciones", _sub.bind(&"opciones")], ["Cooperativo", _sub.bind(&"cooperativo")], ["Guardar partida", _save], ["Salir al menú", _quit]]
	if Expedition.active():
		list.insert(list.size() - 1, ["Abandonar expedición", _leave])
	for it: Array in list:
		var b := UiKit.button(it[0], it[1], true)
		b.name = String(it[0]).validate_node_name()
		b.add_theme_font_override(&"font", UiKit.display())
		b.add_theme_font_size_override(&"font_size", UiKit.fs(UiKit.H3 + 4))
		col.add_child(b)
	var sc := UiKit.scroll(col)
	sc.size_flags_horizontal = SIZE_FILL
	sc.custom_minimum_size.x = 520
	row.add_child(sc)
	row.add_child(UiKit.spacer())
	var c := GameSession.character
	var frame := UiFrame.new(34.0, 0.0)
	frame.custom_minimum_size.x = 620
	frame.size_flags_vertical = SIZE_SHRINK_BEGIN
	var info := UiKit.vbox(8)
	info.add_child(UiKit.title(c.name, UiKit.H2, UiKit.BONE))
	info.add_child(UiKit.label("Nivel %d" % c.level, UiKit.BODY, UiKit.ASH))
	info.add_child(UiKit.rule())
	info.add_child(UiKit.wrap_label(UiKit.REGION_NAMES.get(GameSession.world.region, ""), UiKit.BODY))
	for q: StringName in QuestService.active_quests().slice(0, 3):
		var def := Database.get_def(&"quest", q) as QuestDefinition
		if def == null:
			continue
		info.add_child(UiKit.spacer(Vector2(1, 6)))
		info.add_child(UiKit.title(def.display_name))
		var step := QuestService.current_step(q)
		if step:
			info.add_child(UiKit.wrap_label(step.text, UiKit.SMALL, UiKit.ASH))
	info.add_child(UiKit.spacer(Vector2(1, 10)))
	info.add_child(UiKit.label("%s de juego" % UiKit.time_text(int(c.stats_log.get(&"tiempo", 0))), UiKit.SMALL, UiKit.ASH))
	frame.add_child(info)
	row.add_child(frame)

func _sub(id: StringName) -> void:
	UiManager.open(id, {"back": &"pausa"})

func _save() -> void:
	if GameSession.in_combat:
		EventBus.toast.emit("No se puede guardar en combate", &"mal")
		UiKit.sound(&"error")
	elif GameSession.slot > 0 and SaveService.save(GameSession.slot) == OK:
		EventBus.toast.emit("Partida guardada", &"bien")

## Sin esto, de un estrato demasiado difícil solo se saldría venciendo al jefe.
func _leave() -> void:
	if GameSession.in_combat:
		EventBus.toast.emit("No podés irte en pleno combate.", &"mal")
		UiKit.sound(&"error")
		return
	if Coop.trip.helping():
		UiManager.close()
		Coop.trip.home("Dejás la mazmorra. Volvés a donde estabas.")
		return
	UiKit.confirm(self, "¿Volver arriba? Perdés parte de lo que juntaste y no aseguraste.", "Abandonar", func() -> void:
		var entry: StringName = &"pozo" if int(GameSession.world.expedition.get(&"stratum", 0)) > 0 else &"cripta"
		Expedition.abandon()
		UiManager.close()
		Portal.router.call(&"region", GameSession.world.region, entry))

func _quit() -> void:
	UiKit.confirm(self, "¿Volver al menú? La partida se guarda si no estás en combate.", "Salir al menú", func() -> void:
		SceneRouter.to_menu())
