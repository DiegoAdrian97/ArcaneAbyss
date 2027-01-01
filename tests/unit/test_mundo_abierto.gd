extends "res://tests/test_case.gd"
## El mundo abierto: zonas pegadas, sin murallas, y una sola que obliga a volar.

const ZONAS: Array[StringName] = [&"desierto_cristal", &"cumbres_eternas", &"pantano_almas", &"archipielago", &"calcinadas", &"sumergido", &"dimension_vacio"]
const Lugares := preload("res://src/world/mundo/lugares.gd")


func test_datos_de_las_zonas() -> void:
	for id in ZONAS:
		var def := Database.get_def(&"region", id) as RegionDefinition
		ok(def != null and def.level_min < def.level_max, "%s: región" % id)
		ok(Database.get_def(&"loot", id) != null, "%s: botín" % id)
		ok(ResourceLoader.exists("res://data/region_ambiente/%s.tres" % id), "%s: ambiente" % id)
		var here: Array = Mundo.info().lugares.filter(func(p: Dictionary) -> bool: return p.b == String(id))
		ok(here.any(func(p: Dictionary) -> bool: return p.t == "santuario"), "%s: santuario" % id)
		ok(here.any(func(p: Dictionary) -> bool: return p.t == "jefe"), "%s: jefe" % id)
		ok(Continent.at(Mundo.puerta(id)) == id, "%s: se llega adentro" % id)
	for id: StringName in Lugares.GENTE:
		for e: String in Lugares.GENTE[id]:
			ok(Database.get_def(&"enemy", StringName(e)) != null, "%s: %s" % [id, e])
	for id: StringName in EnemyFactory.LORDS:
		var lord := Database.get_def(&"enemy", id) as EnemyDefinition
		for a: Dictionary in lord.attacks: # con una forma que no existe el golpe se anuncia pero nunca pega
			ok(StringName(a.shape) in [&"arc", &"area", &"nova"], "%s: %s" % [id, a.shape])
			ok(a.shape != &"nova" or float(a.range) <= float(a.radius) + 0.5, "%s: la onda llega a quien la dispara" % id)
		ok(lord != null and lord.boss and ResourceLoader.exists(lord.scene_path), "%s: jefe con cuerpo" % id)
		ok(String(id) in Lugares.JEFES.values(), "%s: tiene su lugar" % id)


## Inunda el mapa desde el valle por donde se puede caminar: se llega a todos los jefes menos al del archipiélago.
func test_se_llega_a_pie_a_todas_menos_una() -> void:
	const PASO := 8
	const N := 1024
	var d := Mundo.datos()
	var h := PackedFloat32Array()
	var ok_ := PackedByteArray()
	h.resize(N * N)
	ok_.resize(N * N)
	for z in N:
		for x in N:
			var i := z * N + x
			h[i] = d.y_de(z * 2 * MundoData.N + x * 2)
			var wx := MundoData.X0 + x * PASO
			var wz := MundoData.Z0 + z * PASO
			ok_[i] = int(d.agua_en(wx, wz) - h[i] < 1.6) # Mundo.HONDO
	var seen := PackedByteArray()
	seen.resize(N * N)
	var at: Callable = func(x: float, z: float) -> int: return int((z - MundoData.Z0) / PASO) * N + int((x - MundoData.X0) / PASO)
	var queue := PackedInt32Array([at.call(0, 300)])
	seen[queue[0]] = 1
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for step: int in [1, -1, N, -N]:
			var j := i + step
			if j < 0 or j >= N * N or seen[j] or not ok_[j] or absf(h[j] - h[i]) > PASO * 0.95:
				continue
			seen[j] = 1
			queue.append(j)
	for p: Dictionary in Mundo.info().lugares:
		if p.t in ["jefe", "santuario"]:
			var reached: bool = seen[at.call(p.x, p.z)] == 1
			eq(reached, p.b != "archipielago", "%s de %s en %d, %d" % [p.t, p.b, p.x, p.z])
	print("    a pie se llega al %.1f %% del mapa" % (100.0 * queue.size() / (N * N)))


func _armar(x: float, z: float) -> Sector:
	for species: String in Vegetation.SPECIES:
		Vegetation.model(species)
	return Sector.armar(Mundo.datos(), Mundo.clave(x, z))


func test_vecinos_sin_escalon() -> void:
	for q: Vector2 in [Vector2(-1500, -700), Vector2(3000, 1100), Vector2(0, 3500)]:
		var a := _armar(q.x, q.y)
		var b := _armar(q.x + 256.0, q.y)
		var worst := 0.0
		var edge := a.position.x + 128.0
		for i in range(-128, 129, 2):
			worst = maxf(worst, absf(a.height_at(edge, a.position.z + i) - b.height_at(edge, a.position.z + i)))
		ok(worst < 0.02, "escalón de %.3f m entre sectores en %s" % [worst, q])
		a.free()
		b.free()


## Todo el contorno de cada zona a mano, metro a metro: el suelo de afuera empieza justo donde termina el de adentro.
func test_contorno_de_las_zonas_a_mano() -> void:
	var made: Dictionary[Vector2i, Sector] = {}
	for id in Sector.MANO:
		var q := Sector.MANO[id]
		var land := load("res://assets/regions/%s/altura.res" % id) as TerrainData
		var worst := 0.0
		var steep := 0
		var total := 0
		for i in range(-int(q.z) + 4, int(q.z) - 3, 6):
			for side: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
				var edge := side * q.z + side.orthogonal() * i
				var world := edge + Vector2(q.x, q.y)
				if Sector.hasta_mano(world.x + side.x * 2.0, world.y + side.y * 2.0)[0] <= 0.0:
					continue # del otro lado hay otra zona a mano
				var k := Mundo.clave(world.x + side.x * 2.0, world.y + side.y * 2.0)
				if not made.has(k):
					made[k] = _armar(world.x + side.x * 2.0, world.y + side.y * 2.0)
				var s := made[k]
				var inside := land.height_at(edge.x, edge.y)
				worst = maxf(worst, absf(s.height_at(world.x, world.y) - inside))
				var out := s.height_at(world.x + side.x * 24.0, world.y + side.y * 24.0) if s.contains(world.x + side.x * 24.0, world.y + side.y * 24.0) else inside
				total += 1
				steep += int(absf(out - inside) > 22.0)
		ok(worst < 0.05, "%s: escalón de %.2f m en el borde" % [id, worst])
		ok(steep < total * 0.12, "%s: %d de %d puntos del borde siguen siendo pared" % [id, steep, total])
		print("    %s: costura %.3f m, paredes %d/%d" % [id, worst, steep, total])
	for s: Sector in made.values():
		s.free()


## Cada tipo de lugar se arma, con todos sus modelos y sin repetir identificadores.
func test_todos_los_lugares() -> void:
	var seen := {}
	var uids := {}
	for p: Dictionary in Mundo.info().lugares:
		var key := String(p.t) + String(p.get("j", ""))
		if seen.has(key):
			continue
		seen[key] = true
		var s := _armar(p.x, p.z)
		var spot: Node
		for c in s.get_children():
			if c.has_meta(&"lugar") and Lugares.ficha(c.get_meta(&"lugar")) == Lugares.ficha(p):
				spot = c
		ok(spot != null and spot.get_child_count() > 0, "%s: vacío" % key)
		if seen.has(s.sitio):
			s.free()
			continue
		seen[s.sitio] = true
		for n: Node in s.find_children("*", "", true, false):
			var id: Variant = n.get(&"uid") if n is Interactable else (n.get(&"spawner_id") if n is EnemySpawner else null)
			if id != null:
				ok(not uids.has(id), "%s: repite %s" % [key, id])
				uids[id] = true
		s.free()
	ok(seen.size() >= 80, "tipos de lugar: %d" % seen.size())


func test_plan_de_sectores() -> void:
	var at := Vector3(-1500, 0, -700)
	var have: Array = []
	for i in 80:
		var k := Mundo.plan(have, at, at, 300.0)[0]
		if k.x < 0:
			break
		have.append(k)
	ok(have.size() >= 9 and have.size() < 30, "alrededor: %d sectores" % have.size())
	eq(have[0], Mundo.clave(at.x, at.z), "primero el que pisás")
	eq(Mundo.plan(have, at, at, 300.0)[1], Vector2i(-1, -1), "quieto no se suelta nada")
	ok(Mundo.plan(have, at + Vector3(1200, 0, 0), at + Vector3(1200, 0, 0), 300.0)[1].x >= 0, "lejos sí")


func test_correr_no_roba_los_atajos() -> void:
	var c := GameSession.character
	var before := c.loadout.duplicate()
	var input := PlayerInput.new()
	c.loadout.erase(CharacterState.slot_at(22))
	ok(input._equipped(&"rapido_1"), "el 1 siempre")
	ok(not input._equipped(&"tecnica_23"), "Shift+1 vacío deja pasar el 1")
	c.loadout = before
	input.free()


## El suelo no cambia de golpe: de un metro al siguiente, los pesos de las capas se mueven poco, también entre sectores y contra las zonas a mano.
func test_suelo_sin_cortes() -> void:
	var weights := func(t: TerrainData, home: Vector2, at: Vector2) -> PackedFloat32Array:
		var rect := t.control_rect if t.control_rect.size != Vector2.ZERO else Rect2(home - Vector2.ONE * (t.size * 0.5), Vector2.ONE * t.size)
		var out := PackedFloat32Array()
		out.resize(16)
		for m in 2:
			var img := ((t.control_a if m == 0 else t.control_b) as ImageTexture).get_image()
			var p := ((at - rect.position) / rect.size * Vector2(img.get_size())).floor()
			var c := img.get_pixel(clampi(int(p.x), 0, img.get_width() - 1), clampi(int(p.y), 0, img.get_height() - 1))
			for k in 4:
				out[t.layers[m * 4 + k]] += c[k]
		return out
	var jump := func(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
		var sum := 0.0
		for k in 16:
			sum += absf(a[k] - b[k])
		return sum * 0.5
	for id in Sector.MANO:
		var q := Sector.MANO[id]
		var land := load("res://assets/regions/%s/altura.res" % id) as TerrainData
		var total := 0.0
		var n := 0
		for side: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			for i in range(-int(q.z) + 24, int(q.z) - 23, 32):
				var at := Vector2(q.x, q.y) + side * q.z + side.orthogonal() * i
				var out := at + side * 3.0
				var there: PackedFloat32Array
				var hand := &""
				for other in Sector.MANO:
					var o := Sector.MANO[other]
					if other != id and maxf(absf(out.x - o.x), absf(out.y - o.y)) < o.z:
						hand = other
				if hand != &"":
					there = weights.call(load("res://assets/regions/%s/altura.res" % hand), Vector2(Sector.MANO[hand].x, Sector.MANO[hand].y), out)
				else:
					var k := Mundo.clave(out.x, out.y)
					there = weights.call(Sector._suelo(Mundo.datos(), k, Mundo.centro(k), id), Vector2.ZERO, out)
				total += jump.call(weights.call(land, Vector2(q.x, q.y), at - side * 1.0), there)
				n += 1
		print("    %s: cambio medio de suelo en el borde %.2f" % [id, total / n])
		ok(total / n < 0.3, "%s: el suelo cambia de golpe en el borde (%.2f)" % [id, total / n])


func test_el_agua_de_las_zonas_nuevas_tiene_material() -> void:
	var lago: Array = Mundo.info().lagos[0]
	var s := _armar(lago[0], lago[1])
	var mi := s.get_node(^"Agua/Lamina") as MeshInstance3D
	MaterialLibrary.apply(s)
	ok(mi.get_surface_override_material(0) is ShaderMaterial, "lámina sin material de agua")
	s.free()


## La aldea de los barqueros: vecinos con sus puntos, objetivos de las misiones y las cinco manadas.
func test_aldea_de_los_barqueros() -> void:
	var s := _armar(Mundo.FIJOS[0].x, Mundo.FIJOS[0].z)
	var found := _hallados(s, "barqueros")
	for id: StringName in [&"jaulero", &"sanguijuela_reina", &"garza_hueso", &"campanero_ahogado", &"polilla_mortaja"]:
		ok(found.has(id), "falta la manada de %s" % id)
		ok(Database.get_def(&"enemy", id) != null, "%s: sin definición" % id)
	_vecinos_y_misiones(found, ["anacleta", "lucio", "benigno", "candelaria", "severino"],
		[&"p1_animas", &"p2_cuaderno", &"p3_raiz", &"ps1_redes", &"ps2_garzas"])
	s.free()


## El Turbal Hondo: la aldea de los turberos, sus cinco vecinos, misiones y las seis criaturas nuevas.
func test_turbal_hondo() -> void:
	var aldea: Dictionary = Mundo.FIJOS.filter(func(p: Dictionary) -> bool: return p.t == "aldea_turberos")[0]
	var s := _armar(aldea.x, aldea.z)
	var found := _hallados(s, "turbal")
	for id: StringName in [&"momio_turba", &"cavaturba", &"libelula_cirio", &"sapo_vejiga", &"anguila_lodo", &"tejedor_juncos"]:
		ok(found.has(id), "falta la manada de %s" % id)
		ok(Database.get_def(&"enemy", id) != null, "%s: sin definición" % id)
	_vecinos_y_misiones(found, ["rosaura", "odilon", "clotilde", "eleuterio", "baudilio"],
		[&"tb1_momios", &"tb2_relicario", &"tb3_silabas", &"tbs1_cirios", &"tbs2_vejigas"])
	s.free()


## La Vidriera del Espejismo: la aldea de los vidrieros, sus cinco vecinos, misiones y las ocho criaturas nuevas.
func test_vidriera_del_espejismo() -> void:
	var aldea: Dictionary = Mundo.FIJOS.filter(func(p: Dictionary) -> bool: return p.t == "aldea_vidrieros")[0]
	var s := _armar(aldea.x, aldea.z)
	var found := _hallados(s, "vidriera")
	for id: StringName in [&"vitralero", &"alacran_sal", &"culebra_duna", &"cernicalo_espejo", &"soplador_hueco", &"cangrejo_anfora",
			&"diapason_eco", &"basilisco_cuarzo"]:
		ok(found.has(id), "falta la manada de %s" % id)
		ok(Database.get_def(&"enemy", id) != null, "%s: sin definición" % id)
	_vecinos_y_misiones(found, ["celestina", "abundio", "filomena", "saturnino", "eusebia"],
		[&"vd1_espejos", &"vd2_arena", &"vd3_cantora", &"vds1_cana", &"vds2_anforas"])
	s.free()


## La Costra Negra: la aldea de los fundidores, sus cinco vecinos, misiones y las veinte criaturas nuevas.
func test_costra_negra() -> void:
	var aldea: Dictionary = Mundo.FIJOS.filter(func(p: Dictionary) -> bool: return p.t == "aldea_fundidores")[0]
	var s := _armar(aldea.x, aldea.z)
	var found := _hallados(s, "costra")
	for id: StringName in [&"yunquero", &"vagoneta_hambrienta", &"crisolero", &"pulga_ascua", &"moldero", &"fuelle_vivo", &"imantado",
			&"salamandra_mecha", &"buitre_ceniza", &"tenazon", &"esmeril_loco", &"zorro_tizne", &"tortuga_costra", &"carbonizado",
			&"arana_clavera", &"medusa_escoria", &"cigarra_fragua", &"novia_hollin", &"ciempies_eslabon", &"topo_basalto"]:
		ok(found.has(id), "falta la manada de %s" % id)
		ok(Database.get_def(&"enemy", id) != null, "%s: sin definición" % id)
	_vecinos_y_misiones(found, ["leocadia", "hermogenes", "casimiro", "ignacia", "petrona"],
		[&"cn1_moldes", &"cn2_fuelles", &"cn3_yunque", &"cns1_huevos", &"cns2_velo"])
	s.free()


## Todos los FIJOS de un barrio caen en un mismo sector, que se arma con fauna; devuelve lo que hay adentro.
func _hallados(s: Node, barrio: String) -> Dictionary:
	var found := {}
	var sectors: Dictionary[Vector2i, bool] = {}
	var barrios := {"cenit": ["nr_cielo", "nr_criba", "nr_aguja", "nr_vidrio", "nr_foco", "nr_techo", "nr_nudo", "nr_taza", "nr_plazoleta", "nr_pozo", "nr_escala", "nr_eje"],
		"junco": ["hj_greda", "hj_pozo", "hj_horno", "hj_nido", "hj_junco", "hj_azul", "hj_semilla", "hj_silbo", "hj_hilo", "hj_luz", "hj_fuelle", "hj_sauce"],
		"nubes": ["ln_anil", "ln_pinzas", "ln_plancha", "ln_lana", "ln_lavadero", "ln_manga", "ln_sal", "ln_hielo", "ln_vaho", "ln_hilo", "ln_mantel", "ln_rayo"],
		"violines": ["lv_veta", "lv_torno", "lv_foso", "lv_barniz", "lv_cantera", "lv_dedal", "lv_arce", "lv_sierra", "lv_tiza", "lv_prensa", "lv_caja", "lv_puente"],
		"faro": ["fb_oido", "fb_boyas", "fb_varadero", "fb_socorro", "fb_faro", "fb_coral", "fb_cabos", "fb_carta", "fb_luz", "fb_tono", "fb_vela", "fb_timon"],
		"imprenta": ["ir_quiosco", "ir_censura", "ir_rotativa", "ir_anuncios", "ir_patio", "ir_tinas", "ir_secado", "ir_lomos", "ir_placas", "ir_lupa", "ir_comas", "ir_cierre"],
		"colmenar": ["cv_cajon", "cv_velas", "cv_panal", "cv_olmo", "cv_plaza", "cv_cardal", "cv_prensa", "cv_humo", "cv_tul", "cv_frasco", "cv_brezo", "cv_careta"],
		"corona": ["ce_sonda", "ce_valvula", "ce_puerta", "ce_puente", "ce_corona", "ce_senales", "ce_mina", "ce_chimenea", "ce_fosa", "ce_torre", "ce_filtro", "ce_pozos"],
		"pozo": ["pm_boca", "pm_balanza", "pm_reloj", "pm_jarros", "pm_pozo", "pm_toldos", "pm_lagar", "pm_camino", "pm_ceca"],
		"lentes": ["ml_aldea", "ml_taller", "ml_cantera", "ml_lago", "ml_lente", "ml_galeria", "ml_pulidero", "ml_nido", "ml_camposanto"],
		"blason": ["bl_castillo", "bl_liza", "bl_canteria", "bl_tumba", "bl_tinas", "bl_yelmos", "bl_halconera", "bl_estanque", "bl_encina"],
		"resaca": ["pu_palacio", "pu_campamento", "pu_embarcadero", "pu_guardarropa", "pu_barca", "pu_glorieta", "pu_colina", "pu_jardin", "pu_cocinas"],
		"mitad": ["rp_indiviso", "rp_norte", "rp_portazo", "rp_noreste", "rp_medio", "rp_sur", "rp_cebolla", "rp_medianera", "rp_restos", "rp_aserradero", "rp_barca"],
		"pronostico": ["mm_oficina", "mm_calle", "mm_terraza", "mm_fiesta", "mm_parada", "mm_globo", "mm_busqueda", "mm_ojo", "mm_pararrayos", "mm_molinos"],
		"quema": ["fv_cuartel", "fv_villa", "fv_plaza", "fv_secadero", "fv_baldes", "fv_archivo", "fv_torre", "fv_tala", "fv_casa", "fv_polvorin"],
		"estatuas": ["kr_boleteria", "kr_carromatos", "kr_calesita", "kr_tiro", "kr_vuelta", "kr_carpa", "kr_autitos", "kr_tunel", "kr_sapo", "kr_deposito"],
		"siembra": ["vh_vivero", "vh_almacigos", "vh_invernadero", "vh_cerraduras", "vh_ojalera", "vh_hoyo", "vh_brocales", "vh_tapones", "vh_compostera", "vh_canas"],
		"mudanza": ["an_ciudad", "an_primera", "an_rastro", "an_cementerio", "an_quedada", "an_mar", "an_trastos", "an_corte", "an_horno", "an_cordel"],
		"helada": ["hp_pueblo", "hp_camara", "hp_laguna", "hp_tranquera", "hp_lazareto", "hp_aserrin", "hp_postres", "hp_termometro", "hp_posta", "hp_barranco"],
		"reclamo": ["sn_pueblo", "sn_muelle", "sn_puestos", "sn_campo", "sn_taller", "sn_orilla", "sn_tocones", "sn_reclamo", "sn_descanso", "sn_partida"],
		"via": ["pr_punta", "pr_cochera", "pr_agujas", "pr_viaducto", "pr_mesa", "pr_subestacion", "pr_letreros", "pr_durmientes", "pr_oficina", "pr_curva", "pr_cruce"],
		"contrafuerte": ["cf_fuerte", "cf_boca", "cf_cantera", "cf_potrero", "cf_garita", "cf_polvorin", "cf_cuna", "cf_caido", "cf_botas"],
		"aduana": ["ao_sello", "ao_llaves", "ao_juicio", "ao_sastre", "ao_patio", "ao_discos", "ao_canal", "ao_anden", "ao_paso", "ao_indice", "ao_horno", "ao_perchas"],
		"batan": ["bn_esquila", "bn_mazos", "bn_manta", "bn_lavadero", "bn_aldea", "bn_aguja", "bn_secado", "bn_nombre", "bn_trama"],
		"huerta": ["ht_surco", "ht_cobre", "ht_silo", "ht_flor", "ht_huerta", "ht_tetera", "ht_parra", "ht_riego", "ht_hilo"],
		"teatro": ["ts_luces", "ts_poleas", "ts_escena", "ts_ropa", "ts_teatro", "ts_foso", "ts_platea", "ts_ensayo", "ts_humo"],
		"salinas": ["sl_eras", "sl_noria", "sl_altar", "sl_loza", "sl_salinas", "sl_dedal", "sl_escuela", "sl_coro", "sl_cuentas"],
		"astillero": ["ai_grada", "ai_anclaje", "ai_puente", "ai_rosa", "ai_astillero", "ai_campana", "ai_velamen", "ai_osario", "ai_aduana"],
		"alud": ["aldea_callados", "villa_enterrada", "campanario_callado", "lengua_alud", "corral_lana", "plaza_munecos", "la_cordada", "dientes_hielo", "aliento_alud"],
		"eco": ["posta_eco", "carro_eco", "torre_eco", "archivo_eco", "prensa_eco", "apiario_eco", "corral_eco", "duelo_eco", "relevo_eco", "tribunal_eco"],
		"turbal": ["aldea_turberos", "cortaderos_turba", "relicario_turba", "nido_cirios", "pozo_vejigas", "zanja_anguilas", "juncal_tejedores"],
		"vidriera": ["aldea_vidrieros", "horno_sol", "osario_cantor", "aguja_cantora", "taller_hundido", "caravana_enterrada"],
		"costra": ["aldea_fundidores", "patio_moldes", "yunque_mayor", "colada_vieja", "fuelles_muertos", "cenizal_hondo", "escorial", "chimeneas_hollin", "boca_durmiente"]}
	for p: Dictionary in Mundo.FIJOS:
		var de := "barqueros"
		for b: String in barrios:
			if String(p.t) in barrios[b]:
				de = b
		if de == barrio:
			sectors[Mundo.clave(p.x, p.z)] = true
	eq(sectors.size(), 1, "%s: todo en un sector" % barrio)
	ok(s.get_node_or_null(^"Fauna") != null, "%s: animales" % barrio)
	return _dentro(s, found)


## Suma a `found` los vecinos, llegadas, marcas, objetivos y manadas que hay en un sector armado.
func _dentro(s: Node, found: Dictionary) -> Dictionary:
	for n: Node in s.find_children("*", "", true, false):
		if n is Npc:
			found[(n as Npc).npc_id] = true
		elif n is TriggerZone:
			found[(n as TriggerZone).reach_id] = true
		elif n is Marker3D:
			found[StringName(n.name)] = true
		elif n is QuestSpot:
			found[(n as QuestSpot).quest_id] = true
		elif n is EnemySpawner:
			for e in (n as EnemySpawner).enemy_ids:
				found[e] = true
	return found


func _vecinos_y_misiones(found: Dictionary, vecinos: Array, misiones: Array) -> void:
	for id: String in vecinos:
		ok(found.has(StringName(id)), "falta %s" % id)
		for r: Dictionary in (Database.get_def(&"npc", StringName(id)) as NpcDefinition).routine:
			ok(found.has(StringName(r.point)), "%s: sin punto %s" % [id, r.point])
	for q: StringName in misiones:
		for step: QuestStep in (Database.get_def(&"quest", q) as QuestDefinition).steps:
			if step.marker != &"":
				ok(found.has(step.marker), "%s/%s: marcador %s" % [q, step.id, step.marker])
			if step.type == &"interact" and not String(step.target).begins_with("charla_"):
				ok(found.has(step.target), "%s/%s: objetivo %s" % [q, step.id, step.target])


## Villa Callada: cinco vecinos, cinco misiones y las veinte criaturas que bajó el alud.
func test_alud_callado() -> void:
	var aldea: Dictionary = Mundo.FIJOS.filter(func(p: Dictionary) -> bool: return p.t == "aldea_callados")[0]
	var s := _armar(aldea.x, aldea.z)
	var found := _hallados(s, "alud")
	for id: StringName in [&"muneco_alud", &"trineo_astado", &"abrigo_vacio", &"cabra_cornisa", &"buho_nival",
			&"yak_cencerro", &"liebre_sorda", &"erizo_carambano", &"oso_techo", &"soga_perdida",
			&"esquiador_hondo", &"campana_muda", &"marmota_vigia", &"gusano_nieve", &"estufa_fria",
			&"farol_errante", &"ovillo_agujas", &"copo_errante", &"ventisquero_manos", &"cucu_helado"]:
		ok(found.has(id) and Database.get_def(&"enemy", id) != null, "falta la manada de %s" % id)
	_vecinos_y_misiones(found, ["olegario", "eudosia", "nicanor", "etelvina", "crisanta"],
		[&"cu1_umbrales", &"cu2_libro", &"cu3_toque", &"cus1_clavos", &"cus2_vellon"])
	s.free()


func test_posta_eco() -> void:
	var s := _armar(-3000, -1870)
	var found := _hallados(s, "eco")
	var golpes := {}
	for id: StringName in [&"rastreador_lacre", &"copista_hueco", &"lechuza_actas", &"polilla_margen", &"escribano_ciego", &"cizalla_andante", &"tintero_errante", &"mordaza_tipo", &"avispon_cera", &"panalero", &"babosa_miel", &"ciervo_timbres", &"liebre_plica", &"galgo_hilo", &"corneja_luto", &"velon_duelo", &"sepulturero_sobres", &"rueda_relevo", &"caracol_buzon", &"grillo_clave", &"notario_final", &"sello_real"]:
		ok(found.has(id), "falta %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"postal", "golpe del correo")
			golpes[ataque.fx] = true
	eq(golpes.size(), 44, "golpes distintos")
	_vecinos_y_misiones(found, ["alda", "beltran", "nereida", "cosme", "bruna"],
		[&"eco_sacos", &"eco_prensa", &"eco_padron", &"eco_cera", &"eco_relevo"])
	s.free()


func test_astillero_inverso() -> void:
	var s := _armar(3200, 4224)
	var found := _hallados(s, "astillero")
	var maniobras := {}
	for id: StringName in [&"proa_huerfana", &"teredo_lunar", &"sierra_sorda", &"cabrestante_viudo", &"ancla_hambre",
			&"grillete_gemelo", &"vigia_inverso", &"almirante_hueco", &"timon_suelto", &"aguja_boreal",
			&"rosa_hendida", &"buzo_seco", &"raya_bodega", &"farol_abismal", &"gaviota_clavos",
			&"cometa_jarcia", &"vela_despierta", &"carena_hueso", &"cajon_naufrago", &"boya_funebre"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "casco propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"aparejo", "maniobra del astillero")
			maniobras[ataque.fx] = true
	eq(maniobras.size(), 40, "maniobras distintas")
	_vecinos_y_misiones(found, ["lidia", "remo", "sila", "nadir", "maura"],
		[&"ai_quilla", &"ai_lastre", &"ai_rol", &"ai_rumbo", &"ai_aire"])
	s.free()


func test_salinas_del_llanto() -> void:
	var s := _armar(-3712, 3712)
	var found := _hallados(s, "salinas")
	var maniobras := {}
	for id: StringName in [&"rastrillo_ciego", &"ostra_huerfana", &"alfiler_rojo", &"noria_sedienta", &"cantaro_mudo",
			&"sifon_vivo", &"recaudador_lagrimas", &"madre_salmuera", &"pez_exvoto", &"salamanquesa_azul",
			&"caracola_tono", &"ermitanio_dedal", &"pepino_marfil", &"estrella_manca", &"pez_lagrima",
			&"manta_de_cal", &"esponja_fiebre", &"basilica_coral", &"garrafa_perlas", &"bogavante_reloj"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"marea", "maniobra de las salinas")
			maniobras[ataque.fx] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["salma", "dario", "irene", "milo", "yara"],
		[&"sl_grano", &"sl_cauce", &"sl_deuda", &"sl_tono", &"sl_dedal"])
	s.free()


func test_teatro_de_las_sombras() -> void:
	var s := _armar(-121, 1663)
	var found := _hallados(s, "teatro")
	var maniobras := {}
	for id: StringName in [&"candileja_fugaz", &"telonero_roto", &"farandula_doble", &"tramoya_violin", &"contrapeso_seda",
			&"nudo_italiano", &"aplauso_hueco", &"primera_sombra", &"dama_abanico", &"sastre_mimbre",
			&"percha_curva", &"fagot_viudo", &"timbal_parche", &"clave_de_pico", &"platea_dentada",
			&"monoculo_iris", &"boletero_cobre", &"libreto_suelto", &"escotilla_mimo", &"mascara_humo"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "títere propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"foco", "maniobra del teatro")
			maniobras[ataque.fx] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["irina", "justo", "perla", "polo", "marta"],
		[&"ts_mecha", &"ts_cuerda", &"ts_bis", &"ts_bota", &"ts_silencio"])
	s.free()


func test_huerta_del_trueno() -> void:
	var s := _armar(-88, 3968)
	var found := _hallados(s, "huerta")
	var maniobras := {}
	for id: StringName in [&"rabanito_rayo", &"espiga_granizo", &"lima_rodante", &"pararrayos_tuerto", &"veleta_loca",
			&"poste_raices", &"granero_errante", &"espantacielo", &"nube_semilla", &"abeja_cobre",
			&"pistilo_electrico", &"taza_tempestad", &"cucharon_cielo", &"caldera_rocio", &"comadreja_vid",
			&"oruga_siete", &"racimo_ojo", &"regadera_noche", &"azadon_fugitivo", &"barrilete_nimbo"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "fruto propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"circuito", "circuito de la huerta")
			maniobras[ataque.fx] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["tula", "siro", "cora", "nela", "dante"],
		[&"ht_brote", &"ht_cable", &"ht_techo", &"ht_polen", &"ht_infusion"])
	s.free()


func test_batan_de_la_niebla() -> void:
	var s := _armar(-896, 384)
	var found := _hallados(s, "batan")
	var maniobras := {}
	for id: StringName in [&"cordero_vaho", &"esquila_larga", &"tijereta_lana", &"mazo_tierno", &"leva_de_molino",
			&"rata_jabon", &"manton_viuda", &"devanadora_madre", &"ovillo_fatuo", &"lavandera_agua",
			&"sapo_azulete", &"alfiletero_erizo", &"bobina_mellada", &"costurero_flaco", &"golondrina_nudo",
			&"sabanon", &"sombrero_fieltro", &"estopa_blanda", &"huso_espiral", &"lanzadera_rota"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"recuerdo", "habilidad propia")
			maniobras[ataque.fx] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["adela", "leon", "luna", "mica", "nico"],
		[&"bn_lana", &"bn_mazos", &"bn_memoria", &"bn_azul", &"bn_zurcido"])
	s.free()


func test_pozo_de_los_minutos() -> void:
	var s := _armar(3712, 1152)
	var found := _hallados(s, "pozo")
	var maniobras := {}
	for id: StringName in [&"baldista", &"torno_solar", &"avispa_aljibe", &"pesador_ayer", &"escudilla_tiempo",
			&"polvo_azul", &"custodia_siesta", &"rey_instante", &"escriba_duna", &"iguana_jarro",
			&"alacran_grifo", &"abanico_sed", &"cuerda_danza", &"toldo_plegado", &"uva_piedra",
			&"mirlo_ocre", &"acordeon_duna", &"alfombra_larga", &"lagarto_clepsidra", &"moneda_ultima"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"minutero", "habilidad propia")
			maniobras[ataque.fx] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["mora", "yago", "elisa", "maite", "anibal"],
		[&"pm_asa", &"pm_pesos", &"pm_instante", &"pm_grifo", &"pm_soplo"])
	s.free()


## El Mirador de las Lentes: un bloque de 2 x 2 sectores con nueve lugares, cinco vecinos,
## cinco misiones y veinte criaturas de vidrio, cada una con su cuerpo y sus dos destellos.
func test_mirador_de_las_lentes() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("ml_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [21, 22] and k.y in [14, 15], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [21, 22]:
		for kz: int in [14, 15]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "lentes: animales en la aldea")
	var golpes := {}
	for id: StringName in [&"copia_tallador", &"copia_nino", &"lupa_andante", &"prisma_reptante", &"anteojo_largo",
			&"polilla_aurora", &"cuarzo_bruto", &"muela_suelta", &"buril_saltarin", &"reflejo_tardio",
			&"zorro_facetado", &"ciervo_vitral", &"halo_errante", &"ojo_buey", &"aurora_caida",
			&"gota_lente", &"caracol_espiral", &"garza_escarcha", &"velo_pulidor", &"marco_vacio"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "talla propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"lente", "destello del mirador")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["genaro", "florinda", "socorro", "olimpia", "teodoro"],
		[&"ml1_copias", &"ml2_cuaderno", &"ml3_velo", &"mls1_ojo", &"mls2_muelas"])


## El Contrafuerte: la fortaleza de las Cumbres y sus ocho lugares, en un bloque de 2 × 2.
func test_contrafuerte() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("cf_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [7, 8] and k.y in [1, 2], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [7, 8]:
		for kz: int in [1, 2]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "contrafuerte: aves en el fuerte")
	var golpes := {}
	for id: StringName in [&"hombro_cantera", &"gato_tornillo", &"arco_andante", &"gargola_desague", &"caracol_garita",
			&"mula_canto", &"plomada_viva", &"ballesta_zancuda", &"tambor_ordenes", &"mariscal_pedestal",
			&"ariete_escarabajo", &"centinela_perdido", &"gallo_diana", &"marmita_brava", &"empujador_hondo",
			&"botas_huerfanas", &"andamio_suelto", &"quirquincho_canon", &"estandarte_jirones", &"murcielago_cerrojo"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"contrafuerte", "golpe del contrafuerte")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["griselda", "casto", "leopoldo", "ciriaco", "praxedes"],
		[&"co1_puntales", &"co2_santo_y_sena", &"co3_relevo", &"cos1_rancho", &"cos2_botas"])


## El Castillo sin Blasón: la fortaleza del Valle y sus ocho lugares, en un bloque de 2 × 2.
func test_blason() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("bl_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [9, 10] and k.y in [8, 9], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [9, 10]:
		for kz: int in [8, 9]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "blasón: aves en el castillo")
	var golpes := {}
	for id: StringName in [&"leon_rampante", &"grifo_tenante", &"unicornio_barda", &"aguila_bicefala", &"jabali_defensa",
			&"oso_collarin", &"guiverno_anudado", &"bicha_coronada", &"delfin_ondeado", &"cisne_cadena",
			&"lis_errante", &"mirleta_sembrada", &"torre_donjonada", &"brazo_armado", &"arbol_arrancado",
			&"sol_figurado", &"creciente_volteado", &"yelmo_lambrequin", &"pantera_jironada", &"avestruz_herradura"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"blason", "golpe del blasón")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["urraca", "fadrique", "gertrudis", "nuno", "jimena"],
		[&"bl1_sin_campo", &"bl2_el_cincel", &"bl3_un_campo", &"bls1_cinco_tinas", &"bls2_la_yegua"])


## El Palacio de la Última Pieza: la fortaleza del Reino Sumergido y sus ocho lugares, en un bloque de 2 × 2.
func test_ultima_pieza() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("pu_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [9, 10] and k.y in [28, 29], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [9, 10]:
		for kz: int in [28, 29]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "palacio: aves en un solo sector")
	var golpes := {}
	for id: StringName in [&"arana_caireles", &"pulpo_candelabro", &"cangrejo_sopera", &"raya_alfombra", &"morena_cortina",
			&"lacayo_percha", &"caballito_trono", &"langosta_clavecin", &"chelo_espada", &"medusa_mirinaque",
			&"pez_abanico", &"tortuga_mesa", &"lenguado_espejo", &"pareja_vals", &"nautilo_gramofono",
			&"copa_anemona", &"morsa_mayordomo", &"globo_polvera", &"biombo_caminante", &"armario_ballenato"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"resaca", "golpe de resaca")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["matilde", "teofilo", "berta", "eufemia", "gaspar"],
		[&"pu1_invitacion", &"pu2_atriles", &"pu3_ultima_pieza", &"pus1_cubiertos", &"pus2_aire"])


func test_alcazar_repartido() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("rp_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [16, 17] and k.y in [25, 26], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [16, 17]:
		for kz: int in [25, 26]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "alcázar: aves en un solo sector")
	var golpes := {}
	for id: StringName in [&"alambrado_errante", &"balanza_zancuda", &"buey_yugo", &"caballo_carretilla", &"carreta_coja",
			&"ciempies_tablones", &"colchon_dividido", &"escalera_huerfana", &"gallina_inventario", &"grulla_escritura",
			&"guante_zurdo", &"hormiga_mudanza", &"llave_sin_puerta", &"media_armadura", &"metro_plegable",
			&"mojon_caminante", &"murcielago_paraguas", &"perro_tironeado", &"puerta_sin_llave", &"torta_repartida"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"mitad", "golpe de mitad")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["sabina", "ramiro", "renata", "amilcar", "lisandro"],
		[&"rp1_media_palabra", &"rp2_no_cierra", &"rp3_la_raya", &"rps1_media_cama", &"rps2_acuse"])


func test_manana_mejora() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("mm_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [19, 20] and k.y in [2, 3], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [19, 20]:
		for kz: int in [2, 3]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "mañana mejora: aves en un solo sector")
	ok(Mundo.datos().agua_en(920, -2358) < -100.0, "mañana mejora no está en el agua")
	var golpes := {}
	for id: StringName in [&"anemometro_brincon", &"manga_hambrienta", &"rana_de_frasco", &"tero_pluviometro", &"paraguas_dado_vuelta",
			&"oveja_cumulo", &"carpa_desarmada", &"barrilito_fiel", &"ciempies_pararrayos", &"reposera_mordelona",
			&"cocodrilo_acordeon", &"altavoz_pregonero", &"buzon_lleno", &"saltamontes_esqui", &"globo_sonda",
			&"topo_sinfin", &"osa_estufa", &"pavo_almanaque", &"casilla_de_persianas", &"temporal_clavado"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"pronostico", "golpe de pronostico")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["abril", "primitivo", "nieves", "bonifacio", "serena"],
		[&"mm1_buen_tiempo", &"mm2_la_busqueda", &"mm3_el_parte_de_hoy", &"mms1_treinta_y_nueve_sombrillas", &"mms2_para_cuando_aclare"])


func test_fuego_viejo() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("fv_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [28, 29] and k.y in [11, 12], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [28, 29]:
		for kz: int in [11, 12]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "fuego viejo: aves en un solo sector")
	ok(Mundo.datos().agua_en(3248, -288) < -100.0, "fuego viejo no está en el agua")
	var golpes := {}
	for id: StringName in [&"autobomba_desbocada", &"manguera_suelta", &"hidrante_guardian", &"casco_ermitano", &"cadena_baldes",
			&"plancha_brasas", &"pava_silbadora", &"brasero_zancudo", &"palmatoria_insomne", &"toscano_olvidado",
			&"fosforera_rapida", &"sirena_manivela", &"pajaro_hacha", &"dalmata_hollin", &"caldera_rinoceronte",
			&"cortina_encendida", &"olla_rebalsada", &"matafuegos_hormiguero", &"canita_voladora", &"casa_retama"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"quema", "golpe de quema")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["obdulia", "eladio", "aparicio", "candela", "fulgencio"],
		[&"fv1_sin_novedad", &"fv2_los_cinco_focos", &"fv3_fuego_extinguido", &"fvs1_arroz_con_leche", &"fvs2_una_sola_canita"])


func test_la_kermes_de_la_ultima_rifa() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("kr_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [1, 2] and k.y in [16, 17], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [1, 2]:
		for kz: int in [16, 17]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "kermés: aves en un solo sector")
	ok(Mundo.datos().agua_en(-3552, 840) < -100.0, "la kermés no está en el agua")
	var golpes := {}
	for id: StringName in [&"caballito_desbocado", &"pato_hojalata", &"globo_rencoroso", &"copo_pegajoso", &"pochoclera_furiosa",
			&"payaso_resorte", &"zancudo_feria", &"pulpo_sillas", &"autito_chocador", &"ruleta_tramposa",
			&"cabezudo_bailon", &"pez_bolsita", &"sapo_tejero", &"gusano_loco", &"campanazo_forzudo",
			&"guirnalda_viva", &"cartel_asomado", &"mono_platillero", &"peluche_remendado", &"premio_mayor"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"estatuas", "golpe de estatuas")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["fausto", "ubaldo", "mirta", "herculano", "edelmira"],
		[&"kr1_hoy_se_sortea", &"kr2_una_caja_con_monio", &"kr3_la_ultima_rifa", &"krs1_huelga_de_patos", &"krs2_no_nos_bajen"])


func test_el_vivero_de_huecos() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("vh_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [28, 29] and k.y in [23, 24], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [28, 29]:
		for kz: int in [23, 24]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "vivero: aves en un solo sector")
	ok(Mundo.datos().agua_en(3258, 2914) < -100.0, "el vivero no está en el agua")
	var golpes := {}
	for id: StringName in [&"chancha_alcancia", &"quena_enroscada", &"horma_ratonera", &"tucan_podador", &"picaflor_sacabocado",
			&"brocal_errante", &"vizcacha_cuevera", &"migala_tapadera", &"lamprea_flotante", &"bejin_hinchado",
			&"almaciguera_inquieta", &"jardinero_sin_cara", &"hortelana_mayor", &"nepente_goloso", &"floripondio_ronco",
			&"bicho_canuto", &"carpintero_taladro", &"manzana_agusanada", &"perforadora_mordedora", &"remolino_podas"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"siembra", "golpe de siembra")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["bernarda", "jovita", "evelio", "ovidio", "pancracio"],
		[&"hv1_semilla_de_nada", &"hv2_un_remedio_cada_uno", &"hv3_el_brocal", &"hvs1_tres_en_linea", &"hvs2_una_nota_menos"])


func test_la_andariega() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("an_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [24, 25] and k.y in [17, 18], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [24, 25]:
		for kz: int in [17, 18]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "andariega: aves en un solo sector")
	ok(Mundo.datos().agua_en(2156, 1456) < -100.0, "la ciudad no está en el agua")
	var golpes := {}
	for id: StringName in [&"jerbo_balde", &"dromedario_azotea", &"fenec_teja", &"hornero_nido", &"lombriz_desague",
			&"saltamontes_escuadra", &"tero_estaca", &"muro_rezagado", &"capataz_primero", &"peon_arena",
			&"zaranda_hambrienta", &"batea_revuelta", &"cal_viva", &"hiena_escombro", &"suricata_nivel",
			&"hormiguero_rodillo", &"mecedora_dejada", &"fuente_cansada", &"cardon_maceta", &"termita_viga"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"mudanza", "golpe de mudanza")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["eduviges", "meliton", "transito", "quiteria", "rosendo"],
		[&"an1_cinco_ladrillos", &"an2_un_dedo", &"an3_la_vuelta_entera", &"ans1_calle_larga_14", &"ans2_sin_escuadra"])


func test_el_hielo_prometido() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("hp_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [19, 20] and k.y in [16, 17], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [19, 20]:
		for kz: int in [16, 17]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "hielo: aves en un solo sector")
	var golpes := {}
	for id: StringName in [&"pinguino_sifon", &"flamenco_termometro", &"alce_serrador", &"narval_punzon", &"foca_barril",
			&"oso_escarchero", &"langostino_pica", &"repartidor_vacio", &"abejorro_granizo", &"barquillo_zancudo",
			&"bolsa_fiebre", &"dama_compresas", &"frasco_tos", &"armino_aserrin", &"pangolin_rallador",
			&"sorbetera_loca", &"gloton_granizado", &"budin_temblon", &"mamut_nevera", &"carro_hielero"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"helada", "golpe de helada")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["ildefonsa", "romulo", "hipolita", "telesforo", "bautista"],
		[&"hp1_cien_barras", &"hp2_el_remito", &"hp3_fiebre_terminada", &"hps1_mil_doscientos_postres", &"hps2_una_cucharita"])


func test_los_senuelos() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("sn_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [10, 11] and k.y in [16, 17], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [10, 11]:
		for kz: int in [16, 17]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "señuelos: aves en un solo sector")
	var golpes := {}
	for id: StringName in [&"pato_senuelo", &"ganso_trapo", &"garza_plana", &"perro_cobrador", &"escopeta_zancuda",
			&"bote_emboscado", &"reclamo_ronco", &"juncal_andante", &"rana_trompo", &"carpa_cuchara",
			&"nasa_hambrienta", &"coipo_formon", &"mosquito_barreno", &"vecino_sin_pintar", &"martin_plomada",
			&"tortuga_tocon", &"anguila_viruta", &"trofeo_ofendido", &"cangrejo_cepillo", &"carpincho_tablon"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"reclamo", "golpe de reclamo")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["domitila", "isidro", "nicasia", "eustaquio", "leonor"],
		[&"sn1_luz_de_enfrente", &"sn2_cuarenta_anillos", &"sn3_noche_del_reclamo", &"sns1_una_cana", &"sns2_que_pique_algo"])


func test_punta_de_rieles() -> void:
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("pr_"):
			var k := Mundo.clave(p.x, p.z)
			ok(k.x in [18, 19] and k.y in [22, 23], "%s: fuera del bloque" % p.t)
	var found := {}
	var animales := 0
	for kx: int in [18, 19]:
		for kz: int in [22, 23]:
			var c := Mundo.centro(Vector2i(kx, kz))
			var s := _armar(c.x, c.z)
			if s.get_node_or_null(^"Fauna") != null:
				animales += 1
			_dentro(s, found)
			s.free()
	eq(animales, 1, "punta: aves en un solo sector")
	var golpes := {}
	for id: StringName in [&"banco_espera", &"bicho_bolita", &"carnero_tope", &"ciguena_trole", &"durmiente_sonambulo",
			&"elefante_arenero", &"grillo_timbre", &"inspector_linterna", &"jirafa_barrera", &"mantis_pantografo",
			&"mono_pasamanos", &"pavo_boletos", &"pelicano_equipaje", &"riel_encabritado", &"rino_quitapiedras",
			&"semaforo_zancudo", &"tranvia_cachorro", &"vibora_cambio", &"yacare_pinza", &"zorra_manivela"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "cuerpo propio")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"via", "golpe de vía")
			golpes[ataque.fx] = true
	eq(golpes.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["remigio", "hortensia", "wenceslao", "casiana", "pilar"],
		[&"pr1_ultima_parada", &"pr2_diecinueve_nombres", &"pr3_aca", &"prs1_ventana", &"prs2_cuaderno"])


func test_aduana_del_olvido() -> void:
	var found := {}
	for x in [1408,1664]:
		for z in [3456,3712]:
			var sector := _armar(x,z)
			_dentro(sector,found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("ao_"):
			ok(found.has(StringName(p.t)), "fuera del bloque: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"lebrel_lacre", &"pasaporte_alado", &"mosca_rubrica", &"ordenador_llaves", &"valija_viuda",
			&"candado_sordo", &"testigo_hueco", &"prefecto_nadie", &"ujier_pliegue", &"canilla_hueso",
			&"sastre_bolsillo", &"gramofono_ciego", &"polilla_vinilo", &"aguatero_tinta", &"cangrejo_sellos",
			&"farol_ausentes", &"torniquete_vivo", &"buho_indice", &"salamandra_folio", &"boton_equipaje"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"peaje", "habilidad propia")
			maniobras[ataque.fx] = true
	eq(maniobras.size(), 40, "golpes distintos")
	_vecinos_y_misiones(found, ["dalia", "edgar", "felisa", "omar", "rita"],
		[&"ao_rastro", &"ao_caja", &"ao_fallo", &"ao_forro", &"ao_surco"])


func test_corona_de_escoria() -> void:
	var found := {}
	for x in [3456,3712]:
		for z in [-2944,-2688]:
			var sector := _armar(x,z)
			_dentro(sector,found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("ce_"):
			ok(found.has(StringName(p.t)), "fuera de la Corona: %s" % p.t)
	ok(found.has(&"ce_alto"), "campana del tercer descanso")
	var maniobras := {}
	for id: StringName in [&"grillo_sonda", &"mantis_caldera", &"perro_pumita", &"carnero_tapon", &"molino_azufre",
			&"caracol_toba", &"alabardero_rojo", &"regente_colada", &"mascara_escoria", &"hormiga_clavo",
			&"grua_febril", &"cobra_humo", &"cometa_carbon", &"cabra_pirita", &"erizo_bomba",
			&"buitre_yesca", &"pala_huerfana", &"torre_latido", &"junco_basaltico", &"raya_termica"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"erupcion", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["violeta", "isaac", "ada", "silvio", "iris"],
		[&"ce_temblor", &"ce_presion", &"ce_salida", &"ce_carga", &"ce_vuelo"])


func test_colmenar_de_las_viudas() -> void:
	var found := {}
	for x in [-2944,-2688]:
		for z in [-896,-640]:
			var sector := _armar(x,z)
			_dentro(sector,found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("cv_"):
			ok(found.has(StringName(p.t)), "fuera del Colmenar: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"obrera_luto", &"taladro_miel", &"zangano_ciego", &"topillo_mecha", &"cirio_tuerto",
			&"pinza_pabilo", &"dama_alveolo", &"madre_operculo", &"larva_reliquia", &"urraca_alianza",
			&"nido_errante", &"cardo_mudo", &"oruga_tul", &"sapo_melaza", &"azucarillo",
			&"vencejo_ceniza", &"huso_polen", &"tapon_corchero", &"liebre_brezo", &"escudo_apicola"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"enjambre", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["selma", "elvira", "nora", "flavio", "delia"],
		[&"cv_cera", &"cv_luz", &"cv_canto", &"cv_aro", &"cv_cardo"])


func test_imprenta_del_reves() -> void:
	var found := {}
	for x in [-896,-640]:
		for z in [2432,2688]:
			var sector := _armar(x,z)
			_dentro(sector,found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("ir_"):
			ok(found.has(StringName(p.t)), "fuera de la Imprenta: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"rata_gaceta", &"rodillo_chico", &"letra_fugitiva", &"censor_bizco", &"plumin_viudo",
			&"escarabajo_tipo", &"celador_galera", &"editor_espejo", &"guillotina_papel", &"gorrion_anuncio",
			&"poste_pregon", &"lagartija_tinta", &"calamar_prensa", &"abanico_cartas", &"sapo_secante",
			&"gusano_lomo", &"arana_fotograbado", &"lupa_marchante", &"diablillo_coma", &"campana_cierre"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"tipografia", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["olga", "teo", "ursula", "abdon", "odila"],
		[&"ir_edicion", &"ir_coma", &"ir_tirada", &"ir_cuarto", &"ir_novela"])


func test_faro_de_las_ballenas() -> void:
	var found := {}
	for x in [-2688, -2432]:
		for z in [2944, 3200]:
			var sector := _armar(x, z)
			_dentro(sector, found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("fb_"):
			ok(found.has(StringName(p.t)), "fuera del Faro: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"arenque_badajo", &"vieira_oido", &"caracola_fuelle", &"rata_boya", &"pulpo_morse",
			&"sierra_quilla", &"buzo_campana", &"patron_varadero", &"tiburon_remache", &"gaviota_naufragio",
			&"barril_andante", &"anemona_coralina", &"caballito_marfil", &"langosta_cuerda", &"manta_aceite",
			&"estrella_piloto", &"pez_candela", &"medusa_diapason", &"ostra_velero", &"cangrejo_timon"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"sonar", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["sira", "mateo", "noemi", "raul", "ema"],
		[&"fb_oido", &"fb_cabo", &"fb_rumbo", &"fb_caja", &"fb_boton"])


func test_cantera_de_los_violines() -> void:
	var found := {}
	for x in [1408, 1664]:
		for z in [896, 1152]:
			var sector := _armar(x, z)
			_dentro(sector, found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("lv_"):
			ok(found.has(StringName(p.t)), "fuera de la Cantera: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"topo_clavija", &"polilla_resina", &"cortador_veta", &"mula_traste", &"grillo_crin",
			&"polea_rapaz", &"peon_cuarzo", &"maestro_tallon", &"atril_huesudo", &"liron_caja",
			&"escoria_barniz", &"urraca_dedal", &"cabra_voluta", &"oruga_viruta", &"zorro_alma",
			&"espejo_sierra", &"rana_tiza", &"buitre_prensa", &"duende_bisagra", &"ciervo_puente"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"cordaje", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["amalia", "roque", "hilda", "oscar", "basilia"],
		[&"lv_molde", &"lv_turno", &"lv_bis", &"lv_laca", &"lv_dedos"])


func test_lavadero_de_nubes() -> void:
	var found := {}
	for x in [-896, -640]:
		for z in [3456, 3712]:
			var sector := _armar(x, z)
			_dentro(sector, found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("ln_"):
			ok(found.has(StringName(p.t)), "fuera del Lavadero: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"caracol_jabon", &"colibri_tinte", &"sapo_tacho", &"percha_garza", &"raton_pinza",
			&"tijera_viento", &"perro_almidon", &"planchador_real", &"cuello_duro", &"lana_erizada",
			&"urraca_hebilla", &"pez_manga", &"gato_cesto", &"mariposa_sal", &"escoba_lluvia",
			&"bolsa_granizo", &"molinete_vaho", &"comadreja_hilo", &"mantel_fugitivo", &"maniqui_rayo"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"colada", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["lila", "gaston", "enriqueta", "rodolfo", "melina"],
		[&"ln_azul", &"ln_pedido", &"ln_lluvia", &"ln_colcha", &"ln_pulso"])


func test_hornos_de_junco() -> void:
	var found := {}
	for x in [-1408, -1152]:
		for z in [384, 640]:
			var sector := _armar(x, z)
			_dentro(sector, found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("hj_"):
			ok(found.has(StringName(p.t)), "fuera de los Hornos: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"babosa_engobe", &"libelula_torno", &"pez_sello", &"ciguenal_barro", &"cuis_molde",
			&"cangrejo_asa", &"larva_humero", &"alfarero_ciego", &"tinaja_cienpies", &"pato_tizne",
			&"rana_ocho", &"polilla_sarmiento", &"ratona_esmalte", &"maceta_mandibula", &"aguila_crisol",
			&"escarabajo_silbo", &"garza_alambre", &"jarra_luciernaga", &"nutria_fuelle", &"sauce_tejas"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"coccion", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["magda", "hector", "gilda", "domingo", "ximena"],
		[&"hj_palma", &"hj_balde", &"hj_rostro", &"hj_huevo", &"hj_farol"])


func test_hitos_del_mapa() -> void:
	RegionMap._load_landmarks()
	var expected := ["an_ciudad", "bl_castillo", "cf_fuerte", "ce_corona", "pu_palacio", "rp_indiviso"]
	for id: String in expected:
		var mark: Dictionary = RegionMap._landmarks.get(id, {})
		ok(mark.get("kind", "") == ("ciudad" if id == "an_ciudad" else "fortaleza"), id + ": símbolo")
		ok(RegionMap.LAND.has_point(mark.get("pos", Vector2.INF)), id + ": dentro del mapa")
	for kind: String in ["ciudad", "fortaleza"]:
		var icon := RegionMap._icons.get(kind) as Texture2D
		ok(icon != null and icon.get_width() == 15, kind + ": textura")

func test_observatorio_nr() -> void:
	RegionMap._load_landmarks()
	eq(RegionMap._landmarks.get("nr_cielo", {}).get("kind", ""), "observatorio", "símbolo del observatorio")
	var found := {}
	for x in [-640, -384]:
		for z in [-2944, -2688]:
			var sector := _armar(x, z)
			_dentro(sector, found)
			sector.free()
	for p: Dictionary in Mundo.FIJOS:
		if String(p.t).begins_with("nr_"):
			ok(found.has(StringName(p.t)), "fuera de Observatorio: %s" % p.t)
	var maniobras := {}
	for id: StringName in [&"topo_imantado", &"liebre_brujula", &"ibis_declinacion", &"caracol_azimut", &"polilla_objetivo", &"mantis_bisel", &"pez_halo", &"milano_fotometro", &"ciervo_cenit", &"cabra_orbita", &"tejedora_cota", &"escorpion_mensura", &"marmota_tetera", &"erizo_termico", &"medusa_polar", &"gallo_minutero", &"sierpe_diafragma", &"lobo_paralaje", &"centinela_meridiano", &"custodio_ocaso"]:
		ok(found.has(id), "falta la criatura %s" % id)
		var ficha := Database.get_def(&"enemy", id) as EnemyDefinition
		eq(ficha.scene_path, "res://assets/models/chars/%s.tscn" % id, "escena propia")
		var modelo := (load(ficha.scene_path) as PackedScene).instantiate()
		modelo.call("armar")
		var anim := modelo.get_node(^"AnimationPlayer") as AnimationPlayer
		for clip in ["walk", "run", "attack_a", "attack_b"]:
			ok(anim.has_animation(clip), "%s: falta %s" % [id, clip])
		modelo.free()
		for ataque: Dictionary in ficha.attacks:
			eq(ataque.shape, &"cenit", "habilidad propia")
			maniobras[str(ataque.id)] = true
	eq(maniobras.size(), 40, "planes de ataque distintos")
	_vecinos_y_misiones(found, ["elva", "sixto", "ilda", "edmundo", "silvina"], ["nr_polvo", "nr_lente", "nr_faro", "nr_soga", "nr_te"])
