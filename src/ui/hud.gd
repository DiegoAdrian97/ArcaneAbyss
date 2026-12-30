extends Control
## HUD. Only listens: EventBus, the player's Combatant and SpellCaster (duck-typed), enemies/poi groups.
## Player members: ultimate_charge, ultimate_element. Enemy members: def, affixes, attack, state_changed.

const SLOTS: Array[StringName] = [&"q", &"e", &"rapido_1", &"rapido_2", &"rapido_3", &"rapido_4"]
const ACTION_OF := {&"q": &"habilidad_q", &"e": &"habilidad_e", &"rapido_1": &"rapido_1", &"rapido_2": &"rapido_2",
	&"rapido_3": &"rapido_3", &"rapido_4": &"rapido_4"}
const STATUS_TINT := {&"quemado": Color("ff7a1a"), &"helado": Color("4fe3ff"), &"congelado": Color("4fe3ff"),
	&"envenenado": Color("7fbf4a"), &"electrizado": Color("a56bff"), &"aturdido": Color("e8e0cc"), &"sangrado": Color("b3363b")}
const CUES := {"aviso_fuerte": "Ataque fuerte", "aviso_area": "Ataque en área", "aviso_proyectil": "Proyectil"}
const HINTS := {&"moverse": "Movete con {mover_adelante} {mover_izquierda} {mover_atras} {mover_derecha}.", &"mirar": "Mové el mouse para mirar.",
	&"hablar": "Acercate y apretá {interactuar} para hablar.", &"atacar": "Golpeá con {atacar}.", &"esquivar": "Esquivá con {esquivar}. Gasta resistencia.",
	&"bloquear": "Mantené {secundario} para bloquear.", &"inventario": "Abrí el inventario con {inventario} y equipá lo que encontraste.",
	&"hechizo": "Lanzá tu técnica con {habilidad_q}.", &"cofre": "Abrí el cofre con {interactuar}."}

var _root: Control
var _world: Control
var _reticle: Control
var _compass: Control
var _vitals: HudVitals
var _calm := HudCalma.new()
## id de HudLayout -> contenedor a pantalla completa de ese bloque.
var _holders: Dictionary[StringName, Control] = {}
var _status_row: HBoxContainer
var _status_sig := ""
var _weave_hint: Label
var _skills: Array[UiSkill] = []
var _ultimate: Control
## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var _boss: Node:
	get:
		return _boss if is_instance_valid(_boss) else null
var _boss_box: VBoxContainer
var _boss_bar: UiBar
var _tracker: HudMision
var _radar: HudRadar
var _tips: HudConsejos
var _toasts: VBoxContainer
var _feed: VBoxContainer
var _prompt: PanelContainer
var _prompt_key: Label
var _prompt_text: Label
var _subtitle: VBoxContainer
var _captions: VBoxContainer
var _hint: PanelContainer
var _cards: HudTarjetas
var _post: ShaderMaterial
var _combatant: Combatant
## Age-based lifetimes: [control, seconds_left]
var _fading: Array = []
var _numbers := HudNumeros.new()
## instance_id of Combatant -> seconds left visible
var _seen: Dictionary = {}
## {kind, t}
var _mark := {"kind": "", "t": 0.0}
## {pos, t, blocked, power}
var _from: Array[Dictionary] = []
var _lost: Dictionary = {}
var _hurt := 0.0
var _focus_target: Node
## Lugares marcados ahora: {place, kind: mision|entrega|ofrece, followed}. Los comparten brújula, marcas y radar.
var _goals: Array[Dictionary] = []
var _scan := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	UiKit.apply_gfx_overrides()
	_tips = HudConsejos.new(self)
	_build()
	var b := EventBus
	b.actor_damaged.connect(_on_damaged)
	b.interaction_focus.connect(_on_focus)
	b.toast.connect(toast)
	b.subtitle.connect(_on_subtitle)
	b.tutorial_hint.connect(_on_hint)
	b.item_looted.connect(func(it: ItemInstance) -> void:
		_calm.poke()
		pickup(it.display_name() + (" ×%d" % it.count if it.count > 1 else ""), UiKit.RARITY.get(it.rarity, UiKit.BONE), it))
	b.resource_changed.connect(_on_resource)
	b.quest_started.connect(func(i: StringName) -> void:
		_cards.push({"quest": i, "done": false})
		_refresh_quests())
	b.quest_updated.connect(func(_i: StringName) -> void: _refresh_quests())
	b.quest_completed.connect(func(i: StringName) -> void:
		_cards.push({"quest": i, "done": true})
		if i == &"m5_custodio" and not RegionDefinition.playable(&"ciudad"):
			_card("Fin del Acto I", "La historia sigue en la Ciudad de las Agujas, en una próxima versión. En Rescoldo te quedan encargos y contratos.", UiKit.BRASS)
		_refresh_quests())
	b.boss_started.connect(_on_boss)
	b.boss_phase.connect(func(_n: Node, _p: int) -> void:
		if _boss_bar:
			_boss_bar.flash = 1.0)
	b.boss_ended.connect(func(_n: Node, _v: bool) -> void: _on_boss(null))
	b.level_up.connect(func(level: int) -> void:
		_card("Nivel %d" % level, "Tenés puntos para repartir (%s) y un talento nuevo (%s)." % [UiKit.key_label(&"personaje"), UiKit.key_label(&"talentos")], UiKit.BONE))
	b.milestone_unlocked.connect(func(id: StringName) -> void:
		var role := GameSession.character.hero_class
		if SpellCaster.ClassUlt.KIT.has(role) and id in SpellCaster.ULTIMATES.values():
			var skill: Array = SpellCaster.ClassUlt.KIT[role]
			_card(skill[1], skill[3] if id == &"def_meteoritos" else "Tu definitiva gana un 15 % de daño.", UiKit.FRACTURE)
			return
		var m := Database.get_def(&"milestone", id) as MilestoneDefinition
		if m:
			_card(m.display_name, m.description, UiKit.FRACTURE))
	b.region_entered.connect(region_card)
	b.world_flag_changed.connect(func(k: StringName, v: Variant) -> void:
		if k == &"tutorial_pendiente" and v == false:
			_card("Tutorial completo", "Ahora sigue la historia.", UiKit.BRASS))
	b.talents_changed.connect(_refresh_skills)
	b.loadout_changed.connect(func() -> void:
		_calm.poke()
		_refresh_skills())
	b.rune_unlocked.connect(func(id: StringName) -> void:
		var r := Database.get_def(&"rune", id) as RuneDefinition
		if r:
			_card("Runa de " + r.display_name.to_lower(), r.description, r.color))
	b.player_died.connect(_on_died)
	b.player_respawned.connect(func() -> void: _lost.clear())
	SettingsService.changed.connect(_on_settings)
	for it: ItemInstance in GameSession.character.inventory: # partidas de antes de los accesos rápidos
		InventoryService.fill_quick(it.base_id)
	resized.connect(_apply_layout)
	_refresh_quests()

func _on_settings(_s: StringName, key: StringName) -> void:
	if key == &"text_size" or _s == &"controls":
		_build.call_deferred()
	elif _s == &"gameplay":
		_radar.apply()
		_place_radar()
		_apply_layout()
		_calm.poke()
		_refresh_quests()

func _input(event: InputEvent) -> void:
	_tips.input(event)
	if wakes(event):
		_calm.poke()

## Caminar y mirar no despiertan el HUD; cualquier otra tecla o botón sí.
static func wakes(event: InputEvent) -> bool:
	if not (event is InputEventKey or event is InputEventMouseButton) or not event.is_pressed() or event.is_echo():
		return false
	for a: StringName in [&"mover_adelante", &"mover_atras", &"mover_izquierda", &"mover_derecha", &"saltar", &"correr"]:
		if event.is_action(a):
			return false
	return true

## Un bloque movible: a pantalla completa, para que lo de adentro siga anclado como siempre.
func _block(id: StringName) -> Control:
	var c := Control.new()
	c.name = id
	c.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(c)
	_holders[id] = c
	return c

func _apply_layout() -> void:
	for id: StringName in _holders:
		HudLayout.apply(_holders[id], id, size)
		if id in HudLayout.EXTRA:
			var horizontal := HudLayout.horizontal(id)
			var box := HudLayout.rect(id, size, Vector2.ZERO, 1.0)
			for j in 6:
				var icon := _holders[id].get_child(j) as UiSkill
				icon.position = box.position + (Vector2(j * 68 + 10, 0) if horizontal else Vector2(7, j * 72))

func _place_radar() -> void:
	var d := _radar.diameter()
	_radar.offset_left = -30.0 - d
	_radar.offset_top = -30.0 - d
	_radar.offset_right = -30.0
	_radar.offset_bottom = -30.0

## Centrado en vertical a la derecha, sin pisar el radar.
func _fit_tracker() -> void:
	var floor_y := size.y - (_radar.diameter() + 30.0 if _radar.visible else 30.0) - 20.0
	_tracker.fit(floor_y - 110.0)
	var h := _tracker.size.y
	_tracker.position = Vector2(size.x - _tracker.size.x - (172.0 if GameSession.character and GameSession.character.can_use_bars() else 32.0), maxf(110.0, minf((size.y - h) / 2.0, floor_y - h)))

func _scan_goals() -> void:
	_goals.clear()
	var used := {}
	var followed := true
	for q: StringName in QuestService.active_quests():
		if Database.get_def(&"quest", q) == null:
			continue
		var place := QuestPlaces.objective(q)
		if not place.is_empty() and not used.has(place.id):
			used[place.id] = true
			_goals.append({"place": place, "kind": &"entrega" if QuestPlaces.is_turn_in(q) else &"mision", "followed": followed})
		followed = false
	# Antes de la prueba de clase la única marca es el instructor.
	var trial := get_tree().get_first_node_in_group(&"class_trial") as ClassTrial
	if _goals.is_empty() and HudConsejos.waiting_text() != "" and trial and is_instance_valid(trial.instructor):
		var who := trial.instructor
		_goals.append({"place": {"id": who.name, "name": who.def.display_name, "node": who,
			"pos": Vector2(who.global_position.x, who.global_position.z), "poi": false}, "kind": &"mision", "followed": true})
	for o: Dictionary in QuestPlaces.offers():
		if not used.has(o.place.id):
			used[o.place.id] = true
			_goals.append({"place": o.place, "kind": &"ofrece", "followed": false})

# --- Layout ---

func _place(c: Control, preset: LayoutPreset, offset: Rect2, grow_h := GROW_DIRECTION_END, grow_v := GROW_DIRECTION_END) -> void:
	_root.add_child(c)
	c.set_anchors_preset(preset)
	c.grow_horizontal = grow_h
	c.grow_vertical = grow_v
	c.offset_left = offset.position.x
	c.offset_top = offset.position.y
	c.offset_right = offset.end.x
	c.offset_bottom = offset.end.y

func _layer(paint: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(paint)
	return c

func _build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var waiting: Array[Dictionary] = []
	if _cards:
		waiting = _cards.queue
	_holders.clear()
	_skills.clear()
	_fading.clear()
	_status_sig = ""
	theme = UiKit.theme()
	if get_tree().get_nodes_in_group(&"atmosfera").is_empty():
		var rect := ColorRect.new()
		rect.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		rect.mouse_filter = MOUSE_FILTER_IGNORE
		_post = ShaderMaterial.new()
		_post.shader = load("res://assets/shaders/post.gdshader")
		rect.material = _post
		add_child(rect)
	_root = self
	_world = _layer(_draw_world)
	_place(_world, PRESET_FULL_RECT, Rect2())
	_reticle = _layer(_draw_reticle)
	_place(_reticle, PRESET_CENTER, Rect2())
	_root = _block(&"brujula")
	_compass = _layer(_draw_compass)
	_place(_compass, PRESET_CENTER_TOP, Rect2(-380, 18, 760, 64))

	_root = _block(&"vitales")
	var vitals := UiKit.vbox(4)
	var quick := UiKit.hbox(8)
	quick.name = "consumibles"
	for i in 3:
		quick.add_child(UiQuickItem.new(i))
	vitals.add_child(quick)
	_status_row = UiKit.hbox(8)
	vitals.add_child(_status_row)
	_vitals = HudVitals.new()
	vitals.add_child(_vitals)
	_place(vitals, PRESET_BOTTOM_LEFT, Rect2(44, -36, 0, 0), GROW_DIRECTION_END, GROW_DIRECTION_BEGIN)

	_root = _block(&"tecnicas")
	var skills := UiKit.hbox(14)
	for i in SLOTS.size():
		var s := UiSkill.new(78.0 if i < 2 else 68.0)
		s.size_flags_vertical = SIZE_SHRINK_END
		s.key_text = UiKit.key_label(ACTION_OF[SLOTS[i]])
		s.draw.connect(_draw_skill_extra.bind(s))
		_skills.append(s)
		skills.add_child(s)
	_ultimate = _layer(_draw_ultimate)
	_ultimate.custom_minimum_size = Vector2(96, 96 + UiKit.fs(20) + 6)
	_ultimate.size_flags_vertical = SIZE_SHRINK_END
	skills.add_child(_ultimate)
	var stack := UiKit.vbox(3)
	_weave_hint = UiKit.label("", 17, UiKit.BRASS)
	_weave_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(_weave_hint)
	stack.add_child(skills)
	for bar: StringName in HudLayout.EXTRA:
		var holder := _block(bar)
		for j in 6:
			var icon := UiSkill.new(48.0)
			icon.lazy = true
			icon.key_text = UiKit.key_label(CharacterState.action_at(_skills.size())).replace("Shift+", "⇧")
			icon.draw.connect(_draw_skill_extra.bind(icon))
			_skills.append(icon)
			holder.add_child(icon)
	_place(stack, PRESET_CENTER_BOTTOM, Rect2(40, -30, 0, 0), GROW_DIRECTION_BOTH, GROW_DIRECTION_BEGIN)

	_root = self
	_boss_box = UiKit.vbox(2)
	_place(_boss_box, PRESET_CENTER_TOP, Rect2(-450, 96, 900, 0))
	_tracker = HudMision.new()
	_block(&"mision").add_child(_tracker)
	_radar = HudRadar.new()
	_radar.goals = _goals
	_root = _block(&"radar")
	_place(_radar, PRESET_BOTTOM_RIGHT, Rect2())
	_radar.apply()
	_place_radar()
	_root = self
	_toasts = UiKit.vbox(8)
	_place(_toasts, PRESET_TOP_LEFT, Rect2(44, 36, 420, 0))
	_feed = UiKit.vbox(6)
	_feed.alignment = BoxContainer.ALIGNMENT_END
	# Abajo a la izquierda, sobre las barras: la esquina derecha es del radar.
	_place(_feed, PRESET_BOTTOM_LEFT, Rect2(44, -330, 476, 0), GROW_DIRECTION_END, GROW_DIRECTION_BEGIN)

	_prompt = PanelContainer.new()
	_prompt.add_theme_stylebox_override(&"panel", UiInkBox.make(Color(UiKit.OBSIDIAN, 0.85), UiKit.BRASS, 18.0, 24.0))
	var pr := UiKit.hbox(14)
	_prompt_key = UiKit.label("", 26, UiKit.FRACTURE.lightened(0.45), UiKit.bold())
	_prompt_text = UiKit.label("", 26)
	pr.add_child(_prompt_key)
	pr.add_child(_prompt_text)
	_prompt.add_child(pr)
	_prompt.visible = false
	_place(_prompt, PRESET_CENTER, Rect2(0, 96, 0, 0), GROW_DIRECTION_BOTH)

	# Bottom-centre stack: cue captions above spoken subtitles, both above the skill row.
	var voice := UiKit.vbox(10)
	voice.alignment = BoxContainer.ALIGNMENT_END
	_captions = UiKit.vbox(4)
	_subtitle = UiKit.vbox(0)
	voice.add_child(_captions)
	voice.add_child(_subtitle)
	_place(voice, PRESET_CENTER_BOTTOM, Rect2(-520, -165, 1040, 0), GROW_DIRECTION_END, GROW_DIRECTION_BEGIN)

	_hint = PanelContainer.new()
	_hint.visible = false
	_place(_hint, PRESET_CENTER_LEFT, Rect2(44, -210, 460, 0))
	_cards = HudTarjetas.new()
	_cards.queue = waiting
	_place(_cards, PRESET_CENTER_TOP, Rect2(-500, 150, 1000, 0))
	for n: Control in [vitals, skills, _toasts, _feed, voice, _boss_box]:
		_ignore_mouse(n)
	_apply_layout()
	_refresh_skills()
	_refresh_quests()
	_tips.redraw()
	_on_focus(_focus_target if is_instance_valid(_focus_target) else null)
	if is_instance_valid(_boss):
		_on_boss(_boss)

func _ignore_mouse(n: Control) -> void:
	n.mouse_filter = MOUSE_FILTER_IGNORE
	for c in n.get_children():
		if c is Control:
			_ignore_mouse(c)

func _shadow(l: Label) -> void:
	l.add_theme_color_override(&"font_outline_color", Color(UiKit.OBSIDIAN, 0.9))
	l.add_theme_constant_override(&"outline_size", 7)

func _text(text: String, size_px: int, color := UiKit.BONE, f: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := UiKit.label(text, size_px, color, f)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shadow(l)
	return l

func _expire(c: Control, seconds: float) -> void:
	_fading.append([c, seconds])

# --- Data feeds ---

func _on_focus(target: Node) -> void:
	_focus_target = target if is_instance_valid(target) else null
	var on: bool = _focus_target != null and _focus_target.get("enabled") != false
	_prompt.visible = on
	if on:
		var p := GameSession.player as Player
		var grounded := p != null and p.riding.active() and not Riding.from_saddle(_focus_target)
		_prompt_key.text = UiKit.key_label(&"montura" if grounded else &"interactuar")
		_prompt_text.text = ("Bajar para: %s" if grounded else "%s") % str(_focus_target.get("prompt"))
		_prompt.reset_size()

func toast(text: String, kind: StringName = &"info") -> void:
	# The reticle already says it where the player is looking.
	if text == "Sin " + String(SpellFactory.Kit.RESOURCES.get(GameSession.character.hero_class, "Maná")).to_lower():
		no_mana()
		return
	var color: Color = {&"bien": UiKit.GOOD, &"mal": UiKit.BAD, &"botin": UiKit.RARITY[&"raro"], &"mision": UiKit.BRASS}.get(kind, UiKit.BONE)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override(&"panel", UiInkBox.make(Color(UiKit.OBSIDIAN, 0.82), Color(color, 0.8), 16.0, 30.0))
	box.add_child(_text(text, 22, color if kind == &"mal" else UiKit.BONE))
	_toasts.add_child(box)
	_expire(box, 4.0)
	while _toasts.get_child_count() > 4:
		_drop(_toasts.get_child(0) as Control)

func pickup(text: String, color: Color, item: ItemInstance = null, tag: StringName = &"", amount := 0) -> void:
	for row: Node in _feed.get_children():
		if tag != &"" and row.get_meta(&"tag", &"") == tag:
			amount += int(row.get_meta(&"amount"))
			_drop(row as Control)
	var row := UiKit.hbox(12)
	row.set_meta(&"tag", tag)
	row.set_meta(&"amount", amount)
	var l := UiKit.label(("+%d %s" % [amount, text]) if tag != &"" else text, 22, color)
	_shadow(l)
	row.add_child(l)
	if item:
		var rarity := item.rarity
		var def := item.definition()
		row.add_child(UiIcon.new(func(ci: CanvasItem, c: Vector2, r: float) -> void:
			UiGlyphs.rarity_frame(ci, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), rarity)
			UiGlyphs.item(ci, def, c, r * 0.65, color), 46.0))
		row.move_child(row.get_child(1), 0)
	_feed.add_child(row)
	_expire(row, 4.5)
	while _feed.get_child_count() > 5:
		_drop(_feed.get_child(0) as Control)

func _drop(c: Control) -> void:
	_fading = _fading.filter(func(f: Array) -> bool: return f[0] != c)
	c.get_parent().remove_child(c)
	c.queue_free()

func _on_resource(id: StringName, _total: int, delta: int) -> void:
	_calm.poke()
	if delta > 0:
		pickup(String(UiKit.RESOURCE_NAMES.get(id, id)).to_lower(), UiKit.BONE, null, id, delta)
	elif delta < 0:
		_lost[id] = int(_lost.get(id, 0)) - delta

func _on_subtitle(speaker: String, text: String, seconds: float) -> void:
	if not SettingsService.get_value(&"accessibility", &"subtitles"):
		return
	for c in _subtitle.get_children():
		_drop(c as Control)
	var box := UiKit.vbox(0)
	if speaker != "":
		box.add_child(_text(speaker, 24, Color("d9bd85"), UiKit.display(), HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_text(text, 28, UiKit.BONE, null, HORIZONTAL_ALIGNMENT_CENTER))
	_subtitle.add_child(box)
	_expire(box, seconds)

## Off-screen attack cue as text, with its side.
func caption(text: String, pos: Vector3) -> void:
	if not SettingsService.get_value(&"accessibility", &"subtitles"):
		return
	var cam := get_viewport().get_camera_3d()
	var side := ""
	if cam:
		if cam.is_position_in_frustum(pos):
			return
		var local := cam.global_transform.affine_inverse() * pos
		if local.z > absf(local.x):
			side = " detrás tuyo"
		else:
			side = " a tu derecha" if local.x > 0.0 else " a tu izquierda"
	var l := _text("[%s%s]" % [text, side], 23, Color("f2d9a0"), UiKit.italic(), HORIZONTAL_ALIGNMENT_CENTER)
	_captions.add_child(l)
	_expire(l, 2.0)
	while _captions.get_child_count() > 3:
		_drop(_captions.get_child(0) as Control)

func _on_hint(id: StringName) -> void:
	if not SettingsService.get_value(&"gameplay", &"tutorials"):
		return
	var text: String = HINTS.get(id, "")
	var quest: StringName
	if text == "":
		for q: StringName in QuestService.active_quests():
			var step := QuestService.current_step(q)
			if step and (step.id == id or step.target == id):
				text = step.hint
				quest = q
	if text != "":
		_tips.step(text, quest)

func _card(head: String, text: String, color: Color) -> void:
	_cards.push({"title": head, "line": text, "color": color})

func region_card(id: StringName) -> void:
	var def := Database.get_def(&"region", id) as RegionDefinition
	var levels := "Niveles %d a %d. " % [def.level_min, def.level_max] if def else ""
	_cards.push({"region": id, "title": def.display_name if def else UiKit.REGION_NAMES.get(id, String(id).capitalize()),
		"line": levels + "El botín depende del nivel del enemigo.", "color": UiKit.BRASS})

func _refresh_quests() -> void:
	_scan_goals()
	_tracker.refresh()

func _refresh_skills() -> void:
	_ultimate.visible = GameSession.stats.has_flag(&"def_meteoritos")
	var c := GameSession.character
	var expanded := c.can_use_bars()
	for id: StringName in HudLayout.EXTRA:
		_holders[id].visible = expanded
	var p := GameSession.player as Player
	for i in _skills.size():
		var s := _skills[i]
		var key := StringName(c.loadout.get(CharacterState.slot_at(i), &""))
		if key != s.spell:
			s.cooldown_left = 0.0
			s.ready_flash = 0.0
			s.cost = 0
			s.lacks_mana = false
		s.spell = key
		if i == 0 and is_instance_valid(p) and p.combat.loan != &"":
			s.spell = SpellFactory.make_key(p.combat.loan, &"proyectil")
		s.locked = (i == 1 and not GameSession.stats.has_flag(&"ranura_e")) or (i >= 2 and not GameSession.stats.has_flag(&"ranuras_rapidas"))
		# La Q vacía se ve: con candado hasta que la prueba pide elegir la técnica.
		var empty_q := i == 0 and s.spell == &"" and c.hero_class != ""
		if empty_q:
			s.locked = not QuestService.tutorial_done() and _trial_step() == &""
		s.visible = empty_q or (not s.locked and (s.spell != &"" or expanded)) # la barra crece a medida que se desbloquea
		s.queue_redraw()

## Paso de los primeros de la prueba de clase (&"" si no hay).
func _trial_step() -> StringName:
	var trial := get_tree().get_first_node_in_group(&"class_trial") as ClassTrial
	var id := trial.step_id() if trial else &""
	return id if id in [&"grimorio", &"equipar", &"usar"] else &""

func _spec(key: StringName) -> SpellSpec:
	var p := String(key).split(".")
	if p.size() != 3:
		return null
	return SpellFactory.build(StringName(p[0]), StringName(p[1]), StringName(p[2]), GameSession.player_combatant())

# --- Combat feedback ---

func _on_damaged(target: Combatant, hit: HitInfo, r: HitResult) -> void:
	var mine: bool = is_instance_valid(hit.source) and hit.source.faction == Combatant.Faction.PLAYER
	if target.faction == Combatant.Faction.PLAYER:
		_calm.poke()
		if r.final > 0.0:
			_vitals.hurt = 1.0
			_hurt = 1.0
		if is_instance_valid(hit.source) and hit.source != target:
			_from.append({"pos": hit.source.world_position(), "t": 1.2, "blocked": r.blocked or r.parried,
				"power": clampf(r.final / maxf(1.0, target.max_health()) * 5.0, 0.0, 1.0)})
		if r.blocked or r.parried:
			_mark = {"kind": "block", "t": 0.3}
		return
	_seen[target.get_instance_id()] = 6.0
	if not mine:
		return
	if not hit.tags.has(&"dot"):
		_mark = {"kind": "kill" if r.killed else ("block" if r.blocked else ("crit" if r.crit else "hit")), "t": 0.45 if r.killed else 0.25}
	if not SettingsService.get_value(&"gameplay", &"damage_numbers"):
		return
	var blocked := r.blocked and r.final < 1.0
	var text := "Bloqueado" if blocked else ("Esquivado" if r.dodged else str(roundi(r.final)))
	var element: StringName = &"escudo" if blocked else hit.element
	var color: Color = UiKit.ELEMENT.get(hit.element, UiKit.BONE)
	var ghost := target.get(&"owner_actor") as Espectro # muñecos y urnas no tienen dueño
	if ghost and ghost.ethereal:
		text += " etéreo"
		color = Color(0.35, 0.8, 1.0)
	_numbers.add(target.get_instance_id(), target.aim_point() + Vector3(0, 0.4, 0), r.final, text + ("!" if r.crit else "") + (" · Enlace" if r.linked else ""),
		element, color.lightened(0.25), r.crit, hit.tags.has(&"dot") and r.final >= 1.0)

func _on_enemy_state(state: StringName, enemy: Node3D) -> void:
	if state == &"ataque" and visible:
		var attack: Dictionary = enemy.get("attack")
		if EnemyAttacks.is_strong(attack):
			caption(CUES.get(EnemyAttacks.warning_sound(attack), "Ataque fuerte"), enemy.global_position)

func no_mana() -> void:
	_mark = {"kind": "mana", "t": 0.5}
	_vitals.flash = 1.0
	_calm.poke()

func _on_boss(boss: Node) -> void:
	_boss = boss
	_boss_bar = null
	for c in _boss_box.get_children():
		_boss_box.remove_child(c)
		c.queue_free()
	if boss == null:
		return
	var def := _enemy_def(boss)
	_boss_box.add_child(_text(def.display_name if def else "Jefe", 34, UiKit.BONE, UiKit.display(), HORIZONTAL_ALIGNMENT_CENTER))
	_boss_bar = UiBar.new(UiKit.HEALTH, Vector2(900, 22), 1.0)
	var bar := _boss_bar
	var phases: Array[float] = def.phases if def else []
	var marks := _layer(func() -> void: pass)
	marks.draw.connect(func() -> void:
		for f: float in phases:
			var x := (bar.size.x - bar.size.y * 0.6) * f + bar.size.y * 0.3
			marks.draw_line(Vector2(x + 5, 0), Vector2(x - 5, bar.size.y), UiKit.OBSIDIAN, 5.0)
			UiGlyphs.diamond(marks, Vector2(x + 6, -3), 5.0, UiKit.BONE))
	marks.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_boss_bar.add_child(marks)
	_boss_box.add_child(_boss_bar)
	_ignore_mouse(_boss_box)

func _enemy_def(body: Node) -> EnemyDefinition:
	return body.get("def") as EnemyDefinition

func _on_died() -> void:
	var lost := _lost.duplicate()
	get_tree().create_timer(1.6).timeout.connect(func() -> void:
		if is_inside_tree():
			UiManager.open(&"muerte", {"lost": lost}))

# --- Per frame ---

func _process(delta: float) -> void:
	var covered := UiManager.is_open() and not UiManager.PASSIVE.has(UiManager.current)
	visible = not covered
	if covered or get_tree().paused:
		# El mundo sigue detrás de las pantallas: al volver no aparecen de golpe los golpes viejos. Los carteles sí esperan.
		_numbers.clear()
		_calm.poke()
		_from.clear()
		_hurt = 0.0
		if is_instance_valid(_combatant) and _combatant.is_alive(): # gastar en un comercio no es perder
			_lost.clear()
		return
	if _prompt.visible and (not is_instance_valid(_focus_target) or _focus_target.get("enabled") == false):
		_on_focus(null)
	_update_player(delta)
	for f: Array in _fading.duplicate():
		f[1] -= delta
		var c: Control = f[0]
		c.modulate.a = clampf(f[1] * 2.0, 0.0, 1.0)
		if f[1] <= 0.0:
			_drop(c)
	for id: int in _seen.keys():
		_seen[id] -= delta
		if _seen[id] <= 0.0:
			_seen.erase(id)
	_numbers.tick(delta)
	for a in _from:
		a.t -= delta
	_from = _from.filter(func(a: Dictionary) -> bool: return a.t > 0.0)
	_mark.t = maxf(0.0, float(_mark.t) - delta)
	_hurt = maxf(0.0, _hurt - delta * 2.2)
	if not _lost.is_empty() and _combatant and _combatant.is_alive():
		_lost.clear()
	_tips.tick(delta)
	_scan -= delta
	if _scan <= 0.0:
		_scan = 0.25
		_refresh_quests()
		_refresh_skills()
	_fit_tracker()
	_cards.tick(delta)
	# Mientras el cartel presenta la misión, el rastreador espera.
	var presenting: bool = _cards.current.has("quest") and not _cards.current.get("done", false)
	_tracker.modulate.a = move_toward(_tracker.modulate.a, 0.0 if presenting else 1.0, delta * 4.0)
	_fade_calm(delta)
	_world.queue_redraw()
	_reticle.queue_redraw()
	_compass.queue_redraw()
	_ultimate.queue_redraw()

func _fade_calm(delta: float) -> void:
	var c := _combatant
	var busy := GameSession.in_combat or is_instance_valid(_boss) or (c != null and c.health < c.max_health() * 0.35)
	var a := _calm.tick(delta, busy, String(SettingsService.get_value(&"gameplay", &"hud_hide")))
	for id: StringName in [&"vitales", &"tecnicas", &"radar", &"barra_2", &"barra_3", &"barra_4", &"barra_5"]:
		_holders[id].modulate.a = a

var _side_timer := 0.0

func _update_player(_delta: float) -> void:
	_side_timer -= _delta
	var refresh_sides := _side_timer <= 0
	if refresh_sides:
		_side_timer = 0.1
	_combatant = GameSession.player_combatant()
	var c := _combatant
	if c == null:
		return
	if _vitals.update(c):
		_calm.poke()
	var caster := GameSession.player.get_node_or_null(^"SpellCaster")
	var remaining := c.weave_until - c.clock
	_weave_hint.visible = remaining > 0.0 and c.weave_target != 0 and not c.dead
	if _weave_hint.visible:
		_weave_hint.text = "%s  ·  mismo objetivo  ·  %.1f s" % ["Técnica +15 %" if c.weave_target > 0 else "Básico +25 %", remaining]
	var chain: Dictionary = (caster as SpellCaster).chain_next() if caster is SpellCaster else {"idx": -1, "left": 0.0}
	for i in _skills.size():
		var s := _skills[i]
		if i >= 6 and not refresh_sides:
			break
		if not s.visible or s.spell == &"":
			s.set_meta(&"combo", 0.0)
			continue
		var next: bool = chain.idx > 0 and s.visible and SpellFactory.Kit.index(c.hero_class, s.spell) == chain.idx
		if s.lazy and (next or float(s.get_meta(&"combo", 0.0)) > 0.0):
			s.queue_redraw()
		s.set_meta(&"combo", chain.left if next else 0.0)
		var spec := _spec(s.spell)
		var cost: float = (caster as SpellCaster).cost_of(spec) if spec and caster is SpellCaster else 0.0
		s.lacks_mana = cost > c.mana
		# Mientras se carga, el número muestra lo que va a gastar.
		if caster is SpellCaster and (caster as SpellCaster).holding and spec and (caster as SpellCaster).holding.key == spec.key:
			cost *= Formulas.charge_cost((caster as SpellCaster).overcharge_mult())
		s.cost = roundi(cost)
		if spec and caster and caster.has_method(&"cooldown_left"):
			s.set_cooldown(float(caster.call(&"cooldown_left", s.spell)), spec.cooldown)
	var sig := "%d/%d" % [c.procs.get(&"resonancia", 0), c.procs.get(&"furia", 0)]
	if c.clock < c.procs.get(&"velo_ninja", 0.0):
		sig += "velo%d" % ceili(c.procs[&"velo_ninja"] - c.clock)
	for id: StringName in c.statuses:
		sig += "%s:%d " % [id, ceili(c.statuses[id].time)]
	for id: StringName in GameSession.buffs:
		sig += "%s:%d:%d:%s " % [id, ceili(GameSession.buffs[id].left), GameSession.buff_stacks(id), GameSession.buffs[id].label]
	if sig != _status_sig:
		_status_sig = sig
		_refresh_statuses(c)
	if _post:
		var ratio := c.health / c.max_health()
		_post.set_shader_parameter(&"vida_baja", 1.0 - smoothstep(0.12, 0.45, ratio))
		_post.set_shader_parameter(&"maldicion", 1.0 if c.has_status(&"maldito") else 0.0)
		_post.set_shader_parameter(&"dano", _hurt * float(SettingsService.get_value(&"accessibility", &"flashes")))
	if is_instance_valid(_boss) and _boss_bar:
		var bc := _boss.get_node_or_null(^"Combatant") as Combatant
		if bc:
			_boss_bar.set_value(bc.health, bc.max_health())

func _refresh_statuses(c: Combatant) -> void:
	for n in _status_row.get_children():
		_status_row.remove_child(n)
		n.queue_free()
	if c.clock < c.procs.get(&"velo_ninja", 0.0):
		_status_chip("Sigilo %d s" % ceili(c.procs[&"velo_ninja"] - c.clock), Color("ab98ff"), true)
	if c.procs.has(&"furia"):
		_status_chip("Impulso %d/3" % int(c.procs[&"furia"]), Color("ffa064"), true)
	if c.procs.has(&"resonancia"):
		_status_chip("Resonancia %d/4" % int(c.procs[&"resonancia"]), Color("bc85ff"), true)
	for id: StringName in c.statuses:
		var d := Database.get_def(&"status", id) as StatusDefinition
		if d:
			_status_chip("%s %d s" % [d.display_name, ceili(c.statuses[id].time)], d.color, d.beneficial)
	for id: StringName in GameSession.buffs:
		var b: Dictionary = GameSession.buffs[id]
		if String(b.get(&"label", "")) != "":
			_status_chip("%s%s%s" % [b.label, " ×%d" % b.stacks if b.stacks > 1 else "", "" if id in SetEffects.STEADY else ", %d s" % ceili(b.left)], UiKit.RARITY[&"conjunto"], true)
	_ignore_mouse(_status_row)

func _status_chip(text: String, color: Color, good: bool) -> void:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override(&"panel", UiInkBox.make(Color(UiKit.OBSIDIAN, 0.85), color, 10.0, 10.0))
	var row := UiKit.hbox(8)
	# Shape tells buff (diamond) from debuff (downward wedge) without relying on colour.
	row.add_child(UiIcon.new(func(ci: CanvasItem, at: Vector2, r: float) -> void:
		if good:
			UiGlyphs.diamond(ci, at, r * 0.8, color)
		else:
			ci.draw_colored_polygon([at + Vector2(-r, -r * 0.6) * 0.85, at + Vector2(r, -r * 0.6) * 0.85, at + Vector2(0, r * 0.8)], color), 18.0))
	row.add_child(UiKit.label(text, 19))
	box.add_child(row)
	_status_row.add_child(box)

# --- Drawing ---

## Encima de cada casilla: la siguiente de la cadena late con su tecla y la cuenta, y destello al volver.
func _draw_skill_extra(s: UiSkill) -> void:
	var px := s.size.x
	var c := Vector2(px / 2.0, px / 2.0)
	var flashes := float(SettingsService.get_value(&"accessibility", &"flashes"))
	if s.ready_flash > 0.0:
		s.draw_circle(c, px / 2.0 - 3.0, Color(1, 1, 1, s.ready_flash * s.ready_flash * 0.6 * flashes))
	if s == _skills[0] and not s.locked and _trial_step() != &"":
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
		s.draw_arc(c, px / 2.0 + 4.0 + pulse * 6.0, 0, TAU, 48, Color(UiGlyphs.QUEST_GOLD, 0.5 + 0.5 * pulse), 4.0, true)
		var note := "Usala" if s.spell != &"" else "Elegí una técnica"
		s.draw_string_outline(UiKit.bold(), Vector2(c.x - 120.0, -18.0), note, HORIZONTAL_ALIGNMENT_CENTER, 240.0, UiKit.fs(20), 7, UiKit.OBSIDIAN)
		s.draw_string(UiKit.bold(), Vector2(c.x - 120.0, -18.0), note, HORIZONTAL_ALIGNMENT_CENTER, 240.0, UiKit.fs(20), UiGlyphs.QUEST_GOLD)
	var left := float(s.get_meta(&"combo", 0.0))
	if left <= 0.0:
		return
	var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)
	var color := UiGlyphs.QUEST_GOLD
	s.draw_arc(c, px / 2.0 + 4.0 + beat * 5.0, 0, TAU, 48, Color(color, 0.35 + 0.35 * beat), 3.0, true)
	s.draw_arc(c, px / 2.0 + 1.0, -PI / 2.0, -PI / 2.0 + TAU * left, 48, color, 6.0, true)
	if px < 60.0:
		return
	var tag := Rect2(c.x - 34.0, -46.0 - beat * 4.0, 68.0, 32.0)
	s.draw_rect(tag, color)
	s.draw_string(UiKit.bold(), Vector2(tag.position.x, tag.position.y + 23.0), s.key_text, HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, UiKit.fs(20), UiKit.OBSIDIAN)

func _draw_reticle() -> void:
	var c := _reticle
	var t: float = _mark.t
	var kind: String = _mark.kind if t > 0.0 else ""
	for a: float in [0.0, 0.5, 1.0, 1.5]:
		c.draw_arc(Vector2.ZERO, 11.0, a * PI + 0.35, a * PI + 0.95, 6, Color(0, 0, 0, 0.6), 3.5, true)
		c.draw_arc(Vector2.ZERO, 11.0, a * PI + 0.35, a * PI + 0.95, 6, Color(UiKit.BONE, 0.85), 1.5, true)
	c.draw_circle(Vector2.ZERO, 3.0, Color(0, 0, 0, 0.6))
	c.draw_circle(Vector2.ZERO, 1.8, UiKit.BONE)
	var me := GameSession.player as Player
	var load_ := me.combat.charge_shown() if is_instance_valid(me) and me.combat else 0.0
	if load_ > 0.0:
		c.draw_arc(Vector2.ZERO, 19.0, -PI / 2.0, -PI / 2.0 + TAU * load_, 40, Color(0, 0, 0, 0.6), 6.0, true)
		c.draw_arc(Vector2.ZERO, 19.0, -PI / 2.0, -PI / 2.0 + TAU * load_, 40, UiKit.BRASS.lightened(0.3) if load_ < 1.0 else UiGlyphs.QUEST_GOLD.lightened(0.3), 3.0, true)
	match kind:
		"hit", "crit", "kill":
			var color := UiKit.BONE if kind == "hit" else (UiKit.FRACTURE if kind == "crit" else UiKit.BAD)
			var far := 24.0 if kind == "hit" else 34.0
			for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				c.draw_line(d.normalized() * 14.0, d.normalized() * far, Color(0, 0, 0, 0.6), 6.0, true)
				c.draw_line(d.normalized() * 14.0, d.normalized() * far, color, 3.0, true)
			if kind == "kill":
				UiGlyphs.diamond(c, Vector2.ZERO, 9.0 + t * 30.0, color, false)
		"block":
			c.draw_arc(Vector2.ZERO, 22.0, PI * 0.15, PI * 0.85, 16, UiKit.BRASS, 4.0, true)
		"mana":
			var x := sin(t * 60.0) * 5.0
			for i in 6:
				c.draw_arc(Vector2(x, 0), 24.0, i * TAU / 6.0, i * TAU / 6.0 + 0.55, 6, HudVitals.color_of(GameSession.character.hero_class).lightened(0.3), 3.0, true)
			var msg := "Sin " + String(SpellFactory.Kit.RESOURCES.get(GameSession.character.hero_class, "Maná")).to_lower()
			c.draw_string_outline(UiKit.bold(), Vector2(-120, 54), msg, HORIZONTAL_ALIGNMENT_CENTER, 240, UiKit.fs(21), 7, UiKit.OBSIDIAN)
			c.draw_string(UiKit.bold(), Vector2(-120, 54), msg, HORIZONTAL_ALIGNMENT_CENTER, 240, UiKit.fs(21), HudVitals.color_of(GameSession.character.hero_class).lightened(0.4))
	var cam := get_viewport().get_camera_3d()
	for a in _from:
		if cam == null:
			break
		var local: Vector3 = cam.global_transform.affine_inverse() * (a.pos as Vector3)
		var ang := atan2(local.z, local.x)
		var color := Color(UiKit.BRASS if a.blocked else Color("e0453a"), minf(1.0, a.t))
		var fat := 8.0 + 12.0 * float(a.power)
		c.draw_arc(Vector2.ZERO, 150.0, ang - 0.34, ang + 0.34, 24, Color(UiKit.OBSIDIAN, color.a * 0.7), fat + 5.0, true)
		c.draw_arc(Vector2.ZERO, 150.0, ang - 0.34, ang + 0.34, 24, color, fat, true)
		# Punta que señala de dónde vino.
		var out := Vector2.from_angle(ang)
		var side := out.orthogonal() * (18.0 + 10.0 * float(a.power))
		var base := out * (152.0 + fat / 2.0)
		c.draw_colored_polygon(PackedVector2Array([base + side, base + out * (26.0 + 18.0 * float(a.power)), base - side]), color)

func _draw_ultimate() -> void:
	var u := _ultimate
	var center := Vector2(48, 48)
	var p := GameSession.player
	var charge := 0.0
	var element: StringName
	if is_instance_valid(p):
		var v: Variant = p.get("ultimate_charge")
		charge = clampf(float(v), 0.0, 1.0) if v != null else 0.0
		var e: Variant = p.get("ultimate_element")
		element = StringName(e) if e != null else &""
	var unlocked := GameSession.stats.has_flag(&"def_meteoritos")
	var color: Color = UiKit.ELEMENT.get(element, UiKit.BRASS)
	u.draw_circle(center, 47.0, Color(UiKit.OBSIDIAN, 0.82))
	u.draw_arc(center, 45.0, 0, TAU, 56, Color(UiKit.BRASS_DIM, 0.7), 3.0, true)
	if unlocked:
		u.draw_arc(center, 45.0, -PI / 2.0, -PI / 2.0 + TAU * charge, 56, color.lightened(0.2), 5.0, true)
		if element != &"":
			UiGlyphs.rune(u, element, center, 27.0, Color(color.lightened(0.3), 1.0 if charge >= 1.0 else 0.45))
		else:
			UiGlyphs.diamond(u, center, 20.0, Color(color, 1.0 if charge >= 1.0 else 0.4), false)
		if charge >= 1.0:
			u.draw_arc(center, 51.0 + sin(Time.get_ticks_msec() * 0.006) * 2.0, -0.3, PI * 1.55, 56, UiKit.FRACTURE, 2.0, true)
	else:
		u.draw_arc(center + Vector2(0, -7), 9, PI, TAU, 12, UiKit.ASH, 2.0, true)
		u.draw_rect(Rect2(center + Vector2(-13, -7), Vector2(26, 19)), UiKit.ASH, false, 2.0)
	var text := UiKit.key_label(&"definitiva")
	var y := 96 + UiKit.fs(20)
	u.draw_string_outline(UiKit.bold(), Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, 96, UiKit.fs(18), 6, UiKit.OBSIDIAN)
	u.draw_string(UiKit.bold(), Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, 96, UiKit.fs(18), UiKit.BONE)

func _draw_compass() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var c := _compass
	var w := c.size.x
	var fwd := -cam.global_basis.z
	var heading := atan2(fwd.x, -fwd.z)
	var span := PI * 0.6
	var x_of := func(bearing: float) -> float: return w / 2.0 + wrapf(bearing - heading, -PI, PI) / span * w / 2.0
	c.draw_line(Vector2(w * 0.04, 30), Vector2(w * 0.93, 30), Color(UiKit.BRASS, 0.75), 1.5)
	UiGlyphs.diamond(c, Vector2(w / 2.0, 30), 5.0, UiKit.BONE)
	for i in 24:
		var b := i * TAU / 24.0
		var x: float = x_of.call(b)
		if x < w * 0.04 or x > w * 0.93:
			continue
		if i % 6 == 0:
			var letter: String = ["N", "E", "S", "O"][i / 6]
			c.draw_string_outline(UiKit.display(), Vector2(x - 20, 24), letter, HORIZONTAL_ALIGNMENT_CENTER, 40, UiKit.fs(26), 7, UiKit.OBSIDIAN)
			c.draw_string(UiKit.display(), Vector2(x - 20, 24), letter, HORIZONTAL_ALIGNMENT_CENTER, 40, UiKit.fs(26), UiKit.BONE)
		else:
			c.draw_line(Vector2(x, 30), Vector2(x, 22 if i % 3 == 0 else 26), Color(UiKit.BRASS, 0.8), 1.5)
	var marked := {}
	for g: Dictionary in _goals:
		marked[g.place.id] = true
	for n: Node in get_tree().get_nodes_in_group(&"poi"):
		var poi := n as Node3D
		if poi == null:
			continue
		var d := poi.global_position - cam.global_position
		var x: float = x_of.call(atan2(d.x, -d.z))
		if x < w * 0.04 or x > w * 0.93:
			continue
		var id := StringName(poi.get_meta(&"poi_id", poi.name))
		if marked.has(id):
			continue # lo dibuja el marcador de misión
		UiGlyphs.diamond(c, Vector2(x, 42), 5.0, UiKit.BRASS, false)
		if absf(x - w / 2.0) < 60.0:
			_compass_label(Vector2(x, 68), "%s, %d m" % [poi.get_meta(&"label", String(id).capitalize()), roundi(d.length())])
	for g: Dictionary in _goals:
		if not is_instance_valid(g.place.node):
			continue
		var d: Vector3 = (g.place.node as Node3D).global_position - cam.global_position
		var at: float = x_of.call(atan2(d.x, -d.z))
		# Los de misión van siempre (fuera del campo, pegados al borde); las ofertas, solo si caen dentro.
		if g.kind == &"ofrece" and (at < w * 0.04 or at > w * 0.93):
			continue
		var x := clampf(at, w * 0.04, w * 0.93)
		UiGlyphs.mark(c, g.kind, Vector2(x, 42), 7.0)
		# La seguida siempre con nombre; las otras, al mirarlas.
		if g.followed or absf(x - w / 2.0) < 60.0:
			_compass_label(Vector2(clampf(x, minf(200.0, w / 2.0), maxf(w - 200.0, w / 2.0)), 68 if g.followed else 92),
				"%s, %d m" % [g.place.name, roundi(d.length())])

func _compass_label(at: Vector2, text: String) -> void:
	var from := at - Vector2(200, 0)
	_compass.draw_string_outline(UiKit.font(), from, text, HORIZONTAL_ALIGNMENT_CENTER, 400, UiKit.fs(19), 7, UiKit.OBSIDIAN)
	_compass.draw_string(UiKit.font(), from, text, HORIZONTAL_ALIGNMENT_CENTER, 400, UiKit.fs(19), UiKit.BONE)

func _draw_world() -> void:
	var c := _world
	if _combatant:
		for id: StringName in _combatant.statuses:
			if STATUS_TINT.has(id):
				_edge(c, STATUS_TINT[id])
				break
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var fwd := -cam.global_basis.z
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		var body := n as Node3D
		var cb := n.get_node_or_null(^"Combatant") as Combatant
		if body and n.has_signal(&"state_changed") and not n.is_connected(&"state_changed", _on_enemy_state):
			n.connect(&"state_changed", _on_enemy_state.bind(body))
		if body == null or cb == null or not cb.is_alive() or body == _boss:
			continue
		var head := cb.aim_point() + Vector3(0, 0.9, 0)
		var to := head - cam.global_position
		var looked := to.length() < 30.0 and fwd.angle_to(cb.aim_point() - cam.global_position) < 0.09
		if cam.is_position_behind(head) or (not looked and not _seen.has(cb.get_instance_id())):
			continue
		var at := cam.unproject_position(head)
		var def := _enemy_def(body)
		var affixes: Array = body.get("affixes") if body.get("affixes") != null else []
		var elite: bool = body.get("elite") == true or not affixes.is_empty()
		var w := 180.0 if elite else 140.0
		var frac := cb.health / cb.max_health()
		c.draw_rect(Rect2(at + Vector2(-w / 2 - 2, -2), Vector2(w + 4, 12)), Color(UiKit.OBSIDIAN, 0.85))
		c.draw_rect(Rect2(at + Vector2(-w / 2, 0), Vector2(w * frac, 8)), UiKit.HEALTH.lightened(0.1))
		if elite:
			c.draw_line(at + Vector2(-w / 2 - 2, 12), at + Vector2(w / 2 - 16, 12), UiKit.BRASS, 1.5)
			UiGlyphs.diamond(c, at + Vector2(-w / 2 - 12, 4), 7.0, UiKit.RARITY[&"raro"])
		var title := "%s  nv. %d" % [def.display_name if def else "Enemigo", cb.level]
		if GameSession.character.hero_class == "Asesino":
			var attacker := GameSession.player_combatant()
			if attacker and cb.clock < cb.procs.get(StringName("corte_fin_%d" % attacker.uid), 0.0):
				title += "  ◆ %d/3" % int(cb.procs.get(StringName("corte_%d" % attacker.uid), 0))
		var y := at.y - 10.0
		if elite:
			var names := ", ".join(PackedStringArray(affixes.map(func(a: Variant) -> String: return String(a).capitalize())))
			_world_text(names, Vector2(at.x, y), 17, Color("f2d04e"))
			y -= UiKit.fs(19)
		_world_text(title, Vector2(at.x, y), 20, UiKit.BONE)
	if SettingsService.get_value(&"gameplay", &"quest_markers"):
		_draw_marks(cam)
	_numbers.draw(c, cam)

## Marcas sobre la gente y sobre el objetivo seguido. Fuera de pantalla no se dibuja nada.
func _draw_marks(cam: Camera3D) -> void:
	var bob := sin(Time.get_ticks_msec() * 0.004) * 4.0
	var target: Node3D
	var followed: Dictionary = {}
	for g: Dictionary in _goals:
		if g.followed and is_instance_valid(g.place.node):
			followed = g
			target = g.place.node
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		var npc := n as Npc
		if npc and npc.marker_kind != &"":
			_draw_mark(cam, npc, npc.marker_kind, npc.def.display_name, 60.0, bob if npc == target else 0.0)
	if target and not (target is Npc and (target as Npc).marker_kind != &""):
		_draw_mark(cam, target, &"mision", followed.place.name, INF, bob)

func _draw_mark(cam: Camera3D, node: Node3D, kind: StringName, who: String, reach: float, bob: float) -> void:
	var height := 2.3 if node is Npc else (1.4 if node is Interactable else 2.2)
	var head := node.global_position + Vector3(0, height, 0)
	var meters := cam.global_position.distance_to(node.global_position + Vector3(0, 1.0, 0))
	# De cerca se desvanece para no tapar la mira.
	var alpha := smoothstep(1.4, 2.5, meters)
	if meters > reach or alpha <= 0.0 or cam.is_position_behind(head):
		return
	var at := cam.unproject_position(head) + Vector2(0, bob)
	if not Rect2(Vector2.ZERO, _world.size).has_point(at):
		return
	var px := lerpf(28.0, 18.0, clampf((meters - 6.0) / 40.0, 0.0, 1.0))
	UiGlyphs.mark(_world, kind, at, px / 2.3, 0.0, alpha)
	if meters > 6.0 and at.distance_to(_world.size / 2.0) < 260.0:
		_world_text(who, at + Vector2(0, px * 0.6 + UiKit.fs(18)), 18, Color(UiKit.BONE, alpha))
		_world_text("%d m" % roundi(meters), at + Vector2(0, px * 0.6 + UiKit.fs(18) * 2.1), 16, Color(UiKit.ASH.lightened(0.2), alpha))

func _world_text(text: String, at: Vector2, size_px: int, color: Color, f: Font = null) -> void:
	var font_ := f if f else UiKit.font()
	_world.draw_string_outline(font_, at - Vector2(200, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 400, UiKit.fs(size_px), 7, Color(UiKit.OBSIDIAN, color.a))
	_world.draw_string(font_, at - Vector2(200, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 400, UiKit.fs(size_px), color)

func _edge(c: Control, color: Color) -> void:
	var s := c.size
	var k := 90.0
	var on := Color(color, 0.22)
	var off := Color(color, 0.0)
	for q: Array in [[Vector2.ZERO, Vector2(s.x, 0), Vector2(s.x - k, k), Vector2(k, k)], [Vector2(0, s.y), s, Vector2(s.x - k, s.y - k), Vector2(k, s.y - k)],
			[Vector2.ZERO, Vector2(0, s.y), Vector2(k, s.y - k), Vector2(k, k)], [Vector2(s.x, 0), s, Vector2(s.x - k, s.y - k), Vector2(s.x - k, k)]]:
		c.draw_polygon(PackedVector2Array(q), PackedColorArray([on, on, off, off]))
