class_name UiMaterial
extends Button
## Casillero de material (madera, hierba, fragmentos…): silueta, cantidad y nombre.

const COLORS := {&"oro": Color("f2d04e"), &"madera": Color("c08a55"), &"mineral": Color("a7adbd"), &"esencia": Color("b48cff"),
	&"hierba": Color("93c46c"), &"fragmento_runa": Color("e8e0cc")}
const FROM := {&"oro": "Lo sueltan los enemigos y se gana vendiendo.", &"madera": "Sale de cualquier árbol: {interactuar} de cerca o a golpes.",
	&"mineral": "Sale de las vetas de la roca.", &"esencia": "Sale de los cristales junto a las fracturas.",
	&"hierba": "Matas verde claro, en los claros y alrededor del pueblo.", &"fragmento_runa": "Lo sueltan enemigos fuertes y cofres."}

var id: StringName
var count := 0

func _init(resource: StringName, n: int) -> void:
	id = resource
	count = n
	name = "mat_" + resource
	custom_minimum_size = Vector2(118, 78 + UiKit.fs(19) + 6)
	theme_type_variation = &"Flat"

static func color_of(resource: StringName) -> Color:
	return COLORS.get(resource, (UiKit.ELEMENT.get(StringName(String(resource).trim_prefix("fragmento_")), UiKit.BONE) as Color).lightened(0.2))

## De dónde sale y qué lo usa, sacado de las recetas y piezas reales.
static func about(resource: StringName) -> PackedStringArray:
	var uses := PackedStringArray()
	for r: RecipeDefinition in Database.all(&"recipe"):
		var job := String(r.profession).replace("herreria", "herrería").replace("construccion", "construcción")
		if r.cost.has(resource) or r.cost.has(String(resource)):
			if job != "" and not uses.has(job):
				uses.append(job)
	for p: Def in Database.all(&"piece"):
		var cost: Dictionary = p.get(&"cost")
		if (cost.has(resource) or cost.has(String(resource))) and not uses.has("construcción"):
			uses.append("construcción")
	var from: String = FROM.get(resource, "Lo sueltan los enemigos de ese elemento.")
	return PackedStringArray([from.replace("{interactuar}", UiKit.key_label(&"interactuar")),
		"Sirve para %s." % ", ".join(uses) if not uses.is_empty() else ("Para comprar, reparar y mejorar." if resource == &"oro" else "")])

func _draw() -> void:
	var px := 74.0
	var box := Rect2(Vector2((size.x - px) / 2.0, 4), Vector2(px, px))
	var on := count > 0
	var color := color_of(id)
	draw_rect(box, Color(UiKit.OBSIDIAN, 0.9))
	var a := box.position
	var b := box.end
	draw_polyline([Vector2(b.x - 12, a.y + 1), a + Vector2.ONE, Vector2(a.x + 1, b.y - 1), b - Vector2.ONE, Vector2(b.x - 1, a.y + 9)], Color(UiKit.BRASS_DIM, 1.0 if on else 0.55), 1.0)
	if on:
		draw_rect(box.grow(-4), Color(color, 0.1))
	if not UiGlyphs.painted(self, UiGlyphs.icon(id), box.get_center() + Vector2(0, -5), px * 0.86, not on):
		var key := id if UiGlyphs.MATERIALS.has(id) else &"fragmento"
		UiGlyphs.stroke(self, UiGlyphs.MATERIALS[key], box.get_center() + Vector2(0, -5), px * 0.27, color if on else Color(UiKit.BRASS_DIM, 0.6), 2.0)
	draw_string(UiKit.bold(), Vector2(a.x, b.y - 7), str(count), HORIZONTAL_ALIGNMENT_RIGHT, px - 8, UiKit.fs(20), UiKit.BONE if on else UiKit.ASH)
	draw_string(UiKit.font(), Vector2(0, px + 4 + UiKit.fs(19)), String(UiKit.RESOURCE_NAMES.get(id, String(id).capitalize())).replace("Fragmento de ", "Frag. de ").replace("Fragmento ", "Frag. "),
		HORIZONTAL_ALIGNMENT_CENTER, size.x, UiKit.fs(18), UiKit.BONE if on else UiKit.ASH)
	if has_focus():
		draw_rect(box.grow(3), UiKit.BONE, false, 2.0)
