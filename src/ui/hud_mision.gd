class_name HudMision
extends Control
## Rastreador compacto a la derecha: título, UN objetivo y la distancia. Las demás misiones viven en el diario.
## Al cambiar de paso el viejo se tacha y entra el nuevo.

const W := 400.0
const GOLD := Color("d9bd85")
const Diary := preload("res://src/ui/misiones.gd")
const STRIKE := 0.5 ## Lo que tarda la raya en tachar.
const GHOST := 1.6 ## Lo que se queda el paso tachado.

var _box: VBoxContainer
var _sig := ""
## Lo mostrado la última vez: {quest, step, progress, text}.
var _last: Dictionary = {}
var _objective: Label
var _ghost: Label
var _ghost_text := ""
var _ghost_left := 0.0
var _count: Label
var _bar: Control
var _distance: Label
var _fill := 0.0
var _new_count := 0.0

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size.x = W
	_box = UiKit.vbox(6)
	_box.mouse_filter = MOUSE_FILTER_IGNORE
	_box.custom_minimum_size.x = W
	add_child(_box)

## Reconstruye solo si cambió lo que se muestra; la distancia se actualiza siempre.
func refresh() -> void:
	visible = bool(SettingsService.get_value(&"gameplay", &"tracker"))
	var entry := _entry()
	var offer := _offer() if entry.is_empty() else {}
	var sig := str(entry, offer.get("quest", ""), UiKit.ts(), UiKit.key_label(&"misiones"))
	if sig != _sig:
		_sig = sig
		_rebuild(entry, offer)
	if _distance:
		_distance.text = _where(entry, offer)
		_distance.visible = _distance.text != ""

## La seguida (la primera activa), o {}.
func _entry() -> Dictionary:
	var job := Jobs.current() # el encargo que elegiste va primero
	if not Coop.story.following() and job >= 0 and not Jobs.blocked():
		return _job_entry(job)
	for q: StringName in QuestService.active_quests():
		var def := Database.get_def(&"quest", q) as QuestDefinition
		if def == null:
			continue
		var step := QuestService.current_step(q)
		var label := step.text if step else "Elegí tu recompensa en el diario."
		return {"quest": q, "name": def.display_name, "step": step.id if step else &"eleccion", "text": Diary._keys(label),
			"count": step.count if step else 1, "progress": QuestService.progress(q), "turn": QuestPlaces.is_turn_in(q)}
	return {}

func _job_entry(job: int) -> Dictionary:
	var m := Jobs.live if is_instance_valid(Jobs.live) else null
	var text := m.objective if m and m.objective != "" else String(Jobs.LIST[job].text)
	var bar := m.bar if m else -1.0
	# El paso es estable: el texto cambia seguido y no tiene que tacharse cada vez.
	return {"quest": &"encargo_mundo", "name": String(Jobs.LIST[job].title), "step": &"encargo", "text": text,
		"count": 100 if bar >= 0.0 else 1, "progress": roundi(bar * 100.0) if bar >= 0.0 else 0, "turn": false, "job": job}

## La oferta más cercana: {quest, place}.
func _offer() -> Dictionary:
	var best := {}
	for o: Dictionary in QuestPlaces.offers():
		if best.is_empty() or _meters(o.place) < _meters(best.place):
			best = o
	return best

func _meters(place: Dictionary) -> float:
	var p := GameSession.player
	return p.global_position.distance_to((place.node as Node3D).global_position) if is_instance_valid(p) and is_instance_valid(place.node) else INF

func _where(entry: Dictionary, offer: Dictionary) -> String:
	if not offer.is_empty():
		var m := _meters(offer.place)
		return "%s tiene algo para vos%s" % [offer.place.name, ", %d m" % roundi(m) if m < INF else ""]
	if entry.is_empty():
		return ""
	if entry.has("job"):
		var p := GameSession.player
		if not is_instance_valid(p):
			return ""
		if GameSession.world.region != &"valle" and entry.job != 6 and entry.job != 1:
			return "En el Valle de Ceniza"
		var at := Jobs.live.target if is_instance_valid(Jobs.live) else Jobs.beacon
		if not at.is_finite() or (entry.job in [1, 6]):
			return ""
		var to := at - p.global_position
		var side := ("este" if to.x > 0 else "oeste") if absf(to.x) > absf(to.z) else ("sur" if to.z > 0 else "norte")
		return "%d m al %s" % [roundi(to.length()), side]
	var q := Database.get_def(&"quest", entry.quest) as QuestDefinition
	if not RegionDefinition.playable(q.region):
		return "Esa región llega en una próxima versión."
	var place := QuestPlaces.objective(entry.quest)
	var meters := _meters(place) if not place.is_empty() else INF
	return "%s, %d m" % [place.name, roundi(meters)] if meters < INF else ""

func _line(text: String, size_px: int, color: Color, f: Font = null) -> Label:
	var l := UiKit.wrap_label(text, size_px, color, W, f)
	l.add_theme_color_override(&"font_outline_color", Color(UiKit.OBSIDIAN, 0.9))
	l.add_theme_constant_override(&"outline_size", 6)
	_box.add_child(l)
	return l

func _rebuild(entry: Dictionary, offer: Dictionary) -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	_objective = null
	_ghost = null
	_count = null
	_bar = null
	_distance = null
	if not offer.is_empty():
		_line("Alguien te busca", 30, UiGlyphs.QUEST_GOLD, UiKit.display())
		_distance = _line("", 22, UiKit.BONE)
	if entry.is_empty():
		_last = {}
		_ghost_left = 0.0
		return
	var same: bool = _last.get("quest") == entry.quest
	if same and _last.step != entry.step:
		_ghost_text = _last.text
		_ghost_left = GHOST
		AudioService.play(&"mision_paso")
	elif same and _last.progress != entry.progress and not entry.has("job"):
		_new_count = 0.6
		AudioService.play(&"ui_mover")
	elif not same:
		_ghost_left = 0.0
	_last = entry
	var turn: bool = entry.turn
	var progress := "%d/%d" % [entry.progress, entry.count] if entry.count > 1 else ""
	if entry.has("job") and entry.count > 1:
		progress = "%d %%" % entry.progress
	_line(entry.name, 30, GOLD, UiKit.display())
	if _ghost_left > 0.0:
		_ghost = _line(_ghost_text, 21, UiKit.ASH)
		_ghost.draw.connect(_draw_strike.bind(_ghost))
	_objective = _line(entry.text, 24, UiGlyphs.QUEST_GOLD if turn else UiKit.BONE, UiKit.bold())
	_objective.modulate.a = 0.0 if _ghost_left > GHOST - STRIKE else 1.0
	_objective.draw.connect(_draw_point.bind(_objective, &"entrega" if turn else &"mision"))
	if progress != "":
		_count = _line(progress, 34, UiKit.BONE, UiKit.bold())
		_fill = clampf(float(entry.progress) / entry.count, 0.0, 1.0)
		_bar = UiKit.spacer(Vector2(W, 8))
		_bar.draw.connect(_draw_bar.bind(_bar))
		_box.add_child(_bar)
	_distance = _line("", 19, UiKit.ASH.lightened(0.25))

func fit(room: float) -> void:
	var height := minf(room, _box.get_combined_minimum_size().y)
	_box.size = Vector2(W, height)
	size = Vector2(W, height)

func _draw_bar(bar: Control) -> void:
	var hot := clampf(_new_count / 0.6, 0.0, 1.0) * _flashes()
	bar.draw_rect(Rect2(0, 1, W, 6), Color(UiKit.OBSIDIAN, 0.85))
	bar.draw_rect(Rect2(1, 2, W - 2, 4), Color(UiKit.BRASS_DIM, 0.6))
	bar.draw_rect(Rect2(1, 2, (W - 2) * _fill, 4), UiKit.BRASS.lightened(0.15).lerp(Color.WHITE, hot))

func _draw_point(l: Label, kind: StringName) -> void:
	UiGlyphs.mark(l, kind, Vector2(-18, l.get_line_height() / 2.0), 6.0)

## Raya que avanza renglón por renglón.
func _draw_strike(l: Label) -> void:
	var done := clampf((GHOST - _ghost_left) / STRIKE, 0.0, 1.0) * l.get_line_count()
	var h := l.get_line_height()
	var full := minf(W, l.get_theme_font(&"font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size(&"font_size")).x)
	for i in l.get_line_count():
		var k := clampf(done - i, 0.0, 1.0)
		if k > 0.0:
			var y := h * (i + 0.55)
			l.draw_line(Vector2(0, y), Vector2(full * k, y), GOLD, 2.0)

func _flashes() -> float:
	return float(SettingsService.get_value(&"accessibility", &"flashes"))

func _process(delta: float) -> void:
	if _count:
		_new_count = maxf(0.0, _new_count - delta)
		_count.add_theme_color_override(&"font_color", UiKit.BONE.lerp(UiGlyphs.QUEST_GOLD, clampf(_new_count / 0.6, 0.0, 1.0)))
		_bar.queue_redraw()
	if _ghost_left > 0.0:
		_ghost_left -= delta
		if is_instance_valid(_ghost):
			_ghost.queue_redraw()
			_objective.modulate.a = clampf((GHOST - STRIKE - _ghost_left) * 3.0, 0.0, 1.0)
			if _ghost_left <= 0.0:
				_box.remove_child(_ghost)
				_ghost.queue_free()
				_ghost = null
				_objective.modulate.a = 1.0
