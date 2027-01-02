
extends Node

const MODE_AREA := "--map-bake-area"
const MODE_FULL := "--map-bake-full"
const MODE_RESUME := "--map-bake-resume"

var arguments := PackedStringArray()


static func requested(args: PackedStringArray) -> bool:
	for arg in args:
		if arg in [MODE_AREA, MODE_FULL, MODE_RESUME]:
			return true

	return false


static func parse_arguments(args: PackedStringArray) -> Dictionary:
	var mode := ""
	var area := Rect2()
	var index := 0

	while index < args.size():
		var arg := args[index]

		if arg not in [MODE_AREA, MODE_FULL, MODE_RESUME]:
			return {"error": "Argumento desconocido: " + arg}

		if not mode.is_empty():
			return {"error": "Solo se permite un modo de captura."}

		mode = arg

		if mode == MODE_AREA:
			if index + 4 >= args.size():
				return {"error": "Se requieren X Z ANCHO ALTO."}

			var values: Array[float] = []

			for offset in range(1, 5):
				var value := args[index + offset]

				if not value.is_valid_float():
					return {"error": "Coordenada invalida: " + value}

				var number := value.to_float()

				if not is_finite(number):
					return {"error": "Valor no finito."}

				values.append(number)

			area = Rect2(
				values[0],
				values[1],
				values[2],
				values[3]
			)

			if area.size.x <= 0.0 or area.size.y <= 0.0:
				return {"error": "Las dimensiones deben ser positivas."}

			var bounds := Rect2(-4096, -3328, 8192, 8192)

			if not bounds.intersects(area):
				return {"error": "Area fuera del continente."}

			index += 4

		index += 1

	if mode.is_empty():
		return {"error": "No se especifico un modo."}

	return {
		"mode": mode,
		"area": area
	}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _run() -> void:
	var config := parse_arguments(arguments)

	if config.has("error"):
		_fail(str(config["error"]))
		return

	if DisplayServer.get_name() == "headless":
		_fail("La captura requiere un renderizador grafico.")
		return

	print("========================================")
	print("ARCANE ABYSS - MAP BAKER")
	print("Modo: ", config["mode"])
	print("========================================")

	SaveService.autosave_enabled = false

	SaveService.dir = "user://map_baker/temporary_saves/%s" % OS.get_process_id()

	GameSession.new_game(0, "Cartografia", &"normal")

	print("Cargando continente...")

	await SceneRouter.start_game(0)

	if not is_instance_valid(World.current):
		_fail("No se pudo cargar el mundo.")
		return

	var world := World.current

	if not is_instance_valid(world.continent):
		_fail("No se pudo cargar el continente.")
		return

	var baker: Node = world._get_map_baker()

	if not is_instance_valid(baker):
		_fail("No se pudo inicializar Map Baker.")
		return

	var result: Error = FAILED

	match config["mode"]:
		MODE_AREA:
			print("Area solicitada: ", config["area"])
			result = await baker.bake_area(config["area"])

		MODE_FULL:
			result = await baker.bake_all(false)

		MODE_RESUME:
			result = await baker.bake_all(true)

	if result != OK:
		_fail("Error durante la captura: %s" % result)
		return

	print("========================================")
	print("MAP BAKER: OPERACION EXITOSA")
	print("========================================")

	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error("Map Baker: " + message)
	get_tree().quit(1)
