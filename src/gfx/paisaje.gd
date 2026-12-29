class_name Paisaje
extends Node3D
## Capas de sonido 3D alrededor del jugador: tres bucles puntuales (copas, insectos, ranas) y
## llamadas sueltas (pájaros, búho, cuervos, campana, gotas). Todo en el bus Mundo.

const TICK := 0.5
const LOOPS: Array[StringName] = [&"paisaje_hojas", &"paisaje_grillos", &"paisaje_cigarras"]

var atmosfera: Atmosphere
var _players: Dictionary[StringName, AudioStreamPlayer3D] = {}
var _wait := 0.0
var _next: Dictionary[StringName, float] = {}
var _rng := RandomNumberGenerator.new()


## Qué suena acá y ahora. {bucle: db} y {llamada: cada cuántos segundos en promedio}.
static func capas(region: StringName, hour: float, weather: StringName, roofed: bool, interior: bool,
		season: int, trees: int, wet: bool, wind: float) -> Dictionary:
	var loops := {}
	var calls := {}
	if interior:
		calls[&"paisaje_gota"] = 3.5
		return {"bucles": loops, "llamadas": calls}
	var rain := weather in [&"lluvia", &"tormenta"]
	var night := hour >= 20.5 or hour < 5.5
	var cold := season == 3 or region == &"cordillera"
	var city := region == &"ciudad"
	var muffle := -12.0 if roofed else 0.0
	if trees > 0:
		loops[&"paisaje_hojas"] = lerpf(-18.0, 0.0, clampf(wind, 0.0, 1.0)) + muffle
	if not rain and not cold and not city:
		if night:
			loops[&"paisaje_grillos"] = -8.0 + muffle
		elif season == 1 and hour > 11.0 and hour < 17.0:
			loops[&"paisaje_cigarras"] = -14.0 + muffle
	if not rain and not roofed:
		if not night and trees > 0:
			calls[&"paisaje_pajaro"] = 3.0 if hour < 9.0 else (5.0 if season != 3 else 14.0)
		if night:
			calls[&"paisaje_buho"] = 17.0
		if region == &"valle" and not night:
			calls[&"paisaje_cuervo"] = 13.0
		if wet and not cold:
			calls[&"paisaje_rana"] = 2.5 if night else 7.0
		if city:
			calls[&"paisaje_campana" if not night else &"paisaje_perro"] = 25.0
			if not night:
				calls[&"paisaje_martillo"] = 11.0
	if roofed and rain:
		calls[&"paisaje_gota"] = 2.0
	return {"bucles": loops, "llamadas": calls}


func _ready() -> void:
	_rng.randomize()
	set_process(DisplayServer.get_name() != "headless")


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = TICK
	var cam := get_viewport().get_camera_3d()
	if cam == null or atmosfera == null:
		return
	var here := cam.global_position
	var trees := _trees_near(here)
	var w := GameSession.world
	var region := atmosfera.region_id
	var wet := region == &"marjal"
	var mix := capas(region, w.hour, atmosfera.clima, atmosfera.roof() > 0.5, atmosfera.region.interior,
		Estacion.de(w.day), trees.size(), wet, atmosfera.region.viento)
	var loops: Dictionary = mix.bucles
	for id: StringName in LOOPS:
		var p: AudioStreamPlayer3D = _players.get(id)
		if not loops.has(id):
			if p:
				p.queue_free()
				_players.erase(id)
			continue
		if p == null:
			p = AudioService.loop(id, self) as AudioStreamPlayer3D
			if p == null:
				continue
			_players[id] = p
			p.global_position = _spot(here, trees, id)
		elif p.global_position.distance_to(here) > 22.0:
			p.global_position = _spot(here, trees, id)
		p.volume_db = loops[id]
	var calls: Dictionary = mix.llamadas
	for id: StringName in calls:
		_next[id] = _next.get(id, _rng.randf_range(0.5, float(calls[id]))) - TICK
		if _next[id] <= 0.0:
			_next[id] = float(calls[id]) * _rng.randf_range(0.5, 1.6)
			AudioService.play(id, _spot(here, trees, id), 0.12, -4.0)


## Las hojas y los pájaros salen de un árbol de verdad; lo demás, de un punto alrededor.
func _spot(here: Vector3, trees: Array[Vector3], id: StringName) -> Vector3:
	if not trees.is_empty() and id in [&"paisaje_hojas", &"paisaje_pajaro", &"paisaje_buho", &"paisaje_cuervo"]:
		return trees[_rng.randi() % trees.size()] + Vector3.UP * 4.0
	var high := 14.0 if id == &"paisaje_campana" else 0.3
	var away := 30.0 if id in [&"paisaje_campana", &"paisaje_perro"] else _rng.randf_range(6.0, 16.0)
	return here + Vector3(away, high - 1.6, 0).rotated(Vector3.UP, _rng.randf() * TAU)


func _trees_near(here: Vector3) -> Array[Vector3]:
	return Vegetation.trees_near(get_tree(), here, 1)
