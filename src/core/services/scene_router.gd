extends Node
## Autoload SceneRouter: carga en hilo con pantalla de carga y cambia de escena.

signal progress(ratio: float)
signal loaded()

const MENU := "res://scenes/ui/menu.tscn"
const WORLD := "res://scenes/world/world.tscn"
const LOADING := "res://scenes/ui/carga.tscn"

var busy := false

func _exit_tree() -> void: # solo pasa al cerrar el juego
	Continent.finish()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func to_menu() -> void:
	SaveService.save_on_exit()
	UiManager.close_all()
	await _change(MENU)
	UiManager.hide_hud()

## Carga la ranura (o crea partida nueva si está vacía) y entra al mundo.
func start_game(slot: int) -> void:
	if SaveService.load(slot) != OK:
		if SaveService.has_save(slot):
			EventBus.toast.emit("La partida está dañada", &"mal")
			return
		if GameSession.slot != slot:
			GameSession.new_game(slot, "Sin nombre", StringName(SettingsService.get_value(&"gameplay", &"difficulty")))
	UiManager.close_all()
	var w := GameSession.world
	Coop.trip.drop() # se cerró el juego ayudando en la mazmorra de otro
	if w.expedition.get(&"active", false):
		await goto_dungeon(w.expedition.duplicate(true))
	else:
		await goto_region(w.region, &"guardado" if w.position != Vector3.ZERO else &"inicio")
	QuestService.check_auto_start()

func goto_region(id: StringName, entry: StringName = &"inicio") -> void:
	var w := await _world()
	if w:
		GameSession.world.region = id
		if entry != &"guardado": # si cierran el juego en la pantalla de carga, la posición vieja es de otra región
			GameSession.world.position = Vector3.ZERO
		await w.call(&"load_region", id, entry)
		UiManager.show_hud()
		EventBus.region_entered.emit(id)
		_done()

func goto_dungeon(params: Dictionary) -> void:
	var w := await _world()
	if w:
		await w.call(&"load_dungeon", params)
		UiManager.show_hud()
		_done()

## Escena de mundo actual, instanciándola si hace falta; la pantalla de carga queda arriba.
func _world() -> Node:
	if busy:
		return null
	var cur := get_tree().current_scene
	if cur and cur.scene_file_path == WORLD:
		busy = true
		UiManager.show_loading(true)
		return cur
	if not await _change(WORLD):
		return null
	busy = true
	UiManager.show_loading(true)
	return get_tree().current_scene

func _done() -> void:
	busy = false
	UiManager.show_loading(false)
	loaded.emit()

func _change(path: String) -> bool:
	if busy:
		return false
	if not ResourceLoader.exists(path):
		push_warning("SceneRouter: no existe " + path)
		return false
	busy = true
	get_tree().paused = false
	UiManager.show_loading(true)
	ResourceLoader.load_threaded_request(path)
	var ratio: Array = []
	while ResourceLoader.load_threaded_get_status(path, ratio) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		progress.emit(ratio[0])
		await get_tree().process_frame
	var packed := ResourceLoader.load_threaded_get(path) as PackedScene
	if packed:
		get_tree().change_scene_to_packed(packed)
		await get_tree().scene_changed
	UiManager.show_loading(false)
	busy = false
	return packed != null
