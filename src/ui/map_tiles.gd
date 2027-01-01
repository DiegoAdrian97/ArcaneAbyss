extends RefCounted
## El continente ya está dibujado debajo. El detalle visible tiene prioridad sobre la caché.
const REGIONS := "res://assets/maps/regiones/region_%02d_%02d.png"
const SECTORS := "res://assets/maps/sectores/tile_%02d_%02d.png"

var _visible: Dictionary[String, Texture2D] = {}

const MAX_IN_FLIGHT := 3
var _pending: Dictionary[String, bool] = {}
var _waiting: Dictionary[String, float] = {}
var _polling := false

# Estimación RGBA8 con mipmaps. La base continental se gestiona por separado.
const DETAIL_BUDGET := 192 * 1024 * 1024
var _recent: Dictionary[String, Texture2D] = {}
var _recent_bytes := 0
var _watching := false


func _bytes(path: String, texture: Texture2D) -> int:
	var side := 2048 if path.begins_with("res://assets/maps/regiones/") else 1024
	var pixels := side * side
	if texture != null:
		pixels = maxi(pixels, texture.get_width() * texture.get_height())
	return ceili(pixels * 4.0 * 4.0 / 3.0)


func _trim() -> void:
	var available := DETAIL_BUDGET
	for path: String in _visible:
		if _visible[path] != null:
			available -= _bytes(path, _visible[path])
	for path: String in _pending:
		available -= _bytes(path, null)
	# El diccionario conserva el orden de inserción. Primero sale la menos reciente.
	while _recent_bytes > available and not _recent.is_empty():
		var oldest: String = _recent.keys()[0]
		_recent_bytes -= _bytes(oldest, _recent[oldest])
		_recent.erase(oldest)


func _clear() -> void:
	_waiting.clear()
	_visible.clear()
	_recent.clear()
	_recent_bytes = 0


func _visibility_changed(ref: WeakRef) -> void:
	var canvas := ref.get_ref() as Control
	if not is_instance_valid(canvas) or not canvas.is_visible_in_tree():
		_clear()
	else:
		canvas.queue_redraw()


func _retain(keep: Dictionary[String, Texture2D]) -> void:
	for path: String in _visible:
		if not keep.has(path) and _visible[path] != null:
			_recent[path] = _visible[path]
			_recent_bytes += _bytes(path, _visible[path])
	_visible = keep
	_trim()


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
			_clear()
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
		if changed:
			_trim()
		if changed and is_instance_valid(canvas) and canvas.is_visible_in_tree():
			canvas.queue_redraw()
	keep_alive._polling = false


func paint(canvas: Control, land: Rect2, center: Vector2, ppm: float) -> void:
	if not _watching:
		canvas.visibility_changed.connect(_visibility_changed.bind(weakref(canvas)))
		canvas.tree_exiting.connect(_clear)
		_watching = true
	_waiting.clear()
	var keep: Dictionary[String, Texture2D] = {}
	if ppm <= 0.5:
		_retain(keep)
		return
	var detailed := ppm > 1.0
	var count := 16 if detailed else 4
	var pattern := SECTORS if detailed else REGIONS
	var meters := land.size.x / count
	var origin := canvas.size * 0.5 + (land.position - center) * ppm
	var span := meters * ppm
	var first := Vector2i((-origin / span).floor()).clampi(0, count)
	var last := Vector2i(((canvas.size - origin) / span).ceil()).clampi(0, count)
	for z in range(first.y, last.y):
		for x in range(first.x, last.x):
			var path := pattern % [x, z]
			var pos := origin + Vector2(x, z) * span
			if _visible.has(path) or _recent.has(path):
				if _visible.has(path):
					keep[path] = _visible[path]
				else:
					keep[path] = _recent[path]
					_recent_bytes -= _bytes(path, keep[path])
					_recent.erase(path)
				if keep[path] != null:
					canvas.draw_texture_rect(keep[path], Rect2(pos, Vector2.ONE * span), false)
			else:
				_waiting[path] = (pos + Vector2.ONE * span * 0.5).distance_squared_to(canvas.size * 0.5)
	_retain(keep)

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
	_trim()
	if not _polling and not _pending.is_empty():
		_poll(canvas.get_tree(), weakref(canvas))
