class_name WorldState
extends RefCounted
## Estado persistente del mundo.

const PLAIN: Array[StringName] = [&"region", &"yaw", &"hour", &"day", &"weather", &"flags", &"opened",
	&"killed_unique", &"shrines", &"pois", &"shortcuts", &"merchant_day", &"expedition", &"max_depth"]

var region: StringName = &"valle"
var position: Vector3
var yaw: float = 0.0
var hour: float = 9.0
var day: int = 1
# Guardar el pronóstico aunque se juegue con cielo despejado.
var forecast: StringName = &"despejado"
var weather: StringName:
	get:
		return forecast if SettingsService.get_value(&"video", &"dynamic_weather") else &"despejado"
	set(value):
		forecast = value
var flags: Dictionary = {}
var opened: Dictionary = {}
var killed_unique: Dictionary = {}
var shrines: Dictionary = {}
var pois: Dictionary = {}
var shortcuts: Dictionary = {}
var merchant_day: Dictionary = {}
var expedition: Dictionary = {&"active": false, &"seed": 0, &"stratum": 0, &"depth": 0, &"modifiers": [], &"started": 0}
var max_depth: int = 0

func to_dict() -> Dictionary:
	var d := {}
	for p in PLAIN:
		d[String(p)] = JsonUtil.to_json(forecast if p == &"weather" else get(p))
	d["position"] = JsonUtil.to_json(position)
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
	if w.expedition.has(&"modifiers"):
		w.expedition[&"modifiers"] = (w.expedition[&"modifiers"] as Array).map(func(m: Variant) -> StringName: return StringName(m))
	return w
