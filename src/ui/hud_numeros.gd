class_name HudNumeros
extends RefCounted
## Números de daño: apilados por enemigo (un carril cada uno), el daño continuo se suma en uno,
## y cada elemento tiene su forma además del color.

const LIFE := 0.9
const LANES := 5
const MERGE := 0.5

## {owner, pos, value, text, element, color, size, crit, dot, lane, t}
var list: Array[Dictionary] = []

func add(owner: int, pos: Vector3, value: float, text: String, element: StringName, color: Color, crit := false, dot := false) -> void:
	if dot:
		for n in list:
			if n.owner == owner and n.dot and n.element == element and n.t < MERGE:
				n.value += value
				n.text = str(roundi(n.value))
				return
	var used := {}
	for n in list:
		if n.owner == owner:
			used[n.lane] = n
	var lane := 0
	while lane < LANES and used.has(lane):
		lane += 1
	if lane == LANES: # todos ocupados: se va el más viejo
		var old: Dictionary = used[0]
		for n: Dictionary in used.values():
			if n.t > old.t:
				old = n
		lane = old.lane
		list.erase(old)
	list.append({"owner": owner, "pos": pos, "value": value, "text": text, "element": element, "color": color,
		"size": 40 if crit else (22 if dot else 28), "crit": crit, "dot": dot, "lane": lane, "t": 0.0})
	if list.size() > 40:
		list.pop_front()

func tick(delta: float) -> void:
	for n in list:
		n.t += delta
	list = list.filter(func(n: Dictionary) -> bool: return n.t < LIFE)

func clear() -> void:
	list.clear()

static func offset(n: Dictionary) -> Vector2:
	var t: float = n.t
	var side := 0.0 if n.lane == 0 else (26.0 if n.lane % 2 else -26.0)
	return Vector2(side, -34.0 * n.lane - 60.0 * t + 34.0 * t * t)

static func pop(n: Dictionary) -> float:
	# El crítico entra al doble y se asienta.
	return 1.0 + maxf(0.0, 0.18 - n.t) * 6.0 if n.crit else 1.0 + maxf(0.0, 0.12 - n.t) * 2.5

func draw(ci: CanvasItem, cam: Camera3D) -> void:
	var font := UiKit.bold()
	for n in list:
		if cam.is_position_behind(n.pos):
			continue
		var at := cam.unproject_position(n.pos) + offset(n)
		var px := UiKit.fs(int(n.size * pop(n)))
		var a := clampf((LIFE - n.t) * 4.0, 0.0, 1.0)
		var color := Color(n.color, a)
		var w := font.get_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if n.crit:
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0 + 0.2)
				ci.draw_line(at + Vector2(0, -px * 0.35) + d * Vector2(w * 0.7, px * 0.6), at + Vector2(0, -px * 0.35) + d * Vector2(w * 0.95 + 8.0, px * 0.95),
					Color(UiKit.FRACTURE, a * clampf(1.0 - n.t * 2.0, 0.0, 1.0)), 3.0, true)
		var from := at - Vector2(w / 2.0, 0)
		ci.draw_string_outline(font, from, n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 7, Color(UiKit.OBSIDIAN, a))
		ci.draw_string(font, from, n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)
		icon(ci, n.element, from + Vector2(-px * 0.45, -px * 0.34), px * 0.34, color)

static func icon(ci: CanvasItem, element: StringName, at: Vector2, r: float, color: Color) -> void:
	var ink := Color(UiKit.OBSIDIAN, color.a)
	if UiGlyphs.RUNES.has(element):
		UiGlyphs.rune(ci, element, at, r, ink, r * 0.55)
		UiGlyphs.rune(ci, element, at, r, color, r * 0.22)
	elif element in [&"veneno", &"fisico_dot"]: # gota
		var drop := PackedVector2Array([at + Vector2(0, -r), at + Vector2(r * 0.65, r * 0.15), at + Vector2(r * 0.45, r * 0.75),
			at + Vector2(0, r), at + Vector2(-r * 0.45, r * 0.75), at + Vector2(-r * 0.65, r * 0.15)])
		ci.draw_colored_polygon(drop, color)
		drop.append(drop[0])
		ci.draw_polyline(drop, ink, 2.0, true)
	else: # tajo
		ci.draw_line(at + Vector2(-r, r), at + Vector2(r, -r), ink, r * 0.55, true)
		ci.draw_line(at + Vector2(-r, r), at + Vector2(r, -r), color, r * 0.22, true)
