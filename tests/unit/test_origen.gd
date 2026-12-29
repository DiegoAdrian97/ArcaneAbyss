extends "res://tests/test_case.gd"
## Todo objeto y todo legendario dice de dónde sale.

func test_todos_tienen_origen() -> void:
	var found: Array = Database.all(&"item").map(func(d: ItemDefinition) -> Array: return [d.id, UiMaterial.origin_of(d.id)])
	found.append_array(Database.all(&"legendary").map(func(l: LegendaryDefinition) -> Array: return [l.id, UiMaterial.origin_of(l.item_base, l.id)]))
	for f: Array in found:
		var id: StringName = f[0]
		var lines: PackedStringArray = f[1]
		ok(lines.size() <= 2, "%s: más de dos líneas" % id)
		ok(not lines.is_empty(), "%s: sin origen" % id)

func test_cada_fuente() -> void:
	ok("Receta de alquimia" in "\n".join(UiMaterial.origin_of(&"antidoto")), "receta")
	ok("Lo vende" in "\n".join(UiMaterial.origin_of(&"antidoto")), "tienda")
	ok("Misión:" in "\n".join(UiMaterial.origin_of(&"pieza_alambique")), "misión por paso")
	ok("bestias" in "\n".join(UiMaterial.origin_of(&"colmillo_curvo")), "enemigos")
	ok("Cae" in "\n".join(UiMaterial.origin_of(&"daga_abismo")), "versión por nivel")

func test_detalle_del_inventario() -> void:
	var it := LootService.make_item(&"antidoto")
	ok(InventoryService.add(it), "agregado")
	var screen := (load("res://src/ui/inventario.gd") as GDScript).new() as UiScreen
	tree.root.add_child(screen)
	_nodes.append(screen)
	screen._show(it.uid)
	ok(tree.get_nodes_in_group(&"origen").size() > 0, "el detalle dice de dónde sale")
