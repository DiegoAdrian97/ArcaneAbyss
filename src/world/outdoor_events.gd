extends Node3D
## El continente es dueño de los efectos y los retira al entrar en una mazmorra.
var eclipse_pack: Array[Enemy] = []
var eclipse_day := -1

func _eclipse_pack(p: Player, land: Region) -> void:
	var w := GameSession.world
	if w.day % 7 != 0 or absf(w.hour - 12.0) >= 0.85:
		for actor in eclipse_pack:
			if is_instance_valid(actor):
				actor.queue_free()
		eclipse_pack.clear()
		return
	if eclipse_day == w.day:
		return
	var at := p.global_position
	if at.y > World.ground_y(at) + 4.0 or Town.holds(at) or not QuestService.tutorial_done():
		return
	eclipse_day = w.day
	for i in 2:
		var pos := at + Vector3(18 if i==0 else -18,0,14)
		pos.y = World.ground_y(pos) + 0.2
		if pos.is_finite() and land.contains(pos.x,pos.z) and not Town.holds(pos):
			eclipse_pack.append(EnemyFactory.spawn(&"umbra_eclipse" if i==0 else &"devoraluz",GameSession.character.level,pos,{"parent":self}))

var last := Vector3.INF
var foot := 1
var tracks: Array[Node3D] = []
var fires: Array[Node3D] = []
var timer := 0.0
var event_wait := 25.0
var titan: Boss
var sites: Array[Node3D] = []
var raiders: Array[Enemy] = []
var current_region := &""
var dark := false
var whispering := false
var echo_at := 0.0
var ambience: AudioStreamPlayer3D
var rng := RandomNumberGenerator.new()
var fire_cd := 0.0
var weather_slot := -1
var _weather_zone := &""
const FORECAST := [
	[&"despejado", &"lluvia", &"despejado", &"tormenta", &"niebla"],
	[&"despejado", &"despejado", &"tormenta", &"despejado", &"despejado"],
	[&"niebla", &"lluvia", &"despejado", &"niebla", &"tormenta"],
	[&"nieve", &"despejado", &"niebla", &"nieve", &"despejado"]
]

## Lo que en el valle es lluvia, en otra zona cae distinto.
const LOCAL := {
	&"cordillera": {&"tormenta": &"ventisca", &"lluvia": &"nieve"}, &"cumbres_eternas": {&"tormenta": &"ventisca", &"lluvia": &"nieve"},
	&"desierto_cristal": {&"tormenta": &"ceniza", &"lluvia": &"despejado", &"nieve": &"despejado"},
	&"calcinadas": {&"tormenta": &"ceniza", &"lluvia": &"ceniza", &"nieve": &"ceniza"},
	&"dimension_vacio": {&"tormenta": &"ceniza", &"lluvia": &"niebla", &"nieve": &"niebla"},
	&"archipielago": {&"tormenta": &"lluvia", &"nieve": &"despejado"}, &"sumergido": {&"nieve": &"lluvia"}, &"pantano_almas": {&"nieve": &"niebla"},
}

func _seasonal_weather(land: Region) -> void:
	var w := GameSession.world
	var slot := w.day * 4 + floori(w.hour / 6.0)
	if slot == weather_slot and _weather_zone == w.region:
		return
	weather_slot = slot
	_weather_zone = w.region
	if land.clima != &"" or land.region_id == &"abismo":
		return
	var season := floori((w.day - 1) / 7.0) % 4
	var weather: StringName = FORECAST[season][slot % 5]
	weather = (LOCAL.get(GameSession.world.region, {}) as Dictionary).get(weather, weather)
	if weather != w.forecast:
		w.weather = weather
		EventBus.weather_changed.emit(w.weather)

func _ready() -> void:
	rng.randomize()
	EventBus.actor_damaged.connect(_ignite)
	EventBus.player_died.connect(_on_player_died)

func _ignite(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	if fire_cd > 0 or fires.size() >= 5 or result.final <= 0 or hit.element != &"fuego" or not hit.spell or hit.tags.has(&"dot"):
		return
	if GameSession.world.weather in [&"tormenta", &"lluvia"] or not is_instance_valid(target.body()):
		return
	var pos := target.world_position()
	var region := World.current.level_root as Region
	if not region or not region.contains(pos.x, pos.z) or region.surface_at(pos.x, pos.z) != &"tierra" or Town.holds(pos):
		return
	pos.y = region.height_at(pos.x, pos.z)
	if absf(pos.y - target.world_position().y) > 2.0:
		return
	fire_cd = 1.0
	get_tree().call_group(&"impact_response", &"singe", pos, 1.4)
	var patch := Node3D.new()
	add_child(patch)
	patch.global_position = pos
	fires.append(patch)
	var flame := CPUParticles3D.new()
	flame.amount = 26
	flame.lifetime = 0.75
	flame.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flame.emission_box_extents = Vector3(0.8,0.03,0.8)
	flame.direction = Vector3.UP
	flame.gravity = Vector3(0.35,1.8,0)
	flame.initial_velocity_min = 0.4
	flame.initial_velocity_max = 1.2
	var mesh := SphereMesh.new()
	mesh.radius = 0.075
	mesh.height = 0.23
	mesh.radial_segments = 6
	mesh.rings = 3
	mesh.material = EnemyFx.glow_material(Color("ff761e"), 3.0, 0.86)
	flame.mesh = mesh
	patch.add_child(flame)
	patch.add_child(Props.light(Color("fe781b"), 1.4, 3, Vector3.UP * 0.35))
	if fires.size() == 1:
		AudioService.loop(&"fuego", patch)
	var tw := patch.create_tween()
	tw.tween_interval(4.0)
	tw.tween_callback(func() -> void: flame.emitting = false)
	tw.tween_interval(0.8)
	tw.tween_callback(func() -> void:
		fires.erase(patch)
		patch.queue_free())

var _since := 0.0

func _exit_tree() -> void:
	Jobs.live = null

func _physics_process(delta: float) -> void:
	_since += delta
	timer -= delta
	fire_cd -= delta
	event_wait -= delta
	if timer > 0.0 or not is_instance_valid(World.current):
		return
	timer = 0.12
	_since = minf(_since, 0.3)
	var p := World.current.player
	var land := World.current.level_root as Region
	if is_instance_valid(p) and land:
		_eclipse_pack(p,land)
	if not land or not is_instance_valid(p) or p.dead:
		if stage:
			_stop_job()
		return
	var at := p.global_position
	if not land.contains(at.x, at.z):
		return
	var w := GameSession.world
	var hand := land if not land is Sector else null # lo que está escrito para una zona a mano
	if hand:
		_contract(hand, p, _since)
	elif is_instance_valid(stage):
		_stop_job()
	_since = 0.0
	_seasonal_weather(land)
	if hand and QuestService.tutorial_done():
		_woods(land,p)
		_hunt(land,p)
	if current_region != w.region or dark != Lantern.is_night(w.hour):
		dark = Lantern.is_night(w.hour)
		current_region = w.region
		if is_instance_valid(ambience):
			ambience.queue_free()
		var sound: StringName = {&"marjal": &"pantano", &"cordillera": &"montana", &"ciudad": &"ciudad", &"abismo": &"abismo", &"pantano_almas": &"pantano", &"sumergido": &"pantano",
			&"cumbres_eternas": &"montana", &"archipielago": &"montana", &"desierto_cristal": &"montana", &"calcinadas": &"abismo", &"dimension_vacio": &"abismo"}.get(current_region, &"bosque_noche" if Lantern.is_night(w.hour) else &"bosque_dia")
		ambience = AudioService.loop(sound, self) as AudioStreamPlayer3D
		if ambience:
			ambience.volume_db = -12.0
	if ambience:
		ambience.global_position = at.snapped(Vector3(32, 1, 32)) + Vector3(5, 4, 7)
	if not p.is_on_floor() or absf(at.y - land.height_at(at.x, at.z)) > 0.32:
		return
	if at.distance_squared_to(last) > 0.64:
		last = at
		_track(land, p)
	if whispering or is_instance_valid(Jobs.live) or event_wait > 0 or Town.holds(at) or GameSession.in_combat or w.day < 1 or GameSession.character.level < 4:
		return
	event_wait = 35
	var eclipse := w.day % 7 == 0 and absf(w.hour - 12.0) < 0.85
	var cycle := w.day * 3 + floori(w.hour / 8.0)
	var is_boss := eclipse or (w.hour >= 18 and GameSession.character.level >= 10)
	var key := &"eclipse_cycle" if eclipse else (&"world_boss_cycle" if is_boss else &"outdoor_cycle")
	if int(w.flags.get(key, -1)) == cycle:
		return
	if is_instance_valid(titan) and not titan.fighting and titan.global_position.distance_to(at) > 150.0:
		titan.queue_free()
		titan = null
	for i in range(raiders.size() - 1, -1, -1):
		if not is_instance_valid(raiders[i]):
			raiders.remove_at(i)
		elif raiders[i].global_position.distance_to(at) > 130.0:
			raiders[i].queue_free()
			raiders.remove_at(i)
	if is_boss and is_instance_valid(titan) and not titan.is_dead():
		return
	for i in 12:
		var direction := Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU)
		var center := at + direction * (34.0 if is_boss else 24.0)
		if not _clear(land, center, 10.0 if is_boss else 4.0):
			continue
		center.y = land.height_at(center.x, center.z)
		if is_boss:
			titan = EnemyFactory.spawn(&"devorador_estrellas" if eclipse else &"coloso_lunar", GameSession.character.level, center, {"parent":self, "arena_radius":13.0}) as Boss
			if not titan:
				return
			Market.invasion()
			EventBus.subtitle.emit("Jefe mundial", "%s · a 34 m hacia el %s" % [titan.display_name, _bearing(direction)], 7.0)
		elif cycle % 2:
			_ruin(center, cycle)
			EventBus.subtitle.emit("Exploración", "Piedras antiguas al %s, a 24 m." % _bearing(direction), 5.0)
		else:
			for j in 2:
				var spot := EnemyFx.ground_point(get_world_3d(), center + Vector3.RIGHT * j * 2.0)
				var pair: Array = {
					&"desierto_cristal": [&"escarabajo_vidrio", &"bandolero"], &"cumbres_eternas": [&"quebrantahielo", &"acechador_hielo"],
					&"pantano_almas": [&"anima_lodo", &"acechador_pantano"], &"archipielago": [&"velero_nubes", &"espectro"],
					&"calcinadas": [&"sabueso_magma", &"toro_ceniza"], &"sumergido": [&"oraculo_arrecife", &"esbirro_oseo_pantano"],
					&"dimension_vacio": [&"fractura_viva", &"acechador_vacio"],
					&"ciudad": [&"alabardero_laton", &"bobinador"],
					&"marjal": [&"acechador_pantano", &"esbirro_oseo_pantano"],
					&"cordillera": [&"acechador_hielo", &"hechicero_hielo"],
					&"abismo": [&"espectro_vacio", &"acechador_vacio"]
				}.get(w.region, [&"bandolero", &"bandolera"])
				var hunter := EnemyFactory.spawn(pair[j], GameSession.character.level, spot, {"parent": self, "elite": j == 0})
				if hunter:
					raiders.append(hunter)
					hunter.engage(GameSession.player_combatant())
			EventBus.toast.emit("¡Emboscada desde el %s!" % _bearing(direction), &"mal")
		w.flags[key] = cycle
		return

var stage: Mission
var job := -1

const SCENES := {
	"case": preload("res://src/world/events/case_file.gd"), "waves": preload("res://src/world/events/waves.gd"),
	"escort": preload("res://src/world/events/escort.gd"), "chase": preload("res://src/world/events/chase.gd"),
	"hunt": preload("res://src/world/events/hunt.gd"), "city": preload("res://src/world/events/lost_city.gd"),
	"master": preload("res://src/world/events/master.gd"),
}
const NEAR_SITE := 130.0 ## la escena se arma al acercarte
const FAR_SITE := 190.0
var city: Mission ## la ciudad sepultada queda en el mapa una vez descubierta

func _stop_job() -> void:
	if is_instance_valid(stage) and stage != city:
		stage.queue_free()
	stage = null
	Jobs.live = null

func _make(kind: String, land: Region) -> Mission:
	var m := (SCENES[kind] as GDScript).new() as Mission
	m.land = land
	add_child(m)
	return m

func _contract(land: Region, p: Player, delta: float) -> void:
	var selected := -1 if Jobs.blocked() else Jobs.current()
	if selected != job:
		_stop_job()
		job = selected
	Jobs.beacon = Vector3.INF
	_lost_city(land, p)
	if job < 0 or Jobs.LIST[job].kind == "":
		return
	var kind: String = Jobs.LIST[job].kind
	if land.region_id != &"valle":
		_stop_job()
		return
	if not is_instance_valid(stage):
		var probe := (SCENES[kind] as GDScript).new() as Mission
		probe.land = land
		var at := probe.ground(probe.site())
		probe.free()
		if kind == "escort": # la caravana puede estar lejos del inicio
			var here: Array = (SCENES.escort as GDScript).call(&"along", float(Jobs.state().get(&"dist", 0)))
			at = Vector3(land.position.x + here[0].x, at.y, land.position.z + here[0].y)
		var gap := Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length()
		if gap > NEAR_SITE:
			Jobs.live = null
			Jobs.beacon = at
			return
		if kind == "city" and is_instance_valid(city):
			stage = city
		else:
			stage = _make(kind, land)
			stage.build()
			if kind == "city":
				city = stage
	Jobs.live = stage
	# Lejos de todo, la escena se guarda: el avance queda anotado y se rearma al volver.
	if p.global_position.distance_to(stage.target) > FAR_SITE and kind != "chase" and stage.target != Vector3.ZERO:
		_stop_job()
		return
	stage.tick(delta, p)

func _lost_city(land: Region, p: Player) -> void:
	if is_instance_valid(city) or land.region_id != &"valle" or job == 7 or not GameSession.flag(&"hecho_7", false):
		return
	var at := Vector2(p.global_position.x - land.position.x, p.global_position.z - land.position.z)
	if at.distance_to(Vector2(-306, 20)) < NEAR_SITE:
		city = _make("city", land)
		city.build()

## Morir corta el intento: lo que se persigue o se escolta vuelve a empezar, el resto retoma donde quedó.
func _on_player_died() -> void:
	if not is_instance_valid(stage):
		return
	if job in [3, 4]:
		GameSession.world.flags.erase(&"encargo_est")
	elif job in [2, 9, 10, 11]:
		var d := Jobs.state()
		d[&"wave"] = 0
		d[&"cleared"] = 0
		d[&"hp"] = 100
		d[&"time"] = 0
	_stop_job()

func _bearing(dir: Vector3) -> String:
	if absf(dir.x) > absf(dir.z):
		return "este" if dir.x > 0 else "oeste"
	return "sur" if dir.z > 0 else "norte"

func _clear(land: Region, center: Vector3, radius: float) -> bool:
	if not land.contains(center.x, center.z) or Town.holds(center):
		return false
	var h := land.height_at(center.x, center.z)
	for i in 8:
		var q := center + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 8) * radius
		if not land.contains(q.x,q.z) or absf(land.height_at(q.x,q.z) - h) > 1.0 or land.surface_at(q.x,q.z) == &"agua":
			return false
	var shape := CylinderShape3D.new()
	shape.height = 4
	shape.radius = radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	query.transform.origin = Vector3(center.x,h + 2.65,center.z)
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func _ruin(at: Vector3, cycle: int) -> void:
	var site := Node3D.new()
	add_child(site)
	site.global_position = at
	sites.append(site)
	if sites.size() > 4 and sites[0].global_position.distance_to(at) > 55:
		sites.pop_front().queue_free()
	var cave := cycle % 4 == 3
	for i in 6:
		var size := Vector3(1.4 if cave else 0.75, 4.0 if cave or i in [2,3] else rng.randf_range(2.5,4.0), 1.52 if cave else 0.85)
		var anchor := Vector3(2 if i % 2 else -2, size.y * 0.5 - 0.7, floori(i / 2.0) * 1.5 - 1.5)
		_stone(site, anchor, size)
	_stone(site, Vector3(0, 3.45 if cave else 3.35,0), Vector3(5.6,0.7,4.8 if cave else 0.92))
	if cave:
		_stone(site, Vector3(0,1.3,-2.3), Vector3(5,4,1))
	var chest := Chest.new()
	chest.uid = StringName("errante_%d" % cycle)
	chest.tier = "oculto"
	chest.level = GameSession.character.level
	chest.hidden = cave
	site.add_child(chest)
	if cave:
		var wall := SecretWall.new()
		wall.uid = StringName("gruta_%d" % cycle)
		wall.size = Vector3(3.1, 3.5, 0.35)
		wall.position = Vector3(0, -0.2, 2.2)
		site.add_child(wall)
		wall.reveals = [wall.get_path_to(chest)]
	site.add_child(Props.light(Color("97d2ff"), 1.4, 4.0, Vector3.UP * 1.8))
	AudioService.loop(&"caverna" if cave else &"viento", site)

func _stone(site: Node3D, pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	var asset := "columna_a" if size.x < 1.0 else ("roca_b" if size.z > 1.0 else "muro_a")
	var art := Props.model("res://assets/models/" + ("nat/" if asset == "roca_b" else "env/ruinas/") + asset + ".glb", size, Color("645e61"))
	body.add_child(art)
	var bounds := AABB()
	for part: MeshInstance3D in art.find_children("*", "MeshInstance3D", true, false):
		if not part.visible:
			continue
		var xf := part.transform
		var parent := part.get_parent() as Node3D
		while parent != body and parent != null:
			xf = parent.transform * xf
			parent = parent.get_parent() as Node3D
		var box := xf * part.get_aabb()
		bounds = box if not bounds.has_volume() else bounds.merge(box)
	if bounds.has_volume():
		var factor := size / bounds.size
		art.transform = Transform3D(Basis.from_scale(factor), -bounds.get_center() * factor) * art.transform
	body.position = pos
	site.add_child(body)

func _track(land: Region, p: Player) -> void:
	var at := p.global_position
	var surface := land.surface_at(at.x, at.z)
	var snow := surface == &"nieve"
	var mud := land.region_id == &"marjal" or GameSession.world.weather in [&"tormenta", &"lluvia"]
	if not snow and (surface != &"tierra" or (not mud and land.region_id != &"valle")):
		return
	foot = -foot
	var pos := at + p.global_basis.x * 0.12 * foot
	pos.y = land.height_at(pos.x, pos.z) + 0.014
	var mark := Node3D.new()
	var color := Color("a8bfce") if snow else (Color("412f24") if mud else Color("92765a"))
	mark.add_child(Props.box(Vector3(0.108,0.012,0.145),color,Vector3(0,0,-0.05)))
	mark.add_child(Props.box(Vector3(0.086,0.012,0.074),color,Vector3(0,0,0.089)))
	add_child(mark)
	mark.global_position = pos
	var ahead := p.velocity.slide(Vector3.UP).normalized()
	if ahead.is_zero_approx():
		ahead = -p.global_basis.z
	mark.global_basis = Basis(Quaternion(Vector3.UP, land.normal_at(pos.x,pos.z).normalized())) * Basis.looking_at(ahead)
	mark.rotate_object_local(Vector3.UP,-foot*0.08)
	tracks.append(mark)
	if tracks.size() > 24:
		tracks.pop_front().queue_free()
	var tw := mark.create_tween()
	tw.tween_interval(20 if snow else (14 if mud else 8))
	tw.tween_property(mark, "scale", Vector3.ONE * 0.01, 2)
	tw.tween_callback(func() -> void:
		tracks.erase(mark)
		mark.queue_free())

const WHISPERS := Vector2(-136,-196)
const VOICES := ["No sigas la luz si no proyecta sombra.", "Yo también vine por las ofrendas.", "Contá los pasos. Hay uno de más."]
var night_guest: Enemy
var motes: GPUParticles3D

func _woods(land: Region,p: Player) -> void:
	var at := p.global_position
	var local := at-land.global_position
	var inside := land.region_id == &"valle" and Vector2(local.x,local.z).distance_to(WHISPERS) < (102.0 if whispering else 94.0)
	var w := GameSession.world
	var night := Lantern.is_night(w.hour)
	if inside != whispering:
		whispering = inside
		if inside and not is_instance_valid(shrine):
			_place_shrine(land)
		if not inside and is_instance_valid(motes):
			motes.queue_free()
			motes = null
		if inside:
			motes = VfxParticles.add(self,&"motes",&"gravedad",0.9,8.0,1.25,false,at+Vector3.UP,{"local":false})
			EventBus.subtitle.emit("Bosque de los Susurros","La arboleda de las ofrendas · Valle",4.0)
			GameSession.set_flag(&"bosque_susurros",true)
			echo_at = 4.0
	if inside and is_instance_valid(motes):
		motes.global_position = at+Vector3.UP
		motes.emitting = night and absf(at.y-land.height_at(at.x,at.z)) < 5.0
	if is_instance_valid(night_guest) and (not inside or not night) and night_guest.state == &"patrulla":
		night_guest.queue_free()
	if not inside or absf(at.y-land.height_at(at.x,at.z)) > 3.0:
		return
	echo_at -= 0.12
	if echo_at > 0.0 or GameSession.in_combat:
		return
	echo_at = rng.randf_range(13.0,20.0)
	for i in 8:
		var pos := at + Vector3.FORWARD.rotated(Vector3.UP,p.look_yaw+rng.randf_range(-1.15,1.15))*rng.randf_range(10,17)
		if not _clear(land,pos,1.25):
			continue
		pos.y = land.height_at(pos.x,pos.z)
		var day := w.day
		var legend := GameSession.character.level >= 100
		var stamp := &"caza_lunar" if legend else &"vigilia_bosque"
		if night and not is_instance_valid(night_guest) and int(GameSession.flag(stamp,-1)) != day:
			night_guest = EnemyFactory.spawn(&"espectro_nocturno",GameSession.character.level,pos,{"parent":self,"elite":legend,"uid":StringName("susurros_%d"%day)})
			if night_guest:
				night_guest.combatant.died.connect(_moon_reward.bind(stamp,legend),CONNECT_ONE_SHOT)
				if legend:
					night_guest.display_name = "La Voz sin Rostro"
					EventBus.subtitle.emit("Cacería legendaria","Derrotá a la Voz sin Rostro antes de abandonar el bosque.",6.0)
				return
		var ghost := (load("res://assets/models/chars/espectro_velado.tscn") as PackedScene).instantiate() as Node3D
		add_child(ghost)
		ghost.global_position = pos
		ghost.look_at(Vector3(at.x,pos.y,at.z))
		for part in EnemyFx.meshes(ghost):
			part.transparency = 0.52
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		EventBus.subtitle.emit("Susurro",VOICES[rng.randi()%VOICES.size()],3.5)
		var tw := ghost.create_tween()
		tw.tween_property(ghost,"global_position",pos+Vector3.UP*0.6,2.0)
		tw.tween_property(ghost,"scale",Vector3.ONE*0.01,0.55)
		tw.tween_callback(ghost.queue_free)
		return

func _moon_reward(_hit: HitInfo,stamp: StringName,legend: bool) -> void:
	if int(GameSession.flag(stamp,-1)) == GameSession.world.day:
		return
	GameSession.set_flag(stamp,GameSession.world.day)
	if legend:
		GameSession.grant_xp(3500)
		GameSession.add_resource(&"oro",450)
		EventBus.toast.emit("Cacería legendaria · +3500 de renombre y 450 de oro",&"bien")

var quarry: Enemy
var hunt_wait := 0.0

func _hunt(land: Region,p: Player) -> void:
	if is_instance_valid(quarry):
		if quarry.state == &"patrulla" and quarry.global_position.distance_squared_to(p.global_position)>14400.0:
			quarry.queue_free()
		return
	if GameSession.character.level < 100 or is_instance_valid(Jobs.live) or GameSession.in_combat or not p.is_on_floor():
		return
	hunt_wait -= 0.12
	if hunt_wait > 0.0:
		return
	var frost := whispering and not Lantern.is_night(GameSession.world.hour)
	if not frost and land.region_id != &"ciudad":
		return
	hunt_wait = 8.0
	var stamp := &"caza_escarcha" if frost else &"caza_bronce"
	if int(GameSession.flag(stamp,-1)) == GameSession.world.day or Town.holds(p.global_position):
		return
	for i in 12:
		var pos := p.global_position + Vector3.FORWARD.rotated(Vector3.UP,p.look_yaw+i*TAU/12.0)*22.0
		if not _clear(land,pos,1.6):
			continue
		pos.y = land.height_at(pos.x,pos.z)
		quarry = EnemyFactory.spawn(&"acechador_hielo" if frost else &"guardian",100,pos,{
			"parent":self,"elite":true,"uid":StringName("%s_%d"%[stamp,GameSession.world.day]),
			"affixes":[&"glacial",&"veloz"] if frost else [&"tormentoso",&"acorazado"]})
		if quarry:
			quarry.display_name = "Colmillo de Escarcha" if frost else "Custodio de Bronce"
			quarry.combatant.died.connect(_moon_reward.bind(stamp,true),CONNECT_ONE_SHOT)
			EventBus.subtitle.emit("Cacería legendaria",quarry.display_name,6.0)
			event_wait = 45.0
		return

var shrine: Node3D

func _place_shrine(land: Region) -> void:
	var center := land.global_position + Vector3(-178,0,-196)
	for step in 32:
		var at := center + Vector3.RIGHT.rotated(Vector3.UP,step*2.4)*sqrt(float(step))*3.0
		if not _clear(land,at,2.4):
			continue
		at.y = land.height_at(at.x,at.z)
		shrine = Node3D.new()
		land.add_child(shrine)
		shrine.global_position = at
		for side in [-1,1]:
			_stone(shrine,Vector3(side*1.65,1.0,-0.8),Vector3(0.65,3.4,0.85))
		var rune := Inscription.new()
		rune.uid = &"valle/altar_susurros"
		rune.title = "Altar de los Susurros"
		rune.text = "El hielo acecha de día. La Voz camina de noche. A quienes alcancen el nivel 100, el bosque les ofrecerá ambas cacerías. El sello del cofre se abre."
		rune.sets_flag = &"sello_susurros"
		shrine.add_child(rune)
		var chest := Chest.new()
		chest.uid = &"valle/cofre_susurros"
		chest.tier = "oculto"
		chest.level = GameSession.character.level
		chest.key_flag = rune.sets_flag
		chest.position = Vector3(0,land.height_at(at.x,at.z-1.6)-at.y,-1.6)
		shrine.add_child(chest)
		return
