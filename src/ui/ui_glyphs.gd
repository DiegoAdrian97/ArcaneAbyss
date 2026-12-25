class_name UiGlyphs
extends RefCounted
## Code-drawn iconography: the 14 runes, composed spell sigils, rarity marks, item silhouettes.
## Glyphs are polylines in a [-10, 10] square.

const QUEST_GOLD := Color("f2d04e")
const RUNES := {
	&"fuego": [[0,-10, 4,-4, 3,0, 7,-3, 6,5, 2,9, -3,9, -7,4, -5,-2, -3,1, -2,-4, 0,-10], [0,8, -2,4, 1,0, 3,5, 0,8]],
	&"hielo": [[0,-10, 6,-3, 4,6, 0,10, -4,6, -6,-3, 0,-10], [0,-10, 0,10], [-6,-3, 0,1, 6,-3], [-4,6, 0,1, 4,6]],
	&"electricidad": [[3,-10, -5,1, 0,1, -3,10, 6,-2, 1,-2, 3,-10]],
	&"oscuridad": [[1,1, 3,-1, 1,-4, -3,-3, -4,2, -1,6, 4,5, 7,0, 5,-6, -1,-9, -7,-6, -9,1, -7,8, -10,10]],
	&"arcano": [[0,-10, 7,-7, 10,0, 7,7, 0,10, -7,7, -10,0, -7,-7, 0,-10], [0,-7, 6,4, -6,4, 0,-7], [-1,0, 1,0]],
	&"gravedad": [[0,-9, 6,-6, 9,0, 6,6, 0,9, -6,6, -9,0, -6,-6, 0,-9], [0,-4, 4,0, 0,4, -4,0, 0,-4], [-10,6, -5,8], [10,-6, 5,-8]],
	&"proyectil": [[-9,9, 6,-6], [-1,-9, 9,-9, 9,1], [9,-9, 3,-3], [-9,3, -3,-3], [-3,9, 3,3]],
	&"rayo": [[-10,3, 3,-10], [-6,7, 7,-6], [-3,10, 10,-3], [-10,8, -8,10]],
	&"area": [[0,-7, 5,-5, 7,0, 5,5, 0,7, -5,5, -7,0, -5,-5, 0,-7], [0,-10, 0,-9], [10,0, 9,0], [0,10, 0,9], [-10,0, -9,0]],
	&"escudo": [[-8,-8, 0,-10, 8,-8, 7,3, 0,10, -7,3, -8,-8], [0,-5, 0,5], [-4,-1, 4,-1]],
	&"explosion": [[0,-10, 0,-4], [0,4, 0,10], [-10,0, -4,0], [4,0, 10,0], [-7,-7, -3,-3], [3,3, 7,7], [7,-7, 3,-3], [-3,3, -7,7]],
	&"encadenamiento": [[-10,0, -5,-5, 2,0, -5,5, -10,0], [-2,0, 5,-5, 10,0, 5,5, -2,0]],
	&"persistencia": [[0,0, -4,-5, -9,-3, -9,3, -4,5, 0,0, 4,-5, 9,-3, 9,3, 4,5, 0,0]],
	&"absorcion": [[-9,-9, -2,-2], [-8,-2, -2,-2, -2,-8], [9,9, 2,2], [8,2, 2,2, 2,8], [9,-9, 3,-3], [-9,9, -3,3]],
}
const ITEMS := {
	&"espada": [[0,-10, 2,-7, 2,3, -2,3, -2,-7, 0,-10], [-6,3, 6,3], [0,3, 0,8], [-1,9, 1,9]],
	&"baston": [[-6,10, 3,-4], [3,-4, 1,-7, 3,-10, 7,-9, 8,-5, 5,-3, 3,-4], [4,-7, 5,-6]],
	&"varita": [[-7,8, 4,-3], [5,-8, 6,-5], [6,-4, 9,-3], [3,-6, 1,-9], [-7,8, -8,9]],
	&"arco": [[-5,-10, 3,-6, 5,0, 3,6, -5,10], [-5,-10, -5,10], [-9,0, 9,0], [6,-2, 9,0, 6,2]],
	&"escudo": [[-8,-8, 0,-10, 8,-8, 7,3, 0,10, -7,3, -8,-8], [-4,-4, 0,-5, 4,-4, 3,2, 0,5, -3,2, -4,-4]],
	&"cabeza": [[-7,6, -7,-3, -3,-9, 3,-9, 7,-3, 7,6, 3,8, 2,1, -2,1, -3,8, -7,6]],
	&"torso": [[-4,-9, -9,-5, -7,1, -5,-1, -5,9, 5,9, 5,-1, 7,1, 9,-5, 4,-9, 0,-6, -4,-9]],
	&"manos": [[-4,10, -5,2, -8,-3, -6,-4, -3,-1, -3,-9, -1,-9, 0,-2, 1,-10, 3,-9, 3,-2, 5,-7, 7,-6, 5,3, 3,10, -4,10]],
	&"piernas": [[-6,-9, 6,-9, 7,10, 2,10, 0,-1, -2,10, -7,10, -6,-9], [-6,-6, 6,-6]],
	&"botas": [[-5,-9, 1,-9, 1,2, 8,5, 9,9, -5,9, -5,-9], [-5,6, 9,6]],
	&"amuleto": [[-8,-10, -5,-3, 0,1, 5,-3, 8,-10], [0,1, 4,5, 0,10, -4,5, 0,1]],
	&"anillo": [[0,-4, 5,-2, 7,3, 5,8, 0,10, -5,8, -7,3, -5,-2, 0,-4], [0,-4, -3,-7, 0,-10, 3,-7, 0,-4]],
	&"consumible": [[-2,-10, 2,-10], [-2,-10, -2,-4, -7,3, -5,9, 5,9, 7,3, 2,-4, 2,-10], [-6,3, 6,3]],
	&"material": [[0,-9, 8,-2, 5,8, -5,8, -8,-2, 0,-9], [-8,-2, 8,-2], [0,-9, -3,-2, 0,8, 3,-2, 0,-9]],
}

const MATERIALS := {
	&"oro": [[0,-9, 6,-7, 9,0, 6,7, 0,9, -6,7, -9,0, -6,-7, 0,-9], [2,-5, -2,-4, -2,-1, 2,1, 2,4, -2,5], [0,-6, 0,6]],
	&"madera": [[-9,-2, 4,-7], [-9,8, 4,3], [-9,-2, -9,8], [4,-7, 7,-6, 9,-2, 7,2, 4,3, 1,2, 0,-2, 1,-6, 4,-7], [4,-4, 6,-2, 4,0, 3,-2, 4,-4], [-6,2, -2,0]],
	&"mineral": [[-8,7, -10,0, -5,-8, 3,-9, 9,-3, 9,6, -8,7], [-5,-8, -1,-2, 9,6], [-1,-2, -10,0], [-1,-2, 3,-9]],
	&"esencia": [[0,-10, 5,-3, 3,9, -3,9, -5,-3, 0,-10], [-5,-3, 0,0, 5,-3], [0,0, 0,9]],
	&"hierba": [[0,10, 0,-4], [0,1, 6,-6, 9,-9, 8,-1, 0,4], [0,4, -6,-3, -9,-5, -8,3, 0,7], [0,-4, -3,-8, 0,-10, 3,-8, 0,-4]],
	&"fragmento": [[-3,-10, 6,-4, 4,7, -2,10, -7,1, -3,-10], [-3,-10, 0,0, 4,7], [-7,1, 0,0]],
}

static func stroke(ci: CanvasItem, strokes: Array, center: Vector2, r: float, color: Color, width: float) -> void:
	for s: Array in strokes:
		var pts := PackedVector2Array()
		for i in range(0, s.size(), 2):
			pts.append(center + Vector2(s[i], s[i + 1]) * (r / 10.0))
		if pts.size() > 1:
			ci.draw_polyline(pts, color, width, true)

static func rune(ci: CanvasItem, id: StringName, center: Vector2, r: float, color: Color, width := 0.0) -> void:
	stroke(ci, RUNES.get(id, []), center, r, color, width if width > 0.0 else maxf(1.5, r * 0.11))

## Form glyph in the element colour over the element's own glyph (shape, not only colour) plus modifier mark.
static func spell(ci: CanvasItem, key: StringName, center: Vector2, r: float, dim := 1.0) -> void:
	var parts := String(key).split(".")
	if parts.size() < 2:
		return
	var color: Color = UiKit.ELEMENT.get(StringName(parts[0]), UiKit.BONE)
	ci.draw_circle(center, r, Color(color.darkened(0.78), 0.92 * dim))
	ci.draw_arc(center, r, -PI * 0.3, PI * 1.45, 32, Color(color, 0.8 * dim), maxf(1.0, r * 0.06), true)
	rune(ci, StringName(parts[0]), center, r * 0.82, Color(color, 0.32 * dim), maxf(1.0, r * 0.07))
	rune(ci, StringName(parts[1]), center, r * 0.56, Color(color.lightened(0.45), dim), maxf(1.5, r * 0.1))
	if parts.size() > 2 and parts[2] != "ninguno":
		var at := center + Vector2(r, r) * 0.68
		ci.draw_circle(at, r * 0.36, Color(UiKit.OBSIDIAN, dim))
		ci.draw_arc(at, r * 0.36, 0.0, TAU, 20, Color(UiKit.BRASS, dim), 1.0, true)
		rune(ci, StringName(parts[2]), at, r * 0.23, Color(UiKit.BONE, dim), maxf(1.0, r * 0.055))

const ICONS := "res://assets/textures/iconos/%s.png"
static var _icons: Dictionary = {}

## Icono pintado de un objeto o material, con caché; null si todavía no hay PNG.
static func icon(id: StringName, fallback := "") -> Texture2D:
	if not _icons.has(id):
		var tex: Texture2D = null
		for path: String in [ICONS % id, fallback]:
			if path != "" and ResourceLoader.exists(path):
				tex = load(path)
				break
		_icons[id] = tex
	return _icons[id]

## Dibuja el icono centrado; false si no hay, para caer al glifo. `faded` lo apaga (no queda ninguno).
static func painted(ci: CanvasItem, tex: Texture2D, center: Vector2, side: float, faded := false) -> bool:
	if tex == null:
		return false
	# se ve mucho más chico que sus 256 px: sin mipmaps hace ruido
	if ci.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:
		ci.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ci.draw_texture_rect(tex, Rect2(center - Vector2(side, side) / 2.0, Vector2(side, side)), false,
		Color(0.45, 0.45, 0.45, 0.55) if faded else Color.WHITE)
	return true

static func item(ci: CanvasItem, def: ItemDefinition, center: Vector2, r: float, color: Color) -> void:
	if def == null:
		return
	if painted(ci, icon(def.id, def.icon_path), center, r * 3.1, color.a < 0.9):
		return
	var key: StringName = def.category
	if key == &"armadura" or key == &"joya" or not ITEMS.has(key):
		key = def.slot if ITEMS.has(def.slot) else &"material"
	stroke(ci, ITEMS[key], center, r, color, maxf(1.5, r * 0.11))

## Rarity is readable by shape: corners, second line, diamonds, fracture.
static func rarity_frame(ci: CanvasItem, rect: Rect2, rarity: StringName) -> void:
	var tier := Formulas.RARITIES.find(rarity)
	var c: Color = UiKit.RARITY.get(rarity, UiKit.BRASS_DIM)
	var a := rect.position + Vector2.ONE
	var b := rect.end - Vector2.ONE
	ci.draw_polyline([Vector2(b.x - 10, a.y), a, Vector2(a.x, b.y), b, Vector2(b.x, a.y + 7)], Color(c, 0.55 if tier == 0 else 0.95), 1.5)
	if tier >= 1:
		for p: Array in [[a, Vector2(1, 1)], [b, Vector2(-1, -1)]]:
			ci.draw_colored_polygon([p[0], p[0] + Vector2(p[1].x * 11, 0), p[0] + Vector2(0, p[1].y * 11)], c)
	if tier >= 2:
		ci.draw_rect(rect.grow(-5), Color(c, 0.45), false, 1.0)
	if tier >= 3:
		for p: Vector2 in [Vector2(rect.get_center().x, a.y), Vector2(rect.get_center().x, b.y)]:
			ci.draw_colored_polygon([p + Vector2(0, -5), p + Vector2(7, 0), p + Vector2(0, 5), p + Vector2(-7, 0)], c)
	if tier >= 5:
		ci.draw_polyline([a + Vector2(14, 0), a + Vector2(8, 13), a + Vector2(17, 19), a + Vector2(9, 34)], UiKit.FRACTURE, 2.0, true)

static func diamond(ci: CanvasItem, center: Vector2, r: float, color: Color, filled := true) -> void:
	var pts := PackedVector2Array([center + Vector2(0, -r), center + Vector2(r, 0), center + Vector2(0, r), center + Vector2(-r, 0)])
	if filled:
		ci.draw_colored_polygon(pts, color)
	else:
		pts.append(pts[0])
		ci.draw_polyline(pts, color, 1.5, true)

## Marca de lugar, igual en brújula, radar, mapa y sobre la gente. kind: vos | mision | entrega | ofrece | santuario | lugar | enemigo.
## Dorado = alguien te habla (! ofrece, ? entrega). Magenta = ahí se hace.
static func mark(ci: CanvasItem, kind: StringName, at: Vector2, r: float, yaw := 0.0, alpha := 1.0) -> void:
	var ink := Color(UiKit.OBSIDIAN, alpha)
	var bone := Color(UiKit.BONE, alpha)
	var gold := Color(QUEST_GOLD, alpha)
	match kind:
		&"vos":
			var f := Vector2(-sin(yaw), -cos(yaw))
			var s := f.orthogonal()
			var pts := PackedVector2Array([at + f * r * 1.5, at - f * r + s * r, at - f * r * 0.3, at - f * r - s * r])
			ci.draw_colored_polygon(pts, bone)
			pts.append(pts[0])
			ci.draw_polyline(pts, ink, 2.0, true)
		&"ofrece", &"entrega":
			ci.draw_circle(at, r * 1.25, ink, true, -1.0, true)
			ci.draw_arc(at, r * 1.25, 0.0, TAU, 32, gold, maxf(1.5, r * 0.14), true)
			var glyph := "!" if kind == &"ofrece" else "?"
			var px := int(r * 2.1)
			var f := UiKit.bold()
			var w := f.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			ci.draw_string(f, at + Vector2(-w / 2.0, px * 0.34), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, px, gold)
		&"mision":
			diamond(ci, at, r * 1.3, ink)
			diamond(ci, at, r, Color(UiKit.FRACTURE, alpha))
		&"santuario":
			ci.draw_circle(at, r, ink)
			ci.draw_arc(at, r, 0, TAU, 24, Color(UiKit.MANA.lightened(0.4), alpha), 2.5, true)
			ci.draw_line(at + Vector2(0, -r * 0.6), at + Vector2(0, r * 0.6), bone, 2.0, true)
		&"enemigo":
			ci.draw_circle(at, r * 1.35, ink)
			ci.draw_circle(at, r, Color(UiKit.BAD, alpha))
		_:
			diamond(ci, at, r, ink)
			diamond(ci, at, r * 0.65, Color(UiKit.BRASS, alpha))
