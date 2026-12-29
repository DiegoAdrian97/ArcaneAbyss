class_name HudVitals
extends Control
## Vida y recurso en un solo conjunto. El recurso tiene una forma propia por clase (no solo color);
## la resistencia aparece solo mientras se gasta.

const COLORS := {"Guerrero": Color("e0582b"), "Asesino": Color("86c232"), "Ninja": Color("5573d8"),
	"Arcano": Color("a56bff"), "Mentalista": Color("2fc9bd"), "Druida": Color("4f9e4a")}
const HUB := Vector2(66, 84)
const R := 56.0
const BAR := Rect2(132, 72, 340, 22)

var role := ""
var health := 1.0
var health_max := 1.0
var shield := 0.0
var res := 0.0
var res_max := 1.0
var stamina := 1.0
var stamina_max := 1.0
var label := "Maná"
var flash := 0.0
var hurt := 0.0
var _lag := 1.0
var _hold := 0.0
var _tired := 0.0 ## Segundos que le quedan a la barra de resistencia.
var _t := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(500, 150)
	mouse_filter = MOUSE_FILTER_IGNORE

static func color_of(who: String) -> Color:
	return COLORS.get(who, UiKit.MANA)

## Devuelve true si se gastó o perdió algo desde la última vez.
func update(c: Combatant) -> bool:
	var spent := c.health < health - 0.5 or c.mana < res - 0.5 or c.stamina < stamina - 0.5
	if c.health < health - 0.5:
		_hold = 0.45
	role = c.hero_class
	label = SpellFactory.Kit.RESOURCES.get(role, "Maná")
	health = c.health
	health_max = maxf(1.0, c.max_health())
	shield = c.shield
	res = c.mana
	res_max = maxf(1.0, c.max_mana())
	stamina = c.stamina
	stamina_max = maxf(1.0, c.max_stamina())
	return spent

func tired() -> bool:
	return _tired > 0.0

func _process(delta: float) -> void:
	_t += delta
	_hold -= delta
	flash = maxf(0.0, flash - delta * 2.5)
	hurt = maxf(0.0, hurt - delta * 3.0)
	var v := health / health_max
	if v >= _lag:
		_lag = v
	elif _hold <= 0.0:
		_lag = move_toward(_lag, v, delta * 0.7)
	_tired = 1.2 if stamina < stamina_max - 0.5 else maxf(0.0, _tired - delta)
	queue_redraw()

func _draw() -> void:
	var color := color_of(role)
	var f := clampf(res / res_max, 0.0, 1.0)
	draw_circle(HUB, R + 6.0, Color(UiKit.OBSIDIAN, 0.82))
	match role:
		"Guerrero": _embers(color, f)
		"Asesino": _blade(color, f)
		"Ninja": _beads(color, f)
		"Arcano": _runes(color, f)
		"Mentalista": _waves(color, f)
		"Druida": _leaf(color, f)
		_:
			draw_arc(HUB, R - 8.0, -PI / 2.0, -PI / 2.0 + TAU * f + 0.001, 40, color, 10.0, true)
	draw_arc(HUB, R + 4.0, 0, TAU, 48, color.lerp(Color.WHITE, flash) if flash > 0.0 else Color(UiKit.BRASS, 0.8), 2.0 + flash * 4.0, true)
	_health_bar()
	if _tired > 0.0:
		var a := minf(1.0, _tired * 2.0)
		var y := BAR.end.y + 7.0
		draw_rect(Rect2(BAR.position.x, y, BAR.size.x * 0.8, 7), Color(UiKit.OBSIDIAN, 0.85 * a))
		draw_rect(Rect2(BAR.position.x + 1, y + 1, (BAR.size.x * 0.8 - 2) * clampf(stamina / stamina_max, 0.0, 1.0), 5), Color(UiKit.STAMINA.lightened(0.2), a))
	_text(Vector2(BAR.position.x, BAR.end.y + 36.0), "%s %d de %d" % [label, floori(res), roundi(res_max)], 19, color.lightened(0.35))

func _health_bar() -> void:
	var v := clampf(health / health_max, 0.0, 1.0)
	draw_colored_polygon(_slice(BAR.grow(3.0), 1.0), Color(UiKit.OBSIDIAN, 0.88))
	if _lag > v + 0.004:
		draw_colored_polygon(_slice(BAR, _lag), Color("f0c9a0"))
	if v > 0.004:
		draw_colored_polygon(_slice(BAR, v), UiKit.HEALTH.lerp(Color.WHITE, hurt))
		draw_line(BAR.position + Vector2(0, 3), BAR.position + Vector2(maxf(1.0, BAR.size.x * v - 10.0), 3), Color(1, 1, 1, 0.22), 2.0)
	for i in range(1, 4):
		var x := BAR.position.x + BAR.size.x * i / 4.0
		draw_line(Vector2(x, BAR.position.y + BAR.size.y - 7.0), Vector2(x, BAR.end.y), Color(UiKit.OBSIDIAN, 0.8), 2.0)
	if shield > 0.0:
		draw_rect(Rect2(BAR.position.x, BAR.position.y - 6.0, BAR.size.x * clampf(shield / health_max, 0.0, 1.0), 4), UiKit.BONE)
	var num := "%d / %d" % [ceili(health), roundi(health_max)] + ("  escudo %d" % roundi(shield) if shield > 0.0 else "")
	_text(Vector2(BAR.position.x, BAR.position.y - 10.0), num, 22, UiKit.BONE)

## Barra con la punta cortada en diagonal.
static func _slice(r: Rect2, v: float) -> PackedVector2Array:
	var w := maxf(1.0, r.size.x * v)
	return PackedVector2Array([r.position, r.position + Vector2(w, 0), r.position + Vector2(maxf(0.5, w - 12.0), r.size.y), Vector2(r.position.x, r.end.y)])

func _text(at: Vector2, text: String, px: int, color: Color) -> void:
	draw_string_outline(UiKit.bold(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(px), 7, UiKit.OBSIDIAN)
	draw_string(UiKit.bold(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(px), color)

## Guerrero: llamas que crecen con la furia y brasas que suben.
func _embers(color: Color, f: float) -> void:
	var base := HUB.y + R * 0.72
	for i in 7:
		var x := HUB.x + (i - 3) * 12.0
		var tall := (R * 1.45) * f * (1.0 - absf(i - 3) * 0.14) * (0.86 + 0.14 * sin(_t * 7.0 + i * 1.9))
		if tall > 2.0:
			draw_colored_polygon(PackedVector2Array([Vector2(x - 9, base), Vector2(x + sin(_t * 4.0 + i) * 4.0, base - tall), Vector2(x + 9, base)]),
				Color(color.lightened(0.25) if i % 2 else color, 0.92))
	draw_line(Vector2(HUB.x - 42, base + 2), Vector2(HUB.x + 42, base + 2), color.darkened(0.35), 4.0)
	for i in roundi(8 * f):
		var p := fposmod(_t * (0.35 + 0.03 * i) + i * 0.37, 1.0)
		draw_circle(Vector2(HUB.x + sin(i * 2.4 + _t) * 30.0, base - p * R * 1.6), 2.6 * (1.0 - p) + 0.6, Color("ffd07a", 1.0 - p))

## Asesino: el filo se recarga desde la empuñadura hasta la punta.
func _blade(color: Color, f: float) -> void:
	var a := HUB + Vector2(-24, 24)
	var tip := HUB + Vector2(36, -36)
	var side := Vector2(1, 1).normalized() * 12.0
	draw_colored_polygon(PackedVector2Array([a + side, tip, a - side]), Color(color.darkened(0.72), 0.95))
	if f > 0.02:
		var mid := a.lerp(tip, f)
		var w := side * (1.0 - f)
		draw_colored_polygon(PackedVector2Array([a + side, mid + w, mid - w, a - side]) if f < 0.98 else PackedVector2Array([a + side, tip, a - side]), color)
	draw_polyline(PackedVector2Array([a + side, tip, a - side, a + side]), color.lightened(0.45), 2.0, true)
	draw_line(a + side * 1.8, a - side * 1.8, UiKit.BRASS, 5.0, true)
	draw_line(a, a + Vector2(-13, 13), UiKit.BRASS_DIM, 7.0, true)
	if f >= 0.99:
		var g := a.lerp(tip, fposmod(_t * 0.7, 1.0))
		draw_line(g + Vector2(-6, -6), g + Vector2(6, 6), Color(1, 1, 1, 0.8), 2.0, true)

## Ninja: diez cuentas de ki.
func _beads(color: Color, f: float) -> void:
	for i in 10:
		var at := HUB + Vector2.from_angle(-PI / 2.0 + i * TAU / 10.0) * (R - 12.0)
		var fill := clampf(f * 10.0 - i, 0.0, 1.0)
		draw_circle(at, 9.0, color.darkened(0.72))
		if fill > 0.0:
			draw_circle(at, 9.0 * sqrt(fill), color)
			draw_circle(at + Vector2(-2.5, -2.5), 2.0 * fill, Color(1, 1, 1, 0.7))
		draw_arc(at, 9.0, 0, TAU, 14, color.lightened(0.3), 1.2, true)
	UiGlyphs.diamond(self, HUB, 9.0, color.lightened(0.2), false)

## Arcano: anillo de runas que se apagan de a una.
func _runes(color: Color, f: float) -> void:
	var names: Array = [&"arcano", &"fuego", &"hielo", &"electricidad", &"oscuridad", &"gravedad"]
	for i in 10:
		var at := HUB + Vector2.from_angle(-PI / 2.0 + i * TAU / 10.0) * (R - 10.0)
		var fill := clampf(f * 10.0 - i, 0.0, 1.0)
		UiGlyphs.rune(self, names[i % names.size()], at, 8.0, color.darkened(0.65).lerp(color.lightened(0.35), fill), 1.6)
	draw_arc(HUB, R * 0.5, _t * 0.5, _t * 0.5 + TAU * f + 0.001, 40, color, 4.0, true)
	UiGlyphs.diamond(self, HUB, 7.0 + 7.0 * f, color)

## Mentalista: ondas que se propagan; cuantas más, más concentración.
func _waves(color: Color, f: float) -> void:
	for i in 5:
		var fill := clampf(f * 5.0 - i, 0.0, 1.0)
		var r := 9.0 + i * 9.5 + sin(_t * 3.0 - i) * 1.5 * fill
		draw_arc(HUB, r, 0, TAU, 40, Color(color.darkened(0.6), 0.55), 2.0, true)
		if fill > 0.0:
			draw_arc(HUB, r, PI / 2.0 - PI * fill, PI / 2.0 + PI * fill, 40, color.lightened(0.05 * i), 4.0, true)
	draw_circle(HUB, 5.0, color.lightened(0.4))

## Druida: una hoja que se llena de savia.
func _leaf(color: Color, f: float) -> void:
	var leaf := PackedVector2Array()
	for i in 12:
		var k := i / 12.0
		leaf.append(HUB + Vector2(sin(k * PI) * 34.0, -46.0 + 92.0 * k))
	for i in 12:
		var k := 1.0 - i / 12.0
		leaf.append(HUB + Vector2(-sin(k * PI) * 34.0, -46.0 + 92.0 * k))
	draw_colored_polygon(leaf, Color(color.darkened(0.72), 0.95))
	if f > 0.02:
		var y := HUB.y + 46.0 - 92.0 * f
		var sap := PackedVector2Array([Vector2(HUB.x - 40, y + sin(_t * 2.0) * 2.0), Vector2(HUB.x + 40, y - sin(_t * 2.0) * 2.0),
			Vector2(HUB.x + 40, HUB.y + 50), Vector2(HUB.x - 40, HUB.y + 50)])
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(leaf, sap):
			if not Geometry2D.triangulate_polygon(piece).is_empty():
				draw_colored_polygon(piece, color)
	leaf.append(leaf[0])
	draw_polyline(leaf, color.lightened(0.35), 2.0, true)
	draw_line(HUB + Vector2(0, -36), HUB + Vector2(0, 52), color.lightened(0.5), 1.5, true)
	for i in 3:
		for side: float in [-1.0, 1.0]:
			draw_line(HUB + Vector2(0, -16 + i * 18), HUB + Vector2(side * 20, -30 + i * 18), Color(color.lightened(0.5), 0.6), 1.2, true)
