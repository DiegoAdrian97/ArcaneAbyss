class_name HudMision
extends Control
## Seguimiento de misión a la derecha: la primera activa completa y hasta dos más en compacto.
## Sin caja: un lavado de tinta que se desvanece hacia la izquierda.

const W := 400.0
const GOLD := Color("d9bd85")

var _box: VBoxContainer
var _sig := ""
## misión -> [paso, progreso] de la última vez, para saber qué avanzó.
var _last: Dictionary = {}
var _objective: Label
var _count: Label
var _bar: Control
var _distance: Label
var _extra: Array[Control] = []
var _quest: StringName
var _tone := UiKit.BONE
var _fill := 0.0
## Segundos de resaltado que quedan.
var _new_step := 0.0
var _new_count := 0.0
## Ya se pintó sin resaltado: no hace falta tocar nada hasta que algo avance.
var _calm := false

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
	var entries := _entries()
	var offer := _offer() if entries.is_empty() else {}
	var sig := str(entries, offer.get("quest", ""), UiKit.ts(), UiKit.key_label(&"misiones"))
	if sig != _sig:
		_sig = sig
		_rebuild(entries, offer)
	if _distance:
		_distance.text = _where(entries[0] if not entries.is_empty() else {}, offer)
		_distance.visible = _distance.text != ""

func _entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q: StringName in QuestService.active_quests():
		var def := Database.get_def(&"quest", q) as QuestDefinition
		if def == null or out.size() >= 3:
			continue
		var step := QuestService.current_step(q)
		var label := step.text if step else "Elegí tu recompensa en el diario."
		if step and q in [&"contrato_vigilia", &"contrato_hierro"]:
			label = "Asesinados %d/%d %s" % [QuestService.progress(q), step.count, "espectros" if q == &"contrato_vigilia" else "guardianes"]
		out.append({"quest": q, "name": def.display_name, "step": step.id if step else &"eleccion",
			"text": label, "hint": step.hint if step else "",
			"count": step.count if step else 1, "progress": QuestService.progress(q), "turn": QuestPlaces.is_turn_in(q)})
	return out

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

func _rebuild(entries: Array[Dictionary], offer: Dictionary) -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	_objective = null
	_count = null
	_bar = null
	_distance = null
	_calm = false
	_extra.clear()
	var seen := {}
	var sound: StringName = &""
	for i in entries.size():
		var e := entries[i]
		var turn: bool = e.turn
		var tone := UiGlyphs.QUEST_GOLD if turn else UiKit.BONE
		var progress := "%d/%d" % [e.progress, e.count] if e.count > 1 and e.quest not in [&"contrato_vigilia", &"contrato_hierro"] else ""
		if i == 0:
			_line(e.name, 32, GOLD, UiKit.display())
			_objective = _line(("?  " if turn else "") + e.text, 25, tone, UiKit.bold() if turn else null)
			_tone = tone
			_quest = e.quest
			if progress != "":
				_count = _line(progress, 46, UiKit.BONE, UiKit.bold())
				_fill = clampf(float(e.progress) / e.count, 0.0, 1.0)
				_bar = UiKit.spacer(Vector2(W, 8))
				_bar.draw.connect(_draw_bar.bind(_bar))
				_box.add_child(_bar)
			if e.hint != "":
				_box.add_child(UiKit.keyed(e.hint, 20, GOLD, W))
			_distance = _line("", 20, UiKit.ASH.lightened(0.25))
		else:
			var group := UiKit.vbox(0)
			group.mouse_filter = MOUSE_FILTER_IGNORE
			_box.add_child(group)
			_extra.append(group)
			for l: Label in [_line(e.name, 23, GOLD.darkened(0.12), UiKit.display()),
					_line(("? " if turn else "") + e.text + (" · " + progress if progress else ""), 19, UiGlyphs.QUEST_GOLD if turn else UiKit.ASH.lightened(0.2))]:
				l.reparent(group, false)
		var now := [e.step, e.progress]
		var before: Array = _last.get(e.quest, [])
		if before != now:
			if i == 0:
				if before.is_empty() or before[0] != e.step:
					_new_step = 2.0
				else:
					_new_count = 0.6
			if not before.is_empty():
				sound = &"mision_paso" if before[0] != e.step else &"ui_mover"
		seen[e.quest] = now
	_last = seen
	if sound != &"":
		AudioService.play(sound)
	if not offer.is_empty():
		_line("Alguien te busca", 32, UiGlyphs.QUEST_GOLD, UiKit.display())
		_distance = _line("", 24, UiKit.BONE)
	if not entries.is_empty():
		var foot := UiKit.hbox(10)
		foot.mouse_filter = MOUSE_FILTER_IGNORE
		foot.add_child(UiKit.keycap(UiKit.key_label(&"misiones"), 18))
		var diary := UiKit.label("Diario", 19, UiKit.ASH.lightened(0.2))
		diary.add_theme_color_override(&"font_outline_color", Color(UiKit.OBSIDIAN, 0.9))
		diary.add_theme_constant_override(&"outline_size", 6)
		foot.add_child(diary)
		_box.add_child(foot)

## Esconde las misiones secundarias si la lista no entra en `room` píxeles de alto.
func fit(room: float) -> void:
	var height := _box.get_combined_minimum_size().y
	for i in range(_extra.size() - 1, -1, -1):
		var g := _extra[i]
		var h := g.get_combined_minimum_size().y + 6.0
		if g.visible and height > room:
			g.visible = false
			height -= h
		elif not g.visible and height + h <= room:
			g.visible = true
			height += h
	_box.size = Vector2(W, height)
	size = Vector2(W, height)

func _draw_bar(bar: Control) -> void:
	var hot := clampf(_new_count / 0.6, 0.0, 1.0) * _flashes()
	bar.draw_rect(Rect2(0, 1, W, 6), Color(UiKit.OBSIDIAN, 0.85))
	bar.draw_rect(Rect2(1, 2, W - 2, 4), Color(UiKit.BRASS_DIM, 0.6))
	bar.draw_rect(Rect2(1, 2, (W - 2) * _fill, 4), UiKit.BRASS.lightened(0.15).lerp(Color.WHITE, hot))

func _flashes() -> float:
	return float(SettingsService.get_value(&"accessibility", &"flashes"))

func _process(delta: float) -> void:
	_new_step = maxf(0.0, _new_step - delta)
	_new_count = maxf(0.0, _new_count - delta)
	if _new_step <= 0.0 and _new_count <= 0.0 and _calm:
		return
	_calm = _new_step <= 0.0 and _new_count <= 0.0
	if _objective:
		# Con los destellos en 0 el paso nuevo igual queda marcado, en dorado y quieto.
		var k := clampf(_new_step, 0.0, 1.0)
		_objective.add_theme_color_override(&"font_color", _tone.lerp(UiGlyphs.QUEST_GOLD, k))
	if _count:
		_count.add_theme_color_override(&"font_color", UiKit.BONE.lerp(UiGlyphs.QUEST_GOLD, clampf(_new_count / 0.6, 0.0, 1.0)))
		_bar.queue_redraw()
	queue_redraw()

func _draw() -> void:
	if _box.get_child_count() == 0:
		return
	_wash(Rect2(-190, -46, size.x + 222, size.y + 92), [0.0, 0.62, 0.86], [0.0, 46.0])
	var glow := clampf(_new_step - 1.2, 0.0, 1.0) * _flashes()
	if _objective and glow > 0.0:
		var r := _objective.get_rect()
		_wash(Rect2(-60, r.position.y - 6, size.x + 92, r.size.y + 12), [0.0, 0.5, 0.5], [0.0, 6.0], Color(UiKit.BRASS, glow))

## Degradé de tinta: opacidad por columna (borde izquierdo, inicio del texto, derecha) y bordes blandos arriba y abajo.
func _wash(r: Rect2, alpha: Array, fade: Array, color := UiKit.OBSIDIAN) -> void:
	var xs := [r.position.x, r.position.x + (r.size.x - size.x) * 1.05, r.end.x]
	var ys := [r.position.y, r.position.y + float(fade[1]), r.end.y - float(fade[1]), r.end.y]
	for i in 2:
		for j in 3:
			var top := 0.0 if j == 0 else 1.0
			var low := 0.0 if j == 2 else 1.0
			var a := Color(color, color.a * float(alpha[i]) * top)
			var b := Color(color, color.a * float(alpha[i + 1]) * top)
			var c := Color(color, color.a * float(alpha[i + 1]) * low)
			var d := Color(color, color.a * float(alpha[i]) * low)
			draw_polygon(PackedVector2Array([Vector2(xs[i], ys[j]), Vector2(xs[i + 1], ys[j]), Vector2(xs[i + 1], ys[j + 1]), Vector2(xs[i], ys[j + 1])]),
				PackedColorArray([a, b, c, d]))
