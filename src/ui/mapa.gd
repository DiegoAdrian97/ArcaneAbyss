extends UiScreen
## Region map (or dungeon rooms): player, discovered places, shrines with fast travel, quest markers.

const U := preload("res://src/ui/ui2.gd")

var _map: RegionMap

func _init() -> void:
	title = "Mapa"

const NAMES := {&"espada_mesa": "Equipo de clase", &"muneco_practica": "Muñeco de práctica",
	&"cofre_ysra": "Cofre del galpón", &"tablon": "Tablón", &"ascensor_portal": "Ascensor del pozo", &"banco_rescoldo": "Banco de hechizos", &"primera_fractura": "La fractura del bosque"}

## {id: {pos: Vector2, name: String, node: Node3D}} of every place, NPC and interactable in the loaded level
## and in the regions next to it: this one wins when two share an id.
static func places(root: Node) -> Dictionary:
	var out := {}
	if root == null:
		return out
	if root is Region and is_instance_valid(World.current) and World.current.continent:
		for other: Region in World.current.continent.regions.values():
			if other != root:
				out.merge(_places_in(other))
	out.merge(_places_in(root), true)
	return out

static func _places_in(root: Node) -> Dictionary:
	var out := {}
	if not root.is_inside_tree():
		return out
	var found: Array[Node] = []
	for group: StringName in [&"interactable", &"npcs", TriggerZone.GROUP]:
		found.append_array(root.get_tree().get_nodes_in_group(group))
	for n in found:
		if n.get_meta("coop_shadow",false) or (n.get_parent() and n.get_parent().get_meta("coop_shadow",false)):
			continue
		if not root.is_ancestor_of(n) and not (n is Npc and n.has_meta("coop_remote")):
			continue
		var id: StringName
		var label := ""
		if n is TriggerZone:
			id = (n as TriggerZone).reach_id
			label = (n as TriggerZone).title
		elif n is Npc:
			id = (n as Npc).npc_id
			label = (n as Npc).def.display_name
		elif n is Interactable:
			id = (n as Interactable).uid
			# Los marcadores de misión usan el id corto ("valle/tablon" -> "tablon").
			id = StringName(String(id).trim_prefix("%s/" % Region.id_of(root)))
			label = NAMES.get(id, "")
		if id != &"" and (n is TriggerZone or not out.has(id)):
			var at: Vector3 = (n as Node3D).global_position
			out[id] = {"pos": Vector2(at.x, at.z), "name": label if label != "" else String(id).capitalize(), "poi": n is TriggerZone, "node": n}
	return out

## Markers of the current step of every active quest.
static func quest_marks() -> Dictionary:
	var out := {}
	for q: StringName in QuestService.active_quests():
		var step := QuestService.current_step(q)
		var def := Database.get_def(&"quest", q) as QuestDefinition
		if step and def and step.marker != &"":
			out[step.marker] = def.display_name
	return out

func _fill() -> void:
	var world := World.current
	var root: Node = world.level_root if is_instance_valid(world) else null
	var region := GameSession.world.region
	var row := UiKit.hbox(28)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var frame := UiFrame.new(6.0, 0.0, false)
	frame.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(frame)
	_map = RegionMap.new()
	frame.add_child(_map)

	var side := U.panel(0.34)
	row.add_child(side[0])
	var col: VBoxContainer = side[1]
	var where: String = UiKit.REGION_NAMES.get(region, String(region).capitalize())
	if root and root.has_method(&"layout_map"):
		where = "Bajo tierra"
	col.add_child(UiKit.wrap_label(where, UiKit.H3, UiKit.BONE, 0.0, UiKit.display()))
	if not (root and root.has_method(&"layout_map")):
		var progress := UiKit.wrap_label("", UiKit.SMALL, UiKit.ASH)
		col.add_child(progress)
		var update := func() -> void:
			var sky := region == &"abismo"
			var atlas := GameSession.world.atlas(sky)
			if sky:
				progress.text = "Abismo explorado · %.2f%%" % atlas.percent(roundi(World.map_bounds(true).get_area() / 16.0))
			else:
				progress.text = "Continente · %.2f%%    Región · %.2f%%" % [atlas.percent(), atlas.region_percent(region, Mundo.datos())]
				var lines := PackedStringArray()
				for id: StringName in Mundo.centros():
					lines.append("%s · %.2f%%" % [UiKit.REGION_NAMES.get(id, id), atlas.region_percent(id, Mundo.datos())])
				progress.tooltip_text = "\n".join(lines)
				progress.mouse_filter = MOUSE_FILTER_PASS
		_map.survey_changed.connect(update)
		update.call()
	col.add_child(UiKit.title("Santuarios", UiKit.BODY + 2))
	var shrines := Shrine.travel_list()
	if shrines.is_empty():
		col.add_child(U.empty("Ninguno despierto."))
	var why := ""
	if GameSession.in_combat:
		why = "Estás en combate."
	elif Expedition.active():
		why = "Estás en una expedición."
	elif not is_instance_valid(world):
		why = "No hay mundo cargado."
	for s: Dictionary in shrines:
		var b := U.action("viajar_" + String(s.id), s.nombre, _travel.bind(s.id), why)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if why == "":
			b.tooltip_text = "Viajar a %s, %s" % [s.nombre, UiKit.REGION_NAMES.get(s.region, s.region)]
		b.focus_entered.connect(func() -> void:
			if (s.region == &"abismo") == (GameSession.world.region == &"abismo"):
				_map.center_on(Vector2(s.pos.x, s.pos.z)))
		col.add_child(b)
	col.add_child(UiKit.title("Referencias", UiKit.BODY + 2))
	var kinds: Array = [[&"vos", "Vos"], [&"mision", "Ahí se hace"], [&"entrega", "Ahí se entrega"], [&"ofrece", "Tiene algo para pedirte"],
			[&"santuario", "Santuario"], [&"lugar", "Lugar descubierto"]]
	if Coop.net.local_id:
		kinds.insert(1, [&"compa", "Compañeros"])
	for kind: Array in kinds:
		var line := UiKit.hbox(10)
		line.add_child(UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void: UiGlyphs.mark(ci, kind[0], c, r * 0.55), 30.0))
		line.add_child(UiKit.wrap_label(kind[1], UiKit.SMALL, UiKit.ASH))
		col.add_child(line)
	hint("Rueda  + −", "Acercar")
	hint("Arrastrar  ←↑↓→", "Mover")
	hint("C", "Centrar")
	if is_instance_valid(world) and world.map_preview():
		hint("Tab", "Relieve con F7")
		hint("Ctrl + Shift + T", "Teletransportar")
		hint("F6 / F7 / F8", "Zonas / Revelar / Reiniciar")

func _first_focus() -> Control:
	return _map

func _travel(id: StringName) -> void:
	if not World.current.travel(id):
		U.fail("No se puede viajar ahora.")

func _input(event: InputEvent) -> void:
	if UiManager.current != &"mapa":
		return

	if not is_instance_valid(_map):
		return

	var key := event as InputEventKey

	if key == null:
		return

	if not key.pressed or key.echo:
		return

	if key.keycode == KEY_TAB and _map.toggle_relief():
		get_viewport().set_input_as_handled()
		return
	if key.keycode == KEY_R and _map.relief:
		_map.relief.yaw = 0.0
		_map.relief.pitch = deg_to_rad(55)
		_map._redraw_view()
		get_viewport().set_input_as_handled()
		return
	if _map.preview_key(key.keycode):
		get_viewport().set_input_as_handled()
		return
	if not is_instance_valid(World.current) or not World.current.map_preview():
		return
	if key.keycode != KEY_T:
		return

	if not key.ctrl_pressed or not key.shift_pressed:
		return

	get_viewport().set_input_as_handled()

	var target := _map.teleport_target()

	if not target.is_finite():
		U.fail("Destino no válido.")
		return

	var world := World.current

	if not is_instance_valid(world):
		return

	world.teleport_to_map.call_deferred(target)
