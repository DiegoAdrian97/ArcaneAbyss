class_name Streaming
extends RefCounted
## Carga en hilo lo que después se instancia en pleno juego.

static var _held: Dictionary[String, Resource] = {}
static var _asked: Dictionary[String, bool] = {}


## Pide lo que falta y dice si ya está todo. Nunca bloquea.
static func ready(paths: Array[String]) -> bool:
	var done := true
	for path: String in paths:
		if _held.has(path):
			continue
		if not _asked.has(path):
			if path == "" or not ResourceLoader.exists(path) or ResourceLoader.load_threaded_request(path) != OK:
				_held[path] = null
				continue
			_asked[path] = true
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			done = false
		else:
			_held[path] = ResourceLoader.load_threaded_get(path)
	return done
