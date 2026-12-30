extends Node
## Autoload GfxQuality: presets, hardware detection, dynamic resolution and benchmark.

signal changed

## shortcut: GPU table covers the cards we know; unknown ones benchmark. Extend when testers report more.
const GPU_TABLE: Array = [
	["RTX 3050", "alto"], ["RTX 2060", "ultra"], ["RTX 2070", "ultra"], ["RTX 2080", "ultra"], ["RTX 30", "ultra"], ["RTX 40", "ultra"],
	["RTX 50", "ultra"], ["RX 66", "ultra"], ["RX 67", "ultra"], ["RX 68", "ultra"], ["RX 69", "ultra"], ["RX 7", "ultra"], ["RX 9", "ultra"],
	["GTX 1650 SUPER", "medio"], ["GTX 1660", "alto"], ["GTX 1070", "alto"], ["GTX 1080", "alto"],
	["RX 580", "alto"], ["RX 590", "alto"], ["RX 5600", "alto"], ["RX 5700", "alto"],
	["GTX 1650", "medio"], ["GTX 1060", "medio"], ["GTX 1050", "bajo"], ["APPLE M1", "mac"], ["APPLE M", "medio"],
	["UHD", "bajo"], ["IRIS", "bajo"], ["VEGA", "bajo"],
]
## escala_modo: 0 bilinear, 1 FSR1, 2 FSR2 (temporal AA), 3 MetalFX espacial, 4 MetalFX temporal (solo Mac; Godot cae solo a FSR2). aa: 0 none, 1 FXAA, 2 SMAA.
const PRESETS: Dictionary = {
	"bajo": {"escala": 0.67, "escala_modo": 1, "aa": 1, "sombra_tam": 2048, "sombra_dist": 45.0, "cascadas": 2,
		"filtro_sombra": 0, "atlas_pos": 2048, "luces_sombra": 1, "ssao": false, "ssao_cal": 0, "ssil": false,
		"ssr": false, "reflejo": 0.0, "reflejo_cada": 1, "sol_blando": 0.0, "sdfgi": false, "volumetrica": false, "vol_tam": 48, "vol_prof": 48, "rayos_sol": true, "rayos_num": 8, "glow": true,
		"contacto": false, "pasto_densidad": 0.3, "pasto_dist": 25.0, "lod": 4.0, "particulas": 0.4, "decals": 32, "aniso": 2, "tex_mb": 96, "sondas": 0, "relieve": false},
	# MacBook Air M1: mitad de GPU que la GTX 1650 Super, sin ventilador y con la memoria compartida.
	"mac": {"escala": 0.7, "escala_modo": 4, "aa": 0, "sombra_tam": 2048, "sombra_dist": 50.0, "cascadas": 2,
		"filtro_sombra": 0, "atlas_pos": 2048, "luces_sombra": 1, "ssao": false, "ssao_cal": 0, "ssil": false,
		"ssr": false, "reflejo": 0.0, "reflejo_cada": 1, "sol_blando": 0.0, "sdfgi": false, "volumetrica": false, "vol_tam": 48, "vol_prof": 48, "rayos_sol": true, "rayos_num": 8, "glow": true,
		"contacto": false, "pasto_densidad": 0.4, "pasto_dist": 28.0, "lod": 3.0, "particulas": 0.6, "decals": 48, "aniso": 2, "tex_mb": 128, "sondas": 0, "relieve": false},
	"medio": {"escala": 0.77, "escala_modo": 2, "aa": 0, "sombra_tam": 2048, "sombra_dist": 65.0, "cascadas": 2,
		"filtro_sombra": 2, "atlas_pos": 2048, "luces_sombra": 2, "ssao": true, "ssao_cal": 1, "ssil": false,
		"ssr": true, "reflejo": 0.35, "reflejo_cada": 2, "sol_blando": 0.0, "sdfgi": false, "volumetrica": true, "vol_tam": 80, "vol_prof": 64, "rayos_sol": true, "rayos_num": 12, "glow": true,
		"contacto": false, "pasto_densidad": 0.6, "pasto_dist": 35.0, "lod": 2.0, "particulas": 0.7, "decals": 64, "aniso": 3, "tex_mb": 192, "sondas": 4, "relieve": false},
	"alto": {"escala": 0.85, "escala_modo": 2, "aa": 0, "sombra_tam": 4096, "sombra_dist": 70.0, "cascadas": 2,
		"filtro_sombra": 2, "atlas_pos": 4096, "luces_sombra": 4, "ssao": true, "ssao_cal": 2, "ssil": false,
		"ssr": true, "reflejo": 0.4, "reflejo_cada": 2, "sol_blando": 0.0, "sdfgi": false, "volumetrica": true, "vol_tam": 96, "vol_prof": 64, "rayos_sol": true, "rayos_num": 16, "glow": true,
		"contacto": true, "pasto_densidad": 0.85, "pasto_dist": 45.0, "lod": 1.0, "particulas": 1.0, "decals": 128, "aniso": 4, "tex_mb": 384, "sondas": 6, "relieve": true},
	"ultra": {"escala": 1.0, "escala_modo": 2, "aa": 0, "sombra_tam": 4096, "sombra_dist": 140.0, "cascadas": 4,
		"filtro_sombra": 3, "atlas_pos": 4096, "luces_sombra": 4, "ssao": true, "ssao_cal": 3, "ssil": true,
		"ssr": true, "reflejo": 0.5, "reflejo_cada": 1, "sol_blando": 0.5, "sdfgi": true, "volumetrica": true, "vol_tam": 128, "vol_prof": 96, "rayos_sol": true, "rayos_num": 24, "glow": true,
		"contacto": true, "pasto_densidad": 1.0, "pasto_dist": 70.0, "lod": 1.0, "particulas": 1.0, "decals": 256, "aniso": 4, "tex_mb": 512, "sondas": 8, "relieve": true},
}
## Orden pedido por el dueño: partículas, sombras lejanas, finura de la volumétrica y detalle chico (apagarla es lo último de todo); la resolución recién después
## (entre FIRST y el resto); y si con todo al mínimo no alcanza, lo demás.
const STEP_DOWN: Array = [["particulas", 0.55], ["sombra_tam", 2048], ["sombra_dist", 45.0], ["vol_tam", 48],
	["lod", 4.0], # <- FIRST
	["rayos_num", 8], ["sdfgi", false], ["ssil", false], ["reflejo", 0.25], ["ssr", false], ["contacto", false], ["ssao_cal", 1], ["filtro_sombra", 0],
	["luces_sombra", 2], ["ssao", false], ["reflejo", 0.0], ["escala_modo", 3], ["volumetrica", false]]
const FIRST := 5
const MIN_SCALE := 0.6

var espejo := RID() ## el reflejo del agua, si se está dibujando: su costo va aparte del de la pantalla
var preset: String = "alto"
var dynamic := true
var scale := 0.85
var _values: Dictionary = (PRESETS["alto"] as Dictionary).duplicate()
var _sum := 0.0
var _count := 0
var _fast_windows := 0
var _slow_windows := 0
var _step := 0
var _reduced: Array[Array] = []
var _spare := 0
var _cooldown := 2.0
var _last_usec := 0
var _blind := false ## La placa no informa sus tiempos.
var _patience := 16
var _since_up := 1000 ## Ventanas desde la última subida.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var settings := get_node_or_null(^"/root/SettingsService")
	if settings != null and settings.has_signal(&"changed"):
		settings.connect(&"changed", _on_setting)
	_from_settings()


func setting(key: String, default: Variant) -> Variant:
	var s := get_node_or_null(^"/root/SettingsService")
	if s == null:
		return default
	var v: Variant = null
	if s.has_method(&"get_value"):
		v = s.call(&"get_value", key)
	elif key in s:
		v = s.get(key)
	return default if v == null else v


func get_value(key: String) -> Variant:
	return _values.get(key)


func metal_real() -> bool:
	return int(_values["sondas"]) > 0


## `name`: bajo, medio, alto, ultra or auto.
func apply(name: String) -> void:
	if name == "auto" or not PRESETS.has(name):
		name = detect()
	preset = name
	_values = (PRESETS[name] as Dictionary).duplicate()
	scale = float(_values["escala"])
	_step = 0
	_reduced.clear()
	_spare = 0
	_fast_windows = 0
	_slow_windows = 0
	_count = 0
	_sum = 0.0
	_apply_values()


func detect() -> String:
	var gpu := RenderingServer.get_video_adapter_name().to_upper()
	for row: Array in GPU_TABLE:
		if gpu.contains(String(row[0])):
			return String(row[1])
	# Unknown card: start at "medio" and let the governor's measurements promote it.
	_autotune.call_deferred()
	return "medio"


func _autotune() -> void:
	await get_tree().create_timer(4.0).timeout
	var r := await benchmark(3.0)
	var gpu_ms := float(r.get("gpu_ms", 0.0))
	if preset != "medio":
		return # el jugador (o el medidor) eligió otra mientras tanto
	if gpu_ms > 0.0 and gpu_ms < 8.0:
		apply("alto")
	elif gpu_ms > 22.0:
		apply("bajo")


func _on_setting(section: StringName, key: StringName) -> void:
	if section != &"video":
		return
	if key in [&"calidad", &"resolucion_dinamica", &"vsync"]:
		_from_settings()
	elif key == &"view_distance":
		changed.emit()


func _from_settings() -> void:
	var wanted := String(setting("calidad", "auto"))
	dynamic = bool(setting("resolucion_dinamica", true))
	apply(wanted)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(setting("vsync", true)) else DisplayServer.VSYNC_DISABLED)


func _apply_values() -> void:
	var vp := get_viewport()
	var rid := vp.get_viewport_rid()
	var mode := int(_values["escala_modo"])
	vp.scaling_3d_mode = mode as Viewport.Scaling3DMode
	vp.scaling_3d_scale = scale
	vp.fsr_sharpness = 0.4
	vp.use_taa = false
	vp.screen_space_aa = int(_values["aa"]) as Viewport.ScreenSpaceAA
	vp.positional_shadow_atlas_size = int(_values["atlas_pos"])
	vp.mesh_lod_threshold = float(_values["lod"])
	RenderingServer.viewport_set_anisotropic_filtering_level(rid, int(_values["aniso"]) as RenderingServer.ViewportAnisotropicFiltering)
	RenderingServer.directional_shadow_atlas_set_size(int(_values["sombra_tam"]), true)
	# El filtro suave sortea sus muestras por píxel: solo queda liso si el escalado junta cuadros (FSR2, MetalFX temporal). Si no, es un tramado sobre la piel.
	var filter := (int(_values["filtro_sombra"]) if mode in [2, 4] else 0) as RenderingServer.ShadowQuality
	RenderingServer.directional_soft_shadow_filter_set_quality(filter)
	RenderingServer.positional_soft_shadow_filter_set_quality(filter)
	var ssao := int(_values["ssao_cal"]) as RenderingServer.EnvironmentSSAOQuality
	RenderingServer.environment_set_ssao_quality(ssao, int(ssao) < 3, 0.5, 2, 50.0, 300.0)
	RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_LOW, true, 0.5, 2, 50.0, 300.0)
	RenderingServer.environment_set_ssr_half_size(true)
	RenderingServer.environment_set_volumetric_fog_volume_size(int(_values["vol_tam"]), int(_values["vol_prof"]))
	RenderingServer.global_shader_parameter_set(&"g_pasto_dist", float(_values["pasto_dist"]))
	# Metal de verdad solo donde hay sondas de reflejo; sin ellas los shaders usan el valor viejo.
	RenderingServer.global_shader_parameter_set(&"g_metal", 1.0 if metal_real() else 0.0)
	RenderingServer.global_shader_parameter_set(&"g_relieve", 1.0 if bool(_values["relieve"]) else 0.0)
	_cooldown = 1.0
	changed.emit()


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	var frame := (now - _last_usec) / 1000.0
	_last_usec = now
	if not dynamic:
		return
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	var gpu := gpu_ms()
	# Metal puede no medir la GPU: ahí manda lo que tarda el cuadro, sin dejar que un tirón suelto pese de más.
	var cap := 1000.0 / clampf(Engine.max_fps if Engine.max_fps > 0 else 60, 30, 60)
	_blind = gpu <= 0.0
	_sum += minf(frame, cap * 2.0) if _blind else gpu
	_count += 1
	if _count < 30:
		return
	var avg := _sum / _count
	_sum = 0.0
	_count = 0
	_judge(avg, cap * 1.06 if _blind else cap * 0.93)


## Milisegundos de placa del último cuadro, con la parte que le toca al reflejo del agua.
func gpu_ms() -> float:
	var ms := RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
	if ms > 0.0 and espejo.is_valid():
		ms += RenderingServer.viewport_get_measured_render_time_gpu(espejo) / int(_values["reflejo_cada"])
	return ms


## Una ventana de 30 cuadros: `avg` ms contra `limit` ms.
func _judge(avg: float, limit: float) -> void:
	if avg > limit:
		_spare = 0
		if _since_up < 6: # el último intento de subir no aguantó: el próximo, más tarde (cada cambio de resolución es un tirón)
			_patience = mini(_patience * 2, 256)
		_since_up = 1000
		_fast_windows = 0
		var urgent := avg > limit * 1.35
		# Los pasos que en esta calidad ya están así o más baratos no gastan tiempo.
		while _step < STEP_DOWN.size() and _as_cheap(STEP_DOWN[_step][0], STEP_DOWN[_step][1]):
			_step += 1
		if _step >= FIRST and scale > MIN_SCALE + 0.001:
			_set_scale(scale - 0.05)
			return
		_slow_windows += 1
		# Se recuerda el valor real para restaurar en orden inverso.
		if (urgent or _slow_windows >= 2) and _step < STEP_DOWN.size():
			_slow_windows = 0
			var feature: String = STEP_DOWN[_step][0]
			_reduced.append([_step, feature, _values[feature]])
			_values[feature] = STEP_DOWN[_step][1]
			_step += 1
			_apply_values()
	else:
		_slow_windows = 0
		_since_up += 1
		_spare = _spare + 1 if not _blind and avg < limit * 0.78 else 0
		# Orden inverso: lo de después de la resolución, la resolución, y al final lo primero que se sacó.
		var late: bool = not _reduced.is_empty() and int(_reduced.back()[0]) >= FIRST
		var res_due := not late and scale < float(_values["escala"])
		if _spare >= 10 and not _reduced.is_empty() and not res_due:
			var restore: Array = _reduced.pop_back()
			_step = restore[0]
			_values[restore[1]] = restore[2]
			_spare = 0
			_apply_values()
			return
		if late and not _blind:
			return
		# A ciegas no se sabe cuánto sobra: se prueba subir de a poco, y cada vez con más espera.
		_fast_windows = _fast_windows + 1 if _blind or avg < limit * 0.8 else 0
		if _fast_windows >= (_patience if _blind else _patience / 4) and scale < 1.0:
			_fast_windows = 0
			_since_up = 0
			_set_scale(scale + 0.05)


## ¿El valor actual ya es igual o más barato que `target`? En "lod" más alto es menos detalle.
func _as_cheap(key: String, target: Variant) -> bool:
	if key == "lod":
		return float(_values[key]) >= float(target)
	return float(_values[key]) <= float(target)


func _set_scale(value: float) -> void:
	scale = clampf(value, MIN_SCALE, 1.0)
	get_viewport().scaling_3d_scale = scale
	_cooldown = 0.25


## Await it. Returns frames, avg_fps, low_1_fps, gpu_ms, cpu_ms, escala, preset, gpu.
func benchmark(seconds: float) -> Dictionary:
	var rid := get_viewport().get_viewport_rid()
	var frames: PackedFloat64Array = []
	var gpu := 0.0
	var cpu := 0.0
	var last := Time.get_ticks_usec()
	var end := last + int(seconds * 1000000.0)
	while last < end:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		last = now
		gpu += gpu_ms()
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid) + RenderingServer.get_frame_setup_time_cpu()
	var n := frames.size()
	if n == 0:
		return {}
	frames.sort()
	var total := 0.0
	for f in frames:
		total += f
	var worst := maxi(n / 100, 1)
	var low := 0.0
	for i in worst:
		low += frames[n - 1 - i]
	return {"frames": n, "min_fps": 1000.0 / maxf(frames[n - 1], 0.001), "avg_fps": 1000.0 * n / total, "low_1_fps": 1000.0 * worst / low, "gpu_ms": gpu / n,
		"cpu_ms": cpu / n, "escala": scale, "preset": preset, "gpu": RenderingServer.get_video_adapter_name()}
