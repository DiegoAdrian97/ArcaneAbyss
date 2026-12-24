extends Node
## Autoload Telemetry: JSONL local en user://telemetria/. Nunca sale de la PC.

var dir := "user://telemetria"
var enabled := true
var _spells: Dictionary = {}
var _fps: PackedFloat32Array = []
var _fps_timer := 0.0
var _expedition_start := 0

func _ready() -> void:
	enabled = DisplayServer.get_name() != "headless"
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.expedition_started.connect(func(d: Dictionary) -> void:
		_expedition_start = Time.get_ticks_msec()
		log_event("expedicion_inicio", d))
	EventBus.expedition_ended.connect(func(d: Dictionary, success: bool) -> void:
		var out := d.duplicate()
		out.merge({"segundos": (Time.get_ticks_msec() - _expedition_start) / 1000.0, "exito": success}, true)
		log_event("expedicion_fin", out)
		flush())
	EventBus.player_died.connect(func() -> void:
		log_event("muerte", {"region": GameSession.world.region, "nivel": GameSession.character.level}))
	EventBus.spell_cast.connect(func(s: SpellSpec, c: Combatant) -> void:
		if c and c.faction == Combatant.Faction.PLAYER:
			_spells[s.key] = int(_spells.get(s.key, 0)) + 1)
	EventBus.equipment_changed.connect(func(slot: StringName) -> void:
		var it: ItemInstance = GameSession.character.equipment.get(slot)
		if it:
			log_event("equipo", {"ranura": slot, "objeto": it.base_id, "rareza": it.rarity, "nivel": it.level, "mejora": it.upgrade}))

func _process(delta: float) -> void:
	if not enabled or get_tree().paused:
		return
	_fps_timer += delta
	if _fps_timer >= 1.0:
		_fps_timer = 0.0
		_fps.append(Engine.get_frames_per_second())
		if _fps.size() >= 60:
			flush()

func _exit_tree() -> void:
	flush()

func flush() -> void:
	if not _spells.is_empty():
		log_event("hechizos", {"usos": _spells})
		_spells = {}
	if not _fps.is_empty():
		var sorted := _fps.duplicate()
		sorted.sort()
		var total := 0.0
		for v in _fps:
			total += v
		log_event("fps", {"min": sorted[0], "p5": sorted[int(sorted.size() * 0.05)], "promedio": total / _fps.size(), "muestras": _fps.size()})
		_fps.clear()

func log_event(type: String, data: Dictionary = {}) -> void:
	if not enabled:
		return
	DirAccess.make_dir_recursive_absolute(dir)
	var file := "%s/%s.jsonl" % [dir, Time.get_date_string_from_system()]
	var f := FileAccess.open(file, FileAccess.READ_WRITE if FileAccess.file_exists(file) else FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify({"t": Time.get_datetime_string_from_system(), "tipo": type, "datos": JsonUtil.to_json(data)}))
