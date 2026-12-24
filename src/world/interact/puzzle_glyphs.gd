class_name PuzzleGlyphs
extends Node3D
## Tres glifos que hay que tocar en orden. Equivocarse los apaga.

signal solved()

@export var uid: StringName
@export var order: Array[int] = [2, 0, 1]
@export var symbols: Array[String] = ["☾", "✦", "▲"]
@export var sets_flag: StringName
@export var reveals: Array[NodePath] = []

var step := 0
var glyphs: Array[Glyph] = []

class Glyph:
	extends Interactable
	var index := 0
	var symbol := ""
	var mark: Label3D

	func _setup() -> void:
		prompt = "Tocar el glifo " + symbol
		add_child(Props.box(Vector3(0.6, 1.1, 0.25), Color(0.36, 0.36, 0.4), Vector3(0, 0.55, 0)))
		mark = Props.label(symbol, Color(0.4, 0.4, 0.45), Vector3(0, 1.35, 0))
		mark.font_size = 96
		add_child(mark)

	func _use(_player: Node) -> bool:
		return (get_parent() as PuzzleGlyphs).press(index)

func _ready() -> void:
	if uid == &"":
		uid = Interactable.auto_uid(self)
	for i in order.size():
		var g := Glyph.new()
		g.index = i
		g.symbol = symbols[i % symbols.size()]
		g.uid = StringName("%s/%d" % [uid, i])
		g.quest_id = uid
		g.position = Vector3((i - 1) * 1.4, 0, 0)
		add_child(g)
		glyphs.append(g)
	if is_done():
		_finish()

func is_done() -> bool:
	return GameSession.world.opened.has(uid)

func press(index: int) -> bool:
	if is_done():
		return false
	var g := glyphs[index]
	if order[step] != index:
		step = 0
		for other in glyphs:
			other.mark.modulate = Color(0.4, 0.4, 0.45)
		g.sound(&"ui_error")
		return false
	step += 1
	g.mark.modulate = Color(0.5, 0.9, 1.0)
	g.sound(StringName("impacto_arcano"))
	g.vfx(Color(0.5, 0.9, 1.0), 10, 1.3)
	if step == order.size():
		GameSession.world.opened[uid] = true
		_finish()
		g.sound(&"hechizo_descubierto")
		QuestService.notify(&"interact", uid)
		solved.emit()
	return true

func _finish() -> void:
	for g in glyphs:
		g.enabled = false
		g.mark.modulate = Color(0.5, 0.9, 1.0)
	if sets_flag != &"":
		GameSession.set_flag(sets_flag, true)
	for p in reveals:
		var n := get_node_or_null(p)
		if n and n.has_method(&"reveal"):
			n.call(&"reveal")
