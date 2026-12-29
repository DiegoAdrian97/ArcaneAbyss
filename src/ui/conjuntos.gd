extends UiScreen
## Todos los conjuntos: a la izquierda por tipo, a la derecha el elegido con sus piezas y bonos.

const U := preload("res://src/ui/ui2.gd")
const KINDS := {&"veneno": "Veneno", &"sangrado": "Sangrado", &"fuego": "Fuego", &"espinas": "Espinas",
	&"hielo": "Hielo", &"animas": "Ánimas", &"rayo": "Rayo", &"mezcla": "Mezcla"}

var selected: StringName
var _detail: VBoxContainer
var _figure: UiFigure

func _init() -> void:
	title = "Conjuntos"

## Todo lo que el jugador tiene, puesto o guardado: id de objeto -> true si está puesto.
static func owned() -> Dictionary:
	var c := GameSession.character
	var out := {}
	for it: ItemInstance in c.inventory + c.stash:
		out[it.base_id] = false
	for id: StringName in CharacterStats.worn_ids(c):
		out[id] = true
	return out

static func sets_of_kind(kind: StringName) -> Array:
	var out := Database.all(&"collection").filter(func(s: CollectionDefinition) -> bool: return s.gear and s.kind == kind)
	out.sort_custom(func(a: CollectionDefinition, b: CollectionDefinition) -> bool: return a.min_level < b.min_level)
	return out

func _have(col: CollectionDefinition, mine: Dictionary) -> int:
	return col.pieces.filter(func(p: StringName) -> bool: return mine.has(p)).size()

func _fill() -> void:
	var mine := owned()
	if selected == &"": # arranca en el que más llevás
		var best := -1
		for kind: StringName in KINDS:
			for s: CollectionDefinition in sets_of_kind(kind):
				var score := U.pieces_worn(s) * 10 + _have(s, mine)
				if score > best:
					best = score
					selected = s.id
	var row := UiKit.hbox(40)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)

	var list := UiKit.vbox(2)
	var left := UiKit.scroll(list)
	left.size_flags_horizontal = SIZE_FILL
	left.custom_minimum_size.x = 640
	row.add_child(left)
	var level := GameSession.character.level
	for kind: StringName in KINDS:
		list.add_child(UiKit.title(KINDS[kind]))
		for s: CollectionDefinition in sets_of_kind(kind):
			var line := UiKit.hbox(12)
			var b := UiKit.button(s.display_name, _select.bind(s.id), true)
			b.name = "set_" + s.id
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.focus_entered.connect(_select.bind(s.id))
			line.add_child(b)
			var n := _have(s, mine)
			line.add_child(UiKit.label("nivel %d" % s.min_level, UiKit.SMALL, UiKit.ASH if level >= s.min_level else UiKit.BAD))
			var count := UiKit.label("%d/%d" % [n, s.pieces.size()], UiKit.SMALL, UiKit.RARITY[&"conjunto"] if n > 0 else UiKit.ASH, UiKit.bold())
			count.custom_minimum_size.x = UiKit.fs(44)
			count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			line.add_child(count)
			list.add_child(line)
		list.add_child(UiKit.spacer(Vector2(1, 10)))

	var panel := UiFrame.new(30.0, 0.0, false)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(panel)
	_detail = UiKit.vbox(8)
	var split := UiKit.hbox(8)
	panel.add_child(split)
	var scroll := UiKit.scroll(_detail)
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	split.add_child(scroll)
	_figure = UiFigure.new(Vector2(300, 620)) # el personaje con el conjunto completo
	split.add_child(_figure)
	if GameSession.character.hero_class != "":
		_figure.set_stance(GameSession.character.hero_class)
	_show_detail()
	hint("Enter", "Ver")

func _first_focus() -> Control:
	return find_child("set_" + selected, true, false) as Control

func _select(id: StringName) -> void:
	if id != selected:
		selected = id
		_show_detail()

func _show_detail() -> void:
	for c: Node in _detail.get_children():
		_detail.remove_child(c)
		c.queue_free()
	var col := Database.get_def(&"collection", selected) as CollectionDefinition
	var mine := owned()
	var green: Color = UiKit.RARITY[&"conjunto"]
	_detail.add_child(UiKit.wrap_label(col.display_name, UiKit.H2, green, 0.0, UiKit.display()))
	_detail.add_child(UiKit.wrap_label("%s, desde el nivel %d" % [KINDS.get(col.kind, ""), col.min_level], UiKit.SMALL, UiKit.ASH))
	var places := LootService.places_of(col.id) if col.gear else PackedStringArray()
	if not places.is_empty():
		_detail.add_child(UiKit.wrap_label("Cae más seguido en: " + ", ".join(places), UiKit.SMALL, UiKit.ASH))
	var hunters := LootService.hunters_of(col.id)
	if not hunters.is_empty():
		_detail.add_child(UiKit.wrap_label("Mayor probabilidad: " + ", ".join(hunters) + ". El arma principal solo cae al derrotar enemigos.", UiKit.SMALL, UiKit.BRASS))
	_detail.add_child(UiKit.wrap_label(col.description, UiKit.BODY, UiKit.BONE, 0.0, UiKit.italic()))
	var outfit := {}
	for p: StringName in col.pieces:
		var piece := ItemInstance.new()
		piece.base_id = p
		piece.rarity = &"conjunto"
		outfit[piece.definition().slot] = piece
	_figure.dress(outfit)
	_detail.add_child(UiKit.rule())
	for p: StringName in col.pieces:
		var d := Database.get_def(&"item", p) as ItemDefinition
		var state := "Falta" if not mine.has(p) else ("Puesta" if mine[p] else "La tenés")
		var tint: Color = UiKit.ASH if not mine.has(p) else (green if mine[p] else UiKit.BONE)
		var line := UiKit.hbox(12)
		line.add_child(UiIcon.item(d, 52.0, tint))
		line.add_child(UiKit.wrap_label("%s (%s)" % [d.display_name, String(UiKit.SLOT_NAMES[d.slot]).to_lower()], UiKit.SMALL + 1, tint))
		line.add_child(UiKit.label(state, UiKit.SMALL + 1, tint, UiKit.bold()))
		_detail.add_child(line)
	_detail.add_child(UiKit.rule())
	U.set_steps(_detail, col)
