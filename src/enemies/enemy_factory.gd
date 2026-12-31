class_name EnemyFactory
extends RefCounted
## Arma un Enemy completo desde su EnemyDefinition.

const MODEL := "res://assets/models/chars/%s.tscn"
const ANIMS := "res://assets/models/chars/%s_anims.res"
const WEAPON := "res://assets/models/armas/%s.glb"
const WORLD_SCRIPT := "res://src/world/world.gd"
## id base (primera palabra) o id entero -> [radio, alto]
const SIZES := {
	"polilla": [0.43, 1.75],
	"ciervo": [0.43, 1.15],
	"caracol": [0.56, 1.3],
	"devorador": [1.1, 3.4],
	"acechador": [0.55, 1.2], "guardian": [0.75, 2.4], "hechicero": [0.42, 1.9], "invocador": [0.45, 2.0],
	"espectro": [0.45, 2.0], "esbirro": [0.33, 1.5], "guardia": [0.42, 1.85], "adepto": [0.4, 1.85],
	"custodio": [1.1, 3.4], "madre": [1.3, 3.2], "coloso": [1.6, 4.6], "gran": [0.45, 2.3],
	"archimaga": [0.45, 2.3], "capitan": [0.45, 1.95], "primer": [0.8, 3.6],
	"bandolero": [0.4, 1.8], "bandolera": [0.36, 1.7], "bruto": [0.5, 1.95], "fiera": [0.5, 1.1], "toro": [0.75, 1.65],
	"momio": [0.42, 1.8], "cavaturba": [0.75, 1.45], "libelula": [0.45, 1.9], "sapo": [0.75, 1.4], "anguila": [0.5, 2.7], "tejedor": [0.45, 2.0],
	"vitralero": [0.45, 2.4], "alacran": [0.7, 1.0], "culebra": [0.5, 2.1], "cernicalo": [0.45, 1.9], "soplador": [0.45, 2.4],
	"cangrejo": [0.6, 1.1], "diapason": [0.45, 2.3], "basilisco": [0.75, 1.1],
	"yunquero": [0.6, 2.2], "vagoneta": [0.7, 1.4], "crisolero": [0.6, 1.8], "pulga": [0.4, 0.95], "moldero": [0.5, 2.3],
	"fuelle": [0.55, 1.35], "imantado": [0.55, 1.8], "salamandra": [0.5, 0.9], "buitre": [0.45, 2.0], "tenazon": [0.45, 2.4],
	"esmeril": [0.6, 1.65], "zorro": [0.4, 1.0], "tortuga": [0.9, 1.25], "carbonizado": [0.4, 1.85], "arana": [0.6, 1.1],
	"medusa": [0.5, 1.9], "cigarra": [0.5, 1.0], "novia": [0.45, 1.95], "ciempies": [0.5, 1.1], "topo": [0.6, 0.95],
	"muneco_alud": [0.6, 2.0], "trineo_astado": [0.75, 1.2], "abrigo_vacio": [0.4, 1.9], "cabra_cornisa": [0.5, 1.3], "buho_nival": [0.55, 1.7], "yak_cencerro": [0.8, 1.9], "liebre_sorda": [0.35, 0.9], "erizo_carambano": [0.5, 0.8], "oso_techo": [0.95, 2.6],
	"soga_perdida": [0.45, 1.5], "esquiador_hondo": [0.45, 2.0], "campana_muda": [0.7, 2.1], "marmota_vigia": [0.35, 1.0], "gusano_nieve": [0.6, 2.2], "estufa_fria": [0.55, 1.9], "farol_errante": [0.4, 1.9],
	"ovillo_agujas": [0.55, 1.3], "copo_errante": [0.6, 1.9], "ventisquero_manos": [0.9, 1.5], "cucu_helado": [0.5, 2.0],
	"hombro_cantera": [0.85, 2.5], "gato_tornillo": [0.4, 1.4], "arco_andante": [0.9, 3.2], "gargola_desague": [0.55, 2.0], "caracol_garita": [0.6, 2.3], "mula_canto": [0.7, 2.0], "plomada_viva": [0.5, 2.4],
	"ballesta_zancuda": [0.6, 1.8], "tambor_ordenes": [0.6, 1.7], "mariscal_pedestal": [0.6, 2.4], "ariete_escarabajo": [0.8, 1.0], "centinela_perdido": [0.45, 2.0], "gallo_diana": [0.45, 1.9], "marmita_brava": [0.6, 1.6],
	"empujador_hondo": [0.8, 2.4], "botas_huerfanas": [0.35, 1.0], "andamio_suelto": [0.7, 2.3], "quirquincho_canon": [0.5, 1.2], "estandarte_jirones": [0.5, 2.6], "murcielago_cerrojo": [0.5, 2.1],
	"leon_rampante": [0.55, 2.2], "grifo_tenante": [0.6, 2.6], "unicornio_barda": [0.65, 2.4], "aguila_bicefala": [0.5, 2.9], "jabali_defensa": [0.55, 1.4], "oso_collarin": [0.75, 2.4], "delfin_ondeado": [0.5, 2.7], "arbol_arrancado": [0.75, 2.6], "bicha_coronada": [0.5, 2.5], "torre_donjonada": [0.9, 3.7],
	"brazo_armado": [0.55, 2.8], "yelmo_lambrequin": [0.5, 2.5], "cisne_cadena": [0.55, 2.1], "sol_figurado": [0.6, 2.5], "creciente_volteado": [0.6, 1.7], "avestruz_herradura": [0.55, 3.0], "mirleta_sembrada": [0.4, 1.8], "lis_errante": [0.45, 2.15], "pantera_jironada": [0.55, 2.05], "guiverno_anudado": [0.75, 2.6],
	"arana_caireles": [0.85, 1.85], "pulpo_candelabro": [0.7, 1.8], "cangrejo_sopera": [0.8, 1.35], "raya_alfombra": [0.85, 1.0], "morena_cortina": [0.6, 2.4], "lacayo_percha": [0.5, 2.5], "caballito_trono": [0.55, 2.2],
	"langosta_clavecin": [0.9, 1.6], "chelo_espada": [0.55, 2.25], "medusa_mirinaque": [0.7, 2.05], "pez_abanico": [0.5, 2.0], "tortuga_mesa": [0.95, 1.35], "lenguado_espejo": [0.65, 2.0], "pareja_vals": [0.65, 2.05],
	"nautilo_gramofono": [0.6, 2.1], "copa_anemona": [0.5, 1.65], "morsa_mayordomo": [0.9, 2.0], "globo_polvera": [0.65, 2.0], "biombo_caminante": [0.7, 2.15], "armario_ballenato": [1.05, 3.05],
	"media_armadura": [0.5, 2.42], "puerta_sin_llave": [0.75, 2.6], "llave_sin_puerta": [0.45, 2.3], "torta_repartida": [0.8, 1.7], "metro_plegable": [0.55, 1.8], "balanza_zancuda": [0.6, 2.4], "carreta_coja": [0.7, 2.1],
	"escalera_huerfana": [0.6, 2.75], "ciempies_tablones": [0.6, 1.1], "mojon_caminante": [0.65, 1.9], "alambrado_errante": [0.85, 1.8], "grulla_escritura": [0.8, 2.15], "colchon_dividido": [0.7, 1.1], "buey_yugo": [0.75, 1.8],
	"hormiga_mudanza": [0.7, 1.7], "guante_zurdo": [0.65, 1.9], "perro_tironeado": [0.65, 1.3], "caballo_carretilla": [0.65, 1.9], "murcielago_paraguas": [0.8, 2.2], "gallina_inventario": [0.55, 1.8],
	"zorra_manivela": [0.6, 1.7], "durmiente_sonambulo": [0.55, 2.55], "vibora_cambio": [0.55, 1.6], "carnero_tope": [0.7, 1.45], "ciguena_trole": [0.5, 2.45], "mantis_pantografo": [0.65, 2.1], "pavo_boletos": [0.6, 1.8],
	"inspector_linterna": [0.5, 2.05], "semaforo_zancudo": [0.6, 2.9], "rino_quitapiedras": [0.85, 1.65], "tranvia_cachorro": [0.75, 1.75], "bicho_bolita": [0.65, 0.95], "grillo_timbre": [0.6, 1.4], "banco_espera": [0.85, 1.4],
	"elefante_arenero": [0.95, 2.5], "riel_encabritado": [0.6, 1.35], "mono_pasamanos": [0.6, 1.55], "pelicano_equipaje": [0.8, 2.1], "jirafa_barrera": [0.6, 3.2], "yacare_pinza": [0.85, 0.95],
	"pato_senuelo": [0.5, 1.15], "ganso_trapo": [0.6, 2.0], "garza_plana": [0.5, 2.4], "perro_cobrador": [0.6, 1.2], "escopeta_zancuda": [0.55, 1.55], "bote_emboscado": [0.95, 1.35], "reclamo_ronco": [0.55, 1.15],
	"juncal_andante": [0.65, 2.3], "rana_trompo": [0.6, 1.0], "carpa_cuchara": [0.6, 1.7], "nasa_hambrienta": [0.7, 1.1], "coipo_formon": [0.6, 0.9], "mosquito_barreno": [0.6, 1.9], "vecino_sin_pintar": [0.5, 2.0],
	"martin_plomada": [0.6, 1.7], "tortuga_tocon": [0.8, 1.35], "anguila_viruta": [0.6, 0.65], "trofeo_ofendido": [0.6, 1.95], "cangrejo_cepillo": [0.7, 0.8], "carpincho_tablon": [0.75, 1.2],
	"oso_escarchero": [0.85, 1.8], "pinguino_sifon": [0.45, 1.45], "foca_barril": [0.7, 1.2], "sorbetera_loca": [0.6, 1.7], "barquillo_zancudo": [0.45, 2.35],
	"carro_hielero": [0.95, 1.5], "alce_serrador": [0.8, 2.2], "flamenco_termometro": [0.45, 2.35], "bolsa_fiebre": [0.6, 1.2], "frasco_tos": [0.5, 1.75],
	"mamut_nevera": [1.3, 2.8], "langostino_pica": [0.65, 1.1], "narval_punzon": [0.8, 1.15], "pangolin_rallador": [0.65, 1.05], "abejorro_granizo": [0.55, 2.0],
	"caballito_desbocado": [0.6, 1.9], "pato_hojalata": [0.5, 1.2], "globo_rencoroso": [0.55, 2.1], "copo_pegajoso": [0.65, 1.7], "pochoclera_furiosa": [0.65, 1.5],
	"payaso_resorte": [0.6, 2.0], "zancudo_feria": [0.6, 3.3], "pulpo_sillas": [0.8, 1.9], "autito_chocador": [0.7, 1.4], "ruleta_tramposa": [0.7, 2.2],
	"cabezudo_bailon": [0.7, 1.8], "pez_bolsita": [0.45, 1.8], "sapo_tejero": [0.65, 0.9], "gusano_loco": [0.6, 1.1], "campanazo_forzudo": [0.75, 2.6],
	"guirnalda_viva": [0.5, 1.0], "cartel_asomado": [0.75, 2.1], "mono_platillero": [0.45, 1.3], "peluche_remendado": [0.8, 1.9], "premio_mayor": [1.3, 2.7],
	"autobomba_desbocada": [0.75, 1.6], "manguera_suelta": [0.5, 1.8], "hidrante_guardian": [0.55, 1.1], "casco_ermitano": [0.6, 1.1], "cadena_baldes": [0.6, 1.0],
	"plancha_brasas": [0.5, 1.2], "pava_silbadora": [0.5, 1.5], "brasero_zancudo": [0.6, 2.0], "palmatoria_insomne": [0.5, 1.6], "toscano_olvidado": [0.5, 0.8],
	"fosforera_rapida": [0.5, 1.4], "sirena_manivela": [0.5, 1.4], "pajaro_hacha": [0.6, 1.8], "dalmata_hollin": [0.5, 1.2], "caldera_rinoceronte": [0.75, 1.6],
	"cortina_encendida": [0.6, 2.1], "olla_rebalsada": [0.6, 1.5], "matafuegos_hormiguero": [0.55, 1.0], "canita_voladora": [0.45, 1.8], "casa_retama": [1.6, 4.2],
	"anemometro_brincon": [0.45, 1.8], "manga_hambrienta": [0.55, 2.0], "rana_de_frasco": [0.5, 1.1], "tero_pluviometro": [0.45, 1.8], "paraguas_dado_vuelta": [0.55, 1.3],
	"oveja_cumulo": [0.6, 1.4], "carpa_desarmada": [0.75, 1.4], "barrilito_fiel": [0.6, 1.5], "ciempies_pararrayos": [0.5, 1.1], "reposera_mordelona": [0.6, 1.2],
	"cocodrilo_acordeon": [0.7, 0.9], "altavoz_pregonero": [0.5, 1.8], "buzon_lleno": [0.55, 1.7], "saltamontes_esqui": [0.5, 1.3], "globo_sonda": [0.6, 2.5],
	"topo_sinfin": [0.65, 1.1], "osa_estufa": [0.75, 1.9], "pavo_almanaque": [0.55, 1.4], "casilla_de_persianas": [0.6, 2.0], "temporal_clavado": [1.4, 3.9],
	"repartidor_vacio": [0.5, 2.2], "dama_compresas": [0.5, 2.1], "gloton_granizado": [0.6, 1.2], "budin_temblon": [0.7, 1.3], "armino_aserrin": [0.45, 0.9],
	"jerbo_balde": [0.45, 1.3], "dromedario_azotea": [0.9, 2.5], "fenec_teja": [0.45, 1.0], "hornero_nido": [0.5, 1.5], "lombriz_desague": [0.7, 1.1],
	"saltamontes_escuadra": [0.55, 1.1], "tero_estaca": [0.45, 1.5], "muro_rezagado": [1.3, 2.6], "capataz_primero": [1.2, 3.1], "peon_arena": [0.5, 1.9],
	"zaranda_hambrienta": [0.75, 1.2], "batea_revuelta": [0.75, 1.7], "cal_viva": [0.6, 1.1], "hiena_escombro": [0.6, 1.3], "suricata_nivel": [0.45, 1.15],
	"hormiguero_rodillo": [0.8, 1.3], "mecedora_dejada": [0.6, 1.5], "fuente_cansada": [0.75, 2.0], "cardon_maceta": [0.6, 1.8], "termita_viga": [0.65, 1.9],
	"chancha_alcancia": [0.7, 1.4], "quena_enroscada": [0.6, 1.3], "horma_ratonera": [0.7, 1.9], "tucan_podador": [0.5, 1.6], "picaflor_sacabocado": [0.45, 1.9],
	"brocal_errante": [1.0, 2.2], "vizcacha_cuevera": [0.45, 1.15], "migala_tapadera": [0.85, 1.2], "lamprea_flotante": [0.55, 1.7], "bejin_hinchado": [0.6, 1.4],
	"almaciguera_inquieta": [0.75, 1.3], "jardinero_sin_cara": [0.6, 2.2], "hortelana_mayor": [1.1, 2.6], "nepente_goloso": [0.6, 1.5], "floripondio_ronco": [0.6, 1.5],
	"bicho_canuto": [0.6, 1.0], "carpintero_taladro": [0.5, 1.7], "manzana_agusanada": [0.6, 1.3], "perforadora_mordedora": [0.65, 1.2], "remolino_podas": [0.75, 1.7],
	"aguja_boreal": [0.5, 1.9], "almirante_hueco": [0.55, 2.4], "ancla_hambre": [0.8, 2.7], "boya_funebre": [0.55, 2.65], "buzo_seco": [0.55, 2.2], "cabrestante_viudo": [0.85, 1.65], "cajon_naufrago": [0.5, 1.0],
	"carena_hueso": [0.9, 2.3], "cometa_jarcia": [0.5, 2.7], "farol_abismal": [0.55, 2.4], "gaviota_clavos": [0.5, 2.0], "grillete_gemelo": [0.55, 1.05], "proa_huerfana": [0.9, 1.95], "raya_bodega": [0.7, 1.7],
	"rosa_hendida": [0.6, 2.2], "sierra_sorda": [0.6, 1.15], "teredo_lunar": [0.5, 1.85], "timon_suelto": [0.65, 2.2], "vela_despierta": [0.65, 2.9], "vigia_inverso": [0.55, 3.05],
	"alfiler_rojo": [0.4, 2.1], "basilica_coral": [1.0, 2.8], "bogavante_reloj": [0.6, 1.15], "cantaro_mudo": [0.65, 1.6], "caracola_tono": [0.55, 1.55], "ermitanio_dedal": [0.55, 1.1], "esponja_fiebre": [0.65, 1.65], "estrella_manca": [0.6, 1.9], "garrafa_perlas": [0.5, 1.6], "madre_salmuera": [0.8, 2.2],
	"manta_de_cal": [0.9, 1.8], "noria_sedienta": [0.8, 2.45], "ostra_huerfana": [0.65, 0.9], "pepino_marfil": [0.5, 0.95], "pez_exvoto": [0.5, 1.9], "pez_lagrima": [0.5, 2.6], "rastrillo_ciego": [0.55, 1.6], "recaudador_lagrimas": [0.45, 2.6], "salamanquesa_azul": [0.5, 0.66], "sifon_vivo": [0.6, 1.55],
	"aguatero_tinta": [0.6, 1.9], "boton_equipaje": [0.5, 2.2], "buho_indice": [0.55, 1.9], "candado_sordo": [0.7, 2.0], "cangrejo_sellos": [0.75, 1.2], "canilla_hueso": [0.45, 2.1], "farol_ausentes": [0.45, 2.1],
	"gramofono_ciego": [0.5, 1.8], "lebrel_lacre": [0.45, 1.4], "mosca_rubrica": [0.5, 1.7], "ordenador_llaves": [0.45, 2.3], "pasaporte_alado": [0.5, 1.9], "polilla_vinilo": [0.55, 2.1], "prefecto_nadie": [0.65, 2.4],
	"salamandra_folio": [0.6, 0.8], "sastre_bolsillo": [0.45, 2.0], "testigo_hueco": [0.5, 2.3], "torniquete_vivo": [0.65, 1.8], "ujier_pliegue": [0.45, 2.4], "valija_viuda": [0.6, 1.2],
	"abeja_cobre": [0.45, 1.95], "azadon_fugitivo": [0.42, 2.1], "barrilete_nimbo": [0.55, 2.6], "caldera_rocio": [0.75, 2.1], "comadreja_vid": [0.5, 1.1], "cucharon_cielo": [0.45, 2.35], "espantacielo": [0.6, 2.55],
	"espiga_granizo": [0.4, 2.35], "granero_errante": [1.0, 2.7], "lima_rodante": [0.6, 1.1], "nube_semilla": [0.4, 1.8], "oruga_siete": [0.6, 1.5], "pararrayos_tuerto": [0.5, 2.75], "pistilo_electrico": [0.55, 1.65],
	"poste_raices": [0.65, 2.65], "rabanito_rayo": [0.4, 1.4], "racimo_ojo": [0.6, 1.35], "regadera_noche": [0.6, 1.45], "taza_tempestad": [0.52, 1.75], "veleta_loca": [0.55, 2.05],
	"alfiletero_erizo": [0.52, 1.1], "bobina_mellada": [0.62, 1.36], "cordero_vaho": [0.38, 1.2], "costurero_flaco": [0.42, 1.75], "devanadora_madre": [0.55, 2.25], "esquila_larga": [0.4, 2.25], "estopa_blanda": [0.55, 1.05],
	"golondrina_nudo": [0.5, 1.76], "huso_espiral": [0.45, 2.25], "lanzadera_rota": [0.5, 0.98], "lavandera_agua": [0.48, 1.8], "leva_de_molino": [0.55, 2.1], "manton_viuda": [0.6, 1.95], "mazo_tierno": [0.58, 1.45],
	"ovillo_fatuo": [0.48, 1.3], "rata_jabon": [0.32, 0.75], "sabanon": [0.62, 2.05], "sapo_azulete": [0.58, 1.05], "sombrero_fieltro": [0.6, 1.2], "tijereta_lana": [0.45, 1.4],
	"abanico_sed": [0.55, 2.2], "acordeon_duna": [0.5, 1.2], "alacran_grifo": [0.6, 1.4], "alfombra_larga": [0.5, 1.5], "avispa_aljibe": [0.45, 1.9], "baldista": [0.5, 2.1], "cuerda_danza": [0.45, 2.4], "custodia_siesta": [0.7, 2.5], "escriba_duna": [0.45, 2.1], "escudilla_tiempo": [0.5, 1.3],
	"iguana_jarro": [0.6, 1.0], "lagarto_clepsidra": [0.5, 2.0], "mirlo_ocre": [0.45, 1.7], "moneda_ultima": [0.6, 2.2], "pesador_ayer": [0.6, 2.4], "polvo_azul": [0.55, 1.9], "rey_instante": [0.65, 2.3], "toldo_plegado": [0.6, 1.8], "torno_solar": [0.65, 1.9], "uva_piedra": [0.65, 1.9],
	"aplauso_hueco": [0.6, 1.5], "boletero_cobre": [0.5, 1.9], "candileja_fugaz": [0.4, 1.1], "clave_de_pico": [0.45, 2.2], "contrapeso_seda": [0.6, 2.0], "dama_abanico": [0.5, 2.1], "escotilla_mimo": [0.6, 0.9],
	"fagot_viudo": [0.45, 2.1], "farandula_doble": [0.6, 1.8], "libreto_suelto": [0.5, 2.0], "mascara_humo": [0.5, 2.1], "monoculo_iris": [0.45, 1.6], "nudo_italiano": [0.5, 1.1], "percha_curva": [0.45, 2.2],
	"platea_dentada": [0.75, 1.3], "primera_sombra": [0.55, 2.4], "sastre_mimbre": [0.5, 2.1], "telonero_roto": [0.55, 1.9], "timbal_parche": [0.65, 1.4], "tramoya_violin": [0.6, 2.8],
	"avispon_cera": [0.45, 1.7], "babosa_miel": [0.6, 1.0], "caracol_buzon": [0.65, 1.35], "ciervo_timbres": [0.6, 2.2], "cizalla_andante": [0.55, 1.2], "copista_hueco": [0.6, 2.6], "corneja_luto": [0.42, 1.45], "escribano_ciego": [0.45, 1.95], "galgo_hilo": [0.42, 1.3], "grillo_clave": [0.5, 1.15], "lechuza_actas": [0.48, 1.95],
	"liebre_plica": [0.36, 1.1], "mordaza_tipo": [0.65, 2.0], "notario_final": [0.6, 2.55], "panalero": [0.6, 1.95], "polilla_margen": [0.45, 1.95], "rastreador_lacre": [0.44, 1.0], "rueda_relevo": [0.6, 1.75], "sello_real": [0.6, 1.9], "sepulturero_sobres": [0.55, 2.1], "tintero_errante": [0.48, 1.2], "velon_duelo": [0.48, 1.95],
}
const TINTS := {&"pantano": Color(0.25, 0.6, 0.1), &"hielo": Color(0.35, 0.75, 1.0), &"vacio": Color(0.5, 0.1, 0.9)}

## ruta -> PackedScene. Sin guardarla, cada aparición releía el modelo del disco (130 a 500 ms).
static var _scenes: Dictionary = {}

## Cuánto pasa un lugar de su techo por seguirle el paso al jugador.
const OVER := 5

## El mundo crece con el jugador: nunca menos que lo propio del lugar, y desde ahí a su nivel (uno más, uno menos), hasta el
## techo de la región (RegionDefinition.level_max) y un poco más: cada zona tiene su rango.
## Vida, daño y experiencia salen del nivel (Formulas.enemy_*). `sway` de -1 a 1.
static func level_for(base: int, sway: int = 0) -> int:
	var c := GameSession.character
	var mine := (c.level if c else 1) + sway
	var land := Database.get_def(&"region", GameSession.world.region) as RegionDefinition
	if land and int(GameSession.world.expedition.get(&"stratum", 0)) == 0:
		mine = mini(mine, land.level_max + OVER)
	return clampi(maxi(base, mine), 1, Formulas.MAX_LEVEL)

## Jefes de las zonas del mundo abierto (umbral_boss.gd).
const LORDS: Array[StringName] = [&"titan_sepultado", &"guardian_tiempo", &"corazon_bosque", &"reina_reflejos", &"heraldo_eclipse", &"coleccionista_almas", &"arquitecto_vacio", &"gemelos_abismo"]

## opts: parent, state, group, uid, affixes (Array), elite (bool), summoned, alternate, arena_radius.
static func spawn(id: StringName, level: int, pos: Vector3, opts: Dictionary = {}) -> Enemy:
	var def := Database.get_def(&"enemy", id) as EnemyDefinition
	if def == null:
		push_error("enemigo desconocido: " + id)
		return null
	var parent: Node = opts.get("parent", default_parent())
	var e := _instance(def)
	e.def = def
	e.level = clampi(level, 1, Formulas.MAX_LEVEL)
	e.display_name = def.display_name
	e.uid = opts.get("uid", &"")
	e.group_id = opts.get("group", &"")
	e.name = "%s_%d" % [id, Combatant._next_uid]
	e.turn_speed = 8.0
	e.quadruped = def.archetype == &"bestia"

	var dims: Array = SIZES.get(String(id), SIZES.get(String(id).get_slice("_", 0), [0.45, 1.85]))
	var stature := def.model_scale
	if not def.boss and e.uid != &"":
		stature *= 0.94 + 0.01 * (hash(e.uid) % 13)
	var radius: float = dims[0] * stature
	var height: float = dims[1] * stature
	e.set_meta(&"height", height)
	e.set_meta(&"hit_radius", radius)
	_add_shapes(e, def, radius, height)

	var c := EnemyCombatant.new()
	c.name = "Combatant"
	c.owner_actor = e
	c.boss = def.boss
	var st := StatBlock.new()
	var tier := Expedition.tier()
	e.damage_mult *= float(Expedition.DAMAGE[tier]) * sqrt(Expedition.current_scale())
	st.set_base(&"vida_max", Formulas.encounter_hp(def.base_hp, e.level, GameSession.difficulty, def.boss) * float(Expedition.HEALTH[tier]) * Expedition.current_scale())
	st.set_base(&"armadura", def.armor)
	var affinities := def.affinities()
	for elem: StringName in affinities:
		st.set_base(StringName("resist_" + elem), affinities[elem])
	c.setup(st, e.level, Combatant.Faction.ENEMY)
	e.combatant = c
	e.add_child(c)

	e.model = _model(def, dims[1])
	if not def.boss:
		preload("res://src/enemies/regalia.gd").weather(e.model, e.uid)
		preload("res://src/enemies/variedad.gd").vestir(e.model, e.uid)
	e.model.scale = Vector3.ONE * stature
	e.add_child(e.model)
	var players := e.model.find_children("*", "AnimationPlayer", true, false)
	e.anim = players[0] as AnimationPlayer if not players.is_empty() else null
	e.overlay = EnemyFx.material(EnemyFx.OVERLAY)
	for tag: StringName in TINTS:
		if def.tags.has(tag):
			e.tint = TINTS[tag]
	for m in EnemyFx.meshes(e.model):
		m.material_overlay = e.overlay

	e.nav = NavigationAgent3D.new()
	e.nav.radius = radius
	e.nav.height = height
	e.nav.path_desired_distance = 0.8
	e.nav.target_desired_distance = 0.8
	e.nav.avoidance_enabled = not def.boss
	e.nav.neighbor_distance = 6.0
	e.nav.max_neighbors = 6
	e.nav.max_speed = def.run_speed * 1.6
	e.nav.velocity_computed.connect(func(v: Vector3) -> void: e._safe = v)
	e.add_child(e.nav)

	if opts.has("state"):
		e.state = opts.state
	e.position = (parent as Node3D).to_local(pos) if parent is Node3D and (parent as Node3D).is_inside_tree() else pos
	var list: Array[StringName] = []
	list.assign(opts.get("affixes", []))
	if list.is_empty() and opts.get("elite", false) and def.elite_allowed:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([id, pos, level])
		list = EliteAffixes.roll(rng, 2 if level >= 20 else 1)
	if not list.is_empty():
		st.set_base(&"vida_max", st.get_stat(&"vida_max") * 1.8)
		c.refill()
		e.damage_mult *= 1.15
		EliteAffixes.apply(e, list)
		if not def.boss:
			preload("res://src/enemies/regalia.gd").promote(e.model, def)
	if e is Boss:
		(e as Boss).configure(opts)
	parent.add_child(e)
	Coop.scaling.apply(e)
	return e

static func default_parent() -> Node:
	if ResourceLoader.exists(WORLD_SCRIPT):
		var world: Variant = load(WORLD_SCRIPT).get(&"current")
		if is_instance_valid(world):
			return world.get(&"actors")
	var tree := Engine.get_main_loop() as SceneTree
	return tree.current_scene if tree.current_scene else tree.root

static func _instance(def: EnemyDefinition) -> Enemy:
	if def.id in LORDS:
		return (load("res://src/world/umbral_boss.gd") as GDScript).new() as Enemy
	match def.id:
		&"devorador_estrellas": return (load("res://src/enemies/bosses/devorador.gd") as GDScript).new() as Enemy
		&"custodio": return BossCustodio.new()
		&"madre_ecos": return BossMadreEcos.new()
		&"coloso_prismatico", &"coloso_lunar": return BossColoso.new()
		&"gran_inquisidor": return BossInquisidor.new()
		&"capitan_ferro": return BossCapitan.new()
		&"archimaga_selene": return BossSelene.new()
		&"primer_arcanista": return BossArcanista.new()
	match def.archetype:
		&"bestia": return Acechador.new()
		&"guardian": return Guardian.new()
		&"espectro": return Espectro.new()
		&"invocador": return Invocador.new()
	return Enemy.new()

## Modelo suelto para precalentar durante la carga: con brillo y con disolución, como se ve al morir.
static func preview(id: StringName) -> Array[Node3D]:
	var def := Database.get_def(&"enemy", id) as EnemyDefinition
	var out: Array[Node3D] = []
	if def == null:
		return out
	for code: String in [EnemyFx.OVERLAY, EnemyFx.DISSOLVE]:
		var n := _model(def, 1.85)
		for m in EnemyFx.meshes(n):
			if code == EnemyFx.OVERLAY:
				m.material_overlay = EnemyFx.material(code)
				m.material_overlay.next_pass = VfxLib.mat("cuerpo")
			else:
				m.material_override = EnemyFx.material(code)
		out.append(n)
	return out

## ¿Ya están en memoria los modelos de ese enemigo? Si faltan, los pide en hilo.
static func ready_for(id: StringName) -> bool:
	var def := Database.get_def(&"enemy", id) as EnemyDefinition
	if def == null:
		return true
	var paths: Array[String] = [_model_path(def)]
	if def.atuendo.has("clips"):
		paths.append(ANIMS % def.atuendo.clips)
	if def.atuendo.has("arma"):
		paths.append(WEAPON % def.atuendo.arma)
	return Streaming.ready(paths)

static func _model_path(def: EnemyDefinition) -> String:
	if def.id == &"invocador_viuda" and not def.boss and def.scene_path.is_empty():
		return MODEL % "invocador"
	var base := String(def.id)
	for suffix: String in ["_pantano", "_hielo", "_vacio"]:
		base = base.trim_suffix(suffix)
	for path: String in [def.scene_path, MODEL % def.id, MODEL % base]:
		if path != "" and (_scenes.has(path) or ResourceLoader.exists(path)):
			return path
	return ""

static func _model(def: EnemyDefinition, height: float) -> Node3D:
	var path := _model_path(def)
	if path == "":
		return EnemyPlaceholder.build(def, height)
	if not _scenes.has(path):
		_scenes[path] = load(path)
	var node := (_scenes[path] as PackedScene).instantiate() as Node3D
	if not def.atuendo.is_empty():
		_dress(node, def)
	if not def.boss:
		preload("res://src/enemies/regalia.gd").dress(node, def)
		preload("res://src/enemies/regional.gd").attach(node, String(def.id))
	return node

## Un vecino con mañas de enemigo, o un animal con otro pelaje.
static func _dress(node: Node3D, def: EnemyDefinition) -> void:
	var a := def.atuendo
	if a.has("clips"):
		var player := node.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		player.remove_animation_library(&"")
		player.add_animation_library(&"", load(ANIMS % a.clips))
	if a.has("tinte"):
		for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			if mi.name.ends_with("_piel"):
				continue
			for i in mi.mesh.get_surface_count():
				var key := "%s/%s/%d" % [def.id, mi.name, i]
				if not _scenes.has(key):
					var m := mi.get_active_material(i).duplicate() as BaseMaterial3D
					m.albedo_color = a.tinte
					m.emission_enabled = m.emission_enabled and a.get("ojos", true)
					_scenes[key] = m
				mi.set_surface_override_material(i, _scenes[key])
	if a.has("caras"):
		Rostro.dress_npc(node, StringName(def.scene_path.get_file().get_basename()), {&"cara": (a.caras as Array).pick_random(),
			&"pelo": (a.pelos as Array).pick_random(), &"barba": (a.get("barbas", [&""]) as Array).pick_random(),
			&"color": [&"negro", &"castano_oscuro", &"castano", &"caoba", &"ceniza"].pick_random(), &"sombrero": a.get("sombrero", false)})
	if a.has("arma"):
		var hand := BoneAttachment3D.new()
		hand.bone_name = a.get("mano", "handslot.r")
		(node.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D).add_child(hand)
		var arm := (load(WEAPON % a.arma) as PackedScene).instantiate() as Node3D
		arm.rotation = a.get("giro", Vector3.ZERO)
		hand.add_child(arm)

static func _add_shapes(e: Enemy, def: EnemyDefinition, radius: float, height: float) -> void:
	var cap := CapsuleShape3D.new()
	cap.radius = radius
	cap.height = maxf(height, radius * 2.0)
	var body := CollisionShape3D.new()
	body.shape = cap
	body.position.y = cap.height * 0.5
	e.add_child(body)
	var centre := Marker3D.new()
	centre.name = "centro"
	centre.position.y = height * 0.6
	e.add_child(centre)
	var hurt := cap.duplicate() as CapsuleShape3D
	hurt.radius = radius * 1.15
	_hurtbox(e, hurt, Vector3(0, cap.height * 0.5, 0), 1.0, "Hurtbox")
	if def.tags.has(&"nucleo"):
		var s := SphereShape3D.new()
		s.radius = height * 0.14
		_hurtbox(e, s, Vector3(0, height * 0.62, height * 0.2), 2.2, "PuntoDebil")

## Área en la capa 5. Meta "combatant" para quien detecte el impacto.
static func _hurtbox(e: Enemy, shape: Shape3D, pos: Vector3, mult: float, node_name: String) -> void:
	var a := Area3D.new()
	a.name = node_name
	a.collision_layer = 1 << 4
	a.collision_mask = 0
	a.monitoring = false
	a.set_meta(&"damage_mult", mult)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	a.add_child(cs)
	a.position = pos
	e.add_child(a)
	a.set_meta(&"combatant", e.get_node_or_null(^"Combatant"))
	e.ready.connect(func() -> void: a.set_meta(&"combatant", e.combatant))
