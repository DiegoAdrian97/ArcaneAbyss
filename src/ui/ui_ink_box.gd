@tool
class_name UiInkBox
extends StyleBox
## Theme stylebox: slate fill, brass hairline that stops short of closing, magenta shard when focused.

@export var fill := Color("191c25")
@export var line := Color("5f5036")
@export var width := 1.5
## Length left undrawn at the top-right corner.
@export var gap := 14.0
@export var shard := false
@export var underline_only := false

static func make(fill_color: Color, line_color: Color, margin := 14.0, open := 14.0) -> UiInkBox:
	var s := UiInkBox.new()
	s.fill = fill_color
	s.line = line_color
	s.gap = open
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin * 0.55
	s.content_margin_bottom = margin * 0.55
	return s

func _draw(ci: RID, rect: Rect2) -> void:
	var a := rect.position + Vector2.ONE
	var b := rect.end - Vector2.ONE
	if fill.a > 0.0:
		RenderingServer.canvas_item_add_rect(ci, rect, fill)
	if line.a > 0.0:
		var pts := PackedVector2Array()
		if underline_only:
			pts = [Vector2(a.x, b.y), Vector2(lerpf(a.x, b.x, 0.86), b.y)]
		else:
			var g := minf(gap, rect.size.x * 0.5)
			pts = [Vector2(b.x - g, a.y), a, Vector2(a.x, b.y), b, Vector2(b.x, a.y + minf(g * 0.6, rect.size.y * 0.5))]
		var colors := PackedColorArray()
		colors.resize(pts.size())
		colors.fill(line)
		RenderingServer.canvas_item_add_polyline(ci, pts, colors, width, true)
	if shard:
		var x := rect.position.x
		var h := rect.size.y
		var y := rect.position.y
		var poly := PackedVector2Array([Vector2(x - 7, y + h * 0.5), Vector2(x - 1, y + h * 0.12),
			Vector2(x + 2, y + h * 0.42), Vector2(x + 6, y + h * 0.5), Vector2(x, y + h * 0.9), Vector2(x - 2, y + h * 0.6)])
		RenderingServer.canvas_item_add_polygon(ci, poly, PackedColorArray([Color("ff2fb3")]))
