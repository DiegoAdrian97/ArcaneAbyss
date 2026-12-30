class_name UiSkill
extends Control
## HUD ability slot: sigil, cooldown sweep, key label, locked / no-mana states.

var key_text := ""
var spell: StringName
var cooldown_left := 0.0
var cooldown_total := 0.0
var locked := false
var lacks_mana := false
## Maná que gasta (0 = no se muestra).
var cost := 0
var ready_flash := 0.0
## Las de las barras 2 a 5 solo se redibujan cuando algo cambia: son hasta 24.
var lazy := false

func _init(px := 76.0) -> void:
	custom_minimum_size = Vector2(px, px + UiKit.fs(20) + 6)
	mouse_filter = MOUSE_FILTER_IGNORE

func set_cooldown(left: float, total: float) -> void:
	if cooldown_left > 0.0 and left <= 0.0:
		ready_flash = 1.0
	if lazy and (left > 0.0 or cooldown_left > 0.0):
		queue_redraw()
	cooldown_left = left
	cooldown_total = total

func _process(delta: float) -> void:
	if lazy and ready_flash <= 0.0:
		return
	ready_flash = maxf(0.0, ready_flash - delta * 2.0)
	queue_redraw()

func _draw() -> void:
	var px := size.x
	var c := Vector2(px / 2.0, px / 2.0)
	var r := px / 2.0 - 3.0
	draw_circle(c, r + 3.0, Color(UiKit.OBSIDIAN, 0.82))
	draw_arc(c, r + 2.0, -PI * 0.22, PI * 1.55, 40, Color(UiKit.BRASS, 0.9 if spell != &"" else 0.5), 1.5, true)
	if locked:
		draw_arc(c + Vector2(0, -6), 9, PI, TAU, 12, UiKit.ASH, 2.0, true)
		draw_rect(Rect2(c + Vector2(-13, -6), Vector2(26, 19)), UiKit.ASH, false, 2.0)
	elif spell != &"":
		UiGlyphs.spell(self, spell, c, r - 3.0, 0.45 if lacks_mana else 1.0)
		if lacks_mana:
			draw_arc(c, r - 1.0, 0, TAU, 40, UiKit.MANA, 3.0, true)
	if cooldown_left > 0.0 and cooldown_total > 0.0:
		var frac := clampf(cooldown_left / cooldown_total, 0.0, 1.0)
		var pts := PackedVector2Array([c])
		var steps := maxi(2, int(40 * frac))
		for i in steps + 1:
			var a := -PI / 2.0 + TAU * (1.0 - frac) + TAU * frac * i / steps
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		if frac > 0.02:
			draw_colored_polygon(pts, Color(UiKit.OBSIDIAN, 0.78))
			draw_line(c, pts[1], UiKit.BONE, 2.0, true)
		var text := "%.1f" % cooldown_left if cooldown_left < 1.0 else str(ceili(cooldown_left))
		draw_string_outline(UiKit.bold(), Vector2(0, c.y + UiKit.fs(24) * 0.34), text.replace(".", ","), HORIZONTAL_ALIGNMENT_CENTER, px, UiKit.fs(24), 6, UiKit.OBSIDIAN)
		draw_string(UiKit.bold(), Vector2(0, c.y + UiKit.fs(24) * 0.34), text.replace(".", ","), HORIZONTAL_ALIGNMENT_CENTER, px, UiKit.fs(24), UiKit.BONE)
	if ready_flash > 0.0:
		draw_arc(c, r + 2.0 + (1.0 - ready_flash) * 8.0, 0, TAU, 40, Color(UiKit.BONE, ready_flash), 2.0, true)
	if cost > 0 and spell != &"":
		var tag := Vector2(px * 0.5, UiKit.fs(17) * 0.72)
		draw_string_outline(UiKit.bold(), tag, str(cost), HORIZONTAL_ALIGNMENT_RIGHT, px * 0.5, UiKit.fs(18), 6, UiKit.OBSIDIAN)
		draw_string(UiKit.bold(), tag, str(cost), HORIZONTAL_ALIGNMENT_RIGHT, px * 0.5, UiKit.fs(18), UiKit.BAD if lacks_mana else UiKit.MANA.lightened(0.45))
	var y := px + (17 if px < 60 else UiKit.fs(20))
	var key_size := 14 if px < 60 else UiKit.fs(18)
	draw_string_outline(UiKit.bold(), Vector2(-10, y), key_text, HORIZONTAL_ALIGNMENT_CENTER, px + 20, key_size, 6, UiKit.OBSIDIAN)
	draw_string(UiKit.bold(), Vector2(-10, y), key_text, HORIZONTAL_ALIGNMENT_CENTER, px + 20, key_size, UiKit.BONE)
