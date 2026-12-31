extends "res://tests/test_case.gd"
## Enemigos y jefes. La suite real necesita física: corre en su propio proceso acelerado.

const ARENA := "res://tests/escenas/enemigos.tscn"

func test_enemies_arena() -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--audio-driver", "Dummy", "--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"), ARENA, "--", "auto"], out, true)
	var text := "\n".join(PackedStringArray(out))
	var report: PackedStringArray = []
	for line in text.split("\n"):
		if line.begins_with("ENEMIGOS") or line.begins_with("FALLA") or "SCRIPT ERROR" in line:
			report.append(line)
	ok(code == 0 and text.contains("ENEMIGOS OK") and not text.contains("SCRIPT ERROR"), "arena: " + "\n".join(report.slice(0, 30)))

func test_ethereal_spectre_stays_visible() -> void:
	var e := EnemyFactory.spawn(&"espectro", 3, Vector3.ZERO) as Espectro
	var solid := e.tint
	e._set_ethereal(true)
	for m in EnemyFx.meshes(e.model):
		ok(m.transparency <= 0.4, "el espectro etéreo se tiene que ver")
	ok(e._light.visible and e.tint.b > 1.0, "etéreo brilla")
	e._set_ethereal(false)
	eq(e.tint, solid, "vuelve a su color")
	e.free()

func test_agujas_units() -> void:
	for id: StringName in [&"alabardero_laton", &"bobinador", &"saboteador_faro"]:
		var e := EnemyFactory.spawn(id, 26, Vector3.ZERO)
		ok(e != null and e.model != null and e.def.attacks.size() >= 2, "enemigo de Las Agujas " + id)
		if e:
			e.free()

func test_sleep_cycle() -> void:
	var world := World.new()
	var previous := World.current
	World.current = world
	var e := EnemyFactory.spawn(&"acechador",2,Vector3.RIGHT*100,{"parent":tree.root})
	e.state = &"patrulla"
	var hp := e.combatant.health
	var clock := e.combatant.clock
	ok(e.can_sleep(),"patrulla inactiva")
	world.park_enemy(e)
	ok(not e.is_physics_processing() and not e.combatant.is_physics_processing(),"suspender ambos")
	world._sim_clock += 3.0
	e.wake_simulation()
	eq(e.combatant.clock,clock+3.0,"reloj")
	eq(e.combatant.health,hp,"vida intacta")
	ok(e.is_physics_processing() and e.combatant.is_physics_processing(),"despertar")
	world.park_enemy(e)
	world._poll_sleepers(0.01)
	ok(e.is_physics_processing(),"sin jugador vuelve al control normal")
	world.park_enemy(e)
	e.free()
	for i in 6:
		world._poll_sleepers(0.01)
	ok(world._sleepers.all(func(batch: Array) -> bool: return batch.is_empty()),"sin referencias obsoletas")
	world.free()
	World.current = previous

func test_far_retreat_resets() -> void:
	var player := CharacterBody3D.new()
	tree.root.add_child(player)
	_nodes.append(player)
	var previous := GameSession.player
	GameSession.player = player
	var e := EnemyFactory.spawn(&"acechador", 2, Vector3.RIGHT * 75, {"parent": tree.root})
	_nodes.append(e)
	e.state = &"retirada"
	e.target = null
	e._physics_process(0.016)
	eq(e.state, &"patrulla", "sin blanco y lejos se reinicia")
	GameSession.player = previous

func test_dead_is_not_controlled() -> void:
	var e := EnemyFactory.spawn(&"acechador", 2, Vector3.ZERO, {"parent": tree.root})
	_nodes.append(e)
	e._mind_until = e.combatant.clock + 5.0
	ok(e.controlled(), "dominado")
	e.state = &"muerte"
	ok(not e.controlled(), "muerto ya no")

## Los cinco golpes del pantano: existen en los datos y se ejecutan sin error sobre la criatura.
func test_pantano_specials() -> void:
	for id: StringName in [&"jaulero", &"sanguijuela_reina", &"garza_hueso", &"campanero_ahogado", &"polilla_mortaja"]:
		var e := EnemyFactory.spawn(id, 45, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"pantano")
		eq(special.size(), 1, "golpe propio " + id)
		for a: Dictionary in special:
			ok(a.fx in [&"tiron", &"sorbo", &"picotazos", &"anillos", &"espiral"], "fx " + id)
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))


## El Turbal Hondo: cuerpos armados en código, animados, y un golpe propio cada uno.
func test_turbal_specials() -> void:
	for id: StringName in [&"momio_turba", &"cavaturba", &"libelula_cirio", &"sapo_vejiga", &"anguila_lodo", &"tejedor_juncos"]:
		var e := EnemyFactory.spawn(id, 50, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"turbal")
		eq(special.size(), 1, "golpe propio " + id)
		for a: Dictionary in special:
			ok(a.fx in [&"lodazal", &"bola", &"cera", &"vejigas", &"emerge", &"red"], "fx " + id)
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))


func test_vidriera_specials() -> void:
	for id: StringName in [&"vitralero", &"alacran_sal", &"culebra_duna", &"cernicalo_espejo", &"soplador_hueco", &"cangrejo_anfora",
			&"diapason_eco", &"basilisco_cuarzo"]:
		var e := EnemyFactory.spawn(id, 35, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"vidriera")
		eq(special.size(), 1, "golpe propio " + id)
		for a: Dictionary in special:
			ok(a.fx in [&"prisma", &"cruz", &"remolino", &"pinza", &"burbuja", &"anforas", &"notas", &"barrido"], "fx " + id)
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))


## La Costra Negra: veinte cuerpos distintos y veinte golpes distintos.
func test_calcinada_specials() -> void:
	var usados := {}
	for id: StringName in [&"yunquero", &"vagoneta_hambrienta", &"crisolero", &"pulga_ascua", &"moldero", &"fuelle_vivo", &"imantado",
			&"salamandra_mecha", &"buitre_ceniza", &"tenazon", &"esmeril_loco", &"zorro_tizne", &"tortuga_costra", &"carbonizado",
			&"arana_clavera", &"medusa_escoria", &"cigarra_fragua", &"novia_hollin", &"ciempies_eslabon", &"topo_basalto"]:
		var e := EnemyFactory.spawn(id, 70, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"calcinada")
		eq(special.size(), 1, "golpe propio " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 20, "golpes sin repetir")

## Villa Callada: veinte cuerpos distintos y cuarenta golpes distintos, dos por especie.
func test_alud_specials() -> void:
	var usados := {}
	for id: StringName in [&"muneco_alud", &"trineo_astado", &"abrigo_vacio", &"cabra_cornisa", &"buho_nival",
			&"yak_cencerro", &"liebre_sorda", &"erizo_carambano", &"oso_techo", &"soga_perdida",
			&"esquiador_hondo", &"campana_muda", &"marmota_vigia", &"gusano_nieve", &"estufa_fria",
			&"farol_errante", &"ovillo_agujas", &"copo_errante", &"ventisquero_manos", &"cucu_helado"]:
		var e := EnemyFactory.spawn(id, 45, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"alud")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")

## El Contrafuerte: veinte cuerpos distintos y cuarenta golpes distintos, dos por especie.
func test_blason_specials() -> void:
	var usados := {}
	for id: StringName in [&"leon_rampante", &"grifo_tenante", &"unicornio_barda", &"aguila_bicefala", &"jabali_defensa",
			&"oso_collarin", &"guiverno_anudado", &"bicha_coronada", &"delfin_ondeado", &"cisne_cadena",
			&"lis_errante", &"mirleta_sembrada", &"torre_donjonada", &"brazo_armado", &"arbol_arrancado",
			&"sol_figurado", &"creciente_volteado", &"yelmo_lambrequin", &"pantera_jironada", &"avestruz_herradura"]:
		var e := EnemyFactory.spawn(id, 17, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"blason")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


## El Palacio de la Última Pieza: veinte cuerpos distintos y cuarenta golpes distintos, dos por especie.
func test_resaca_specials() -> void:
	var usados := {}
	for id: StringName in [&"arana_caireles", &"pulpo_candelabro", &"cangrejo_sopera", &"raya_alfombra", &"morena_cortina",
			&"lacayo_percha", &"caballito_trono", &"langosta_clavecin", &"chelo_espada", &"medusa_mirinaque",
			&"pez_abanico", &"tortuga_mesa", &"lenguado_espejo", &"pareja_vals", &"nautilo_gramofono",
			&"copa_anemona", &"morsa_mayordomo", &"globo_polvera", &"biombo_caminante", &"armario_ballenato"]:
		var e := EnemyFactory.spawn(id, 84, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"resaca")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_mitad_specials() -> void:
	var usados := {}
	for id: StringName in [&"alambrado_errante", &"balanza_zancuda", &"buey_yugo", &"caballo_carretilla", &"carreta_coja",
			&"ciempies_tablones", &"colchon_dividido", &"escalera_huerfana", &"gallina_inventario", &"grulla_escritura",
			&"guante_zurdo", &"hormiga_mudanza", &"llave_sin_puerta", &"media_armadura", &"metro_plegable",
			&"mojon_caminante", &"murcielago_paraguas", &"perro_tironeado", &"puerta_sin_llave", &"torta_repartida"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"mitad")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_pronostico_specials() -> void:
	var usados := {}
	for id: StringName in [&"anemometro_brincon", &"manga_hambrienta", &"rana_de_frasco", &"tero_pluviometro", &"paraguas_dado_vuelta",
			&"oveja_cumulo", &"carpa_desarmada", &"barrilito_fiel", &"ciempies_pararrayos", &"reposera_mordelona",
			&"cocodrilo_acordeon", &"altavoz_pregonero", &"buzon_lleno", &"saltamontes_esqui", &"globo_sonda",
			&"topo_sinfin", &"osa_estufa", &"pavo_almanaque", &"casilla_de_persianas", &"temporal_clavado"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"pronostico")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_quema_specials() -> void:
	var usados := {}
	for id: StringName in [&"autobomba_desbocada", &"manguera_suelta", &"hidrante_guardian", &"casco_ermitano", &"cadena_baldes",
			&"plancha_brasas", &"pava_silbadora", &"brasero_zancudo", &"palmatoria_insomne", &"toscano_olvidado",
			&"fosforera_rapida", &"sirena_manivela", &"pajaro_hacha", &"dalmata_hollin", &"caldera_rinoceronte",
			&"cortina_encendida", &"olla_rebalsada", &"matafuegos_hormiguero", &"canita_voladora", &"casa_retama"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"quema")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_estatuas_specials() -> void:
	var usados := {}
	for id: StringName in [&"caballito_desbocado", &"pato_hojalata", &"globo_rencoroso", &"copo_pegajoso", &"pochoclera_furiosa",
			&"payaso_resorte", &"zancudo_feria", &"pulpo_sillas", &"autito_chocador", &"ruleta_tramposa",
			&"cabezudo_bailon", &"pez_bolsita", &"sapo_tejero", &"gusano_loco", &"campanazo_forzudo",
			&"guirnalda_viva", &"cartel_asomado", &"mono_platillero", &"peluche_remendado", &"premio_mayor"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"estatuas")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_siembra_specials() -> void:
	var usados := {}
	for id: StringName in [&"chancha_alcancia", &"quena_enroscada", &"horma_ratonera", &"tucan_podador", &"picaflor_sacabocado",
			&"brocal_errante", &"vizcacha_cuevera", &"migala_tapadera", &"lamprea_flotante", &"bejin_hinchado",
			&"almaciguera_inquieta", &"jardinero_sin_cara", &"hortelana_mayor", &"nepente_goloso", &"floripondio_ronco",
			&"bicho_canuto", &"carpintero_taladro", &"manzana_agusanada", &"perforadora_mordedora", &"remolino_podas"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"siembra")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_mudanza_specials() -> void:
	var usados := {}
	for id: StringName in [&"jerbo_balde", &"dromedario_azotea", &"fenec_teja", &"hornero_nido", &"lombriz_desague",
			&"saltamontes_escuadra", &"tero_estaca", &"muro_rezagado", &"capataz_primero", &"peon_arena",
			&"zaranda_hambrienta", &"batea_revuelta", &"cal_viva", &"hiena_escombro", &"suricata_nivel",
			&"hormiguero_rodillo", &"mecedora_dejada", &"fuente_cansada", &"cardon_maceta", &"termita_viga"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"mudanza")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_helada_specials() -> void:
	var usados := {}
	for id: StringName in [&"pinguino_sifon", &"flamenco_termometro", &"alce_serrador", &"narval_punzon", &"foca_barril",
			&"oso_escarchero", &"langostino_pica", &"repartidor_vacio", &"abejorro_granizo", &"barquillo_zancudo",
			&"bolsa_fiebre", &"dama_compresas", &"frasco_tos", &"armino_aserrin", &"pangolin_rallador",
			&"sorbetera_loca", &"gloton_granizado", &"budin_temblon", &"mamut_nevera", &"carro_hielero"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"helada")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_reclamo_specials() -> void:
	var usados := {}
	for id: StringName in [&"pato_senuelo", &"ganso_trapo", &"garza_plana", &"perro_cobrador", &"escopeta_zancuda",
			&"bote_emboscado", &"reclamo_ronco", &"juncal_andante", &"rana_trompo", &"carpa_cuchara",
			&"nasa_hambrienta", &"coipo_formon", &"mosquito_barreno", &"vecino_sin_pintar", &"martin_plomada",
			&"tortuga_tocon", &"anguila_viruta", &"trofeo_ofendido", &"cangrejo_cepillo", &"carpincho_tablon"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"reclamo")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_via_specials() -> void:
	var usados := {}
	for id: StringName in [&"banco_espera", &"bicho_bolita", &"carnero_tope", &"ciguena_trole", &"durmiente_sonambulo",
			&"elefante_arenero", &"grillo_timbre", &"inspector_linterna", &"jirafa_barrera", &"mantis_pantografo",
			&"mono_pasamanos", &"pavo_boletos", &"pelicano_equipaje", &"riel_encabritado", &"rino_quitapiedras",
			&"semaforo_zancudo", &"tranvia_cachorro", &"vibora_cambio", &"yacare_pinza", &"zorra_manivela"]:
		var e := EnemyFactory.spawn(id, 62, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"via")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_contrafuerte_specials() -> void:
	var usados := {}
	for id: StringName in [&"hombro_cantera", &"gato_tornillo", &"arco_andante", &"gargola_desague", &"caracol_garita",
			&"mula_canto", &"plomada_viva", &"ballesta_zancuda", &"tambor_ordenes", &"mariscal_pedestal",
			&"ariete_escarabajo", &"centinela_perdido", &"gallo_diana", &"marmita_brava", &"empujador_hondo",
			&"botas_huerfanas", &"andamio_suelto", &"quirquincho_canon", &"estandarte_jirones", &"murcielago_cerrojo"]:
		var e := EnemyFactory.spawn(id, 45, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"contrafuerte")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")


func test_astillero_specials() -> void:
	var usados := {}
	for id: StringName in [&"aguja_boreal", &"almirante_hueco", &"ancla_hambre", &"boya_funebre", &"buzo_seco",
			&"cabrestante_viudo", &"cajon_naufrago", &"carena_hueso", &"cometa_jarcia", &"farol_abismal",
			&"gaviota_clavos", &"grillete_gemelo", &"proa_huerfana", &"raya_bodega", &"rosa_hendida",
			&"sierra_sorda", &"teredo_lunar", &"timon_suelto", &"vela_despierta", &"vigia_inverso"]:
		var e := EnemyFactory.spawn(id, 88, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"aparejo")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, a.windup) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")

## La Aduana del Olvido: veinte cuerpos distintos y cuarenta cobros distintos, dos por especie.
func test_aduana_specials() -> void:
	var usados := {}
	for id: StringName in [&"lebrel_lacre", &"pasaporte_alado", &"mosca_rubrica", &"ordenador_llaves", &"valija_viuda",
			&"candado_sordo", &"testigo_hueco", &"prefecto_nadie", &"ujier_pliegue", &"canilla_hueso",
			&"sastre_bolsillo", &"gramofono_ciego", &"polilla_vinilo", &"aguatero_tinta", &"cangrejo_sellos",
			&"farol_ausentes", &"torniquete_vivo", &"buho_indice", &"salamandra_folio", &"boton_equipaje"]:
		var e := EnemyFactory.spawn(id, 88, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"peaje")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")

## La Huerta del Trueno: veinte frutos distintos y cuarenta circuitos distintos, dos por especie.
func test_huerta_specials() -> void:
	var usados := {}
	for id: StringName in [&"rabanito_rayo", &"espiga_granizo", &"lima_rodante", &"pararrayos_tuerto", &"veleta_loca",
			&"poste_raices", &"granero_errante", &"espantacielo", &"nube_semilla", &"abeja_cobre",
			&"pistilo_electrico", &"taza_tempestad", &"cucharon_cielo", &"caldera_rocio", &"comadreja_vid",
			&"oruga_siete", &"racimo_ojo", &"regadera_noche", &"azadon_fugitivo", &"barrilete_nimbo"]:
		var e := EnemyFactory.spawn(id, 60, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"circuito")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")

## El Batán de la Niebla: veinte cuerpos distintos y cuarenta recuerdos distintos, dos por especie.
func test_batan_specials() -> void:
	var usados := {}
	for id: StringName in [&"cordero_vaho", &"esquila_larga", &"tijereta_lana", &"mazo_tierno", &"leva_de_molino",
			&"rata_jabon", &"manton_viuda", &"devanadora_madre", &"ovillo_fatuo", &"lavandera_agua",
			&"sapo_azulete", &"alfiletero_erizo", &"bobina_mellada", &"costurero_flaco", &"golondrina_nudo",
			&"sabanon", &"sombrero_fieltro", &"estopa_blanda", &"huso_espiral", &"lanzadera_rota"]:
		var e := EnemyFactory.spawn(id, 17, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"recuerdo")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")

func test_pozo_specials() -> void:
	var usados := {}
	for id: StringName in [&"baldista", &"torno_solar", &"avispa_aljibe", &"pesador_ayer", &"escudilla_tiempo",
			&"polvo_azul", &"custodia_siesta", &"rey_instante", &"escriba_duna", &"iguana_jarro",
			&"alacran_grifo", &"abanico_sed", &"cuerda_danza", &"toldo_plegado", &"uva_piedra",
			&"mirlo_ocre", &"acordeon_duna", &"alfombra_larga", &"lagarto_clepsidra", &"moneda_ultima"]:
		var e := EnemyFactory.spawn(id, 33, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"minutero")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")

## El Teatro de las Sombras: veinte títeres distintos y cuarenta cuadros de luces, dos por especie.
func test_teatro_specials() -> void:
	var usados := {}
	for id: StringName in [&"candileja_fugaz", &"telonero_roto", &"farandula_doble", &"tramoya_violin", &"contrapeso_seda",
			&"nudo_italiano", &"aplauso_hueco", &"primera_sombra", &"dama_abanico", &"sastre_mimbre",
			&"percha_curva", &"fagot_viudo", &"timbal_parche", &"clave_de_pico", &"platea_dentada",
			&"monoculo_iris", &"boletero_cobre", &"libreto_suelto", &"escotilla_mimo", &"mascara_humo"]:
		var e := EnemyFactory.spawn(id, 30, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"foco")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 40, "golpes sin repetir")

func test_eco_specials() -> void:
	var usados := {}
	for id: StringName in [&"avispon_cera", &"babosa_miel", &"caracol_buzon", &"ciervo_timbres", &"cizalla_andante",
			&"copista_hueco", &"corneja_luto", &"escribano_ciego", &"galgo_hilo", &"grillo_clave",
			&"lechuza_actas", &"liebre_plica", &"mordaza_tipo", &"notario_final", &"panalero",
			&"polilla_margen", &"rastreador_lacre", &"rueda_relevo", &"sello_real", &"sepulturero_sobres",
			&"tintero_errante", &"velon_duelo"]:
		var e := EnemyFactory.spawn(id, 22, Vector3.ZERO, {"parent": tree.root})
		_nodes.append(e)
		ok(e.model != null, "cuerpo " + id)
		ok(e.model.find_children("*", "AnimationPlayer", true, false).size() > 0, "animado " + id)
		var special: Array = e.def.attacks.filter(func(a: Dictionary) -> bool: return a.shape == &"postal")
		eq(special.size(), 2, "golpes propios " + id)
		for a: Dictionary in special:
			usados[a.fx] = true
			ok(e._make_telegraph(a, Color.RED, 0.6) != null, "aviso " + id)
			EnemyAttacks.release(e, a, Vector3(0, 0, -5))
	eq(usados.size(), 44, "golpes sin repetir")


