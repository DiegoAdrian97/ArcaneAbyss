class_name Atmosphere
extends Node3D
## Sky, lights, fog, post overlay, day/night and weather. Instance scenes/gfx/atmosphere.tscn once per world.
## In group "atmosfera". Reads GameSession.world (hour, weather) when it exists.

signal trueno(distancia: float) ## metres; AudioService delays the thunder by distancia / 340.

## Bajo techo (fuera de las regiones `interior`): relleno cálido para que se lean las caras.
const ROOF_AMBIENT := Color(0.62, 0.56, 0.5)
const ROOF_REACH := 12.0 ## rayo hacia arriba
const WALL_REACH := 8.0
const HALO := 2.6 ## cuánto enciende la niebla cada farol o antorcha
const HOURS_PER_SECOND := 24.0 / (24.0 * 60.0)
## nubes, fog mult, volumetric mult, sun mult, rain, snow, ash, wetness, wind add, lightning
const WEATHER: Dictionary = {
	&"despejado": [0.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
	&"niebla": [0.2, 3.6, 2.4, 0.55, 0.0, 0.0, 0.0, 0.15, -0.2, 0.0],
	&"lluvia": [0.45, 1.9, 1.3, 0.35, 0.7, 0.0, 0.0, 1.0, 0.2, 0.0],
	&"tormenta": [0.55, 2.3, 1.6, 0.18, 1.0, 0.0, 0.0, 1.0, 0.7, 1.0],
	&"ceniza": [0.35, 2.2, 1.7, 0.55, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0],
	&"nieve": [0.4, 2.0, 1.3, 0.55, 0.0, 0.7, 0.0, 0.0, 0.1, 0.0],
	&"ventisca": [0.55, 5.0, 2.6, 0.28, 0.0, 1.0, 0.0, 0.0, 1.2, 0.0],
}

@export var region_id: StringName = &"valle"
@export_range(0.0, 24.0) var hora := 13.0 ## used when there is no GameSession
@export var avanzar_hora := true
@export var clima_inicial: StringName = &""

var region: RegionAmbience
var clima: StringName = &"despejado"
var env: Environment
var sun: DirectionalLight3D
var moon: DirectionalLight3D

var _sky_mat: ShaderMaterial
var _rayos: RayosSol
var _halos := 0.0
var _post_mat: ShaderMaterial
var _flash_light: DirectionalLight3D
var _espejo: ReflejoPlano
var _w: PackedFloat32Array
var _rain: GPUParticles3D
var _snow: GPUParticles3D
var _ash: GPUParticles3D
var _motes: GPUParticles3D
var _leaves: GPUParticles3D
var _map_visibility: Dictionary = {}
var _wet := 0.0
var _whispers := 0.0
var _shadow_base := 70.0
const SHADOW_FADE := 0.72
const SHADOW_BAND := 8.0
var _shadow_height := 0.0
var flight_height := 0.0 ## Distancia real de cámara al suelo, separada de la bruma.

## Mantener sobre el suelo el mismo radio de sombra plena que al caminar.
static func shadow_reach(base: float, height: float) -> float:
	return Vector2(base, height / SHADOW_FADE).length()

static func max_shadow_reach(base: float) -> float:
	return shadow_reach(base, Mounts.CEILING + 3.0 * SHADOW_BAND)

func _flight_shadows(delta: float) -> void:
	# Holgura para la silla y los giros. La histéresis evita reajustar las cascadas
	# con cada aleteo. Recuperar resolución más despacio al descender.
	var h := clampf(maxf(flight_height, altitude), 0.0, Mounts.CEILING + SHADOW_BAND)
	if h < 1.0:
		_shadow_height = 0.0
	elif h > _shadow_height or h < _shadow_height - 2.5 * SHADOW_BAND:
		_shadow_height = (ceilf(h / SHADOW_BAND) + 1.0) * SHADOW_BAND
	var target := shadow_reach(_shadow_base, _shadow_height)
	var current := sun.directional_shadow_max_distance
	if is_equal_approx(current, target) and is_equal_approx(moon.directional_shadow_max_distance, target):
		return
	var speed := 7.0 if target > current else 2.8
	var reach := lerpf(current, target, 1.0 - exp(-speed * delta))
	# El terreno puede caer de golpe bajo el grifo al cruzar un acantilado.
	reach = maxf(reach, h / SHADOW_FADE)
	if absf(target - reach) < 0.25:
		reach = target
	sun.directional_shadow_max_distance = reach
	moon.directional_shadow_max_distance = reach

var _roof := 0.0 ## 0 cielo abierto, 1 bajo techo
var _roof_target := 0.0
var _roof_clock := 0.0
var _adapt := 0.0 ## la pupila: se abre rápido adentro y tarda en cerrarse al salir
var _valley_origin := Vector3.ZERO
var _weather_blend: Tween
var _flash := 0.0
var _damage := 0.0
var _hurt := 0.0 ## borde rojo al recibir un golpe
var _damage_color := Color(0.7, 0.05, 0.03)
var _low_health := 0.0
var _curse := 0.0
var _next_bolt := 6.0
var _last_hour_emitted := -1
var _crossing: Tween
var _overcast := 0.0
var _wind := Vector2.ZERO
var _season_told := -1
var _leaf_season := -1
var _leaf_colors: Gradient
var _studio: Sky ## reflejos parejos bajo tierra
var _sky: Sky
var altitude := 0.0 ## metros sobre el suelo: volando alto la niebla se abre y se ve el continente


func _ready() -> void:
	_valley_origin = Continent.origin_of(&"valle")
	add_to_group(&"atmosfera")
	MaterialLibrary.init_globals()
	_build_nodes()
	var world := _world()
	if world != null:
		hora = float(world.get("hour"))
		region_id = world.get("region") if String(world.get("region")) != "" else region_id
		if clima_inicial == &"" and String(world.call("sky_forecast")) != "":
			clima_inicial = StringName(world.call("sky_forecast"))
	set_region(region_id)
	set_weather(clima_inicial if clima_inicial != &"" else region.clima, 0.0)
	_wet = maxf(region.humedad, _w[7])
	_connect_bus(&"screen_flash", func(color: Color, strength: float) -> void: flash_screen(color, strength))
	_connect_bus(&"actor_damaged", func(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
		if target.faction == Combatant.Faction.PLAYER and target.body() == _player():
			hurt((r.final + r.absorbed) / target.max_health()))
	SettingsService.changed.connect(_weather_setting)
	_connect_bus(&"weather_changed", func(id: StringName) -> void:
		if id != clima:
			set_weather(id))
	_connect_bus(&"region_entered", func(id: StringName) -> void:
		if ResourceLoader.exists("res://data/region_ambiente/%s.tres" % id):
			_cross(id))
	var quality := get_node_or_null(^"/root/GfxQuality")
	if quality != null:
		quality.connect(&"changed", _apply_quality)
	_apply_quality()
	for extra: Node3D in [Paisaje.new(), AmbienteFx.new(), Huellas.new()]:
		extra.set(&"atmosfera", self)
		add_child(extra)
	add_child(SombraContacto.new())
	_update(1000.0)


func roof() -> float:
	return _roof


func overcast() -> float:
	return _overcast


func wetness() -> float:
	return _wet


## Dirección y fuerza del viento que mueve pasto, copas, lluvia y humo.
func wind_vector() -> Vector2:
	return _wind


func _announce_season() -> void:
	var world := _world()
	if world == null or region.interior or _player() == null:
		return
	var day := int(world.get("day"))
	if Estacion.de(day) != _season_told:
		_season_told = Estacion.de(day)
		var bus := get_node_or_null(^"/root/EventBus")
		if bus != null:
			bus.emit_signal(&"toast", Estacion.aviso(day), &"info")


const CROSS_SECONDS := 22.0 ## lo que tarda en cambiar el aire al pasar a otra zona: no se tiene que notar

## Pasar caminando o volando a otra región: el cielo y la niebla cambian de a poco.
func _cross(id: StringName) -> void:
	if id == region_id:
		return
	var from := region
	var to := load("res://data/region_ambiente/%s.tres" % id) as RegionAmbience
	set_region(id)
	region = to.duplicate() as RegionAmbience
	var blended: Array[Dictionary] = []
	var snow := from.nieve
	for p: Dictionary in to.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.type in [TYPE_FLOAT, TYPE_COLOR]:
			region.set(p.name, from.get(p.name))
			blended.append(p)
	_crossing = create_tween()
	_crossing.tween_method(func(t: float) -> void:
		for p in blended:
			region.set(p.name, lerp(from.get(p.name), to.get(p.name), t))
		# La nieve se va antes: si no, la ciudad queda blanca.
		region.nieve = lerpf(snow, to.nieve, minf(t * 2.5, 1.0)), 0.0, 1.0, CROSS_SECONDS)
	_crossing.tween_callback(func() -> void: region = to)


func set_region(id: StringName) -> void:
	if _crossing and _crossing.is_valid():
		_crossing.kill()
	if not has_node(^"Sondas"):
		var probes := Sondas.new()
		probes.name = "Sondas"
		add_child(probes)
	region_id = id
	region = load("res://data/region_ambiente/%s.tres" % id) as RegionAmbience
	if region == null:
		region = RegionAmbience.new()
	var indoor := region.interior
	env.background_mode = Environment.BG_COLOR if indoor else Environment.BG_SKY
	env.background_color = region.niebla_color * 0.35
	# Sin cielo a la vista, los metales reflejaban el fondo casi negro: un cielo de estudio tenue para todos.
	if indoor and _studio == null:
		var studio := ProceduralSkyMaterial.new()
		studio.sky_top_color = Color(0.55, 0.52, 0.5)
		studio.sky_horizon_color = Color(0.4, 0.34, 0.3)
		studio.ground_horizon_color = Color(0.4, 0.34, 0.3)
		studio.ground_bottom_color = Color(0.1, 0.08, 0.07)
		studio.energy_multiplier = 0.55
		_studio = Sky.new()
		_studio.sky_material = studio
		_studio.radiance_size = Sky.RADIANCE_SIZE_64
	env.sky = _studio if indoor else _sky
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_tint_particles(_motes, region.motas_color)
	var motes_mat := _motes.process_material as ParticleProcessMaterial
	motes_mat.gravity = Vector3(0, 0.12 if region.motas_suben else -0.02, 0)


func _weather_setting(section: StringName, key: StringName) -> void:
	if section == &"video" and key == &"dynamic_weather":
		var world := _world()
		if world != null:
			set_weather(StringName(world.call("sky_forecast")), 0.0)

func set_weather(id: StringName, seconds: float = 8.0) -> void:
	if not WEATHER.has(id):
		push_warning("clima desconocido: %s" % id)
		return
	if _weather_blend and _weather_blend.is_valid():
		_weather_blend.kill()
	var requested := id
	var host := _world()
	var visiting: bool = host != null and host.has_method(&"hosted_sky") and host.call(&"hosted_sky")
	if not visiting and not SettingsService.get_value(&"video", &"dynamic_weather"):
		id = &"despejado"
		seconds = 0.0
		_flash = 0.0
	clima = id
	var target := PackedFloat32Array(WEATHER[id])
	if seconds <= 0.0 or _w.is_empty():
		_w = target
		_wet = target[7]
	else:
		var from := _w.duplicate()
		_weather_blend = create_tween()
		_weather_blend.tween_method(func(t: float) -> void:
			for i in target.size():
				_w[i] = lerpf(from[i], target[i], t), 0.0, 1.0, seconds)
	var world := _world()
	if world != null:
		world.set("weather", requested)
		var bus := get_node_or_null(^"/root/EventBus")
		if bus != null and bus.has_signal(&"weather_changed"):
			bus.emit_signal(&"weather_changed", id)


## Damage/heal/any full-screen tint; strength 0..1.
func flash_screen(color: Color, strength: float) -> void:
	_damage_color = color
	_damage = maxf(_damage, clampf(strength, 0.0, 1.0) * _flashes())


## Golpe recibido: destello rojo y corto en los bordes, más fuerte cuanta más vida saca (`share` 0..1).
func hurt(share: float) -> void:
	if share > 0.0:
		_hurt = maxf(_hurt, clampf(0.45 + share * 3.0, 0.0, 1.0) * _flashes())


## Only needed when there is no GameSession.player to poll.
func set_health_ratio(ratio: float) -> void:
	_low_health = 1.0 - smoothstep(0.12, 0.45, ratio)


func set_curse(amount: float) -> void:
	_curse = clampf(amount, 0.0, 1.0)


func _process(delta: float) -> void:
	_update(delta)


func _update(delta: float) -> void:
	_advance_hour(delta)
	var cam := get_viewport().get_camera_3d()
	var indoor := region.interior
	# La hora de la partida sigue avanzando. Solo se fija la luz del mundo compartido.
	var world_node := World.current
	var baking := is_instance_valid(world_node) and is_instance_valid(world_node.continent) \
		and world_node.continent.map_baking and world_node.continent.is_ancestor_of(self)
	var light_hour := 12.0 if baking else hora
	var sun_angle := (light_hour - 6.0) / 12.0 * PI
	var sun_dir := Vector3(cos(sun_angle), sin(sun_angle) * (1.0 if baking else region.sol_alto), 0.42).normalized()
	var elev := sun_dir.y
	var day := smoothstep(-0.05, 0.3, elev)
	var dusk := 1.0 - smoothstep(0.02, 0.45, absf(elev))
	var night := 1.0 - smoothstep(-0.16, 0.05, elev)
	var moon_dir := Vector3(-cos(sun_angle) * 0.6, maxf(0.45, -sin(sun_angle) * 0.8), -0.5).normalized()
	var cloud := 0.0 if baking else clampf(region.nubes + _w[0], 0.0, 1.0)
	_roof_clock -= delta
	if _roof_clock <= 0.0:
		_roof_clock = 0.25
		_roof_target = 1.0 if not indoor and cam != null and _covered(cam.global_position) else 0.0
	_roof = move_toward(_roof, _roof_target, delta / 1.2)
	_adapt = adapt_step(_adapt, _roof, delta)

	# Lights
	var sun_energy := 0.0 if indoor else region.sol_energia * smoothstep(-0.05, 0.09, elev) * _w[3]
	var moon_energy := 0.0 if indoor else region.luna_energia * night * lerpf(1.0, _w[3], 0.5)
	var sun_color := region.sol_ocaso.lerp(region.sol_color, smoothstep(0.04, 0.55, elev))
	var calendar := _world()
	var date := int(calendar.get("day")) if calendar else 1
	var season := Estacion.de(date)
	var eclipse := (1.0 - smoothstep(0.15, 0.95, absf(hora - 12.0))) if not baking and date % 7 == 0 and not indoor else 0.0
	var tone: Color = [Color("f3fff1"), Color("fff2dd"), Color("ffca92"), Color("c2dcff")][season]
	sun_color = sun_color.lerp(tone, 0.16 * day)
	sun_energy *= 1.0 - 0.91 * eclipse
	if baking:
		# Sin tinte estacional, eclipse ni atenuación solar por nubes.
		sun_energy = 1.0
		sun_color = Color.WHITE
		moon_energy = 0.0
	sun.directional_shadow_fade_start = SHADOW_FADE
	moon.directional_shadow_fade_start = SHADOW_FADE
	_sky_mat.set_shader_parameter(&"eclipse", eclipse)
	_sky_mat.set_shader_parameter(&"meteoros", night * clampf(_w[3], 0.0, 1.0) if date % 3 == 0 and not indoor else 0.0)
	_aim(sun, Vector3(sun_dir.x, maxf(sun_dir.y, 0.22), sun_dir.z), sun_color, sun_energy)
	_aim(moon, moon_dir, region.luna_color, moon_energy)
	moon.shadow_enabled = not sun.visible

	# Sky: amber at the sun, rose above, slate on top. Never one hue.
	var zenith := region.cenit_noche.lerp(region.cenit_dia, day).lerp(Color(0.13, 0.17, 0.33), dusk * 0.6)
	var base_horizon := region.horizonte_noche.lerp(region.horizonte_dia, day)
	var horizon := base_horizon.lerp(region.horizonte_ocaso, dusk * 0.9)
	var middle := base_horizon.lerp(zenith, 0.45).lerp(region.medio_ocaso, dusk * 0.85)
	var opposite := base_horizon.lerp(Color(0.33, 0.34, 0.52), dusk * 0.8)
	var overcast := 0.0 if baking else clampf(1.0 - _w[3], 0.0, 1.0)
	_overcast = overcast
	var grey := Color(0.3, 0.32, 0.36) * lerpf(0.22, 1.0, day)
	zenith = zenith.lerp(grey * 0.8, overcast * 0.75)
	horizon = horizon.lerp(grey * 1.25, overcast * 0.75)
	middle = middle.lerp(grey, overcast * 0.75)
	opposite = opposite.lerp(grey * 1.25, overcast * 0.75)
	_sky_mat.set_shader_parameter(&"medio", middle)
	_sky_mat.set_shader_parameter(&"contraluz", opposite)
	_sky_mat.set_shader_parameter(&"cenit", zenith)
	_sky_mat.set_shader_parameter(&"horizonte", horizon)
	_sky_mat.set_shader_parameter(&"suelo", horizon.darkened(0.7))
	_sky_mat.set_shader_parameter(&"sol_dir", sun_dir)
	_sky_mat.set_shader_parameter(&"sol_color", sun_color)
	_sky_mat.set_shader_parameter(&"sol_visible", smoothstep(-0.1, 0.05, elev) * (1.0 - overcast))
	_sky_mat.set_shader_parameter(&"luna_dir", moon_dir)
	_sky_mat.set_shader_parameter(&"luna_visible", night * (1.0 - overcast))
	_sky_mat.set_shader_parameter(&"estrellas", night * (1.0 - overcast))
	_sky_mat.set_shader_parameter(&"aurora", maxf(region.aurora, 0.65 if season == 3 and not indoor else 0.0) * night * (1.0 - overcast))
	_sky_mat.set_shader_parameter(&"nubes", cloud)
	var lit := Color(0.14, 0.17, 0.28).lerp(Color(0.9, 0.86, 0.82), day).lerp(region.horizonte_ocaso.lightened(0.3), dusk * 0.75)
	_sky_mat.set_shader_parameter(&"nube_luz", lit.lerp(grey * 1.5, overcast))
	_sky_mat.set_shader_parameter(&"nube_sombra", zenith.lerp(middle, 0.55) * 0.8)
	_sky_mat.set_shader_parameter(&"fractura", region.fractura * lerpf(0.55, 1.0, 1.0 - day) * (1.0 - overcast * 0.6))

	# Ambient and fog
	var ambient := region.ambiente_dia if indoor else region.ambiente_noche.lerp(region.ambiente_dia, day).lerp(Color(0.32, 0.42, 0.78), dusk * 0.75)
	# Low sun and night get a stronger fill so gameplay never crushes to black.
	var fill := 1.0 if indoor else lerpf(1.7, 1.0, smoothstep(0.1, 0.45, elev))
	var energy := region.ambiente_energia * fill * lerpf(1.0, 1.2, overcast)
	env.ambient_light_color = ambient.lerp(ROOF_AMBIENT, _roof)
	env.ambient_light_energy = lerpf(energy, maxf(energy, 1.0), _roof) + (0.0 if baking else _flash * 1.2)
	var fog := region.niebla_color
	if not indoor:
		fog = region.niebla_color * lerpf(0.3, 1.0, day)
		fog = fog.lerp(opposite, lerpf(0.75, 0.25, dusk)) # de día, el color del cielo al ras: el banco no es una pared
		fog = fog.lerp(Color(0.34, 0.34, 0.5), dusk * 0.6)
	if clima == &"ceniza":
		fog = fog.lerp(Color(0.24, 0.19, 0.16) * lerpf(0.3, 1.0, day), 0.6)
	if not indoor:
		# The wound in the sky stains the haze, most at night.
		fog = fog.lerp(Color(0.5, 0.12, 0.62) * lerpf(0.35, 0.9, day), clampf(region.fractura * lerpf(0.16, 0.035, day), 0.0, 0.3))
	env.fog_light_color = fog
	var alto := smoothstep(12.0, 55.0, altitude)
	var mist := 0.0
	if not indoor and cam and region_id == &"valle":
		var local := cam.global_position - _valley_origin
		mist = (1.0-smoothstep(58.0,108.0,Vector2(local.x+136.0,local.z+196.0).length()))*(1.0-alto)
	_whispers = move_toward(_whispers,mist,delta*0.55)
	fog = fog.lerp(Color(0.38,0.49,0.58)*lerpf(0.26,1.0,day),_whispers*0.65)
	env.fog_light_color = fog
	if not indoor:
		_flight_shadows(delta)
	env.fog_height = region.niebla_altura
	env.fog_height_density = region.niebla_altura_densidad * _w[1]
	# De noche la luna no enciende el banco de niebla.
	env.fog_sun_scatter = 0.0 if indoor else lerpf(0.12, 0.3, dusk) * (1.0 - overcast) * (1.0 - night * 0.8)
	if indoor:
		env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		env.fog_density = region.niebla_densidad * _w[1] * lerpf(1.0, 0.42, alto)
		env.fog_aerial_perspective = 0.3
		env.fog_sky_affect = 0.12
	else:
		var distance := clampf(float(SettingsService.get_value(&"video", &"view_distance")), 240.0, 600.0)
		if cam and cam.far != distance:
			cam.far = distance
		_niebla_exterior(distance, alto, fog, light_hour)
	# Thin air at noon, thicker shafts when the sun is low.
	env.volumetric_fog_density = region.volumetrica * _w[2] * (1.0 if indoor else lerpf(1.0, 0.45, smoothstep(0.2, 0.6, elev)))
	env.volumetric_fog_albedo = region.volumetrica_albedo
	env.volumetric_fog_emission = region.volumetrica_emision if indoor else fog * 0.012
	env.tonemap_exposure = region.exposicion * lerpf(1.2, 1.0, 1.0 if indoor else smoothstep(0.1, 0.45, elev)) * (1.0 + 0.22 * _adapt)
	# Bajo techo el aire es fino y sin luz propia: solo se ve el haz que entra por la ventana.
	env.volumetric_fog_density *= lerpf(1.0, 0.4, _roof)
	env.volumetric_fog_emission *= 1.0 - _roof
	env.volumetric_fog_ambient_inject = 0.3 if indoor else lerpf(0.16, 0.03, _roof)
	sun.light_volumetric_fog_energy = energia_en_niebla(elev, _roof)
	moon.light_volumetric_fog_energy = lerpf(2.2, 3.0, _roof)
	_encender_halos(delta)
	var de_noche := elev < -0.02
	_rayos.actualizar(cam, moon_dir if de_noche else sun_dir, region.luna_color if de_noche else sun_color,
		0.0 if indoor else (0.14 * night * (1.0 - overcast) * (1.0 - _roof) if de_noche else RayosSol.fuerza_sol(elev, overcast, _roof) * (1.0 - eclipse)),
		_muestras_rayos())
	if not indoor:
		env.fog_density *= lerpf(1.0, 0.08, _roof) # _niebla_exterior la repone en 1 cada cuadro

	# Weather, surfaces, particles
	var target_wet := maxf(region.humedad, _w[7])
	_wet = move_toward(_wet, target_wet, delta * (0.12 if target_wet > _wet else 0.009))
	var outdoor := 0.0 if baking or indoor else 1.0
	var wind := maxf(region.viento + _w[8], 0.05)
	var seconds := Time.get_ticks_msec() * 0.001
	var gust := smoothstep(-0.85, 0.85, sin(seconds * 0.43) + sin(seconds * 0.91) * 0.36)
	var breeze := Vector2.from_angle(0.53 + 0.23 * sin(seconds * 0.094))
	RenderingServer.global_shader_parameter_set(&"g_humedad", 0.0 if baking else _wet)
	var phase := Estacion.fase(date, light_hour)
	# En invierno la nieve se junta en pasto, copas y techos; bajo techo no.
	var winter := Estacion.peso(phase, 3) * 0.55 * outdoor * (1.0 - _roof) * (1.0 - region.ceniza)
	RenderingServer.global_shader_parameter_set(&"g_nieve", 0.0 if baking else clampf(maxf(region.nieve, winter) + minf(_w[5], WEATHER[clima][5]) * outdoor * 0.4, 0.0, 1.0))
	RenderingServer.global_shader_parameter_set(&"g_ceniza", 0.0 if baking else clampf(region.ceniza + _w[6] * outdoor * 0.45, 0.0, 1.0))
	RenderingServer.global_shader_parameter_set(&"g_musgo", 0.0 if baking else region.musgo)
	RenderingServer.global_shader_parameter_set(&"g_viento", Vector4(1, 0, 0, 0) if baking else Vector4(breeze.x, breeze.y, wind, gust * wind))
	RenderingServer.global_shader_parameter_set(&"g_tiempo_dia", light_hour)
	_wind = breeze * wind * (0.6 + gust * 0.8)
	# El bioma de la cámara del jugador no debe teñir el continente entero.
	# Gris lineal 0.5 para el uniforme source_color y fase de verano constante.
	var tint := Color(0.5, 0.5, 0.5, 1.0).linear_to_srgb() if baking else Color(region.color_region, 1.0 if indoor else phase)
	RenderingServer.global_shader_parameter_set(&"g_color_region", tint)
	_announce_season()
	var center := cam.global_position if cam != null else global_position
	var forward := -cam.global_basis.z if cam != null else Vector3.FORWARD
	forward.y = 0.0
	center += forward.normalized() * 6.0
	if _w[4] * outdoor > 0.0:
		var drift_rain := breeze * minf(0.42, wind * (0.12 + gust * 0.28))
		(_rain.process_material as ParticleProcessMaterial).direction = Vector3(drift_rain.x, -1, drift_rain.y).normalized()
	_drive(_rain, _w[4] * outdoor, center + Vector3(0, 9, 0))
	_drive(_snow, _w[5] * outdoor, center + Vector3(0, 6, 0))
	_drive(_ash, maxf(_w[6], region.ceniza_aire * (1.0 - _roof)) * outdoor, center + Vector3(0, 4, 0))
	_season_leaves(season)
	_leaves.visible = not baking and not indoor and altitude < 16.0 and region_id in [&"valle", &"ciudad", &"marjal"] and _w[5] < 0.3 and season != 3
	if _leaves.visible:
		var drift := Vector3(breeze.x, 0, breeze.y)
		var pm := _leaves.process_material as ParticleProcessMaterial
		pm.gravity = drift * minf(2.3, wind * (0.36 + gust * 1.5)) + Vector3.DOWN * 0.36
		pm.direction = (drift + Vector3.DOWN * 0.52).normalized()
		# En otoño llueven hojas; el resto del año, alguna.
		var fall: float = [0.3, 0.15, 1.0, 0.0][season]
		var amount := maxf(clampf(wind * (0.32 + gust), 0.08, 1.0), 0.6 if season == 2 else 0.0) * fall * (1.0 - smoothstep(6.0, 16.0, altitude))
		_drive(_leaves, amount, center - drift * 6.0 + Vector3.UP * 4.5)
	else:
		_leaves.emitting = false
	_drive(_motes, 0.0 if baking else region.motas * (1.0 - _w[4] * outdoor), center + Vector3(0, 0.5, 0))
	var player := _player()
	var player_pos := Vector3(0, -1000, 0)
	if player != null:
		player_pos = player.global_position
	elif cam != null:
		player_pos = cam.global_position - Vector3(0, 1.7, 0)
	RenderingServer.global_shader_parameter_set(&"g_jugador_pos", player_pos)

	RenderingServer.global_shader_parameter_set(&"g_niebla", Color(env.fog_light_color, _w[4] * outdoor))
	# Conservar el pronóstico y su transición. Ocultar también las partículas
	# ya emitidas y los relámpagos que estaban activos al iniciar la captura.
	_map_weather_mask(baking)
	if baking:
		env.fog_density = 0.0
		env.fog_height_density = 0.0
		env.volumetric_fog_density = 0.0
		_sky_mat.set_shader_parameter(&"niebla_alto", 0.0)
		_flash = move_toward(_flash, 0.0, delta * 3.5)
		_flash_light.visible = false
		_flash_light.light_energy = 0.0
		_sky_mat.set_shader_parameter(&"destello", 0.0)
	else:
		_update_lightning(delta, outdoor)
	_update_post(delta, player)


## Niebla por distancia que llega al 100 % antes del corte de la cámara, y el mismo color en el cielo
## (cielo.gdshader) y en los jirones de la malla lejana (lejos.gdshader).
func _niebla_exterior(corte: float, alto: float, color: Color, light_hour: float) -> void:
	var fin := lerpf(corte*0.93,98.0,_whispers)
	var dawn := smoothstep(4.0, 6.0, light_hour) * (1.0 - smoothstep(6.5, 9.5, light_hour))
	var densidad := region.niebla_densidad * _w[1] * (1.0 + dawn * (0.22 + 0.3 * _wet) * (1.0 - alto))
	# Desde el suelo: la curva que se parece a la exponencial de siempre a 200 m, sin pasarse a 50 m.
	var suelo := maxf(_curva(densidad, minf(200.0, fin * 0.4), fin), _curva(densidad, minf(50.0, fin * 0.1), fin))
	# Volando: aire limpio y un banco que se cierra a lo lejos (más cerca cuanto más espeso el clima).
	var cielo_abierto := clampf(1.45 * sqrt(0.0048 / maxf(densidad, 0.0001)), 0.5, 1.6)
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 0.0
	env.fog_depth_end = fin
	env.fog_depth_curve = lerpf(suelo, cielo_abierto, alto)
	env.fog_density = 1.0
	env.fog_aerial_perspective = 0.0 # el cielo borroso no se puede repetir en cielo.gdshader
	env.fog_sky_affect = 0.0 # el cielo pone su propia neblina

	_sky_mat.set_shader_parameter(&"niebla", color)
	_sky_mat.set_shader_parameter(&"niebla_alto", 0.075 * clampf(sqrt(_w[1]), 1.0, 1.8))
	# Lo que Godot le suma a la niebla hacia el sol y la luna (fog_sun_scatter).
	var i := 0
	for l: DirectionalLight3D in [sun, moon]:
		var c := l.light_color.srgb_to_linear() * (l.light_energy * PI * env.fog_sun_scatter if l.visible else 0.0)
		_sky_mat.set_shader_parameter([&"brillo_sol", &"brillo_luna"][i], Vector3(c.r, c.g, c.b))
		_sky_mat.set_shader_parameter([&"brillo_sol_dir", &"brillo_luna_dir"][i], l.basis.z)
		i += 1


## Exponente de la niebla por profundidad (pow(smoothstep(0, fin, d), curva)) que a `r` metros iguala a 1 - exp(-r * densidad).
static func _curva(densidad: float, r: float, fin: float) -> float:
	var f := clampf(1.0 - exp(-r * densidad), 0.0001, 0.999)
	return log(f) / log(smoothstep(0.0, fin, r))


## Cuánto pesa el sol en la niebla volumétrica: haces marcados al amanecer y al atardecer, suaves al mediodía,
## y más fuertes entrando a una casa (ahí el aire es más fino).
static func energia_en_niebla(elevacion: float, techo: float) -> float:
	return lerpf(lerpf(2.6, 1.5, smoothstep(0.15, 0.65, elevacion)), 4.0, techo)


func _muestras_rayos() -> int:
	var quality := get_node_or_null(^"/root/GfxQuality")
	if quality == null or not bool(quality.call(&"get_value", "rayos_sol")):
		return 0
	return int(quality.call(&"get_value", "rayos_num"))


## Faroles y antorchas nuevos (las regiones se cargan de a poco) reciben su halo. Lo que ya trae valor propio no se toca.
func _encender_halos(delta: float) -> void:
	_halos -= delta
	if _halos > 0.0:
		return
	_halos = 1.0
	for n: Node in get_tree().get_nodes_in_group(&"antorchas"):
		var l := n as OmniLight3D
		if l != null and l.light_volumetric_fog_energy == 1.0:
			l.light_volumetric_fog_energy = HALO


static func adapt_step(adapt: float, roof: float, delta: float) -> float:
	return move_toward(adapt, roof, delta * (1.2 if roof > adapt else 0.35))


## Bajo techo: hay algo arriba, o (las casas no tienen colisión en el tejado) paredes casi todo
## alrededor y un piso que no es el terreno.
func _covered(from: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var player := _player() as CollisionObject3D
	var skip: Array[RID] = []
	if player != null:
		skip.append(player.get_rid())
	if not _ray(space, from, Vector3.UP * ROOF_REACH, skip).is_empty():
		return true
	var ground := _ray(space, from, Vector3.DOWN * 3.0, skip)
	if ground.is_empty() or (ground.collider as Node).get_parent() is Terrain:
		return false
	var walls := 0
	for i in 8:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0)
		walls += int(not _ray(space, from, dir * WALL_REACH, skip).is_empty())
	return walls >= 6


static func _ray(space: PhysicsDirectSpaceState3D, from: Vector3, offset: Vector3, skip: Array[RID]) -> Dictionary:
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + offset, 1, skip))


func _map_weather_mask(baking: bool) -> void:
	if baking and _map_visibility.is_empty():
		for particles: GPUParticles3D in [_rain, _snow, _ash, _motes]:
			_map_visibility[particles] = particles.visible
			particles.hide()
	elif not baking and not _map_visibility.is_empty():
		for particles: GPUParticles3D in _map_visibility:
			particles.visible = _map_visibility[particles]
		_map_visibility.clear()


func _update_lightning(delta: float, outdoor: float) -> void:
	_flash = move_toward(_flash, 0.0, delta * 3.5)
	if _w[9] * outdoor > 0.5:
		_next_bolt -= delta
		if _next_bolt <= 0.0:
			_next_bolt = randf_range(5.0, 17.0)
			strike_lightning(randf_range(80.0, 1500.0))
	var shown := _flash * (0.6 + 0.4 * signf(sin(_flash * 23.0))) * _flashes()
	_flash_light.visible = shown > 0.01
	_flash_light.light_energy = shown * 2.5
	_sky_mat.set_shader_parameter(&"destello", shown)


func strike_lightning(distance: float) -> void:
	_flash = 1.0
	_flash_light.rotation = Vector3(-0.9, randf() * TAU, 0.0)
	trueno.emit(distance)


func _update_post(delta: float, player: Node3D) -> void:
	if player != null:
		var combatant := player.get_node_or_null(^"Combatant")
		if combatant != null and combatant.has_method(&"max_health"):
			set_health_ratio(float(combatant.get("health")) / maxf(float(combatant.call(&"max_health")), 1.0))
			set_curse(1.0 if combatant.call(&"has_status", &"maldito") else 0.0)
	var hero := player as Player
	_post_mat.set_shader_parameter(&"sigilo", hero.velo.cantidad if hero != null and hero.velo != null else 0.0)
	_damage = move_toward(_damage, 0.0, delta * 2.2)
	_hurt = move_toward(_hurt, 0.0, delta * 3.2)
	_post_mat.set_shader_parameter(&"dano", _hurt)
	_post_mat.set_shader_parameter(&"vida_baja", _low_health)
	_post_mat.set_shader_parameter(&"destello", _damage)
	_post_mat.set_shader_parameter(&"destello_color", _damage_color)
	_post_mat.set_shader_parameter(&"maldicion", _curse)
	_post_mat.set_shader_parameter(&"pulso", 1.0 if _flashes() > 0.3 else 0.0)
	env.adjustment_saturation = region.saturacion * (1.0 - _low_health * 0.6)
	env.adjustment_contrast = region.contraste
	var lut := Gradacion.tabla(region_id, 0.0 if region.interior else 1.0 - smoothstep(-0.12, 0.12, sun.basis.z.y))
	if env.adjustment_color_correction != lut:
		env.adjustment_color_correction = lut
	# De noche y bajo techo lo que brilla manda: el resplandor se abre.
	env.glow_intensity = lerpf(0.55, 0.85, 1.0 if region.interior else maxf(_roof, 1.0 - smoothstep(-0.1, 0.2, sun.basis.z.y)))


func _advance_hour(delta: float) -> void:
	var world := _world()
	if world != null:
		hora = float(world.get("hour"))
	if not avanzar_hora or delta > 100.0:
		return
	var next := hora + delta * HOURS_PER_SECOND
	if next >= 24.0 and world != null:
		world.set("day", int(world.get("day")) + 1)
	hora = fposmod(next, 24.0)
	if world != null:
		world.set("hour", hora)
	if int(hora) != _last_hour_emitted:
		_last_hour_emitted = int(hora)
		var bus := get_node_or_null(^"/root/EventBus")
		if bus != null and bus.has_signal(&"hour_changed"):
			bus.emit_signal(&"hour_changed", hora)


func _build_nodes() -> void:
	env = Environment.new()
	_sky_mat = MaterialLibrary.shader_material("cielo")
	var sky := Sky.new()
	_sky = sky
	sky.sky_material = _sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.15
	env.glow_enabled = true
	# Resplandor de lo emisivo: núcleo nítido y halo ancho. El umbral deja afuera la piedra y la nieve al sol.
	env.glow_bloom = 0.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 2.0
	env.glow_hdr_luminance_cap = 16.0
	env.glow_normalized = true
	for level: Array in [[1, 0.35], [2, 1.0], [3, 0.9], [4, 0.6], [5, 0.4], [6, 0.2], [7, 0.0]]:
		env.set("glow_levels/%d" % level[0], level[1])
	env.fog_enabled = true
	env.fog_aerial_perspective = 0.3
	env.fog_sky_affect = 0.12
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_length = 56.0
	env.volumetric_fog_sky_affect = 0.0
	env.volumetric_fog_ambient_inject = 0.3
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.0
	env.ssao_power = 1.5
	env.ssil_radius = 4.0
	env.ssil_intensity = 0.9
	env.ssr_max_steps = 48
	env.ssr_fade_in = 0.1
	env.ssr_fade_out = 1.5
	env.ssr_depth_tolerance = 0.4
	env.sdfgi_use_occlusion = true
	env.sdfgi_min_cell_size = 0.25
	env.adjustment_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = _directional()
	moon = _directional()
	moon.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_flash_light = _directional()
	_espejo = ReflejoPlano.new()
	_espejo.luces = [sun, moon]
	_espejo.fuente = env
	add_child(_espejo)
	_rayos = RayosSol.new()
	add_child(_rayos)
	_flash_light.light_color = Color(0.7, 0.75, 1.0)
	_flash_light.shadow_enabled = false
	_flash_light.visible = false

	_rain = _particles(3500, 0.9, Vector3(14, 1, 14), Vector2(0.014, 0.6), Color(0.62, 0.72, 0.88, 0.45), false)
	var rm := _rain.process_material as ParticleProcessMaterial
	rm.direction = Vector3(0.12, -1, 0.06)
	rm.spread = 2.0
	rm.initial_velocity_min = 16.0
	rm.initial_velocity_max = 20.0
	rm.gravity = Vector3.ZERO
	(_rain.draw_pass_1.surface_get_material(0) as StandardMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	_snow = _particles(3000, 6.0, Vector3(16, 4, 16), Vector2(0.045, 0.045), Color(0.9, 0.94, 1.0, 0.85), false)
	_fall(_snow, 1.6, 0.6)
	_ash = _particles(900, 9.0, Vector3(16, 6, 16), Vector2(0.05, 0.035), Color(0.55, 0.5, 0.47, 0.8), false)
	_fall(_ash, 0.5, 0.9)
	_motes = _particles(260, 9.0, Vector3(11, 3, 11), Vector2(0.035, 0.035), Color(1, 0.8, 0.5, 0.7), true)
	_fall(_motes, 0.05, 1.2)
	_leaves = _leaf_cloud()

	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post_mat = MaterialLibrary.shader_material("post")
	rect.material = _post_mat
	layer.add_child(rect)


## Pétalos en primavera, hojas verdes en verano, ocres en otoño.
func _season_leaves(season: int) -> void:
	if season == _leaf_season:
		return
	_leaf_season = season
	_leaf_colors.colors = PackedColorArray([
		[Color("f2c4d4"), Color("fff0f2"), Color("d98ba8")], [Color("79864a"), Color("94a04e"), Color("6a7a3a")],
		[Color("e0a832"), Color("d0641e"), Color("9d3a20")], [Color("8a7a60"), Color("a09078"), Color("6a5a48")]][season])


func _leaf_cloud() -> GPUParticles3D:
	var p := _particles(54, 4.3, Vector3(9, 2, 9), Vector2.ONE, Color.WHITE, false)
	_fall(p, 2.0, 0.95)
	p.fixed_fps = 24
	var pm := p.process_material as ParticleProcessMaterial
	pm.particle_flag_rotate_y = true
	pm.angular_velocity_min = -230.0
	pm.angular_velocity_max = 230.0
	pm.angle_max = 360.0
	pm.scale_min = 0.55
	var colors := Gradient.new()
	colors.colors = PackedColorArray([Color("79864a"), Color("d6a150"), Color("9d482b")])
	colors.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	_leaf_colors = colors
	var palette := GradientTexture1D.new()
	palette.gradient = colors
	pm.color_initial_ramp = palette
	# Dos caras plegadas sobre el nervio central. Sin transparencias ni sombras.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := [Vector3(-0.11, -0.04, 0), Vector3(-0.025, 0.018, -0.056), Vector3(0.12, 0.055, 0), Vector3(-0.02, 0.03, 0.056), Vector3.ZERO]
	for i: int in [0,1,4, 1,2,4, 2,3,4, 3,0,4]:
		st.set_color(Color.WHITE if i != 4 else Color("b8ae81"))
		st.add_vertex(points[i])
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	p.draw_pass_1 = st.commit()
	return p


func _directional() -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.shadow_enabled = true
	l.shadow_blur = 1.2
	l.shadow_bias = 0.04
	l.shadow_normal_bias = 1.2
	l.directional_shadow_blend_splits = true
	l.directional_shadow_pancake_size = 30.0
	add_child(l)
	return l


func _aim(light: DirectionalLight3D, dir: Vector3, color: Color, energy: float) -> void:
	light.visible = energy > 0.01
	light.light_energy = energy
	light.light_color = color
	light.basis = Basis.looking_at(-dir.normalized())


func _particles(amount: int, lifetime: float, box: Vector3, size: Vector2, color: Color, additive: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.preprocess = lifetime
	p.local_coords = false
	p.emitting = false
	p.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = box
	p.process_material = pm
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.albedo_color = color
	m.disable_receive_shadows = true
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.45, Color(1, 1, 1, 0.9))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 32
	t.height = 32
	m.albedo_texture = t
	var q := QuadMesh.new()
	q.size = size
	q.material = m
	p.draw_pass_1 = q
	add_child(p)
	return p


func _fall(p: GPUParticles3D, speed: float, turbulence: float) -> void:
	var pm := p.process_material as ParticleProcessMaterial
	pm.direction = Vector3(0.3, -1, 0.2)
	pm.spread = 25.0
	pm.initial_velocity_min = speed * 0.6
	pm.initial_velocity_max = speed
	pm.gravity = Vector3(0, -0.02, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.3
	pm.turbulence_enabled = true
	pm.turbulence_noise_scale = 3.0
	pm.turbulence_noise_strength = turbulence
	pm.turbulence_influence_min = 0.04
	pm.turbulence_influence_max = 0.12


func _tint_particles(p: GPUParticles3D, color: Color) -> void:
	var m := p.draw_pass_1.surface_get_material(0) as StandardMaterial3D
	m.albedo_color = Color(color.r * 1.8, color.g * 1.8, color.b * 1.8, color.a)


func _drive(p: GPUParticles3D, intensity: float, at: Vector3) -> void:
	p.global_position = at
	p.emitting = intensity > 0.01
	var mult := 1.0
	var quality := get_node_or_null(^"/root/GfxQuality")
	if quality != null:
		mult = float(quality.call(&"get_value", "particulas"))
	p.amount_ratio = clampf(intensity * mult, 0.0, 1.0)


func _apply_quality() -> void:
	var quality := get_node_or_null(^"/root/GfxQuality")
	if quality == null:
		return
	env.ssao_enabled = bool(quality.call(&"get_value", "ssao"))
	env.ssil_enabled = bool(quality.call(&"get_value", "ssil"))
	env.ssr_enabled = bool(quality.call(&"get_value", "ssr"))
	env.sdfgi_enabled = bool(quality.call(&"get_value", "sdfgi")) and not region.interior
	env.volumetric_fog_enabled = bool(quality.call(&"get_value", "volumetrica"))
	env.glow_enabled = bool(quality.call(&"get_value", "glow"))
	var contacts := bool(quality.call(&"get_value", "contacto"))
	for l: DirectionalLight3D in [sun, moon]:
		_shadow_base = float(quality.call(&"get_value", "sombra_dist"))
		l.directional_shadow_max_distance = shadow_reach(_shadow_base, _shadow_height)
		var splits := int(quality.call(&"get_value", "cascadas"))
		l.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if splits == 4 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		l.shadow_contact_shadows_allow = contacts
		# Penumbra: la sombra nace nítida en el pie y se ablanda lejos de lo que la hace.
		l.light_angular_distance = float(quality.call(&"get_value", "sol_blando"))
		# Más resolución cerca de los ojos; el último tramo se apaga de a poco.
		l.directional_shadow_split_1 = 0.08 if splits == 4 else 0.2
		l.directional_shadow_split_2 = 0.22
		l.directional_shadow_split_3 = 0.5
		l.directional_shadow_fade_start = 0.85


func _world() -> Object:
	var gs := get_node_or_null(^"/root/GameSession")
	return gs.get("world") if gs != null else null


func _player() -> Node3D:
	var gs := get_node_or_null(^"/root/GameSession")
	if gs == null:
		return null
	var p: Variant = gs.get("player")
	return p as Node3D if is_instance_valid(p) else null


func _flashes() -> float:
	var settings := get_node_or_null(^"/root/SettingsService")
	return float(settings.call(&"get_value", &"accessibility", &"flashes")) if settings != null else 1.0


func _connect_bus(sig: StringName, fn: Callable) -> void:
	var bus := get_node_or_null(^"/root/EventBus")
	if bus != null and bus.has_signal(sig):
		bus.connect(sig, fn)
