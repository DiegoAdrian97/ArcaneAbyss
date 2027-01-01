extends RefCounted
## El continente ya está dibujado debajo. Solo retenemos el detalle en pantalla.
const REGIONS := "res://assets/maps/regiones/region_%02d_%02d.png"
const SECTORS := "res://assets/maps/sectores/tile_%02d_%02d.png"

var _visible: Dictionary[String, Texture2D] = {}

const MAX_IN_FLIGHT := 3
var _pending: Dictionary[String, bool] = {}
var _waiting: Dictionary[String, float] = {}
var _polling := false

# Cada petición se recoge incluso si el mapa se cerró mientras cargaba.
# Las texturas que ya no están en pantalla se descartan al completarse.
func _poll(tree: SceneTree, owner_ref: WeakRef) -> void:
	# El Control puede liberarse durante el await. Mantener solo el gestor hasta drenar las solicitudes.
	var keep_alive := self
	_polling = true
	while not _pending.is_empty():
		await tree.process_frame
		var canvas := owner_ref.get_ref() as Control
		if not is_instance_valid(canvas) or not canvas.is_visible_in_tree():
			_visible.clear()
			_waiting.clear()
		var changed := false
		for path: String in _pending.keys():
			var status := ResourceLoader.load_threaded_get_status(path)
			if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				continue
			_pending.erase(path)
			var tex: Texture2D
			if status != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				tex = ResourceLoader.load_threaded_get(path) as Texture2D
			if _waiting.has(path):
				_visible[path] = tex
				_waiting.erase(path)
			changed = true
		if changed and is_instance_valid(canvas) and canvas.is_visible_in_tree():
			canvas.queue_redraw()
	keep_alive._polling = false


func paint(canvas: Control, land: Rect2, center: Vector2, ppm: float) -> void:
	_waiting.clear()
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
	for z in range(first.y, last.y):
		for x in range(first.x, last.x):
			var path := pattern % [x, z]
			var pos := origin + Vector2(x, z) * span
			if _visible.has(path):
				keep[path] = _visible[path]
				if keep[path] != null:
					canvas.draw_texture_rect(keep[path], Rect2(pos, Vector2.ONE * span), false)
			else:
				_waiting[path] = (pos + Vector2.ONE * span * 0.5).distance_squared_to(canvas.size * 0.5)
	_visible = keep

	# Reconstruir la prioridad al mover el mapa o cambiar de escala.
	if _pending.size() >= MAX_IN_FLIGHT or _waiting.is_empty():
		return
	var paths := _waiting.keys()
	paths.sort_custom(func(a: String, b: String) -> bool: return _waiting[a] < _waiting[b])
	for path: String in paths:
		if _pending.has(path):
			continue
		if not ResourceLoader.exists(path, "Texture2D") or ResourceLoader.load_threaded_request(path, "Texture2D") != OK:
			_visible[path] = null
			_waiting.erase(path)
			continue
		_pending[path] = true
		if _pending.size() >= MAX_IN_FLIGHT:
			break
	if not _polling and not _pending.is_empty():
		_poll(canvas.get_tree(), weakref(canvas))
