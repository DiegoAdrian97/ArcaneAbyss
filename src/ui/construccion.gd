extends Control
## Build mode overlay: piece palette, cost and controls. Passive: BuildMode owns it and all the input.

const U := preload("res://src/ui/ui2.gd")
const CATEGORY_NAMES := ["Estructura", "Muebles", "Decoración"]
const VISIBLE := 7

var mode: BuildMode
var _col: VBoxContainer

func setup(d: Dictionary) -> void:
	mode = d.get("mode")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	theme = UiKit.theme()
	if mode == null:
		mode = BuildMode.new()
		add_child(mode)
	var frame := UiFrame.new(20.0, 0.6)
	frame.position = Vector2(32, 90)
	frame.custom_minimum_size.x = 470
	_col = UiKit.vbox(6)
	frame.add_child(_col)
	add_child(frame)
	mode.changed.connect(refresh)
	EventBus.resource_changed.connect(_on_resource)
	refresh()

func _exit_tree() -> void:
	if EventBus.resource_changed.is_connected(_on_resource):
		EventBus.resource_changed.disconnect(_on_resource)

func _on_resource(_id: StringName, _total: int, _delta: int) -> void:
	refresh.call_deferred()

func refresh() -> void:
	U.clear(_col)
	_col.add_child(UiKit.label("Construcción", UiKit.H3, UiKit.BONE, UiKit.display()))
	var cats := U.flow(14)
	for i in CATEGORY_NAMES.size():
		cats.add_child(UiKit.label(CATEGORY_NAMES[i], UiKit.SMALL, UiKit.BONE if i == mode.category else UiKit.BRASS_DIM.lightened(0.25)))
	_col.add_child(cats)
	_col.add_child(UiKit.rule())
	var list := mode.pieces()
	if list.is_empty():
		_col.add_child(U.empty("Nada para construir acá."))
		return
	var current := posmod(mode.index, list.size())
	var first := clampi(current - VISIBLE / 2, 0, maxi(0, list.size() - VISIBLE))
	for i in range(first, mini(first + VISIBLE, list.size())):
		var def: BuildPieceDefinition = list[i]
		var ok := GameSession.can_afford(CraftingService.effective_cost(def.cost, &"construccion")) \
			and CraftingService.profession_level(&"construccion") >= def.level_req
		_col.add_child(UiKit.label(("◆ " if i == current else "◇ ") + def.display_name, UiKit.BODY if i == current else UiKit.SMALL,
			UiKit.BONE if i == current else (UiKit.ASH if ok else UiKit.BAD)))
	var piece := mode.piece()
	_col.add_child(UiKit.rule())
	_col.add_child(U.cost_row(CraftingService.effective_cost(piece.cost, &"construccion")))
	if piece.level_req > CraftingService.profession_level(&"construccion"):
		_col.add_child(UiKit.label("Pide construcción nivel %d" % piece.level_req, UiKit.SMALL, UiKit.BAD))
	if mode.error_text() != "":
		_col.add_child(UiKit.wrap_label(mode.error_text(), UiKit.SMALL, UiKit.BAD))
	_col.add_child(UiKit.rule())
	for c: Array in [[&"atacar", "Colocar"], [&"secundario", "Quitar"], [&"habilidad_q", "Pieza anterior"], [&"habilidad_e", "Pieza siguiente"],
			[&"rapido_1", "Girar"], [&"rapido_2", "Categoría"], [&"rapido_3", "Deshacer"], [&"construir", "Terminar"]]:
		_col.add_child(U.line(c[1], UiKit.key_label(c[0]), UiKit.BONE, UiKit.SMALL - 2))
