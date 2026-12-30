extends Node
## Autoload AudioService. Ids = nombres de archivo de assets/audio (03_audio.md). Falta un archivo: aviso y silencio.

const SFX := "res://assets/audio/sfx/"
const AMB := "res://assets/audio/amb/"
const MUSIC := "res://assets/audio/musica/"
## bus -> [padre, clave de volumen en settings]
const BUSES := {&"Musica": [&"Master", &"music"], &"Ambiente": [&"Master", &"ambience"], &"SFX": [&"Master", &"sfx"],
	&"Mundo": [&"SFX", &""], &"UI": [&"SFX", &"ui"], &"Voces": [&"Master", &"voices"]}
const REVERB := {&"cueva": [0.75, 0.35], &"cripta": [0.6, 0.28], &"exterior": [0.2, 0.05]}
const SILENT_DB := -60.0

var _cache: Dictionary = {}
var _music: AudioStreamPlayer
var _layers: AudioStreamSynchronized
var _layer_mix := 0.0
var _mix_tween: Tween
var _music_id: StringName
var _combat := false
var _amb: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: StringName in BUSES:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus)
			AudioServer.set_bus_send(i, BUSES[bus][0])
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Mundo"), AudioEffectReverb.new())
	set_reverb(&"exterior")
	_apply_volumes()
	SettingsService.changed.connect(func(section: StringName, _k: StringName) -> void:
		if section == &"audio":
			_apply_volumes())
	EventBus.combat_state_changed.connect(set_combat)

func _apply_volumes() -> void:
	_set_volume(&"Master", &"master")
	for bus: StringName in BUSES:
		if BUSES[bus][1] != &"":
			_set_volume(bus, BUSES[bus][1])

func _set_volume(bus: StringName, key: StringName) -> void:
	var i := AudioServer.get_bus_index(bus)
	var v := float(SettingsService.get_value(&"audio", key))
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.001)))

## zone: exterior | cueva | cripta
func set_reverb(zone: StringName) -> void:
	var fx := AudioServer.get_bus_effect(AudioServer.get_bus_index(&"Mundo"), 0) as AudioEffectReverb
	var p: Array = REVERB.get(zone, REVERB[&"exterior"])
	fx.room_size = p[0]
	fx.wet = p[1]
	fx.dry = 1.0

## Streams de un id: <id>.ext o las variantes <id>_1.._n. Vacío si no hay (avisa una vez).
func _streams(folder: String, id: StringName, ext: String) -> Array:
	var voice := String(id).get_slice("_",0)
	const ALIASES := {"titan":"coloso","corazon":"madre_ecos","reina":"hechicero","heraldo":"inquisidor",
		"coleccionista":"arcanista","arquitecto":"coloso","gemelos":"guardian","escarabajo":"acechador",
		"quebrantahielo":"guardian","anima":"espectro","velero":"espectro","sabueso":"acechador",
		"oraculo":"hechicero","fractura":"hechicero","umbra":"espectro","devoraluz":"acechador"}
	if ALIASES.has(voice) and String(id).get_slice("_",1) in ["alerta","dolor","muerte","ataque"]:
		id = StringName(ALIASES[voice] + String(id).trim_prefix(voice))
	var key := folder + id
	if not _cache.has(key):
		var found: Array = []
		if ResourceLoader.exists(folder + id + ext):
			found.append(load(folder + id + ext))
		else:
			var n := 1
			while ResourceLoader.exists("%s%s_%d%s" % [folder, id, n, ext]):
				found.append(load("%s%s_%d%s" % [folder, id, n, ext]))
				n += 1
		if found.is_empty():
			push_warning("Audio faltante: " + key + ext)
		_cache[key] = found
	return _cache[key]

## pos (Vector3) = sonido 3D en el bus Mundo; sin pos = 2D (bus UI para ids ui_*).
func play(id: StringName, pos: Variant = null, pitch_var: float = 0.06, db: float = 0.0) -> void:
	var streams := _streams(SFX, id, ".wav")
	if streams.is_empty():
		return
	var p: Node
	if pos is Vector3:
		var cam := get_viewport().get_camera_3d()
		if cam and cam.global_position.distance_to(pos) > 60.0: # fuera de max_distance: no se oye
			return
		var p3 := AudioStreamPlayer3D.new()
		p3.bus = &"Mundo"
		p3.unit_size = 6.0
		p3.max_distance = 60.0
		p3.position = pos
		p = p3
	else:
		var p2 := AudioStreamPlayer.new()
		p2.bus = &"UI" if id.begins_with("ui_") else &"SFX"
		p = p2
	p.set(&"stream", streams.pick_random())
	p.set(&"volume_db", db)
	p.set(&"pitch_scale", 1.0 + randf_range(-pitch_var, pitch_var))
	p.connect(&"finished", p.queue_free)
	add_child(p)
	p.call(&"play")

## Bucle 3D (o 2D si parent no es Node3D) hijo de parent; liberarlo para cortarlo. null si falta.
func loop(id: StringName, parent: Node) -> Node:
	var ambient := ResourceLoader.exists(AMB + id + ".ogg")
	var streams := _streams(AMB if ambient else SFX, id, ".ogg" if ambient else ".wav")
	if streams.is_empty():
		return null
	var p: Node
	if parent is Node3D:
		var p3 := AudioStreamPlayer3D.new()
		p3.bus = &"Mundo"
		p3.unit_size = 5.0
		p3.max_distance = 45.0
		p = p3
	else:
		var p2 := AudioStreamPlayer.new()
		p2.bus = &"SFX"
		p = p2
	p.set(&"stream", streams.pick_random())
	p.connect(&"finished", Callable(p, &"play"))
	p.set(&"autoplay", true)
	parent.add_child(p)
	return p

## Música con capas <id>_explora / <id>_combate en un único stream sincronizado, o un <id> suelto. "" = silencio.
func music(id: StringName, fade: float = 2.0) -> void:
	if id == _music_id:
		return
	_music_id = id
	if _music:
		var old := _music
		_fade(old, SILENT_DB, fade).tween_callback(old.queue_free)
		_music = null
	_layers = null
	if id == &"":
		return
	var stream: AudioStream = null
	if ResourceLoader.exists(MUSIC + id + "_explora.ogg") and ResourceLoader.exists(MUSIC + id + "_combate.ogg"):
		_layers = AudioStreamSynchronized.new()
		_layers.stream_count = 2
		_layers.set_sync_stream(0, _looped(load(MUSIC + id + "_explora.ogg")))
		_layers.set_sync_stream(1, _looped(load(MUSIC + id + "_combate.ogg")))
		_layer_mix = 1.0 if _combat else 0.0
		_set_mix(_layer_mix)
		stream = _layers
	else:
		var streams := _streams(MUSIC, id, ".ogg")
		if not streams.is_empty():
			stream = _looped(streams.pick_random())
	if stream == null:
		return
	_music = _voice(&"Musica", stream)
	_fade(_music, 0.0, fade)

func set_combat(on: bool) -> void:
	_combat = on
	if _layers == null:
		return
	if _mix_tween:
		_mix_tween.kill()
	_mix_tween = create_tween()
	_mix_tween.tween_method(_set_mix, _layer_mix, 1.0 if on else 0.0, 1.2 if on else 3.0)

## 0 = exploración, 1 = combate (mezcla de igual potencia).
func _set_mix(mix: float) -> void:
	_layer_mix = mix
	if _layers:
		_layers.set_sync_stream_volume(0, maxf(SILENT_DB, linear_to_db(cos(mix * PI * 0.5))))
		_layers.set_sync_stream_volume(1, maxf(SILENT_DB, linear_to_db(sin(mix * PI * 0.5))))

func _looped(s: AudioStream) -> AudioStream:
	if s is AudioStreamOggVorbis:
		s.loop = true
	return s

## Player en silencio ya sonando.
func _voice(bus: StringName, stream: AudioStream) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	p.stream = stream
	p.volume_db = SILENT_DB
	add_child(p)
	p.play()
	return p

## Funde el volumen cortando el fundido anterior del mismo player.
func _fade(p: AudioStreamPlayer, db: float, seconds: float) -> Tween:
	if p.has_meta(&"tween"):
		(p.get_meta(&"tween") as Tween).kill()
	var t := create_tween()
	t.tween_property(p, ^"volume_db", db, seconds)
	p.set_meta(&"tween", t)
	return t

## Fija el conjunto de ambientes activos (funde los que entran y salen).
func ambience(ids: Array, fade: float = 3.0) -> void:
	for id: StringName in _amb.keys():
		if not ids.has(id):
			var old: AudioStreamPlayer = _amb[id]
			_amb.erase(id)
			_fade(old, SILENT_DB, fade).tween_callback(old.queue_free)
	for raw: Variant in ids:
		var id := StringName(raw)
		if _amb.has(id):
			continue
		var streams := _streams(AMB, id, ".ogg")
		if streams.is_empty():
			continue
		_amb[id] = _voice(&"Ambiente", _looped(streams.pick_random()))
		_fade(_amb[id], 0.0, fade)
