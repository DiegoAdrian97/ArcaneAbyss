extends RefCounted
## El continente ya está dibujado debajo. El detalle visible tiene prioridad sobre la caché.
signal background_loaded(texture: Texture2D)

const CONTINENT := "res://assets/maps/continente/mapa.png"
const REGIONS := "res://assets/maps/regiones/region_%02d_%02d.png"
const SECTORS := "res://assets/maps/sectores/tile_%02d_%02d.png"

var _visible: Dictionary[String, Texture2D] = {}

const MAX_IN_FLIGHT := 3
const MAX_DETAILS := 24
var _loading_base := false
var _pending: Dictionary[String, bool] = {}
var _waiting: Dictionary[String, float] = {}
var _polling := false

# Estimación RGBA8 con mipmaps. La base continental se gestiona por separado.
const DETAIL_BUDGET := 192 * 1024 * 1024
var _recent: Dictionary[String, Texture2D] = {}
var _recent_bytes := 0
var _watching := false
var _rects: Dictionary[String, Rect2] = {}
var _last_origin := Vector2.INF
var _last_size := Vector2.ZERO
var _last_ppm := 0.0
var _dirty := true


func _bytes(path: String, texture: Texture2D) -> int:
	var side := 2048 if path.begins_with("res://assets/maps/regiones/") else 1024
	var pixels := side * side
	if texture != null:
		pixels = maxi(pixels, texture.get_width() * texture.get_height())
	return ceili(pixels * 4.0 * 4.0 / 3.0)


func _reserved() -> int:
	var available := DETAIL_BUDGET
	for path: String in _visible:
		if _visible[path] != null:
			available -= _bytes(path, _visible[path])
	for path: String in _pending:
		available -= _bytes(path, null)
	return DETAIL_BUDGET - available


func _trim() -> void:
	var available := DETAIL_BUDGET - _reserved()
	var slots := MAX_DETAILS - _visible.size() - _pending.size()
	# El diccionario conserva el orden de inserción. Primero sale la menos reciente.
	while not _recent.is_empty() and (_recent_bytes > available or _recent.size() > slots):
		var oldest: String = _recent.keys()[0]
		_recent_bytes -= _bytes(oldest, _recent[oldest])
		_recent.erase(oldest)


# El gestor sobrevive al Control solo para recoger la petición sin bloquear el hilo principal.
func is_loading_background() -> bool:
	return _loading_base


func request_background(tree: SceneTree) -> void:
	if _loading_base:
		return
	if not ResourceLoader.exists(CONTINENT, "Texture2D") or ResourceLoader.load_threaded_request(CONTINENT, "Texture2D") != OK:
		background_loaded.emit(null)
		return
	_loading_base = true
	var keep_alive := self
	while ResourceLoader.load_threaded_get_status(CONTINENT) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await tree.process_frame
	var texture := ResourceLoader.load_threaded_get(CONTINENT) as Texture2D
	keep_alive._loading_base = false
	background_loaded.emit(texture)


func _clear() -> void:
	_dirty = true
	_rects.clear()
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
			_dirty = true
			_trim()
		if changed and is_instance_valid(canvas) and canvas.is_visible_in_tree():
			canvas.queue_redraw()
	keep_alive._polling = false


var _revision := -2

func paint(canvas: Control, land: Rect2, center: Vector2, ppm: float, atlas: WorldState.Survey = null) -> void:
	var rev := atlas.revision if atlas else -1
	if rev != _revision:
		_revision = rev
		_dirty = true
	if not _watching:
		canvas.visibility_changed.connect(_visibility_changed.bind(weakref(canvas)))
		canvas.tree_exiting.connect(_clear)
		_watching = true
	var detailed := ppm > 1.0
	var count := 16 if detailed else 4
	var pattern := SECTORS if detailed else REGIONS
	var meters := land.size.x / count
	var origin := canvas.size * 0.5 + (land.position - center) * ppm
	var span := meters * ppm
	# El aro de misión y los jugadores en red redibujan aunque el encuadre sea idéntico.
	if not _dirty and origin == _last_origin and ppm == _last_ppm and canvas.size == _last_size:
		for path: String in _visible:
			if _visible[path] != null:
				canvas.draw_texture_rect(_visible[path], _rects[path], false)
		return
	_dirty = false
	_last_origin = origin
	_last_ppm = ppm
	_last_size = canvas.size
	_waiting.clear()
	_rects.clear()
	var keep: Dictionary[String, Texture2D] = {}
	if ppm <= 0.5:
		_retain(keep)
		return
	var first := Vector2i((-origin / span).floor()).clampi(0, count)
	var last := Vector2i(((canvas.size - origin) / span).ceil()).clampi(0, count)
	# Limitar también las visibles en monitores grandes. El continente cubre el resto.
	var candidates: Array[Vector2i] = []
	for z in range(first.y, last.y):
		for x in range(first.x, last.x):
			if atlas == null or atlas.detail_at(x, z, detailed):
				candidates.append(Vector2i(x, z))
	var middle := (canvas.size * 0.5 - origin) / span - Vector2.ONE * 0.5
	var limit := mini(MAX_DETAILS, floori(float(DETAIL_BUDGET) / _bytes(pattern % [0, 0], null)))
	if candidates.size() > limit:
		candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return Vector2(a).distance_squared_to(middle) < Vector2(b).distance_squared_to(middle))
		candidates.resize(limit)
	for cell in candidates:
		var x := cell.x
		var z := cell.y
		var path := pattern % [x, z]
		var pos := origin + Vector2(x, z) * span
		_rects[path] = Rect2(pos, Vector2.ONE * span)
		if _visible.has(path) or _recent.has(path):
			if _visible.has(path):
				keep[path] = _visible[path]
			else:
				keep[path] = _recent[path]
				_recent_bytes -= _bytes(path, keep[path])
				_recent.erase(path)
			if keep[path] != null:
				canvas.draw_texture_rect(keep[path], _rects[path], false)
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
		if _visible.size() + _pending.size() >= MAX_DETAILS or _reserved() + _bytes(path, null) > DETAIL_BUDGET:
			break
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
