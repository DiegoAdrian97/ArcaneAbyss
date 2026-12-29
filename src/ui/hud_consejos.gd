class_name HudConsejos
extends RefCounted
## Enseña cada tecla cuando hace falta: de a una, una sola vez por personaje. Usa el panel _hint del HUD.

const SECONDS := 10.0
## Lo que la pista de un paso ya enseñó no se repite como consejo.
const TAUGHT := {"{inventario}": &"inventario", "{esquivar}": &"esquivar"}

var _hud: Control
var _queue: Array[StringName] = []
var _text := ""
var _quest: StringName
var _step: StringName
var _left := 0.0
var _fixed := false ## Indicación del Despertar o de una prueba: no se va sola.

func _init(hud: Control) -> void:
	_hud = hud
	var b := EventBus
	b.quest_completed.connect(offer.bind(&"misiones").unbind(1))
	b.quest_started.connect(_on_quest)
	b.item_looted.connect(offer.bind(&"inventario").unbind(1))
	b.equipment_changed.connect(_on_equipment)
	b.combat_state_changed.connect(_on_combat)
	b.actor_damaged.connect(_on_damaged)
	b.level_up.connect(offer.bind(&"progreso").unbind(1))
	b.rune_unlocked.connect(offer.bind(&"grimorio").unbind(1))
	b.loadout_changed.connect(_on_loadout)
	b.poi_discovered.connect(_on_poi)

func _on_quest(id: StringName) -> void:
	if id != &"m1_despertar":
		offer(&"misiones")

func _on_equipment(slot: StringName) -> void:
	if slot == &"arma_principal" and GameSession.character.equipment.has(slot):
		offer(&"combate")

func _on_combat(on: bool) -> void:
	if on:
		offer(&"combate")

func _on_damaged(target: Combatant, hit: HitInfo, r: HitResult) -> void:
	if target.faction != Combatant.Faction.PLAYER or r.final <= 0.0:
		return
	offer(&"trampa" if hit.tags.has(&"trampa") else &"esquivar")
	if target.health < target.max_health() * 0.5:
		offer(&"pocion")

func _on_loadout() -> void:
	if GameSession.character.loadout.get(&"q", &"") != &"":
		offer(&"hechizo")

func _on_poi(id: StringName) -> void:
	if not String(id).begins_with("rescoldo"):
		offer(&"mapa")

## Frase del consejo, o "" si todavía no se puede usar.
func text_of(id: StringName) -> String:
	var res := String(SpellFactory.Kit.RESOURCES.get(GameSession.character.hero_class, "Maná")).to_lower()
	match id:
		&"misiones": return "{misiones} abre el diario: todas tus misiones y dónde se hacen."
		&"inventario": return "{inventario} abre la mochila: lo que juntaste está ahí."
		&"combate":
			var p := GameSession.player as Player
			var weapon: StringName = p.combat.weapon_kind() if is_instance_valid(p) and p.combat else &""
			return "{atacar} dispara. Mantenelo para cargar: pega más. Acertar te devuelve %s." % res if weapon in [&"arco", &"baston", &"varita"] \
				else "{atacar} golpea, {secundario} bloquea. Mantené {atacar} para un golpe fuerte. Acertar te devuelve %s." % res
		&"esquivar": return "{esquivar} esquiva el golpe. Gasta resistencia."
		&"trampa": return "Pisaste una placa con pinchos. Tiembla antes de saltar: salí o rodeala por el borde."
		&"pocion": return _potion()
		&"progreso": return "{personaje} reparte tus puntos, {talentos} elige un talento."
		&"grimorio": return "{grimorio} abre el grimorio, con tus técnicas."
		&"hechizo": return "{habilidad_q} lanza tu técnica. Mantenela para cargarla: pega más y gasta más %s." % res
		&"mapa": return "{mapa} abre el mapa."
		&"luz": return "{luz} enciende una luz que te acompaña."
		&"definitiva": return "{definitiva} desata tu definitiva: ya está cargada."
		&"montar_caballo": return "Va a un solo paso: {esquivar} embiste, un envión corto. {montura} baja, y si atacás o usás algo, bajás solo."
		&"montar_buey": return "{esquivar} embiste. En las alforjas, atrás, está tu baúl. {montura} baja."
		&"montar_pantera": return "{esquivar} salta sobre el enemigo que mirás. {saltar} trepa lo que otros no. {montura} baja."
		&"montar_grifo": return "{saltar} levanta vuelo. {montura} baja, en tierra."
		&"volar": return "Va hacia donde mirás. {saltar} sube, {mover_atras} frena y baja, {esquivar} embiste."
	return ""

func _potion() -> String:
	var c := GameSession.character
	for i in c.consumables.size():
		if InventoryService.count_of(c.consumables[i]) > 0 and _heals(c.consumables[i]) and SettingsService.binding(StringName("consumible_%d" % (i + 1))) != "":
			return "{consumible_%d} toma la poción y te cura. Los cuadritos sobre la vida son tus consumibles." % (i + 1)
	for it: ItemInstance in c.inventory:
		if _heals(it.base_id):
			return "Tenés una poción: abrí la mochila con {inventario} y tomala."
	return ""

func _heals(id: StringName) -> bool:
	var d := Database.get_def(&"item", id) as ItemDefinition
	return d != null and float(d.use_effects.get("vida", 0)) > 0.0

func offer(id: StringName) -> void:
	# Mientras dura el tutorial enseñan los pasos.
	if not SettingsService.get_value(&"gameplay", &"tutorials") or QuestService.state(&"m1_despertar") == &"activa" or not QuestService.tutorial_done() \
			or _queue.has(id) or GameSession.flag(StringName("tecla_" + id), false):
		return
	if text_of(id) != "":
		_queue.append(id)

## Pista de un paso de misión: se muestra ya, en lugar de lo que hubiera.
func step(template: String, quest: StringName) -> void:
	for token: String in TAUGHT:
		if template.contains(token):
			GameSession.set_flag(StringName("tecla_" + TAUGHT[token]), true)
			_queue.erase(TAUGHT[token])
	_quest = quest
	var s := QuestService.current_step(quest)
	_step = s.id if s else &""
	_fixed = quest == &"m1_despertar"
	_show(template)

func _show(template: String) -> void:
	_text = template
	_left = SECONDS
	redraw()

## El HUD se rearma al cambiar el tamaño del texto o las teclas.
func redraw() -> void:
	var panel: PanelContainer = _hud.get(&"_hint")
	for c in panel.get_children():
		panel.remove_child(c)
		c.queue_free()
	panel.visible = _text != ""
	if _text == "":
		return
	var box := UiKit.vbox(6)
	var lines := _text.split("\n")
	for i in lines.size():
		# Indicación fija: manda lo que hay que hacer; título y omitir quedan en voz baja.
		var size := 24
		if _fixed:
			size = 28 if lines.size() == 1 or i == 1 else (18 if i == 0 or i == lines.size() - 1 else 22)
		box.add_child(UiKit.keyed(lines[i], size, UiKit.ASH if size == 18 else UiKit.BONE, 400.0, size + 4))
	panel.add_child(box)
	panel.reset_size.call_deferred()

func clear() -> void:
	_text = ""
	redraw()

## Entre el Despertar y la prueba de clase, una sola orden: ir con el instructor.
static func waiting_text() -> String:
	var trial: Dictionary = ClassTrial.Trials.TRIALS.get(GameSession.character.hero_class, {})
	if trial.is_empty() or QuestService.tutorial_done() or QuestService.state(&"m1_despertar") == &"activa" \
			or GameSession.flag(&"prueba_activa", false):
		return ""
	var who := Database.get_def(&"npc", trial.npc) as NpcDefinition
	return "Tu prueba de clase\nHablá con %s en el claro, al oeste de la casa de Ysra." % who.display_name

## La indicación fija pisa a los consejos: nunca hay dos cosas explicando a la vez.
func _fixed_tick() -> bool:
	var want := QuestService.guide
	if want == "" and SettingsService.get_value(&"gameplay", &"tutorials"):
		var s := QuestService.current_step(&"m1_despertar")
		if s:
			want = s.hint
			_quest = &"m1_despertar"
			_step = s.id
		else:
			want = waiting_text()
	if want == "":
		if _fixed:
			_fixed = false
			clear()
		return false
	_fixed = true
	if _text != want:
		_show(want)
	return true

func tick(delta: float) -> void:
	if _fixed_tick():
		return
	if Lantern.is_night(GameSession.world.hour) or (is_instance_valid(World.current) and World.current.level_root \
			and World.current.level_root.has_method(&"layout_map")):
		offer(&"luz")
	var p := GameSession.player as Player
	if is_instance_valid(p) and p.ultimate_charge >= 1.0:
		offer(&"definitiva")
	if is_instance_valid(p) and p.riding.active():
		offer(&"volar" if p.riding.flying else StringName("montar_" + p.riding.id))
	if _text != "":
		_left -= delta
		var s := QuestService.current_step(_quest) if _quest != &"" else null
		if _left <= 0.0 or (_quest != &"" and (s == null or s.id != _step)):
			clear()
		return
	if _queue.is_empty() or not SettingsService.get_value(&"gameplay", &"tutorials"):
		return
	var id: StringName = _queue.pop_front()
	var template := text_of(id)
	if template != "":
		GameSession.set_flag(StringName("tecla_" + id), true)
		_quest = &""
		_show(template)

## Se va al usar la tecla que enseña (con un momento para alcanzar a leerlo).
func input(event: InputEvent) -> void:
	if _fixed or _text == "" or _left > SECONDS - 1.0 or UiManager.is_open():
		return
	for a: StringName in SettingsService.ACTIONS:
		if _text.contains("{%s}" % a) and event.is_action_pressed(a):
			clear()
			return
