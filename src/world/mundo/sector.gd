class_name Sector
extends Region
## Un cuadro de 256 m del mundo abierto, armado en un hilo a partir de MundoData: suelo, flora, agua, por dónde se camina,
## lugares y enemigos. Es una Region más para el resto del juego.

const T := 257 ## muestras por lado, una por metro
const M := 128.0
const TROZOS := 8 ## de 32 m por lado
const Lugares := preload("res://src/world/mundo/lugares.gd")
## Zonas hechas a mano: centro x, z y medio lado.
const MANO: Dictionary[StringName, Vector3] = {&"valle": Vector3(0, 0, 384), &"ciudad": Vector3(0, 928, 544),
	&"marjal": Vector3(-800, 928, 256), &"cordillera": Vector3(800, 928, 256)}
const ACANTILADO := {&"cordillera": 10, &"cumbres_eternas": 10, &"calcinadas": 12, &"dimension_vacio": 12}
const AGUA := {&"marjal": "agua_pantano", &"pantano_almas": "agua_pantano", &"cordillera": "agua_hielo", &"cumbres_eternas": "agua_hielo",
	&"archipielago": "agua_rio", &"sumergido": "agua"}
## Árboles (se elige por manchas), matas, sueltos y piedras de cada zona: [especie, probabilidad relativa, escala mín., máx.].
const FLORA := {
	&"valle": {"arbol": ["arbol_bosque_a", "arbol_haya", "arbol_bosque_b", "pino_tejo", "arbol_abedul", "arbol_fresno", "pino_alerce", "arbol_roble_viejo", "arbol_otono"],
		"mata": [["helecho", 5, 0.7, 1.3], ["arbusto_a", 2, 0.7, 1.3], ["arbusto_b", 2, 0.7, 1.3], ["flor_a", 2, 0.7, 1.1], ["tronco_caido", 0.25, 0.8, 1.2]],
		"roca": [["roca_a", 3, 0.6, 1.5], ["roca_h", 2, 0.6, 1.4], ["roca_musgo_a", 2, 0.7, 1.5], ["acantilado_b", 0.35, 0.6, 1.1]]},
	&"ciudad": {"arbol": ["arbol_arce", "arbol_fresno", "arbol_dorado", "arbol_alamo", "arbol_haya", "arbol_otono", "arbol_abedul"],
		"mata": [["arbusto_a", 3, 0.7, 1.2], ["helecho", 2, 0.6, 1.1], ["flor_b", 3, 0.7, 1.1], ["lavanda", 2, 0.8, 1.2], ["tocon", 0.4, 0.8, 1.2]],
		"roca": [["roca_g", 3, 0.6, 1.4], ["roca_d", 2, 0.6, 1.4], ["roca_a", 2, 0.6, 1.3]]},
	&"marjal": {"arbol": ["arbol_pantano_a", "arbol_mangle", "sauce", "arbol_pantano_b", "pino_cipres"],
		"mata": [["juncos", 6, 0.8, 1.4], ["hongo_a", 1, 0.8, 1.6], ["helecho", 2, 0.7, 1.2], ["raiz_a", 0.6, 0.8, 1.3]],
		"roca": [["roca_musgo_a", 3, 0.7, 1.5], ["roca_musgo_b", 2, 0.7, 1.4]]},
	&"cordillera": {"arbol": ["pino_nevado_a", "pino_nevado_b", "pino_cedro", "pino_torcido"],
		"mata": [["cristal_c", 1, 0.7, 1.4], ["tocon", 0.6, 0.8, 1.2], ["tronco_caido", 0.4, 0.8, 1.2]],
		"roca": [["roca_helada_a", 4, 0.7, 1.7], ["roca_helada_c", 3, 0.6, 1.5], ["cristal_a", 0.8, 0.8, 1.9], ["acantilado_helado", 0.5, 0.7, 1.4]]},
	&"desierto_cristal": {"arbol": ["arbol_muerto_c", "arbol_muerto_a", "pino_torcido"],
		"mata": [["cristal_c", 5, 0.7, 1.7], ["roca_e", 3, 0.6, 1.3], ["hierba_medicinal", 1, 0.8, 1.2]],
		"roca": [["cristal_a", 3, 0.9, 2.6], ["cristal_b", 3, 0.9, 2.6], ["roca_d", 3, 0.7, 1.9], ["roca_b", 1, 0.8, 1.6], ["acantilado_a", 0.6, 0.7, 1.5]]},
	&"cumbres_eternas": {"arbol": ["pino_nevado_b", "pino_nevado_a", "pino_cedro"],
		"mata": [["roca_e", 2, 0.6, 1.2], ["tocon", 0.5, 0.8, 1.2]],
		"roca": [["roca_helada_b", 3, 0.8, 1.9], ["roca_helada_a", 4, 0.8, 2.0], ["acantilado_helado", 1.4, 0.8, 1.9], ["cristal_c", 1, 0.8, 1.6]]},
	&"pantano_almas": {"arbol": ["arbol_mangle", "arbol_muerto_b", "arbol_pantano_b", "pino_cipres", "arbol_muerto_c", "sauce"],
		"mata": [["juncos", 5, 0.8, 1.5], ["hongo_b", 3, 0.8, 1.9], ["hongo_c", 2, 0.8, 1.8], ["raiz_a", 1.2, 0.9, 1.6], ["tronco_caido", 0.6, 0.8, 1.3]],
		"roca": [["hongo_gigante", 1.6, 0.6, 1.7], ["roca_musgo_c", 2, 0.7, 1.4], ["roca_musgo_b", 3, 0.7, 1.4]]},
	&"archipielago": {"arbol": ["cerezo", "arbol_dorado", "arbol_abedul", "cerezo", "arbol_joven", "sauce"],
		"mata": [["flor_a", 5, 0.8, 1.4], ["flor_b", 5, 0.8, 1.4], ["lavanda", 4, 0.8, 1.3], ["helecho", 3, 0.7, 1.2], ["girasol", 1, 0.8, 1.2]],
		"roca": [["roca_c", 3, 0.7, 1.6], ["acantilado_b", 0.9, 0.7, 1.5], ["cristal_c", 1, 0.8, 1.6]]},
	&"calcinadas": {"arbol": ["arbol_muerto_a", "arbol_muerto_b", "arbol_muerto_c"],
		"mata": [["roca_e", 4, 0.7, 1.5], ["tocon", 1.5, 0.8, 1.3], ["tronco_caido", 0.8, 0.8, 1.2]],
		"roca": [["roca_b", 3, 0.8, 2.0], ["roca_f", 3, 0.8, 1.9], ["roca_d", 3, 0.7, 1.7], ["acantilado_a", 1.2, 0.8, 1.8]]},
	&"sumergido": {"arbol": ["arbol_mangle", "arbol_muerto_c", "arbol_mangle"],
		"mata": [["juncos", 4, 0.8, 1.5], ["nenufar", 3, 0.8, 1.4], ["hongo_c", 1, 0.8, 1.4]],
		"roca": [["roca_musgo_a", 3, 0.8, 1.7], ["roca_musgo_c", 2, 0.8, 1.6], ["cristal_b", 1, 0.8, 1.9], ["acantilado_b", 0.6, 0.6, 1.2]]},
	&"dimension_vacio": {"arbol": ["arbol_muerto_c", "arbol_muerto_b"],
		"mata": [["cristal_c", 4, 0.8, 1.9], ["raiz_a", 1.5, 0.9, 1.6], ["roca_e", 2, 0.7, 1.3]],
		"roca": [["cristal_b", 3, 1.0, 2.8], ["cristal_a", 2, 1.0, 2.6], ["roca_f", 2, 0.8, 1.9], ["acantilado_a", 1, 0.8, 1.7]]},
}

static var PALETA: Array = MaterialLibrary.TERRAIN_COLORS.map(func(c: String) -> Color: return Color(c))
static var _ruido := _hacer_ruido(77, 0.045)
static var _manchas := _hacer_ruido(78, 0.011)

var sitio := Vector2i.ZERO


static func _hacer_ruido(semilla: int, frecuencia: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = semilla
	n.frequency = frecuencia
	n.fractal_octaves = 3
	return n

func clave_tex() -> StringName:
	return Mundo.ficha(position.x, position.z)

func _enter_tree() -> void:
	super()
	half = M

## Ya vino armado: nada que revisar pieza por pieza.
func settle() -> void:
	pass

## Metros hasta la zona a mano más cercana (negativo adentro) y cuál es.
static func hasta_mano(x: float, z: float) -> Array:
	var best := INF
	var who := &""
	for id in MANO:
		var q := MANO[id]
		var d := maxf(absf(x - q.x), absf(z - q.y)) - q.z
		if d < best:
			best = d
			who = id
	return [best, who]

static func _trozo_a_mano(ox: float, oz: float) -> bool:
	return hasta_mano(ox + 16.0, oz + 16.0)[0] < 0.0

## Un sector entero adentro de una zona a mano no hace falta.
static func vacio(k: Vector2i) -> bool:
	var c := Mundo.centro(k)
	for z in TROZOS:
		for x in TROZOS:
			if not _trozo_a_mano(c.x - M + x * 32.0, c.z - M + z * 32.0):
				return false
	return true


## Corre en un hilo: no toca el árbol.
static func armar(d: MundoData, k: Vector2i) -> Sector:
	var s := Sector.new()
	var c := Mundo.centro(k)
	s.sitio = k
	s.name = "Sector_%d_%d" % [k.x, k.y]
	s.region_id = d.zona_en(c.x, c.z)
	s.position = c
	s.half = M
	var t := _suelo(d, k, c, s.region_id)
	var land := Terrain.new()
	land.name = "Terrain"
	land.data = t
	s.add_child(land)
	var kit := RegionKit.new()
	kit.data = t
	kit.horneado = false
	kit.region = String(s.region_id)
	kit.rng.seed = hash(k)
	var here := Mundo.lugares_de(k)
	for p: Dictionary in here:
		s.add_child(Lugares.armar(kit, p, c))
	_sueltos(kit, s, k, c, here)
	if here.any(func(p: Dictionary) -> bool: return p.t == "aldea_barqueros"):
		s.add_child(Lugares.fauna(c))
	elif here.any(func(p: Dictionary) -> bool: return p.t == "aldea_turberos"):
		s.add_child(Lugares.fauna_turbal(c))
	elif here.any(func(p: Dictionary) -> bool: return p.t == "aldea_vidrieros"):
		s.add_child(Lugares.fauna_vidriera(c))
	elif here.any(func(p: Dictionary) -> bool: return p.t == "aldea_fundidores"):
		s.add_child(Lugares.fauna_costra(c))
	elif here.any(func(p: Dictionary) -> bool: return p.t == "aldea_callados"):
		s.add_child(Lugares.fauna_alud(c))
	elif here.any(func(p: Dictionary) -> bool: return p.t == "posta_eco"):
		var fauna := Fauna.new()
		fauna.name = "Fauna"
		fauna.flocks = PackedVector2Array([Vector2(-3000 - c.x, -1870 - c.z), Vector2(-2940 - c.x, -1970 - c.z)])
		s.add_child(fauna)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "ai_astillero"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(3200 - c.x, 4224 - c.z), Vector2(3115 - c.x, 4309 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "sl_salinas"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-3712 - c.x, 3712 - c.z), Vector2(-3797 - c.x, 3797 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "ml_aldea"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(1414 - c.x, 590 - c.z), Vector2(1566 - c.x, 557 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "bl_castillo"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-1648 - c.x, -928 - c.z), Vector2(-1568 - c.x, -816 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "pu_palacio"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-1648 - c.x, 4020 - c.z), Vector2(-1664 - c.x, 3884 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "rp_indiviso"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(235 - c.x, 3160 - c.z), Vector2(150 - c.x, 3200 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "fv_tala"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(3486 - c.x, -196 - c.z), Vector2(3548 - c.x, -238 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "mm_calle"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(990 - c.x, -2420 - c.z), Vector2(870 - c.x, -2370 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "kr_calesita"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-3706 - c.x, 960 - c.z), Vector2(-3626 - c.x, 936 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "vh_vivero"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(3252 - c.x, 2896 - c.z), Vector2(3288 - c.x, 2958 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "an_ciudad"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(2156 - c.x, 1444 - c.z), Vector2(2110 - c.x, 1520 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "hp_pueblo"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(896 - c.x, 1008 - c.z), Vector2(960 - c.x, 860 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "sn_pueblo"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-1396 - c.x, 906 - c.z), Vector2(-1318 - c.x, 800 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "pr_punta"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(716 - c.x, 2610 - c.z), Vector2(640 - c.x, 2748 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "cf_fuerte"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-2092 - c.x, -3010 - c.z), Vector2(-2112 - c.x, -2836 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "ts_teatro"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-121 - c.x, 1663 - c.z), Vector2(-194 - c.x, 1747 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "ht_huerta"):
		var aves := Fauna.new()
		aves.name = "Fauna"
		aves.flocks = PackedVector2Array([Vector2(-88 - c.x, 3968 - c.z), Vector2(-148 - c.x, 4048 - c.z)])
		s.add_child(aves)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "bn_aldea"):
		var aves_bn := Fauna.new()
		aves_bn.name = "Fauna"
		aves_bn.flocks = PackedVector2Array([Vector2(-896 - c.x, 384 - c.z), Vector2(-984 - c.x, 470 - c.z)])
		s.add_child(aves_bn)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "pm_pozo"):
		var aves_pm := Fauna.new()
		aves_pm.name = "Fauna"
		aves_pm.flocks = PackedVector2Array([Vector2(3712 - c.x, 1152 - c.z), Vector2(3628 - c.x, 1236 - c.z)])
		s.add_child(aves_pm)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "ao_patio"):
		var aves_ao := Fauna.new()
		aves_ao.name = "Fauna"
		aves_ao.flocks = PackedVector2Array([Vector2(1472 - c.x, 3520 - c.z), Vector2(1472 - c.x, 3392 - c.z)])
		s.add_child(aves_ao)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "ce_corona"):
		var aves_ce := Fauna.new()
		aves_ce.name = "Fauna"
		aves_ce.flocks = PackedVector2Array([Vector2(3520 - c.x, -2880 - c.z), Vector2(3490 - c.x, -2860 - c.z)])
		s.add_child(aves_ce)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "cv_plaza"):
		var aves_cv := Fauna.new()
		aves_cv.name = "Fauna"
		aves_cv.flocks = PackedVector2Array([Vector2(-2880 - c.x, -832 - c.z), Vector2(-2898 - c.x, -819 - c.z)])
		s.add_child(aves_cv)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "ir_patio"):
		var aves_ir := Fauna.new()
		aves_ir.name = "Fauna"
		aves_ir.flocks = PackedVector2Array([Vector2(-832 - c.x, 2496 - c.z), Vector2(-851 - c.x, 2492 - c.z)])
		s.add_child(aves_ir)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "fb_faro"):
		var aves_fb := Fauna.new()
		aves_fb.name = "Fauna"
		aves_fb.flocks = PackedVector2Array([Vector2(-2624 - c.x, 3008 - c.z), Vector2(-2611 - c.x, 3018 - c.z)])
		s.add_child(aves_fb)
	elif here.any(func(p: Dictionary) -> bool: return p.t == "lv_cantera"):
		var aves_lv := Fauna.new()
		aves_lv.name = "Fauna"
		aves_lv.flocks = PackedVector2Array([Vector2(1472 - c.x, 960 - c.z), Vector2(1456 - c.x, 951 - c.z)])
		s.add_child(aves_lv)
	var veg := Vegetation.new()
	veg.name = "Vegetation"
	veg.data = _flora(d, t, k, c, kit)
	s.add_child(veg)
	var grass := GrassField.new()
	grass.name = "GrassField"
	s.add_child(grass)
	var water := _agua(d, t, c, s.region_id)
	if water:
		s.add_child(water)
	s.add_child(_caminos(d, t, c))
	s.prepare()
	return s


static func _imagen(raw: PackedByteArray, from: Vector2i, n: int) -> Image:
	var out := PackedByteArray()
	for z in n:
		var row := clampi(from.y + z, 0, MundoData.N - 1) * MundoData.N
		if from.x >= 0 and from.x + n <= MundoData.N:
			out.append_array(raw.slice(row + from.x, row + from.x + n))
		else:
			for x in n:
				out.append(raw[row + clampi(from.x + x, 0, MundoData.N - 1)])
	return Image.create_from_data(n, n, false, Image.FORMAT_L8, out)

## De una muestra cada 4 m a una por metro, con el mismo recorte que el relieve.
static func _fina(img: Image, modo: Image.Interpolation) -> PackedByteArray:
	img.resize(img.get_width() * 4, img.get_height() * 4, modo)
	return img.get_region(Rect2i(9, 9, T, T)).get_data()

## Alto metro a metro: las muestras de 4 m suavizadas (cúbica) y un poco de grano.
static func relieve(d: MundoData, k: Vector2i) -> PackedFloat32Array:
	const SRC := 70
	var from := k * 64 - Vector2i(2, 2)
	var raw := PackedFloat32Array()
	raw.resize(SRC * SRC)
	for z in SRC:
		var row := clampi(from.y + z, 0, MundoData.N - 1) * MundoData.N
		for x in SRC:
			raw[z * SRC + x] = d.y_de(row + clampi(from.x + x, 0, MundoData.N - 1))
	var img := Image.create_from_data(SRC, SRC, false, Image.FORMAT_RF, raw.to_byte_array())
	img.resize(SRC * 4, SRC * 4, Image.INTERPOLATE_CUBIC)
	var out := img.get_region(Rect2i(9, 9, T, T)).get_data().to_float32_array()
	var c := Mundo.centro(k)
	for z in T:
		for x in T:
			out[z * T + x] += _ruido.get_noise_2d(c.x - M + x, c.z - M + z) * 0.28
	return out

static func _controles(t: TerrainData, ids: PackedByteArray, mix: PackedByteArray, side: int) -> void:
	var uses := PackedInt32Array()
	uses.resize(16)
	for i in ids.size():
		uses[ids[i] >> 4] += 255 - mix[i] / 2
		uses[ids[i] & 15] += mix[i] / 2
	var order := range(16)
	order.sort_custom(func(a: int, b: int) -> bool: return uses[a] > uses[b])
	var slot := PackedInt32Array()
	slot.resize(16)
	slot.fill(-1)
	t.layers = PackedInt32Array()
	for i in 8:
		t.layers.append(order[i])
		slot[order[i]] = i
	var maps: Array[PackedByteArray] = [PackedByteArray(), PackedByteArray()]
	if uses[order[8]] > 0:
		for i in range(8, 16):
			t.extra_layers.append(order[i])
			slot[order[i]] = i
		maps.append(PackedByteArray())
		maps.append(PackedByteArray())
	for m in maps.size():
		maps[m].resize(side * side * 4)
	for i in ids.size():
		var a := slot[ids[i] >> 4]
		var b := slot[ids[i] & 15]
		var part := mix[i] / 2
		if a >= 0:
			maps[a >> 2][i * 4 + (a & 3)] = 255 - part
		if b >= 0 and b != a:
			maps[b >> 2][i * 4 + (b & 3)] = part
		elif a >= 0:
			maps[a >> 2][i * 4 + (a & 3)] = 255
	t.control_a = ImageTexture.create_from_image(Image.create_from_data(side, side, false, Image.FORMAT_RGBA8, maps[0]))
	t.control_b = ImageTexture.create_from_image(Image.create_from_data(side, side, false, Image.FORMAT_RGBA8, maps[1]))
	if maps.size() == 4:
		for i in [2, 3]:
			t.extra_controls.append(ImageTexture.create_from_image(Image.create_from_data(side, side, false, Image.FORMAT_RGBA8, maps[i])))


static func _suelo(d: MundoData, k: Vector2i, c: Vector3, id: StringName) -> TerrainData:
	var t := TerrainData.new()
	t.size = T
	t.heights = relieve(d, k)
	_coser(d, t, c)
	# Conservar también los materiales minoritarios que cruzan hacia el vecino.
	var from := k * 64 - Vector2i(1, 1)
	const SRC := 66
	var ids := _imagen(d.suelo, from, SRC).get_data()
	var mix := _imagen(d.mezcla, from, SRC).get_data()
	_controles(t, ids, mix, SRC)
	t.control_rect = Rect2(Vector2(c.x, c.z) - Vector2.ONE * (M + 5.5), Vector2.ONE * SRC * 4.0)
	t.cliff = ACANTILADO.get(id, 5)
	var palette := _paleta_bioma(d, c, false)
	if palette.count(palette[4]) != palette.size():
		# Una muestra cada ocho metros. La primera y la última son comunes al vecino.
		var mask := Image.create_empty(33, 33, false, Image.FORMAT_RGB8)
		for z in 33:
			for x in 33:
				mask.set_pixel(x, z, _pesos_bioma(palette, x * 8 - M, z * 8 - M))
		t.cliff_blend = ImageTexture.create_from_image(mask)
	var wide := k * 64 - Vector2i(2, 2)
	t.grass = _fina(_imagen(d.pasto, wide, 70), Image.INTERPOLATE_BILINEAR)
	var shade := _imagen(d.bosque, wide, 70)
	shade.adjust_bcs(1.0, 1.0, 1.0)
	t.shade = _fina(shade, Image.INTERPOLATE_BILINEAR)
	for i in t.shade.size():
		t.shade[i] = 255 - t.shade[i] / 3
	# Color del suelo bajo el pasto y con qué suena cada paso.
	var big := _imagen(d.suelo, wide, 70).get_data()
	var tint := PackedByteArray()
	var kind := PackedByteArray()
	var big_mix := _imagen(d.mezcla, wide, 70).get_data()
	for i in big.size():
		var v := big[i]
		var col := (PALETA[v >> 4] as Color).lerp(PALETA[v & 15], big_mix[i] / 510.0)
		tint.append_array(PackedByteArray([mini(255, roundi(col.r / 0.29 * 127.0)), mini(255, roundi(col.g / 0.29 * 127.0)), mini(255, roundi(col.b / 0.165 * 127.0))]))
		kind.append([0, 0, 0, 0, 0, 1, 0, 1, 3, 3, 1, 0, 1, 0, 0, 1][v >> 4])
	var rgb := Image.create_from_data(70, 70, false, Image.FORMAT_RGB8, tint)
	t.tint = _fina(rgb, Image.INTERPOLATE_BILINEAR)
	t.surface = _fina(Image.create_from_data(70, 70, false, Image.FORMAT_L8, kind), Image.INTERPOLATE_NEAREST)
	_mojar(d, t, c)
	for z in TROZOS:
		for x in TROZOS:
			t.meshes.append(null if not t.holes.is_empty() and t.holes[z * TROZOS + x] else TerrainBaker.block(t, x * 32, z * 32, 32, 2))
	return t

## Contra una zona a mano, el suelo termina exactamente en su borde; adentro no hay nada.
static func _coser(d: MundoData, t: TerrainData, c: Vector3) -> void:
	const FUNDIDO := 14.0
	if hasta_mano(c.x, c.z)[0] > M + FUNDIDO:
		var close := false
		for id in MANO:
			var q := MANO[id]
			close = close or (absf(c.x - q.x) < q.z + M + FUNDIDO and absf(c.z - q.y) < q.z + M + FUNDIDO)
		if not close:
			return
	t.holes.resize(TROZOS * TROZOS)
	for z in TROZOS:
		for x in TROZOS:
			t.holes[z * TROZOS + x] = int(_trozo_a_mano(c.x - M + x * 32.0, c.z - M + z * 32.0))
	t.solid = t.heights.duplicate()
	for z in T:
		var wz := c.z - M + z
		for x in T:
			var wx := c.x - M + x
			var i := z * T + x
			var near: Array[Array] = [] # [metros, zona]: la más cercana se aplica última, su borde manda
			for id in MANO:
				var q := MANO[id]
				var dx := absf(wx - q.x) - q.z
				var dz := absf(wz - q.y) - q.z
				if dx > FUNDIDO or dz > FUNDIDO:
					continue
				near.append([Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length(), id])
				if dx < 0.0 and dz < 0.0:
					t.solid[i] = NAN
			if near.size() > 1:
				near.sort()
				near.reverse()
			for n in near:
				t.heights[i] = lerpf(_orilla(d, n[1], wx, wz), t.heights[i], smoothstep(0.0, FUNDIDO, n[0]))
			if not near.is_empty() and not is_nan(t.solid[i]):
				t.solid[i] = t.heights[i]

## Alto del borde de una zona a mano en el punto más cercano.
static func _orilla(d: MundoData, id: StringName, wx: float, wz: float) -> float:
	var q := MANO[id]
	var side := int(q.z) * 2 + 1
	var x := wx - q.x
	var z := wz - q.y
	var line := 0
	var at := 0.0
	if absf(x) >= absf(z):
		line = 2 if x < 0.0 else 3
		at = z
	else:
		line = 0 if z < 0.0 else 1
		at = x
	return (d.orillas[String(id)] as PackedFloat32Array)[line * side + clampi(roundi(at + q.z), 0, side - 1)]

static func _mojar(d: MundoData, t: TerrainData, c: Vector3) -> void:
	for z in range(0, T, 4):
		for x in range(0, T, 4):
			var level := d.agua_en(c.x - M + x, c.z - M + z)
			if level < -100.0:
				continue
			for dz in 4:
				for dx in 4:
					var i := mini(z + dz, T - 1) * T + mini(x + dx, T - 1)
					if t.heights[i] < level - 0.12:
						t.surface[i] = 4
						t.grass[i] = 0


# --- Flora ---

static func _flora(d: MundoData, t: TerrainData, k: Vector2i, c: Vector3, kit: RegionKit) -> VegData:
	var out := VegData.new()
	out.variada = true
	var lists: Dictionary = kit.veg
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([k, 5])
	var solid := not t.solid.is_empty()
	var put := func(species: String, x: float, z: float, y: float, scale: float) -> void:
		(lists.get_or_add(species, []) as Array).append_array([x, y, z, rng.randf() * TAU, scale])
	var claros: Array[Vector3] = [] # x, z, radio de cada lugar: adentro no crece nada suelto
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for p: Dictionary in Mundo.lugares_de(k + Vector2i(dx, dz)):
				var q := Vector3(p.x - c.x, p.z - c.z, p.r)
				if absf(q.x) < M + q.z and absf(q.y) < M + q.z:
					claros.append(q)
	# Completar al final las celdas parciales del este y sur, con otra semilla.
	# No desplazar los árboles existentes: su posición identifica las talas guardadas.
	const TREE_GAP := 5.6
	for pass_: Array in [[TREE_GAP, "arbol"], [5.2, "mata"], [15.0, "roca"], [TREE_GAP, "arbol", true]]:
		var gap: float = pass_[0]
		var edge := pass_.size() == 3
		var n := int(T / gap)
		if edge:
			rng.seed = hash([k, 5, "borde"])
			n = ceili(2.0 * M / gap)
		for iz in n:
			var first := n - 1 if edge and iz < n - 1 else 0
			for ix in range(first, n):
				var x := (ix + rng.randf()) * gap - M
				var z := (iz + rng.randf()) * gap - M
				var roll := rng.randf()
				var size := rng.randf()
				if absf(x) > M - 0.5 or absf(z) > M - 0.5:
					continue
				var taken := false
				for q in claros:
					if (x - q.x) * (x - q.x) + (z - q.y) * (z - q.y) < q.z * q.z:
						taken = true
						break
				if taken:
					continue
				var wx := c.x + x
				var wz := c.z + z
				var cell := clampi(int((wz - MundoData.Z0) / 4.0), 0, MundoData.N - 1) * MundoData.N + clampi(int((wx - MundoData.X0) / 4.0), 0, MundoData.N - 1)
				if edge and (d.bosque[cell] == 0 or (d.suelo[cell] >> 4) in [2, 7] or ((d.suelo[cell] & 15) in [2, 7] and d.mezcla[cell] > 0)):
					continue
				var wood := d.bosque[cell] / 255.0
				var i := t.index_at(x, z)
				if solid and is_nan(t.solid[i]):
					continue
				if edge and (t.surface[i] == 4 or t.normal_at(x, z).y < 0.8):
					continue
				var y := t.heights[i]
				var table: Dictionary = FLORA[_flora_de(d, wx, wz, rng.randf() + rng.randf() - 1.0, rng.randf() + rng.randf() - 1.0)]
				var wet := t.surface[i] == 4
				match pass_[1]:
					"arbol":
						if roll > wood * 0.72 or wet and not "arbol_mangle" in table.arbol:
							continue
						var kinds: Array = table.arbol
						var pick := int((_manchas.get_noise_2d(wx, wz) * 0.5 + 0.5) * kinds.size() * 1.6 + size * 1.5) % kinds.size()
						put.call(kinds[pick], x, z, y - 0.15, 0.8 + size * 0.6)
					"mata":
						var sow := 0.10 + wood * 0.5 + (0.12 if t.grass[i] > 90 else 0.0)
						if roll > sow:
							continue
						var row := _elegir(table.mata, rng)
						if wet != (row[0] in ["juncos", "nenufar"]) and (wet or row[0] == "nenufar"):
							continue
						if row[0] == "nenufar":
							y = d.agua_en(wx, wz)
							if y < -100.0:
								continue
						put.call(row[0], x, z, y - 0.04, lerpf(row[2], row[3], size))
					"roca":
						var steep := t.normal_at(x, z).y < 0.8
						if roll > (0.5 if steep else 0.17) or t.grass[i] == 0 and d.bosque[cell] == 0 and not steep and roll > 0.09:
							continue
						if d.suelo[cell] >> 4 == 2: # nada en el camino
							continue
						var row := _elegir(table.roca, rng)
						put.call(row[0], x, z, y - 0.3, lerpf(row[2], row[3], size * size))
	for species: String in lists:
		out.instances[species] = PackedFloat32Array(lists[species])
	return out

## Las especies de una zona se van metiendo en la vecina: cada planta mira qué zona hay a hasta 260 m, más seguido cerca.
## El río del Archipiélago corta: de un lado y del otro crece lo de cada lado.
static func _flora_de(d: MundoData, x: float, z: float, dx: float, dz: float) -> StringName:
	var here := d.zona_en(x, z)
	var there := d.zona_en(x + dx * 260.0, z + dz * 260.0)
	return here if &"archipielago" in [here, there] else there

static func _elegir(rows: Array, rng: RandomNumberGenerator) -> Array:
	var sum := 0.0
	for r: Array in rows:
		sum += float(r[1])
	var at := rng.randf() * sum
	for r: Array in rows:
		at -= float(r[1])
		if at <= 0.0:
			return r
	return rows[-1]


# --- Agua y caminos ---

# Los cuatro canales del color de vértice son pesos, no colores de pantalla.
const AGUA_PESOS := {
	"agua_rio": Color(1, 0, 0, 0),
	"agua_pantano": Color(0, 1, 0, 0),
	"agua_hielo": Color(0, 0, 1, 0),
	"agua": Color(0, 0, 0, 1)
}
const ROCA_PESOS := {5: Color(1, 0, 0), 10: Color(0, 1, 0), 12: Color(0, 0, 1)}
const FRANJA_BIOMA := 48.0 # metros a cada lado del límite, seis pasos de la malla


## Consultar los centros reales incluso si los sectores vecinos no están cargados.
## Extender el último sector en el perímetro del continente.
static func _paleta_bioma(d: MundoData, c: Vector3, agua: bool) -> PackedColorArray:
	var palette := PackedColorArray()
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var x := clampf(c.x + dx * M * 2, MundoData.X0 + M, MundoData.X0 + MundoData.LADO - M)
			var z := clampf(c.z + dz * M * 2, MundoData.Z0 + M, MundoData.Z0 + MundoData.LADO - M)
			var zone := d.zona_en(x, z)
			if agua:
				palette.append(AGUA_PESOS[AGUA.get(zone, "agua_rio")])
			else:
				palette.append(ROCA_PESOS[ACANTILADO.get(zone, 5)])
	return palette


## Coordenadas locales desde el centro. Los dos lados comparten el mismo peso
## en el borde y las cuatro esquinas convergen en la misma mezcla.
static func _pesos_bioma(palette: PackedColorArray, x: float, z: float) -> Color:
	var u := smoothstep(M - FRANJA_BIOMA, M + FRANJA_BIOMA, absf(x))
	var v := smoothstep(M - FRANJA_BIOMA, M + FRANJA_BIOMA, absf(z))
	var dx := -1 if x < 0 else 1
	var dz := -3 if z < 0 else 3
	var here := palette[4].lerp(palette[4 + dx], u)
	var other := palette[4 + dz].lerp(palette[4 + dx + dz], u)
	return here.lerp(other, v)


static func _agua(d: MundoData, t: TerrainData, c: Vector3, id: StringName) -> Node3D:
	const PASO := 8
	const N := 33
	var levels := PackedFloat32Array()
	var any := false
	for z in N:
		for x in N:
			var v := d.agua_en(c.x - M + x * PASO, c.z - M + z * PASO)
			levels.append(v)
			any = any or v > -100.0
	if not any:
		return null
	var palette := _paleta_bioma(d, c, true)
	var blend := palette.count(palette[4]) != palette.size()
	var weights := PackedColorArray()
	var colors := PackedColorArray()
	if blend:
		weights.resize(N * N)
		for z in N:
			for x in N:
				weights[z*N+x] = _pesos_bioma(palette, x * PASO - M, z * PASO - M)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for z in N - 1:
		for x in N - 1:
			var q := [z * N + x, z * N + x + 1, (z + 1) * N + x, (z + 1) * N + x + 1]
			if q.any(func(i: int) -> bool: return levels[i] < -100.0):
				continue
			if not t.solid.is_empty() and is_nan(t.solid[(z * PASO + 4) * T + x * PASO + 4]):
				continue
			var low := INF
			for dz in [0, 4, 8]:
				for dx in [0, 4, 8]:
					low = minf(low, t.heights[(z * PASO + dz) * T + x * PASO + dx])
			if low > levels[q[0]]:
				continue
			var a := verts.size()
			for i in 4:
				verts.append(Vector3(x * PASO + (i & 1) * PASO - M, levels[q[i]] - 0.03, z * PASO + (i >> 1) * PASO - M))
				normals.append(Vector3.UP)
				if blend:
					colors.append(weights[q[i]])
			indices.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
	if verts.is_empty():
		return null
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	if blend:
		arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = "Lamina"
	mi.mesh = mesh
	mesh.surface_set_name(0, "agua_biomas" if blend else AGUA.get(id, "agua_rio")) # MaterialLibrary viste cada superficie por su nombre
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var group := Node3D.new()
	group.name = "Agua"
	group.add_child(mi)
	return group

## Una grilla de 4 m con lo que se puede caminar: sin horneado, y los bordes de dos sectores coinciden justo.
static func _caminos(d: MundoData, t: TerrainData, c: Vector3) -> NavigationRegion3D:
	const PASO := 4
	const N := 65
	var nm := NavigationMesh.new()
	nm.cell_size = 0.4
	nm.cell_height = 0.2
	var index := PackedInt32Array()
	index.resize(N * N)
	index.fill(-1)
	var verts := PackedVector3Array()
	for z in N - 1:
		for x in N - 1:
			var corners := [[x, z], [x + 1, z], [x + 1, z + 1], [x, z + 1]]
			var lo := INF
			var hi := -INF
			for q: Array in corners:
				var h := t.heights[q[1] * PASO * T + q[0] * PASO]
				lo = minf(lo, h)
				hi = maxf(hi, h)
			if hi - lo > 4.4 or not t.solid.is_empty() and is_nan(t.solid[(z * PASO + 2) * T + x * PASO + 2]):
				continue
			if d.agua_en(c.x - M + x * PASO + 2, c.z - M + z * PASO + 2) - (lo + hi) * 0.5 > 1.1:
				continue
			var poly := PackedInt32Array()
			for q: Array in corners:
				var i: int = q[1] * N + q[0]
				if index[i] < 0:
					index[i] = verts.size()
					verts.append(Vector3(q[0] * PASO - M, t.heights[q[1] * PASO * T + q[0] * PASO] + 0.1, q[1] * PASO - M))
				poly.append(index[i])
			nm.add_polygon(poly)
	nm.vertices = verts
	var nav := NavigationRegion3D.new()
	nav.name = "Navegacion"
	nav.navigation_mesh = nm
	nav.use_edge_connections = false
	return nav


# --- Enemigos sueltos entre lugar y lugar ---

static func _sueltos(kit: RegionKit, s: Sector, k: Vector2i, c: Vector3, here: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([k, 9])
	for i in 2:
		var x := rng.randf_range(-105, 105)
		var z := rng.randf_range(-105, 105)
		var at := kit.data.index_at(x, z)
		if kit.data.surface[at] == 4 or kit.data.normal_at(x, z).y < 0.82 or hasta_mano(c.x + x, c.z + z)[0] < 60.0:
			continue
		if here.any(func(p: Dictionary) -> bool: return Vector2(p.x - c.x, p.z - c.z).distance_to(Vector2(x, z)) < 48.0):
			continue
		Lugares.patrulla(kit, s, "suelta_%d_%d_%d" % [k.x, k.y, i], x, z, c, rng.randi_range(2, 4))
