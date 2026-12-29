extends Node3D
## El continente es dueño de los efectos y los retira al entrar en una mazmorra.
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
const FORECAST := [
	[&"despejado", &"lluvia", &"despejado", &"tormenta", &"niebla"],
	[&"despejado", &"despejado", &"tormenta", &"despejado", &"despejado"],
	[&"niebla", &"lluvia", &"despejado", &"niebla", &"tormenta"],
	[&"nieve", &"despejado", &"niebla", &"nieve", &"despejado"]
]

func _seasonal_weather(land: Region) -> void:
	var w := GameSession.world
	var slot := w.day * 4 + floori(w.hour / 6.0)
	if slot == weather_slot and current_region == land.region_id:
		return
	weather_slot = slot
	if land.clima != &"" or land.region_id == &"abismo":
		return
	var season := floori((w.day - 1) / 7.0) % 4
	var weather: StringName = FORECAST[season][slot % 5]
	if land.region_id == &"cordillera":
		if weather == &"tormenta":
			weather = &"ventisca"
		elif weather == &"lluvia":
			weather = &"nieve"
	if weather != w.forecast:
		w.weather = weather
		EventBus.weather_changed.emit(w.weather)

func _ready() -> void:
	rng.randomize()
	EventBus.actor_damaged.connect(_ignite)
	EventBus.enemy_killed.connect(_credit)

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

func _physics_process(delta: float) -> void:
	timer -= delta
	fire_cd -= delta
	event_wait -= delta
	if timer > 0.0 or not is_instance_valid(World.current):
		return
	timer = 0.12
	var p := World.current.player
	var land := World.current.level_root as Region
	if not land or not is_instance_valid(p) or p.dead:
		if stage:
			_stop_job()
		return
	var at := p.global_position
	if not land.contains(at.x, at.z):
		return
	var w := GameSession.world
	_contract(land, p)
	_seasonal_weather(land)
	_woods(land,p)
	_hunt(land,p)
	if current_region != land.region_id or dark != Lantern.is_night(w.hour):
		dark = Lantern.is_night(w.hour)
		current_region = land.region_id
		if is_instance_valid(ambience):
			ambience.queue_free()
		var sound: StringName = {&"marjal": &"pantano", &"cordillera": &"montana", &"ciudad": &"ciudad", &"abismo": &"abismo"}.get(current_region, &"bosque_noche" if Lantern.is_night(w.hour) else &"bosque_dia")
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
	if whispering or stage or event_wait > 0 or Town.holds(at) or GameSession.in_combat or w.day < 1 or GameSession.character.level < 4:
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
			EventBus.subtitle.emit("Jefe mundial", "%s · a 34 m hacia el %s" % [titan.display_name, _bearing(direction)], 7.0)
		elif cycle % 2:
			_ruin(center, cycle)
			EventBus.subtitle.emit("Exploración", "Piedras antiguas al %s, a 24 m." % _bearing(direction), 5.0)
		else:
			for j in 2:
				var spot := EnemyFx.ground_point(get_world_3d(), center + Vector3.RIGHT * j * 2.0)
				var hunter := EnemyFactory.spawn(&"bandolera" if j else &"bandolero", GameSession.character.level, spot, {"parent": self, "elite": j == 0})
				if hunter:
					raiders.append(hunter)
					hunter.engage(GameSession.player_combatant())
			EventBus.toast.emit("¡Emboscada desde el %s!" % _bearing(direction), &"mal")
		w.flags[key] = cycle
		return

var stage: Node3D
var job := -1
var wave := 0
var alive := {}
var guide: Node3D
var route := Vector3.ZERO
var elapsed_job := 0.0
var hint_cd := 0.0
var progress := 0.0
var integrity := 100.0

func _credit(info: Dictionary) -> void:
	alive.erase(info.get("uid", &""))

func _stop_job() -> void:
	if is_instance_valid(stage):
		stage.queue_free()
	stage = null
	guide = null
	alive.clear()
	wave = 0
	elapsed_job = 0
	progress = 0
	integrity = 100
	hint_cd = 0

func _complete_job() -> void:
	GameSession.set_flag(StringName("hecho_%d" % job), true)
	GameSession.set_flag(StringName("encargo_dia_%d" % job), GameSession.world.day)
	GameSession.set_flag(&"encargo", -1)
	GameSession.add_resource(&"oro", 500 if job == 9 else 100)
	GameSession.grant_xp(5000 if job == 9 else 250)
	EventBus.toast.emit("Encargo cumplido · %d de oro" % (500 if job == 9 else 100), &"bien")
	_stop_job()

func _wave(count: int, kind: StringName, center: Vector3) -> void:
	wave += 1
	for i in count:
		var uid := StringName("cronica_%d_%d_%d" % [stage.get_instance_id(), wave, i])
		var spot := EnemyFx.ground_point(get_world_3d(), center + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / count) * 4)
		var enemy := EnemyFactory.spawn(kind, GameSession.character.level, spot, {"parent":stage, "elite":job in [5,8,9] or i == 0, "uid":uid})
		if enemy:
			alive[uid] = enemy
			enemy.engage(GameSession.player_combatant())
	if alive.is_empty():
		_stop_job()

func _contract(land: Region, p: Player) -> void:
	var selected := int(GameSession.flag(&"encargo", -1))
	var at := p.global_position
	if selected != job or (stage and (stage.global_position.distance_to(at) > 65 or current_region != land.region_id)):
		_stop_job()
		job = selected
	if job not in [2,3,4,5,7,8,9]:
		return
	hint_cd -= 0.12
	if not stage:
		if Town.holds(at) or p.riding.active() or hint_cd > 0:
			return
		hint_cd = 2
		route = Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(0,TAU))
		var center := at + route * 15
		if not _clear(land, center, 7):
			return
		center.y = land.height_at(center.x,center.z)
		stage = Node3D.new()
		add_child(stage)
		stage.global_position = center
		hint_cd = 0
		if job == 3:
			guide = MountLook.make(&"caballo")
		elif job == 4:
			guide = Passerby.new(&"aldeano", {&"cara":&"kofi"}, 2)
		else:
			guide = Node3D.new()
		stage.add_child(guide)
		guide.position = -route * 5 if job in [3,4,5] else Vector3.ZERO
		if job == 4:
			var thief := guide as Passerby
			thief.pace = 2.1
			var escape := center + route * 6
			escape.y = land.height_at(escape.x, escape.z)
			thief.go(PackedVector3Array([escape]))
		if job == 7:
			_ruin(center, 2)
		if job == 5:
			for i in 3:
				var pos := center + route * (i * 5 - 5)
				pos.y = land.height_at(pos.x,pos.z) + 0.04
				for side in [-1,1]:
					stage.add_child(Props.box(Vector3(0.24,0.07,0.35),Color("bb863d"), pos - center + route.cross(Vector3.UP) * side * 0.2))
		var marker := Label3D.new()
		marker.text = "◆"
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.modulate = Color("ffd274")
		marker.position.y = 2.6
		guide.add_child(marker)
	var point := guide.global_position
	var distance := at.distance_to(point)
	var objective := ""
	elapsed_job += 0.12
	if job == 4:
		if distance < 2:
			_complete_job()
			return
		progress += 0.12 * 2.1
		objective = "Atrapá al ladrón · %d s" % ceili((11-progress)/2.1)
		if progress >= 11:
			GameSession.set_flag(&"encargo",-1)
			EventBus.toast.emit("El ladrón escapó", &"mal")
			_stop_job()
			return
	elif job == 7:
		objective = "Explorá las ruinas de la ciudad"
		if distance < 3:
			_complete_job()
			return
	elif job == 5 and progress < 3:
		objective = "Seguí las huellas · %d/3" % int(progress)
		if distance < 2:
			progress += 1
			guide.position += route * 5 if progress < 3 else Vector3.ZERO
	else:
		var waves := 5 if job == 9 else (3 if job == 2 else (2 if job == 3 else 1))
		if job == 3:
			var moving := distance < 6 and alive.is_empty()
			(guide as MountLook).gait(1.2 if moving else 0.0, 0.12)
			if moving:
				progress += 0.144
		if alive.is_empty() and distance < 8:
			if wave == waves and (job != 3 or progress >= 10):
				_complete_job()
				return
			if wave < waves and (job != 3 or progress > wave * 5):
				_wave(4 if job == 9 else (3 if job in [2,3] else 1), &"fiera_monte" if job == 5 else (&"guardia_orden" if job == 8 else &"bandolero"), point)
				if not stage:
					return
		objective = "Oleada %d/%d · Quedan %d" % [wave,waves,alive.size()]
		if job == 3:
			for enemy: Enemy in alive.values():
				if is_instance_valid(enemy) and enemy.global_position.distance_to(point) < 3:
					integrity -= 0.48
			objective = "Escoltá al caballo · Carga %d %% · %s" % [int(integrity),objective]
		if job == 9:
			objective += " · %d s" % ceili(120-elapsed_job)
		if integrity <= 0 or (job == 9 and elapsed_job >= 120):
			GameSession.set_flag(&"encargo",-1)
			EventBus.toast.emit("Encargo fallido", &"mal")
			_stop_job()
			return
	if job == 3:
		var to := stage.global_position + route * (progress - 5)
		to.y = land.height_at(to.x,to.z)
		guide.global_position = to
		guide.rotation.y = atan2(route.x,route.z)
	if hint_cd <= 0:
		hint_cd = 3
		EventBus.subtitle.emit("Crónicas", "%s · %d m al %s" % [objective,roundi(distance),_bearing(point-at)], 2.8)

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
		var ghost := (load("res://assets/models/chars/espectro.tscn") as PackedScene).instantiate() as Node3D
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
	if GameSession.character.level < 100 or stage or GameSession.in_combat or not p.is_on_floor():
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
