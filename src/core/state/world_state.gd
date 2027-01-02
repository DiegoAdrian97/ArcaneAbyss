class_name WorldState
extends RefCounted
## Estado persistente del mundo.

const PLAIN: Array[StringName] = [&"region", &"yaw", &"hour", &"day", &"weather", &"flags", &"opened",
	&"killed_unique", &"shrines", &"pois", &"shortcuts", &"merchant_day", &"expedition", &"max_depth"]

var region: StringName = &"valle"
var position: Vector3
var yaw: float = 0.0
var _hour := 9.0
var _day := 1
func _shared() -> bool:
	return is_instance_valid(Coop) and Coop.story and self==GameSession.world and Coop.story.under_host_sky()
## De visita, la hora y el clima son los del anfitrión.
func hosted_sky() -> bool:
	return _shared()

var hour: float:
	get:
		return float(Coop.story.environment.get("hour",_hour)) if _shared() else _hour
	set(value):
		if not _shared():
			_hour = value
var day: int:
	get:
		return int(Coop.story.environment.get("day",_day)) if _shared() else _day
	set(value):
		if not _shared():
			_day = value
# Guardar el pronóstico aunque se juegue con cielo despejado.
var forecast: StringName = &"despejado"
var weather: StringName:
	get:
		if _shared():
			return StringName(Coop.story.environment.get("weather","despejado"))
		return forecast if SettingsService.get_value(&"video", &"dynamic_weather") else &"despejado"
	set(value):
		if not _shared(): # el clima del anfitrión no queda en la partida del invitado
			forecast = value

## El pronóstico que tiene que mostrar el cielo: el del anfitrión estando de visita.
func sky_forecast() -> StringName:
	return weather if _shared() else forecast
var flags: Dictionary = {}
var opened: Dictionary = {}
var killed_unique: Dictionary = {}
var shrines: Dictionary = {}
var pois: Dictionary = {}
var shortcuts: Dictionary = {}
var merchant_day: Dictionary = {}
var expedition: Dictionary = {&"active": false, &"seed": 0, &"stratum": 0, &"depth": 0, &"modifiers": [], &"started": 0}
var max_depth: int = 0

const Survey := preload("res://src/core/state/exploration.gd")
var surface_map := Survey.new()
var sky_map := Survey.new()


func atlas(aloft: bool) -> Survey:
	return sky_map if aloft else surface_map


func to_dict() -> Dictionary:
	var d := {}
	for p in PLAIN:
		d[String(p)] = JsonUtil.to_json(forecast if p == &"weather" else get(p))
	d["hour"] = _hour
	d["day"] = _day
	d["position"] = JsonUtil.to_json(position)
	if not surface_map.bits.is_empty() or not sky_map.bits.is_empty():
		d["exploration_v1"] = [surface_map.encode(), sky_map.encode()]
	return d

static func from_dict(d: Dictionary) -> WorldState:
	var w := WorldState.new()
	for p in PLAIN:
		var key := String(p)
		if not d.has(key) or d[key] == null:
			continue
		var cur: Variant = w.get(p)
		match typeof(cur):
			TYPE_DICTIONARY:
				(cur as Dictionary).merge(JsonUtil.from_json(d[key]), true)
			TYPE_INT:
				w.set(p, int(d[key]))
			TYPE_FLOAT:
				w.set(p, float(d[key]))
			TYPE_STRING_NAME:
				w.set(p, StringName(d[key]))
	w.position = JsonUtil.vec3(d.get("position"))
	var maps: Variant = d.get("exploration_v1")
	if maps is Array and maps.size() == 2:
		w.surface_map.restore(maps[0])
		w.sky_map.restore(maps[1])
	if w.expedition.has(&"modifiers"):
		w.expedition[&"modifiers"] = (w.expedition[&"modifiers"] as Array).map(func(m: Variant) -> StringName: return StringName(m))
	return w
