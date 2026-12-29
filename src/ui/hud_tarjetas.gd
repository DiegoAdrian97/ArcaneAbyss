class_name HudTarjetas
extends Control
## Carteles del centro (misión nueva o cumplida, región, nivel): de a uno y en orden, sin pisarse.

const Diary := preload("res://src/ui/misiones.gd")
const SECONDS := 3.0

## {title, line, over, detail, color, sound, seconds, quest, done, region}
var queue: Array[Dictionary] = []
var current: Dictionary = {}
var _left := 0.0
var _box: VBoxContainer

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_box = UiKit.vbox(2)
	_box.mouse_filter = MOUSE_FILTER_IGNORE
	_box.custom_minimum_size.x = 1000
	add_child(_box)

func push(card: Dictionary) -> void:
	if card.has("region"): # ir y venir por la frontera no apila carteles
		queue = queue.filter(func(c: Dictionary) -> bool: return not c.has("region"))
		if current.has("region"):
			_clear()
	queue.append(card)

func tick(delta: float) -> void:
	if current.is_empty():
		if not queue.is_empty():
			_show(queue.pop_front())
		return
	_left -= delta
	var total := float(current.get("seconds", SECONDS))
	_box.modulate.a = minf(clampf((total - _left) * 5.0, 0.0, 1.0), clampf(_left * 2.5, 0.0, 1.0))
	if _left <= 0.0:
		_clear()

func _clear() -> void:
	current = {}
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()

## El texto de una misión se arma al mostrarlo: el primer objetivo puede haber cambiado mientras esperaba.
static func quest_card(id: StringName, done: bool) -> Dictionary:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q == null:
		return {}
	var out := {"title": q.display_name, "quest": id, "done": done, "seconds": SECONDS + (1.0 if done else 0.0),
		"over": "Misión cumplida" if done else "Misión nueva", "color": UiKit.GOOD if done else UiGlyphs.QUEST_GOLD,
		"sound": &"mision_completa" if done else &"mision_nueva"}
	if done:
		out["detail"] = "Recompensa: " + Diary.reward_text(QuestService.pay(q))
	else:
		out["line"] = first_sentence(q.description)
		var step := QuestService.current_step(id)
		if step:
			out["detail"] = "Primero: " + Diary._keys(step.text)
	return out

static func first_sentence(text: String) -> String:
	var cut := text.find(". ")
	return text if cut < 0 else text.left(cut + 1)

func _show(card: Dictionary) -> void:
	if card.has("quest") and not card.has("title"):
		card = quest_card(card.quest, card.get("done", false))
		if card.is_empty():
			return
	current = card
	_left = float(card.get("seconds", SECONDS))
	var color: Color = card.get("color", UiKit.BRASS)
	if card.get("over", "") != "":
		_line(card.over, 24, color, UiKit.italic())
	_line(card.title, 68, UiKit.BONE, UiKit.display())
	var rule := UiKit.rule(color)
	rule.custom_minimum_size.x = 420
	rule.size_flags_horizontal = SIZE_SHRINK_CENTER
	_box.add_child(rule)
	if card.get("line", "") != "":
		_line(card.line, 25, UiKit.BONE, UiKit.italic())
	if card.get("detail", "") != "":
		_line(card.detail, 27, color.lightened(0.2), UiKit.bold())
	_box.modulate.a = 0.0
	if card.get("sound", &"") != &"":
		AudioService.play(card.sound)

func _line(text: String, px: int, color: Color, f: Font) -> void:
	var l := UiKit.wrap_label(text, px, color, 1000.0, f)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override(&"font_outline_color", Color(UiKit.OBSIDIAN, 0.92))
	l.add_theme_constant_override(&"outline_size", 8)
	_box.add_child(l)
