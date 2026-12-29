class_name CityLife
extends Node3D
## La gente de la ciudad: paseantes que van y vienen, entran a comprar y salen, y corrillos charlando.
## Los puntos son hijos Marker3D (poi_comercios.gd): paseo_*, corrillo_*, y por local puerta_<id> y cliente_<id>.

const WALKERS := 30
const NIGHT := 9 ## los que quedan de noche
const NEARBY := 50.0 ## hasta dónde va cada uno en una caminata
const AWAKE := 75.0 ## más lejos no se animan
const HOME := 190.0 ## más lejos de la plaza que esto, la ciudad duerme
const GOSSIP: Array[String] = [
	"—Dicen que el Pozo se tragó otra cuerda. —¿Y quién estaba atado?",
	"—Subió la harina. —Subió todo. —El Pozo baja, para compensar.",
	"—Medina te arregla una coraza en un día. —Y te la cobra en dos.",
	"—¿Lo viste al del grifo? —Lo vi. Mi sombrero también lo vio.",
	"—La Orden dice una cosa, el Círculo la otra. —Y la Liga te vende las dos.",
	"—Casilda jura que la poción es de frutilla. —Será de frutilla de pantano.",
	"—Anoche no se apagó el faro. —Por primera vez en años, dormí.",
	"—Afuera de la muralla hay cosas. —Por eso vivo adentro.",
	"—Me corté el pelo en lo de Narciso. —Se nota. —¿Para bien? —Se nota.",
	"—El Fundidor busca aprendiz. —El último todavía busca las cejas.",
	"—Cerraron el paso del este. —Lo abrieron. —Entonces lo cerraron mal.",
	"—Prudencio contó mis monedas tres veces. —¿Faltaba? —Sobraba. Se la quedó.",
]

var _strolls: Array[Vector3] = []
var _shops: Array[Dictionary] = [] ## {puerta, cliente, id}
var _walkers: Array[Passerby] = []
var _groups: Array[Dictionary] = [] ## {center, people, turn, left, chat}
var _queue: Array[Callable] = []
var _rng := RandomNumberGenerator.new()
var _seen: Dictionary = {}
var _taken: Dictionary = {} ## local -> Passerby
var _tick := 0.0
var _on := false

func _ready() -> void:
	_rng.randomize()
	var doors := {}
	for m: Node in get_children():
		var at := (m as Node3D).global_position
		var n := String(m.name)
		if n.begins_with("paseo_"):
			_strolls.append(at)
		elif n.begins_with("puerta_"):
			doors[n.trim_prefix("puerta_")] = at
	for m: Node in get_children():
		var id := String(m.name).trim_prefix("cliente_")
		if String(m.name).begins_with("cliente_") and doors.has(id):
			_shops.append({"id": id, "puerta": doors[id], "cliente": (m as Node3D).global_position, "mira": (m as Node3D).global_transform * Vector3(0, 0, -2)})
	for m: Node in get_children():
		if String(m.name).begins_with("corrillo_"):
			_queue.append(_gather.bind((m as Node3D).global_position, 2 + _groups.size() % 3))
			_groups.append({})
	_groups.clear()
	for i in WALKERS:
		_queue.append(_arrive.bind(i))

func _process(delta: float) -> void:
	var p := GameSession.player as Node3D
	var on := is_instance_valid(p) and p.global_position.distance_to(global_position) < HOME
	if on != _on:
		_on = on
		visible = on
		for w in _walkers:
			w.freeze(not on)
	if not on:
		return
	if not _queue.is_empty(): # de a uno por cuadro: que llegar a la ciudad no trabe
		if NavigationServer3D.map_get_iteration_id(get_world_3d().navigation_map) > 0 and _ground(_strolls[0]).distance_to(_strolls[0]) < 3.0:
			(_queue.pop_front() as Callable).call()
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	var night := GameSession.world.hour >= 22.0 or GameSession.world.hour < 6.0
	for i in _walkers.size():
		var w := _walkers[i]
		var far := w.global_position.distance_to(p.global_position)
		w.visible = w.has_meta(&"patrulla") or not (night and i >= NIGHT and far > 30.0)
		w.freeze(not w.visible or far > AWAKE * 1.6)
		if not w.is_physics_processing():
			continue
		if w.arrived() and w.busy <= 0.0:
			_next(w)
	_chat(0.25, p)

## Alguien distinto de todos los que ya andan por ahí, y ninguno con una de las caras del jugador.
func _person() -> Passerby:
	var faces := Rostro.CARAS.keys().filter(func(id: StringName) -> bool: return id not in Rostro.DEL_JUGADOR)
	var body: StringName = Passerby.BODIES.keys()[_rng.randi() % Passerby.BODIES.size()]
	var woman: bool = Passerby.BODIES[body]
	var mine := faces.filter(func(id: StringName) -> bool: return Rostro.CARAS[id][1] == woman)
	var look := {}
	for i in 12:
		var old := false
		look = {&"cara": mine[_rng.randi() % mine.size()], &"sombrero": _rng.randf() < 0.45, &"canas": 0.0}
		old = look[&"cara"] in [&"osvaldo", &"ceferino", &"eufemia"]
		var hair: Array = [&"pelo_melena", &"pelo_largo", &"pelo_coleta", &"pelo_rodete", &"pelo_trenza", &"pelo_corona", &"pelo_corto"] if woman \
			else [&"pelo_corto", &"pelo_rapado", &"pelo_lado", &"pelo_atras", &"pelo_costados", &"pelo_rulos", &"pelo_coleta"]
		look[&"pelo"] = hair[_rng.randi() % hair.size()]
		look[&"barba"] = &"" if woman or _rng.randf() < 0.4 else Rostro.BARBAS.keys()[1 + _rng.randi() % 4]
		var hues: Array = [&"gris", &"blanco", &"ceniza"] if old else [&"negro", &"castano_oscuro", &"castano", &"caoba", &"miel", &"rubio", &"pelirrojo"]
		if look[&"cara"] in [&"kofi", &"amina", &"wen", &"mei", &"tupac", &"juana"]:
			hues = [&"negro", &"castano_oscuro"]
		look[&"color"] = hues[_rng.randi() % hues.size()]
		var key := "%s/%s/%s" % [look[&"cara"], look[&"pelo"], look[&"color"]]
		if not _seen.has(key):
			_seen[key] = true
			break
	var w := Passerby.new(body, look, _rng.randi() % Passerby.DYES.size())
	w.pace = _rng.randf_range(1.1, 1.5) if not look[&"cara"] in [&"ceferino", &"eufemia"] else 0.95
	w.add_to_group(&"paseantes")
	return w

func _ground(at: Vector3) -> Vector3:
	return NavTiles.closest(get_world_3d().navigation_map, at)

func _wall_route(i: int) -> PackedVector3Array:
	var route := PackedVector3Array()
	var walls := World.current.level_root.find_child("MurallasAgujas", true, false) as Node3D if is_instance_valid(World.current) and World.current.level_root else null
	if not walls:
		return route
	var space := get_world_3d().direct_space_state
	for step in 11:
		var pos := walls.to_global(Vector3((15.0 + step) * (-1 if i == 0 else 1), 0, -104.32))
		var ray := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 14, pos + Vector3.UP * 7, 1)
		var hit := space.intersect_ray(ray)
		if hit.is_empty() or hit.normal.y < 0.9 or (not route.is_empty() and absf(route[-1].y - hit.position.y) > 0.3):
			return PackedVector3Array()
		route.append(hit.position)
	return route

func _arrive(i: int) -> void:
	var w := Passerby.new(&"guardia", {&"cara": &"osvaldo"}, 0) if i < 3 else _person()
	if i < 3:
		w.set_meta(&"patrulla", i)
	add_child(w)
	var spot := _ground(_strolls[i % _strolls.size()])
	var beside := _ground(spot + Vector3(_rng.randf_range(-2, 2), 0, _rng.randf_range(-2, 2)))
	var way := NavigationServer3D.map_get_path(get_world_3d().navigation_map, spot, beside, true, NavTiles.layers(spot, beside))
	# al lado, pero nunca del otro lado de una pared: ahí adentro no hay salida
	w.global_position = beside if not way.is_empty() and way[-1].distance_to(beside) < 0.5 else spot
	if i in [0,1]:
		var route := _wall_route(i)
		if not route.is_empty():
			w.global_position = route[0]
			w.set_meta(&"muralla", route)
	w.rest(_rng.randf_range(0.0, 3.0), &"idle", Vector3.INF)
	_walkers.append(w)

func _next(w: Passerby) -> void:
	if w.has_meta(&"muralla"):
		var route: PackedVector3Array = w.get_meta(&"muralla")
		w.go(route.duplicate())
		route.reverse()
		w.set_meta(&"muralla", route)
		w.rest(3.0, &"idle", Vector3.INF)
		return
	if w.has_meta(&"local"): # ya miró: sale a la calle y sigue
		var id: String = w.get_meta(&"local")
		w.remove_meta(&"local")
		_taken.erase(id)
	# De esquina en esquina: cruzar la ciudad entera de un tirón pasa el tope de polígonos de la búsqueda de camino.
	var here := w.global_position
	var free := _shops.filter(func(s: Dictionary) -> bool: return not _taken.has(s.id) and (s.cliente as Vector3).distance_to(here) < NEARBY)
	var rain := GameSession.world.weather in [&"lluvia", &"tormenta", &"nieve",&"ventisca"]
	var hour := GameSession.world.hour
	var market := (hour>=8 and hour<12) or (hour>=16 and hour<20)
	if w.has_meta(&"patrulla"):
		var cursor := int(w.get_meta(&"patrulla"))
		for step in range(1, _strolls.size()):
			var index := (cursor + step) % _strolls.size()
			var distance := here.distance_to(_strolls[index])
			if distance > 6 and distance < NEARBY and _send(w, _strolls[index]):
				w.set_meta(&"patrulla", index)
				w.rest(3.0, &"idle", Vector3.INF)
				return
	elif (rain or _rng.randf() < (0.78 if market else 0.18)) and not free.is_empty():
		var s: Dictionary = free[_rng.randi() % free.size()]
		if _send(w, s.cliente):
			_taken[s.id] = w
			w.set_meta(&"local", s.id)
			w.rest(45.0 if rain else _rng.randf_range(9.0, 22.0), &"talk" if _rng.randf() < 0.6 else &"idle", s.mira)
			return
	var around := _strolls.filter(func(at: Vector3) -> bool: return at.distance_to(here) > 8.0 and at.distance_to(here) < NEARBY)
	for k in mini(6, around.size()):
		var to: Vector3 = around.pop_at(_rng.randi() % around.size())
		if _send(w, to + Vector3(_rng.randf_range(-1.5, 1.5), 0, _rng.randf_range(-1.5, 1.5))):
			w.rest(_rng.randf_range(1.0, 7.0), &"idle", Vector3.INF)
			return
	w.busy = 2.0

func _send(w: Passerby, to: Vector3) -> bool:
	var goal := _ground(to)
	var way := NavigationServer3D.map_get_path(get_world_3d().navigation_map, w.global_position, goal, true, NavTiles.layers(w.global_position, goal))
	if way.is_empty() or way[-1].distance_to(goal) > 1.0 or goal.distance_to(to) > 2.5:
		return false
	w.go(way)
	return true

## Un corrillo: dos a cuatro personas en ronda; habla uno por vez y los demás escuchan.
func _gather(center: Vector3, count: int) -> void:
	var at := _ground(center)
	var people: Array[Passerby] = []
	var start := _rng.randf() * TAU
	for i in count:
		var w := _person()
		add_child(w)
		var r := 0.87 if count == 2 else 1.08
		w.global_position = _ground(at + Vector3(sin(start + TAU * i / count), 0, cos(start + TAU * i / count)) * r)
		w.rest(INF, &"idle", at)
		people.append(w)
		_walkers.push_front(w) # de noche los corrillos quedan
	_groups.append({"center": at, "people": people, "turn": 0, "left": 0.0, "chat": _rng.randf_range(2.0, 12.0)})

func _chat(delta: float, p: Node3D) -> void:
	for g in _groups:
		g.left -= delta
		if g.left <= 0.0:
			g.left = _rng.randf_range(2.5, 5.0)
			g.turn = (int(g.turn) + 1 + _rng.randi() % maxi(1, (g.people as Array).size() - 1)) % (g.people as Array).size()
			for i in (g.people as Array).size():
				var w: Passerby = g.people[i]
				w.resting = &"talk" if i == int(g.turn) else &"idle"
				w.look_at_point = g.center if i == int(g.turn) else (g.people[g.turn] as Node3D).global_position
		g.chat -= delta
		if g.chat <= 0.0 and p.global_position.distance_to(g.center) < 5.0 and not UiManager.is_open() and not GameSession.in_combat:
			g.chat = 40.0
			var line := GOSSIP[_rng.randi() % GOSSIP.size()]
			if Market.percent(&"consumible") != 0 and _rng.randf() < 0.5:
				line = "-¿Viste los precios? -%s" % Market.says()
			elif _rng.randf() < 0.25:
				line = "-Dicen que la Orden y el Círculo están %s. -Yo, adentro y callado." % Factions.word(Factions.relation("Orden", "Círculo"))
			if _rng.randf() < 0.4:
				if GameSession.world.weather in [&"tormenta",&"lluvia"]:
					line = "-Se viene otro chaparrón. -Bajo el toldo de Casilda entramos los dos."
				elif Lantern.is_night(GameSession.world.hour):
					line = "-¿Oíste voces en la arboleda? -Las oí. No les contestes."
				elif GameSession.world.hour < 10:
					line = "-Recién abren los puestos. -Vamos antes de que se llene la calle."
			EventBus.subtitle.emit("",line,4.5)
