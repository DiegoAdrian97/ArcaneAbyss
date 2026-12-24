extends UiScreen
## Epilogue: the entries of data/epilogo.json that hold for this save, one at a time, then credits.

const FILE := "res://data/epilogo.json"
const CPS := 38.0
const CREDITS := [["Arcane: Abyss", "Diseño, código, arte, sonido y música del proyecto, generados con herramientas propias."],
	["Motor", "Godot Engine, licencia MIT. Física: Jolt."],
	["Tipografías", "IM Fell English, de Igino Marini. Alegreya Sans, de The Alegreya Sans Project Authors. SIL Open Font License 1.1."],
	["Música", "Composiciones originales. Soundfont MuseScore_General (licencia MIT)."],
	["Licencias", "El detalle completo está en docs/CREDITOS.md."]]

var page := 0
var pages: PackedStringArray
var _text: Label
var _shown := 0.0

func _init() -> void:
	closable = false
	dim = 1.0

func setup(d: Dictionary) -> void:
	super(d)
	# The "open" effect carries the chosen ending before anything else reads the flag.
	if String(d.get("value", "")) in ["sellar", "dominar", "limitar"]:
		GameSession.set_flag(&"final", String(d.value))
	pages = entries()

## Texts that pass their conditions, in section order.
static func entries() -> PackedStringArray:
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	var out := PackedStringArray()
	for section: String in json.secciones:
		for e: Dictionary in json.entradas:
			if e.seccion == section and QuestService.check_conditions(e.get("conditions", [])):
				out.append(e.text)
	return out

func credits() -> bool:
	return page >= pages.size()

func _fill() -> void:
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var col := UiKit.vbox(22)
	col.size_flags_horizontal = SIZE_SHRINK_CENTER
	col.custom_minimum_size.x = 1100
	body.add_child(col)
	_text = null
	if credits():
		for c: Array in CREDITS:
			for l: Label in [UiKit.title(c[0]), UiKit.wrap_label(c[1], UiKit.BODY - 2, UiKit.ASH)]:
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				col.add_child(l)
		col.modulate.a = 0.0
		col.create_tween().tween_property(col, "modulate:a", 1.0, 1.2)
	else:
		_text = UiKit.wrap_label(pages[page], UiKit.H2, UiKit.BONE, 1100.0, UiKit.italic())
		_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Lines are laid out once; the reveal does not reflow them.
		_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
		_text.visible_characters = 0 if _shown >= 0.0 else -1
		col.add_child(_text)
	var b := UiKit.button("Volver a Veyra" if credits() else "Seguir", advance, true)
	b.name = "seguir"
	b.size_flags_horizontal = SIZE_SHRINK_CENTER
	col.add_child(b)
	hint("Enter", "Seguir")

## First press finishes the line, the next one turns the page.
func advance() -> void:
	if credits():
		close()
		return
	if is_instance_valid(_text) and _text.visible_characters >= 0:
		_shown = -1.0
		_text.visible_characters = -1
		return
	page += 1
	_shown = 0.0
	UiKit.sound(&"pagina")
	rebuild()

func _process(delta: float) -> void:
	if not is_instance_valid(_text) or _text.visible_characters < 0:
		return
	_shown += CPS * delta
	_text.visible_characters = int(_shown)
	if _shown >= _text.text.length():
		_text.visible_characters = -1
