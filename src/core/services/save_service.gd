extends Node
## Autoload SaveService: JSON versionado con escritura segura (tmp → verificar → bak → reemplazo).

const SCHEMA := 5
const SLOTS := 3
const AUTOSAVE_SECONDS := 180.0

## versión origen -> Callable(data: Dictionary) -> Dictionary que la sube en 1.
var migrations: Dictionary[int, Callable] = {1: _to_continent, 2: _wider_city, 3: _twice_the_land, 4: _one_act_at_a_time}
var dir := "user://saves"
var autosave_enabled := true
var _timer := 0.0

func _ready() -> void:
	if OS.has_feature("editor") and OS.get_cmdline_user_args().has("--map-preview"):
		dir = "user://test/map-preview/saves"
	EventBus.shrine_activated.connect(func(_id: StringName) -> void: autosave.call_deferred())
	EventBus.region_entered.connect(func(_id: StringName) -> void: autosave.call_deferred())

func _process(delta: float) -> void:
	_timer += delta
	if _timer >= AUTOSAVE_SECONDS and not GameSession.in_combat:
		autosave()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_on_exit()

## Guarda la partida activa si hay una (slot >= 1), fuera de combate y con el jugador vivo.
func autosave() -> void:
	_timer = 0.0
	var c := GameSession.player_combatant()
	if autosave_enabled and GameSession.slot > 0 and not GameSession.in_combat and (c == null or c.is_alive()):
		save(GameSession.slot)

## Al salir (menú o cerrar la ventana) se guarda siempre: en combate también; muerto, reaparece antes.
func save_on_exit() -> Error:
	if Coop.rescue.down:
		Coop.rescue._die()
	if not autosave_enabled or GameSession.slot <= 0:
		return OK
	var c := GameSession.player_combatant()
	if c and not c.is_alive():
		if GameSession.player.has_method(&"respawn"):
			GameSession.player.call(&"respawn")
		else:
			c.refill()
	return save(GameSession.slot)

func path(slot: int) -> String:
	return "%s/slot_%d.json" % [dir, slot]

func has_save(slot: int) -> bool:
	return [".bak", ".tmp", ""].any(func(s: String) -> bool: return FileAccess.file_exists(path(slot) + s))

func snapshot() -> Dictionary:
	var p := GameSession.player
	if is_instance_valid(p) and p.is_inside_tree() and not SceneRouter.busy:
		GameSession.world.position = p.riding.save_position() if p is Player else p.global_position
		GameSession.world.yaw = p.global_rotation.y
	return {"schema": SCHEMA, "saved_at": int(Time.get_unix_time_from_system()),
		"character": GameSession.character.to_dict(), "world": GameSession.world.to_dict()}

func save(slot: int) -> Error:
	# Sin ordenar las claves: la misión que se sigue es la primera de la lista.
	var err := write(path(slot), JSON.stringify(snapshot(), "\t", false, true))
	if err != OK:
		EventBus.toast.emit("No se pudo guardar", &"mal")
	return err

## Escritura atómica; el respaldo solo se pisa con un principal sano.
func write(main: String, text: String) -> Error:
	DirAccess.make_dir_recursive_absolute(main.get_base_dir())
	var tmp := main + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(text)
	f.close()
	if FileAccess.get_file_as_string(tmp) != text:
		return ERR_FILE_CORRUPT
	if FileAccess.file_exists(main):
		if _parse(main).is_empty():
			DirAccess.remove_absolute(main)
		else:
			if FileAccess.file_exists(main + ".bak"):
				DirAccess.remove_absolute(main + ".bak")
			var e := _rename(main, main + ".bak")
			if e != OK:
				return e
	return _rename(tmp, main)

## El antivirus de Windows puede tener el archivo abierto un instante.
func _rename(from: String, to: String) -> Error:
	var e := FAILED
	for i in 3:
		e = DirAccess.rename_absolute(from, to)
		if e == OK:
			break
		OS.delay_msec(50)
	return e

## {} si falta, está roto o es de una versión desconocida.
func _parse(file: String) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file)) != OK or not json.data is Dictionary:
		return {}
	var d: Dictionary = json.data
	if not (d.get("character") is Dictionary and d.get("world") is Dictionary) or int(d.get("schema", -1)) > SCHEMA:
		return {}
	return d

## La ciudad dejó de estar en el origen: lo guardado con sus metros viejos se corre a su lugar del mapa.
func _to_continent(data: Dictionary) -> Dictionary:
	var moved := func(pos: Variant) -> Variant:
		if pos is Array and pos.size() == 3 and float(pos[2]) < 252.0:
			pos[2] = float(pos[2]) + 512.0
		return pos
	return _each_city_spot(data, moved)

## Las afueras crecieron: el centro de la ciudad quedó 128 m más al sur en el mapa.
func _wider_city(data: Dictionary) -> Dictionary:
	return _each_city_spot(data, func(pos: Variant) -> Variant:
		if pos is Array and pos.size() == 3:
			pos[2] = float(pos[2]) + 128.0
		return pos)

## Las dos regiones pasaron al doble de superficie: el centro de la ciudad quedó 288 m más al sur, y el valle recuperó
## su relieve. La altura guardada ya no vale: al entrar se apoya en el suelo que haya.
func _twice_the_land(data: Dictionary) -> Dictionary:
	var world: Dictionary = data.get("world", {})
	if world.get("region") in ["valle", "ciudad"] and world.get("position") is Array:
		world.position[1] = 0.0
	for d: Variant in ((world.get("flags", {}) as Dictionary).get(String(LootDrop.PENDING), {}) as Dictionary).values():
		if d is Dictionary and d.get("region") in ["valle", "ciudad"] and d.get("pos") is Array:
			d.pos[1] = -1000.0
	return _each_city_spot(data, func(pos: Variant) -> Variant:
		if pos is Array and pos.size() == 3:
			pos[2] = float(pos[2]) + 288.0
		return pos)

## El Abismo pasó a ser un acto entero: lo cierra el grifo, y recién ahí la historia manda a las Agujas.
## Salieron el buey, la pantera y el examen de Ysra. A quien ya andaba por la ciudad no se lo hace volver: el grifo es suyo.
func _one_act_at_a_time(data: Dictionary) -> Dictionary:
	var c: Dictionary = data.get("character", {})
	var world: Dictionary = data.get("world", {})
	if not (c.get("quests") is Dictionary):
		return data
	var quests: Dictionary = c.quests
	for gone: String in ["e2_aniceto", "e3_noche", "v9_mano"]:
		quests.erase(gone)
	if c.get("mount") in ["buey", "pantera"]:
		c["mount"] = ""
	var trip: Dictionary = quests.get("m6_agujas", {})
	var been: bool = world.get("region") == "ciudad" or trip.get("state") == "completada" or int(trip.get("step", 0)) > 0
	var flags: Dictionary = world.get("flags", {})
	if been:
		quests["e4_heraldo"] = {"state": "completada", "step": 5, "progress": 0}
		flags["montura_grifo"] = true
	else:
		quests.erase("m6_agujas")
		quests.erase("e4_heraldo")
		flags.erase("paso_agujas")
	world["flags"] = flags
	return data

func _each_city_spot(data: Dictionary, moved: Callable) -> Dictionary:
	var world: Dictionary = data.get("world", {})
	if world.get("region") == "ciudad":
		moved.call(world.get("position"))
	var flags: Dictionary = world.get("flags", {})
	var spots: Array = (flags.get(String(LootDrop.PENDING), {}) as Dictionary).values()
	spots.append_array(flags.keys().filter(func(k: String) -> bool: return k.begins_with(Shrine.KEY)).map(func(k: String) -> Variant: return flags[k]))
	for d: Variant in spots:
		if d is Dictionary and d.get("region") == "ciudad":
			moved.call(d.get("pos"))
	return data

func migrate(data: Dictionary) -> Dictionary:
	var v := int(data.get("schema", 0))
	while v < SCHEMA:
		if migrations.has(v):
			data = migrations[v].call(data)
		v += 1
		data["schema"] = v
	return data

## Principal; si falla, el temporal completo (más nuevo); si no, el respaldo.
func read(slot: int) -> Dictionary:
	for suffix: String in ["", ".tmp", ".bak"]:
		var d := _parse(path(slot) + suffix)
		if not d.is_empty():
			return migrate(d)
	return {}

func load(slot: int) -> Error:
	var d := read(slot)
	if d.is_empty():
		return ERR_FILE_CORRUPT if has_save(slot) else ERR_FILE_NOT_FOUND
	GameSession.load_state(slot, CharacterState.from_dict(d.character), WorldState.from_dict(d.world))
	_timer = 0.0
	return OK

## [{slot, exists, name, level, region, time, saved_at}] para los SLOTS ranuras.
func list_slots() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for slot in range(1, SLOTS + 1):
		var d := read(slot)
		var info := {"slot": slot, "exists": not d.is_empty()}
		if not d.is_empty():
			info.merge({"name": d.character.get("name", ""), "level": int(d.character.get("level", 1)),
				"region": d.world.get("region", ""), "saved_at": int(d.get("saved_at", 0)),
				"time": int(d.character.get("stats_log", {}).get("tiempo", 0))})
		out.append(info)
	return out

func delete(slot: int) -> void:
	# Si no, el autoguardado volvería a crear la partida borrada.
	if slot == GameSession.slot:
		GameSession.slot = 0
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path(slot) + suffix):
			DirAccess.remove_absolute(path(slot) + suffix)
