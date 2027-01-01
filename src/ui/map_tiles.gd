extends RefCounted
## El continente ya está dibujado debajo. Solo retenemos el detalle en pantalla.
const REGIONS := "res://assets/maps/regiones/region_%02d_%02d.png"
const SECTORS := "res://assets/maps/sectores/tile_%02d_%02d.png"

var _visible: Dictionary[String, Texture2D] = {}

func paint(canvas: Control, land: Rect2, center: Vector2, ppm: float) -> void:
	if ppm <= 0.5:
		_visible.clear()
		return
	var detailed := ppm > 1.0
	var count := 16 if detailed else 4
	var pattern := SECTORS if detailed else REGIONS
	var meters := land.size.x / count
	var origin := canvas.size * 0.5 + (land.position - center) * ppm
	var span := meters * ppm
	var first := Vector2i((-origin / span).floor()).clampi(0, count)
	var last := Vector2i(((canvas.size - origin) / span).ceil()).clampi(0, count)
	var keep: Dictionary[String, Texture2D] = {}
	var loaded := false
	var pending := false
	for z in range(first.y, last.y):
		for x in range(first.x, last.x):
			var path := pattern % [x, z]
			if _visible.has(path):
				keep[path] = _visible[path]
			elif not ResourceLoader.exists(path, "Texture2D"):
				keep[path] = null
			elif loaded:
				pending = true
				continue
			else:
				# Repartir las cargas entre cuadros y mantener la base si falta una hoja.
				keep[path] = load(path) as Texture2D
				loaded = true
			if keep[path] != null:
				var pos := origin + Vector2(x, z) * span
				canvas.draw_texture_rect(keep[path], Rect2(pos, Vector2.ONE * span), false)
	_visible = keep
	if pending:
		canvas.queue_redraw.call_deferred()
