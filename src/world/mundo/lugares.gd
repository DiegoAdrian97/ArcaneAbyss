extends RefCounted
const Spot := preload("res://src/world/build/poi_marjal_spot.gd")
const ALUD := preload("res://src/enemies/alud/cuerpo_alud.gd") ## las lanas teñidas de Villa Callada
const FIELTRO := preload("res://src/enemies/batan/fieltro.gd") ## los paños teñidos del Batán
const BLASON := preload("res://src/enemies/blason/cuerpo_blason.gd") ## los esmaltes del Castillo sin Blasón
const SALON := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## las telas y las lozas del Palacio de la Última Pieza
const REPARTO := preload("res://src/enemies/reparto/cuerpo_reparto.gd") ## las maderas cortadas y la tiza del Alcázar Repartido
const RIELES := preload("res://src/enemies/rieles/cuerpo_rieles.gd") ## los esmaltes y los hierros de Punta de Rieles
const LINEA_CERO := preload("res://src/world/build/linea_cero.gd")
const SENUELOS := preload("res://src/enemies/senuelos/cuerpo_senuelos.gd") ## las maderas pintadas de Los Señuelos
const ANDARIEGA := preload("res://src/enemies/andariega/cuerpo_andariega.gd") ## los ladrillos, las cales y las lonas de La Andariega
const VIVERO := preload("res://src/enemies/vivero/cuerpo_vivero.gd") ## los barros, los vidrios y los bordes de El Vivero de Huecos
const HIELO := preload("res://src/enemies/hielo/cuerpo_hielo.gd") ## los hielos y las maderas del Hielo Prometido
const MARJAL := "res://assets/regions/marjal/models/%s.glb"
## Los lugares del mundo abierto. `armar` elige el constructor por el tipo que viene en data/mundo.json (mundo.py los reparte
## sobre suelo parejo de radio `r`). Adentro de cada uno todo va en metros desde su centro, girado con el lugar.

## Quién anda suelto en cada zona. En el valle los de siempre van dos veces: los de la posta se cruzan una de cada cinco.
const GENTE := {&"valle": ["acechador", "bandolero", "bandolera", "fiera_monte", "esbirro_oseo", "toro_ceniza", "guardian_musgo", "espectro", "acechador", "bandolero", "bandolera", "fiera_monte", "esbirro_oseo", "toro_ceniza", "guardian_musgo", "espectro", "liebre_plica", "polilla_margen", "rastreador_lacre", "tintero_errante", "leon_rampante", "jabali_defensa", "mirleta_sembrada", "lis_errante", "avestruz_herradura"],
	&"ciudad": ["alabardero_laton", "bobinador", "saboteador_faro", "guardian_laton", "esbirro_oseo_laton", "espectro_laton", "candileja_fugaz", "percha_curva", "libreto_suelto", "boletero_cobre", "nudo_italiano", "zorra_manivela", "bicho_bolita", "pavo_boletos", "mono_pasamanos", "tranvia_cachorro", "pelicano_equipaje"],
	&"marjal": ["acechador_pantano", "espectro_pantano", "invocador_pantano", "guardian_pantano", "hechicero_pantano", "cordero_vaho", "sapo_azulete", "golondrina_nudo", "ovillo_fatuo", "rata_jabon", "pato_senuelo", "rana_trompo", "mosquito_barreno", "coipo_formon", "reclamo_ronco", "carpincho_tablon"],
	&"cordillera": ["acechador_hielo", "esbirro_oseo_hielo", "guardian_hielo", "hechicero_hielo", "espectro_hielo", "zorro_facetado",
		"ciervo_vitral", "garza_escarcha", "polilla_aurora", "lupa_andante", "flamenco_termometro", "abejorro_granizo", "foca_barril",
		"oso_escarchero", "langostino_pica", "alce_serrador"],
	&"desierto_cristal": ["escarabajo_vidrio", "escarabajo_vidrio", "bandolero", "hechicero", "guardian", "vitralero", "alacran_sal",
		"culebra_duna", "cernicalo_espejo", "soplador_hueco", "cangrejo_anfora", "diapason_eco", "basilisco_cuarzo",
		"avispa_aljibe", "iguana_jarro", "lagarto_clepsidra", "mirlo_ocre", "escriba_duna", "jerbo_balde", "fenec_teja", "hiena_escombro",
		"suricata_nivel", "saltamontes_escuadra", "tero_estaca", "cardon_maceta"],
	&"cumbres_eternas": ["quebrantahielo", "acechador_hielo", "guardian_hielo", "espectro_hielo", "hechicero_hielo", "cabra_cornisa", "liebre_sorda", "buho_nival",
		"mula_canto", "ariete_escarabajo", "gato_tornillo", "quirquincho_canon", "gallo_diana"],
	&"pantano_almas": ["jaulero", "sanguijuela_reina", "garza_hueso", "campanero_ahogado", "polilla_mortaja", "momio_turba", "cavaturba",
		"libelula_cirio", "sapo_vejiga", "anguila_lodo", "tejedor_juncos"],
	&"archipielago": ["velero_nubes", "velero_nubes", "espectro", "hechicero", "guardian_musgo", "rabanito_rayo", "abeja_cobre", "nube_semilla", "lima_rodante", "veleta_loca", "grulla_escritura", "hormiga_mudanza", "perro_tironeado", "murcielago_paraguas", "mojon_caminante", "caballo_carretilla"],
	&"calcinadas": ["sabueso_magma", "toro_ceniza", "esbirro_oseo", "hechicero", "pulga_ascua", "zorro_tizne", "salamandra_mecha", "carbonizado", "grillo_sonda", "perro_pumita", "caracol_toba", "cometa_carbon", "cabra_pirita", "buitre_yesca", "raya_termica"],
	&"sumergido": ["oraculo_arrecife", "oraculo_arrecife", "espectro_pantano", "guardian_pantano", "esbirro_oseo_pantano", "salamanquesa_azul", "salamanquesa_azul", "rastrillo_ciego", "rastrillo_ciego", "ermitanio_dedal", "ermitanio_dedal", "pez_lagrima", "pez_lagrima", "pez_abanico", "pez_abanico", "copa_anemona", "globo_polvera", "globo_polvera", "raya_alfombra", "medusa_mirinaque"],
	&"dimension_vacio": ["fractura_viva", "fractura_viva", "acechador_vacio", "espectro_vacio", "invocador_vacio", "guardian_vacio", "gaviota_clavos", "sierra_sorda", "grillete_gemelo", "buzo_seco", "farol_abismal", "pasaporte_alado", "valija_viuda", "candado_sordo", "farol_ausentes", "torniquete_vivo",
		"chancha_alcancia", "vizcacha_cuevera", "picaflor_sacabocado", "brocal_errante", "lamprea_flotante", "manzana_agusanada", "tucan_podador"]}
## Color de las luces de cada zona.
const LUZ := {&"valle": "ffb060", &"ciudad": "ffc878", &"marjal": "8fe0a0", &"cordillera": "9fd8ff", &"desierto_cristal": "ffc375", &"cumbres_eternas": "b5deff",
	&"pantano_almas": "67e48a", &"archipielago": "c4ffff", &"calcinadas": "ff6022", &"sumergido": "32e4db", &"dimension_vacio": "b080ff"}
const JEFES := {"desierto_cristal": "titan_sepultado", "cumbres_eternas": "guardian_tiempo", "pantano_almas": "corazon_bosque", "archipielago": "reina_reflejos",
	"calcinadas": "heraldo_eclipse", "sumergido": "coleccionista_almas", "dimension_vacio": "arquitecto_vacio", "gemelos": "gemelos_abismo"}
## Nombre de los lugares que se descubren al llegar.
const TITULOS := {"aguja": "La Aguja", "osamenta": "Los Huesos", "oasis": "El Ojo de Agua", "mercado_muerto": "El Mercado Muerto", "campana": "La Campana",
	"altar_nieve": "El Altar Blanco", "gruta": "La Gruta", "refugio": "El Refugio", "animas": "El Corro de Ánimas", "ahorcados": "El Árbol de las Jaulas", "hongal": "El Hongal",
	"barcas": "El Varadero", "isla_flotante": "La Isla Suelta", "jardin": "El Jardín", "arco_cielo": "El Arco", "espejos": "Los Espejos", "fumarola": "La Fumarola",
	"forja": "La Forja", "lava": "La Boca de Lava", "cupula": "La Cúpula", "columnata": "La Columnata", "naufragio": "El Naufragio", "ofrenda": "La Ofrenda",
	"fractura": "La Fractura", "obelisco": "El Obelisco", "jaula": "La Jaula", "mirada": "La Mirada", "torre": "La Torre", "granja": "La Granja", "posta": "La Posta",
	"aldea_barqueros": "La Aldea de los Barqueros", "muelle_barqueros": "El Muelle", "jaulas_presas": "Las Jaulas", "campanario_ahogado": "La Campana Ahogada",
	"claro_polillas": "El Claro de las Mortajas", "orilla_garzas": "La Orilla de Hueso", "charco_sanguijuelas": "El Charco Gordo",
	"aldea_turberos": "El Turbal Hondo", "cortaderos_turba": "Los Cortaderos", "relicario_turba": "El Relicario de Turba", "nido_cirios": "El Nido de Cirios",
	"pozo_vejigas": "El Pozo que Eructa", "zanja_anguilas": "La Zanja que Muerde", "juncal_tejedores": "El Juncal Trenzado",
	"aldea_vidrieros": "La Vidriera del Espejismo", "horno_sol": "El Horno de Sol", "osario_cantor": "El Osario Cantor", "aguja_cantora": "La Aguja Cantora",
	"taller_hundido": "El Taller Hundido", "caravana_enterrada": "La Caravana Enterrada",
	"aldea_fundidores": "La Costra Negra", "yunque_mayor": "El Yunque Mayor", "patio_moldes": "El Patio de los Moldes", "colada_vieja": "La Colada Vieja",
	"fuelles_muertos": "Los Fuelles Muertos", "cenizal_hondo": "El Cenizal Hondo", "escorial": "El Escorial", "chimeneas_hollin": "Las Chimeneas de Hollín",
	"boca_durmiente": "La Boca del Durmiente",
	"aldea_callados": "Villa Callada", "villa_enterrada": "La Villa de Abajo", "campanario_callado": "La Campana con Bufanda", "lengua_alud": "La Lengua del Alud",
	"corral_lana": "El Corral de Lana", "plaza_munecos": "La Plaza de los Muñecos", "la_cordada": "La Cordada", "dientes_hielo": "Los Dientes", "aliento_alud": "El Aliento",
	"fortin": "El Fortín", "menhires": "Las Piedras", "ruina": "Las Ruinas", "tumbas": "Las Tumbas", "cristales": "El Cristalar", "lenadores": "El Claro de los Leñadores", "arboleda": "La Arboleda"}
const DE := ["del Alba", "de la Ceniza", "del Viento", "de los Pasos", "del Silencio", "de la Vigilia", "del Último Farol", "de los Nombres",
	"de la Sal", "del Eco", "de Tres Lunas", "del Viajero", "de la Espera", "del Cuervo", "de la Llama Quieta", "del Vado", "de Nadie", "de Ysra", "del Norte Falso", "del Juramento"]
## Lo que quedó escrito en las tumbas y altares.
const ESCRITO := ["Caminamos hasta que el mapa se terminó. Después seguimos.", "No era un río: era una frontera. Los de la otra orilla volaban.",
	"Conté siete lunas. La octava me contó a mí.", "Si el cristal canta, no respondas.", "Aquí dejamos las armas. Volvimos por ellas al tercer día.",
	"El que duerme bajo la arena sueña con nosotros.", "La campana suena sola cuando alguien miente en el valle.", "Cambié mi nombre por agua. Volvería a hacerlo.",
	"Los espejos del cielo muestran lo que dejaste atrás.", "Fuego que no calienta: ahí empieza el Vacío.", "La Orden pasó por acá. La Orden no volvió.",
	"Todos los caminos llevan a las Agujas. Casi todos vuelven."]

var kit: RegionKit
var root: Node3D
var p: Dictionary
var x: float ## respecto del sector
var z: float
var giro: float
var rng := RandomNumberGenerator.new()
var zona: StringName
var nivel: Vector2i
var luz: Color


static func armar(k: RegionKit, lugar: Dictionary, c: Vector3) -> Node3D:
	var l := new()
	l.kit = k
	l.p = lugar
	l.x = float(lugar.x) - c.x
	l.z = float(lugar.z) - c.z
	l.zona = StringName(lugar.b)
	l.nivel = Mundo.nivel(l.zona, lugar.x, lugar.z)
	l.luz = Color(String(LUZ[l.zona]))
	l.rng.seed = hash([lugar.x, lugar.z, 3])
	l.giro = l.rng.randf() * TAU
	l.root = Node3D.new()
	l.root.name = l.uid()
	l.root.position = Vector3(l.x, k.y(l.x, l.z), l.z)
	l.root.set_meta(&"lugar", lugar)
	var before := k.region
	k.region = String(lugar.b)
	l.call(&"cofre_suelto" if lugar.t == "cofre" else StringName(lugar.t))
	k.region = before
	return l.root

func uid() -> String:
	return ficha(p)

static func ficha(lugar: Dictionary) -> String:
	return "%s_%d_%d" % [lugar.t, lugar.x, lugar.z]

func nombre(base := "") -> String:
	return titulo(p, base)

static func titulo(lugar: Dictionary, base := "") -> String:
	if lugar.t == "jefe":
		return "Dominio de " + (Database.get_def(&"enemy", StringName(JEFES[lugar.j])) as EnemyDefinition).display_name
	return "%s %s" % [base if base != "" else String(TITULOS.get(lugar.t, "Lugar")), DE[absi(hash([lugar.x, lugar.z])) % DE.size()]]

static func patrulla(k: RegionKit, parent: Node3D, id: String, at_x: float, at_z: float, c: Vector3, count: int) -> EnemySpawner:
	var zone := Mundo.datos().zona_en(c.x + at_x, c.z + at_z)
	var lv := Mundo.nivel(zone, c.x + at_x, c.z + at_z)
	var pool: Array = GENTE[zone]
	var a: String = pool[k.rng.randi() % pool.size()]
	var b: String = pool[k.rng.randi() % pool.size()]
	var before := k.region
	k.region = String(zone)
	var s := k.spawner(parent, id, at_x, at_z, [a, b] if count > 2 else [a], count, lv.x, lv.y, 7.0)
	s.elite_chance = 0.08
	k.region = before
	return s


# --- Herramientas: metros desde el centro, girados con el lugar ---

func _en(dx: float, dz: float) -> Vector2:
	return Vector2(x, z) + Vector2(dx, dz).rotated(giro)

## Modelo del kit. `rumbo` gira respecto del lugar; lo chico deja de dibujarse antes que lo grande.
func pon(modelo: String, dx := 0.0, dz := 0.0, rumbo := 0.0, escala := 1.0, dy := 0.0) -> Node3D:
	var at := _en(dx, dz)
	var n := kit.piece(root, [modelo], at.x, at.y, rumbo - giro, Callable(), escala, dy)
	if n == null:
		push_error("Falta el modelo " + modelo)
		return Node3D.new()
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		mi.visibility_range_end = clampf(mi.mesh.get_aabb().size.length() * escala * 34.0, 60.0, 520.0)
		mi.visibility_range_end_margin = 8.0
	return n

## `n` cosas en ronda, mirando al centro.
func ronda(modelos: Array, n: int, radio: float, escala := 1.0, desorden := 0.0, dy := 0.0, saltea := 0.0) -> void:
	for i in n:
		if rng.randf() < saltea:
			continue
		var a := TAU * i / n + rng.randf_range(-desorden, desorden) * 0.3
		var r := radio + rng.randf_range(-desorden, desorden)
		pon(modelos[rng.randi() % modelos.size()], cos(a) * r, sin(a) * r, -a - PI * 0.5 + rng.randf_range(-desorden, desorden) * 0.4, escala * rng.randf_range(1.0 - desorden * 0.12, 1.0 + desorden * 0.12), dy)

func planta(especie: String, dx: float, dz: float, escala := 1.0, dy := 0.0) -> void:
	var at := _en(dx, dz)
	kit.scatter(especie, at.x, at.y, escala, -1.0, dy)

func plantas(especies: Array, n: int, desde: float, hasta: float, lo := 0.8, hi := 1.4) -> void:
	for i in n:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf_range(desde * desde, hasta * hasta))
		planta(especies[rng.randi() % especies.size()], cos(a) * r, sin(a) * r, rng.randf_range(lo, hi), -0.05)

func cofre(tier: String, dx := 0.0, dz := 0.0, rumbo := 0.0, dy := 0.0) -> void:
	var at := _en(dx, dz)
	kit.chest(root, uid() + "/cofre", at.x, at.y, rumbo - giro, tier, nivel.x + 1, dy)

func recurso(tipo: String, dx: float, dz: float) -> void:
	var at := _en(dx, dz)
	kit.resource(root, tipo, at.x, at.y)
	root.get_child(-1).uid = StringName("%s/recurso_%d_%d" % [zona, roundi(float(p.x) + at.x - x), roundi(float(p.z) + at.y - z)])

func gente(n: int, dx := 0.0, dz := 0.0, radio := 6.0, quienes: Array = [], elite := 0.12) -> EnemySpawner:
	var pool: Array = quienes if not quienes.is_empty() else GENTE[zona]
	var two := [pool[rng.randi() % pool.size()], pool[rng.randi() % pool.size()]]
	var at := _en(dx, dz)
	var s := kit.spawner(root, uid() + ("" if dx == 0.0 and dz == 0.0 else "_%d_%d" % [dx, dz]), at.x, at.y, two, n, nivel.x, nivel.y, radio)
	s.elite_chance = elite
	return s

func brillo(dx := 0.0, dz := 0.0, dy := 2.0, energia := 2.4, radio := 11.0, color := Color.TRANSPARENT) -> void:
	var at := _en(dx, dz)
	kit.light(root, luz if color.a == 0.0 else color, energia, radio, at.x, at.y, dy)

func fogata(dx := 0.0, dz := 0.0) -> void:
	pon("fogata", dx, dz)
	pon("fuego", dx, dz, 0.0, 1.0, 0.12)
	var at := _en(dx, dz)
	kit.fire_light(root, Color(1.0, 0.55, 0.25), 2.6, 10.0, at.x, at.y, 0.9, true)

func humo(dx := 0.0, dz := 0.0, dy := 0.0, cuanto := 28, ancho := 1.4) -> void:
	var at := _en(dx, dz)
	kit.smoke(root, at.x, at.y, dy, cuanto, ancho)

## Al llegar, el lugar se descubre y queda en el mapa.
func descubrir(radio := 14.0, base := "") -> void:
	kit.trigger(root, uid(), x, z, Vector3(radio * 2.0, 14.0, radio * 2.0), nombre(base))

func leer(dx: float, dz: float, rumbo := 0.0) -> void:
	var at := _en(dx, dz)
	var i := Inscription.new()
	i.title = nombre()
	i.text = ESCRITO[absi(hash([p.x, p.z, 1])) % ESCRITO.size()]
	kit.interact(root, i, uid() + "/escrito", at.x, at.y, rumbo - giro)

func premio(cada := 2) -> String:
	return "raro" if absi(hash([p.x, p.z, 8])) % cada == 0 else "comun"


# --- De todas las zonas ---

func santuario() -> void:
	giro = 0.0
	kit.shrine(root, "%d_%d" % [p.x, p.z], nombre("Santuario"), x, z)
	pon("piso_circular", 0, 0, 0, 1.0, 0.02)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		pon("farol", cos(a) * 5.2, sin(a) * 5.2)
		brillo(cos(a) * 5.2, sin(a) * 5.2, 2.2, 1.1, 6.0)
	pon("menhir", -6.5, -3.0, 0.4)
	pon("menhir", 6.5, -3.2, -0.3, 0.8)

func campamento() -> void:
	fogata()
	for i in 3:
		var a := i * 2.0 + 0.4
		pon("tienda_lona", cos(a) * 6.4, sin(a) * 6.4, -a - PI * 0.5)
	pon("caja", 3.0, -3.4, 0.4)
	pon("barril", 3.9, -2.8)
	pon("lena", -2.6, 2.2, 1.1)
	pon("pieza_estandarte", -4.2, -4.4, 0.7)
	cofre(premio(3), 4.4, -4.6, 2.4)
	gente(4, 0, 0, 5.0)

func ruina() -> void:
	pon("piso_circular", 0, 0, 0, 1.0, 0.02)
	pon("muro_a", 0, -8.2)
	pon("muro_b", -7.2, -3.4, PI * 0.5)
	pon("muro_a", 7.6, -2.0, -PI * 0.5)
	pon("arco", 0, 8.4)
	pon("columna_a", -4.6, 4.4)
	pon("columna_b", 4.6, 4.4)
	pon("columna_caida", 2.6, -3.6, 0.8)
	pon("columna_b", -4.6, -4.8)
	cofre(premio(2), 0, -5.8, PI)
	leer(3.0, 6.0, PI)
	gente(3, 0, 1.5, 5.0)
	descubrir(13)

func menhires() -> void:
	ronda(["menhir"], 9, 7.0, 1.15, 0.5)
	pon("altar_antiguo", 0, 0)
	brillo(0, 0, 1.6, 2.2, 9.0)
	recurso("esencia", 2.8, 1.6)
	leer(-2.6, 2.4, 0.8)
	descubrir(9)

func torre() -> void:
	pon("torre", 0, 0)
	pon("muro_b", 6.4, 3.0, 0.9)
	pon("columna_caida", -5.6, 4.2, 0.4)
	pon("escombros", 3.6, -4.6, 1.0, 1.3)
	cofre(premio(2), -4.4, -4.4, 0.8)
	gente(3, 0, 6.0, 4.0)
	descubrir(10)

func tumbas() -> void:
	for i in 9:
		if rng.randf() < 0.85:
			pon(["tumba_a", "tumba_b", "losa_tumba"][rng.randi() % 3], (i % 3 - 1) * 3.4 + rng.randf_range(-0.4, 0.4), (floori(i / 3.0) - 1) * 3.6 + rng.randf_range(-0.4, 0.4), rng.randf_range(-0.2, 0.2))
	pon("estatua_llorona", 0, -7.6)
	pon("velas", 1.3, -6.6)
	planta("arbol_muerto_a", -7.4, -5.0, 1.0)
	leer(-1.8, -6.6)
	gente(3, 0, 0, 6.0, ["esbirro_oseo", "espectro"] if zona in [&"valle", &"desierto_cristal", &"archipielago", &"calcinadas"] else [])
	cofre("comun", 6.2, 4.8, -0.8)

## Un cofre a trasmano, entre piedras.
func cofre_suelto() -> void:
	pon("muro_b", -1.8, -2.2, 0.3)
	pon("escombros", 2.0, -1.4, 0.7)
	pon("calaveras", 1.6, 1.0, 0.3)
	cofre(premio(2), 0, -0.4, PI)
	brillo(0, 0, 1.4, 1.0, 5.0)

func veta() -> void:
	for i in 3:
		var a := i * TAU / 3.0
		recurso("mineral" if i < 2 else "esencia", cos(a) * 3.4, sin(a) * 3.4)
	plantas(["roca_a", "roca_d"], 5, 3.0, 6.5, 0.5, 1.1)
	pon("carro", 0.6, 0.4, 0.8)
	gente(2, 0, 5.0, 3.0)


# --- Valle, Agujas, Marjal, Cordillera ---

func granja() -> void:
	pon("molino", -9.0, -7.0, 0.6)
	pon("casa_b", 5.0, -8.0, PI)
	pon("galpon", 10.0, 5.0, PI * 0.5)
	pon("pozo", 0, 0)
	pon("heno", 4.6, 6.4, 0.5)
	pon("heno", 6.0, 8.2, 1.2)
	pon("carro", -3.4, 6.0, 0.9)
	for i in 5:
		pon("cerca", -13.0 + i * 2.6, 12.5)
	for i in 60:
		planta("trigo", -11.0 + (i % 10) * 0.95, 4.6 + floori(i / 10.0) * 1.1, 1.0 + rng.randf() * 0.3, -0.02)
	humo(5.0, -8.0, 6.0, 16, 0.9)
	cofre("comun", 12.4, 1.2, PI * 0.5)
	recurso("hierba", -5.0, -1.4)
	gente(3, 2.0, 3.0, 6.0, ["bandolero", "bandolera", "fiera_monte"])
	descubrir(17)

func arboleda() -> void:
	var viejo: String = {&"marjal": "sauce", &"valle": "arbol_roble_viejo"}.get(zona, "arbol_dorado")
	planta(viejo, 0, -1.5, 1.7, -0.2)
	plantas(["flor_a", "flor_b", "lavanda"], 26, 2.5, 9.0)
	plantas(["helecho", "hongo_a"], 12, 5.0, 10.5)
	pon("altar_antiguo", 0, 2.4)
	pon("velas", 0.9, 3.0)
	recurso("hierba", -3.4, 2.6)
	recurso("hierba", 3.8, 1.2)
	recurso("esencia", -2.0, -5.4)
	brillo(0, 1.0, 3.0, 1.6, 12.0, Color("bfe88a"))
	descubrir(10)

func lenadores() -> void:
	fogata(2.0, 1.0)
	pon("tienda_lona", -4.6, -4.4, 0.7)
	pon("casa_a", 6.0, -5.6, PI)
	for q: Vector2 in [Vector2(-5.4, 3.0), Vector2(-3.2, 4.8), Vector2(-6.2, 5.6)]:
		pon("lena", q.x, q.y, rng.randf() * 3.0)
	plantas(["tocon", "tocon", "tronco_caido"], 9, 5.0, 11.0)
	recurso("madera", 9.0, 5.0)
	recurso("madera", -9.0, 0.5)
	cofre("comun", 2.4, -4.0, PI)
	gente(3, 0, 3.0, 5.0, ["bandolero", "bandolera"])

func posta() -> void:
	pon("taberna", 0, -5.0, PI)
	pon("establo", -9.4, 3.4, PI * 0.5)
	pon("cartel", 3.4, 6.2)
	pon("farol", -2.8, 3.8)
	pon("farol", 4.0, 2.8)
	brillo(-2.8, 3.8, 2.3, 1.8, 8.0)
	brillo(4.0, 2.8, 2.3, 1.8, 8.0)
	pon("carro", 7.6, 3.6, 1.2)
	pon("barril", 5.2, -1.0)
	humo(2.0, -6.0, 8.0, 18, 0.9)
	cofre("comun", 8.8, -3.0, -PI * 0.5)
	recurso("hierba", 9.0, 7.0)
	descubrir(13)

func fortin() -> void:
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			pon("torre_vigia", s * 12.0, t * 12.0, 0.0)
		for i in 7:
			var along := -9.0 + i * 3.0
			pon("pieza_pared_piedra", s * 12.0, along, PI * 0.5)
			if s < 0.0 or absf(along) > 2.0: # la puerta
				pon("pieza_pared_piedra", along, s * 12.0)
	fogata(0, 2.0)
	pon("tienda_lona", -6.0, -5.6, 0.5)
	pon("tienda_lona", 6.0, -5.6, -0.5)
	pon("yunque", 6.4, 3.4)
	pon("estanteria", -8.6, 1.0, PI * 0.5)
	pon("pieza_estandarte", 0, -8.4)
	cofre("raro", 0, -9.8, PI)
	gente(5, 0, 0, 7.0, [], 0.2)
	gente(2, 0, 16.0, 3.0)
	descubrir(16)

func hongal() -> void:
	plantas(["hongo_gigante"], 7, 3.5, 10.0, 0.9, 2.2)
	plantas(["hongo_b", "hongo_c", "hongo_a"], 30, 1.5, 11.0, 0.8, 2.2)
	for i in 3:
		var a := i * TAU / 3.0
		brillo(cos(a) * 5.0, sin(a) * 5.0, 2.4, 1.6, 9.0, Color("35d6b0"))
	recurso("hierba", 1.0, 1.0)
	recurso("esencia", -2.0, -2.4)
	cofre("comun", 0, -5.6, PI)
	gente(3, 0, 0, 6.0)
	descubrir(11)

func barcas() -> void:
	pon("barca", -3.0, 1.0, 0.4)
	pon("barca", 3.6, -2.0, 1.7, 1.0, -0.12).rotation.z = 0.5
	pon("barca", 0.6, 5.4, 2.6, 0.9, 0.25).rotation.z = 2.9
	pon("farol", -0.6, -1.6)
	brillo(-0.6, -1.6, 2.2, 1.8, 8.0)
	pon("costal", 1.0, -4.2)
	pon("caja", 1.9, -4.8, 0.3)
	plantas(["juncos"], 18, 4.0, 10.0)
	cofre("comun", -5.0, -4.0, 0.7)
	gente(3, 0, 2.0, 6.0)

func cristales() -> void:
	plantas(["cristal_a", "cristal_b"], 12, 2.5, 10.0, 1.0, 2.8)
	plantas(["cristal_gigante"], 2, 4.0, 8.0, 0.8, 1.2)
	recurso("esencia", 0, 2.0)
	recurso("esencia", 2.2, -1.6)
	brillo(0, 0, 2.4, 2.4, 13.0, Color("d08aff"))
	gente(3, 0, 5.0, 5.0)
	descubrir(11)

func refugio() -> void:
	pon("casa_c", 0, -3.4, PI)
	fogata(1.6, 4.0)
	pon("lena", -3.6, 3.0, 0.3)
	pon("cerca", -4.8, 6.0)
	pon("cerca", 4.8, 6.0)
	pon("farol", 3.6, 1.2)
	brillo(3.6, 1.2, 2.2, 1.8, 9.0, Color("ffb060"))
	humo(0, -3.4, 7.0, 18, 0.9)
	var at := _en(-1.6, 4.6)
	kit.interact(root, Bed.new(), uid() + "/catre", at.x, at.y, -giro)
	cofre("comun", 4.8, -1.6, -PI * 0.5)
	descubrir(11)

func gruta() -> void:
	pon("boca_gruta", 0, 0)
	brillo(0, 1.4, 1.8, 2.4, 9.0)
	cofre("oculto" if absi(hash([p.x, p.z])) % 3 == 0 else "raro", 0, 2.6, PI)
	pon("huesos", -1.4, -1.0, 0.6)
	recurso("mineral", 1.4, 0.6)
	gente(3, 0, -9.0, 4.0)
	descubrir(11)


# --- Desierto de Cristal ---

func aguja() -> void:
	pon("aguja_colosal", 0, 0, 0, rng.randf_range(0.75, 1.25))
	brillo(0, 5.0, 3.0, 3.0, 16.0, Color("ff9ad8"))
	recurso("esencia", -4.6, 6.6)
	recurso("esencia", 5.8, 7.0)
	gente(3, 0, 10.0, 5.0)
	descubrir(13)

func osamenta() -> void:
	pon("costillar", 0, 0)
	pon("escombros", -4.4, 5.0, 0.4)
	cofre(premio(2), 0.4, 0.8, 0.0)
	gente(4, 0, 4.0, 6.0)
	descubrir(14)

func oasis() -> void:
	pon("pozo", 0, 0)
	plantas(["sauce", "arbol_joven"], 5, 4.0, 8.5, 0.8, 1.2)
	plantas(["juncos", "flor_b", "helecho"], 30, 1.8, 7.0)
	pon("tienda_lona", 6.0, -4.0, -0.8)
	recurso("hierba", -2.6, 2.4)
	recurso("hierba", 2.8, 3.4)
	brillo(0, 0, 2.0, 1.4, 10.0, Color("bfe88a"))
	var at := _en(6.0, -1.2)
	kit.interact(root, Bed.new(), uid() + "/catre", at.x, at.y, -giro)
	descubrir(10)

func mercado_muerto() -> void:
	for i in 6:
		var s := -1.0 if i % 2 else 1.0
		var n := pon("puesto_mercado", s * 5.0, -8.0 + floori(i / 2.0) * 7.0, -s * PI * 0.5)
		if i in [1, 4]:
			n.rotation.x = 0.35
	pon("carro", 0.6, -9.0, 0.3).rotation.z = 0.5
	for i in 7:
		pon(["barril", "caja", "costal"][i % 3], rng.randf_range(-3.6, 3.6), rng.randf_range(-9.0, 9.0), rng.randf() * TAU)
	pon("columna_a", -10.0, 0)
	pon("columna_b", 10.0, 2.0)
	cofre("raro", 0, 9.8, 0)
	gente(5, 0, 0, 7.0)
	descubrir(15)


# --- Cumbres Eternas ---

func campana() -> void:
	pon("campanario", 0, 0)
	brillo(0, 0, 4.0, 2.4, 14.0)
	pon("escalinata", 0, 6.0, 0, 0.6, -0.4)
	leer(3.4, 6.0, 0)
	cofre(premio(2), 0, -6.4, PI)
	gente(3, 0, 10.0, 4.0)
	descubrir(12)

func altar_nieve() -> void:
	pon("altar_hielo", 0, 0)
	brillo(0, 0.4, 2.6, 2.6, 13.0)
	recurso("esencia", 4.4, 5.0)
	leer(-3.6, 5.0)
	gente(3, 0, 7.0, 4.0)
	descubrir(11)


# --- Pantano de las Almas ---

func animas() -> void:
	ronda(["tumba_a", "tumba_b", "menhir"], 10, 7.4, 0.9, 0.6)
	pon("circulo_piedra", 0, 0, 0, 1.4)
	pon("brasero", 0, 0)
	for i in 3:
		var a := i * TAU / 3.0
		pon("velas", cos(a) * 3.0, sin(a) * 3.0)
	brillo(0, 0, 1.8, 3.0, 13.0)
	cofre("comun", 0, -5.4, PI)
	gente(4, 0, 0, 5.0, ["anima_lodo", "espectro_pantano"], 0.2)
	descubrir(11)

func ahorcados() -> void:
	pon("arbol_ahorcado", 0, 0, 0, rng.randf_range(0.95, 1.3))
	pon("huesos", 2.4, 2.0, 0.4)
	pon("calaveras", -2.2, 2.8, 1.0)
	pon("farol", 4.6, 4.0)
	brillo(4.6, 4.0, 2.2, 2.0, 9.0)
	leer(-4.2, 3.8)
	cofre(premio(2), 0, -4.4, PI)
	gente(3, 0, 6.0, 5.0)
	descubrir(11)


# --- La aldea de los barqueros (sector a mano del Pantano) ---

## Modelo del Marjal (pilote, tablado, bote, secadero), a una altura sobre el suelo.
func marjal(modelo: String, dx: float, dz: float, rumbo := 0.0, medida := Vector3.ONE, dy := 0.0) -> Node3D:
	var at := _en(dx, dz)
	var n := (load(MARJAL % modelo) as PackedScene).instantiate() as Node3D
	n.scale = medida
	return kit.add(root, n, at.x, at.y, rumbo - giro, dy, modelo)

## Plataforma de w × d con pilotes; `alto` es lo de arriba, sobre el suelo del centro.
func tarima(dx: float, dz: float, w: float, d: float, alto: float) -> void:
	var at := _en(dx, dz)
	var top := kit.y(at.x, at.y) + alto
	marjal("tablado", dx, dz, 0.0, Vector3(w / 4.0, 1, d / 4.0), alto)
	kit.add(root, kit.solid(Vector3(w, 0.22, d)), at.x, at.y, -giro, alto - 0.22, "Piso")
	for sx: float in [-0.45, 0.45]:
		for sz: float in [-0.45, 0.45]:
			var q := _en(dx + sx * w, dz + sz * d)
			var h := top - kit.y(q.x, q.y) + 0.2
			if h > 0.3:
				marjal("pilote", dx + sx * w, dz + sz * d, 0.0, Vector3(1.4, h, 1.4), -0.3)

## Casa sobre pilotes mirando al centro de la aldea, con su escalera y su farol.
func palafito(modelo: String, dx: float, dz: float, escala: float) -> void:
	var rumbo := atan2(dx, dz)
	var frente := -Vector2(dx, dz).normalized()
	tarima(dx, dz, 6.4, 6.0, 1.3)
	pon(modelo, dx, dz, rumbo, escala, 1.35)
	pon("escalera_mano", dx + frente.x * 3.6, dz + frente.y * 3.6, rumbo, 0.55, -0.1)
	farol(dx + frente.x * 4.4 + frente.y * 2.0, dz + frente.y * 4.4 - frente.x * 2.0)

func farol(dx: float, dz: float) -> void:
	var at := _en(dx, dz)
	kit.add(root, Lantern.new(), at.x, at.y, -giro, 0.0, "Farol")

## Jaula de ánima colgada de un poste.
func jaula_colgada(dx: float, dz: float, encendida := true) -> void:
	marjal("pilote", dx, dz, 0.0, Vector3(1.3, 3.8, 1.3), -0.1)
	marjal("pilote", dx, dz, 0.0, Vector3(0.8, 1.2, 0.8), 3.6).rotation.z = -PI * 0.5
	pon("cadena", dx + 1.1, dz, 0.0, 0.22, 3.6)
	pon("jaula", dx + 1.1, dz, 0.0, 1.0, 3.15)
	if encendida:
		brillo(dx + 1.1, dz, 2.0, 0.9, 5.0, Color("67e48a"))

## Bloque con su colisión puesto por el centro: gira sobre su medio y no sobre la base.
func _centrado(size: Vector3, mat: String, giro_z := 0.0) -> Node3D:
	var eje := Node3D.new()
	eje.rotation.z = giro_z
	eje.add_child(kit.block(size, mat, Vector3(0, -size.y * 0.5, 0)), true)
	return eje

func inscripcion(id: String, dx: float, dz: float, titulo_: String, texto: String) -> void:
	var at := _en(dx, dz)
	var i := Inscription.new()
	i.title = titulo_
	i.text = texto
	kit.interact(root, i, uid() + "/" + id, at.x, at.y, -giro)

## Objetivo de misión: `id` es la instancia, `objetivo` lo que pide el paso.
func marca(id: String, objetivo: String, look: String, cartel: String, dx: float, dz: float, eco := "", dy := 0.0) -> void:
	var at := _en(dx, dz)
	var q := Spot.new()
	q.look = look
	q.quest_id = StringName(objetivo)
	q.label = cartel
	q.echo = eco
	kit.interact(root, q, id, at.x, at.y, -giro, dy)

## Grupo de un solo lugar con los enemigos pedidos.
func manada(id: String, quienes: Array, n: int, dx: float, dz: float, radio := 6.0) -> void:
	var at := _en(dx, dz)
	kit.spawner(root, id, at.x, at.y, quienes, n, nivel.x, nivel.y, radio).elite_chance = 0.08

## Zona con nombre propio: la que las misiones piden alcanzar.
func zona_mision(id: String, titulo_: String, radio: float) -> void:
	kit.trigger(root, id, x, z, Vector3(radio * 2.0, 14.0, radio * 2.0), titulo_)

## Un vecino y los puntos de su rutina (los puntos van antes: los busca al entrar al árbol).
func _punto(nombre_: String, dx: float, dz: float, mira := Vector2.ZERO) -> void:
	var at := _en(dx, dz)
	var m := Marker3D.new()
	kit.add(root, m, at.x, at.y, RegionKit.face(dx, dz, mira.x, mira.y), 0.05, nombre_)
	m.add_to_group(&"spots", true)

func _vecino(id: String, dx: float, dz: float) -> void:
	var at := _en(dx, dz)
	var n := Npc.new()
	n.npc_id = StringName(id)
	kit.add(root, n, at.x, at.y, 0.0, 0.1, "Npc_" + id)

## Sin pasto bajo lo construido.
func _sin_pasto(dx: float, dz: float, r: float) -> void:
	for j in range(-int(r), int(r) + 1):
		for i in range(-int(r), int(r) + 1):
			if i * i + j * j <= r * r:
				var at := _en(dx + i, dz + j)
				kit.data.grass[kit.data.index_at(at.x, at.y)] = 0

func aldea_barqueros() -> void:
	giro = 0.0
	for q: Array in [["casa_c", 0, -19, 0.66], ["casa_a", -17, -11, 0.58], ["casa_b", 17, -11, 0.54], ["casa_c", -21, 7, 0.62], ["casa_a", 20, 7, 0.55]]:
		palafito(q[0], q[1], q[2], q[3])
		_sin_pasto(q[1], q[2], 4.0)
	_sin_pasto(0, 0, 9.0)
	fogata(0, 0)
	fogata(-11, 15)
	pon("olla", 1.6, -0.8)
	pon("mesa", 5.0, 2.6, 0.4)
	pon("silla", 5.2, 4.0, PI)
	pon("silla", 3.4, 2.0, -1.1)
	pon("puesto_mercado", -9.0, -3.0, PI * 0.5)
	for q: Array in [["barril", -8.4, 0.6], ["barril", -9.4, 1.2], ["caja", -7.6, -6.0], ["caja", 9.0, -3.0], ["costal", 8.2, -4.4], ["lena", -4.6, -6.0],
			["barril", 13.0, 3.6], ["caja", 12.4, 5.0], ["costal", -15.0, 1.6], ["lena", 9.0, 15.0]]:
		pon(q[0], q[1], q[2], rng.randf() * TAU)
	# Redes secándose y los botes en seco.
	for q: Array in [[-15, 17, 0.5], [-8, 21, 0.1], [13, 18, -0.4], [17, 16, -1.0]]:
		marjal("secadero", q[0], q[1], q[2])
	pon("barca", 9.0, 22.0, 1.2)
	pon("barca", -20.0, 18.0, 2.0).rotation.z = 2.9
	for q: Vector2 in [Vector2(9, -10), Vector2(-9, -13), Vector2(11, 11)]:
		jaula_colgada(q.x, q.y)
	for q: Vector2 in [Vector2(-5, -9), Vector2(5, -9), Vector2(-4, 11), Vector2(4, 11), Vector2(2.5, 19), Vector2(-2.5, -25), Vector2(2.5, -31)]:
		farol(q.x, q.y)
	brillo(0, 0, 4.0, 1.2, 20.0, Color("ffb060"))
	inscripcion("tabla", -4.0, -13.0, "La tabla de la aldea", "Se cruza de día. Se paga al bajar. Al que venga con jaula no se lo cruza.")
	_punto("barqueros_fogata", -2.4, 2.2)
	_punto("barqueros_mesa", 6.8, 1.0, Vector2(5, 2.6))
	_punto("barqueros_redes", -9.0, 18.0, Vector2(-8, 21))
	_punto("barqueros_muelle", 1.2, 23.0, Vector2(0, 40))
	_punto("barqueros_jaulas", 9.5, -7.5, Vector2(10, -10))
	_punto("barqueros_puesto", -11.2, -3.0, Vector2(0, -3))
	_punto("barqueros_lena", -5.8, -4.0, Vector2(-4.6, -6))
	_punto("barqueros_orilla", -13.0, 13.0, Vector2(-11, 15))
	_vecino("anacleta", -2.4, 2.2)
	_vecino("lucio", 1.2, 23.0)
	_vecino("benigno", -9.0, 18.0)
	_vecino("candelaria", 9.5, -7.5)
	_vecino("severino", -11.2, -3.0)
	# Monte alrededor, para que la aldea no quede en un baldío.
	for i in 40:
		var a := TAU * i / 40.0
		if sin(a) > 0.75: # la bajada al muelle
			continue
		var r := rng.randf_range(28.0, 36.0)
		planta(["sauce", "arbol_mangle", "pino_cipres", "arbol_muerto_b"][i % 4], cos(a) * r, sin(a) * r, rng.randf_range(0.9, 1.4), -0.15)
	plantas(["juncos", "helecho", "hongo_c", "raiz_a"], 90, 26.0, 40.0)
	_maleza(420)
	descubrir(26)

## Matas en todo el sector, afuera de los lugares.
func _maleza(n: int) -> void:
	for i in n:
		var q := Vector2(rng.randf_range(-126, 126), rng.randf_range(-126, 126))
		var wx: float = q.x - x + float(p.x)
		var wz: float = q.y - z + float(p.z)
		if Mundo.FIJOS.any(func(f: Dictionary) -> bool: return Vector2(f.x - wx, f.z - wz).length() < float(f.r)):
			continue
		var wet := kit.data.surface[kit.data.index_at(q.x, q.y)] == 4
		var especie: String = "juncos" if wet else ["helecho", "hongo_b", "hongo_c", "juncos", "raiz_a", "tocon"][rng.randi() % 6]
		kit.scatter(especie, q.x, q.y, rng.randf_range(0.8, 1.5), -1.0, -0.05)

## Lo que se mueve sin pelear: ciervos, pájaros y luciérnagas del sector de la aldea.
static func fauna(c: Vector3) -> Fauna:
	var f := Fauna.new()
	f.name = "Fauna"
	var at := func(wx: float, wz: float) -> Vector2: return Vector2(wx - c.x, wz - c.z)
	var herds: Array[Dictionary] = [{"at": at.call(-1890, 275), "kind": &"ciervo", "n": 4, "r": 8.0}, {"at": at.call(-2025, 300), "kind": &"ciervo", "n": 3, "r": 7.0}]
	f.herds = herds
	f.flocks = PackedVector2Array([at.call(-1975, 412), at.call(-1900, 395), at.call(-1880, 300), at.call(-1990, 330)])
	f.damp = PackedVector2Array([at.call(-1944, 405), at.call(-1975, 425), at.call(-1910, 425), at.call(-2015, 430), at.call(-1850, 440), at.call(-1832, 372), at.call(-1900, 340)])
	for q: Array in [[-1944, 365], [-1896, 334], [-1975, 300]]:
		var v: Vector2 = at.call(q[0], q[1])
		f.meadows.append(Vector3(v.x, v.y, 7.0))
	return f

func muelle_barqueros() -> void:
	giro = 0.0
	var agua := Mundo.datos().agua_en(p.x, p.z)
	var top := maxf(agua, 10.4) + 0.45
	var tramo := func(dx: float, dz: float, w: float, d: float) -> void:
		var at := _en(dx, dz)
		tarima(dx, dz, w, d, top - kit.y(at.x, at.y))
	for i in 9:
		tramo.call(0.0, -18.0 + i * 4.0, 3.2, 4.0)
	tramo.call(-4.0, 18.0, 4.8, 4.0)
	tramo.call(0.0, 18.0, 3.2, 4.0)
	tramo.call(4.0, 18.0, 4.8, 4.0)
	# Rampa desde la orilla.
	var from := _en(0, -23.0)
	var rise := top - kit.y(from.x, from.y)
	var rampa := marjal("pasarela", 0.0, -21.5, -PI * 0.5, Vector3(0.78, 1, 1.2))
	rampa.position.y = top - rise * 0.5 - root.position.y
	rampa.rotation.z = atan2(rise, 3.0) # +X del modelo mira hacia el muelle
	var cuesta := Node3D.new()
	cuesta.basis = Basis.from_euler(Vector3(0, -PI * 0.5, atan2(rise, 3.0)))
	cuesta.add_child(kit.solid(Vector3(Vector2(3.0, rise).length(), 0.2, 3.1), Vector3(0, -0.2, 0)))
	cuesta.position = rampa.position
	root.add_child(cuesta)
	for q: Array in [[-3.0, 8.0, 0.1], [3.2, 2.0, -0.15], [-7.5, 17.0, 1.4], [3.4, 14.0, 0.3], [9.0, 12.0, 2.2]]:
		var at := _en(q[0], q[1])
		pon("barca", q[0], q[1], q[2], 1.0, maxf(agua, 10.4) - 0.1 - kit.y(at.x, at.y))
	for q: Vector2 in [Vector2(1.9, -6.0), Vector2(-1.9, 8.0), Vector2(5.8, 19.4)]:
		var at := _en(q.x, q.y)
		var base := top - kit.y(at.x, at.y)
		marjal("pilote", q.x, q.y, 0.0, Vector3(1.0, 2.2, 1.0), base)
		pon("velas", q.x, q.y, 0.0, 0.8, base + 2.2)
		brillo(q.x, q.y, base + 2.6, 1.4, 9.0, Color("ffb060"))
	plantas(["juncos"], 40, 7.0, 20.0)
	plantas(["nenufar"], 14, 6.0, 18.0)
	zona_mision("muelle_barqueros", "El Muelle", 14.0)

## Donde alguien guarda ánimas: la tienda, las jaulas y su cuaderno.
func jaulas_presas() -> void:
	giro = 0.0
	pon("tienda_lona", -6.0, -5.0, 0.7)
	fogata(1.0, -2.0)
	for q: Vector2 in [Vector2(6, -6), Vector2(8, 2), Vector2(2, 8), Vector2(-7, 5)]:
		jaula_colgada(q.x, q.y)
	pon("jaula_circular", -1.0, 4.0, 0.3, 0.7)
	pon("carro", -8.0, -0.6, 1.2)
	marca("jaula_anima_1", "jaula_anima", "luz", "Abrir la jaula", 6.8, -4.2, "«¿Ya cruzamos? Yo pagué.»")
	marca("jaula_anima_2", "jaula_anima", "luz", "Abrir la jaula", 7.4, 4.0, "«Me llamaba de otra manera. No me la acuerdo.»")
	marca("jaula_anima_3", "jaula_anima", "luz", "Abrir la jaula", -5.6, 6.4, "«No me sueltes todavía. Allá no hay nada abierto.»")
	marca("cuaderno_jaulero", "cuaderno_jaulero", "papeles", "Tomar el cuaderno", -3.8, -3.0)
	manada("aldea_jauleros", ["jaulero"], 3, 0.0, 2.0, 7.0)
	cofre("raro", -8.4, -7.4, 0.8)
	plantas(["arbol_muerto_c", "arbol_muerto_b"], 8, 13.0, 19.0, 0.9, 1.3)
	zona_mision("jaulas_barqueros", "Las Jaulas", 15.0)

func campanario_ahogado() -> void:
	giro = 0.0
	marjal("pilote", -1.4, 0.0, 0.0, Vector3(2.6, 3.4, 2.6), -0.2)
	marjal("pilote", 1.4, 0.0, 0.0, Vector3(2.6, 3.4, 2.6), -0.2)
	marjal("pilote", -1.7, 0.0, 0.0, Vector3(1.8, 3.4, 1.8), 3.0).rotation.z = -PI * 0.5
	pon("campana", 0.0, 0.0, 0.0, 1.0, 0.5)
	pon("muro_a", -2.0, -7.5)
	pon("muro_b", 7.0, -2.0, -PI * 0.5)
	pon("columna_caida", -6.0, 3.0, 0.9)
	for i in 5:
		pon(["tumba_a", "tumba_b"][i % 2], -6.0 + i * 3.0, 7.5 + (i % 2), rng.randf_range(-0.3, 0.3))
	brillo(0, 0, 2.6, 2.4, 13.0)
	manada("aldea_campaneros", ["campanero_ahogado"], 3, 0.0, 4.0)
	manada("aldea_campaneros_polillas", ["campanero_ahogado", "polilla_mortaja"], 3, -10.0, -4.0, 4.0)
	recurso("esencia", 5.0, 4.6)
	cofre("comun", 1.0, -5.8, PI)
	inscripcion("lapida", -4.0, -5.0, "Bajo la campana", "Tocaba para que las ánimas supieran dónde estaba la orilla. El último campanero siguió tocando bajo el agua.")
	zona_mision("campanario_ahogado", "La Campana Ahogada", 14.0)

func claro_polillas() -> void:
	pon("arbol_ahorcado", 0, 0)
	ronda(["velas"], 7, 4.6, 1.0, 0.4)
	pon("calaveras", 2.6, 2.2)
	pon("huesos", -3.0, 1.4, 0.8)
	brillo(0, 0, 3.0, 1.8, 12.0, Color("d9f0e0"))
	manada("aldea_polillas", ["polilla_mortaja"], 5, 0.0, 0.0, 8.0)
	plantas(["hongo_b", "hongo_c"], 30, 3.0, 11.0, 0.9, 1.9)
	recurso("hierba", -5.0, -4.0)
	cofre(premio(2), 0, -5.0, PI)
	zona_mision("claro_polillas", "El Claro de las Mortajas", 13.0)

func orilla_garzas() -> void:
	pon("barca", -3.0, 2.0, 0.8).rotation.z = 0.6
	pon("huesos", 1.0, -1.0)
	pon("huesos", 4.0, 3.0, 2.0)
	pon("calaveras", -1.0, -4.0, 1.0)
	plantas(["juncos"], 45, 3.0, 13.0, 0.9, 1.6)
	brillo(0, 0, 1.6, 1.2, 9.0)
	manada("aldea_garzas", ["garza_hueso"], 4, 0.0, 0.0, 8.0)
	recurso("hierba", 5.0, -3.0)
	recurso("madera", -6.0, -3.0)
	zona_mision("orilla_garzas", "La Orilla de Hueso", 13.0)

func charco_sanguijuelas() -> void:
	giro = 0.0
	marjal("secadero", -4.0, -6.0, 0.3)
	pon("barca", 4.0, -4.0, 2.2)
	pon("caja", -2.0, -5.0, 0.6)
	plantas(["juncos", "nenufar"], 40, 2.0, 12.0, 0.9, 1.5)
	brillo(0, 0, 1.4, 1.4, 10.0, Color("8fe0a0"))
	marca("red_hundida_1", "red_hundida", "carga", "Sacar la red", -5.0, -2.0)
	marca("red_hundida_2", "red_hundida", "carga", "Sacar la red", 2.0, 3.0)
	marca("red_hundida_3", "red_hundida", "carga", "Sacar la red", 6.0, -7.0)
	manada("aldea_sanguijuelas", ["sanguijuela_reina"], 3, 0.0, 0.0, 7.0)
	recurso("esencia", -6.0, 4.0)
	zona_mision("charco_sanguijuelas", "El Charco Gordo", 13.0)


# --- El Turbal Hondo (sector a mano del Pantano, al sur de los barqueros) ---
# Los turberos cortan la turba en bancales, la secan en pilas y la queman en el horno. Cortando hondo empezaron a salir
# los ahogados que la Hermandad enterró ahí para que el pantano guardara lo que decían.

## Casa de ladrillo de turba sobre zócalo de piedra, techo de paja y chimenea. El frente (-Z) mira a `rumbo`.
func casa_turba(dx: float, dz: float, rumbo: float, w := 6.0, d := 5.0, h := 2.4) -> void:
	var t := 0.55
	var casa := Node3D.new()
	var muro := func(size: Vector3, at: Vector3) -> void:
		casa.add_child(kit.box(size, "ladrillo_oscuro", at), true)
		casa.add_child(kit.solid(size, at), true)
	casa.add_child(kit.box(Vector3(w + 0.3, 0.4, d + 0.3), "piedra_rustica", Vector3(0, -0.2, 0)), true)
	muro.call(Vector3(w, h, t), Vector3(0, 0.2, d * 0.5 - t * 0.5))
	for s: float in [-1.0, 1.0]:
		muro.call(Vector3(t, h, d), Vector3(s * (w * 0.5 - t * 0.5), 0.2, 0))
		muro.call(Vector3((w - 1.3) * 0.5, h, t), Vector3(s * (0.65 + (w - 1.3) * 0.25), 0.2, -d * 0.5 + t * 0.5))
		for q: float in [-1.0, 1.0]:
			casa.add_child(kit.cylinder(0.15, 0.12, h + 0.4, "madera_viga", Vector3(s * w * 0.5, 0.0, q * d * 0.5)), true)
	casa.add_child(kit.box(Vector3(1.7, 0.42, t + 0.08), "madera_viga", Vector3(0, h - 0.22, -d * 0.5 + t * 0.5)), true)
	casa.add_child(kit.box(Vector3(w + 0.4, 0.22, 0.22), "madera_viga", Vector3(0, h + 0.2, 0)), true)
	casa.add_child(kit.gable(w + 1.0, d + 1.1, 1.8, "paja", Vector3(0, h + 0.2, 0)), true)
	casa.add_child(kit.block(Vector3(0.75, 1.9, 0.75), "piedra_rustica", Vector3(w * 0.5 - 0.8, h - 0.1, d * 0.2)), true)
	var at := _en(dx, dz)
	kit.add(root, casa, at.x, at.y, rumbo - giro, 0.0, "CasaTurba")
	var humero := Vector2(w * 0.5 - 0.8, d * 0.2).rotated(-rumbo) + Vector2(dx, dz)
	humo(humero.x, humero.y, h + 1.9, 16, 0.8)
	_sin_pasto(dx, dz, maxf(w, d) * 0.6)

## Pila de panes de turba secándose, cruzados capa por capa.
func pila_turba(dx: float, dz: float, rumbo: float, capas := 4) -> void:
	var pila := Node3D.new()
	for c in capas:
		for i in 3:
			var size := Vector3(1.1, 0.26, 0.34) if c % 2 == 0 else Vector3(0.34, 0.26, 1.1)
			var off := (i - 1) * 0.38
			var at := Vector3(0, c * 0.26, off) if c % 2 == 0 else Vector3(off, c * 0.26, 0)
			pila.add_child(kit.box(size * Vector3(rng.randf_range(0.92, 1.05), 1, 1), "ladrillo_oscuro", at), true)
	pila.add_child(kit.solid(Vector3(1.1, capas * 0.26, 1.1)), true)
	var q := _en(dx, dz)
	kit.add(root, pila, q.x, q.y, rumbo - giro, -0.04, "PilaTurba")

## Secadero de turba: dos caballetes y tablas con panes encima.
func secadero_turba(dx: float, dz: float, rumbo: float) -> void:
	var s := Node3D.new()
	for x_: float in [-1.6, 1.6]:
		for z_: float in [-0.5, 0.5]:
			s.add_child(kit.cylinder(0.08, 0.07, 1.2, "madera_viga", Vector3(x_, 0, z_)), true)
	s.add_child(kit.box(Vector3(3.8, 0.08, 1.3), "madera_tabla", Vector3(0, 1.2, 0)), true)
	for i in 7:
		s.add_child(kit.box(Vector3(0.36, 0.22, 0.95), "ladrillo_oscuro", Vector3(-1.5 + i * 0.5, 1.28, rng.randf_range(-0.08, 0.08))), true)
	s.add_child(kit.solid(Vector3(3.8, 1.3, 1.3)), true)
	var q := _en(dx, dz)
	kit.add(root, s, q.x, q.y, rumbo - giro, 0.0, "SecaderoTurba")

## Horno redondo donde se quema la turba para hacer carbón de pantano.
func horno_turba(dx: float, dz: float) -> void:
	var h := Node3D.new()
	h.add_child(kit.cylinder(1.7, 1.2, 2.3, "piedra_rustica", Vector3.ZERO, 14), true)
	h.add_child(kit.cylinder(0.55, 0.45, 1.0, "piedra_rustica", Vector3(0, 2.3, 0), 10), true)
	h.add_child(kit.box(Vector3(0.9, 0.9, 0.3), "hierro", Vector3(0, 0.15, -1.55)), true)
	h.add_child(kit.solid(Vector3(2.8, 2.6, 2.8)), true)
	var q := _en(dx, dz)
	kit.add(root, h, q.x, q.y, -giro, 0.0, "HornoTurba")
	humo(dx, dz, 3.3, 30, 1.2)
	var boca := _en(dx, dz - 1.9)
	kit.fire_light(root, Color(1.0, 0.45, 0.15), 2.2, 7.0, boca.x, boca.y, 0.6, true)

## Bancal de turba: un escalón de turba cortada a pala, con la cara recta hacia la zanja.
func bancal(dx: float, dz: float, rumbo: float, largo: float, alto := 0.8) -> void:
	var b := Node3D.new()
	b.add_child(kit.box(Vector3(largo, alto, 2.4), "ladrillo_oscuro", Vector3(0, -0.15, 0)), true)
	b.add_child(kit.box(Vector3(largo * 0.96, 0.18, 2.2), "paja", Vector3(0, alto - 0.2, 0.05)), true)
	b.add_child(kit.solid(Vector3(largo, alto - 0.1, 2.4), Vector3(0, -0.15, 0)), true)
	var q := _en(dx, dz)
	kit.add(root, b, q.x, q.y, rumbo - giro, 0.0, "Bancal")

## Tablón tendido sobre el agua, de orilla a orilla.
func tablon(dx: float, dz: float, rumbo: float, largo: float) -> void:
	var t := Node3D.new()
	t.add_child(kit.box(Vector3(0.9, 0.1, largo), "madera_tabla", Vector3(0, 0.12, 0)), true)
	for i in int(largo / 1.6):
		t.add_child(kit.box(Vector3(1.1, 0.08, 0.12), "madera_viga", Vector3(0, 0.2, -largo * 0.5 + 0.8 + i * 1.6)), true)
	t.add_child(kit.solid(Vector3(0.9, 0.24, largo)), true)
	var q := _en(dx, dz)
	kit.add(root, t, q.x, q.y, rumbo - giro, 0.0, "Tablon")

## Estaca con una lámpara de cera: los turberos marcan así dónde no se corta.
func estaca_cera(dx: float, dz: float) -> void:
	var e := Node3D.new()
	e.add_child(kit.cylinder(0.07, 0.05, 1.5, "madera_viga"), true)
	e.add_child(kit.cylinder(0.11, 0.1, 0.24, "cera", Vector3(0, 1.5, 0)), true)
	var q := _en(dx, dz)
	kit.add(root, e, q.x, q.y, rng.randf() * TAU, -0.2, "EstacaCera")
	brillo(dx, dz, 1.9, 0.7, 4.0, Color("ffb347"))

func aldea_turberos() -> void:
	giro = 0.0
	for q: Array in [[0, -17, 7.0, 5.5], [-16, -8, 6.0, 5.0], [15, -9, 6.4, 5.0], [-18, 9, 5.6, 4.8], [17, 10, 6.0, 5.2]]:
		casa_turba(q[0], q[1], atan2(q[0], q[1]), q[2], q[3])
	_sin_pasto(0, 0, 8.0)
	fogata(0, 0)
	horno_turba(-6.0, 15.0)
	pon("olla", 1.4, -0.9)
	pon("mesa", 5.4, 2.4, 0.3)
	pon("silla", 5.6, 3.8, PI)
	pon("banco_carpintero", -8.6, -2.4, PI * 0.5)
	for q: Array in [["pico", -9.6, -1.0], ["azada", -9.4, -3.8], ["carro", 10.4, -2.0], ["costal", 8.8, -4.0],
			["lena", -3.6, 13.0], ["barril", 12.0, 3.0], ["caja", -12.0, 2.4], ["costal", -12.6, 3.6]]:
		pon(q[0], q[1], q[2], rng.randf() * TAU)
	for q: Array in [[6, 13, 0.3], [11, 16, -0.4], [-13, 17, 0.9], [21, -1, 1.5], [-22, -1, 1.6], [3, 21, 0.1]]:
		pila_turba(q[0], q[1], q[2], 3 + rng.randi() % 3)
	secadero_turba(13.0, 1.0, 1.4)
	secadero_turba(-13.5, -0.5, 1.7)
	for q: Vector2 in [Vector2(-5, -8), Vector2(5, -8), Vector2(-4, 9), Vector2(8, 9), Vector2(0, 24), Vector2(-24, 14)]:
		farol(q.x, q.y)
	brillo(0, 0, 4.0, 1.2, 20.0, Color("ffb060"))
	inscripcion("tabla", 3.6, -11.5, "La regla del turbal", "Se corta de a un bancal por vez. Lo que tiene cara se deja. Si habla, se tapa y se avisa a la Hermandad.")
	_punto("turberos_fogata", -2.2, 2.4)
	_punto("turberos_mesa", 7.0, 1.0, Vector2(5.4, 2.4))
	_punto("turberos_horno", -6.0, 12.4, Vector2(-6, 15))
	_punto("turberos_banco", -10.4, -2.4, Vector2(-8.6, -2.4))
	_punto("turberos_secadero", 13.0, -1.0, Vector2(13, 1))
	_punto("turberos_pilas", 8.5, 13.0, Vector2(6, 13))
	_punto("turberos_tabla", 3.6, -9.6, Vector2(3.6, -11.5))
	_punto("turberos_borde", -20.0, 4.0, Vector2(-30, 10))
	_vecino("rosaura", 7.0, 1.0)
	_vecino("odilon", 3.6, -9.6)
	_vecino("clotilde", -6.0, 12.4)
	_vecino("eleuterio", 13.0, -1.0)
	_vecino("baudilio", -2.2, 2.4)
	# Sauces y mangles alrededor: el turbal no tiene árboles en el medio, solo en el borde seco.
	for i in 34:
		var a := TAU * i / 34.0
		var r := rng.randf_range(28.0, 35.0)
		planta(["sauce", "arbol_mangle", "pino_cipres", "arbol_muerto_c"][i % 4], cos(a) * r, sin(a) * r, rng.randf_range(0.9, 1.35), -0.15)
	plantas(["juncos", "helecho", "raiz_a", "tocon"], 80, 25.0, 38.0)
	_maleza(380)
	descubrir(26)

func cortaderos_turba() -> void:
	giro = 0.0
	# Bancales escalonados con las zanjas de agua entre medio; dos tablones para cruzar.
	for i in 5:
		bancal(-1.0 + rng.randf_range(-0.6, 0.6), -11.0 + i * 5.2, 0.05 * (i - 2), rng.randf_range(15.0, 20.0), 0.7 + 0.12 * (i % 3))
	tablon(-6.0, -5.6, 0.0, 3.2)
	tablon(5.0, 4.8, 0.0, 3.2)
	pila_turba(11.5, -12.0, 0.6)
	pila_turba(12.2, -9.6, 1.1, 5)
	secadero_turba(-12.0, 8.0, 1.5)
	pon("carro", 12.0, 3.0, 2.0)
	pon("pico", -8.0, -12.6, 0.4)
	pon("azada", 7.0, 9.6, 1.2)
	for q: Vector2 in [Vector2(-9.5, -1.0), Vector2(9.0, -3.0), Vector2(-2.0, 13.4)]:
		estaca_cera(q.x, q.y)
	marca("bancal_marcado_1", "bancal_marcado", "lapida", "Clavar la estaca", -9.0, -8.5, "La turba está tibia. Abajo algo respira.")
	marca("bancal_marcado_2", "bancal_marcado", "lapida", "Clavar la estaca", 8.0, 2.0, "Una mano curtida asoma entre los panes.")
	marca("bancal_marcado_3", "bancal_marcado", "lapida", "Clavar la estaca", -3.0, 11.0, "Alguien rasguñó desde adentro: «no termines».")
	manada("turbal_cavaturbas", ["cavaturba"], 2, 0.0, -4.0, 8.0)
	manada("turbal_momios_cortaderos", ["momio_turba"], 4, 2.0, 6.0, 7.0)
	recurso("madera", -13.0, -6.0)
	cofre("comun", 13.5, -6.0, -PI * 0.5)
	plantas(["juncos"], 50, 4.0, 18.0, 0.8, 1.4)
	zona_mision("cortaderos_turba", "Los Cortaderos", 17.0)

func relicario_turba() -> void:
	giro = 0.0
	# Donde la Hermandad enterraba en la turba: un cerco de estacas, losas y el cajón que guarda las tablillas.
	for i in 14:
		var a := TAU * i / 14.0
		var e := Node3D.new()
		e.add_child(kit.cylinder(0.12, 0.06, 2.2 + rng.randf_range(-0.4, 0.4), "madera_viga"), true)
		var q := _en(cos(a) * 11.0, sin(a) * 11.0)
		kit.add(root, e, q.x, q.y, 0.0, -0.3, "Estaca").rotation = Vector3(rng.randf_range(-0.15, 0.15), 0, rng.randf_range(-0.15, 0.15))
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		pon("losa_tumba", cos(a) * 6.0, sin(a) * 6.0, a, 1.0, -0.05)
	pon("sarcofago", 0.0, 0.0, 0.0, 0.9, -0.2)
	pon("sarcofago_tapa", 1.8, 0.8, 0.5, 0.9, -0.1)
	pon("estatua_llorona", 0.0, -8.4, 0.0, 0.85)
	pon("urna", -3.0, -3.0)
	pon("urna", 3.2, -2.6, 1.0)
	ronda(["velas"], 6, 3.4, 1.0, 0.2)
	brillo(0, 0, 2.0, 2.0, 12.0, Color("ffb347"))
	marca("momio_dormido_1", "momio_dormido", "tumba", "Leerle la tablilla", 6.0 * cos(0.3), 6.0 * sin(0.3), "«...ab...» El cuerpo suspira y se acomoda.")
	marca("momio_dormido_2", "momio_dormido", "tumba", "Leerle la tablilla", 6.0 * cos(0.3 + TAU / 3.0), 6.0 * sin(0.3 + TAU / 3.0), "«...ys...» Se le cierra la boca, despacio.")
	marca("momio_dormido_3", "momio_dormido", "tumba", "Leerle la tablilla", 6.0 * cos(0.3 + TAU * 2.0 / 3.0), 6.0 * sin(0.3 + TAU * 2.0 / 3.0), "«...mo...» Deja de rasguñar.")
	manada("turbal_libelulas_relicario", ["libelula_cirio"], 4, 0.0, 4.0, 8.0)
	manada("turbal_momios_relicario", ["momio_turba"], 2, -6.0, -4.0, 4.0)
	inscripcion("lapida", 0.0, -6.6, "Relicario de la Hermandad", "Aquí guarda el pantano lo que dijeron. Que la turba no les deje terminar la frase hasta que sepamos qué quería decir.")
	cofre("raro", 0.0, 9.0, PI)
	plantas(["hongo_b", "hongo_c", "raiz_a"], 30, 4.0, 12.0)
	zona_mision("relicario_turba", "El Relicario de Turba", 15.0)

func nido_cirios() -> void:
	giro = 0.0
	# Las libélulas juntan aquí los cirios que roban de los velorios: un nido de cera chorreada sobre un tocón.
	planta("tocon", 0.0, 0.0, 2.6)
	for i in 9:
		var a := TAU * i / 9.0
		var c := Node3D.new()
		var h := rng.randf_range(0.5, 1.4)
		c.add_child(kit.cylinder(0.12, 0.1, h, "cera"), true)
		c.add_child(kit.cylinder(0.24, 0.18, 0.12, "cera"), true)
		var q := _en(cos(a) * rng.randf_range(1.5, 3.2), sin(a) * rng.randf_range(1.5, 3.2))
		kit.add(root, c, q.x, q.y, 0.0, -0.1, "Cirio")
	brillo(0, 0, 1.6, 2.6, 10.0, Color("ff9a3a"))
	marca("cirio_robado_1", "cirio_robado", "luz", "Recuperar el cirio", 2.4, 1.0)
	marca("cirio_robado_2", "cirio_robado", "luz", "Recuperar el cirio", -2.0, 2.2)
	marca("cirio_robado_3", "cirio_robado", "luz", "Recuperar el cirio", 0.6, -2.8)
	manada("turbal_libelulas_nido", ["libelula_cirio"], 5, 0.0, 0.0, 9.0)
	plantas(["juncos", "nenufar"], 50, 3.0, 13.0, 0.9, 1.5)
	recurso("esencia", -5.0, -5.0)
	zona_mision("nido_cirios", "El Nido de Cirios", 13.0)

func pozo_vejigas() -> void:
	giro = 0.0
	# Un pozo viejo que los turberos cavaron buscando agua dulce: encontraron gas, y el gas encontró sapos.
	pon("pozo", 0.0, 0.0, 0.4)
	pon("escombros", 3.0, 2.0, 1.0)
	pon("malacate", -2.6, 0.2, 1.6)
	for q: Vector2 in [Vector2(4, -4), Vector2(-5, 3), Vector2(1, 6)]:
		humo(q.x, q.y, 0.0, 10, 0.7)
	brillo(0, 0, 1.0, 1.6, 9.0, Color("d6f06a"))
	marca("tapon_pozo", "tapon_pozo", "tumba", "Tapar el pozo", 0.0, -1.6, "El pozo eructa una última vez y se calla.")
	manada("turbal_sapos", ["sapo_vejiga"], 3, 0.0, 4.0, 7.0)
	plantas(["juncos", "nenufar"], 40, 3.0, 13.0)
	recurso("hierba", 5.0, -6.0)
	cofre(premio(2), -6.0, -4.0, 0.8)
	zona_mision("pozo_vejigas", "El Pozo que Eructa", 13.0)

func zanja_anguilas() -> void:
	giro = 0.0
	# Una zanja abandonada: los turberos dejaron de cortar cuando el barro empezó a morder.
	bancal(0.0, -4.0, 0.2, 14.0, 0.6)
	bancal(0.0, 4.5, 0.15, 12.0, 0.5)
	tablon(-3.0, 0.2, 0.2, 4.0)
	pon("carro", 6.0, -8.0, 2.6).rotation.z = 0.35
	pon("pico", -6.0, -6.5, 0.9)
	estaca_cera(7.0, 1.0)
	marca("tablilla_zanja", "tablilla_zanja", "papeles", "Desenterrar la tablilla", 2.0, 0.6, "Plomo frío. Tiene grabada media palabra.")
	manada("turbal_anguilas", ["anguila_lodo"], 3, 0.0, 0.0, 6.0)
	plantas(["juncos"], 40, 2.0, 12.0)
	recurso("esencia", -7.0, 4.0)
	zona_mision("zanja_anguilas", "La Zanja que Muerde", 13.0)

func juncal_tejedores() -> void:
	giro = 0.0
	# Un juncal tan alto que tapa el cielo. En el medio, los juncos están trenzados sobre algo.
	plantas(["juncos"], 120, 1.5, 12.0, 1.3, 2.4)
	for i in 5:
		var a := TAU * i / 5.0
		var arco := Node3D.new()
		arco.add_child(kit.cylinder(0.25, 0.04, 3.4, "paja", Vector3.ZERO, 6), true)
		var q := _en(cos(a) * 2.6, sin(a) * 2.6)
		kit.add(root, arco, q.x, q.y, 0.0, -0.1, "Trenza").rotation = Vector3(cos(a) * 0.5, 0, -sin(a) * 0.5)
	pon("huesos", 0.0, 0.0, 0.4)
	brillo(0, 0, 1.4, 1.2, 8.0, Color("b8ff5a"))
	marca("tablilla_juncal", "tablilla_juncal", "papeles", "Sacar la tablilla", 0.6, -0.8, "Estaba en la mano del muerto. La otra mitad de la palabra.")
	manada("turbal_tejedores", ["tejedor_juncos"], 3, 0.0, 3.0, 7.0)
	recurso("hierba", 6.0, 5.0)
	zona_mision("juncal_tejedores", "El Juncal Trenzado", 13.0)

## Lo que se mueve sin pelear en el turbal: pájaros, luciérnagas y algún ciervo en el borde seco.
static func fauna_turbal(c: Vector3) -> Fauna:
	var f := Fauna.new()
	f.name = "Fauna"
	var at := func(wx: float, wz: float) -> Vector2: return Vector2(wx - c.x, wz - c.z)
	var herds: Array[Dictionary] = [{"at": at.call(-1860, 1805), "kind": &"ciervo", "n": 3, "r": 7.0}]
	f.herds = herds
	f.flocks = PackedVector2Array([at.call(-1960, 1900), at.call(-1880, 1960), at.call(-1990, 2000), at.call(-1830, 1880)])
	f.damp = PackedVector2Array([at.call(-1950, 1930), at.call(-2000, 1905), at.call(-1880, 1950), at.call(-1820, 1930), at.call(-2030, 1860),
		at.call(-1960, 1985), at.call(-1900, 1910)])
	for q: Array in [[-1880, 1830], [-1990, 2030]]:
		var v: Vector2 = at.call(q[0], q[1])
		f.meadows.append(Vector3(v.x, v.y, 6.0))
	return f


# --- La Vidriera del Espejismo (sector a mano del Desierto de Cristal) ---
# Los vidrieros funden la arena de cristal con el sol: espejos de bronce que juntan la luz en un crisol. Abundio pulió los
# espejos con arena de los huesos del titán, y el vidrio empezó a cantar. Si el cristal canta, no respondas.

## Casa de adobe con zócalo hondo (las dunas se mueven), techo plano con pretil, vigas que asoman y un toldo en la puerta.
## Las esquinas van redondeadas con contrafuertes. El frente (-Z) mira a `rumbo`.
func casa_adobe(dx: float, dz: float, rumbo: float, w := 6.0, d := 5.0, h := 2.8) -> void:
	var t := 0.6
	var casa := Node3D.new()
	var muro := func(size: Vector3, at: Vector3) -> void:
		casa.add_child(kit.box(size, "revoque", at), true)
		casa.add_child(kit.solid(size, at), true)
	casa.add_child(kit.box(Vector3(w + 0.5, 1.6, d + 0.5), "piedra_rustica", Vector3(0, -1.2, 0)), true)
	muro.call(Vector3(w, h, t), Vector3(0, 0.2, d * 0.5 - t * 0.5))
	for s: float in [-1.0, 1.0]:
		muro.call(Vector3(t, h, d), Vector3(s * (w * 0.5 - t * 0.5), 0.2, 0))
		muro.call(Vector3((w - 1.4) * 0.5, h, t), Vector3(s * (0.7 + (w - 1.4) * 0.25), 0.2, -d * 0.5 + t * 0.5))
		for q: float in [-1.0, 1.0]:
			casa.add_child(kit.cylinder(0.55, 0.42, h + 0.2, "revoque", Vector3(s * w * 0.5, -0.1, q * d * 0.5), 12), true)
	casa.add_child(kit.box(Vector3(1.8, 0.5, t + 0.1), "madera_viga", Vector3(0, h - 0.25, -d * 0.5 + t * 0.5)), true)
	casa.add_child(kit.box(Vector3(w + 0.2, 0.25, d + 0.2), "revoque", Vector3(0, h + 0.2, 0)), true)
	for s: float in [-1.0, 1.0]:
		casa.add_child(kit.box(Vector3(w + 0.3, 0.45, 0.3), "revoque", Vector3(0, h + 0.55, s * (d * 0.5 + 0.0))), true)
		casa.add_child(kit.box(Vector3(0.3, 0.45, d + 0.3), "revoque", Vector3(s * (w * 0.5 + 0.0), h + 0.55, 0)), true)
	for i in int(w / 1.1):
		casa.add_child(kit.box(Vector3(0.16, 0.16, d + 1.1), "madera_viga", Vector3(-w * 0.5 + 0.6 + i * 1.1, h + 0.08, 0)), true)
	# Toldo de lona sobre dos palos, delante de la puerta.
	for s: float in [-1.0, 1.0]:
		casa.add_child(kit.cylinder(0.06, 0.05, 2.3, "madera_viga", Vector3(s * 1.3, 0.0, -d * 0.5 - 1.6)), true)
	var toldo := kit.box(Vector3(3.0, 0.05, 1.9), "tela", Vector3(0, 2.3, -d * 0.5 - 0.75))
	toldo.rotation.x = -0.18
	casa.add_child(toldo, true)
	var at := _en(dx, dz)
	kit.add(root, casa, at.x, at.y, rumbo - giro, 0.0, "CasaAdobe")
	_sin_pasto(dx, dz, maxf(w, d) * 0.6)

## Espejo de sol: disco de bronce pulido en una horquilla sobre un pie de piedra, inclinado hacia el punto (mx, mz).
func espejo_sol(dx: float, dz: float, mx: float, mz: float, r := 1.1) -> void:
	var e := Node3D.new()
	e.add_child(kit.cylinder(0.45, 0.55, 0.9, "piedra_sillar", Vector3(0, -0.2, 0), 10), true)
	e.add_child(kit.cylinder(0.08, 0.08, 1.4, "madera_viga", Vector3(0, 0.6, 0)), true)
	var cabeza := Node3D.new()
	cabeza.position = Vector3(0, 2.1, 0)
	var disco := kit.cylinder(r, r, 0.06, "bronce", Vector3.ZERO, 24)
	disco.rotation.x = PI * 0.5
	cabeza.add_child(disco, true)
	var aro := kit.cylinder(r + 0.08, r + 0.08, 0.04, "madera_viga", Vector3(0, 0, 0.05), 24)
	aro.rotation.x = PI * 0.5
	cabeza.add_child(aro, true)
	cabeza.rotation.x = -0.55
	e.add_child(cabeza, true)
	e.add_child(kit.solid(Vector3(0.9, 2.2, 0.9)), true)
	var at := _en(dx, dz)
	kit.add(root, e, at.x, at.y, RegionKit.face(dx, dz, mx, mz) - giro, 0.0, "EspejoSol")

## Crisol: cuenco de piedra sobre un pedestal, con el vidrio fundido brillando adentro.
func crisol(dx: float, dz: float, encendido := true) -> void:
	var c := Node3D.new()
	c.add_child(kit.cylinder(0.9, 1.1, 1.0, "piedra_tallada", Vector3.ZERO, 14), true)
	c.add_child(kit.cylinder(1.0, 0.7, 0.6, "piedra_rustica", Vector3(0, 1.0, 0), 14), true)
	c.add_child(kit.cylinder(0.75, 0.75, 0.08, "cera", Vector3(0, 1.55, 0), 14), true)
	c.add_child(kit.solid(Vector3(2.0, 1.6, 2.0)), true)
	var at := _en(dx, dz)
	kit.add(root, c, at.x, at.y, -giro, 0.0, "Crisol")
	if encendido:
		brillo(dx, dz, 1.9, 2.4, 9.0, Color("ffb050"))
		humo(dx, dz, 1.7, 10, 0.6)

## Horno de vidrio: colmena de adobe con la boca encendida y una chimenea corta.
func horno_vidrio(dx: float, dz: float, rumbo := 0.0) -> void:
	var h := Node3D.new()
	h.add_child(kit.cylinder(2.0, 1.8, 1.4, "revoque", Vector3(0, -0.2, 0), 16), true)
	h.add_child(kit.cylinder(1.8, 1.1, 1.0, "revoque", Vector3(0, 1.2, 0), 16), true)
	h.add_child(kit.cylinder(1.1, 0.35, 0.8, "revoque", Vector3(0, 2.2, 0), 16), true)
	h.add_child(kit.cylinder(0.35, 0.3, 0.9, "ladrillo_oscuro", Vector3(0, 2.9, 0), 8), true)
	h.add_child(kit.box(Vector3(0.9, 0.8, 0.4), "hierro", Vector3(0, 0.3, -1.85)), true)
	for s: float in [-1.0, 1.0]:
		h.add_child(kit.box(Vector3(1.4, 0.7, 0.5), "piedra_rustica", Vector3(s * 1.6, -0.1, -1.3)), true)
	h.add_child(kit.solid(Vector3(3.6, 2.8, 3.6)), true)
	var at := _en(dx, dz)
	kit.add(root, h, at.x, at.y, rumbo - giro, 0.0, "HornoVidrio")
	var boca := Vector2(0, -2.2).rotated(-rumbo) + Vector2(dx, dz)
	var b := _en(boca.x, boca.y)
	kit.fire_light(root, Color(1.0, 0.55, 0.2), 2.4, 8.0, b.x, b.y, 0.7, true)
	var chi := Vector2(dx, dz)
	humo(chi.x, chi.y, 3.6, 18, 0.7)

## Estante de vidrio soplado: tablas con botellas y copas de colores puestas a enfriar.
func estante_vidrio(dx: float, dz: float, rumbo: float) -> void:
	var e := Node3D.new()
	for x_: float in [-1.2, 1.2]:
		e.add_child(kit.cylinder(0.06, 0.06, 1.7, "madera_viga", Vector3(x_, 0, 0)), true)
	for k in 3:
		e.add_child(kit.box(Vector3(2.6, 0.06, 0.5), "madera_tabla", Vector3(0, 0.45 + k * 0.55, 0)), true)
		for i in 6:
			var alto := rng.randf_range(0.18, 0.42)
			e.add_child(kit.cylinder(rng.randf_range(0.05, 0.09), rng.randf_range(0.03, 0.06), alto, "cristal", Vector3(-1.05 + i * 0.42, 0.48 + k * 0.55, rng.randf_range(-0.1, 0.1)), 8), true)
	e.add_child(kit.solid(Vector3(2.6, 1.8, 0.5)), true)
	var at := _en(dx, dz)
	kit.add(root, e, at.x, at.y, rumbo - giro, 0.0, "EstanteVidrio")

## Tinaja grande de barro, enterrada hasta la mitad.
func tinaja(dx: float, dz: float, escala := 1.0) -> void:
	var t := Node3D.new()
	t.add_child(kit.cylinder(0.35 * escala, 0.55 * escala, 0.5 * escala, "revoque", Vector3(0, -0.1, 0), 12), true)
	t.add_child(kit.cylinder(0.55 * escala, 0.3 * escala, 0.6 * escala, "revoque", Vector3(0, 0.4 * escala, 0), 12), true)
	t.add_child(kit.cylinder(0.24 * escala, 0.28 * escala, 0.16 * escala, "revoque", Vector3(0, 1.0 * escala, 0), 10), true)
	t.add_child(kit.solid(Vector3(1.0, 1.1, 1.0) * escala), true)
	var at := _en(dx, dz)
	kit.add(root, t, at.x, at.y, rng.randf() * TAU, -0.2 * escala, "Tinaja")

## Hueso del titán que asoma de la arena: un arco curvo de varias piezas.
func hueso_titan(dx: float, dz: float, rumbo: float, largo := 9.0, grueso := 0.9) -> void:
	var b := Node3D.new()
	var n := 6
	for i in n:
		var a := PI * (i + 0.5) / n
		var seg := kit.cylinder(grueso * (1.0 - i * 0.06), grueso * (0.94 - i * 0.06), largo * 0.32, "hueso", Vector3.ZERO, 10)
		seg.position = Vector3(cos(a) * largo * 0.5, sin(a) * largo * 0.55 - 0.6, 0)
		seg.rotation.z = a
		b.add_child(seg, true)
	b.add_child(kit.solid(Vector3(grueso * 2.0, largo * 0.55, grueso * 2.0), Vector3(-largo * 0.45, largo * 0.2, 0)), true)
	b.add_child(kit.solid(Vector3(grueso * 2.0, largo * 0.55, grueso * 2.0), Vector3(largo * 0.45, largo * 0.2, 0)), true)
	var at := _en(dx, dz)
	kit.add(root, b, at.x, at.y, rumbo - giro, -0.4, "HuesoTitan")

func aldea_vidrieros() -> void:
	giro = 0.0
	for q: Array in [[0, -18, 7.0, 5.6], [-17, -8, 6.0, 5.0], [16, -9, 6.6, 5.2], [-16, 10, 5.8, 5.0], [17, 9, 6.2, 5.4]]:
		casa_adobe(q[0], q[1], atan2(q[0], q[1]), q[2], q[3])
	_sin_pasto(0, 0, 9.0)
	# El ojo de agua en el medio, con su pozo y las tinajas.
	pon("pozo", 0.0, 0.0)
	for q: Vector2 in [Vector2(2.2, 1.4), Vector2(-2.4, 1.0), Vector2(1.6, -2.3)]:
		tinaja(q.x, q.y, rng.randf_range(0.8, 1.1))
	plantas(["juncos", "pasto_b"], 24, 2.6, 6.0)
	horno_vidrio(-7.0, 15.0, PI)
	crisol(8.0, 14.0)
	for i in 5:
		var a := PI * 0.15 + PI * 0.7 * i / 4.0
		espejo_sol(8.0 + cos(a) * 5.0, 14.0 + sin(a) * 5.0, 8.0, 14.0, 0.8)
	estante_vidrio(-9.6, 2.4, PI * 0.5)
	estante_vidrio(10.2, -1.4, -PI * 0.5)
	pon("puesto_mercado", 4.8, -9.0, PI)
	pon("mesa", -5.0, -3.2, 0.3)
	pon("silla", -5.2, -1.8, PI)
	pon("banco_carpintero", 9.6, 3.4, -PI * 0.5)
	pon("tienda_lona", -21.0, 1.5, 1.6)
	for q: Array in [["costal", -6.2, 12.0], ["lena", -9.4, 13.4], ["barril", 3.6, -11.0], ["caja", 6.2, -10.8], ["costal", 11.4, 4.8],
			["carro", -12.0, -1.4], ["olla", 1.6, 4.2]]:
		pon(q[0], q[1], q[2], rng.randf() * TAU)
	fogata(-2.4, 5.6)
	for q: Vector2 in [Vector2(-6, -9), Vector2(6, -6), Vector2(-5, 9), Vector2(5, 9), Vector2(0, 24), Vector2(-24, -6)]:
		farol(q.x, q.y)
	brillo(0, 0, 4.0, 1.0, 22.0, Color("ffd8a0"))
	inscripcion("tabla", 3.0, -13.0, "Lo que se sopla en la Vidriera", "Arena de la orilla, nunca de los huesos. Sol de la mañana, nunca de la siesta. Si el cristal canta, no respondas: se tapa el crisol y se avisa a Eusebia.")
	_punto("vidrieros_pozo", 1.6, -1.8, Vector2(0, 0))
	_punto("vidrieros_puesto", 4.8, -7.4, Vector2(4.8, -9))
	_punto("vidrieros_mesa", -5.0, -1.6, Vector2(-5, -3.2))
	_punto("vidrieros_horno", -7.0, 12.2, Vector2(-7, 15))
	_punto("vidrieros_espejos", 8.0, 10.6, Vector2(8, 14))
	_punto("vidrieros_banco", 8.0, 3.4, Vector2(9.6, 3.4))
	_punto("vidrieros_sombra", -19.0, 1.5, Vector2(-21, 1.5))
	_punto("vidrieros_fogon", -3.6, 4.2, Vector2(-2.4, 5.6))
	_punto("vidrieros_tabla", 3.0, -11.2, Vector2(3, -13))
	_vecino("celestina", -7.0, 12.2)
	_vecino("abundio", 8.0, 10.6)
	_vecino("filomena", 8.0, 3.4)
	_vecino("saturnino", 1.6, -1.8)
	_vecino("eusebia", -19.0, 1.5)
	# Agujas chicas de cuarzo y rocas en el borde: la Vidriera está en una hondonada entre dunas, sin cerco.
	for i in 26:
		var a := TAU * i / 26.0 + rng.randf_range(-0.1, 0.1)
		var r := rng.randf_range(27.0, 36.0)
		planta(["cristal_a", "roca_e", "cristal_b", "roca_g", "arbusto_b"][i % 5], cos(a) * r, sin(a) * r, rng.randf_range(0.8, 1.5), -0.2)
	descubrir(26)

func horno_sol() -> void:
	giro = 0.0
	# Treinta espejos en media luna sobre una loma, todos mirando al crisol grande. Tres amanecieron torcidos.
	crisol(0.0, 0.0)
	var c := Node3D.new()
	c.add_child(kit.cylinder(2.6, 3.0, 0.6, "piedra_sillar", Vector3(0, -0.3, 0), 18), true)
	var at := _en(0, 0)
	kit.add(root, c, at.x, at.y, 0.0, 0.0, "BaseCrisol")
	var torcidos := [4, 13, 22]
	for i in 27:
		var a := PI * 1.1 + PI * 0.8 * i / 26.0
		var r := 9.0 + (i % 3) * 2.6
		if i in torcidos:
			espejo_sol(cos(a) * r, sin(a) * r, cos(a) * r + 6.0, sin(a) * r - 6.0)
		else:
			espejo_sol(cos(a) * r, sin(a) * r, 0.0, 0.0)
	marca("espejo_torcido_1", "espejo_torcido", "lente", "Enderezar el espejo", cos(PI * 1.1 + PI * 0.8 * 4 / 26.0) * 11.6 * 0.86, sin(PI * 1.1 + PI * 0.8 * 4 / 26.0) * 11.6 * 0.86, "El bronce gira con un chirrido y el crisol se pone colorado.")
	marca("espejo_torcido_2", "espejo_torcido", "lente", "Enderezar el espejo", cos(PI * 1.1 + PI * 0.8 * 13 / 26.0) * 11.6 * 0.86, sin(PI * 1.1 + PI * 0.8 * 13 / 26.0) * 11.6 * 0.86, "La luz cae justo en el crisol. El aire tiembla.")
	marca("espejo_torcido_3", "espejo_torcido", "lente", "Enderezar el espejo", cos(PI * 1.1 + PI * 0.8 * 22 / 26.0) * 11.6 * 0.86, sin(PI * 1.1 + PI * 0.8 * 22 / 26.0) * 11.6 * 0.86, "Al enderezarlo, el vidrio del crisol da una nota. Una sola.")
	manada("vidriera_cernicalos", ["cernicalo_espejo"], 3, 0.0, -6.0, 9.0)
	recurso("esencia", 7.0, 6.0)
	cofre(premio(2), -6.0, 6.0, 0.4)
	plantas(["cristal_a", "cristal_c", "roca_e"], 20, 14.0, 20.0, 0.6, 1.2)
	zona_mision("horno_sol", "El Horno de Sol", 18.0)

func osario_cantor() -> void:
	giro = 0.0
	# Donde el titán asoma: costillas del tamaño de una casa y una arena blanca que zumba cuando la pisás.
	hueso_titan(0.0, -6.0, 0.1, 16.0, 1.1)
	hueso_titan(0.5, 0.0, 0.05, 18.0, 1.25)
	hueso_titan(1.0, 6.0, -0.05, 15.0, 1.0)
	pon("costillar", -9.0, 8.0, 0.8, 0.9)
	for i in 9:
		var a := TAU * i / 9.0
		planta(["cristal_b", "cristal_c", "cristal_a"][i % 3], cos(a) * rng.randf_range(10.0, 14.0), sin(a) * rng.randf_range(10.0, 14.0), rng.randf_range(0.7, 1.3))
	brillo(0, 0, 1.5, 1.4, 14.0, Color("ff9ad8"))
	marca("costal_cantor_1", "costal_cantor", "carga", "Volcar la arena", -5.0, -3.0, "La arena cae entre las costillas y se calla.")
	marca("costal_cantor_2", "costal_cantor", "carga", "Volcar la arena", 6.0, 2.0, "El zumbido baja de tono, como quien se duerme.")
	marca("costal_cantor_3", "costal_cantor", "carga", "Volcar la arena", -1.0, 9.0, "Lo último que se oye es un suspiro de vidrio.")
	manada("vidriera_vitraleros", ["vitralero"], 3, 0.0, -2.0, 8.0)
	manada("vidriera_diapasones", ["diapason_eco"], 2, 4.0, 7.0, 5.0)
	inscripcion("lapida", 9.0, -4.0, "Piedra de los primeros", "Acá duerme uno de los que sostenían el cielo. No le saquen la arena: es su manta.")
	cofre("raro", -9.5, -2.0, 0.9)
	zona_mision("osario_cantor", "El Osario Cantor", 16.0)

func aguja_cantora() -> void:
	giro = 0.0
	# Una aguja de cuarzo con tres anillos de bronce clavados a distinta altura: tres notas.
	pon("aguja_colosal", 0.0, 0.0, 0.3, 1.1)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		var p := Node3D.new()
		p.add_child(kit.cylinder(0.12, 0.12, 2.6 - i * 0.5, "bronce", Vector3.ZERO, 8), true)
		p.add_child(kit.cylinder(0.5, 0.5, 0.1, "bronce", Vector3(0, 2.6 - i * 0.5, 0), 16), true)
		var q := _en(cos(a) * 6.5, sin(a) * 6.5)
		kit.add(root, p, q.x, q.y, 0.0, -0.2, "Diapason")
	marca("nota_aguja_1", "nota_aguja", "badajo", "Tocar la nota aguda", cos(0.4) * 6.5, sin(0.4) * 6.5, "Una nota fina, como vidrio que se enfría. La aguja deja de vibrar arriba.")
	marca("nota_aguja_2", "nota_aguja", "badajo", "Tocar la nota del medio", cos(0.4 + TAU / 3.0) * 6.5, sin(0.4 + TAU / 3.0) * 6.5, "La del medio. El zumbido del suelo se apaga.")
	marca("nota_aguja_3", "nota_aguja", "badajo", "Tocar la nota grave", cos(0.4 + TAU * 2.0 / 3.0) * 6.5, sin(0.4 + TAU * 2.0 / 3.0) * 6.5, "La grave. Algo muy grande, muy abajo, se da vuelta y sigue durmiendo.")
	brillo(0, 0, 5.0, 3.0, 18.0, Color("b8d8ff"))
	manada("vidriera_basiliscos", ["basilisco_cuarzo"], 2, 0.0, 8.0, 7.0)
	plantas(["cristal_a", "cristal_b", "cristal_c"], 30, 8.0, 16.0, 0.6, 1.4)
	recurso("esencia", -8.0, -6.0)
	descubrir(14)
	zona_mision("aguja_cantora", "La Aguja Cantora", 16.0)

func taller_hundido() -> void:
	giro = 0.0
	# El taller viejo de Clemente, medio tragado por la duna: muros que asoman, el horno roto y vidrio por todos lados.
	var t := Node3D.new()
	for q: Array in [[Vector3(8.0, 2.2, 0.6), Vector3(0, -0.4, -4.0), 0.0], [Vector3(0.6, 1.6, 6.0), Vector3(-4.0, -0.7, 0.0), 0.0],
			[Vector3(4.0, 1.2, 0.6), Vector3(2.0, -0.9, 4.0), 0.0]]:
		var m := kit.box(q[0], "revoque", q[1])
		m.rotation.z = rng.randf_range(-0.12, 0.12)
		t.add_child(m, true)
		t.add_child(kit.solid(q[0], q[1]), true)
	var at := _en(0, 0)
	kit.add(root, t, at.x, at.y, 0.3, 0.0, "TallerHundido")
	horno_vidrio(3.0, -1.0, 0.8)
	estante_vidrio(-2.0, 2.4, 0.3)
	pon("escombros", -5.0, -4.0, 0.6)
	pon("banco_carpintero", 5.0, 3.0, 1.2).rotation.z = 0.3
	for i in 12:
		planta(["cristal_c", "cristal_b"][i % 2], rng.randf_range(-8.0, 8.0), rng.randf_range(-8.0, 8.0), rng.randf_range(0.3, 0.6))
	marca("cana_maestro", "cana_maestro", "muestra", "Tomar la caña", 1.0, 1.0, "Tiene las marcas de unos dientes en la boquilla. Todavía está tibia.")
	manada("vidriera_sopladores", ["soplador_hueco"], 3, 0.0, 0.0, 6.0)
	cofre(premio(2), -5.5, 3.5, 1.0)
	zona_mision("taller_hundido", "El Taller Hundido", 13.0)

func caravana_enterrada() -> void:
	giro = 0.0
	# Una caravana que la duna se tragó hace cien años: carros volcados, lonas rotas y ánforas por todos lados.
	pon("carro", -3.0, -2.0, 0.6).rotation.z = 0.5
	pon("carro", 5.0, 3.0, 2.4).rotation.x = -0.4
	pon("tienda_lona", -7.0, 5.0, 0.9).rotation.z = 0.25
	pon("rueda", 2.0, -6.0, 0.3)
	for i in 10:
		var a := TAU * i / 10.0 + rng.randf_range(-0.2, 0.2)
		tinaja(cos(a) * rng.randf_range(3.0, 9.0), sin(a) * rng.randf_range(3.0, 9.0), rng.randf_range(0.7, 1.2))
	hueso_titan(9.0, -8.0, 1.2, 7.0, 0.5)
	marca("anfora_sellada_1", "anfora_sellada", "barril", "Desenterrar el ánfora", -5.0, -5.0, "Cera intacta. Adentro se oye el agua moverse.")
	marca("anfora_sellada_2", "anfora_sellada", "barril", "Desenterrar el ánfora", 7.0, -1.0, "Pesa. Alguien escribió en la panza: «para el que llegue».")
	marca("anfora_sellada_3", "anfora_sellada", "barril", "Desenterrar el ánfora", 0.0, 8.0, "Fresca, a pesar del sol. La duna la cuidó.")
	manada("vidriera_cangrejos", ["cangrejo_anfora"], 3, 0.0, 0.0, 7.0)
	manada("vidriera_alacranes", ["alacran_sal"], 2, -6.0, 4.0, 5.0)
	manada("vidriera_culebras", ["culebra_duna"], 2, 12.0, 10.0, 8.0)
	recurso("hierba", -9.0, -7.0)
	cofre("comun", 8.0, 7.0, -0.7)
	zona_mision("caravana_enterrada", "La Caravana Enterrada", 15.0)

## Lo que se mueve sin pelear en la Vidriera: bandadas sobre el ojo de agua y en las agujas.
static func fauna_vidriera(c: Vector3) -> Fauna:
	var f := Fauna.new()
	f.name = "Fauna"
	var at := func(wx: float, wz: float) -> Vector2: return Vector2(wx - c.x, wz - c.z)
	f.flocks = PackedVector2Array([at.call(1905, 1930), at.call(1840, 1810), at.call(2000, 2000), at.call(1960, 1860)])
	return f


# --- La Costra Negra (sector a mano de las Tierras Calcinadas) ---
# Los fundidores abren la costra de lava a barreta y cuelan hierro con lo que corre abajo. Debajo duerme el herrero enorme
# que dejó la forja a medias. Casimiro pinchó una vena más honda: era de esa forja, y los moldes viejos se llenaron solos.

## Casa de basalto: muros que se abren hacia el pie, techo de losas a dos aguas sujeto con zunchos y tiro de hierro.
func casa_basalto(dx: float, dz: float, rumbo: float, w := 6.0, d := 5.0, h := 2.5) -> void:
	var t := 0.7
	var casa := Node3D.new()
	var muro := func(size: Vector3, at: Vector3) -> void:
		casa.add_child(kit.box(size, "piedra_partida", at), true)
		casa.add_child(kit.solid(size, at), true)
	casa.add_child(kit.box(Vector3(w + 0.7, 1.3, d + 0.7), "roca", Vector3(0, -1.0, 0)), true)
	muro.call(Vector3(w, h, t), Vector3(0, 0.2, d * 0.5 - t * 0.5))
	for s: float in [-1.0, 1.0]:
		muro.call(Vector3(t, h, d), Vector3(s * (w * 0.5 - t * 0.5), 0.2, 0))
		muro.call(Vector3((w - 1.4) * 0.5, h, t), Vector3(s * (0.7 + (w - 1.4) * 0.25), 0.2, -d * 0.5 + t * 0.5))
		for q: float in [-1.0, 1.0]: # columnas de basalto en las esquinas, de seis caras
			casa.add_child(kit.cylinder(0.62, 0.46, h + 0.5, "obsidiana", Vector3(s * w * 0.5, -0.3, q * d * 0.5), 8), true)
	casa.add_child(kit.box(Vector3(1.9, 0.4, t + 0.12), "hierro", Vector3(0, h - 0.2, -d * 0.5 + t * 0.5)), true)
	casa.add_child(kit.gable(w + 0.9, d + 1.0, 1.5, "roca", Vector3(0, h + 0.2, 0)), true)
	for s: float in [-0.35, 0.0, 0.35]:
		casa.add_child(kit.gable(w + 1.0, 0.16, 1.56, "hierro", Vector3(0, h + 0.2, d * s)), true)
	casa.add_child(kit.cylinder(0.24, 0.2, 2.4, "hierro", Vector3(w * 0.28, h + 0.6, d * 0.22), 8), true)
	casa.add_child(kit.cylinder(0.2, 0.36, 0.25, "hierro", Vector3(w * 0.28, h + 3.0, d * 0.22), 8), true)
	var at := _en(dx, dz)
	kit.add(root, casa, at.x, at.y, rumbo - giro, 0.0, "CasaBasalto")
	var tiro := Vector2(w * 0.28, d * 0.22).rotated(-rumbo) + Vector2(dx, dz)
	humo(tiro.x, tiro.y, h + 3.3, 12, 0.7)
	_sin_pasto(dx, dz, maxf(w, d) * 0.6)

## Lava a la vista: el charco del kit al tamaño pedido. Quema solo a tamaño entero, que es lo que mide el Ardor.
func pozo_lava(dx: float, dz: float, escala := 1.0) -> void:
	pon("charco_lava", dx, dz, rng.randf() * TAU, escala)
	brillo(dx, dz, 1.6, 3.0 * escala, 12.0 * escala + 2.0, Color("ff6a22"))
	if escala >= 1.0:
		var at := _en(dx, dz)
		kit.add(root, Ardor.new(), at.x, at.y, 0.0, 0.0, "Ardor")

## Canal de colada: batea de losas con el hierro ya frío adentro, sobre dos pies de piedra.
func canal(dx: float, dz: float, rumbo: float, largo := 6.0, alto := 1.2, vivo := false) -> void:
	var c := Node3D.new()
	c.add_child(kit.box(Vector3(1.3, 0.2, largo), "ladrillo_oscuro", Vector3(0, alto, 0)), true)
	for s: float in [-1.0, 1.0]:
		c.add_child(kit.box(Vector3(0.22, 0.5, largo), "ladrillo_oscuro", Vector3(s * 0.6, alto + 0.1, 0)), true)
		c.add_child(kit.box(Vector3(0.5, alto + 0.6, 0.5), "piedra_partida", Vector3(0, -0.6, s * largo * 0.36)), true)
	c.add_child(kit.box(Vector3(0.95, 0.12, largo * 0.98), "hierro", Vector3(0, alto + 0.2, 0)), true)
	c.add_child(kit.solid(Vector3(1.4, alto + 0.6, largo)), true)
	var at := _en(dx, dz)
	kit.add(root, c, at.x, at.y, rumbo - giro, 0.0, "Canal")
	if vivo:
		brillo(dx, dz, alto + 0.9, 2.0, 7.0, Color("ff7a2a"))

## Molde del herrero: dos valvas de arena apelmazada con su marco de hierro. Abierto muestra el hueco de lo que faltó colar.
func molde(dx: float, dz: float, rumbo: float, escala := 1.0, abierto := true) -> void:
	var m := Node3D.new()
	for s: float in [-1.0, 1.0]:
		var valva := Node3D.new()
		valva.add_child(kit.box(Vector3(2.4, 2.8, 0.7) * escala, "revoque"), true)
		valva.add_child(kit.box(Vector3(2.7, 0.22, 0.9) * escala, "hierro", Vector3(0, 0.3, 0) * escala), true)
		valva.add_child(kit.box(Vector3(2.7, 0.22, 0.9) * escala, "hierro", Vector3(0, 2.3, 0) * escala), true)
		# El hueco: cabeza, torso y piernas en negativo.
		for q: Array in [[Vector3(0.5, 0.5, 0.1), Vector3(0, 2.0, 0)], [Vector3(1.1, 0.9, 0.1), Vector3(0, 1.05, 0)], [Vector3(0.35, 0.8, 0.1), Vector3(-0.3, 0.25, 0)], [Vector3(0.35, 0.8, 0.1), Vector3(0.3, 0.25, 0)]]:
			valva.add_child(kit.box(q[0] * escala, "obsidiana", (q[1] + Vector3(0, 0, -s * 0.33)) * escala), true)
		valva.position = Vector3(0, -0.15, s * (0.36 if not abierto else 1.1) * escala)
		valva.rotation.x = (s * 0.42) if abierto else 0.0
		m.add_child(valva, true)
	if not abierto:
		m.add_child(kit.cylinder(0.25 * escala, 0.45 * escala, 0.5 * escala, "hierro", Vector3(0, 2.6 * escala, 0), 10), true)
	m.add_child(kit.solid(Vector3(2.6, 2.6, 3.0 if abierto else 1.6) * escala), true)
	var at := _en(dx, dz)
	kit.add(root, m, at.x, at.y, rumbo - giro, 0.0, "Molde")

## Yunque de alguien enorme: pie, cintura, mesa y los dos cuernos, a la escala de una casa.
func yunque_enorme(dx: float, dz: float, rumbo: float, escala := 1.0) -> void:
	var y := Node3D.new()
	y.add_child(kit.box(Vector3(5.6, 1.6, 4.2) * escala, "hierro", Vector3(0, -0.8, 0)), true)
	y.add_child(kit.cylinder(2.3 * escala, 1.2 * escala, 1.4 * escala, "hierro", Vector3(0, 0.6, 0) * escala, 14), true)
	y.add_child(kit.cylinder(1.2 * escala, 1.9 * escala, 1.2 * escala, "hierro", Vector3(0, 1.9, 0) * escala, 14), true)
	y.add_child(kit.box(Vector3(6.4, 1.5, 3.0) * escala, "hierro", Vector3(0, 3.0, 0) * escala), true)
	var cuerno := kit.cylinder(1.25 * escala, 0.18 * escala, 4.0 * escala, "hierro", Vector3(3.1, 3.85, 0) * escala, 14)
	cuerno.rotation.z = -PI * 0.5 + 0.1
	y.add_child(cuerno, true)
	y.add_child(kit.box(Vector3(1.6, 0.8, 2.2) * escala, "hierro", Vector3(-3.8, 3.6, 0) * escala), true)
	y.add_child(kit.solid(Vector3(5.6, 2.8, 4.2) * escala, Vector3(0, -0.8, 0)), true)
	y.add_child(kit.solid(Vector3(8.0, 1.6, 3.0) * escala, Vector3(0, 3.0, 0) * escala), true)
	var at := _en(dx, dz)
	kit.add(root, y, at.x, at.y, rumbo - giro, 0.0, "YunqueEnorme")

## Fuelle grande: dos tapas de madera, el pellejo plegado en el medio y la tobera de hierro hacia -Z.
func fuelle_grande(dx: float, dz: float, rumbo: float, escala := 1.0) -> void:
	var f := Node3D.new()
	f.add_child(kit.box(Vector3(2.6, 0.2, 4.0) * escala, "madera_tabla", Vector3(0, 0.5, 0) * escala), true)
	for i in 4:
		f.add_child(kit.box(Vector3(2.5 - (i % 2) * 0.4, 0.3, 3.7 - (i % 2) * 0.4) * escala, "cuero", Vector3(0, 0.7 + i * 0.3, 0.05) * escala), true)
	var tapa := kit.box(Vector3(2.6, 0.2, 4.0) * escala, "madera_tabla", Vector3(0, 1.9, 0.05) * escala)
	tapa.rotation.x = -0.1
	f.add_child(tapa, true)
	var tobera := kit.cylinder(0.45 * escala, 0.16 * escala, 1.6 * escala, "hierro", Vector3(0, 1.0, -1.9) * escala, 10)
	tobera.rotation.x = -PI * 0.5
	f.add_child(tobera, true)
	for s: float in [-1.0, 1.0]:
		f.add_child(kit.box(Vector3(0.3, 1.4, 0.3) * escala, "madera_viga", Vector3(s * 1.4, -0.5, 0.6) * escala), true)
	f.add_child(kit.solid(Vector3(2.7, 2.1, 4.0) * escala), true)
	var at := _en(dx, dz)
	kit.add(root, f, at.x, at.y, rumbo - giro, 0.0, "FuelleGrande")

## Racimo de columnas de basalto, de seis caras y alturas distintas.
func basaltos(dx: float, dz: float, n := 9, alto := 3.0) -> void:
	var b := Node3D.new()
	for i in n:
		var a := i * 2.4
		var r := 0.62 * sqrt(float(i))
		var h := alto * rng.randf_range(0.45, 1.0) * (1.0 - r * 0.12)
		b.add_child(kit.cylinder(0.56, 0.52, h + 0.6, "obsidiana" if i % 3 == 0 else "roca", Vector3(cos(a) * r * 1.5, -0.6, sin(a) * r * 1.5), 8), true)
	b.add_child(kit.solid(Vector3(2.6, alto * 0.6, 2.6)), true)
	var at := _en(dx, dz)
	kit.add(root, b, at.x, at.y, rng.randf() * TAU, 0.0, "Basaltos")

## Placa de costra levantada, apoyada en canto: se ve lo que hay abajo.
func costra(dx: float, dz: float, rumbo: float, ancho := 3.0) -> void:
	var c := Node3D.new()
	var placa := kit.box(Vector3(ancho, 0.45, ancho * 0.8), "obsidiana", Vector3(0, -0.2, 0))
	placa.rotation = Vector3(0.35, 0.0, rng.randf_range(-0.12, 0.12))
	c.add_child(placa, true)
	c.add_child(kit.solid(Vector3(ancho * 0.9, 0.7, ancho * 0.7), Vector3(0, -0.2, 0)), true)
	var at := _en(dx, dz)
	kit.add(root, c, at.x, at.y, rumbo - giro, 0.0, "Costra")

func aldea_fundidores() -> void:
	giro = 0.0
	# Las casas no hacen plaza redonda: siguen la vena, que cruza la aldea en diagonal.
	for q: Array in [[-13, -15, 6.6, 5.2, 0.7], [3, -19, 5.8, 5.0, 0.1], [17, -12, 6.2, 5.4, -0.8], [-19, 3, 6.0, 5.0, 1.5], [15, 12, 7.0, 5.6, -2.4], [-8, 18, 5.6, 4.8, 2.8]]:
		casa_basalto(q[0], q[1], q[4] + PI, q[2], q[3])
	_sin_pasto(0, 0, 10.0)
	# La boca de colada: un charco chico con brocal, dos canales y los moldes del día.
	pozo_lava(0.0, 0.0, 0.42)
	for i in 10:
		var a := TAU * i / 10.0
		if i % 5 != 0:
			var brocal := kit.block(Vector3(1.4, 0.7, 0.5), "ladrillo_oscuro")
			var q := _en(cos(a) * 2.9, sin(a) * 2.9)
			kit.add(root, brocal, q.x, q.y, -a - PI * 0.5, -0.1, "Brocal")
	canal(5.4, 0.0, PI * 0.5, 5.0, 0.5, true)
	canal(-5.4, 0.0, PI * 0.5, 5.0, 0.5)
	molde(9.6, 0.4, PI * 0.5, 0.45)
	molde(-9.6, 1.6, 1.2, 0.45, false)
	fuelle_grande(1.0, 6.2, 0.1, 0.7)
	pon("yunque", -4.6, -5.0, 0.6)
	pon("forja", -7.6, -6.6, 0.7)
	pon("herramientas", -3.0, -7.4, 0.2)
	pon("mesa", 7.6, -5.4, 0.4)
	pon("silla", 7.0, -4.0, PI)
	pon("puesto_mercado", 9.0, 7.0, -1.9)
	pon("pozo", -13.0, -4.0)
	pon("mesa_alquimia", -12.6, 9.6, 1.4)
	for q: Array in [["barril", 10.8, 5.0], ["caja", 10.0, 9.4], ["costal", -10.8, 11.4], ["lena", -5.8, 12.8], ["carro", 5.0, 14.8], ["rueda", 7.0, 16.6],
			["caja", 1.4, -14.0], ["barril", -1.0, -14.6], ["costal", 12.0, -7.6], ["olla", -2.4, 11.0]]:
		pon(q[0], q[1], q[2], rng.randf() * TAU)
	fogata(-4.0, 10.0)
	for q: Vector2 in [Vector2(-6, -11), Vector2(8, -13), Vector2(-14, -9), Vector2(11, 3), Vector2(-3, 15), Vector2(22, 1)]:
		farol(q.x, q.y)
	brillo(0, 0, 4.5, 1.2, 22.0, Color("ff9050"))
	inscripcion("tabla", 3.6, -11.6, "Lo que se funde en la Costra", "Se abre de día y se tapa antes de dormir. No se pisa la costra de noche si suena hueca. Si el molde ya está lleno cuando llegás, no lo abras: no lo llenaste vos.")
	_punto("fundidores_boca", -3.8, 2.8, Vector2(0, 0))
	_punto("fundidores_yunque", -3.2, -4.0, Vector2(-4.6, -5))
	_punto("fundidores_moldes", 9.2, 2.4, Vector2(9.6, 0.4))
	_punto("fundidores_fuelle", 3.2, 6.8, Vector2(1, 6.2))
	_punto("fundidores_mesa", 9.2, -4.4, Vector2(7.6, -5.4))
	_punto("fundidores_hierbas", -11.0, 9.2, Vector2(-12.6, 9.6))
	_punto("fundidores_puesto", 7.4, 7.6, Vector2(9, 7))
	_punto("fundidores_pozo", -11.2, -3.4, Vector2(-13, -4))
	_punto("fundidores_fogon", -5.4, 8.8, Vector2(-4, 10))
	_vecino("casimiro", -3.8, 2.8)
	_vecino("leocadia", 9.2, 2.4)
	_vecino("hermogenes", 3.2, 6.8)
	_vecino("ignacia", -11.0, 9.2)
	_vecino("petrona", -11.2, -3.4)
	# El borde: basaltos y costra quebrada donde la aldea se termina, con claros para salir.
	for q: Vector2 in [Vector2(-26, -10), Vector2(-24, 14), Vector2(26, -4), Vector2(24, 20), Vector2(-4, 28), Vector2(12, -27)]:
		basaltos(q.x, q.y, 7 + rng.randi() % 5, rng.randf_range(2.0, 3.6))
	for i in 5:
		var a := 0.5 + i * 1.25
		costra(cos(a) * 25.0, sin(a) * 25.0, rng.randf() * TAU, rng.randf_range(2.4, 3.6))
	plantas(["arbol_muerto_b", "roca_f", "roca_e", "tocon", "roca_b"], 26, 27.0, 38.0, 0.7, 1.4)
	descubrir(26)

func patio_moldes() -> void:
	giro = 0.0
	# Los moldes que dejó el herrero, en fila torcida. Los cerrados están tibios. Tres ya se abrieron desde adentro.
	for q: Array in [[-9, -6, 0.3, 1.5, true], [-1, -8, 0.0, 1.8, false], [8, -6, -0.4, 1.4, true], [10, 4, -1.5, 1.6, false], [-10, 5, 1.4, 1.3, true]]:
		molde(q[0], q[1], q[2], q[3], q[4])
	molde(3.0, 10.5, 2.9, 1.1)
	canal(-4.6, 1.0, 0.5, 8.0, 0.8)
	canal(3.8, -1.4, -0.7, 6.0, 1.0, true)
	pozo_lava(0.0, 3.0, 0.6)
	pon("cadena", -6.0, -9.0, 0.4)
	pon("herramientas", 5.6, 7.6, 2.0)
	for q: Vector2 in [Vector2(-5, 12), Vector2(12, 10), Vector2(-14, -9)]:
		costra(q.x, q.y, rng.randf() * TAU, rng.randf_range(1.4, 2.4))
	plantas(["roca_f", "roca_e"], 10, 13.0, 17.0, 0.5, 1.0)
	marca("molde_cerrado_1", "molde_cerrado", "herramientas", "Partir el molde", -1.0, -5.4, "La arena se abre como pan. Adentro, una mano a medio hacer.")
	marca("molde_cerrado_2", "molde_cerrado", "herramientas", "Partir el molde", 7.6, 4.0, "Sale un suspiro caliente. El hueco tenía cara.")
	marca("molde_cerrado_3", "molde_cerrado", "herramientas", "Partir el molde", -8.0, 7.6, "Este todavía estaba líquido. Mejor ahora que mañana.")
	manada("costra_molderos", ["moldero"], 2, -2.0, -2.0, 6.0)
	manada("costra_crisoleros", ["crisolero"], 2, 5.0, 1.0, 6.0)
	cofre(premio(2), 11.0, -9.0, -0.6)
	recurso("mineral", -12.0, -1.0)
	zona_mision("patio_moldes", "El Patio de los Moldes", 16.0)

func yunque_mayor() -> void:
	giro = 0.0
	# El yunque del que duerme, con su martillo caído al lado. Los fundidores llaman tres golpes a "se terminó el día".
	yunque_enorme(0.0, -2.0, 0.35, 1.25)
	var martillo := Node3D.new()
	var cabeza := kit.box(Vector3(2.6, 2.4, 4.6), "hierro", Vector3(0, -0.4, 0))
	cabeza.rotation = Vector3(0.1, 0.0, 0.22)
	martillo.add_child(cabeza, true)
	martillo.add_child(kit.solid(Vector3(2.8, 2.2, 4.6), Vector3(0, -0.4, 0)), true)
	for i in 3:
		var cabo := kit.cylinder(0.46, 0.44, 3.4, "madera_viga", Vector3(1.0 + i * 3.2, 0.9 - i * 0.25, 0), 10)
		cabo.rotation.z = -PI * 0.5 - 0.08
		martillo.add_child(cabo, true)
	martillo.add_child(kit.solid(Vector3(9.6, 1.1, 1.0), Vector3(5.8, 0.0, 0)), true)
	var at := _en(-5.0, 9.0)
	kit.add(root, martillo, at.x, at.y, -0.25, 0.0, "MartilloCaido")
	for q: Array in [[-11, -9, 11, 4.4], [11, -9, 9, 3.6], [-13, 3, 7, 2.6], [13, 5, 8, 3.0]]:
		basaltos(q[0], q[1], q[2], q[3])
	pozo_lava(9.0, 11.0, 0.5)
	brillo(0, 0, 6.5, 2.4, 18.0, Color("ff8a40"))
	marca("golpe_yunque_1", "golpe_yunque", "badajo", "Golpear el yunque", -4.6, -6.4, "El primero no suena: se siente en los dientes.")
	marca("golpe_yunque_2", "golpe_yunque", "badajo", "Golpear el yunque", 6.4, -4.6, "El segundo hace callar a los fuelles, allá lejos.")
	marca("golpe_yunque_3", "golpe_yunque", "badajo", "Golpear el yunque", 0.6, 3.0, "Tercero. Abajo, alguien suelta la tenaza y suspira.")
	manada("costra_yunqueros", ["yunquero"], 2, 0.0, 6.0, 6.0)
	manada("costra_tenazones", ["tenazon"], 2, 8.0, 1.0, 5.0)
	inscripcion("lapida", -8.0, 2.0, "Escrito con cincel, muy arriba", "Vuelvo cuando enfríe.")
	cofre("raro", -9.0, -4.0, 0.8)
	zona_mision("yunque_mayor", "El Yunque Mayor", 18.0)

func colada_vieja() -> void:
	giro = 0.0
	# El canal del herrero, ancho como un camino. Baja en escalones quebrados y todavía gotea en la punta.
	for i in 4:
		canal(-9.0 + i * 5.6, -6.0 + i * 3.4, 1.03, 6.6, 2.2 - i * 0.55, i == 3)
	pozo_lava(11.0, 8.0, 1.0)
	for s: float in [-1.0, 1.0]:
		var riel := _en(-4.0 + s * 0.7, 8.0)
		kit.add(root, kit.box(Vector3(0.16, 0.18, 11.0), "hierro"), riel.x, riel.y, 0.0, 0.0, "Riel")
	for i in 5:
		var q := _en(-4.0, 13.0 - i * 2.2)
		kit.add(root, kit.box(Vector3(2.2, 0.14, 0.4), "madera_viga"), q.x, q.y, rng.randf_range(-0.08, 0.08), -0.06, "Durmiente")
	pon("carro", -7.6, 8.0, 0.9).rotation.z = 0.5
	pon("malacate", 2.0, 11.0, 0.4)
	basaltos(-13.0, 2.0, 8, 2.8)
	basaltos(4.0, -12.0, 10, 3.4)
	manada("costra_vagonetas", ["vagoneta_hambrienta"], 2, -4.0, 6.0, 6.0)
	manada("costra_salamandras", ["salamandra_mecha"], 2, 6.0, 1.0, 6.0)
	manada("costra_medusas", ["medusa_escoria"], 2, 1.0, -9.0, 5.0)
	recurso("mineral", -10.0, -10.0)
	recurso("esencia", 5.0, 12.0)
	cofre(premio(2), 12.0, -3.0, -1.2)
	zona_mision("colada_vieja", "La Colada Vieja", 16.0)

func fuelles_muertos() -> void:
	giro = 0.0
	# Los fuelles del herrero, en media luna, apuntando a un hogar apagado. Alguno se infla cuando no mirás.
	pon("forja_magma", 0.0, -1.0, 0.4, 0.55)
	for i in 5:
		var a := PI * 0.12 + PI * 0.76 * i / 4.0
		var q := Vector2(cos(a), sin(a)) * 8.6
		fuelle_grande(q.x, q.y, RegionKit.face(q.x, q.y, 0.0, -1.0), 1.0 + 0.18 * (i % 3))
	marca("valvula_fuelle_1", "valvula_fuelle", "torno", "Cerrar la válvula", -7.4, 1.0, "Un soplido largo, como el de quien se sienta.")
	marca("valvula_fuelle_2", "valvula_fuelle", "torno", "Cerrar la válvula", 1.7, 4.6, "El cuero se afloja. Tenía el pulso acelerado.")
	marca("valvula_fuelle_3", "valvula_fuelle", "torno", "Cerrar la válvula", 7.4, 1.0, "Silencio. Recién ahora se nota cuánto ruido había.")
	manada("costra_fuelles", ["fuelle_vivo"], 3, 0.0, 3.0, 6.0)
	manada("costra_esmeriles", ["esmeril_loco"], 2, -4.0, -7.0, 5.0)
	manada("costra_cigarras", ["cigarra_fragua"], 2, 7.0, -6.0, 5.0)
	pon("rueda", -6.0, -8.0, 0.5, 1.4)
	humo(0.0, -1.0, 4.0, 18, 1.2)
	basaltos(-11.0, -5.0, 7, 2.4)
	cofre(premio(2), 9.6, -8.4, -0.9)
	zona_mision("fuelles_muertos", "Los Fuelles Muertos", 14.0)

func cenizal_hondo() -> void:
	giro = 0.0
	# Donde el viento junta la ceniza de la forja: un monte quemado en pie y gente que no llegó a salir.
	plantas(["arbol_muerto_a", "arbol_muerto_b", "arbol_muerto_c", "tocon", "tronco_caido"], 26, 4.0, 17.0, 0.8, 1.5)
	for q: Array in [[-5.0, -4.0, 0.4], [4.0, 6.0, 2.0], [8.0, -5.0, -0.8]]:
		pon("carro" if q[0] > 0.0 else "tienda_lona", q[0], q[1], q[2]).rotation.z = 0.35
	pon("costillar", -8.0, 8.0, 0.7, 0.8)
	for i in 6:
		costra(cos(i * 1.05) * 11.0, sin(i * 1.05) * 11.0, rng.randf() * TAU, rng.randf_range(1.6, 2.8))
	humo(-4.0, 3.0, 0.4, 16, 2.0)
	humo(6.0, 0.0, 0.4, 16, 2.0)
	brillo(0, 0, 1.2, 1.4, 12.0, Color("ff5a20"))
	manada("costra_carbonizados", ["carbonizado"], 3, -2.0, 1.0, 7.0)
	manada("costra_buitres", ["buitre_ceniza"], 2, 6.0, -8.0, 6.0)
	manada("costra_zorros", ["zorro_tizne"], 2, -9.0, -7.0, 6.0)
	inscripcion("tabla", 1.0, -9.0, "Tabla quemada a medias", "…no era lluvia. El que lea esto, que no mire para arriba: que corra para el costado.")
	recurso("esencia", 2.0, 11.0)
	cofre(premio(2), -11.0, 1.0, 1.2)
	zona_mision("cenizal_hondo", "El Cenizal Hondo", 17.0)

func escorial() -> void:
	giro = 0.0
	# La pila de escoria del herrero: lo que se tira también cría. Las tortugas ponen acá porque el suelo empolla solo.
	for i in 14:
		var a := i * 2.4
		var r := 1.6 * sqrt(float(i))
		var b := kit.boulder(Vector3(2.6, 1.8, 2.4) * rng.randf_range(0.7, 1.3), "obsidiana" if i % 2 == 0 else "hierro", i)
		var q := _en(cos(a) * r, sin(a) * r)
		b.add_child(kit.solid(Vector3(1.8, 1.4, 1.8), Vector3(0, -0.7, 0)), true)
		kit.add(root, b, q.x, q.y, rng.randf() * TAU, 0.3 + maxf(0.0, 1.6 - r * 0.35), "Escoria")
	for q: Vector2 in [Vector2(-9, 3), Vector2(6, 8.6), Vector2(8.6, -6)]:
		for i in 6:
			var a := TAU * i / 6.0
			planta("roca_f", q.x + cos(a) * 1.3, q.y + sin(a) * 1.3, 0.35)
		brillo(q.x, q.y, 0.6, 1.0, 4.0, Color("ff7a30"))
	marca("huevo_costra_1", "huevo_costra", "nido", "Tapar los huevos con ceniza", -9.0, 3.0, "Están calientes y laten despacio. La ceniza los calma.")
	marca("huevo_costra_2", "huevo_costra", "nido", "Tapar los huevos con ceniza", 6.0, 8.6, "Uno se mueve. Todavía no, chiquito.")
	marca("huevo_costra_3", "huevo_costra", "nido", "Tapar los huevos con ceniza", 8.6, -6.0, "Faltaba uno. Ahora hay marcas de eslabones en la tierra.")
	manada("costra_tortugas", ["tortuga_costra"], 2, -8.0, -6.0, 5.0)
	manada("costra_ciempies", ["ciempies_eslabon"], 2, 9.0, 1.0, 6.0)
	manada("costra_pulgas", ["pulga_ascua"], 4, 0.0, 10.0, 6.0)
	recurso("mineral", -6.0, 9.6)
	recurso("mineral", 3.0, -10.4)
	cofre(premio(2), -11.0, -1.4, 1.5)
	zona_mision("escorial", "El Escorial", 15.0)

func chimeneas_hollin() -> void:
	giro = 0.0
	# Cinco tiros de la forja de abajo salen por acá. En el hollín que juntan se casó alguien que no debía.
	for q: Array in [[0, -4, 1.1, 7.0], [-5, 1, 0.8, 5.0], [5, 0, 0.9, 5.8], [-2, 6, 0.7, 4.2], [4, 6, 0.6, 3.4]]:
		var c := Node3D.new()
		c.add_child(kit.cylinder(q[2] * 1.7, q[2], q[3] * 0.55, "ladrillo_oscuro", Vector3(0, -0.4, 0), 14), true)
		c.add_child(kit.cylinder(q[2], q[2] * 0.85, q[3] * 0.5, "ladrillo_oscuro", Vector3(0, q[3] * 0.55 - 0.45, 0), 14), true)
		c.add_child(kit.cylinder(q[2] * 1.05, q[2] * 1.05, 0.3, "hierro", Vector3(0, q[3] * 0.55 - 0.5, 0), 14), true)
		c.add_child(kit.cylinder(q[2] * 0.85, q[2] * 1.15, 0.4, "hierro", Vector3(0, q[3] - 0.45, 0), 14), true)
		c.add_child(kit.solid(Vector3(q[2] * 2.6, q[3], q[2] * 2.6), Vector3(0, -0.4, 0)), true)
		var at := _en(q[0], q[1])
		kit.add(root, c, at.x, at.y, 0.0, 0.0, "Chimenea")
		humo(q[0], q[1], q[3], 16, q[2])
	pon("altar", 0.0, 1.6, 0.0, 0.8)
	pon("velas", 1.6, 1.4)
	pon("velas", -1.6, 1.6)
	marca("velo_quemado", "velo_quemado", "estandarte", "Descolgar el velo", 0.0, 3.4, "No se quemó nunca. Pesa como si alguien lo tuviera puesto.")
	manada("costra_novias", ["novia_hollin"], 2, 0.0, 9.0, 4.0)
	manada("costra_aranas", ["arana_clavera"], 2, -8.0, -4.0, 4.0)
	cofre("comun", 7.6, -5.4, -0.8)
	zona_mision("chimeneas_hollin", "Las Chimeneas de Hollín", 12.0)

func boca_durmiente() -> void:
	giro = 0.0
	# El agujero que da a la forja de abajo. Casimiro la pinchó desde acá y nunca se lo dijo a nadie.
	pon("boca_gruta", 0.0, 8.0, PI, 1.1)
	pozo_lava(0.0, -1.0, 1.0)
	for q: Array in [[-8, 4, 12, 4.8], [8, 4, 11, 4.2], [-11, -6, 8, 2.8], [11, -5, 9, 3.4]]:
		basaltos(q[0], q[1], q[2], q[3])
	for a: float in [0.3, 2.7, 3.6, 5.7]:
		costra(cos(a) * 7.4, sin(a) * 7.4 - 1.0, a, 2.6)
	pon("malacate", -5.6, -8.0, 0.8)
	pon("herramientas", 5.0, -9.0, 0.4)
	marca("vena_honda", "vena_honda", "fisura", "Tapar la vena", 0.0, -8.0, "La barreta entra justo en el agujero. La luz de abajo se apaga como una lámpara a la que alguien le baja la mecha.")
	manada("costra_topos", ["topo_basalto"], 2, 0.0, -10.0, 5.0)
	manada("costra_imantados", ["imantado"], 2, 9.0, -9.0, 4.0)
	inscripcion("tabla", -3.0, -11.0, "Marca de barreta", "C.: tres varas más abajo que el abuelo. Corre roja como nunca. No decirle a Leocadia.")
	recurso("esencia", 10.0, 0.0)
	cofre("raro", -9.6, -1.0, 1.4)
	zona_mision("boca_durmiente", "La Boca del Durmiente", 16.0)

## Lo que se mueve sin pelear en la Costra: pájaros de ceniza sobre la aldea, el cenizal y las chimeneas.
static func fauna_costra(c: Vector3) -> Fauna:
	var f := Fauna.new()
	f.name = "Fauna"
	var at := func(wx: float, wz: float) -> Vector2: return Vector2(wx - c.x, wz - c.z)
	f.flocks = PackedVector2Array([at.call(2600, -1372), at.call(2736, -1440), at.call(2636, -1336)])
	return f

# --- Villa Callada (Cumbres Eternas): una aldea que susurra encima del pueblo que tapó el alud ---

## Paño de color sobre una pieza: lana teñida, la misma tela de los que andan por la nieve.
func _lana(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = ALUD._material(color, ALUD.LUCES, ALUD.PINTURAS, "alud_")
	return mi

## Lomo de nieve corrida: varias piedras de nieve hundidas, más altas en el medio.
func ventisquero(dx: float, dz: float, rumbo: float, largo := 8.0, alto := 1.6) -> void:
	var lomo := Node3D.new()
	for i in 5:
		var t := (i - 2) / 2.0
		var g := (1.0 - t * t * 0.55)
		lomo.add_child(kit.boulder(Vector3(largo * 0.42, alto * 2.0 * g, alto * 2.4 * g), "nieve", rng.randi() % 60, Vector3(t * largo * 0.4, alto * 0.05, rng.randf_range(-0.4, 0.4))), true)
	lomo.add_child(kit.solid(Vector3(largo * 0.8, alto * 0.7, alto * 1.2), Vector3(0, 0, 0)), true)
	var at := _en(dx, dz)
	kit.add(root, lomo, at.x, at.y, rumbo - giro, -0.1, "Ventisquero")

## Casa de Villa Callada: baja, de tronco sobre piedra, con el techo muy empinado, nieve encima y trapos en las bisagras.
func casa_callada(dx: float, dz: float, rumbo: float, w := 6.0, d := 5.0, lana := "lana_roja") -> void:
	var h := 2.3
	var t := 0.5
	var casa := Node3D.new()
	var muro := func(size: Vector3, at: Vector3) -> void:
		casa.add_child(kit.box(Vector3(size.x + 0.12, 0.7, size.z + 0.12), "piedra_rustica", at), true)
		for i in 4: # troncos acostados, uno más salido que otro
			casa.add_child(kit.box(Vector3(size.x, (size.y - 0.7) / 4.0 - 0.03, size.z + 0.08 * (i % 2)), "madera_viga", at + Vector3(0, 0.7 + i * (size.y - 0.7) / 4.0, 0)), true)
		casa.add_child(kit.solid(size, at), true)
	casa.add_child(kit.box(Vector3(w + 0.8, 1.3, d + 0.8), "roca_helada", Vector3(0, -1.1, 0)), true)
	muro.call(Vector3(w, h, t), Vector3(0, 0.2, d * 0.5 - t * 0.5))
	for s: float in [-1.0, 1.0]:
		muro.call(Vector3(t, h, d - t * 2.0), Vector3(s * (w * 0.5 - t * 0.5), 0.2, 0))
		muro.call(Vector3((w - 1.4) * 0.5, h, t), Vector3(s * (0.7 + (w - 1.4) * 0.25), 0.2, -d * 0.5 + t * 0.5))
		casa.add_child(_lana(kit.box(Vector3(0.1, 0.5, t + 0.14), "tela", Vector3(s * 0.72, 1.1, -d * 0.5 + t * 0.5)), lana), true) # burletes
	casa.add_child(kit.box(Vector3(1.9, 0.3, t + 0.2), "madera_viga", Vector3(0, h - 0.1, -d * 0.5 + t * 0.5)), true)
	casa.add_child(_lana(kit.box(Vector3(1.36, 1.5, 0.06), "tela", Vector3(0, 0.65, -d * 0.5 + 0.1)), lana), true) # la puerta es una manta: no golpea
	casa.add_child(kit.gable(w + 0.9, d + 1.2, 2.6, "madera_tabla", Vector3(0, h + 0.2, 0)), true)
	casa.add_child(kit.gable(w + 1.1, d + 0.7, 2.62, "nieve", Vector3(0, h + 0.42, 0)), true)
	casa.add_child(kit.cylinder(0.34, 0.28, 2.6, "piedra_rustica", Vector3(w * 0.28, h + 0.8, d * 0.2), 8), true)
	casa.add_child(kit.cylinder(0.4, 0.3, 0.28, "nieve", Vector3(w * 0.28, h + 3.38, d * 0.2), 8), true)
	var at := _en(dx, dz)
	kit.add(root, casa, at.x, at.y, rumbo - giro, 0.0, "CasaCallada")
	var tiro := Vector2(w * 0.28, d * 0.2).rotated(-rumbo) + Vector2(dx, dz)
	humo(tiro.x, tiro.y, h + 3.7, 12, 0.7)
	_sin_pasto(dx, dz, maxf(w, d) * 0.6)

## Casa de la villa vieja: asoman el techo y el último metro de pared, ladeados por la nieve que empujó.
func casa_enterrada(dx: float, dz: float, rumbo: float, w := 6.0, d := 5.0, asoma := 0.9, ladeo := 0.12) -> void:
	var casa := Node3D.new()
	casa.add_child(kit.box(Vector3(w, asoma + 1.6, d), "piedra_partida", Vector3(0, -1.6, 0)), true)
	casa.add_child(kit.gable(w + 0.8, d + 1.0, 2.1, "teja", Vector3(0, asoma, 0)), true)
	casa.add_child(kit.gable(w * 0.62, d + 0.6, 1.5, "nieve", Vector3(-w * 0.2, asoma + 0.76, 0)), true)
	casa.add_child(kit.box(Vector3(0.9, 1.5, 0.9), "ladrillo_oscuro", Vector3(w * 0.3, asoma + 0.8, 0)), true)
	casa.add_child(kit.solid(Vector3(w, asoma + 1.0, d), Vector3(0, -0.4, 0)), true)
	casa.add_child(kit.solid(Vector3(w, 1.4, d * 0.4), Vector3(0, asoma + 0.6, 0)), true)
	casa.rotation = Vector3(ladeo * 0.6, 0.0, ladeo)
	var fuera := Node3D.new()
	fuera.add_child(casa, true)
	var at := _en(dx, dz)
	kit.add(root, fuera, at.x, at.y, rumbo - giro, 0.0, "CasaEnterrada")
	_sin_pasto(dx, dz, maxf(w, d) * 0.6)

## Muñeco de nieve de verdad, de los que se quedan quietos.
func muneco_nieve(dx: float, dz: float, rumbo: float, escala := 1.0, lana := "lana_roja") -> void:
	var m := Node3D.new()
	m.add_child(kit.boulder(Vector3(1.2, 1.1, 1.2), "nieve", rng.randi() % 60, Vector3(0, 0.4, 0)), true)
	m.add_child(kit.boulder(Vector3(0.86, 0.8, 0.86), "nieve", rng.randi() % 60, Vector3(0, 1.15, 0)), true)
	m.add_child(kit.boulder(Vector3(0.6, 0.58, 0.6), "nieve", rng.randi() % 60, Vector3(0, 1.7, 0)), true)
	m.add_child(_lana(kit.cylinder(0.33, 0.29, 0.16, "tela", Vector3(0, 1.36, 0), 8), lana), true)
	m.add_child(_lana(kit.box(Vector3(0.16, 0.6, 0.06), "tela", Vector3(0.16, 0.85, -0.42)), lana), true)
	for s: float in [-1.0, 1.0]:
		m.add_child(kit.box(Vector3(0.07, 0.07, 0.05), "obsidiana", Vector3(s * 0.11, 1.74, -0.28)), true)
		var brazo := kit.cylinder(0.035, 0.02, 0.8, "corteza_muerta", Vector3(s * 0.32, 1.2, 0), 8)
		brazo.rotation.z = -s * 1.0
		m.add_child(brazo, true)
	m.add_child(kit.solid(Vector3(0.9, 1.9, 0.9)), true)
	m.scale = Vector3.ONE * escala
	var at := _en(dx, dz)
	kit.add(root, m, at.x, at.y, rumbo - giro, 0.0, "MunecoDeNieve")

## Colmillo de hielo clavado en el piso, del grueso de un árbol.
func colmillo_hielo(dx: float, dz: float, alto: float, r: float, inclina := 0.0, hacia := 0.0) -> void:
	var c := Node3D.new()
	var eje := Node3D.new()
	eje.rotation.x = inclina
	eje.add_child(kit.cylinder(r * 1.25, r * 0.8, alto * 0.45, "hielo", Vector3(0, -0.5, 0), 8), true)
	eje.add_child(kit.cylinder(r * 0.8, 0.05, alto * 0.62, "hielo", Vector3(0, alto * 0.45 - 0.52, 0), 8), true)
	eje.add_child(kit.solid(Vector3(r * 1.7, alto * 0.7, r * 1.7), Vector3(0, -0.4, 0)), true)
	c.add_child(eje, true)
	c.add_child(kit.boulder(Vector3(r * 3.4, r * 1.6, r * 3.4), "nieve", rng.randi() % 60, Vector3.ZERO), true)
	var at := _en(dx, dz)
	kit.add(root, c, at.x, at.y, hacia - giro, 0.0, "ColmilloDeHielo")

## Campana grande en su horca de vigas; con bufanda si todavía le tienen miedo.
func campana_abrigada(dx: float, dz: float, rumbo: float, escala := 1.0) -> void:
	var c := Node3D.new()
	for s: float in [-1.0, 1.0]:
		c.add_child(kit.box(Vector3(0.5, 5.2, 0.5), "madera_viga", Vector3(s * 2.3, -0.4, 0)), true)
		c.add_child(kit.solid(Vector3(0.6, 5.2, 0.6), Vector3(s * 2.3, -0.4, 0)), true)
		var puntal := kit.box(Vector3(0.3, 3.4, 0.3), "madera_viga", Vector3(s * 2.3, -0.2, 1.7))
		puntal.rotation.x = -0.5
		c.add_child(puntal, true)
	c.add_child(kit.box(Vector3(5.8, 0.55, 0.6), "madera_viga", Vector3(0, 4.7, 0)), true)
	c.add_child(kit.gable(6.4, 1.8, 0.9, "nieve", Vector3(0, 5.2, 0)), true)
	# El bronce, en cuatro anillos que se abren hacia la boca.
	var y := 1.5
	for q: Array in [[1.32, 1.12, 0.5], [1.12, 0.92, 0.7], [0.92, 0.78, 0.7], [0.78, 0.4, 0.55]]:
		c.add_child(kit.cylinder(q[0], q[1], q[2], "bronce", Vector3(0, y, 0), 14), true)
		y += float(q[2])
	c.add_child(kit.box(Vector3(0.3, 0.9, 0.3), "hierro", Vector3(0, 3.9, 0)), true)
	for i in 3: # la bufanda de Eudosia: tres vueltas y las puntas colgando
		c.add_child(_lana(kit.cylinder(1.24 - i * 0.14, 1.18 - i * 0.14, 0.34, "tela", Vector3(0, 2.0 + i * 0.52, 0), 14), "lana_roja" if i % 2 == 0 else "lana_mostaza"), true)
	for s: float in [-0.3, 0.35]:
		c.add_child(_lana(kit.box(Vector3(0.42, 1.7, 0.08), "tela", Vector3(s, 0.5, -1.26)), "lana_roja" if s < 0.0 else "lana_mostaza"), true)
	c.scale = Vector3.ONE * escala
	var at := _en(dx, dz)
	kit.add(root, c, at.x, at.y, rumbo - giro, 0.0, "CampanaAbrigada")

## Soga tendida entre dos puntos, con banderines de lana colgando.
func banderines(a: Vector3, b: Vector3, n: int) -> void:
	var tira := Node3D.new()
	var largo := a.distance_to(b)
	tira.add_child(kit.box(Vector3(0.05, 0.05, largo), "paja"), true)
	for i in n:
		var t := (i + 0.5) / n - 0.5
		tira.add_child(_lana(kit.box(Vector3(0.03, 0.42, 0.34), "tela", Vector3(0, -0.42, t * largo)), ["pano_verde", "lana_mostaza", "lana_roja", "lana_azul"][i % 4]), true)
	var at := _en((a.x + b.x) * 0.5, (a.z + b.z) * 0.5)
	tira.rotation.x = -asin((b.y - a.y) / largo)
	var fuera := Node3D.new()
	fuera.add_child(tira, true)
	kit.add(root, fuera, at.x, at.y, RegionKit.face(b.x, b.z, a.x, a.z) - giro, (a.y + b.y) * 0.5, "Banderines")

## Pared de roca helada, parada para el lado que se pide.
func risco(dx: float, dz: float, rumbo: float, escala: float) -> void:
	var at := _en(dx, dz)
	kit.scatter("acantilado_helado", at.x, at.y, escala, fposmod(rumbo - giro, TAU), -0.6)

func poste_callado(dx: float, dz: float, alto: float) -> void:
	var poste := kit.cylinder(0.14, 0.1, alto + 0.3, "madera_viga", Vector3.ZERO, 8)
	poste.add_child(kit.solid(Vector3(0.3, alto, 0.3)), true)
	var at := _en(dx, dz)
	kit.add(root, poste, at.x, at.y, 0.0, -0.3, "Poste")

func aldea_callados() -> void:
	giro = 0.0
	# Herradura abierta al sur, de espaldas a la montaña: las puertas miran para donde se corre.
	for q: Array in [[-17, 9, 6.0, 5.0, 1.75, "lana_azul"], [-18, -5, 6.6, 5.2, 1.35, "lana_roja"], [-9, -17, 5.6, 5.0, 0.45, "lana_mostaza"], [5, -19, 6.8, 5.4, -0.2, "pano_verde"], [17, -9, 6.0, 5.0, -1.0, "lana_roja"], [19, 6, 5.6, 4.8, -1.7, "lana_azul"]]:
		casa_callada(q[0], q[1], q[4] + PI, q[2], q[3], q[5])
	_sin_pasto(0, 0, 10.0)
	# El mástil de hablar: cuatro sogas de banderines hasta los postes.
	var palo := kit.cylinder(0.24, 0.14, 7.4, "madera_viga", Vector3.ZERO, 10)
	palo.add_child(kit.solid(Vector3(0.5, 7.0, 0.5)), true)
	palo.add_child(_lana(kit.box(Vector3(0.05, 0.9, 1.5), "tela", Vector3(0, 6.2, 0.8)), "pano_verde"), true)
	var centro := _en(0, 0)
	kit.add(root, palo, centro.x, centro.y, 0.0, -0.4, "MastilDeHablar")
	for q: Vector2 in [Vector2(-9, -8), Vector2(9, -9), Vector2(10, 9), Vector2(-9, 10)]:
		poste_callado(q.x, q.y, 3.4)
		banderines(Vector3(0, 6.0, 0), Vector3(q.x, 3.0, q.y), 9)
	# El hueco de Crisanta: la chimenea de una casa de abajo, abierta como un pozo.
	casa_enterrada(11.0, 17.0, 0.5, 5.4, 4.6, 0.3, -0.1)
	ventisquero(16.0, 14.0, 0.9, 6.0, 1.2)
	pon("escalera_mano", 7.6, 14.6, 0.5, 0.8, -0.8)
	pon("herramientas", 6.6, 16.4, 2.2)
	# El telar de Etelvina y la lana al aire.
	for i in 2:
		poste_callado(-14.0, 14.0 + i * 2.2, 2.2)
		poste_callado(-7.4, 15.4 + i * 2.2, 2.2)
		banderines(Vector3(-14.0, 2.0, 14.0 + i * 2.2), Vector3(-7.4, 2.0, 15.4 + i * 2.2), 6)
	for q: Vector3 in [Vector3(-14.0, 14.0, 0.7), Vector3(-7.4, 15.4, 0.6), Vector3(-10.6, 18.4, 0.9)]:
		var vellon := kit.boulder(Vector3(1.1, 0.8, 1.0) * (q.z + 0.4), "pelaje", rng.randi() % 60)
		var at := _en(q.x, q.y)
		kit.add(root, _lana(vellon, "lana_cruda"), at.x, at.y, rng.randf() * TAU, 0.25, "Vellon")
	pon("banco_carpintero", -5.6, -11.6, 0.4)
	pon("mesa", 7.2, -3.2, 0.3)
	pon("silla", 6.4, -1.8, PI)
	pon("silla", 8.4, -4.6, 0.4)
	pon("pozo", -12.0, 3.0)
	pon("forja", 13.0, 1.4, -1.4, 0.8)
	pon("silla", 11.0, 2.8, 0.8)
	for q: Array in [["lena", -13.4, -11.6], ["lena", 12.6, -14.4], ["barril", 14.0, -2.8], ["caja", -14.4, -0.6], ["costal", -12.4, 12.0], ["baul", 1.6, -14.8],
			["olla", 1.4, 9.6], ["carro", 4.4, 12.4], ["pico", 8.8, 18.6]]:
		pon(q[0], q[1], q[2], rng.randf() * TAU)
	fogata(-1.0, 8.0)
	pon("silla", -2.8, 8.6, 1.2)
	pon("silla", 0.4, 10.4, 3.4)
	for q: Vector2 in [Vector2(-7, -9.5), Vector2(8, -13), Vector2(-13, -1), Vector2(14, 5), Vector2(-5, 17), Vector2(3, 22)]:
		farol(q.x, q.y)
	brillo(0, 0, 4.5, 1.0, 20.0)
	inscripcion("tabla", 2.8, 20.0, "Lo que se dice sin voz", "Verde: hola. Amarillo: hola, pero cuidado. Azul: se necesita una mano. Rojo: corré, y corré para el costado. Si no ves ninguno, es que estamos durmiendo. Dejanos.")
	_punto("callados_mastil", -1.6, 1.4, Vector2(0, 0))
	_punto("callados_mesa", 6.0, -3.0, Vector2(7.2, -3.2))
	_punto("callados_fogon", -2.4, 6.6, Vector2(-1, 8))
	_punto("callados_casa", 2.4, -13.4, Vector2(0, 0))
	_punto("callados_campanita", 9.6, -7.0, Vector2(20, -12))
	_punto("callados_estufa", 11.4, 1.6, Vector2(13, 1.4))
	_punto("callados_sogas", -5.0, -10.2, Vector2(-5.6, -11.6))
	_punto("callados_telar", -10.0, 13.2, Vector2(-10.6, 16.0))
	_punto("callados_pozo", -10.4, 3.4, Vector2(-12, 3))
	_punto("callados_tunel", 7.4, 13.0, Vector2(10, 16))
	_vecino("olegario", -1.6, 1.4)
	_vecino("eudosia", 9.6, -7.0)
	_vecino("nicanor", -5.0, -10.2)
	_vecino("etelvina", -10.0, 13.2)
	_vecino("crisanta", 7.4, 13.0)
	# Al norte, un lomo alto que hicieron a pala: la próxima que lo intente va a tener que saltar.
	for i in 6:
		var a := PI * 1.12 + PI * 0.76 * i / 5.0
		ventisquero(cos(a) * 26.0, sin(a) * 26.0, -a - PI * 0.5, 11.0, rng.randf_range(1.8, 2.8))
	plantas(["pino_nevado_a", "pino_nevado_b", "roca_helada_a", "roca_helada_c", "pino_nevado_b"], 24, 30.0, 39.0, 0.7, 1.3)
	descubrir(26)

func villa_enterrada() -> void:
	giro = 0.0
	# El pueblo de antes. De unas casas quedan los techos, de otras la chimenea, y todas las puertas abren para afuera.
	for q: Array in [[-10, -7, 0.4, 6.4, 5.0, 1.2, 0.14], [1, -10, -0.2, 5.6, 4.6, 0.5, -0.18], [11, -5, -0.9, 6.0, 5.2, 0.8, 0.1], [-12, 5, 1.3, 5.4, 4.6, 0.2, 0.22], [10, 8, 2.4, 6.2, 5.0, 1.0, -0.12]]:
		casa_enterrada(q[0], q[1], q[2], q[3], q[4], q[5], q[6])
	for q: Array in [[-4, -14, 0.2, 9.0, 1.8], [15, 1, 1.7, 8.0, 1.4], [-15, -1, 1.4, 8.0, 1.6], [0, 14, -0.1, 7.0, 1.0]]:
		ventisquero(q[0], q[1], q[2], q[3], q[4])
	pon("cama", -3.4, 5.4, 0.7, 1.0, -0.2)
	pon("mesa", 3.0, 3.4, 0.3)
	pon("silla", 3.0, 4.8, 3.3)
	pon("silla", 4.4, 2.8, -1.2)
	pon("olla", 3.0, 3.4, 0.0, 0.6, 0.86)
	pon("baul", -6.0, 9.6, 2.2)
	pon("rueda", 6.6, -12.0, 1.0, 1.1, -0.2)
	pon("estanteria", -6.8, -1.6, 1.9, 0.9, -0.5).rotation.z = 0.16
	marca("umbral_alud_1", "umbral_alud", "faro", "Encender el brasero del umbral", -6.2, -4.4, "La madera está seca. Alguien la dejó lista esa noche.")
	marca("umbral_alud_2", "umbral_alud", "faro", "Encender el brasero del umbral", 7.2, -2.4, "Adentro, algo que golpeaba deja de golpear.")
	marca("umbral_alud_3", "umbral_alud", "faro", "Encender el brasero del umbral", 6.0, 5.6, "La luz llega hasta la mesa. Ahí se queda, como si la esperaran.")
	manada("alud_abrigos", ["abrigo_vacio"], 3, -1.0, 0.0, 7.0)
	manada("alud_estufas", ["estufa_fria"], 2, -9.0, 10.0, 5.0)
	manada("alud_ventisqueros", ["ventisquero_manos"], 2, 12.0, -12.0, 5.0)
	inscripcion("lapida", -1.6, 9.4, "Escrito con carbón en una puerta", "Suena la campana. Salimos todos por acá. El perro primero.")
	brillo(0, 0, 3.0, 0.9, 16.0, Color("7fb4e8"))
	recurso("madera", -13.4, 10.0)
	cofre(premio(2), 1.0, -5.6, 0.1)
	zona_mision("villa_enterrada", "La Villa de Abajo", 18.0)

func campanario_callado() -> void:
	giro = 0.0
	# Bajaron la campana de la torre rota y la colgaron acá, a la altura de los brazos, para poder abrigarla.
	campana_abrigada(0.0, -2.0, 0.15)
	pon("torre", -7.6, -7.0, 0.5, 0.75, -0.4)
	pon("muro_b", 7.0, -7.6, -0.4, 0.9)
	pon("escombros", -3.6, -8.4, 1.2)
	pon("escalinata", 0.0, 6.4, 0.0, 0.7)
	pon("mesa", 6.4, 2.0, -0.7)
	pon("velas", 6.4, 2.0, 0.0, 0.8, 0.86)
	pon("silla", 5.4, 3.2, 2.4)
	for i in 7: # lo que no entró en la campana: ovillos
		var ovillo := kit.boulder(Vector3.ONE * rng.randf_range(0.4, 0.8), "pelaje", i)
		var at := _en(-4.4 + rng.randf_range(-1.4, 1.4), 2.4 + rng.randf_range(-1.6, 1.6))
		kit.add(root, _lana(ovillo, ["lana_roja", "lana_mostaza", "lana_cruda"][i % 3]), at.x, at.y, rng.randf() * TAU, 0.15, "Ovillo")
	ventisquero(-1.0, -12.0, 0.1, 10.0, 2.2)
	ventisquero(11.0, -2.0, 1.4, 7.0, 1.4)
	marca("nudo_bufanda_1", "nudo_bufanda", "estandarte", "Desatar el nudo", -2.9, 0.8, "El primero es de cuando era chica. Está flojo: lo hizo llorando.")
	marca("nudo_bufanda_2", "nudo_bufanda", "estandarte", "Desatar el nudo", 2.9, 0.6, "El segundo está apretado con las dos manos. Año de mal invierno.")
	marca("nudo_bufanda_3", "nudo_bufanda", "estandarte", "Desatar el nudo", 1.8, -5.4, "El tercero es de esta semana. Todavía huele a jabón.")
	marca("toque_callado_1", "toque_callado", "alarma", "Tirar de la soga, una vez", -6.4, -1.6, "La chica le avisa a la grande. La grande contesta. La montaña escucha hasta el final y no dice nada.")
	marca("libro_campanero_1", "libro_campanero", "papeles", "Sacar el libro del campanero", 7.6, 0.2, "«Nueve y diez.» La letra tiembla. «Nueve y once.» La letra ya no tiembla.")
	manada("alud_campanas", ["campana_muda"], 2, 1.0, 8.0, 4.0)
	manada("alud_cucus", ["cucu_helado"], 2, -9.0, 5.0, 4.0)
	inscripcion("lapida", 3.4, 8.6, "Baldomero, campanero", "Tocó. Que cada uno piense lo que quiera.")
	recurso("esencia", -11.0, -2.0)
	cofre("raro", 9.6, -9.6, -0.7)
	zona_mision("campanario_callado", "La Campana con Bufanda", 15.0)

func lengua_alud() -> void:
	giro = 0.0
	# Hasta acá llegó. La punta del alud quedó dura, con el pinar entero acostado adentro.
	for i in 9:
		var a := -2.4 + i * 0.6
		var at := _en(cos(a) * rng.randf_range(2.0, 9.0), -4.0 + sin(a) * 7.0)
		var bloque := kit.boulder(Vector3(4.2, 2.6, 3.6) * rng.randf_range(0.7, 1.25), "hielo_suelo" if i % 3 == 0 else "nieve", i)
		bloque.add_child(kit.solid(Vector3(2.8, 1.5, 2.4), Vector3(0, -0.8, 0)), true)
		kit.add(root, bloque, at.x, at.y, rng.randf() * TAU, 0.3, "BloqueDeAlud")
	for i in 8:
		planta("tronco_caido" if i % 4 != 3 else "tocon", rng.randf_range(-13, 13), rng.randf_range(-11, 9), rng.randf_range(0.8, 1.3), 0.1)
	ventisquero(-9.0, 8.0, 0.5, 9.0, 1.5)
	ventisquero(8.0, 10.0, -0.4, 9.0, 1.3)
	pon("carro", 6.0, 5.0, 2.2, 1.0, -0.4).rotation.z = 0.5
	pon("rueda", 3.6, 7.6, 0.6)
	pon("cerca", -5.0, 11.0, 0.3, 1.0, -0.4)
	manada("alud_gusanos", ["gusano_nieve"], 3, 0.0, 2.0, 7.0)
	manada("alud_trineos", ["trineo_astado"], 2, 11.0, -6.0, 5.0)
	manada("alud_esquiadores", ["esquiador_hondo"], 2, -11.0, -6.0, 5.0)
	inscripcion("tabla", -2.0, 12.6, "Estaca con una fecha", "Se detuvo acá. No fue por nosotros. Se cansó.")
	recurso("madera", 12.0, 3.0)
	recurso("mineral", -13.0, 2.0)
	cofre(premio(2), 2.0, -12.4, 0.0)
	zona_mision("lengua_alud", "La Lengua del Alud", 17.0)

func corral_lana() -> void:
	giro = 0.0
	# El corral se quedó sin puerta y sin pastor. La lana quedó en los postes, hecha nudos por el viento.
	for i in 19:
		if i in [4, 5, 12]:
			continue
		var a := TAU * i / 19.0
		pon("cerca", cos(a) * 10.4, sin(a) * 9.2, -a - PI * 0.5 + rng.randf_range(-0.12, 0.12), 1.0, -0.1)
	pon("cerca_puerta", cos(TAU * 4.5 / 19.0) * 11.4, sin(TAU * 4.5 / 19.0) * 10.6, 1.1).rotation.x = 1.4
	pon("establo", 0.0, -12.8, 0.0, 0.7)
	for q: Array in [["heno", -5.0, -5.4], ["heno", -3.2, -6.4], ["heno", 6.0, -5.0], ["olla", 3.6, 2.6], ["barril", 8.0, -8.4], ["costal", -8.4, -7.0]]:
		pon(q[0], q[1], q[2], rng.randf() * TAU)
	for i in 12:
		var a := rng.randf() * TAU
		var mata := kit.boulder(Vector3(0.7, 0.4, 0.6) * rng.randf_range(0.7, 1.5), "pelaje", i)
		var at := _en(cos(a) * rng.randf_range(3.0, 9.6), sin(a) * rng.randf_range(3.0, 8.6))
		kit.add(root, _lana(mata, "lana_cruda"), at.x, at.y, rng.randf() * TAU, 0.12, "MataDeLana")
	marca("vellon_yak_1", "vellon_yak", "carga", "Juntar el vellón", -9.0, 2.4, "Tibio todavía. Se rascó hace un rato.")
	marca("vellon_yak_2", "vellon_yak", "carga", "Juntar el vellón", 4.0, 7.4, "Pesa como un perro dormido.")
	marca("vellon_yak_3", "vellon_yak", "carga", "Juntar el vellón", 8.6, -2.0, "Adentro hay un cencerro. Lleno de nieve, claro.")
	manada("alud_yaks", ["yak_cencerro"], 3, 0.0, 0.0, 6.0)
	manada("alud_ovillos", ["ovillo_agujas"], 2, -9.0, 9.0, 4.0)
	inscripcion("tabla", 6.4, 12.0, "Tabla del pastor", "Son cuarenta y uno. Si contás cuarenta y dos, no te apures en contar de nuevo.")
	recurso("hierba", -12.0, -3.0)
	cofre("comun", 5.4, -11.0, PI)
	zona_mision("corral_lana", "El Corral de Lana", 15.0)

func plaza_munecos() -> void:
	giro = 0.0
	# Uno por cada chico del pueblo de abajo. Los hicieron en ronda; ahora todos miran para la montaña.
	for i in 11:
		var a := TAU * i / 11.0
		var q := Vector2(cos(a) * (6.6 + 1.4 * (i % 3)), sin(a) * (6.0 + 1.2 * (i % 2)))
		muneco_nieve(q.x, q.y, 0.08 * (i % 5) - 0.16, rng.randf_range(0.7, 1.15), ["lana_roja", "lana_azul", "lana_mostaza", "pano_verde"][i % 4])
	pon("losa_redonda", 0.0, 0.0, 0.0, 1.2, -0.05)
	planta("tocon", 0.0, 0.0, 0.8)
	for q: Vector2 in [Vector2(-11, -5), Vector2(10, 7)]:
		ventisquero(q.x, q.y, 0.9, 6.0, 1.1)
	plantas(["pino_nevado_b", "roca_helada_a"], 7, 11.5, 13.0, 0.5, 0.9)
	manada("alud_munecos", ["muneco_alud"], 3, 2.0, -3.0, 6.0)
	manada("alud_liebres", ["liebre_sorda"], 3, -3.0, 6.0, 6.0)
	inscripcion("tabla", 1.8, 2.8, "Papel atado con lana", "El que se va a dormir le pone la bufanda al suyo, así no se queda solo mirando.")
	brillo(0, 0, 2.6, 0.8, 12.0)
	cofre("comun", -8.4, 7.4, 0.8)
	zona_mision("plaza_munecos", "La Plaza de los Muñecos", 13.0)

func la_cordada() -> void:
	giro = 0.0
	# Una pared con clavos viejos y las sogas puestas. Las sogas se mueven más que el viento.
	for q: Array in [[-7.0, -8.8, 0.2, 0.75], [0.4, -9.8, -0.1, 0.9], [8.0, -8.2, -0.3, 0.7]]:
		risco(q[0], q[1], q[2], q[3])
	for q: Array in [[Vector3(-6.0, 5.4, -5.6), Vector3(-3.0, 0.3, 1.0)], [Vector3(1.0, 6.2, -6.0), Vector3(2.4, 0.3, 2.6)], [Vector3(7.0, 5.0, -5.0), Vector3(6.6, 0.3, 3.0)], [Vector3(-6.0, 4.6, -5.6), Vector3(7.0, 4.4, -5.0)]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var at := _en(a.x, a.z)
		var pie := _en(b.x, b.z)
		b.y += kit.y(pie.x, pie.y) - kit.y(at.x, at.y) # la pared está en cuesta: la punta llega al piso de verdad
		var tramo := Node3D.new()
		var soga := kit.cylinder(0.06, 0.06, a.distance_to(b), "paja", Vector3.ZERO, 8)
		soga.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
		tramo.add_child(soga, true)
		kit.add(root, tramo, at.x, at.y, -giro, a.y, "SogaTendida")
	pon("tienda_lona", -8.4, 5.0, 0.8, 0.9)
	pon("caja", -5.6, 6.8, 0.3)
	pon("pico", -6.4, 4.0, 1.2)
	pon("cadena", 4.6, -3.8, 0.4)
	fogata(-4.4, 8.2)
	for q: Vector2 in [Vector2(9.6, 6.0), Vector2(-11.0, -2.0)]:
		ventisquero(q.x, q.y, 0.6, 6.0, 1.2)
	marca("clavo_cordada_1", "clavo_cordada", "herramientas", "Sacar el clavo viejo", -4.6, -3.0, "Sale con un quejido. La soga más cercana se afloja y baja la cabeza.")
	marca("clavo_cordada_2", "clavo_cordada", "herramientas", "Sacar el clavo viejo", 1.6, -4.0, "Tiene una N grabada. Y otra letra que alguien raspó.")
	marca("clavo_cordada_3", "clavo_cordada", "herramientas", "Sacar el clavo viejo", 7.0, -2.2, "El último. Arriba, muy arriba, algo se suelta y no cae.")
	manada("alud_sogas", ["soga_perdida"], 3, 1.0, 2.0, 6.0)
	manada("alud_cabras", ["cabra_cornisa"], 3, 9.0, -1.0, 5.0)
	inscripcion("lapida", -1.4, 6.6, "Cuatro nombres y un espacio", "El quinto está vivo. No le guarden el lugar.")
	recurso("mineral", -10.6, -6.0)
	cofre(premio(2), 10.0, 2.0, -1.4)
	zona_mision("la_cordada", "La Cordada", 14.0)

func dientes_hielo() -> void:
	giro = 0.0
	# Carámbanos caídos de punta, del alto de una casa. Suenan, y por eso nadie viene.
	for i in 13:
		var a := i * 2.4
		var r := 4.0 + 2.4 * sqrt(float(i))
		colmillo_hielo(cos(a) * r, sin(a) * r, rng.randf_range(2.6, 6.4), rng.randf_range(0.35, 0.75), rng.randf_range(0.0, 0.3), rng.randf() * TAU)
	pon("altar_hielo", 0.0, 0.0, 0.3, 0.6)
	plantas(["cristal_c", "roca_helada_b", "roca_helada_c"], 12, 10.0, 13.0, 0.4, 0.9)
	brillo(0, 0, 2.4, 1.4, 14.0, Color("8fd2ff"))
	manada("alud_erizos", ["erizo_carambano"], 3, 3.0, 3.0, 6.0)
	manada("alud_copos", ["copo_errante"], 2, -5.0, -4.0, 5.0)
	manada("alud_buhos", ["buho_nival"], 2, 6.0, -8.0, 5.0)
	recurso("esencia", -4.4, 9.0)
	recurso("mineral", 10.6, 4.0)
	cofre(premio(2), -10.0, 1.6, 1.4)
	zona_mision("dientes_hielo", "Los Dientes", 14.0)

func aliento_alud() -> void:
	giro = 0.0
	# La boca por donde respira la montaña. Sale aire tibio con olor a sopa: debajo hay cocinas.
	pon("boca_gruta", 0.0, -8.0, PI, 0.8)
	for q: Array in [[-9.4, -8.6, 0.4, 0.7], [9.6, -8.2, -0.5, 0.65]]:
		risco(q[0], q[1], q[2], q[3])
	casa_enterrada(-7.4, 6.4, 1.0, 5.0, 4.4, 0.4, 0.2)
	humo(0.0, -3.4, 0.8, 24, 2.2)
	humo(3.0, -1.0, 0.2, 10, 1.0)
	colmillo_hielo(-4.8, -2.4, 3.4, 0.4, 0.1, 0.6)
	colmillo_hielo(4.9, -2.2, 2.8, 0.36, 0.12, -0.8)
	pon("huesos", 3.8, 4.6, 1.0)
	pon("puerta_hoja", 6.6, 7.0, 0.6, 1.0, 0.1).rotation.x = -1.4
	planta("tocon", 1.4, 8.4)
	ventisquero(9.6, 2.0, 1.4, 6.0, 1.2)
	brillo(0, -7.0, 1.8, 1.4, 10.0, Color("ffcf90"))
	manada("alud_osos", ["oso_techo"], 1, 0.0, 3.0, 4.0)
	manada("alud_marmotas", ["marmota_vigia"], 3, 7.0, 6.0, 5.0)
	manada("alud_faroles", ["farol_errante"], 2, -8.0, 0.0, 5.0)
	inscripcion("tabla", 2.6, 6.2, "Cartel hecho con una tapa de olla", "Inspira: no entres. Espira: tampoco.")
	recurso("esencia", -11.0, -2.0)
	cofre("raro", 0.0, -9.6, 0.0)
	zona_mision("aliento_alud", "El Aliento", 14.0)

## Lo que vuela por la zona: grajos sobre la aldea y sobre la villa vieja.
static func fauna_alud(c: Vector3) -> Fauna:
	var f := Fauna.new()
	f.name = "Fauna"
	var at := func(wx: float, wz: float) -> Vector2: return Vector2(wx - c.x, wz - c.z)
	f.flocks = PackedVector2Array([at.call(334, -1606), at.call(440, -1634), at.call(348, -1722)])
	return f


# --- Archipiélago Celestial ---

## Tres islas sueltas en el aire; arriba espera un cofre bueno: hay que llegar volando.
func isla_flotante() -> void:
	var h := 0.0
	for i in 3:
		var d: int = [26, 16, 14][i]
		var q: Vector2 = [Vector2(0, 0), Vector2(-20, 9), Vector2(17, 15)][i]
		h = [24.0, 17.0, 31.0][i]
		var at := _en(q.x, q.y)
		var up := root.position.y + h - kit.y(at.x, at.y)
		pon("isla_roca_%d" % d, q.x, q.y, 0, 1.0, up)
		pon("isla_borde_%d" % d, q.x, q.y, 0, 1.0, up)
		var body := kit.solid(Vector3(d * 0.72, 2.4, d * 0.72))
		kit.add(root, body, at.x, at.y, -giro, up - 2.35, "Piso")
		var tapa := kit.cylinder(d * 0.5, d * 0.49, 0.5, "musgo")
		kit.add(root, tapa, at.x, at.y, 0.0, up - 0.45, "Pasto")
		planta("cerezo", q.x + d * 0.2, q.y - d * 0.18, 1.0, up)
		for k in 7:
			planta(["flor_a", "flor_b", "lavanda"][k % 3], q.x + rng.randf_range(-d, d) * 0.3, q.y + rng.randf_range(-d, d) * 0.3, 1.1, up)
	cofre("oculto", 0, 0, 0, 24.05)
	pon("espejo", 5.0, 4.0, 0.6)
	recurso("esencia", -4.0, 5.0)
	brillo(0, 0, 27.0, 3.0, 20.0)
	descubrir(13)

func jardin() -> void:
	plantas(["flor_a", "flor_b", "lavanda", "girasol"], 70, 2.6, 11.0, 0.9, 1.5)
	pon("fuente", 0, 0)
	planta("cerezo", -7.0, -4.0, 1.4)
	planta("cerezo", 7.0, -3.0, 1.3)
	planta("cerezo", 0.0, -9.0, 1.5)
	recurso("hierba", 4.0, 4.0)
	recurso("hierba", -4.4, 3.4)
	brillo(0, 0, 3.0, 2.0, 13.0)
	descubrir(11)

func arco_cielo() -> void:
	pon("arco_celeste", 0, 0)
	brillo(0, 0, 7.4, 3.6, 18.0)
	recurso("esencia", 0, 6.0)
	leer(5.0, 5.4)
	gente(3, 0, 9.0, 5.0)
	descubrir(12)

func espejos() -> void:
	ronda(["espejo"], 7, 7.0, 1.1, 0.2)
	pon("piso_circular", 0, 0, 0, 1.0, 0.02)
	brillo(0, 0, 3.0, 2.6, 13.0)
	cofre(premio(2), 0, 0)
	gente(4, 0, 2.0, 5.0, [], 0.25)
	descubrir(11)


# --- Tierras Calcinadas ---

func fumarola() -> void:
	pon("fumarola", 0, 0, 0, rng.randf_range(0.9, 1.6))
	humo(0, 0, 7.0, 40, 3.4)
	brillo(0, 0, 7.0, 4.0, 20.0)
	plantas(["roca_f", "roca_b"], 6, 6.0, 11.0, 0.7, 1.7)
	recurso("mineral", 5.6, 5.2)
	gente(2, 0, 9.0, 4.0)

func forja() -> void:
	pon("forja_magma", 0, 0)
	brillo(-5.2, 1.5, 3.0, 4.0, 14.0)
	pon("yunque", 3.0, 6.0, 0.6)
	recurso("mineral", 7.8, -4.0)
	cofre("raro", 0, -4.6, PI)
	gente(4, 0, 6.0, 5.0, [], 0.2)
	descubrir(13)

func lava() -> void:
	pon("charco_lava", 0, 0)
	brillo(0, 0, 2.2, 4.4, 17.0)
	humo(1.0, 0, 0.6, 24, 2.2)
	var at := _en(0, 0)
	var trap := Ardor.new()
	kit.add(root, trap, at.x, at.y, 0.0, 0.0, "Ardor")
	plantas(["roca_f"], 5, 6.4, 10.0, 0.8, 1.6)
	recurso("esencia", 7.4, 2.0)
	gente(2, 0, 9.0, 4.0)


# --- Reino Sumergido ---

func cupula() -> void:
	pon("cupula_rota", 0, 0)
	brillo(0, 0, 4.0, 3.2, 17.0)
	cofre("raro", 0, 0, 0, 1.6)
	gente(4, 0, 3.0, 5.0, [], 0.2)
	descubrir(15)

func columnata() -> void:
	for i in 6:
		for s: float in [-1.0, 1.0]:
			if rng.randf() < 0.86:
				pon("columna_coral", s * 4.6, -11.0 + i * 4.4, rng.randf() * TAU, rng.randf_range(0.9, 1.1))
	pon("columna_caida", 1.4, -3.0, 0.6)
	pon("estatua_guardian", 0, -13.0, PI)
	brillo(0, -6.0, 3.0, 2.0, 13.0)
	brillo(0, 6.0, 3.0, 2.0, 13.0)
	cofre("comun", 0, -10.6, PI)
	gente(3, 0, 2.0, 6.0)
	descubrir(15)

func naufragio() -> void:
	pon("navio", 0, 0, 0, 1.0, -0.3).rotation.z = 0.22
	pon("caja", 5.4, 2.0, 0.6)
	pon("barril", 6.0, 4.0)
	brillo(0, 2.0, 2.0, 2.0, 10.0)
	cofre(premio(2), 5.2, -3.4, -1.0)
	gente(4, 6.0, 5.0, 4.0)
	descubrir(13)

func ofrenda() -> void:
	pon("ofrenda_mar", 0, 0)
	brillo(0, 0, 2.2, 3.0, 11.0)
	recurso("esencia", 4.0, 3.0)
	leer(-3.8, 3.4)
	gente(2, 0, 7.0, 4.0)
	descubrir(10)


# --- Dimensión del Vacío ---

func fractura() -> void:
	pon("fractura_marco", 0, 0, 0, 1.6)
	plantas(["cristal_b"], 6, 3.4, 9.0, 0.8, 2.0)
	brillo(0, 0.6, 3.0, 4.0, 15.0)
	recurso("esencia", 3.6, 3.6)
	gente(4, 0, 5.0, 5.0, ["fractura_viva", "acechador_vacio"], 0.2)
	descubrir(11)

func obelisco() -> void:
	pon("obelisco_vacio", 0, 0, 0, rng.randf_range(0.9, 1.3))
	brillo(0, 3.4, 3.0, 3.0, 14.0, Color("ff2fb3"))
	leer(0, 4.6)
	recurso("esencia", 4.8, -1.0)
	gente(2, 0, 8.0, 4.0)
	descubrir(10)

func jaula() -> void:
	pon("jaula_vacio", 0, 0)
	brillo(0, 0, 4.4, 3.4, 13.0)
	cofre(premio(2), 0, 5.4)
	gente(3, 0, 8.0, 5.0)
	descubrir(11)

func mirada() -> void:
	pon("ojo_vacio", 0, 0, 0, rng.randf_range(0.85, 1.3))
	brillo(0, -4.0, 5.0, 2.6, 13.0, Color("ff2fb3"))
	pon("circulo_piedra", 0, -7.0)
	gente(3, 0, -7.0, 5.0, [], 0.2)
	descubrir(11)


# --- Jefes: cada uno en una arena abierta de su zona ---

func jefe() -> void:
	giro = 0.0
	var quien := String(JEFES[p.j])
	var r: float = p.r - 6.0
	match String(p.j):
		"desierto_cristal":
			for i in 5:
				var a := TAU * (i + 0.5) / 5.0
				pon("aguja_colosal", cos(a) * (r + 5.0), sin(a) * (r + 5.0), a, 0.9)
			pon("costillar", 0, -r + 3.0, PI * 0.5, 1.3)
		"cumbres_eternas":
			ronda(["altar_hielo"], 6, r + 2.0, 1.1)
			pon("campanario", 0, -r - 6.0, 0, 1.6)
		"pantano_almas":
			ronda(["arbol_ahorcado"], 7, r + 3.0, 1.35, 0.4)
			plantas(["hongo_gigante"], 10, r - 2.0, r + 6.0, 1.2, 2.6)
		"archipielago":
			ronda(["espejo"], 14, r, 1.5)
			pon("arco_celeste", 0, -r - 6.0, 0, 1.8)
		"calcinadas":
			ronda(["fumarola"], 6, r + 5.0, 1.5, 0.3)
			for i in 6:
				var a := TAU * i / 6.0
				humo(cos(a) * (r + 5.0), sin(a) * (r + 5.0), 8.0, 30, 3.2)
			pon("forja_magma", 0, -r + 2.0, 0, 1.6)
		"sumergido":
			ronda(["columna_coral"], 16, r, 1.3, 0.1, 0.0, 0.15)
			pon("cupula_rota", 0, -r - 8.0, 0, 1.5)
		"dimension_vacio":
			ronda(["obelisco_vacio"], 6, r + 2.0, 1.2)
			pon("ojo_vacio", 0, -r - 4.0, PI, 2.2)
		"gemelos":
			for s: float in [-1.0, 1.0]:
				pon("ojo_vacio", s * (r + 1.0), 0, s * PI * 0.5, 1.7)
				pon("jaula_vacio", s * 13.0, -r, 0, 1.2)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		pon("brasero", cos(a) * (r - 3.0), sin(a) * (r - 3.0))
		brillo(cos(a) * (r - 3.0), sin(a) * (r - 3.0), 1.8, 2.0, 10.0)
	var boss := kit.spawner(root, "jefe_" + String(p.j), x, z, [quien], 1, nivel.x, nivel.y, 0.0)
	boss.respawn = "day"
	boss.elite_chance = 0.0
	cofre("jefe", 0, -r + 7.0, PI)
	kit.trigger(root, uid(), x, z, Vector3(p.r * 2.0, 20, p.r * 2.0), nombre())

# La Posta del Eco. Las cartas que nadie contestó siguieron escribiéndose solas; cada lugar es una parada de ese correo.
## `piezas`: [medida, material, base, giro en z]. El frente (−Z) mira hacia `rumbo`; el pie va hundido para que la ladera no lo descubra.
## Con `fijo` las alturas se cuentan desde el centro del lugar y no desde el suelo de abajo: así calzan dos obras vecinas.
func _obra_eco(dx: float, dz: float, rumbo: float, piezas: Array, fijo := false) -> void:
	var obra := Node3D.new()
	for q: Array in piezas:
		var medida: Vector3 = q[0]
		if q.size() > 3:
			var torcida := _centrado(medida, q[1], q[3])
			torcida.position = q[2] + Vector3.UP * medida.y * 0.5
			obra.add_child(torcida, true)
		else: # lo chico no traba el paso
			obra.add_child(kit.block(medida, q[1], q[2]) if medida.length() > 1.5 else kit.box(medida, q[1], q[2]), true)
	var at := _en(dx, dz)
	kit.add(root, obra, at.x, at.y, rumbo - giro, -_cota(dx, dz) if fijo else 0.0, "ObraPostal")

## Hojas sueltas tiradas alrededor de un punto.
func _hojas_eco(dx: float, dz: float, radio: float, n: int) -> void:
	for i in n:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * radio
		var at := _en(dx + cos(a) * r, dz + sin(a) * r)
		kit.add(root, kit.box(Vector3(0.3, 0.02, 0.21), "tela"), at.x, at.y, rng.randf() * TAU, 0.02, "Hoja")

## Casillero de clasificar: un hueco por destinatario, y tabla para apoyar la saca.
func _casillero_eco(dx: float, dz: float, rumbo: float, columnas: int, filas: int) -> void:
	var ancho := columnas * 0.6
	var piezas := [[Vector3(ancho + 0.2, filas * 0.5 + 1.95, 0.08), "madera_tabla", Vector3(0, -1.0, 0.29)],
		[Vector3(ancho + 0.3, 0.1, 1.0), "madera_viga", Vector3(0, 0.8, -0.1)]]
	for i in columnas + 1:
		piezas.append([Vector3(0.06, filas * 0.5, 0.5), "madera_tabla", Vector3(i * 0.6 - ancho * 0.5, 0.9, 0)])
	for i in filas:
		piezas.append([Vector3(ancho + 0.06, 0.06, 0.52), "madera_tabla", Vector3(0, 1.34 + i * 0.5, 0)])
		for j in columnas:
			if rng.randf() < 0.75:
				piezas.append([Vector3(0.4, [0.08, 0.2, 0.32][rng.randi() % 3], 0.4), "tela", Vector3(j * 0.6 + 0.3 - ancho * 0.5, 0.9 + i * 0.5, -0.04)])
	for lado: float in [-1.0, 1.0]:
		piezas.append([Vector3(0.14, 1.8, 0.6), "madera_viga", Vector3(lado * ancho * 0.5, -1.0, -0.1)])
	_obra_eco(dx, dz, rumbo, piezas)

# Talleres de la posta. Frente abierto hacia el camino y dos bancos de oficio.
func _casa_postal(dx: float, dz: float, rumbo: float, oficio: String) -> void:
	var casa := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		casa.add_child(kit.block(Vector3(0.22, 4.0, 4.8), "madera_tabla", Vector3(lado*3, -0.8, 0)), true)
		casa.add_child(kit.block(Vector3(1.1, 1.7, 3.5), "madera_viga", Vector3(lado*2, -0.8, 0)), true)
		for i in 4:
			var pos := Vector3(lado*2, 0.9, i*0.8-1.2)
			match oficio:
				"archivo":
					for j in 3:
						casa.add_child(kit.box(Vector3(0.7, 0.1, 0.48), "tela", pos + Vector3.UP*j*0.14), true)
				"cera":
					casa.add_child(kit.box(Vector3(0.31, 0.36+i*0.15, 0.31), "bronce", pos), true)
				"relevo":
					casa.add_child(kit.box(Vector3(0.19, 1.5, 0.12), "cuero", pos), true)
	casa.add_child(kit.block(Vector3(6, 4.0, 0.21), "madera_tabla", Vector3(0, -0.8, 2.4)), true)
	casa.add_child(kit.gable(7, 5.8, 1.7, "paja", Vector3(0, 3.2, 0)), true)
	var at := _en(dx, dz)
	kit.add(root, casa, at.x, at.y, rumbo - giro, 0, oficio)
	_sin_pasto(dx, dz, 4)

func posta_eco() -> void:
	giro = 0.25
	_sin_pasto(0, 2, 11.0)
	pon("taberna", 0, -7, PI)
	_casa_postal(-13.5, -6, -PI * 0.5, "archivo")
	_casa_postal(13.5, -5, PI * 0.5, "cera")
	_casa_postal(12.5, 9, 0.95, "relevo")
	pon("establo", -10.5, 8, -0.92)
	pon("heno", -13.4, 12.2, 0.5)
	pon("pozo", -3.6, 13.4)
	# Alda reparte de pie, y el carro espera a medio cargar.
	_casillero_eco(6.8, 2.4, 1.24, 5, 4)
	pon("carro", 5.4, 13.2, 0.3)
	for q: Vector2 in [Vector2(3.6, 13.8), Vector2(4.2, 14.8), Vector2(7.8, 14.6)]:
		pon("costal", q.x, q.y, q.x * 1.3)
	# El brasero donde Beltrán quema las cartas viejas. Alrededor quedan las que no se animó.
	pon("brasero", -6.2, 2.6)
	brillo(-6.2, 2.6, 1.5, 2.0, 7.0, Color("ff9a4a"))
	humo(-6.2, 2.6, 1.3, 8, 0.6)
	_hojas_eco(-6.2, 2.6, 1.8, 9)
	pon("mesa", 0.4, 8.6)
	pon("libros", 0.7, 8.6, 0.4, 1.0, 0.86)
	farol(3.4, -0.4)
	farol(-3.6, 6.6)
	farol(9.6, 13.4)
	inscripcion("tabla", 2.0, 16.2, "Tarifa postal", "Una moneda por hoja. Dos por respuesta. Si la respuesta llega antes que la carta, avisale a Alda.")
	for q: Array in [["eco_alda1", 5.4, 1.9, 6.8, 2.4], ["eco_alda2", 2.4, 3.4, 0, 9], ["eco_alda3", 4.4, 11.8, 5.4, 13.2],
			["eco_beltran1", -5.0, 2.2, -6.2, 2.6], ["eco_beltran2", -2.4, 3.4, 2, -14], ["eco_beltran3", -3.4, 11.4, -3.6, 13.4],
			["eco_nereida1", -12.5, -6.0, -12.9, -4], ["eco_nereida2", -8.8, -3.2, 0, 6], ["eco_nereida3", -2.6, 5.0, 4, 0],
			["eco_cosme1", 12.5, -5.0, 12.9, -7], ["eco_cosme2", 8.6, -2.2, 15, -8], ["eco_cosme3", 9.6, -7.4, 0, 4],
			["eco_bruna1", 11.7, 8.4, 13.7, 7.4], ["eco_bruna2", -6.6, 5.0, -10, 8], ["eco_bruna3", -5.6, 12.4, 3, 9],
			["eco_mesa1", 0.4, 7.4, 0.4, 8.6], ["eco_mesa2", 0.4, 9.8, 0.4, 8.6], ["eco_mesa3", -1.2, 8.6, 0.4, 8.6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("alda", 5.4, 1.9)
	_vecino("beltran", -5.0, 2.2)
	_vecino("nereida", -12.5, -6.0)
	_vecino("cosme", 12.5, -5.0)
	_vecino("bruna", 11.7, 8.4)
	zona_mision("posta_eco", "La Posta del Eco", 18)

func carro_eco() -> void:
	giro = 0.6
	# Volcó de costado: la rueda salió para un lado, las yeguas para el otro.
	pon("carro", 0, -3, 1.1, 1.0, 0.72).rotate_object_local(Vector3.RIGHT, 1.45)
	pon("rueda", 5.4, -0.6, 0.4, 1.0, 0.12).rotate_object_local(Vector3.RIGHT, 1.5)
	pon("barril", 4.0, -4.2)
	pon("caja", -2.4, -5.0, 0.7)
	pon("caja", 2.6, -5.6, 0.2)
	for q: Vector2 in [Vector2(-1.9, -0.9), Vector2(2.9, -1.6), Vector2(-3.4, -2.8)]:
		pon("costal", q.x, q.y, q.x)
	_hojas_eco(0.5, 0, 6.5, 34)
	# El mojón donde se cruzaron, y el poste con las riendas que Bruna cortó.
	pon("menhir", -7.0, -6.4, 0.5, 0.8)
	_obra_eco(-6.2, 3.6, 0.8, [[Vector3(0.24, 2.6, 0.24), "madera_viga", Vector3(0, -1.0, 0)],
		[Vector3(0.09, 1.1, 0.05), "cuero", Vector3(0.18, 0.5, 0), 0.2], [Vector3(0.09, 0.7, 0.05), "cuero", Vector3(-0.17, 0.9, 0), -0.15],
		[Vector3(0.36, 0.1, 0.36), "hierro", Vector3(0, 1.45, 0)]])
	for lado: float in [-0.75, 0.75]: # los surcos de las ruedas, hasta donde se cortan
		for i in 5:
			_obra_eco(3.2 + i * 2.2, 5.0 + lado + i * 0.5, 0.0, [[Vector3(2.3, 0.24, 0.26), "barro", Vector3(0, -0.2, 0)]])
	planta("arbol_muerto_a", -10.6, 0.8, 0.9)
	plantas(["roca_a", "roca_d", "tocon"], 7, 10.0, 16.0, 0.5, 1.0)
	farol(3.4, 1.2)
	inscripcion("rotulo", -3.8, 1.2, "Rótulo de la saca", "Posta del Eco. Saca veintiuno. Contenido: lo que todavía no escribieron.")
	marca("carta_barro_1", "carta_barro_eco", "papeles", "Levantar las cartas del barro", 7.6, 3.2, "«Llego el lunes. Guardame un lugar en el carro.» La fecha es del lunes que viene.")
	marca("carta_barro_2", "carta_barro_eco", "papeles", "Levantar las cartas del barro", -7.8, -1.6, "Doce sobres para la misma casa. En esa casa no vive nadie desde el invierno.")
	marca("carta_barro_3", "carta_barro_eco", "papeles", "Levantar las cartas del barro", 5.2, -8.4, "Una mancha de mate, redonda, en la misma esquina que las otras dos.")
	marca("saca_eco", "saca_eco", "carga", "Abrir la saca", 0.8, -0.8, "Todas las cartas tienen el mismo sello: el de la posta. La cera sigue blanda.")
	manada("eco_perros", ["rastreador_lacre"], 3, -4.5, 7.5, 4.5)
	manada("eco_perros_loma", ["rastreador_lacre", "galgo_hilo"], 2, 9.0, -8.0, 3.0)
	zona_mision("carro_eco", "El Carro Volcado", 18)

func torre_eco() -> void:
	giro = -0.5
	_obra_eco(0.6, -5.0, 0.0, [[Vector3(9.4, 2.0, 8.2), "piedra_rustica", Vector3(0, -1.95, 0)]])
	pon("torre", 0, -5, 0.0, 1.0, 0.1)
	# La mesa donde el viejo copiaba para los que no sabían, y el banco de los que esperaban turno.
	pon("mesa", -5.6, 2.6, 0.9)
	pon("silla", -6.5, 1.6, 0.9 + PI)
	pon("libros", -5.6, 2.6, 0.2, 1.0, 0.86)
	pon("candelabro", -7.2, 3.6, 0.9, 0.8)
	_banco_ao(-2.8, 5.2, 3.0, 2.6)
	_vara_ao(6.8, 1.0, 5, 0.5, "tela", false)
	_vara_ao(9.6, 4.6, 4, 0.9, "tela", false)
	# Los troncos huecos de donde salieron caminando: adentro quedó el molde de alguien sentado a escribir.
	for q: Vector3 in [Vector3(1.6, 8.6, 0.3), Vector3(-9.4, -2.2, 1.7), Vector3(9.8, -4.8, -1.0)]:
		_obra_eco(q.x, q.y, q.z, [[Vector3(1.5, 3.2, 0.3), "corteza_muerta", Vector3(0, -0.9, 0.6)],
			[Vector3(0.3, 2.7, 1.2), "corteza_muerta", Vector3(-0.72, -0.9, 0.05)], [Vector3(0.3, 2.2, 1.0), "corteza_muerta", Vector3(0.72, -0.9, 0.1)],
			[Vector3(1.2, 1.3, 0.9), "madera_tabla", Vector3(0, -0.9, 0.05)], [Vector3(0.36, 0.36, 0.06), "bronce", Vector3(0, 1.5, 0.42)]])
	plantas(["tocon", "tronco_caido"], 5, 12.0, 16.5, 0.6, 1.0)
	_hojas_eco(-3, 5, 5.0, 16)
	farol(-3.4, -0.4)
	farol(4.6, 6.2)
	brillo(-5.6, 2.6, 1.8, 1.2, 5.0)
	inscripcion("tabla", 3.8, 1.6, "Libro de entregas", "Día primero, dos cartas. Día segundo, cuatro. Día décimo, se acabó el papel. Día undécimo, los árboles empezaron a andar.")
	marca("matriz_eco", "matriz_eco", "engranaje", "Retirar la matriz", 0.2, 0.6, "Bajo la tinta hay dos signos grabados con punta de compás. No parecen iniciales.")
	manada("eco_guardias", ["copista_hueco"], 3, 5.0, 10.0, 4.0)
	manada("eco_borradores", ["tintero_errante", "polilla_margen"], 3, -11.0, 5.0, 3.5)
	zona_mision("torre_eco", "La Torre del Copista", 18)

func archivo_eco() -> void:
	giro = 0.9
	# Dos naves enfrentadas: a la izquierda los que esperan, a la derecha los que ya partieron.
	_casa_postal(-8.0, -3.0, -PI * 0.5, "archivo")
	_casa_postal(8.0, -3.0, PI * 0.5, "archivo")
	for i in 3:
		_casillero_eco(-3.4, -8.5 + i * 3.7, PI * 0.5, 4, 4)
		_casillero_eco(3.4, -8.5 + i * 3.7, -PI * 0.5, 4, 4 - i)
	pon("escalera_mano", -2.6, -4.8, PI * 0.5)
	pon("estanteria", 0.6, -5.4, 0.5, 1.0, 0.24).rotate_object_local(Vector3.RIGHT, PI * 0.5)
	_hojas_eco(0.4, -4.5, 3.0, 22)
	# El gnomon: cuando la sombra cruza la raya, las cartas cambian de estante.
	pon("piso_circular", 0, 5.6, 0.0, 0.42)
	_obra_eco(0, 5.6, 0.4, [[Vector3(0.22, 3.6, 0.22), "bronce", Vector3(0, -0.8, 0), 0.18]])
	for q: Vector2 in [Vector2(-11.6, 1.6), Vector2(-12.4, 2.8), Vector2(-11.2, 3.2)]:
		pon("caja", q.x, q.y, q.y)
	farol(0, -11.4)
	farol(5.4, 5.2)
	brillo(-8, -3, 2.3, 1.2, 6)
	inscripcion("tabla", -3.2, 7.4, "Inventario", "Estante primero, los que esperan. Segundo, los que ya partieron. Al caer el sol hay que cambiar las cartas de estante.")
	marca("puntada_1", "puntada_eco", "lista", "Buscar la puntada", 0.4, -9.4, "Un legajo cosido con hilo rojo, dos vueltas y un nudo. La puntada de quien no quería leer más.")
	manada("eco_lechuza_actas", ["lechuza_actas"], 2, 0.5, 11.5, 3.5)
	manada("eco_escribano_ciego", ["escribano_ciego"], 2, -10.5, 7.5, 3.0)
	manada("eco_polilla_margen", ["polilla_margen", "escribano_ciego"], 4, 10.0, 6.0, 4.0)
	cofre(premio(3), -8.9, -3.0, -PI * 0.5)
	zona_mision("archivo_eco", "Archivo de las Ausencias", 17)

## Prensa de tornillo. `alto` es dónde queda la viga de arriba.
func _prensa_eco(dx: float, dz: float, rumbo: float, alto: float) -> void:
	var piezas := [[Vector3(3.8, 0.45, 0.6), "madera_viga", Vector3(0, alto - 0.45, 0)], [Vector3(0.26, alto - 1.2, 0.26), "hierro", Vector3(0, 1.6, 0)],
		[Vector3(2.5, 0.25, 1.7), "hierro", Vector3(0, 1.4, 0)], [Vector3(2.7, 2.0, 1.8), "piedra_rustica", Vector3(0, -1.0, 0)],
		[Vector3(1.9, 0.06, 1.3), "tela", Vector3(0, 1.0, -0.1)], [Vector3(2.4, 0.12, 0.12), "madera_viga", Vector3(0.5, alto - 0.9, -0.2)]]
	for lado: float in [-1.0, 1.0]:
		piezas.append([Vector3(0.36, alto + 0.6, 0.44), "madera_viga", Vector3(lado * 1.55, -1.0, 0)])
	_obra_eco(dx, dz, rumbo, piezas)

func prensa_eco() -> void:
	giro = -0.8
	# Las dos chicas repiten lo que imprime la grande, y cada una le cambia una letra.
	_prensa_eco(1.0, -7.5, PI, 5.6)
	_prensa_eco(-8.6, -4.4, -2.2, 3.8)
	_prensa_eco(9.6, -5.2, 2.3, 3.8)
	_vara_ao(-4.2, -1.8, 5, 0.7, "tela", false)
	_vara_ao(5.8, -1.2, 5, -0.6, "tela", false)
	# La mesa de corte: dos pilas parejas y la cuchilla trabada.
	_obra_eco(-6.8, 3.2, 1.2, [[Vector3(2.8, 1.9, 1.3), "madera_viga", Vector3(0, -1.0, 0)], [Vector3(0.8, 0.5, 0.9), "tela", Vector3(-0.8, 0.9, 0)],
		[Vector3(0.8, 0.5, 0.9), "tela", Vector3(0.8, 0.9, 0)], [Vector3(0.14, 1.4, 1.5), "hierro", Vector3(0, 0.95, 0), 0.3]])
	# Tipos de plomo caídos de la caja, del tamaño en que los oye el que duerme al lado.
	for q: Array in [[3.4, 3.6, 0.4, 0.9], [4.6, 4.4, 1.5, 0.7], [2.4, 5.2, 2.3, 0.6]]:
		_obra_eco(q[0], q[1], q[2], [[Vector3(q[3], q[3] + 0.3, q[3]), "hierro", Vector3(0, -0.3, 0)], [Vector3(q[3] * 0.6, 0.12, q[3] * 0.16), "bronce", Vector3(0, q[3], 0)],
			[Vector3(q[3] * 0.16, 0.12, q[3] * 0.7), "bronce", Vector3(0.05, q[3], 0)]])
	for q: Vector2 in [Vector2(4.6, -10.2), Vector2(5.5, -10.0), Vector2(5.0, -9.2)]:
		pon("barril", q.x, q.y)
	_hojas_eco(0, -2.5, 6.0, 30)
	farol(-2.4, -8.6)
	farol(8.6, 1.4)
	brillo(1, -7.5, 2.8, 1.6, 8)
	inscripcion("tabla", -2.6, 7.4, "Parte del aprendiz", "La cizalla corta dos hojas aunque le dé una. Guardé la segunda. Esta mañana tenía mi firma.")
	marca("puntada_2", "puntada_eco", "muestra", "Buscar la puntada", 1.0, -5.2, "El frasco de tinta tiene hilo rojo en el cuello. Dos vueltas y un nudo: alguien quiso cerrar también esto.")
	manada("eco_cizalla_andante", ["cizalla_andante"], 2, -10.5, 6.5, 3.0)
	manada("eco_tintero_errante", ["tintero_errante", "cizalla_andante"], 4, 3.5, 10.5, 3.5)
	manada("eco_mordaza_tipo", ["mordaza_tipo"], 2, 11.5, 4.5, 3.0)
	cofre(premio(3), -4.6, -9.8, -2.7)
	zona_mision("prensa_eco", "Imprenta de las Hojas", 17)

func apiario_eco() -> void:
	giro = 2.1
	# Ocho colmenas en ronda y la caja de sellar en el medio: todas las piqueras miran a la reina.
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var lejos := 6.4 + (i % 2) * 1.2
		var pisos := 2 + (i * 5) % 3
		var piezas := [[Vector3(1.9, 0.16, 1.7), "bronce", Vector3(0, 0.6 + pisos * 0.55, 0)], [Vector3(0.8, 0.12, 0.16), "hierro", Vector3(0, 0.66, -0.74)]]
		for lado: float in [-1.0, 1.0]:
			piezas.append([Vector3(0.16, 1.7, 1.2), "madera_viga", Vector3(lado * 0.6, -1.0, 0)])
		for j in pisos:
			piezas.append([Vector3(1.6 - j * 0.1, 0.55, 1.4 - j * 0.08), "madera_tabla", Vector3(0, 0.6 + j * 0.55, 0)])
			piezas.append([Vector3(0.14, 0.3 + j * 0.12, 0.08), "cera", Vector3(0.5 - j * 0.35, 0.62 + j * 0.55, -0.7 + j * 0.04)])
		_obra_eco(cos(a) * lejos, sin(a) * lejos, atan2(cos(a), sin(a)), piezas)
	var caja := [[Vector3(5.2, 1.2, 5.2), "piedra_rustica", Vector3(0, -1.15, 0)], [Vector3(5.2, 0.2, 1.4), "ladrillo_oscuro", Vector3(0, 2.5, 2.0)]]
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		caja.append([Vector3(0.24, 2.5, 0.24), "ladrillo_oscuro", Vector3(q.x * 2.35, 0, q.y * 2.35)])
		caja.append([Vector3(0.4, 0.5, 0.4), "cera", Vector3(q.x * 2.35, 0, q.y * 2.35)])
	_obra_eco(0, 0, 0.4, caja)
	# El rincón de Cosme: la olla de la cera, los dedales y el romero para que sepan volver.
	pon("banco_carpintero", -10.6, -6.8, -2.1)
	pon("olla", -9.0, -8.6)
	pon("velas", -10.6, -6.8, 0.0, 0.8, 0.86)
	humo(-9.0, -8.6, 1.2, 8, 0.5)
	plantas(["lavanda", "flor_b", "flor_a", "hierba_medicinal"], 60, 3.2, 15.0, 0.8, 1.3)
	farol(-7.6, -10.4)
	farol(3.4, 9.8)
	brillo(0, 0, 1.6, 2.2, 7.0, Color("ffb84a"))
	marca("reina_eco", "reina_eco", "nido", "Abrir la caja de sellar", 0, 0, "Una abeja con la corona de cera se posa en tu puño y parte hacia la posta.")
	marca("lacre_1", "colmena_lacrada_eco", "frascos", "Sacar el lacre de la piquera", 3.4, 5.0, "Atrás del lacre, un zumbido finito. Sale una, te mira y sale otra.")
	marca("lacre_2", "colmena_lacrada_eco", "frascos", "Sacar el lacre de la piquera", -5.0, 3.4, "En la cera hay un sello apretado con el pulgar. Dice «Devolver».")
	marca("lacre_3", "colmena_lacrada_eco", "frascos", "Sacar el lacre de la piquera", 1.0, -4.7, "Cae un dedal vacío, todavía pegajoso. Huele a brezo: el de esperar.")
	inscripcion("tabla", -7.0, 9.4, "Dedales de Cosme", "Romero para volver. Brezo para esperar. Si el dedal viene lleno de cera, abrí la caja antes de que anochezca.")
	manada("eco_avispon_cera", ["avispon_cera"], 4, 9.5, 9.0, 4.0)
	manada("eco_panalero", ["panalero"], 2, 1.5, -10.5, 3.0)
	manada("eco_babosa_miel", ["babosa_miel", "avispon_cera"], 3, -11.5, 1.5, 2.5)
	cofre(premio(3), 11.5, -4.0, 1.9)
	zona_mision("apiario_eco", "Colmenas del Lacre", 17)

func corral_eco() -> void:
	giro = 0.7
	# El redondel de las yeguas: por el hueco del fondo se fueron las dos, y una volvió con la brida.
	for i in 12:
		var a := TAU * i / 12.0
		if i in [3, 9]:
			continue
		var tramo := pon("cerca", cos(a) * 6.1, sin(a) * 6.1, -a - PI * 0.5)
		if i in [8, 10]:
			tramo.rotate_object_local(Vector3.RIGHT, 0.5 if i == 8 else -0.7)
	pon("cerca_puerta", 1.4, 6.8, 0.7)
	_obra_eco(0, -0.9, 0.3, [[Vector3(0.36, 3.4, 0.36), "madera_viga", Vector3(0, -1.0, 0)], [Vector3(0.5, 0.14, 0.5), "hierro", Vector3(0, 1.6, 0)],
		[Vector3(0.1, 1.1, 0.06), "cuero", Vector3(0.28, 0.6, -0.1), 0.25], [Vector3(0.7, 0.1, 0.06), "cuero", Vector3(0.1, 1.2, -0.21), -0.3]])
	# La percha de los timbres: dos para cambiar la yunta, el tercero para cortar y correr.
	var percha := [[Vector3(4.4, 0.24, 0.24), "madera_viga", Vector3(0, 3.0, 0)]]
	for lado: float in [-1.0, 1.0]:
		percha.append([Vector3(0.26, 4.2, 0.26), "madera_viga", Vector3(lado * 2.0, -1.2, 0)])
	for i in 3:
		percha.append([Vector3(0.05, 0.5, 0.05), "cuero", Vector3(i * 1.2 - 1.2, 2.5, 0)])
		percha.append([Vector3(0.5 + i * 0.1, 0.55, 0.5 + i * 0.1), "bronce", Vector3(i * 1.2 - 1.2, 1.95, 0)])
		percha.append([Vector3(0.16, 0.2, 0.16), "hierro", Vector3(i * 1.2 - 1.2, 1.8, 0)])
	_obra_eco(8.6, 3.4, 1.2, percha)
	pon("establo", -11.0, 1.6, -1.42)
	pon("heno", -7.6, 5.4, 0.3)
	pon("heno", -8.6, 6.4, 1.2)
	_obra_eco(3.4, -2.4, 0.9, [[Vector3(2.6, 1.6, 0.9), "madera_tabla", Vector3(0, -1.0, 0)], [Vector3(2.3, 0.05, 0.66), "cristal", Vector3(0, 0.58, 0)]])
	pon("rueda", -6.4, -5.0, 0.4, 1.1, 0.1).rotate_object_local(Vector3.RIGHT, -0.4)
	farol(-6.8, -1.8)
	farol(4.0, 8.4)
	marca("brida_eco", "brida_eco", "herramientas", "Soltar la brida", 0, 0.4, "El poste tiene marcas de dientes. A lo lejos relinchan dos yeguas.")
	inscripcion("tabla", -2.6, 9.6, "Postillones", "Si escuchás dos timbres, cambiá la yunta. Si escuchás tres, cortá las riendas y corré.")
	manada("eco_ciervo_timbres", ["ciervo_timbres"], 3, 10.5, -6.5, 4.0)
	manada("eco_liebre_plica", ["liebre_plica"], 4, 9.5, 10.0, 3.5)
	manada("eco_galgo_hilo", ["galgo_hilo", "liebre_plica"], 3, -3.0, -11.5, 3.0)
	cofre(premio(3), -7.6, -8.0, -2.4)
	zona_mision("corral_eco", "Corral de las Bridas", 17)

func duelo_eco() -> void:
	giro = -0.3
	# Tres filas en abanico alrededor de la que llora: las cartas se entierran mirando al que tendría que haberlas leído.
	pon("estatua_llorona", 0, -8.0, PI, 1.3)
	pon("losa_tumba", 0, -5.6)
	for fila in 3:
		var lejos := 6.0 + fila * 3.4
		for i in 3 + fila * 2:
			if fila == 2 and i in [2, 4] or fila == 0 and i == 1: # la del pozo abierto, la del brote y la de la puntada
				continue
			var a := lerpf(0.35, PI - 0.35, float(i) / (2 + fila * 2))
			pon("tumba_b" if (i + fila) % 3 == 0 else "tumba_a", cos(a) * lejos, -8.0 + sin(a) * lejos, atan2(cos(a), sin(a)))
			if (i + fila) % 2 == 0:
				pon("velas", cos(a) * (lejos - 1.5), -8.0 + sin(a) * (lejos - 1.5))
	# Una echó raíces, y el cartel pide que la dejen. La otra todavía espera carta.
	planta("arbol_joven", -3.6, 4.2, 0.55)
	_hojas_eco(-3.6, 4.2, 1.6, 14)
	_obra_eco(4.4, 3.6, 0.5, [[Vector3(2.0, 0.5, 0.5), "barro", Vector3(0, -0.2, -1.1)], [Vector3(2.0, 0.5, 0.5), "barro", Vector3(0, -0.2, 1.1)],
		[Vector3(0.5, 0.45, 1.8), "barro", Vector3(-1.0, -0.2, 0)], [Vector3(0.5, 0.45, 1.8), "barro", Vector3(1.0, -0.2, 0)],
		[Vector3(1.6, 0.16, 1.8), "ladrillo_oscuro", Vector3(0, -0.1, 0)], [Vector3(1.0, 0.12, 0.6), "tela", Vector3(0.1, 0.05, 0)],
		[Vector3(0.1, 1.9, 0.1), "madera_viga", Vector3(1.5, -0.2, -0.9), 0.25]])
	for lado: float in [-1.0, 1.0]:
		pon("urna", lado * 1.6, -7.2)
		pon("cerca", 9.0 + lado * 1.7, 8.2 - lado * 1.85, 0.83)
	pon("cerca_puerta", 9.0, 8.2, 0.83)
	brillo(0, -6.4, 1.4, 1.6, 7.0)
	farol(-6.6, 1.4)
	farol(7.2, 6.6)
	inscripcion("tabla", 8.4, 5.4, "Sin destinatario", "Acá descansa lo que no nos animamos a decir. Si una carta echa raíces, dejala.")
	marca("puntada_3", "puntada_eco", "lapida", "Buscar la puntada", 0, -2.0, "En la piedra no hay nombre: hay dos vueltas de hilo rojo y un nudo, talladas. Las hicieron manos chicas.")
	manada("eco_corneja_luto", ["corneja_luto"], 3, -9.5, 7.5, 4.0)
	manada("eco_velon_duelo", ["velon_duelo"], 2, 9.5, -8.5, 3.0)
	manada("eco_sepulturero_sobres", ["sepulturero_sobres", "velon_duelo"], 3, 1.0, 11.5, 3.0)
	cofre(premio(3), -4.4, -10.8, -2.75)
	zona_mision("duelo_eco", "Camposanto de Cartas", 17)

func relevo_eco() -> void:
	giro = 1.4
	# El pórtico entero es un silbato: el viento entra por el caño de arriba y sale por los dos de bronce.
	var portico := [[Vector3(11.0, 0.7, 1.5), "madera_viga", Vector3(0, 5.4, 0)], [Vector3(6.4, 0.9, 0.9), "bronce", Vector3(0, 6.1, 0)],
		[Vector3(1.2, 0.5, 0.95), "hierro", Vector3(1.6, 6.75, 0)]]
	for lado: float in [-1.0, 1.0]:
		portico.append([Vector3(1.2, 7.0, 1.2), "piedra_rustica", Vector3(lado * 4.2, -1.6, 0)])
		portico.append([Vector3(1.7, 1.9, 1.7), "piedra_rustica", Vector3(lado * 4.2, -1.4, 0)])
		portico.append([Vector3(0.5, 1.9, 0.5), "bronce", Vector3(lado * 2.2, 3.5, 0)])
		portico.append([Vector3(0.66, 0.2, 0.66), "bronce", Vector3(lado * 2.2, 3.4, 0)])
	_obra_eco(0, -5.0, 0.0, portico)
	# Buzón de paso, alto como una persona. La portezuela quedó entornada.
	_obra_eco(-7.4, -1.4, -0.9, [[Vector3(1.7, 3.2, 1.3), "ladrillo_oscuro", Vector3(0, -1.0, 0)], [Vector3(2.0, 0.3, 1.6), "hierro", Vector3(0, 2.2, 0)],
		[Vector3(1.1, 0.12, 0.1), "hierro", Vector3(0, 1.7, -0.65)], [Vector3(0.1, 1.0, 0.7), "bronce", Vector3(0.62, 0.3, -0.95)],
		[Vector3(0.9, 0.5, 0.3), "tela", Vector3(0, 0.3, -0.6)]])
	_hojas_eco(-6.4, -0.2, 1.6, 10)
	# El mojón, gastado en redondo por la rueda que no encuentra el carro.
	pon("menhir", 7.0, 2.4, 0.3, 0.9)
	for i in 14:
		var a := TAU * i / 14.0
		_obra_eco(7.0 + cos(a) * 2.8, 2.4 + sin(a) * 2.8, -a - PI * 0.5, [[Vector3(1.3, 0.22, 0.24), "barro", Vector3(0, -0.17, 0)]])
	pon("carro", 9.2, -7.6, 0.6).rotate_object_local(Vector3.BACK, -0.16)
	pon("lena", 7.4, -9.8, 0.3)
	_banco_ao(-3.6, 1.6, 2.6, -0.4)
	farol(-3.0, -3.2)
	farol(5.8, -3.4)
	farol(-9.4, 1.2)
	inscripcion("tabla", 3.0, 1.4, "Turno de noche", "Tres golpes cortos y una pausa. Si el grillo contesta desde adentro del buzón, no abras la portezuela.")
	marca("silbato_eco", "silbato_eco", "alarma", "Colgar la brida y llamar", 0, -2.2, "Un golpe largo y dos cortos. Desde el bajo contestan dos relinchos, y ninguno tiene timbre.")
	marca("puntada_4", "puntada_eco", "inscripcion", "Buscar la puntada", -1.6, -9.6, "Los nombres de los que partieron, y al pie dos vueltas y un nudo. Acá se despidieron de la escuela.")
	manada("eco_rueda_relevo", ["rueda_relevo"], 2, 9.5, 9.0, 4.0)
	manada("eco_caracol_buzon", ["caracol_buzon", "grillo_clave"], 2, -11.0, -6.5, 3.0)
	manada("eco_grillo_clave", ["grillo_clave"], 3, -5.5, 10.5, 3.5)
	cofre(premio(3), 12.4, -4.6, 1.93)
	zona_mision("relevo_eco", "Pórtico del Silbato", 17)

func tribunal_eco() -> void:
	giro = -1.1
	# Media rueda de pilares con el dintel siempre a la misma altura, aunque la loma se caiga: es lo único derecho del juicio.
	for i in 8:
		var a := lerpf(-PI + 0.25, -0.25, i / 7.0)
		_obra_eco(cos(a) * 10.5, 1.0 + sin(a) * 10.5, atan2(cos(a), sin(a)), [[Vector3(0.9, 8.2, 0.9), "piedra_rustica", Vector3(0, -3.0, 0)],
			[Vector3(1.4, 0.4, 1.4), "piedra_tallada", Vector3(0, 4.9, 0)]], true)
		if i < 7:
			var m := a + (PI - 0.5) / 14.0
			_obra_eco(cos(m) * 10.25, 1.0 + sin(m) * 10.25, atan2(cos(m), sin(m)), [[Vector3(4.9, 0.7, 1.1), "piedra_tallada", Vector3(0, 5.3, 0)]], true)
	# El estrado: tres gradas, el escritorio y el padrón abierto. Atrás, el trono donde nadie vio sentarse a nadie.
	_obra_eco(0, -5.0, PI, [[Vector3(9.0, 1.6, 6.0), "piedra_rustica", Vector3(0, -1.3, 0)], [Vector3(7.6, 0.3, 4.8), "piedra_tallada", Vector3(0, 0.3, 0.4)],
		[Vector3(4.6, 1.1, 1.2), "madera_viga", Vector3(0, 0.6, -0.8)], [Vector3(5.0, 0.12, 1.5), "madera_tabla", Vector3(0, 1.7, -0.8)],
		[Vector3(0.95, 0.14, 1.1), "tela", Vector3(-0.5, 1.84, -0.8), 0.1], [Vector3(0.95, 0.14, 1.1), "tela", Vector3(0.5, 1.84, -0.8), -0.1],
		[Vector3(2.2, 0.06, 1.3), "cuero", Vector3(0, 1.8, -0.8)]])
	pon("trono", 0, -7.0, PI, 0.9, 0.6)
	# La balanza pesa la carta contra la firma, y siempre gana la firma.
	_obra_eco(6.6, -0.6, 0.7, [[Vector3(0.3, 4.4, 0.3), "bronce", Vector3(0, -1.0, 0)], [Vector3(3.2, 0.16, 0.16), "bronce", Vector3(0, 3.2, 0), -0.22],
		[Vector3(0.05, 1.3, 0.05), "hierro", Vector3(-1.5, 2.3, 0)], [Vector3(0.05, 1.3, 0.05), "hierro", Vector3(1.5, 1.65, 0)],
		[Vector3(0.95, 0.1, 0.95), "bronce", Vector3(-1.5, 2.2, 0)], [Vector3(0.95, 0.1, 0.95), "bronce", Vector3(1.5, 1.55, 0)],
		[Vector3(0.5, 0.05, 0.36), "tela", Vector3(-1.5, 2.3, 0)], [Vector3(0.3, 0.5, 0.3), "hierro", Vector3(1.5, 1.65, 0)]])
	for fila in 3: # los que vinieron a reclamar una respuesta
		for lado: float in [-1.0, 1.0]:
			_banco_ao(lado * (2.6 + fila * 0.3), 2.4 + fila * 2.0, 2.8, lado * 0.3 + PI)
	pon("candelabro", -5.4, -2.4, PI)
	pon("candelabro", 5.4, -2.4, PI)
	brillo(0, -4.4, 3.4, 2.2, 10.0)
	farol(-6.4, 2.6)
	farol(6.8, 7.4)
	marca("padron_eco", "padron_eco", "pluma", "Cerrar el padrón", 0, -1.3, "Al pasar la aguja, la última firma se borra. Queda el olor de dos cuadernos recién abiertos.")
	inscripcion("tabla", -8.0, 5.6, "Edicto final", "Toda carta sin respuesta genera otra carta. Para anular la deuda hay que coser el último folio al primero.")
	manada("eco_notario_final", ["notario_final", "sello_real"], 2, 0, 11.5, 3.0)
	manada("eco_sello_real", ["sello_real"], 2, 11.5, 3.0, 2.5)
	manada("eco_corte", ["escribano_ciego", "mordaza_tipo", "sello_real"], 3, -11.5, 0.5, 2.5)
	cofre(premio(3), 3.9, -9.0, 2.73)
	zona_mision("tribunal_eco", "Tribunal del Porte", 17)

# El Astillero Inverso. Las cuadernas se abren hacia abajo y el lastre
# queda sobre la cabeza, igual que la nave que intentan recuperar.
func _madero_ai(dx: float, dz: float, h: float, size: Vector3, material: String, balanceo := 0.0) -> void:
	var at := _en(dx, dz)
	kit.add(root, _centrado(size, material, balanceo), at.x, at.y, -giro, h, "Astillero")

func _cuaderna_ai(dx: float, dz: float, ancho: float, alto: float) -> void:
	for lado: float in [-1.0, 1.0]:
		_madero_ai(dx+lado*ancho, dz, alto*0.46, Vector3(0.38, alto*1.14, 0.48), "madera_viga", lado*0.26)
		_madero_ai(dx+lado*(ancho+0.22), dz, 0.55, Vector3(1.2, 1.1, 1.1), "hierro")
	_madero_ai(dx, dz, alto, Vector3(ancho*2, 0.38, 0.52), "bronce")

func _camarote_ai(dx: float, dz: float, ang: float) -> void:
	var cab := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		cab.add_child(kit.block(Vector3(0.26, 3.8, 4), "madera_tabla", Vector3(lado*2.4, -0.6, 0)), true)
		var ala := _centrado(Vector3(3.2, 0.28, 5.1), "hierro", -lado*0.42)
		ala.position = Vector3(lado*1.35, 3.82, 0)
		cab.add_child(ala, true)
		cab.add_child(kit.block(Vector3(1.5, 0.45, 2), "madera_viga", Vector3(lado*1.54, 0, 0.8)), true)
	cab.add_child(kit.block(Vector3(5, 3.8, 0.32), "madera_tabla", Vector3(0, -0.6, 2)), true)
	cab.add_child(kit.block(Vector3(0.5, 0.56, 6), "bronce", Vector3(0, 4.2, 0)), true)
	var at := _en(dx, dz)
	kit.add(root, cab, at.x, at.y, ang - giro, 0, "Camarote")
	_sin_pasto(dx, dz, 4)

## Casco boca abajo: cuadernas [dz, ancho, alto] cosidas arriba por la quilla y forradas a los costados. Solo con giro 0.
func _casco_ai(dx: float, costillas: Array, forro: Array) -> void:
	for c: Array in costillas:
		_cuaderna_ai(dx, c[0], c[1], c[2])
	for i in costillas.size() - 1:
		var a: Array = costillas[i]
		var b: Array = costillas[i + 1]
		var ya := _cota(dx, a[0])
		var yb := _cota(dx, b[0])
		_viga_cf(Vector3(dx, ya+a[2]+0.4, a[0]), Vector3(dx, yb+b[2]+0.4, b[0]), 0.62, "madera_viga", false)
		for t: float in forro:
			for lado: float in [-1.0, 1.0]:
				var tabla: Array = []
				for c: Array in [a, b]:
					tabla.append(Vector3(dx+lado*(c[1]+c[2]*(0.12-0.27*t)+0.25), _cota(dx+lado*c[1], c[0])+c[2]*t, c[0]))
				_viga_cf(tabla[0], tabla[1], 0.2, "madera_tabla", false)

## Ancla que tira para arriba: la cadena sale del suelo y las uñas quedan en el cielo.
func _ancla_ai(dx: float, dz: float, h: float) -> void:
	var a := Node3D.new()
	a.add_child(kit.cylinder(0.45, 0.3, 0.9, "piedra_partida", Vector3(0, -0.4, 0)), true)
	a.add_child(kit.block(Vector3(0.13, h, 0.13), "bronce", Vector3(0, 0.1, 0)), true)
	a.add_child(kit.block(Vector3(0.34, 2.8, 0.34), "hierro", Vector3(0, h, 0)), true)
	a.add_child(kit.box(Vector3(2.0, 0.22, 0.22), "madera_viga", Vector3(0, h+0.45, 0)), true)
	for lado: float in [-1.0, 1.0]:
		var brazo := _centrado(Vector3(1.5, 0.3, 0.3), "hierro", -lado*0.57)
		brazo.position = Vector3(lado*0.6, h+2.35, 0)
		a.add_child(brazo, true)
		var punta := _centrado(Vector3(0.62, 0.62, 0.16), "hierro", 0.78)
		punta.position = Vector3(lado*1.22, h+1.95, 0)
		a.add_child(punta, true)
	var at := _en(dx, dz)
	kit.add(root, a, at.x, at.y, h*1.7 - giro, 0, "AnclaAlCielo")

## Nave enterrada de pie, con la quilla de columna y las costillas abiertas hacia `ang`.
func _nave_parada_ai(dx: float, dz: float, ang: float, alto: float) -> void:
	var nave := Node3D.new()
	nave.add_child(kit.block(Vector3(0.6, alto+0.8, 0.5), "madera_viga", Vector3(0, -0.8, 0)), true)
	for i in 6:
		var t := (i+1)/7.0
		var w := alto*0.34*sin(t*PI)
		for lado: float in [-1.0, 1.0]:
			var costilla := Node3D.new()
			costilla.position.y = alto*t
			costilla.rotation.y = lado*(0.5+0.06*i)
			costilla.add_child(kit.block(Vector3(w, 0.26, 0.34), "hueso", Vector3(lado*w*0.5, 0, 0)), true)
			nave.add_child(costilla, true)
	var at := _en(dx, dz)
	kit.add(root, nave, at.x, at.y, ang+PI-giro, 0, "NaveDePie")
	_sin_pasto(dx, dz, 2)

## Vela tendida entre dos palos, con la panza para el lado que mira `ang`.
func _vela_ai(dx: float, dz: float, ang: float, ancho: float, alto: float) -> void:
	var v := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		v.add_child(kit.cylinder(0.22, 0.13, alto+2.0, "madera_viga", Vector3(lado*ancho*0.5, -0.9, 0)), true)
		v.add_child(kit.solid(Vector3(0.4, alto, 0.4), Vector3(lado*ancho*0.5, 0, 0)), true)
	v.add_child(kit.box(Vector3(ancho+1.0, 0.2, 0.24), "bronce", Vector3(0, alto, 0)), true)
	for i in 5:
		var panza: float = [0.05, 0.4, 0.55, 0.4, 0.05][i]
		v.add_child(kit.box(Vector3(ancho*0.215, alto-1.9, 0.07), "tela", Vector3((i-2)*ancho*0.19, 1.8, panza)), true)
		v.add_child(kit.box(Vector3(0.05, 0.05, panza+0.1), "paja", Vector3((i-2)*ancho*0.19, alto-0.12, panza*0.5)), true)
	var at := _en(dx, dz)
	kit.add(root, v, at.x, at.y, ang-giro, 0, "Vela")

## Rueda de timón colgada de `techo` por una cadena.
func _timon_ai(dx: float, dz: float, h: float, techo: float) -> void:
	var rueda := Node3D.new()
	rueda.add_child(kit.box(Vector3(0.1, techo-h, 0.1), "bronce"), true)
	for i in 8:
		var ang := i*PI/4
		if i < 4:
			rueda.add_child(_centrado(Vector3(3.0, 0.12, 0.12), "madera_viga", ang), true)
		var arco := _centrado(Vector3(0.92, 0.2, 0.18), "bronce", ang+PI*0.5)
		arco.position = Vector3(cos(ang), sin(ang), 0)*1.1
		rueda.add_child(arco, true)
	var at := _en(dx, dz)
	kit.add(root, rueda, at.x, at.y, -giro, h, "TimonColgado")

func ai_grada() -> void:
	giro = 0.0
	# La rampa de botadura trepa la ladera: el barco sale de la playa y apunta al cielo.
	_casco_ai(-5, [[12, 2.6, 3.8], [8, 3.2, 4.6], [4, 3.8, 5.2], [0, 3.4, 5.4], [-4, 2.8, 5]], [0.6])
	var proa := _cota(-5, -4) + 5.4
	_viga_cf(Vector3(-5, proa, -4), Vector3(-5, proa+6.4, -6.6), 0.66)
	planta("arbol_muerto_a", -5, -6.6, 0.45, proa+6.1-_cota(-5, -6.6))
	brillo(-5, -9, 5, 2.6, 13, Color("75eeff"))
	pon("banco_carpintero", -12.4, 9.4, 0.7)
	pon("lena", -14, 5.6, 1.2)
	pon("herramientas", -10.6, 12.6, 0.3)
	pon("escalera_mano", -1.4, 6.4, -1.2, 1.0, -0.3)
	farol(-10, 14)
	farol(1.5, -12)
	inscripcion("bitacora", -1.4, 14, "Grada del Revés", "La quilla quiere volver al cielo. No usen sogas, que ya se llevó dos aprendices.")
	marca("astilla_ai_1", "astilla_ai", "muestra", "Levantá una astilla de la quilla", -6, 14.2, "La astilla se te pega al guante por arriba. La veta late como un pulso.")
	marca("astilla_ai_2", "astilla_ai", "muestra", "Levantá una astilla del codaste", -2.4, 10.4, "La soltás y sube. La atajás antes de perderla en el cielo.")
	marca("astilla_ai_3", "astilla_ai", "carga", "Revisá el cajón de recortes", -10.4, 6.6, "En el fondo del cajón no quedó nada. Los recortes están todos pegados a la tapa.")
	marca("astilla_ai_4", "astilla_ai", "pluma", "Levantá una astilla de la punta", -7.6, -13.6, "Esta tiene un brote verde. Apunta para arriba y vos también, un poco.")
	manada("ai_teredo_lunar", ["teredo_lunar"], 4, -10, 9, 6)
	manada("ai_proa_huerfana", ["proa_huerfana"], 2, -2, -14, 4)
	manada("ai_sierra_sorda", ["sierra_sorda"], 3, 9, -13, 4)
	cofre(premio(2), 4, -15.6, 0.5)
	zona_mision("ai_grada", "Grada del Revés", 17)

func ai_anclaje() -> void:
	giro = 0.0
	# El pozo quedó en el bajo; las anclas cuelgan hacia el cielo desde la meseta.
	for lado in [-1, 1]:
		_madero_ai(lado*4.4, 8, 3.7, Vector3(0.55, 8.4, 0.55), "hierro")
		_madero_ai(lado*2, 8, 5, Vector3(0.13, 5.2, 0.13), "bronce")
		_madero_ai(lado*2, 8, 2.9, Vector3(1.45, 1.4, 1.45), "hierro")
	_madero_ai(0, 8, 7.5, Vector3(10, 0.6, 0.72), "madera_viga")
	pon("circulo_piedra", 0, 8)
	for q: Vector3 in [Vector3(-12, -7, 5), Vector3(-8, -14, 8), Vector3(9, -9, 6.5), Vector3(3, -13, 4), Vector3(-11, 3, 7), Vector3(12, 4, 9)]:
		_ancla_ai(q.x, q.y, q.z)
	pon("malacate", -5, 12, 0.8)
	pon("barril", 5.2, 11.6)
	farol(-6.5, 5)
	farol(6, -7)
	brillo(0, 8, 2.5, 2.4, 10)
	inscripcion("libro", -14, -2.6, "Pozo de las Anclas", "Al embarcar, escribí tu nombre. Al bajar, tachalo. No te equivoques de renglón.")
	marca("lingote_ai_1", "lingote_ai", "carga", "Leé el lingote de la meseta", -10.4, -8.4, "'Anselmo, nueve sacos.' Lo levantás con un dedo.")
	marca("lingote_ai_2", "lingote_ai", "lapida", "Leé el lingote de la cadena corta", 4.4, -11.6, "'Ofelia, seis sacos y un canario.' Pesa lo que el canario.")
	marca("lingote_ai_3", "lingote_ai", "carga", "Leé el lingote del borde", 10.4, 4.6, "Sin nombre. Alguien lo raspó con apuro. Este sí que pesa.")
	marca("accion_ai_lastre", "accion_ai_lastre", "torno", "Dale vuelta a la pesa del pozo", 0, 8, "Aparece el nombre de Sila. La balanza marca cero.")
	manada("ai_grillete_gemelo", ["grillete_gemelo"], 4, -6, 9, 6)
	manada("ai_cabrestante_viudo", ["cabrestante_viudo"], 2, 5, 13, 4)
	manada("ai_ancla_hambre", ["ancla_hambre", "grillete_gemelo"], 2, 7, -12, 4)
	cofre(premio(2), -13.4, -10, 1.2)
	zona_mision("ai_anclaje", "Pozo de las Anclas", 17)

func ai_puente() -> void:
	giro = -0.5
	# La cubierta está arriba: el que navega camina por el techo.
	for x_: float in [-5.4, 5.4]:
		for z_: float in [-6.0, 0.0, 6.0]:
			_madero_ai(x_, z_, 2.5, Vector3(0.46, 5.8, 0.46), "madera_viga")
		_madero_ai(x_, 0, 4.4, Vector3(0.14, 0.14, 13), "bronce")
	for i in 7:
		_madero_ai((i-3)*1.74, 0, 5.4+0.12*absf(i-3), Vector3(1.6, 0.22, 14.2), "madera_tabla", (i-3)*0.05)
	_cuaderna_ai(0, -8, 6, 6.4)
	_timon_ai(0, 3.4, 3.6, 5.4)
	_madero_ai(0, -3.6, 0.57, Vector3(5, 1.14, 1.5), "madera_viga")
	_madero_ai(0, -3.6, 1.22, Vector3(1, 0.15, 0.84), "tela")
	_camarote_ai(11, -6, atan2(11, -6))
	pon("ojo_vacio", 0, -13, 0, 1.4)
	pon("telescopio", 3.6, 7.6, 2.6)
	pon("mastil", -9, 8, 0.4)
	farol(-6.4, 7.4)
	farol(7.4, -3)
	brillo(0, 0, 3.2, 2.6, 11)
	inscripcion("tabla", -3.4, 9.6, "Puente sin Capitán", "Queda prohibido navegar con dos capitanes. También queda prohibido navegar sin ninguno.")
	marca("accion_ai_rol", "accion_ai_rol", "lista", "Volvé a inscribir a Sila en el rol", 0, -1.6, "La tinta entra en la veta. Una lluvia de clavos golpea la cubierta.")
	manada("ai_vigia_inverso", ["vigia_inverso"], 3, 4, 12, 5)
	manada("ai_almirante_hueco", ["almirante_hueco"], 2, 0, -9, 4)
	manada("ai_timon_suelto", ["timon_suelto"], 3, -12, -3, 5)
	cofre(premio(2), 11.6, -6.3, -1.07)
	zona_mision("ai_puente", "Puente sin Capitán", 17)

func ai_rosa() -> void:
	giro = 0.0
	# Ocho mojones, uno por viento. Tres se partieron con el mundo; el norte quedó alto y ladeado.
	for i in 8:
		var ang := i*PI/4
		var alto: float = [0.9, 1.5, 0.4, 1.5, 0.9, 0.4, 3.4, 0.4][i]
		_madero_ai(8+cos(ang)*5, 4+sin(ang)*5, alto*0.4, Vector3(0.5, alto*1.2, 0.5), "bronce", 0.2 if i == 6 else 0.0)
	pon("circulo_piedra", 8, 4)
	_madero_ai(8, 4, 3.5, Vector3(6, 0.22, 0.3), "hierro", 0.2)
	_madero_ai(5.2, 4, 1.3, Vector3(0.26, 3.4, 0.26), "madera_viga")
	_madero_ai(10.8, 4, 1.85, Vector3(0.26, 4.4, 0.26), "madera_viga")
	_camarote_ai(-5, -12, atan2(-5, -12))
	planta("arbol_joven", -12, -5, 1.1)
	planta("arbol_joven", -12, -11, 1.0)
	for q: Array in [["barril", -2.2, -9.2, 0.2], ["costal", -1.4, -10.4, 1.0], ["mesa", -6.2, -12.4, 0.4], ["cerca", -14.4, -5, 0.0], ["cerca", -14.4, -11, 0.0]]:
		pon(q[0], q[1], q[2], q[3])
	farol(-8.6, -8)
	farol(3, 9)
	brillo(8, 4, 2.0, 2.2, 10)
	inscripcion("bitacora", -9.4, -5.4, "Casa de los Rumbos", "Las peras maduran al oeste. El norte no es asunto nuestro.")
	marca("accion_ai_rumbo", "accion_ai_rumbo", "lente", "Alineá la rosa con la muesca", 8, 4, "Del eje sale olor a pera recién cortada.")
	manada("ai_aguja_boreal", ["aguja_boreal"], 3, 10, -7, 5)
	manada("ai_rosa_hendida", ["rosa_hendida"], 3, -13, 0, 4)
	cofre(premio(2), 14, 9, -2.0)
	zona_mision("ai_rosa", "Casa de los Rumbos", 17)

func ai_astillero() -> void:
	giro = 0.0
	# Trabajan abajo del casco dado vuelta: es la nave y es el techo del taller.
	_sin_pasto(0, -1, 9)
	_casco_ai(0, [[-9, 3.6, 6], [-5, 4.6, 6.8], [-1, 5, 7.1], [3, 4.6, 6.8], [7, 3.6, 6]], [0.55, 0.82])
	_madero_ai(0, -1, 4.9, Vector3(0.18, 4.2, 0.18), "hierro")
	_madero_ai(0, -1, 2.9, Vector3(2, 0.32, 0.55), "bronce")
	brillo(0, -1, 3.8, 3.0, 13.0, Color("75eeff"))
	pon("barca", -17, -7, 0.5, 4.0, 28).rotation.z = PI
	var amarra := _cota(-17, -7)
	_viga_cf(Vector3(-17, amarra-0.6, -7), Vector3(-17, amarra+27, -7), 0.16, "bronce", false)
	for q: Vector2 in [Vector2(-1.4, -18), Vector2(14.5, -9), Vector2(17, 3.4), Vector2(13, 14.5), Vector2(-3.6, 18.6)]:
		_camarote_ai(q.x, q.y, atan2(q.x, q.y))
	for q: Vector3 in [Vector3(-15, 1, 6), Vector3(-13, 10, 8), Vector3(-17, -13, 5)]:
		_ancla_ai(q.x, q.y, q.z)
	# Cada oficio con lo suyo.
	for q: Array in [["banco_carpintero", 2.8, -3.2, PI*0.5], ["lena", 2.4, -7.0, 0.3], ["herramientas", 1.2, -5.2, 0.8],
		["forja", 11.4, 0.4, -1.2], ["yunque", 9.2, 2.6, 0.4], ["costal", 8.2, 5.6, 0.2], ["costal", 9.0, 6.4, 1.1],
		["mesa", -5.0, -13.0, 0.1], ["estanteria", -6.8, -14.6, 0.5], ["libros", -4.6, -14.6, 0.6],
		["telescopio", 9.2, 13.6, 0.7], ["barril", 4.0, 11.6, 0.0], ["barril", 3.2, 12.4, 0.5],
		["malacate", -4.8, 13.6, 2.4], ["barca", 2.6, 16.4, 1.9],
		["olla", 6.6, -13.8, 0.0], ["mesa", 9.4, -15.0, 0.7]]:
		pon(q[0], q[1], q[2], q[3])
	fogata(6.6, -13.8)
	planta("arbol_joven", 7.4, 17.6, 0.8)
	farol(-6.4, 0.6)
	farol(6.4, 8.6)
	farol(3.4, -10.8)
	banderines(Vector3(0, 6.2, 7), Vector3(13, 4.4, 12.5), 10)
	banderines(Vector3(0, 6.2, -9), Vector3(14, 4.4, -7), 10)
	inscripcion("bitacora", 7.4, -4.6, "El Astillero Inverso", "La viruta sirve de plomada. Cuando cae al suelo se puede zarpar. Cuando sube, atate.")
	_punto("ai_lidia1", 1.5, -3.2, Vector2(2.8, -3.2))
	_punto("ai_lidia2", -1.6, 4.6, Vector2(0, -1))
	_vecino("lidia", 1.5, -3.2)
	_punto("ai_remo1", 8.0, 2.2, Vector2(9.2, 2.6))
	_punto("ai_remo2", 7.2, 6.6, Vector2(8.6, 6.0))
	_vecino("remo", 8.0, 2.2)
	_punto("ai_sila1", -5.0, -11.7, Vector2(-5, -13))
	_punto("ai_sila2", -1.2, -14.0, Vector2(0, 0))
	_vecino("sila", -5.0, -11.7)
	_punto("ai_nadir1", 8.2, 12.6, Vector2(9.2, 13.6))
	_punto("ai_nadir2", 4.8, 10.8, Vector2(4.0, 11.6))
	_vecino("nadir", 8.2, 12.6)
	_punto("ai_maura1", -3.6, 12.6, Vector2(-4.8, 13.6))
	_punto("ai_maura2", 1.0, 15.0, Vector2(2.6, 16.4))
	_vecino("maura", -3.6, 12.6)
	_punto("ai_fogon1", 4.8, -13.0, Vector2(6.6, -13.8))
	_punto("ai_fogon2", 7.6, -12.0, Vector2(6.6, -13.8))
	_punto("ai_fogon3", 5.8, -15.6, Vector2(6.6, -13.8))
	_punto("ai_viruta", 1.4, 1.2, Vector2(0, -1))
	_punto("ai_cadenas", -6.9, -3.4, Vector2(-15, 1))
	zona_mision("ai_astillero", "El Astillero Inverso", 22)

func ai_campana() -> void:
	giro = 0.0
	# La campana en el medio, colgada de tres palos, y una manguera para cada válvula.
	for i in 6:
		var ang := TAU*i/6
		_madero_ai(cos(ang)*2.4, sin(ang)*2.4, 4.0, Vector3(1.3, 4.6, 1.3), "bronce", -cos(ang)*0.2)
	_madero_ai(0, 0, 6.3, Vector3(4.6, 0.5, 4.6), "hierro")
	_madero_ai(0, 0, 7.8, Vector3(0.3, 3.0, 0.3), "hierro")
	for q: Vector2 in [Vector2(7, 2.8), Vector2(-5.9, 4.7), Vector2(-1.1, -7.5)]:
		_viga_cf(Vector3(-q.x*0.8, _cota(-q.x*0.8, -q.y*0.8)-0.6, -q.y*0.8), Vector3(0, 9.2, 0), 0.4)
		_viga_cf(Vector3(q.x*0.24, _cota(0, 0)+2.2, q.y*0.24), Vector3(q.x*0.9, _cota(q.x, q.y)+0.5, q.y*0.9), 0.2, "cuero", false)
	for i in 10: # el aire que ya se escapó
		var ang := i*2.4
		_fijo(kit.boulder(Vector3.ONE*(0.3+0.07*(i%4)), "cristal", i), Vector3(cos(ang)*(1.2+0.2*i), 8.4+i*1.1, sin(ang)*(1.2+0.2*i)), 0.0, "Burbuja")
	brillo(0, 0, 1.6, 4, 10, Color("66ccff"))
	pon("barca", 11, 4.6, 2.2, 1.0, 0.72).rotation.z = PI
	pon("costal", 9.4, 1.6, 0.4)
	pon("escalera_mano", -3.4, -2.2, 0.9, 1.0, -0.4)
	farol(4.6, 8.4)
	inscripcion("pared", -4.6, 11.6, "Campana Seca", "Una campanada por cada diez bocanadas. No toquen la cuarta.")
	marca("valvula_ai_1", "accion_ai_aire", "torno", "Abrí la primera válvula", 7, 2.8, "Diez burbujas. Suben despacio, como quien no quiere despertar a nadie.")
	marca("valvula_ai_2", "accion_ai_aire", "torno", "Abrí la segunda válvula", -5.9, 4.7, "Veinte. Se oye el oleaje de un mar que no está.")
	marca("valvula_ai_3", "accion_ai_aire", "torno", "Abrí la última válvula", -1.1, -7.5, "Treinta. La última se ríe antes de reventar.")
	manada("ai_buzo_seco", ["buzo_seco"], 3, 0, -11, 5)
	manada("ai_raya_bodega", ["raya_bodega", "farol_abismal"], 4, -12, 1, 5)
	manada("ai_farol_abismal", ["farol_abismal"], 2, 9, 11, 4)
	cofre(premio(2), 12, -8, -0.9)
	zona_mision("ai_campana", "Campana Seca", 17)

func ai_velamen() -> void:
	giro = 0.0
	# Un callejón de velas tendidas en zigzag: el viento entra por el norte y no encuentra la salida.
	for q: Array in [[-3, -13, 0.5, 5.0, 6.4], [5, -9.4, -0.5, 5.6, 7.2], [-2.6, -4, 0.6, 5.2, 6.0], [7.4, 0, -0.35, 6.0, 7.6], [0, 5.4, 0.45, 5.0, 6.8], [9.4, 10, -0.6, 4.6, 5.6]]:
		_vela_ai(q[0], q[1], q[2], q[3], q[4])
	banderines(Vector3(-3, 6.6, -13), Vector3(5, 6.6, -9.4), 8)
	banderines(Vector3(-2.6, 6.4, -4), Vector3(7.4, 6.4, 0), 9)
	banderines(Vector3(0, 6.2, 5.4), Vector3(9.4, 6.2, 10), 9)
	pon("costal", 3.0, -5.6, 0.4)
	pon("costal", 3.8, -4.8, 1.3)
	pon("mastil", 13.4, -8, 0.0)
	farol(1.6, -1.2)
	farol(4.4, 8)
	brillo(2, -7, 3, 2, 10, Color("d8e6ff"))
	brillo(4, 4, 3, 2, 10, Color("d8e6ff"))
	inscripcion("porton", 5.4, 13.4, "Patio del Viento", "Las velas se secan de noche. De día le roban el viento a los que respiran.")
	marca("viento_ai_1", "viento_ai", "estandarte", "Desatá el viento del este", -0.8, -11, "Sale corriendo y te deja la capa del revés.")
	marca("viento_ai_2", "viento_ai", "estandarte", "Desatá el viento del sur", 6.4, -6.8, "Tibio. Huele a pan de otra casa.")
	marca("viento_ai_3", "viento_ai", "nido", "Soltá la brisa dormida", -4.4, -1.2, "Bosteza, da una vuelta y se acomoda en tu manga hasta la salida.")
	marca("viento_ai_4", "viento_ai", "estandarte", "Desatá el viento del oeste", 9.4, 2.8, "Este no necesita indicaciones. Va derecho a los perales.")
	marca("viento_ai_5", "viento_ai", "pluma", "Levantá lo que quedó del norte", 1.6, 8.2, "Es finito y está frío. Igual tira para su lado.")
	manada("ai_gaviota_clavos", ["gaviota_clavos"], 4, -4, 1, 5)
	manada("ai_cometa_jarcia", ["cometa_jarcia"], 3, 9, -13, 4)
	manada("ai_vela_despierta", ["vela_despierta"], 2, 13, 5, 4)
	cofre(premio(2), -16, -3, 1.5)
	zona_mision("ai_velamen", "Patio del Viento", 17)

func ai_osario() -> void:
	giro = 0.0
	# Las naves enterradas de pie, cada una mirando para donde se hundió.
	for q: Array in [[-3.4, -13, 0.3, 8.0], [4.6, -10, -0.7, 10.0], [-4, -4, 1.2, 7.0], [5.4, 0.6, -0.2, 11.0], [-1, 3.8, 2.4, 6.0]]:
		_nave_parada_ai(q[0], q[1], q[2], q[3])
	for i in 5:
		_madero_ai(12+0.5*(i%2), -12+i*3, 1.5, Vector3(0.4, 4.4, 0.47), "madera_viga", (i-2)*0.24)
	_ancla_ai(-13, -8, 6)
	pon("fractura_marco", 0.6, -16.4, 0.2)
	recurso("esencia", 9, -5)
	farol(1, -7)
	brillo(0.6, -15, 2.4, 2.4, 10)
	brillo(1, 1, 1.4, 1.4, 8, Color("75eeff"))
	inscripcion("tabla", 8.4, 5, "Costillar de Naves", "Las naves varadas se entierran de pie. Así ocupan menos mar.")
	marca("renglon_ai_1", "renglon_ai", "lapida", "Copiá los nombres de «La Porfiada»", -2.4, -11, "Once nombres y un gato. Al gato le pusieron cargo: contramaestre.")
	marca("renglon_ai_2", "renglon_ai", "inscripcion", "Copiá los nombres de «Otra Vez»", 5, -7.8, "Nueve nombres. El último está escrito más chico, como pidiendo permiso.")
	marca("renglon_ai_3", "renglon_ai", "lapida", "Copiá los nombres de «Sin Apuro»", 4.6, 2.6, "Veinte nombres. Alguien los repasó con tinta nueva no hace mucho.")
	manada("ai_carena_hueso", ["carena_hueso"], 3, 0, -8, 6)
	manada("ai_carroneros", ["gaviota_clavos", "teredo_lunar"], 3, 11, -3, 4)
	cofre(premio(2), -16, -2, 1.4)
	zona_mision("ai_osario", "Costillar de Naves", 17)

func ai_aduana() -> void:
	giro = 0.0
	_camarote_ai(-12.4, -8.6, atan2(-12.4, -8.6))
	_camarote_ai(-14.4, 3, atan2(-14.4, 3))
	# La fila sigue formada: seis cajones que esperan su turno.
	for q: Vector2 in [Vector2(-7, -7.4), Vector2(-5.4, -6.6), Vector2(-4.2, -5.2), Vector2(-3.8, -3.5), Vector2(-4.6, -1.9), Vector2(-6.2, -1.1)]:
		_madero_ai(q.x, q.y, 0.55, Vector3(1.3, 1.9, 1.3), "madera_tabla", 0.05*sin(q.x*9))
	# La balanza de pasajeros, vencida para el lado del vacío.
	_madero_ai(-8, 2.4, 2.2, Vector3(0.5, 5.6, 0.5), "hierro")
	_madero_ai(-8, 2.4, 4.8, Vector3(6.4, 0.3, 0.4), "bronce", 0.16)
	for lado: float in [-1.0, 1.0]:
		_madero_ai(-8+lado*3, 2.4, 3.4+lado*0.45, Vector3(0.1, 2.6, 0.1), "bronce")
		_madero_ai(-8+lado*3, 2.4, 2.1+lado*0.45, Vector3(1.9, 0.18, 1.9), "bronce")
	# La barrera del paso, levantada para siempre.
	_madero_ai(-0.4, 7.4, 0.9, Vector3(0.6, 2.6, 0.6), "piedra_sillar")
	_madero_ai(1.6, 7.4, 3.6, Vector3(6.4, 0.24, 0.24), "madera_viga", 0.95)
	pon("jaula_vacio", 4.4, 10.4)
	pon("costal", -10, -4.6, 0.8)
	pon("mesa", -11.8, -7.4, 0.9)
	farol(-9.4, -3.6)
	farol(-2.4, 6.6)
	brillo(-8, 2.4, 2.4, 2.4, 10)
	brillo(4.4, 10.4, 2, 1.6, 8)
	inscripcion("libro", -9.6, 5.6, "Aduana del Último Peso", "Todo pasajero tiene derecho a una sombra. Las demás se pagan por separado.")
	marca("frasco_ai_1", "frasco_ai", "frascos", "Juntá el aire decomisado", -13.4, -9.6, "La etiqueta dice: 'Suspiro, sin declarar'.")
	marca("frasco_ai_2", "frasco_ai", "barril", "Juntá el barril de resoplos", -8.4, -10.4, "Rezonga cuando lo inclinás.")
	marca("frasco_ai_3", "frasco_ai", "frascos", "Juntá el aire de la segunda oficina", -14.2, 3, "'Bostezo ajeno.' Leés la etiqueta y bostezás.")
	marca("frasco_ai_4", "frasco_ai", "frascos", "Juntá lo que quedó en la balanza", -6.4, 4.6, "Pesaba más vacío que lleno. Lo cobraron igual.")
	marca("frasco_ai_5", "frasco_ai", "barril", "Juntá el último barril de la fila", -2.6, -0.6, "Adentro hay un silbido entero, sin usar.")
	manada("ai_cajon_naufrago", ["cajon_naufrago"], 4, -3, -11, 5)
	manada("ai_boya_funebre", ["boya_funebre", "raya_bodega"], 3, 1, 11, 4)
	cofre(premio(2), -16.6, -3, 1.4)
	zona_mision("ai_aduana", "Aduana del Último Peso", 17)

# Las Salinas del Llanto. Cada obra es una sola pieza con el pie hundido: en la ladera no queda ni torcida ni en el aire.
## `piezas`: [medida, material, centro, giro en z]. `ang` es hacia dónde da el frente (−Z), respecto del lugar.
func _salinar(dx: float, dz: float, ang: float, piezas: Array) -> void:
	var c := Node3D.new()
	for q: Array in piezas:
		var pieza := _centrado(q[0], q[1], q[3] if q.size() > 3 else 0.0)
		pieza.position = q[2]
		c.add_child(pieza, true)
	var at := _en(dx, dz)
	kit.add(root, c, at.x, at.y, ang - giro, 0.0, "Salinar")

func _era(dx: float, dz: float, seca: bool) -> void:
	var piezas := [[Vector3(4, 1, 4), "marmol_aguja" if seca else "cristal", Vector3(0, -0.26, 0)]]
	for lado: float in [-1.0, 1.0]:
		piezas.append([Vector3(0.22, 1.3, 4.4), "piedra_rustica", Vector3(lado * 2.1, -0.15, 0)])
		piezas.append([Vector3(4, 1.3, 0.22), "piedra_rustica", Vector3(0, -0.15, lado * 2.1)])
	if seca:
		for i in 4:
			piezas.append([Vector3(2.9 - i * 0.72, 0.18, 2.6 - i * 0.7), "marmol_aguja", Vector3(0, 0.3 + i * 0.16, 0)])
	_salinar(dx, dz, 0.0, piezas)

## Una canaleta de `largo` metros a lo largo de su X. La seca guarda el musgo del agua que ya no pasa.
func _canaleta(dx: float, dz: float, ang: float, largo: float, seca := false) -> void:
	var piezas := [[Vector3(largo, 0.6, 0.9), "roca_pantano" if seca else "cristal", Vector3(0, -0.1, 0)]]
	for lado: float in [-1.0, 1.0]:
		piezas.append([Vector3(largo, 1.2, 0.2), "piedra_rustica", Vector3(0, -0.15, lado * 0.55)])
	_salinar(dx, dz, ang, piezas)

func _casa_cal(dx: float, dz: float, ang: float) -> void:
	var c := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		c.add_child(kit.block(Vector3(0.36, 3.5, 4.8), "revoque", Vector3(lado*2.5, -0.5, 0)), true)
		c.add_child(kit.block(Vector3(1.5, 3.5, 0.33), "revoque", Vector3(lado*1.7, -0.5, -2.21)), true)
		c.add_child(kit.block(Vector3(0.18, 2.85, 0.43), "madera_viga", Vector3(lado, -0.5, -2.27)), true)
		c.add_child(kit.block(Vector3(0.17, 3.2, 0.17), "madera_viga", Vector3(lado*2, -0.5, -3.7)), true)
	c.add_child(kit.block(Vector3(5, 3.5, 0.3), "revoque", Vector3(0,-0.5,2.3)), true)
	c.add_child(kit.block(Vector3(5.9, 0.3, 5.4), "madera_tabla", Vector3(0,3,0)), true)
	c.add_child(kit.block(Vector3(4.4, 0.1, 1.7), "tela", Vector3(0,2.7,-3.1)), true)
	c.add_child(kit.block(Vector3(4, 1.14, 0.9), "madera_viga", Vector3(0,-0.5,1.51)), true)
	var at := _en(dx,dz)
	kit.add(root,c,at.x,at.y,ang - giro,0,"CasaDeCal")
	_sin_pasto(dx,dz,4)

func sl_eras() -> void:
	giro = 0.25
	# Las eras bajan la ladera en tres cortes: arriba la del pueblo, en el medio la de vender y abajo, sola y cercada, la que no se prueba.
	_era(1.0, -9.0, true)
	_era(1.0, -3.6, false)
	for i in 3:
		_era(6.6, -10.6 + i * 5.4, i != 1)
	_era(12.2, -4.0, false)
	_canaleta(3.8, -5.0, PI * 0.5, 12.0)
	brillo(12.2, -4.0, 1.6, 2.4, 8.0, Color("ffc9b8")) # la capa dulce se ve de noche
	for i in 2:
		pon("cerca", 9.3, -7.4 + i * 3.4, PI * 0.5)
	pon("carro", 1.6, 5.4, 0.5)
	for i in 4:
		pon("costal", 3.8 + (i % 2) * 1.1, 4.2 + floori(i / 2.0) * 1.1, i * 1.3)
	pon("azada", 3.4, -1.6, 0.8, 1.2, 0.2)
	pon("herramientas", -1.8, 2.4, 1.9)
	# El tendal de lona que ataja el viento del oeste: sin él, la sal se vuela antes de cuajar.
	for i in 3:
		_salinar(-2.6, -9.6 + i * 4.4, PI * 0.5, [[Vector3(0.18, 3.4, 0.18), "madera_viga", Vector3(-1.9, 1.0, 0)], [Vector3(0.18, 3.4, 0.18), "madera_viga", Vector3(1.9, 1.0, 0)], [Vector3(3.7, 1.6, 0.06), "tela", Vector3(0, 1.75, 0)]])
	marca("sal_probada_1", "sal_probada", "muestra", "Probá la sal del primer corte", 1.0, -6.3, "Pica en el labio y nada más. Es la sal de la sopa.")
	marca("sal_probada_2", "sal_probada", "muestra", "Probá la sal del segundo corte", 6.6, -7.9, "Fina y pareja. Te arde un raspón que no te acordabas de tener.")
	marca("sal_probada_3", "sal_probada", "muestra", "Probá la sal de abajo", 9.6, -1.4, "No escuece. Se te escapa la risa y no sabés de qué.")
	marca("accion_sl_grano", "accion_sl_grano", "herramientas", "Llená la pala con sal de la era", 12.2, -1.0, "Al probar el grano recordás el día en que aprendiste a silbar.")
	manada("sl_rastrillo_ciego", ["rastrillo_ciego"], 3, 6.0, 7.0, 4.5)
	manada("sl_ostra_huerfana", ["ostra_huerfana", "alfiler_rojo"], 3, 5.0, -14.6, 2.5)
	manada("sl_alfiler_rojo", ["alfiler_rojo"], 2, 13.0, 8.0, 3.0)
	inscripcion("tablilla", 0.4, 10.0, "Eras de la Costra", "Primer corte para el pueblo. Segundo para la venta. Lo que queda abajo no se prueba.")
	recurso("mineral", 14.6, -8.6)
	recurso("mineral", 8.4, 12.8)
	farol(2.4, 8.6)
	cofre(premio(2), 12.4, -10.6, 0.9)
	zona_mision("sl_eras", "Eras de la Costra", 17)

func sl_noria() -> void:
	giro = 0.55
	# La rueda reparte en tres canaletas. Por la tercera, que Darío abrió a pico, el agua sube cantando.
	var rueda := [[Vector3(0.48, 0.48, 4), "hierro", Vector3(0, 4, 0)]]
	for i in 12:
		var ang := TAU*i/12
		rueda.append([Vector3(0.8, 1.2, 0.92), "madera_tabla", Vector3(3.5*cos(ang), 4+3.5*sin(ang), 0), ang])
		if i < 6:
			rueda.append([Vector3(7, 0.19, 0.2), "bronce", Vector3(0, 4, 0), ang])
	for lado: float in [-1.0, 1.0]:
		rueda.append([Vector3(0.45, 5.2, 0.45), "madera_viga", Vector3(0, 1.8, lado*1.6)])
		rueda.append([Vector3(3.6, 0.36, 0.3), "madera_viga", Vector3(0, 0.1, lado*1.6)])
	_salinar(0, -5, 0, rueda)
	_canaleta(-7.4, -5, 0, 7)
	_canaleta(7.4, -5, 0, 7)
	_canaleta(0, 2.6, PI*0.5, 10)
	_canaleta(-4.6, 8.2, 0, 7, true) # el cauce viejo
	_salinar(0, 8.2, 0, [[Vector3(0.3, 3.2, 0.3), "madera_viga", Vector3(-1.0, 0.9, 0)], [Vector3(0.3, 3.2, 0.3), "madera_viga", Vector3(1.0, 0.9, 0)],
		[Vector3(2.5, 0.3, 0.36), "madera_viga", Vector3(0, 2.5, 0)], [Vector3(1.7, 1.6, 0.14), "madera_tabla", Vector3(0, 0.4, 0)], [Vector3(0.1, 1.6, 0.1), "hierro", Vector3(0, 1.8, 0)]])
	for i in 4: # cántaros de los que vinieron a buscar agua y soltaron el balde
		pon("urna", 9.6 + (i % 2) * 0.9, -2.2 + i * 0.7, i * 1.1, 0.9)
	pon("barril", -3.6, -0.6, 0.4)
	pon("lena", 5.0, 3.0, 1.2)
	planta("sauce", -12.4, 1.4, 1.1, -0.1)
	plantas(["juncos"], 14, 9.0, 15.0)
	brillo(0, -2.6, 2.2, 2.2, 9.0)
	brillo(0, 7.0, 1.2, 1.8, 6.0, Color("ffc9b8"))
	marca("accion_sl_cauce", "accion_sl_cauce", "torno", "Desviá el agua al cauce viejo", 2.0, 9.0, "Bajo el musgo aparece una frase tallada. La mitad de las letras se las comió la sal.")
	manada("sl_noria_sedienta", ["noria_sedienta"], 2, 8.0, 7.0, 3.5)
	manada("sl_cantaro_mudo", ["cantaro_mudo", "sifon_vivo"], 3, -8.0, 0.4, 3.5)
	manada("sl_sifon_vivo", ["sifon_vivo"], 2, 5.0, -11.4, 3.0)
	inscripcion("tablilla", -3.4, 12.2, "Noria de Agua Dulce", "No bebas de la tercera canaleta. El agua conoce tu nombre.")
	recurso("madera", -10.6, -9.0)
	recurso("madera", 12.6, -7.0)
	recurso("madera", -9.6, 11.0)
	farol(4.4, 12.6)
	cofre(premio(2), -13.4, -3.6, 1.4)
	zona_mision("sl_noria", "Noria de Agua Dulce", 17)

func sl_altar() -> void:
	giro = PI * 0.25 # mira al pueblo: de ahí venían a pagar
	for i in 7:
		var ang := PI*i/6
		pon("columna_coral", 9*cos(ang), -5-7.5*sin(ang), ang, 0.9+0.2*sin(ang))
	_salinar(0, -6, 0, [[Vector3(11, 1.4, 9), "marmol_aguja", Vector3(0, -0.34, 0)], [Vector3(9, 0.4, 7.4), "marmol_aguja", Vector3(0, 0.52, 0)], [Vector3(7, 0.4, 6), "marmol_aguja", Vector3(0, 0.88, 0)]])
	pon("ofrenda_mar", 0, -6, 0, 1, 1.08)
	# Una pupila por casa a los dos lados del camino. Miran al que pasa, no al altar.
	for i in 4:
		for lado: float in [-1.0, 1.0]:
			_salinar(lado*3.6, 1.6+i*3.4, lado*PI*0.5, [[Vector3(0.5, 2, 0.5), "revoque", Vector3(0, 0.4, 0)], [Vector3(1.0, 0.8, 0.36), "cera", Vector3(0, 1.8, 0)], [Vector3(0.36, 0.36, 0.44), "obsidiana", Vector3(0, 1.8, 0)]])
	pon("urna", 0, 0.4, 0, 1.6)
	for i in 5:
		pon("velas", -2.2+i*1.1, -0.9, i)
	brillo(0, -1.4, 1.8, 2.6, 9.0)
	brillo(0, 10.0, 2.2, 1.4, 8.0, Color("ffd9a0"))
	marca("accion_sl_deuda", "accion_sl_deuda", "frascos", "Partí la vasija del tributo", 1.5, 1.0, "La vasija suelta un sollozo y después cientos de carcajadas.")
	manada("sl_pez_exvoto", ["pez_exvoto"], 3, 9.0, 6.0, 3.5)
	manada("sl_recaudador_lagrimas", ["recaudador_lagrimas"], 2, -9.0, 5.0, 3.5)
	manada("sl_madre_salmuera", ["madre_salmuera", "pez_exvoto"], 2, 0, 5.0, 2.5)
	inscripcion("tablilla", -5.0, 13.4, "Altar de las Pupilas", "Las lágrimas de alegría se devuelven sin abrir.")
	recurso("esencia", -12.6, -5.4)
	cofre(premio(2), 4.4, -14.2, PI)
	zona_mision("sl_altar", "Altar de las Pupilas", 17)

func sl_loza() -> void:
	giro = -0.2
	# Los hornos tienen la espalda metida en la ladera, que guarda el calor, y la boca hacia el pueblo.
	for q: Vector2 in [Vector2(-4.4, -8.6), Vector2(-5.0, -2.0), Vector2(-4.2, 4.8)]:
		_salinar(q.x, q.y, -PI*0.5, [[Vector3(4, 4, 3.5), "ladrillo_oscuro", Vector3(0, 0.5, 0)], [Vector3(2.8, 0.8, 2.6), "ladrillo_oscuro", Vector3(0, 2.8, 0)], [Vector3(1.1, 3, 1.1), "revoque", Vector3(0, 4.4, 0.4)],
			[Vector3(1.7, 1.46, 0.15), "obsidiana", Vector3(0, 0.5, -1.78)], [Vector3(2.3, 0.3, 0.3), "revoque", Vector3(0, 1.36, -1.8)]])
		brillo(q.x+2.6, q.y, 0.8, 2, 4.5, Color("66ccff"))
		humo(q.x-0.4, q.y, 5.9, 15, 1.0)
	# El secadero: dos estantes de platos parados, y al fondo la mesa del domingo puesta para probar cómo suena.
	for i in 2:
		var estante := []
		for lado: float in [-1.0, 1.0]:
			estante.append([Vector3(0.16, 2.8, 0.7), "madera_viga", Vector3(lado*1.9, 0.9, 0)])
		for k in 3:
			estante.append([Vector3(3.8, 0.1, 0.7), "madera_tabla", Vector3(0, 0.4+k*0.75, 0)])
			for j in 4:
				estante.append([Vector3(0.5, 0.5, 0.07), "cristal" if (j+k+i)%3 else "cera", Vector3(-1.35+j*0.9, 0.7+k*0.75, 0)])
		_salinar(3.2+i*4.8, -8.0-i*1.4, 0.3-i*0.5, estante)
	pon("mesa", 6.4, 2.6, 0.2)
	pon("mesa", 8.2, 2.96, 0.2)
	pon("silla", 6.2, 3.9, PI + 0.2)
	pon("silla", 8.4, 1.7, 0.2)
	pon("olla", 9.9, 3.4)
	pon("barril", 0.4, -4.6)
	pon("costal", 0.2, 1.4, 0.7)
	pon("costal", 0.9, 2.2, 2.0)
	pon("escombros", 1.2, -12.0, 0.9)
	pon("lena", -1.0, 8.4, 0.5)
	marca("accion_sl_tono", "accion_sl_tono", "badajo", "Afiná la fuente de loza", 7.2, 1.2, "La fuente devuelve una nota grave. A lo lejos responde una cuchara.")
	manada("sl_salamanquesa_azul", ["salamanquesa_azul"], 4, 2.6, 8.6, 4.0)
	manada("sl_caracola_tono", ["caracola_tono"], 2, 9.6, -4.4, 3.0)
	manada("sl_loza_mixta", ["caracola_tono", "salamanquesa_azul"], 2, 11.6, 8.6, 2.5)
	inscripcion("tablilla", 4.4, 13.6, "Horno del Azul", "El azul se saca del fuego cuando la arcilla suena como un vaso.")
	recurso("mineral", 12.6, 0.6)
	recurso("mineral", 6.0, -13.4)
	recurso("mineral", -1.4, 13.4)
	farol(3.4, 0.4)
	cofre(premio(2), 12.2, -9.8, -0.9)
	zona_mision("sl_loza", "Horno del Azul", 17)

func sl_salinas() -> void:
	giro = 0.0
	for i in 3:
		_casa_cal(-11+i*11, -15, PI)
	_casa_cal(-14, 5, -PI/2)
	_casa_cal(14, 5, PI/2)
	_era(0, 12, true)
	pon("ofrenda_mar", 0, 0)
	for lado in [-1, 1]:
		pon("columna_coral", 4*lado, -5, 0, 0.6)
		brillo(4*lado, -5, 2.3, 3, 9, Color("ffa955"))
	# Los pañuelos de cada casa, colgados a secar: por el color se sabe quién lloró.
	banderines(Vector3(-9.0, 2.7, -11.3), Vector3(-10.3, 2.7, 3.0), 12)
	banderines(Vector3(13.0, 2.7, -11.3), Vector3(10.3, 2.7, 3.0), 12)
	# El rincón de cada oficio.
	pon("carro", 6.6, 12.8, 2.2) # Salma
	pon("costal", -3.4, 14.0, 0.4)
	pon("costal", 3.2, 14.2, 1.9)
	pon("azada", -3.1, 10.6, 0.6, 1.2, 0.2)
	pon("pozo", 9.4, -6.8) # Darío
	pon("barril", 11.6, -5.4)
	pon("estatua_llorona", 6.0, -10.4, PI + 0.5) # Irene
	for i in 4:
		pon("velas", 4.6 + i * 0.7, -9.5 + absf(i - 1.5) * 0.2, i)
	_salinar(-10.6, -8.0, 0.8, [[Vector3(0.9, 0.7, 0.9), "madera_viga", Vector3(0, 0.05, 0)], [Vector3(0.16, 0.5, 0.16), "hierro", Vector3(0, 0.6, 0)], [Vector3(0.9, 0.1, 0.9), "piedra_tallada", Vector3(0, 0.86, 0)], [Vector3(0.34, 0.4, 0.34), "ladrillo_oscuro", Vector3(0, 1.1, 0)]]) # Milo
	pon("estanteria", -12.6, -7.4, PI * 0.5)
	pon("frasco", -10.0, -9.6, 0.0, 2.4, 0.2)
	_salinar(-8.8, 11.0, PI * 0.75, [[Vector3(0.12, 2.4, 0.12), "madera_viga", Vector3(-1.1, 0.8, 0)], [Vector3(0.12, 2.4, 0.12), "madera_viga", Vector3(1.1, 0.8, 0)], [Vector3(2.4, 0.12, 0.14), "madera_viga", Vector3(0, 1.9, 0)],
		[Vector3(2.4, 0.12, 0.14), "madera_viga", Vector3(0, 0.6, 0)], [Vector3(2.0, 1.2, 0.05), "tela", Vector3(0, 1.25, 0)]]) # Yara
	pon("caja", -6.8, 11.8, 0.4)
	inscripcion("tablilla", -4.6, 17.0, "Las Salinas del Llanto", "Un puñado por día, una pena por casa y la pala siempre mirando al mar.")
	for q: Array in [["sl_salma1", 3.3, 7.3, 0, 0], ["sl_salma2", 2.0, 4.4, 0, 0], ["sl_salma3", 2.8, 11.0, 0, 12], ["sl_salma4", 6.4, 9.6, 2, 9.6],
			["sl_dario1", 8.0, -0.8, 0, 0], ["sl_dario2", 4.8, -0.5, 0, 0], ["sl_dario3", 9.0, -4.6, 9.4, -6.8], ["sl_dario4", 10.8, -1.6, 6, -1.6],
			["sl_irene1", 1.7, -7.8, 0, 0], ["sl_irene2", 1.0, -4.7, 0, 0], ["sl_irene3", 5.0, -8.4, 6, -10.4], ["sl_irene4", -2.4, -8.8, -1, -5],
			["sl_milo1", -6.9, -4.0, 0, 0], ["sl_milo2", -4.1, -2.4, 0, 0], ["sl_milo3", -9.4, -7.2, -10.6, -8], ["sl_milo4", -7.2, -9.6, -7.2, -6],
			["sl_yara1", -5.9, 5.4, 0, 0], ["sl_yara2", -3.5, 3.2, 0, 0], ["sl_yara3", -7.9, 10.0, -8.8, 11], ["sl_yara4", -5.4, 9.0, -5.4, 6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("salma", 3.3, 7.3)
	_vecino("dario", 8.0, -0.8)
	_vecino("irene", 1.7, -7.8)
	_vecino("milo", -6.9, -4.0)
	_vecino("yara", -5.9, 5.4)
	for q: Vector2 in [Vector2(-7.4, 1.0), Vector2(7.4, 3.6), Vector2(3.4, 16.4)]:
		farol(q.x, q.y)
	zona_mision("sl_salinas", "Las Salinas del Llanto", 22)

func sl_dedal() -> void:
	giro = 1.1
	# En el medio, la balanza del remate: de un lado va la prenda y del otro lo que falta para recuperarla.
	_salinar(0, 0, 0, [[Vector3(2, 1, 2), "piedra_rustica", Vector3(0, 0, 0)], [Vector3(0.26, 4.4, 0.26), "hierro", Vector3(0, 2.4, 0)], [Vector3(5, 0.16, 0.2), "bronce", Vector3(0, 4.5, 0), 0.19],
		[Vector3(0.05, 2.7, 0.05), "hierro", Vector3(2.4, 3.6, 0)], [Vector3(1.5, 0.12, 1.5), "bronce", Vector3(2.4, 2.24, 0)],
		[Vector3(0.05, 2.7, 0.05), "hierro", Vector3(-2.4, 2.7, 0)], [Vector3(1.5, 0.12, 1.5), "bronce", Vector3(-2.4, 1.34, 0)], [Vector3(0.6, 0.5, 0.6), "marmol_aguja", Vector3(-2.4, 1.65, 0)]])
	for q: Array in [[-8.6, -2.0, -PI*0.5, -0.16], [0.0, -9.0, PI, 0.0], [8.6, -2.0, PI*0.5, 0.16]]:
		var puesto := [[Vector3(5.5, 0.16, 3.8), "tela", Vector3(0, 3.2, 0), q[3]], [Vector3(4.2, 1.4, 1.5), "madera_tabla", Vector3(0, 0.3, -0.6)], [Vector3(4.4, 0.08, 1.7), "madera_viga", Vector3(0, 1.04, -0.6)]]
		for lado: float in [-1.0, 1.0]:
			puesto.append([Vector3(0.19, 3.9, 0.19), "bronce", Vector3(lado*2, 1.25, 0.9)])
			puesto.append([Vector3(0.19, 3.9, 0.19), "bronce", Vector3(lado*2, 1.25, -1.3)])
		_salinar(q[0], q[1], q[2], puesto)
	_salinar(0, 9.6, 0, [[Vector3(4.4, 1, 2.6), "madera_tabla", Vector3(0, -0.04, 0)], [Vector3(0.9, 1.1, 0.6), "madera_viga", Vector3(0, 1.0, -0.6)],
		[Vector3(0.14, 3.6, 0.14), "madera_viga", Vector3(-2.1, 1.3, -1.2)], [Vector3(0.14, 3.6, 0.14), "madera_viga", Vector3(2.1, 1.3, -1.2)]]) # la tarima del rematador
	pon("campana", 3.4, 9.8, PI, 0.7)
	banderines(Vector3(-7.3, 3.0, 0.0), Vector3(-2.1, 3.0, 8.4), 7) # la ropa que nadie reclamó
	banderines(Vector3(7.3, 3.0, 0.0), Vector3(2.1, 3.0, 8.4), 7)
	pon("baul", -5.6, -7.0, 0.8)
	pon("caja", 5.4, -7.4, 0.3)
	pon("carro", 11.8, 4.4, 1.7)
	brillo(0, 0, 3.4, 2.4, 11)
	brillo(0, -7.6, 2.4, 1.6, 7, Color("ffb060"))
	marca("prenda_bordada_1", "prenda_bordada", "estandarte", "Mirá el bordado del pañuelo", -5.9, -2.0, "Iniciales derechas, puntada corta. Manos chicas. No es.")
	marca("prenda_bordada_2", "prenda_bordada", "estandarte", "Mirá el bordado del mantel", 1.6, -6.4, "Un pez al revés, hecho sin mirar. Alguien lo bordó riéndose. No es.")
	marca("prenda_bordada_3", "prenda_bordada", "estandarte", "Mirá el bordado de la bufanda", 5.9, -3.4, "Nudo doble, puntada ancha, lana verde. Dice «para el viaje». Es ella.")
	marca("accion_sl_dedal", "accion_sl_dedal", "herramientas", "Recuperá el dedal de la balanza", -2.4, 1.6, "El interior de la plata conserva una hebra de lana verde.")
	manada("sl_ermitanio_dedal", ["ermitanio_dedal"], 3, 3.6, 4.2, 3.5)
	manada("sl_pepino_marfil", ["pepino_marfil"], 2, -10.4, 6.4, 3.0)
	manada("sl_estrella_manca", ["estrella_manca", "pepino_marfil"], 4, 9.0, -10.0, 3.5)
	inscripcion("tablilla", -4.0, 12.6, "Mercado del Dedal", "Remate al caer la tarde. Las prendas bordadas se entregan a quien reconozca el punto.")
	recurso("madera", 13.0, 0.0)
	cofre(premio(2), -3.4, -12.6, 0.3)
	zona_mision("sl_dedal", "Mercado del Dedal", 17)

func sl_escuela() -> void:
	giro = -1.4
	# El pizarrón está cuesta arriba: los chicos levantaban la vista para leer y la maestra los veía a todos.
	_salinar(0, -9.6, 0, [[Vector3(13, 5.6, 0.46), "revoque", Vector3(0, 1.4, 0)], [Vector3(5, 2.5, 0.08), "obsidiana", Vector3(0, 2.2, 0.27)], [Vector3(5.4, 0.12, 0.3), "madera_viga", Vector3(0, 0.88, 0.36)],
		[Vector3(3.6, 0.06, 0.03), "cera", Vector3(-0.3, 2.9, 0.32), 0.02], [Vector3(4.0, 0.06, 0.03), "cera", Vector3(0, 2.4, 0.32), -0.02], [Vector3(2.4, 0.06, 0.03), "cera", Vector3(-0.8, 1.9, 0.32), 0.01]])
	_salinar(-6.4, -6.8, 0, [[Vector3(0.4, 4.2, 5.2), "revoque", Vector3(0, 0.7, 0)]]) # la pared que quedó
	_salinar(6.4, -8.0, 0, [[Vector3(0.4, 2.6, 2.8), "revoque", Vector3(0, 0.2, 0)]]) # la que se llevó el viento
	for i in 6:
		_salinar(i%3*3.8-3.8, -4.2+floori(i/3.0)*3, 0, [[Vector3(2.7, 0.1, 0.9), "madera_tabla", Vector3(0, 0.8, -0.3)], [Vector3(2.5, 1.2, 0.12), "madera_viga", Vector3(0, 0.2, -0.3)], [Vector3(2.5, 0.8, 0.4), "madera_tabla", Vector3(0, 0.02, 0.7)]])
	pon("mesa", 3.6, -7.2, 0.1)
	pon("libros", 3.4, -7.2, 0.5, 1.0, 1.1)
	pon("campana", 9.6, -4.0, -PI*0.5, 0.8)
	for i in 8: # la rayuela, pintada con cal
		var par := i % 3 == 1
		for lado: float in ([-0.45, 0.45] if par else [0.0]):
			_salinar(8.6+lado, 1.6+i*0.95, 0, [[Vector3(0.8, 0.5, 0.8), "marmol_aguja", Vector3(0, -0.2, 0)]])
	planta("arbol_muerto_a", -11.0, -3.0, 0.9, -0.1)
	brillo(0, -7.6, 3.0, 2.0, 9)
	farol(5.4, 6.6)
	marca("abecedario_cal", "abecedario_cal", "inscripcion", "Compará las letras del pizarrón", 0, -7.4, "Letra por letra sale entera: «Una pena por casa, ni una alegría más». Abajo, con mano de chico: «¿y la risa cuánto vale?».")
	manada("sl_pez_lagrima", ["pez_lagrima"], 3, 0, 6.6, 4.0)
	manada("sl_manta_de_cal", ["manta_de_cal"], 2, 11.0, -9.6, 3.0)
	manada("sl_esponja_fiebre", ["esponja_fiebre", "pez_lagrima"], 3, -10.0, 4.6, 3.0)
	inscripcion("tablilla", 3.0, 12.6, "Escuela de Cal", "Escribí tu pena con tiza. El viento del este la corrige.")
	recurso("hierba", -6.4, 11.4)
	cofre(premio(2), -3.6, -11.6, PI)
	zona_mision("sl_escuela", "Escuela de Cal", 17)

func sl_coro() -> void:
	giro = 2.4
	# Nueve columnas en herradura, de la voz más grave a la más aguda, y delante de cada una su tubo de bronce.
	for i in 9:
		var ang := PI + PI*i/8
		pon("columna_coral", 11*cos(ang), 11*sin(ang), ang, 1.05-0.06*i)
		var alto := 4.2-0.3*i
		_salinar(8.2*cos(ang), 8.2*sin(ang), -PI*0.5-ang, [[Vector3(0.7, alto+0.8, 0.5), "bronce", Vector3(0, alto*0.5-0.4, 0)], [Vector3(0.5, 0.5, 0.56), "obsidiana", Vector3(0, 0.8, 0)], [Vector3(1.1, 1.0, 0.9), "piedra_rustica", Vector3(0, -0.24, 0)]])
	pon("estatua_guardian", 0, -14.4, PI)
	_salinar(0, 0, 0, [[Vector3(3.2, 1.2, 3.2), "marmol_aguja", Vector3(0, -0.3, 0)], [Vector3(0.14, 1.5, 0.14), "bronce", Vector3(0, 0.9, -0.8)], [Vector3(0.9, 0.08, 0.6), "bronce", Vector3(0, 1.66, -0.8), 0.1]]) # el atril de quien dirigía
	brillo(0, -4.0, 2.6, 2.6, 12)
	brillo(0, -12.6, 2.0, 1.2, 6, Color("ffd9a0"))
	marca("nombre_pagado_1", "nombre_pagado", "lapida", "Escuchá la primera columna", -6.6, -1.0, "Canta «Funes». Pagaron un entierro y tres cumpleaños.")
	marca("nombre_pagado_2", "nombre_pagado", "lapida", "Escuchá la tercera columna", -4.0, -5.0, "Canta «Arce». La hija aprendió a caminar un martes. Se lo cobraron el miércoles.")
	marca("nombre_pagado_3", "nombre_pagado", "lapida", "Escuchá la séptima columna", 4.0, -5.0, "Canta «Osorio», con la voz de Irene. Ese nombre lo juntó ella.")
	marca("nombre_pagado_4", "nombre_pagado", "lapida", "Escuchá la última columna", 6.6, -1.0, "Ésta todavía no canta. Tiene grabado el nombre de la hija de Darío.")
	manada("sl_basilica_coral", ["basilica_coral"], 2, 0, 6.4, 3.5)
	manada("sl_coro_desafinado", ["caracola_tono", "pez_lagrima"], 2, -10.0, 7.0, 3.0)
	inscripcion("tablilla", 4.6, 11.8, "Coro de los Pólipos", "Cada columna canta el nombre de una familia que ya pagó.")
	recurso("esencia", 11.4, 5.6)
	cofre(premio(2), 3.0, -14.0, 2.6)
	zona_mision("sl_coro", "Coro de los Pólipos", 17)

func sl_cuentas() -> void:
	giro = -0.6
	_casa_cal(-9, -6, PI)
	# El reloj de sol: las horas que ya se vendieron están cortadas al ras.
	for i in 12:
		var a := TAU*i/12
		var alto := 0.4 if i in [2, 3, 7, 10] else 1.2
		_salinar(4+cos(a)*5, -4+sin(a)*5, -a, [[Vector3(0.6, alto+0.6, 0.6), "marmol_aguja", Vector3(0, alto*0.5-0.3, 0)]])
	_salinar(4, -4, 0, [[Vector3(1.6, 0.9, 1.6), "piedra_rustica", Vector3(0, -0.1, 0)], [Vector3(0.25, 4, 0.3), "bronce", Vector3(-0.5, 2.0, 0), 0.32]])
	# El ábaco de cobrar minutos. A la última fila le faltan cuentas: andan sueltas, y muerden.
	var abaco := []
	for lado: float in [-1.0, 1.0]:
		abaco.append([Vector3(0.3, 4.0, 0.4), "madera_viga", Vector3(lado*2.6, 1.4, 0)])
	abaco.append([Vector3(5.6, 0.3, 0.44), "madera_viga", Vector3(0, 3.3, 0)])
	for k in 4:
		abaco.append([Vector3(5, 0.07, 0.07), "hierro", Vector3(0, 0.6+k*0.7, 0)])
		for j in (2 if k == 0 else 6-k):
			abaco.append([Vector3(0.4, 0.44, 0.44), "cera", Vector3(-2.1+j*0.46+k*0.3, 0.6+k*0.7, 0)])
	_salinar(-5.6, 8.0, 2.5, abaco)
	pon("mesa", -4.4, -1.4, 0.4)
	pon("candelabro", -11.6, -1.6)
	for i in 3:
		pon("urna", -12.6+i*0.1, -2.6-i*1.0, i, 0.8)
	pon("costal", -4.0, -8.4, 0.8)
	pon("barril", -4.4, -7.0)
	brillo(4, -4, 2.8, 2.0, 9, Color("ffd9a0"))
	brillo(-9, -6.4, 2.2, 1.6, 6)
	marca("recibo_pasaje", "recibo_pasaje", "papeles", "Buscá el recibo del pasaje", -6.8, -1.2, "«Un pasaje de ida, a cambio de un dedal de plata. La viajera no subió. La prenda no se devuelve.»")
	manada("sl_garrafa_perlas", ["garrafa_perlas"], 3, 0.6, 7.0, 3.5)
	manada("sl_bogavante_reloj", ["bogavante_reloj"], 2, 11.4, 3.0, 3.0)
	manada("sl_cuentas_mixta", ["bogavante_reloj", "garrafa_perlas"], 2, 1.0, -12.6, 2.5)
	inscripcion("tablilla", 6.0, 11.4, "Lonja del Minuto", "El sol le da cuerda al reloj. El bogavante pasa a cobrar.")
	farol(8.6, 9.4)
	recurso("esencia", 12.6, -6.0)
	cofre(premio(2), -9.0, -6.6, PI)
	zona_mision("sl_cuentas", "Lonja del Minuto", 17)

# El Teatro de las Sombras. La compañía nunca desarmó la gira: cada lugar es un pedazo del mismo teatro, repartido por la ciudad.
func _armar_ts(obra: Node3D, dx: float, dz: float, rumbo := 0.0, dy := 0.0) -> void:
	var at := _en(dx, dz)
	kit.add(root, obra, at.x, at.y, rumbo - giro, dy, "Teatro")

## Boca de escena: dos postes, viga y remate. Las patas se entierran para que no floten en la loma.
func _boca_ts(dx: float, dz: float, ancho: float, alto: float, rumbo := 0.0) -> void:
	var boca := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		boca.add_child(kit.block(Vector3(0.5, alto + 1.6, 0.5), "bronce", Vector3(lado * ancho * 0.5, -1.6, 0)), true)
		boca.add_child(kit.block(Vector3(1.2, 2.2, 1.2), "marmol_aguja", Vector3(lado * ancho * 0.5, -1.6, 0)), true)
	boca.add_child(kit.block(Vector3(ancho + 1.2, 0.48, 0.72), "madera_viga", Vector3(0, alto, 0)), true)
	boca.add_child(kit.box(Vector3(ancho + 2.0, 0.28, 0.95), "bronce", Vector3(0, alto + 0.48, 0)), true)
	_armar_ts(boca, dx, dz, rumbo)

## Paño colgado, con sus pliegues.
func _telon_ts(dx: float, dz: float, ancho: float, alto: float, rumbo := 0.0, mat := "tela") -> void:
	var telon := Node3D.new()
	var pliegues := ceili(ancho / 0.6)
	for i in pliegues:
		telon.add_child(kit.box(Vector3(ancho / pliegues + 0.08, alto + 0.8, 0.2), mat, Vector3((i + 0.5) * ancho / pliegues - ancho * 0.5, -0.8, 0.13 if i % 2 == 0 else -0.13)), true)
	telon.add_child(kit.solid(Vector3(ancho, alto + 0.8, 0.45), Vector3(0, -0.8, 0)), true)
	_armar_ts(telon, dx, dz, rumbo)

## Butaca de platea: mira hacia -Z. Con `luto`, alguien la dejó reservada.
func _butaca_ts(dx: float, dz: float, rumbo := 0.0, luto := false) -> void:
	var b := Node3D.new()
	b.add_child(kit.block(Vector3(0.86, 0.2, 0.8), "cuero", Vector3(0, 0.36, 0)), true)
	b.add_child(kit.block(Vector3(0.92, 1.45, 0.16), "cuero", Vector3(0, -0.1, 0.44)), true)
	for lado: float in [-1.0, 1.0]:
		b.add_child(kit.box(Vector3(0.14, 1.1, 0.8), "madera_viga", Vector3(lado * 0.48, -0.42, 0.02)), true)
	if luto:
		b.add_child(kit.box(Vector3(0.24, 0.98, 0.22), "obsidiana", Vector3(0.12, 0.4, 0.44)), true)
	_armar_ts(b, dx, dz, rumbo)

## Espejo de pie, con marco de bronce y sus bombitas. El vidrio mira hacia +Z.
func _espejo_ts(dx: float, dz: float, rumbo := 0.0) -> void:
	var e := Node3D.new()
	e.add_child(kit.block(Vector3(2.5, 4.1, 0.3), "bronce", Vector3(0, -0.5, -0.1)), true)
	e.add_child(kit.box(Vector3(2.0, 3.0, 0.1), "cristal", Vector3(0, 0.35, 0.05)), true)
	for i in 5:
		for lado: float in [-1.0, 1.0]:
			e.add_child(kit.box(Vector3(0.14, 0.14, 0.14), "oro", Vector3(lado * 1.12, 0.5 + i * 0.65, 0.1)), true)
	_armar_ts(e, dx, dz, rumbo)

## Candilejas en fila sobre su canaleta. Alumbran hacia -Z.
func _candilejas_ts(dx: float, dz: float, n: int, rumbo := 0.0, dy := 0.0) -> void:
	var fila := Node3D.new()
	fila.add_child(kit.box(Vector3(n * 0.9, 0.6, 0.42), "hierro", Vector3(0, -0.4, 0)), true)
	for i in n:
		var pantalla := kit.cylinder(0.34, 0.26, 0.1, "bronce", Vector3((i - (n - 1) * 0.5) * 0.9, 0.42, 0.18), 12)
		pantalla.rotation.x = -PI * 0.42
		fila.add_child(pantalla, true)
		fila.add_child(kit.cylinder(0.05, 0.02, 0.22, "oro", Vector3((i - (n - 1) * 0.5) * 0.9, 0.2, -0.02), 6), true)
	_armar_ts(fila, dx, dz, rumbo, dy)
	brillo(dx, dz, dy + 0.8, 1.6, minf(n * 1.2, 9.0), Color("ffb35c"))

## Reflector colgado o de pie: apunta hacia -Z y un poco para abajo.
func _reflector_ts(dx: float, dz: float, dy: float, rumbo: float, color: Color, pie := false) -> void:
	var r := Node3D.new()
	var tacho := Node3D.new()
	tacho.rotation.x = -PI * 0.5 - 0.35
	tacho.add_child(kit.cylinder(0.3, 0.42, 0.9, "hierro", Vector3(0, -0.4, 0), 12), true)
	tacho.add_child(kit.cylinder(0.36, 0.36, 0.06, "cristal", Vector3(0, 0.5, 0), 12), true)
	r.add_child(tacho, true)
	if pie:
		r.add_child(kit.block(Vector3(0.14, dy + 0.8, 0.14), "hierro", Vector3(0, -dy - 0.8, 0)), true)
		for i in 3:
			var pata := kit.box(Vector3(0.09, 1.1, 0.09), "hierro", Vector3(sin(TAU * i / 3.0) * 0.4, -dy - 0.3, cos(TAU * i / 3.0) * 0.4))
			pata.rotation = Vector3(-0.5 * cos(TAU * i / 3.0), 0, 0.5 * sin(TAU * i / 3.0))
			r.add_child(pata, true)
	else:
		r.add_child(kit.box(Vector3(0.1, 0.7, 0.1), "hierro", Vector3(0, 0.1, 0)), true)
	_armar_ts(r, dx, dz, rumbo, dy)
	var cae := _dentro_ao(dx, dz, rumbo, 0, -1.6)
	brillo(cae.x, cae.y, dy - 0.6, 1.8, 7, color)

## Atril con la partitura abierta: el que lee mira hacia -Z.
func _atril_ts(dx: float, dz: float, rumbo := 0.0) -> void:
	var a := Node3D.new()
	a.add_child(kit.block(Vector3(0.1, 1.5, 0.1), "hierro", Vector3(0, -0.5, 0)), true)
	var tabla := Node3D.new()
	tabla.position.y = 1.0
	tabla.rotation.x = -0.45
	tabla.add_child(kit.box(Vector3(0.72, 0.5, 0.05), "madera_tabla"), true)
	for lado: float in [-1.0, 1.0]:
		tabla.add_child(kit.box(Vector3(0.3, 0.42, 0.02), "cera", Vector3(lado * 0.16, 0.04, 0.045)), true)
	a.add_child(tabla, true)
	_armar_ts(a, dx, dz, rumbo)

## Puesto de la compañía: fondo, dos costados y toldo. Abierto hacia +Z.
func _puesto_ts(dx: float, dz: float, rumbo: float, toldo := "tela") -> void:
	var p_ := Node3D.new()
	p_.add_child(kit.block(Vector3(5.0, 3.9, 0.22), "madera_tabla", Vector3(0, -1.0, -1.7)), true)
	for lado: float in [-1.0, 1.0]:
		p_.add_child(kit.block(Vector3(0.22, 3.6, 2.6), "madera_tabla", Vector3(lado * 2.4, -1.0, -0.4)), true)
		p_.add_child(kit.block(Vector3(0.26, 3.7, 0.26), "madera_viga", Vector3(lado * 2.4, -1.0, 1.6)), true)
	var techo := _centrado(Vector3(5.6, 0.12, 4.2), toldo)
	techo.position = Vector3(0, 2.85, 0)
	techo.rotation.x = 0.09
	p_.add_child(techo, true)
	for i in 7: # la guarda del toldo
		p_.add_child(kit.box(Vector3(0.74, 0.42, 0.06), toldo if i % 2 == 0 else "cera", Vector3((i - 3) * 0.8, 2.2, 2.05)), true)
	_armar_ts(p_, dx, dz, rumbo)
	_sin_pasto(dx, dz, 2.6)
	brillo(dx, dz, 2.1, 1.3, 6, Color("ffcf8a"))

## Calesita de trajes: cuelgan de un aro y dan la cara para afuera.
func _calesita_ts(dx: float, dz: float, n: int, rumbo := 0.0) -> void:
	var c := Node3D.new()
	c.add_child(kit.block(Vector3(0.24, 4.2, 0.24), "hierro", Vector3(0, -1.0, 0)), true)
	c.add_child(kit.cylinder(1.5, 1.5, 0.1, "bronce", Vector3(0, 2.7, 0), 14), true)
	for i in n:
		var traje := Node3D.new()
		traje.rotation.y = TAU * i / n
		var mat: String = ["tela", "cuero", "plumas", "cera"][i % 4]
		traje.add_child(kit.box(Vector3(0.05, 0.3, 0.05), "hierro", Vector3(0, 2.4, 1.36)), true)
		traje.add_child(kit.box(Vector3(0.8, 0.14, 0.26), mat, Vector3(0, 2.26, 1.36)), true)
		traje.add_child(kit.box(Vector3(0.5, 0.75, 0.24), mat, Vector3(0, 1.52, 1.36)), true)
		traje.add_child(kit.cylinder(0.42, 0.22, 0.95 + 0.12 * (i % 3), mat, Vector3(0, 0.6 - 0.12 * (i % 3), 1.36), 10), true)
		c.add_child(traje, true)
	c.add_child(kit.solid(Vector3(2.4, 2.6, 2.4), Vector3(0, 0.2, 0)), true)
	_armar_ts(c, dx, dz, rumbo)

func ts_luces() -> void:
	giro = 0.5
	# El puente de luces se vino abajo de un lado y nadie lo apagó. Desde entonces alumbra a los que miran.
	_boca_ts(0, -8.2, 13.0, 4.8)
	for i in 5:
		_reflector_ts((i - 2) * 2.3, -8.2, 4.1 + _cota(0, -8.2) - _cota((i - 2) * 2.3, -8.2), PI, Color("ffac50") if i % 2 == 0 else Color("85bfff"))
	var puente := Node3D.new() # el tramo caído
	for lado: float in [-1.0, 1.0]:
		puente.add_child(kit.block(Vector3(7.6, 0.9, 0.18), "hierro", Vector3(0, -0.6, lado * 0.6)), true)
	for i in 7:
		var riel := kit.box(Vector3(0.12, 0.12, 1.5), "bronce", Vector3((i - 3) * 1.15, 0.24, 0))
		riel.rotation.y = 0.5 if i % 2 == 0 else -0.5
		puente.add_child(riel, true)
	_armar_ts(puente, -10.2, 1.0, 1.25)
	_reflector_ts(-8.6, 3.2, 0.5, 2.2, Color("ffac50"))
	# Las dos lentes: la ámbar tiene que barrer primero.
	for lado: float in [-1.0, 1.0]:
		var lente := Node3D.new()
		lente.add_child(kit.block(Vector3(0.9, 1.7, 0.7), "madera_viga", Vector3(0, -0.9, 0)), true)
		for i in 10:
			var gajo := _centrado(Vector3(0.74, 0.2, 0.34), "bronce", TAU * i / 10.0 + PI * 0.5)
			gajo.position = Vector3(cos(TAU * i / 10.0) * 1.05, 1.9 + sin(TAU * i / 10.0) * 1.05, 0)
			lente.add_child(gajo, true)
		var vidrio := kit.cylinder(1.0, 1.0, 0.12, "cera" if lado < 0.0 else "cristal", Vector3(0, 1.9, 0.06), 14)
		vidrio.rotation.x = -PI * 0.5
		lente.add_child(vidrio, true)
		_armar_ts(lente, lado * 3.8, -2.6, lado * 0.25)
		brillo(lado * 3.8, -1.2, 2.0, 2.0, 6, Color("ffac50") if lado < 0.0 else Color("85bfff"))
	_candilejas_ts(0.4, 4.0, 7, PI)
	for i in 5: # el público de la galería: cinco butacas que nadie pagó
		_butaca_ts(0.4 + (i - 2) * 1.6, 8.6 - absf(i - 2) * 0.55, (i - 2) * 0.16)
	pon("escalera_mano", 5.9, -7.2, 0.3)
	pon("caja", 8.2, -5.6, 0.4)
	pon("caja", 8.9, -4.8, 1.1)
	pon("barril", -7.6, -5.8)
	farol(7.2, 9.6)
	inscripcion("tablilla", 5.8, 5.0, "Galería de Candilejas", "No alumbren las butacas durante el saludo.")
	manada("ts_candileja_fugaz", ["candileja_fugaz"], 4, -7.6, 9.4, 4.0)
	manada("ts_telonero_roto", ["telonero_roto", "farandula_doble"], 3, 10.4, -9.4, 3.0)
	manada("ts_farandula_doble", ["farandula_doble"], 2, 12.0, 3.0, 2.5)
	cofre(premio(2), -5.4, -10.6, 0.3)
	marca("accion_ts_mecha", "accion_ts_mecha", "lente", "Girá la lente ámbar hacia las butacas", -3.4, -0.9, "Una columna de polvo cruza la platea. Sobre cada asiento vacío se dibuja una sombra.")
	marca("ts_lente", "ts_lente", "faro", "Girá la lente azul", 3.4, -0.9, "La luz se vuelve azul y los aplausos redoblan. Vienen de arriba.")
	zona_mision("ts_luces", "Galería de Candilejas", 17)

func ts_poleas() -> void:
	giro = -0.6
	# La luna de cartón cuelga de cuatro sogas, y cada soga tiene su nudo. Todo lo demás está para que no se note que pesa.
	var luna := Node3D.new()
	for ex: float in [-1.0, 1.0]:
		for ez: float in [-1.0, 1.0]:
			luna.add_child(kit.block(Vector3(0.45, 10.6, 0.45), "madera_viga", Vector3(ex * 4.2, -2.6, ez * 4.2)), true)
			luna.add_child(kit.cylinder(0.44, 0.44, 0.46, "paja", Vector3(ex * 4.2, 1.0, ez * 4.2), 10), true) # el nudo
		luna.add_child(kit.box(Vector3(0.4, 0.45, 9.4), "madera_viga", Vector3(ex * 4.2, 8.0, 0)), true)
		luna.add_child(kit.box(Vector3(0.09, 2.6, 0.09), "paja", Vector3(ex * 1.3, 5.9, 0)), true)
	luna.add_child(kit.box(Vector3(9.4, 0.4, 0.4), "madera_viga", Vector3(0, 8.4, 0)), true)
	var cara := Node3D.new()
	cara.position = Vector3(0, 4.3, 0)
	cara.rotation = Vector3(PI * 0.5 - 0.12, 0, 0.1)
	cara.add_child(kit.cylinder(2.3, 2.3, 0.4, "hueso", Vector3(0, -0.2, 0), 14), true)
	for q: Array in [[-0.8, -0.7, 0.5], [0.9, -0.2, 0.34], [0.2, -1.4, 0.26]]:
		cara.add_child(kit.cylinder(q[2], q[2], 0.05, "revoque", Vector3(q[0], 0.19, q[1]), 12), true)
	cara.add_child(kit.box(Vector3(0.9, 0.08, 1.3), "madera_tabla", Vector3(-0.1, 0.17, 1.1)), true) # la trampilla
	luna.add_child(cara, true)
	_armar_ts(luna, 0, 0)
	pon("escalera_mano", -4.2, -3.6, PI, 1.3)
	# Los contrapesos, cada uno a la altura de lo que sostiene.
	_boca_ts(-10.0, 3.6, 6.2, 6.0, PI * 0.5)
	for i in 4:
		var bolsa := Node3D.new()
		bolsa.add_child(kit.box(Vector3(0.07, 5.0 - i * 0.9, 0.07), "paja", Vector3(0, 1.0, 0)), true)
		bolsa.add_child(kit.cylinder(0.42, 0.3, 1.05, "tela", Vector3.ZERO, 10), true)
		bolsa.add_child(kit.cylinder(0.33, 0.33, 0.12, "hierro", Vector3(0, 1.0, 0), 10), true)
		_armar_ts(bolsa, -10.0, 5.6 - i * 1.3, i * 0.6, 0.35 + i * 0.9 + _cota(-10.0, 3.6) - _cota(-10.0, 5.6 - i * 1.3))
	# El caballete donde se ata el cabo.
	var caballete := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		for abre: float in [-1.0, 1.0]:
			var pata := _centrado(Vector3(0.18, 2.6, 0.18), "madera_viga", abre * 0.3)
			pata.position = Vector3(abre * -0.42, 0.3, lado * 1.1)
			caballete.add_child(pata, true)
	caballete.add_child(kit.block(Vector3(0.3, 0.3, 2.9), "madera_viga", Vector3(0, 1.4, 0)), true)
	caballete.add_child(kit.cylinder(0.3, 0.3, 0.5, "paja", Vector3(0, 1.3, 0), 10), true)
	_armar_ts(caballete, 7.0, -7.0, 0.5)
	pon("malacate", 2.4, -9.6, 0.2)
	pon("caja", -6.4, -7.4, 0.6)
	pon("costal", -7.2, -6.6, 1.4)
	pon("costal", -12.2, 6.2, 0.3)
	brillo(0, 2.2, 3.4, 2.4, 10, Color("dfe8ff"))
	brillo(0, -2.4, 5.0, 1.6, 8, Color("dfe8ff"))
	farol(6.4, 6.6)
	farol(-6.6, -2.0)
	inscripcion("tablilla", 1.0, 7.4, "Patio de Tramoya", "Verificar siempre los nudos de la luna. La última vez se llevó a un actor.")
	manada("ts_tramoya_violin", ["tramoya_violin"], 2, -2.4, 11.4, 3.5)
	manada("ts_contrapeso_seda", ["contrapeso_seda", "nudo_italiano"], 3, -6.4, -11.4, 3.0)
	manada("ts_nudo_italiano", ["nudo_italiano"], 4, 11.6, 1.0, 3.5)
	cofre(premio(2), 9.8, -9.6, -0.8)
	marca("nudo_luna_1", "nudo_luna", "runa", "Revisá el nudo", -5.3, 5.0, "Este es de Justo: doble vuelta y un tirón. No se movió en años.")
	marca("nudo_luna_2", "nudo_luna", "runa", "Revisá el nudo", 5.4, 3.6, "Está tibio. Algo se frotó contra la soga toda la noche.")
	marca("nudo_luna_3", "nudo_luna", "runa", "Revisá el nudo", 3.8, -5.4, "Lo ataron al revés. Es el nudo de alguien que miraba desde arriba.")
	marca("nudo_luna_4", "nudo_luna", "runa", "Revisá el nudo", -5.4, -4.6, "Entre las hebras hay un pelo trenzado, con una cinta verde.")
	marca("accion_ts_cuerda", "accion_ts_cuerda", "torno", "Fijá la cuerda al caballete", 5.6, -6.0, "La cuerda tira dos veces. Alguien contesta con los nudillos desde la luna de cartón.")
	marca("ts_contrapeso", "ts_contrapeso", "carga", "Soltá el contrapeso", -8.2, 3.4, "La luna roza el suelo. Alguien sale por la trampilla trasera.")
	zona_mision("ts_poleas", "Patio de Tramoya", 17)

func ts_escena() -> void:
	giro = 3.3
	# El único escenario entero. La loma hace de paraíso: desde arriba aplaude gente que no vino.
	var tablas := Node3D.new()
	tablas.add_child(kit.block(Vector3(14.4, 2.0, 7.4), "madera_tabla", Vector3(0, -1.3, 0)), true)
	tablas.add_child(kit.block(Vector3(3.2, 1.65, 0.7), "madera_viga", Vector3(0, -1.3, 4.0)), true) # el escalón
	tablas.add_child(kit.box(Vector3(1.5, 0.06, 1.5), "hierro", Vector3(3.6, 0.7, 0.4)), true) # el escotillón
	tablas.add_child(kit.block(Vector3(13.0, 7.2, 0.2), "obsidiana", Vector3(0, -1.0, -3.4)), true)
	for i in 9: # la ciudad pintada, más linda que la de afuera
		var alto := 1.6 + absf(sin(i * 1.7)) * 2.4
		tablas.add_child(kit.box(Vector3(0.95, alto, 0.12), "marmol_aguja", Vector3((i - 4) * 1.3, 0.7, -3.26)), true)
		tablas.add_child(kit.box(Vector3(0.18, 0.3, 0.06), "oro", Vector3((i - 4) * 1.3 + 0.15, 0.7 + alto * 0.6, -3.18)), true)
	var sol := kit.cylinder(0.9, 0.9, 0.1, "hueso", Vector3(-3.4, 4.9, -3.26), 14)
	sol.rotation.x = PI * 0.5
	tablas.add_child(sol, true)
	_armar_ts(tablas, 0, -7.4)
	_boca_ts(0, -4.2, 16.2, 7.2)
	_telon_ts(-6.0, -5.0, 2.8, 6.9)
	_telon_ts(6.0, -5.0, 2.8, 6.9)
	var bambalina := Node3D.new()
	for i in 13:
		bambalina.add_child(kit.box(Vector3(1.2, 1.1 + 0.35 * absf(i - 6) / 6.0, 0.2), "tela", Vector3((i - 6) * 1.16, 6.15 - 0.35 * absf(i - 6) / 6.0, 0.1 if i % 2 == 0 else -0.1)), true)
	_armar_ts(bambalina, 0, -4.5)
	for lado: float in [-4.0, 4.0]:
		_candilejas_ts(lado, -4.0, 4, 0.0, 0.7 + _cota(0, -7.4) - _cota(lado, -4.0))
	brillo(0, -7.0, 4.2, 2.6, 10, Color("f25473"))
	# El torno del telón, a un costado, y los ramos que tiraron.
	pon("malacate", 10.0, -4.6, -PI * 0.5)
	pon("cadena", 8.5, -4.1, 0.0, 1.6, 7.0)
	for q: Vector2 in [Vector2(-2.2, -1.6), Vector2(2.8, -0.9), Vector2(1.0, 0.4)]:
		var ramo := Node3D.new()
		ramo.add_child(kit.cylinder(0.05, 0.2, 0.55, "paja", Vector3.ZERO, 8), true)
		ramo.add_child(kit.boulder(Vector3(0.5, 0.34, 0.5), "musgo", 1, Vector3(0, 0.62, 0)), true)
		ramo.rotation.x = 1.35
		var tirado := Node3D.new()
		tirado.add_child(ramo, true)
		_armar_ts(tirado, q.x, q.y, q.x * 1.9, 0.18)
	for i in 4: # las sillas de la primera fila, tumbadas de tanto pararse
		pon("silla", -9.0 + i * 1.5, 1.4 + (i % 2) * 0.7, i * 1.3)
	pon("candelabro", -8.9, -2.6)
	farol(5.6, 4.4)
	farol(-10.8, 3.8)
	inscripcion("tablilla", -4.6, 3.8, "Escenario del Último Acto", "Se ruega a las sombras salir junto con su dueño.")
	manada("ts_aplauso_hueco", ["aplauso_hueco"], 4, -6.4, 9.4, 4.0)
	manada("ts_primera_sombra", ["primera_sombra", "dama_abanico"], 2, 1.4, 3.6, 2.2)
	manada("ts_dama_abanico", ["dama_abanico"], 3, 10.4, 7.0, 3.5)
	cofre(premio(2), -5.2, -12.8, PI)
	marca("accion_ts_bis", "accion_ts_bis", "badajo", "Bajá el telón", 8.6, -2.4, "La sombra se encoge hasta encajar otra vez bajo los talones de Perla.")
	zona_mision("ts_escena", "Escenario del Último Acto", 17)

func ts_ropa() -> void:
	giro = -0.9
	# En el medio quedó el molde grande, el primero que se tejió. Los trajes dan vueltas alrededor y las tijeras montan guardia.
	var horma := Node3D.new()
	horma.add_child(kit.block(Vector3(0.36, 6.0, 0.36), "madera_viga", Vector3(0, -1.2, 0)), true)
	for i in 9:
		var ancho: float = [1.05, 1.2, 1.1, 0.85, 0.7, 0.85, 1.05, 1.1, 0.7][i]
		horma.add_child(kit.cylinder(ancho, ancho, 0.14, "paja", Vector3(0, 0.7 + i * 0.44, 0), 14), true)
	for i in 8:
		var a := TAU * i / 8.0
		horma.add_child(kit.box(Vector3(0.09, 1.2, 0.09), "paja", Vector3(sin(a) * 1.12, 0.7, cos(a) * 1.12)), true)
		horma.add_child(kit.box(Vector3(0.09, 1.1, 0.09), "paja", Vector3(sin(a) * 0.78, 1.95, cos(a) * 0.78)), true)
		horma.add_child(kit.box(Vector3(0.09, 1.0, 0.09), "paja", Vector3(sin(a) * 1.04, 3.1, cos(a) * 1.04)), true)
	horma.add_child(kit.boulder(Vector3(0.8, 1.0, 0.8), "paja", 0, Vector3(0, 5.2, 0)), true)
	for lado: float in [-1.0, 1.0]: # la cinta de medir, a medio cruzar
		horma.add_child(kit.box(Vector3(0.12, 2.4, 0.05), "oro", Vector3(lado * 0.5, 1.7, 1.14)), true)
	horma.add_child(kit.solid(Vector3(1.8, 4.6, 1.8)), true)
	_armar_ts(horma, 0.6, -1.4, 0.3)
	brillo(0.6, 0.6, 3.4, 2.0, 8, Color("ffcf8a"))
	_calesita_ts(-7.6, 4.0, 7)
	_calesita_ts(-8.8, -4.6, 6, 0.4)
	_calesita_ts(8.6, 8.2, 5, 0.9)
	# La mesa de corte y las tijeras clavadas en el piso.
	pon("mesa", 5.6, -7.4)
	pon("mesa", 7.4, -7.4)
	for i in 4:
		var rollo := kit.cylinder(0.16, 0.16, 1.5, ["tela", "cuero", "cera", "paja"][i], Vector3.ZERO, 10)
		rollo.rotation = Vector3(PI * 0.5, 0, 0)
		var sobre := Node3D.new()
		sobre.add_child(rollo, true)
		_armar_ts(sobre, 5.2 + i * 0.4, -8.1, 0.1 * i, 1.24)
	var tijeras := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		var hoja := _centrado(Vector3(0.42, 5.2, 0.12), "hierro", lado * 0.3)
		hoja.position = Vector3(lado * 0.3, 1.0, lado * 0.08)
		tijeras.add_child(hoja, true)
		for i in 8:
			var gajo := _centrado(Vector3(0.44, 0.16, 0.18), "bronce", TAU * i / 8.0 + PI * 0.5)
			gajo.position = Vector3(-lado * 0.72 + cos(TAU * i / 8.0) * 0.5, 3.8 + sin(TAU * i / 8.0) * 0.5, lado * 0.08)
			tijeras.add_child(gajo, true)
	_armar_ts(tijeras, 10.6, -2.6, -0.7)
	_espejo_ts(11.6, 2.8, -PI * 0.5)
	# Las dos izquierdas, en su tarima.
	var tablado := Node3D.new()
	tablado.add_child(kit.block(Vector3(2.4, 1.0, 1.7), "madera_viga", Vector3(0, -0.7, 0)), true)
	for lado: float in [-1.0, 1.0]:
		var bota := Node3D.new()
		bota.position = Vector3(lado * 0.52, 0.3, 0)
		bota.rotation = Vector3(0, 0.25 * lado, -0.08)
		bota.add_child(kit.box(Vector3(0.34, 0.24, 0.95), "cuero", Vector3(0, 0.05, -0.18)), true)
		bota.add_child(kit.box(Vector3(0.3, 0.1, 0.26), "madera_viga", Vector3(0, -0.02, 0.2)), true)
		bota.add_child(kit.cylinder(0.17, 0.24, 0.85, "cuero", Vector3(0, 0.26, 0.12), 10), true)
		bota.add_child(kit.cylinder(0.26, 0.26, 0.1, "tela", Vector3(0, 0.86, 0.12), 10), true)
		tablado.add_child(bota, true)
	_armar_ts(tablado, 3.4, 5.6, 0.5)
	brillo(3.4, 5.6, 2.2, 1.6, 5)
	farol(-4.4, -9.4)
	farol(6.6, 1.8)
	inscripcion("tablilla", -2.6, 11.8, "Sastrería de Mimbre", "Un traje por actor. Los dobles traen el suyo.")
	manada("ts_percha_curva", ["percha_curva"], 4, -11.4, 0.0, 3.0)
	manada("ts_sastre_mimbre", ["sastre_mimbre"], 2, 3.4, 11.4, 3.0)
	manada("ts_costura", ["sastre_mimbre", "percha_curva"], 2, 0.6, -10.6, 2.5)
	cofre(premio(2), 9.2, -9.4, -0.5)
	marca("pisada_bota_1", "pisada_bota", "huella", "Mirá la pisada", -4.4, 7.4, "Un pie izquierdo. Al lado, otro izquierdo. El talón marca el tres.")
	marca("pisada_bota_2", "pisada_bota", "huella", "Mirá la pisada", -5.2, -0.6, "Acá giraron juntas. Hay una raya de bastón que ya no las sigue.")
	marca("pisada_bota_3", "pisada_bota", "huella", "Mirá la pisada", 3.0, -5.2, "Las pisadas suben a la mesa de corte y bajan del otro lado, siempre a tiempo.")
	marca("accion_ts_bota", "accion_ts_bota", "corazon", "Descosé la cinta del zapato", 2.4, 7.4, "Las dos botas dejan de zapatear al mismo tiempo.")
	zona_mision("ts_ropa", "Sastrería de Mimbre", 17)

func ts_teatro() -> void:
	giro = -0.3
	# La fachada mira a la plaza y la plaza es el camarín de todos: cada oficio tiene su puesto y comen en la misma mesa.
	_boca_ts(0, -14.0, 15.0, 7.0)
	var frente := Node3D.new()
	frente.add_child(kit.block(Vector3(14.6, 8.4, 0.4), "revoque", Vector3(0, -1.6, -1.0)), true)
	for lado: float in [-1.0, 1.0]:
		frente.add_child(kit.box(Vector3(1.4, 4.4, 0.14), "madera_viga", Vector3(lado * 0.75, -1.2, -0.75)), true)
		frente.add_child(kit.box(Vector3(0.1, 0.5, 0.12), "oro", Vector3(lado * 0.2, 1.0, -0.64)), true)
		for i in 2: # los carteles de las funciones que no se dieron
			frente.add_child(kit.box(Vector3(1.5, 2.2, 0.08), "cera" if i == 0 else "tela", Vector3(lado * (3.0 + i * 2.2), 0.7, -0.76)), true)
			frente.add_child(kit.box(Vector3(0.8, 1.1, 0.1), "obsidiana", Vector3(lado * (3.0 + i * 2.2), 1.0, -0.74)), true)
	frente.add_child(kit.block(Vector3(7.0, 0.3, 2.8), "bronce", Vector3(0, 3.9, 0.6)), true) # la marquesina
	for i in 9:
		frente.add_child(kit.cylinder(0.12, 0.12, 0.16, "oro", Vector3((i - 4) * 0.8, 3.76, 1.8), 8), true)
	frente.add_child(kit.block(Vector3(5.0, 1.65, 1.6), "marmol_aguja", Vector3(0, -1.5, 0)), true) # el umbral
	for lado: float in [-1.0, 1.0]: # la que ríe y la que llora
		var mascara := Node3D.new()
		mascara.position = Vector3(lado * 1.1, 5.7, -0.72)
		mascara.rotation.z = lado * -0.16
		var cara := kit.cylinder(0.85, 0.85, 0.16, "oro" if lado > 0.0 else "hierro", Vector3(0, 0, -0.08), 14)
		cara.rotation.x = PI * 0.5
		mascara.add_child(cara, true)
		for ojo: float in [-1.0, 1.0]:
			mascara.add_child(kit.box(Vector3(0.28, 0.14, 0.08), "obsidiana", Vector3(ojo * 0.32, 0.16, 0.06)), true)
			var boca := _centrado(Vector3(0.42, 0.12, 0.08), "obsidiana", ojo * lado * 0.45)
			boca.position = Vector3(ojo * 0.18, -0.34, 0.09)
			mascara.add_child(boca, true)
		frente.add_child(mascara, true)
	_armar_ts(frente, 0, -14.0)
	brillo(0, -11.8, 3.2, 2.8, 12, Color("ffad6f"))
	pon("silla", -3.6, -11.6, PI)
	pon("silla", -4.4, -11.6, PI)
	pon("piso_circular", 0, -1.6, 0, 1.0, 0.02)
	_sin_pasto(0, -1.6, 5.0)
	# La concha de Irina, sacada del escenario. Desde adentro se le oye la voz a cualquiera.
	var concha := Node3D.new()
	concha.add_child(kit.block(Vector3(3.4, 0.9, 2.2), "madera_tabla", Vector3(0, -0.8, 0)), true)
	for i in 7:
		var a := PI * i / 6.0
		var gajo := _centrado(Vector3(0.95, 0.16, 2.0 + 0.5 * sin(a)), "tela" if i % 2 == 0 else "cuero", a + PI * 0.5)
		gajo.position = Vector3(cos(a) * 1.6, 0.3 + sin(a) * 1.7, 0)
		concha.add_child(gajo, true)
	concha.add_child(kit.block(Vector3(3.0, 1.9, 0.16), "madera_tabla", Vector3(0, -0.1, -0.95)), true)
	concha.add_child(kit.box(Vector3(0.8, 0.5, 0.5), "madera_viga", Vector3(0, 0.1, 0.2)), true)
	concha.add_child(kit.box(Vector3(0.6, 0.06, 0.4), "cera", Vector3(0, 0.6, 0.2)), true)
	_armar_ts(concha, -9.6, -7.4, 0.85)
	brillo(-8.8, -6.6, 1.6, 1.4, 5, Color("ffcf8a"))
	# La torre de Justo: su cielo de repuesto, colgado bajito.
	_boca_ts(10.8, -8.0, 5.2, 6.0, -0.75)
	for i in 3:
		var nube := Node3D.new()
		nube.add_child(kit.box(Vector3(0.07, 3.4 - i * 0.8, 0.07), "paja", Vector3(0, 0.4, 0)), true)
		nube.add_child(kit.boulder(Vector3(1.5, 0.8, 0.5), "nieve", i, Vector3(0, 0.2, 0)), true)
		var en := _dentro_ao(10.8, -8.0, -0.75, (i - 1) * 1.5, 0)
		_armar_ts(nube, en.x, en.y, -0.75, 2.4 + i * 0.8 + _cota(10.8, -8.0) - _cota(en.x, en.y))
	pon("malacate", 13.2, -4.6, -1.2)
	pon("costal", 8.0, -10.2, 0.4)
	# El camarín de Perla y la ropería de Polo, enfrentados.
	_puesto_ts(14.2, 3.0, -PI * 0.5)
	_puesto_ts(-14.2, 3.6, PI * 0.5, "cuero")
	pon("mesa", 15.2, 3.0, PI * 0.5)
	var tocador := Node3D.new()
	tocador.add_child(kit.box(Vector3(1.3, 1.2, 0.1), "bronce"), true)
	tocador.add_child(kit.box(Vector3(1.05, 0.95, 0.06), "cristal", Vector3(0, 0.12, 0.05)), true)
	for i in 4:
		for lado: float in [-1.0, 1.0]:
			tocador.add_child(kit.box(Vector3(0.09, 0.09, 0.09), "oro", Vector3(lado * 0.59, 0.15 + i * 0.3, 0.08)), true)
	_armar_ts(tocador, 15.5, 3.0, -PI * 0.5, 1.08)
	pon("baul", 15.0, 1.2, -PI * 0.5)
	for i in 4: # los trajes en arreglo
		var colgado := Node3D.new()
		var mat: String = ["tela", "plumas", "cera", "cuero"][i]
		colgado.add_child(kit.box(Vector3(0.62, 0.7, 0.2), mat, Vector3(0, 1.4, 0)), true)
		colgado.add_child(kit.cylinder(0.36, 0.2, 0.9, mat, Vector3(0, 0.52, 0), 10), true)
		_armar_ts(colgado, -15.5, 5.0 - i * 0.85, PI * 0.5)
	_armar_ts(kit.box(Vector3(4.7, 0.08, 0.08), "bronce"), -15.5, 3.6, PI * 0.5, 2.1)
	pon("mesa", -13.2, 5.2, 0.0, 0.8)
	pon("maniqui_base", -13.0, 1.8, 0.0, 1.2)
	pon("maniqui_poste", -13.0, 1.8, 0.0, 1.5)
	# El podio de Marta, con tres atriles que la esperan.
	var podio := Node3D.new()
	podio.add_child(kit.block(Vector3(1.8, 1.3, 1.5), "madera_viga", Vector3(0, -1.0, 0)), true)
	podio.add_child(kit.box(Vector3(1.9, 0.08, 1.6), "bronce", Vector3(0, 0.24, 0)), true)
	_armar_ts(podio, -4.6, 12.0)
	for i in 3:
		_atril_ts(-6.8 + i * 2.2, 14.6 + absf(i - 1) * -0.5, (i - 1) * 0.4)
	# La mesa larga.
	pon("mesa", 5.6, 9.8)
	pon("mesa", 7.4, 9.8)
	pon("velas", 6.5, 9.8, 0.0, 0.7, 1.05)
	for lado: float in [-1.0, 1.0]:
		for fondo: float in [-1.0, 1.0]:
			_armar_ts(kit.block(Vector3(0.2, 4.2, 0.2), "madera_viga"), 6.5 + lado * 4.2, 9.8 + fondo * 3.0, 0.0, -1.1)
	var lona := _centrado(Vector3(9.0, 0.1, 6.6), "tela")
	lona.rotation.x = 0.05
	_armar_ts(lona, 6.5, 9.8, 0.0, 3.0)
	brillo(6.5, 9.8, 2.5, 1.8, 8, Color("ffcf8a"))
	for q: Vector2 in [Vector2(-5.4, -10.4), Vector2(6.2, -5.4), Vector2(-8.8, 8.8), Vector2(9.6, 5.4)]:
		farol(q.x, q.y)
	inscripcion("tablilla", 4.6, -10.6, "El Teatro de las Sombras", "Última función. Por enfermedad de la protagonista se presenta su sombra.")
	inscripcion("reglas", -1.6, 5.6, "Indicaciones para los extras", "Cuando el foco sea rojo, salí de la luz. Si el patio se pone violeta, buscá el haz verde o salí del círculo antes del golpe.")
	for q: Array in [["ts_irina1", -7.9, -5.9, -9.6, -7.4], ["ts_irina2", -3.4, -5.0, 0.0, -14.0], ["ts_justo1", 9.0, -6.2, 10.8, -8.0], ["ts_justo2", 12.2, -2.2, 6.0, -2.0],
			["ts_marta1", -4.6, 10.2, -4.6, 14.0], ["ts_marta2", -0.6, 9.4, 4.0, 4.0], ["ts_perla1", 13.4, 3.0, 16.0, 3.0], ["ts_perla2", 2.4, -4.4, 0.0, -14.0],
			["ts_polo1", -13.2, 3.6, -16.0, 3.6], ["ts_polo2", -9.4, 5.6, -4.0, 2.0], ["ts_marquesina", 1.8, -10.0, 0.0, -14.0],
			["ts_mesa1", 4.6, 7.9, 5.0, 9.8], ["ts_mesa2", 6.6, 7.9, 6.6, 9.8], ["ts_mesa3", 4.6, 11.7, 5.0, 9.8], ["ts_mesa4", 6.6, 11.7, 6.6, 9.8], ["ts_mesa5", 9.4, 9.8, 7.4, 9.8]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("irina", -7.9, -5.9)
	_vecino("justo", 9.0, -6.2)
	_vecino("marta", -4.6, 10.2)
	_vecino("perla", 13.4, 3.0)
	_vecino("polo", -13.2, 3.6)
	zona_mision("ts_teatro", "El Teatro de las Sombras", 22)

func ts_foso() -> void:
	giro = 2.7
	# La orquesta se durmió en la mitad de una nota. El órgano la sigue sosteniendo para que nadie se despierte de golpe.
	var organo := Node3D.new()
	organo.add_child(kit.block(Vector3(9.2, 2.9, 1.5), "madera_viga", Vector3(0, -1.2, 0)), true)
	for i in 13:
		var alto := 2.2 + 0.62 * absf(i - 6)
		organo.add_child(kit.cylinder(0.27, 0.32, alto, "bronce", Vector3((i - 6) * 0.68, 1.7, 0), 12), true)
		organo.add_child(kit.box(Vector3(0.26, 0.14, 0.06), "obsidiana", Vector3((i - 6) * 0.68, 2.1, 0.3)), true)
	organo.add_child(kit.solid(Vector3(8.8, 3.0, 0.8), Vector3(0, 1.7, 0)), true)
	organo.add_child(kit.block(Vector3(3.0, 0.2, 0.8), "madera_tabla", Vector3(0, 0.9, 1.0)), true)
	for i in 12:
		organo.add_child(kit.box(Vector3(0.2, 0.06, 0.5), "hueso" if i % 3 != 1 else "obsidiana", Vector3((i - 5.5) * 0.23, 1.1, 1.05)), true)
	_armar_ts(organo, 0, -9.0)
	brillo(0, -7.0, 2.4, 2.2, 9, Color("ffb35c"))
	# Dos filas de sillas en abanico alrededor del podio.
	var podio := Node3D.new()
	podio.add_child(kit.block(Vector3(1.8, 1.4, 1.5), "madera_viga", Vector3(0, -1.0, 0)), true)
	_armar_ts(podio, 0, 5.0)
	for fila in 2:
		var n := 4 + fila
		var lejos := 4.4 + fila * 2.6
		for i in n:
			var a := (i - (n - 1) * 0.5) * (0.62 if fila == 0 else 0.44)
			pon("silla", sin(a) * lejos, 5.0 - cos(a) * lejos, PI - a + 0.1 * sin(i * 3.0))
			_atril_ts(sin(a) * (lejos - 1.0), 5.0 - cos(a) * (lejos - 1.0), PI - a)
	# El bombo grande y los timbales, que no caben en ninguna fila.
	var bombo := Node3D.new()
	var aro := kit.cylinder(1.5, 1.5, 1.1, "madera_tabla", Vector3(0, 1.3, -0.55), 14)
	aro.rotation.x = PI * 0.5
	bombo.add_child(aro, true)
	for lado: float in [-1.0, 1.0]:
		var parche := kit.cylinder(1.4, 1.4, 0.06, "cera", Vector3(0, 1.3, lado * 0.58 - 0.03), 14)
		parche.rotation.x = PI * 0.5
		bombo.add_child(parche, true)
		bombo.add_child(kit.box(Vector3(0.2, 1.4, 1.2), "madera_viga", Vector3(lado * 1.0, -0.8, 0)), true)
	bombo.add_child(kit.solid(Vector3(2.8, 3.0, 1.2), Vector3(0, -0.2, 0)), true)
	_armar_ts(bombo, 8.6, -4.4, -0.7)
	for i in 3:
		var timbal := Node3D.new()
		timbal.add_child(kit.cylinder(0.3, 0.66, 0.8, "bronce", Vector3(0, 0.35, 0), 14), true)
		timbal.add_child(kit.cylinder(0.68, 0.68, 0.06, "cera", Vector3(0, 1.14, 0), 14), true)
		timbal.add_child(kit.block(Vector3(0.5, 1.3, 0.5), "hierro", Vector3(0, -0.8, 0)), true)
		_armar_ts(timbal, -7.4 - i * 1.3, -5.4 + i * 1.2)
	farol(-6.2, 6.4)
	farol(5.6, 7.2)
	inscripcion("tablilla", 3.4, 9.6, "Foso de los Músicos", "Compases de silencio a cargo del público.")
	manada("ts_fagot_viudo", ["fagot_viudo"], 3, -8.6, 9.6, 3.5)
	manada("ts_timbal_parche", ["timbal_parche"], 2, -12.0, -1.0, 2.5)
	manada("ts_clave_de_pico", ["clave_de_pico"], 3, 11.4, 4.0, 3.5)
	manada("ts_ensayo_foso", ["timbal_parche", "clave_de_pico"], 2, 10.4, -9.6, 2.5)
	cofre(premio(2), -3.4, -11.4, PI)
	marca("atril_foso_1", "atril_foso", "papeles", "Cerrá el atril", -4.6, 3.0, "La partitura dice «silencio» diecisiete veces. La última está subrayada.")
	marca("atril_foso_2", "atril_foso", "papeles", "Cerrá el atril", 0.0, 2.8, "El violín ronca en la. Los demás le hacen los acordes.")
	marca("atril_foso_3", "atril_foso", "papeles", "Cerrá el atril", 4.6, 3.0, "Alguien anotó, con letra dormida: «No despertar al del bombo. Hace que duerme».")
	marca("accion_ts_silencio", "accion_ts_silencio", "vela", "Guardá la batuta en el estuche", 0.0, 6.8, "Las partituras dejan de temblar. Por un instante se oye respirar al público.")
	zona_mision("ts_foso", "Foso de los Músicos", 17)

func ts_platea() -> void:
	giro = 1.0
	# Una platea entera sin escenario. Las viudas pagaron abono para dos y las butacas aprendieron a cuidar el lugar.
	for fila in 3:
		var lejos := 8.6 + fila * 2.3
		for i in 8:
			var a := ((i - 3.5) * 1.32 + (1.0 if i > 3 else -1.0)) / lejos
			if fila == 2 and i == 6: # la que arrancaron
				continue
			_butaca_ts(sin(a) * lejos, -10.4 + cos(a) * lejos, a, (i * 3 + fila * 5) % 7 == 0)
	_candilejas_ts(0, -8.2, 6)
	var corona := Node3D.new() # la corona que dejaron donde iba el escenario
	corona.add_child(kit.block(Vector3(0.5, 1.7, 0.5), "marmol_aguja", Vector3(0, -0.8, 0)), true)
	for i in 10:
		var gajo := _centrado(Vector3(0.52, 0.26, 0.26), "musgo", TAU * i / 10.0 + PI * 0.5)
		gajo.position = Vector3(cos(TAU * i / 10.0) * 0.7, 1.7 + sin(TAU * i / 10.0) * 0.7, 0)
		corona.add_child(gajo, true)
	corona.add_child(kit.box(Vector3(1.6, 0.2, 0.08), "tela", Vector3(0, 1.0, 0.16)), true)
	_armar_ts(corona, 0, -11.0)
	for lado: float in [-1.0, 1.0]: # los palcos: el de los prismáticos y el que nunca se abrió
		var palco := Node3D.new()
		palco.add_child(kit.block(Vector3(3.8, 3.2, 2.6), "revoque", Vector3(0, -1.2, 0)), true)
		palco.add_child(kit.box(Vector3(4.1, 0.2, 2.9), "bronce", Vector3(0, 2.0, 0)), true)
		palco.add_child(kit.block(Vector3(3.8, 0.8, 0.2), "tela", Vector3(0, 2.2, 1.25)), true)
		palco.add_child(kit.block(Vector3(3.8, 3.2, 0.2), "revoque", Vector3(0, 2.0, -1.2)), true)
		for borde: float in [-1.0, 1.0]:
			palco.add_child(kit.block(Vector3(0.24, 3.2, 2.6), "madera_viga", Vector3(borde * 1.8, 2.0, 0)), true)
		palco.add_child(kit.gable(4.4, 3.4, 1.0, "teja", Vector3(0, 5.2, 0)), true)
		if lado > 0.0:
			palco.add_child(kit.box(Vector3(3.4, 2.4, 0.14), "tela", Vector3(0, 2.8, 1.0)), true)
		_armar_ts(palco, lado * 11.4, -5.6, -lado * 2.0)
	brillo(-10.4, -4.8, 3.6, 1.6, 7, Color("d7b8ff"))
	# La boletería, de espaldas a la platea.
	var caseta := Node3D.new()
	caseta.add_child(kit.block(Vector3(2.4, 2.2, 2.0), "madera_tabla", Vector3(0, -1.0, 0)), true)
	for lado: float in [-1.0, 1.0]:
		caseta.add_child(kit.block(Vector3(0.24, 1.3, 2.0), "madera_viga", Vector3(lado * 1.08, 1.2, 0)), true)
	caseta.add_child(kit.block(Vector3(2.4, 1.3, 0.2), "madera_tabla", Vector3(0, 1.2, -0.9)), true)
	caseta.add_child(kit.box(Vector3(2.7, 0.1, 0.6), "bronce", Vector3(0, 1.2, 1.1)), true)
	for i in 4:
		caseta.add_child(kit.box(Vector3(0.05, 1.2, 0.05), "bronce", Vector3((i - 1.5) * 0.45, 1.3, 0.9)), true)
	caseta.add_child(kit.gable(2.9, 2.6, 0.9, "teja", Vector3(0, 2.5, 0)), true)
	_armar_ts(caseta, 6.8, 9.2, 0.3)
	brillo(7.2, 10.8, 2.0, 1.5, 6, Color("ffcf8a"))
	pon("baranda", 4.4, 11.8, PI * 0.5, 0.7)
	farol(-7.4, 5.6)
	inscripcion("tablilla", 3.4, 7.6, "Platea de las Viudas", "Se prohíbe reservar asientos para difuntos.")
	manada("ts_platea_dentada", ["platea_dentada"], 4, -6.4, 10.0, 3.5)
	manada("ts_monoculo_iris", ["monoculo_iris"], 2, -7.4, -11.8, 2.5)
	manada("ts_boletero_cobre", ["boletero_cobre", "monoculo_iris"], 3, 11.6, 3.0, 3.0)
	cofre(premio(2), 8.6, 7.2, 1.2)
	marca("pulso_1", "ts_pulsos", "badajo", "Marcá el compás", 0.0, -3.4, "Uno. La butaca se hunde un poco, como si alguien se acomodara.")
	marca("pulso_2", "ts_pulsos", "badajo", "Marcá el compás", -6.6, -1.4, "Dos. En la fila de atrás alguien pide silencio.")
	marca("pulso_3", "ts_pulsos", "badajo", "Marcá el compás", 6.4, -0.8, "Tres. Un programa se cae de una falda que no está.")
	marca("pulso_4", "ts_pulsos", "badajo", "Marcá el compás", 0.0, 4.0, "Cuatro. No fuiste vos. Crujió sola, justo a tiempo.")
	zona_mision("ts_platea", "Platea de las Viudas", 17)

func ts_ensayo() -> void:
	giro = -0.25
	# Se ensaya contra los espejos. El que repite bien la escena se va a casa; el reflejo se queda practicando.
	for i in 5:
		var a := (i - 2) * 0.56
		_espejo_ts(sin(a) * 8.6, 1.0 - cos(a) * 8.6, -a)
	brillo(0, -5.0, 2.8, 2.4, 10, Color("ffbc65"))
	var marcas := [[0.0, -2.6], [-2.6, -0.4], [2.8, 0.2], [0.6, 2.2]]
	for q: Array in marcas: # las cruces de cinta: acá se para cada uno
		for lado: float in [-1.0, 1.0]:
			_armar_ts(kit.box(Vector3(0.7, 0.05, 0.12), "oro"), q[0], q[1], lado * PI * 0.25, 0.01)
	pon("muneco", -2.6, -0.4, 2.6)
	pon("muneco", 2.8, 0.2, -2.7)
	for i in 3: # el tercero no llegó a tener cuerpo
		pon(["maniqui_base", "maniqui_poste", "maniqui_cabeza"][i], 0.6, 2.2, 0.0, [1.2, 1.5, 1.4][i], 2.06 if i == 2 else 0.0)
	# El piano de ensayo, vertical y de mal humor.
	var piano := Node3D.new()
	piano.add_child(kit.block(Vector3(2.2, 2.3, 0.7), "madera_viga", Vector3(0, -0.6, 0)), true)
	piano.add_child(kit.block(Vector3(2.1, 0.2, 0.5), "madera_viga", Vector3(0, 0.72, 0.55)), true)
	for i in 14:
		piano.add_child(kit.box(Vector3(0.12, 0.05, 0.38), "hueso" if i % 3 != 1 else "obsidiana", Vector3((i - 6.5) * 0.14, 0.92, 0.56)), true)
	piano.add_child(kit.box(Vector3(0.7, 0.44, 0.05), "cera", Vector3(0.1, 1.15, 0.38)), true)
	for lado: float in [-1.0, 1.0]:
		piano.add_child(kit.box(Vector3(0.14, 1.2, 0.14), "madera_viga", Vector3(lado * 0.95, -0.45, 0.72)), true)
	_armar_ts(piano, 8.8, 4.2, -PI * 0.5 - 0.3)
	pon("silla", 7.2, 4.8, -PI * 0.5 - 0.3)
	# La mesa del que dirige, tapada de versiones.
	pon("mesa", -3.8, 6.2, 0.2)
	pon("libros", -4.3, 6.2, 0.4, 1.0, 1.05)
	pon("silla", -4.0, 7.6, 0.2)
	pon("silla", -2.4, 7.2, 0.6)
	for q: Vector2 in [Vector2(-6.2, 5.4), Vector2(-5.8, 7.6), Vector2(5.0, 6.8)]: # las pilas de libretos
		var pila := Node3D.new()
		for i in 6:
			var tomo := kit.box(Vector3(0.62, 0.16, 0.46), "cera" if i % 2 == 0 else "cuero", Vector3(sin(i * 2.0 + q.x) * 0.06, i * 0.16 - 0.2, 0))
			tomo.rotation.y = sin(i * 1.7 + q.y) * 0.4
			pila.add_child(tomo, true)
		pila.add_child(kit.solid(Vector3(0.6, 0.86, 0.5)), true)
		_armar_ts(pila, q.x, q.y, q.x)
	farol(4.0, 9.6)
	farol(-9.6, 0.4)
	inscripcion("tablilla", 1.4, 9.2, "Sala de Ensayo", "El libreto se lee en voz baja. La última página todavía escucha.")
	manada("ts_libreto_suelto", ["libreto_suelto"], 4, -11.4, 8.0, 3.5)
	manada("ts_lectura", ["farandula_doble", "libreto_suelto"], 3, 11.6, -3.4, 3.0)
	cofre("raro", 1.4, -10.0, PI)
	recurso("esencia", -11.2, -6.4)
	marca("ts_acotacion_1", "ts_acotacion", "pluma", "Levantá la hoja", -5.2, 4.2, "Ámbar a la izquierda, antes de que entre nadie. Al margen hay un dibujo de un sol con pestañas.")
	marca("ts_acotacion_2", "ts_acotacion", "pluma", "Levantá la hoja", 3.0, -4.2, "Azul a la derecha, cuando el actor miente. Está escrito con crayón, sin salirse del renglón.")
	marca("ts_acotacion_3", "ts_acotacion", "pluma", "Levantá la hoja", 6.8, 7.4, "Nunca juntas. Si se cruzan, el que miente se ve.")
	zona_mision("ts_ensayo", "Sala de Ensayo", 17)

func ts_humo() -> void:
	giro = 1.9
	# Los carromatos formaron ronda con los espejos para adentro. El humo es el que usaban para desaparecer; a uno le salió bien.
	for q: Array in [[-8.4, -3.8, 1.1], [7.8, -5.4, -0.8]]:
		var carro := Node3D.new()
		carro.add_child(kit.block(Vector3(4.6, 2.1, 2.2), "madera_tabla", Vector3(0, 0.75, 0)), true)
		carro.add_child(kit.block(Vector3(4.0, 1.4, 1.2), "madera_viga", Vector3(0, -0.6, 0)), true)
		carro.add_child(kit.gable(5.0, 2.7, 0.9, "tela", Vector3(0, 2.85, 0)), true)
		carro.add_child(kit.box(Vector3(0.9, 1.7, 0.08), "madera_viga", Vector3(-1.2, 0.85, 1.12)), true)
		carro.add_child(kit.box(Vector3(1.3, 0.9, 0.08), "cristal", Vector3(0.9, 1.5, 1.12)), true)
		carro.add_child(kit.box(Vector3(1.5, 0.1, 0.24), "bronce", Vector3(0.9, 1.4, 1.18)), true)
		carro.add_child(kit.block(Vector3(1.1, 1.0, 0.7), "madera_viga", Vector3(-1.2, -0.6, 1.4)), true)
		_armar_ts(carro, q[0], q[1], q[2])
		for borde: float in [-1.0, 1.0]:
			for lado: float in [-1.0, 1.0]:
				var rueda := _dentro_ao(q[0], q[1], q[2], borde * 1.6, lado * 1.22)
				pon("rueda", rueda.x, rueda.y, q[2], 1.0)
		var puerta := _dentro_ao(q[0], q[1], q[2], 0.9, 2.0)
		brillo(puerta.x, puerta.y, 2.2, 1.5, 6, Color("ffbc65"))
	for i in 3: # los tocadores
		var a := (i - 1) * 0.42
		var en := Vector2(sin(a) * 9.0 - 0.4, 0.6 - cos(a) * 9.0)
		pon("mesa", en.x, en.y, -a, 0.9)
		var luna := Node3D.new()
		luna.add_child(kit.box(Vector3(1.2, 1.3, 0.1), "bronce", Vector3(0, 0, -0.25)), true)
		luna.add_child(kit.box(Vector3(0.95, 1.05, 0.06), "cristal" if i != 1 else "obsidiana", Vector3(0, 0.12, -0.19)), true) # el del medio ya no refleja
		for k in 4:
			for lado: float in [-1.0, 1.0]:
				luna.add_child(kit.box(Vector3(0.09, 0.09, 0.09), "oro", Vector3(lado * 0.54, 0.16 + k * 0.32, -0.16)), true)
		_armar_ts(luna, en.x, en.y, -a, 0.97)
	brillo(-0.4, -7.2, 2.0, 1.8, 7, Color("ffbc65"))
	# El panel de las caras. Falta una.
	var panel := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		panel.add_child(kit.block(Vector3(0.2, 3.8, 0.2), "madera_viga", Vector3(lado * 1.9, -1.0, 0)), true)
	panel.add_child(kit.block(Vector3(3.8, 1.9, 0.14), "tela", Vector3(0, 0.8, 0)), true)
	for i in 8:
		if i == 5:
			continue
		var cara := Node3D.new()
		cara.position = Vector3((i % 4 - 1.5) * 0.88, 2.2 - floori(i / 4.0) * 0.9, 0.1)
		cara.rotation.z = sin(i * 2.3) * 0.2
		var ovalo := kit.cylinder(0.3, 0.3, 0.1, ["hueso", "cera", "bronce"][i % 3], Vector3(0, 0, -0.04), 12)
		ovalo.rotation.x = PI * 0.5
		ovalo.scale.z = 1.3
		cara.add_child(ovalo, true)
		for ojo: float in [-1.0, 1.0]:
			cara.add_child(kit.box(Vector3(0.12, 0.06, 0.05), "obsidiana", Vector3(ojo * 0.12, 0.04, 0.05)), true)
		panel.add_child(cara, true)
	_armar_ts(panel, 0.6, -2.6)
	for q: Vector2 in [Vector2(-3.8, -5.2), Vector2(4.2, -1.2), Vector2(-4.4, 2.8)]: # los tachos de humo
		var tacho := Node3D.new()
		tacho.add_child(kit.cylinder(0.42, 0.55, 1.1, "hierro", Vector3(0, -0.5, 0), 12), true)
		tacho.add_child(kit.solid(Vector3(0.8, 1.1, 0.8), Vector3(0, -0.5, 0)), true)
		_armar_ts(tacho, q.x, q.y)
		humo(q.x, q.y, 0.6, 18, 1.0)
	pon("baul", 5.0, -8.6, 0.6)
	pon("baul", -5.6, -8.4, -0.3)
	farol(7.6, 1.4)
	inscripcion("tablilla", -7.2, 3.8, "Camerino de Humo", "Antes de salir, contar los reflejos. Si sobra uno, apagar la luz.")
	manada("ts_escotilla_mimo", ["escotilla_mimo"], 4, 2.6, 9.0, 4.0)
	manada("ts_mascara_humo", ["mascara_humo"], 3, -10.8, 7.6, 3.0)
	manada("ts_camarin_doble", ["dama_abanico", "mascara_humo"], 2, 12.6, 1.6, 2.5)
	cofre(premio(2), -0.4, -11.0, 0.2)
	marca("ts_rostro", "ts_rostro", "muestra", "Recogé la máscara", 0.2, -1.2, "Tiene el pelo corto. Del otro lado del espejo alguien se acomoda una trenza.")
	zona_mision("ts_humo", "Camerino de Humo", 17)

# La Huerta del Trueno. La estructura de los silos conserva el agua en altura.
## Cuelga una obra ya armada, girada `rumbo` respecto del lugar.
func _armar_ht(obra: Node3D, dx: float, dz: float, rumbo := 0.0, dy := 0.0) -> void:
	var at := _en(dx, dz)
	kit.add(root, obra, at.x, at.y, rumbo - giro, dy, "Huerta")

func _soporte_ht(dx: float, dz: float, alto: float, medida: Vector3, mat := "madera_viga", rumbo := 0.0) -> void:
	_armar_ht(_centrado(medida, mat), dx, dz, rumbo, alto)

## Un cable, un caño o una canaleta entre dos puntos del lugar; `alto_a` y `alto_b` se miden desde el suelo de cada punta.
func _tendido_ht(a: Vector2, alto_a: float, b: Vector2, alto_b: float, grosor: Vector2, mat: String) -> void:
	var desde := _en(a.x, a.y)
	var hasta := _en(b.x, b.y)
	var ya := kit.y(desde.x, desde.y) + alto_a
	var yb := kit.y(hasta.x, hasta.y) + alto_b
	var medio := (desde + hasta) * 0.5
	var llano := desde.distance_to(hasta)
	var fuera := Node3D.new()
	var eje := Node3D.new()
	eje.rotation.x = atan2(yb - ya, llano)
	var largo := Vector2(llano, yb - ya).length()
	eje.add_child(kit.box(Vector3(grosor.x, grosor.y, largo), mat, Vector3(0, -grosor.y * 0.5, 0)), true)
	if mat == "bronce" and grosor.x > 0.4: # canaleta: dos bordes y el agua que corre
		for lado: float in [-0.5, 0.5]:
			eje.add_child(kit.box(Vector3(0.08, 0.34, largo), mat, Vector3(lado * grosor.x, 0, 0)), true)
		eje.add_child(kit.box(Vector3(grosor.x - 0.1, 0.05, largo), "cristal", Vector3(0, grosor.y * 0.5 + 0.06, 0)), true)
	fuera.add_child(eje, true)
	kit.add(root, fuera, medio.x, medio.y, RegionKit.face(desde.x, desde.y, hasta.x, hasta.y), (ya + yb) * 0.5 - kit.y(medio.x, medio.y), "Tendido")

func _silo_ht(dx: float, dz: float, r: float, alto: float) -> void:
	var n := Node3D.new()
	n.add_child(kit.cylinder(r, r, alto + 1.0, "madera_tabla", Vector3.DOWN, 16), true)
	n.add_child(kit.solid(Vector3(r*1.65, alto, r*1.65)), true)
	for h: float in [0.1, alto*0.48, alto-0.3]:
		n.add_child(kit.cylinder(r+0.1, r+0.1, 0.22, "hierro", Vector3.UP*h, 16), true)
	n.add_child(kit.cylinder(r+0.45, 0.21, r, "bronce", Vector3.UP*alto, 16), true)
	n.add_child(kit.box(Vector3(0.15, 2.4, 0.15), "bronce", Vector3.UP*(alto+r-0.1)), true)
	_armar_ht(n, dx, dz)
	brillo(dx,dz,alto+r+1.2,2,7,Color("83dfff"))
	_sin_pasto(dx, dz, r)

## Cantero de tablas con una hilera de plantas; con `rumbo` mira para donde venga el agua.
func _semillero_ht(dx: float, dz: float, flor: String, rumbo := 0.0, largo := 6.4) -> void:
	var cajon := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		cajon.add_child(kit.block(Vector3(0.16, 1.0, largo), "madera_tabla", Vector3(lado*0.98, -0.64, 0)), true)
		cajon.add_child(kit.block(Vector3(2, 1.0, 0.14), "madera_tabla", Vector3(0, -0.64, lado*(largo*0.5-0.07))), true)
	cajon.add_child(kit.box(Vector3(1.8, 0.9, largo - 0.2), "pasto_tierra", Vector3(0, -0.7, 0)), true)
	_armar_ht(cajon, dx, dz, rumbo)
	for j in 5:
		var mata := _dentro_ao(dx, dz, rumbo, 0, (j - 2) * largo * 0.185)
		planta(flor, mata.x, mata.y, 1.36, 0.18 + _cota(dx, dz) - _cota(mata.x, mata.y))

func _refugio_ht(dx: float, dz: float, ang: float, techo := "paja") -> void:
	var n := Node3D.new()
	# Las paredes bajan un metro más que el piso: en la loma ninguna queda en el aire.
	for lado: float in [-1.0, 1.0]:
		n.add_child(kit.block(Vector3(0.28, 4, 5.5), "madera_tabla", Vector3(lado*2.61,-1,0)), true)
		n.add_child(kit.block(Vector3(1.36, 4, 0.24), "revoque", Vector3(lado*1.87,-1,-2.61)), true)
		n.add_child(kit.block(Vector3(0.25, 4, 0.25), "madera_viga", Vector3(lado*2.5,-1,-3.69)), true)
	n.add_child(kit.block(Vector3(5,4,0.24),"revoque",Vector3(0,-1,2.61)),true)
	n.add_child(kit.gable(6.7,7.4,2.2,techo,Vector3(0,3,-0.56)),true)
	n.add_child(kit.block(Vector3(3.8,1.9,1.1),"madera_viga",Vector3(0,-1,1.52)),true)
	_armar_ht(n, dx, dz, ang)
	_sin_pasto(dx,dz,4)

## Poste de tendido: caño de bronce, cruceta y dos aisladores de loza.
func _poste_ht(dx: float, dz: float, alto: float, rumbo := 0.0) -> void:
	var n := Node3D.new()
	n.add_child(kit.cylinder(0.2, 0.11, alto + 0.8, "bronce", Vector3(0, -0.8, 0), 8), true)
	n.add_child(kit.solid(Vector3(0.36, alto, 0.36)), true)
	n.add_child(kit.box(Vector3(1.7, 0.14, 0.18), "madera_viga", Vector3(0, alto - 0.9, 0)), true)
	for lado: float in [-0.7, 0.7]:
		n.add_child(kit.cylinder(0.13, 0.08, 0.3, "marmol_aguja", Vector3(lado, alto - 0.76, 0), 8), true)
	n.add_child(kit.cylinder(0.05, 0.01, 1.1, "hierro", Vector3(0, alto, 0), 8), true)
	_armar_ht(n, dx, dz, rumbo)

## Barrilete en su caña. La vela gira sobre su centro, así queda de punta y no colgada de una esquina.
func _barrilete_ht(dx: float, dz: float, alto: float, rumbo: float, color: String) -> void:
	var n := Node3D.new()
	n.add_child(kit.cylinder(0.09, 0.05, alto + 0.8, "madera_viga", Vector3(0, -0.8, 0), 8), true)
	n.add_child(kit.solid(Vector3(0.24, alto, 0.24)), true)
	var vela := Node3D.new()
	vela.position = Vector3(0, alto + 0.5, -0.12)
	vela.rotation = Vector3(-0.3, 0, PI * 0.25)
	for q: Vector2 in [Vector2(-0.44, -0.44), Vector2(0.44, 0.44), Vector2(-0.44, 0.44), Vector2(0.44, -0.44)]:
		vela.add_child(_lana(kit.box(Vector3(0.86, 0.86, 0.05), "tela", Vector3(q.x, q.y - 0.43, 0)), color if q.x == q.y else "lana_cruda"), true)
	n.add_child(vela, true)
	for i in 5: # la cola de moños
		n.add_child(_lana(kit.box(Vector3(0.34 - i * 0.03, 0.12, 0.05), "tela", Vector3(0.12 * sin(i * 1.4), alto - 1.1 - i * 0.42, -0.35 - i * 0.05)), color), true)
	_armar_ht(n, dx, dz, rumbo)

## Los surcos salen en abanico de una sola canilla, y entre surco y surco un riel se lleva los chispazos.
func ht_surco() -> void:
	giro = 0.35
	var fuente := Node3D.new()
	fuente.add_child(kit.cylinder(1.3, 1.15, 1.5, "piedra_rustica", Vector3(0, -0.8, 0), 14), true)
	fuente.add_child(kit.solid(Vector3(2, 0.7, 2)), true)
	fuente.add_child(kit.cylinder(1.0, 1.0, 0.06, "cristal", Vector3(0, 0.62, 0), 14), true)
	fuente.add_child(kit.cylinder(0.14, 0.14, 1.9, "bronce", Vector3.ZERO, 8), true)
	fuente.add_child(kit.box(Vector3(0.16, 0.16, 0.9), "bronce", Vector3(0, 1.75, -0.35)), true)
	_armar_ht(fuente, 1.0, -1.0, -PI * 0.5)
	for i in 5:
		var a := deg_to_rad(-66.0 + 33.0 * i)
		_semillero_ht(1.0 + cos(a) * 7.6, -1.0 + sin(a) * 7.6, ["flor_a", "lavanda", "trigo"][i % 3], PI * 0.5 - a)
		if i < 4:
			var b := a + deg_to_rad(16.5)
			var dir := Vector2(cos(b), sin(b))
			_tendido_ht(Vector2(1, -1) + dir * 1.4, 0.3, Vector2(1, -1) + dir * 11.5, 0.12, Vector2(0.14, 0.14), "bronce")
	# El reparo de las palas y el carro con lo que ya se arrancó.
	_cobertizo_ao(-1.6, -9.4, 4.4, 3.0, 0.2)
	pon("herramientas", -1.6, -10.0, 0.2)
	pon("banco_carpintero", -0.2, -9.0, PI * 0.5 + 0.2)
	pon("carro", -2.6, 7.6, 1.1)
	pon("costal", -1.0, 9.0, 0.6)
	pon("costal", -3.6, 9.6, 2.0, 0.8)
	pon("azada", -2.6, 6.0, 0.8, 1.3, 0.24)
	farol(-0.6, 3.6)
	brillo(8.0, 1.0, 1.6, 1.8, 9, Color("8fe0ff"))
	brillo(-1.6, -9.0, 2.2, 1.6, 7, Color("ffcf8a"))
	inscripcion("tablilla", -2.0, 2.0, "Surcos de Invierno", "El injerto se planta con tormenta. La cosecha se hace con botas de goma.")
	cofre(premio(2), -3.0, -8.4, 1.8)
	recurso("hierba", 12.6, 9.0)
	marca("ht_injerto_1", "accion_ht_brote", "herramientas", "Desenterrá el injerto de la peladura", 10.4, 2.2, "Una chispa sube por el mango de la pala y señala el norte.")
	marca("ht_injerto_2", "accion_ht_brote", "herramientas", "Desenterrá el injerto del medio", 9.2, -6.6, "Sale entero, tibio, con la forma de un puño cerrado.")
	marca("ht_injerto_3", "accion_ht_brote", "herramientas", "Desenterrá el injerto más viejo", 4.0, 7.8, "La raíz silba una nota sola y se calla cuando la mirás.")
	manada("ht_rabanito_rayo", ["rabanito_rayo"], 4, 4.4, -13.2, 3.2)
	manada("ht_espiga_granizo", ["espiga_granizo", "rabanito_rayo"], 3, 14.0, 4.6, 3.0)
	manada("ht_lima_rodante", ["lima_rodante"], 2, 1.4, 12.6, 2.6)
	zona_mision("ht_surco", "Surcos de Invierno", 17)

## Un monte de postes sin orden, atados entre sí, y en el claro la casa que Siro les hizo a las golondrinas.
func ht_cobre() -> void:
	giro = -0.6
	var postes := [[-11.0, -5.0, 6.4], [-5.0, -11.4, 8.2], [3.0, -13.0, 5.4], [9.0, -8.4, 7.6], [13.0, -0.6, 5.8], [4.6, -3.4, 8.8], [-4.4, -2.6, 5.2], [-12.4, 4.0, 7.0]]
	for i in postes.size():
		var q: Array = postes[i]
		_poste_ht(q[0], q[1], q[2], i * 0.9)
	for par: Array in [[0, 1], [1, 2], [2, 3], [3, 4], [5, 3], [6, 5], [6, 1], [7, 0]]:
		var u: Array = postes[par[0]]
		var v: Array = postes[par[1]]
		_tendido_ht(Vector2(u[0], u[1]), float(u[2]) - 0.5, Vector2(v[0], v[1]), float(v[2]) - 0.5, Vector2(0.045, 0.045), "hierro")
	var casa := Node3D.new()
	casa.add_child(kit.block(Vector3(0.4, 4.2, 0.4), "madera_viga", Vector3(0, -0.8, 0)), true)
	casa.add_child(kit.box(Vector3(2.6, 0.16, 2.6), "madera_tabla", Vector3(0, 3.3, 0)), true)
	casa.add_child(kit.box(Vector3(1.8, 1.3, 1.8), "revoque", Vector3(0, 3.46, 0)), true)
	for k in 4: # una puertita por viento
		var cara := Node3D.new()
		cara.rotation.y = PI * 0.5 * k
		cara.add_child(kit.box(Vector3(0.34, 0.44, 0.06), "obsidiana", Vector3(-0.4, 3.9, -0.9)), true)
		cara.add_child(kit.box(Vector3(0.34, 0.44, 0.06), "obsidiana", Vector3(0.4, 3.9, -0.9)), true)
		cara.add_child(kit.box(Vector3(0.05, 0.05, 0.5), "madera_viga", Vector3(0, 3.72, -1.1)), true)
		casa.add_child(cara, true)
	casa.add_child(kit.cylinder(1.7, 0.1, 1.2, "teja", Vector3(0, 4.76, 0), 8), true)
	_armar_ht(casa, -1.0, 4.6, 0.4)
	pon("escalera_mano", 0.6, 5.6, -0.8)
	pon("caja", 1.8, 7.0, 0.5)
	pon("frasco", 1.8, 7.0, 0.0, 2.2, 1.0) # los manguitos de loza, todavía en la caja
	pon("estanteria", -6.4, 8.8, 2.6)
	pon("herramientas", -8.2, 8.0, 2.2)
	brillo(-5.0, -11.4, 7.6, 2.0, 9, Color("65c8ff"))
	brillo(9.0, -8.4, 7.0, 2.0, 9, Color("65c8ff"))
	brillo(-1.0, 4.6, 3.0, 1.6, 8, Color("ffd9a0"))
	farol(3.6, 11.0)
	inscripcion("tablilla", 1.6, 11.6, "Bosque de Pararrayos", "Prohibido colgar camisas de los cables.")
	cofre(premio(2), 11.6, -10.6, -0.7)
	recurso("mineral", -13.0, -8.6)
	marca("ht_poste_1", "accion_ht_cable", "herramientas", "Aislá el poste del claro", -5.8, -1.4, "La loza se pone tibia. Una golondrina se anima a bajar.")
	marca("ht_poste_2", "accion_ht_cable", "herramientas", "Aislá el poste alto", 5.8, -2.4, "El zumbido baja medio tono. Ahora se oyen los grillos.")
	marca("ht_loza_1", "ht_loza", "herramientas", "Encajar el último manguito de loza", 13.6, 1.0, "El último alambre deja de cantar.")
	manada("ht_pararrayos_tuerto", ["pararrayos_tuerto"], 2, -1.0, -7.6, 3.4)
	manada("ht_veleta_loca", ["veleta_loca", "pararrayos_tuerto"], 4, 10.0, 6.4, 3.6)
	manada("ht_poste_raices", ["poste_raices"], 2, -9.6, 0.4, 2.8)
	zona_mision("ht_cobre", "Bosque de Pararrayos", 17)

## Tres silos atados por canaletas: lo que uno larga, otro lo recibe, y al final el aljibe donde se cuenta el agua.
func ht_silo() -> void:
	giro = 0.9
	_silo_ht(-5,-8,3,10)
	_silo_ht(6,-9.4,2.6,13)
	_silo_ht(-12,2,1.8,6)
	_tendido_ht(Vector2(-2.2, -8.2), 7.6, Vector2(3.6, -9.0), 7.6, Vector2(1.28, 0.6), "madera_tabla")
	_tendido_ht(Vector2(-7.4, -6.0), 6.4, Vector2(-11.2, 0.6), 5.4, Vector2(0.7, 0.24), "bronce")
	for q: Array in [[-5.0, -4.7], [6.0, -6.5]]: # las bocas
		var boca := Node3D.new()
		boca.add_child(kit.block(Vector3(2.2, 2.9, 0.5), "hierro", Vector3(0, -0.6, 0)), true)
		boca.add_child(kit.box(Vector3(1.4, 1.3, 0.12), "bronce", Vector3(0, 0.5, 0.28)), true)
		boca.add_child(kit.box(Vector3(0.16, 2.0, 0.16), "bronce", Vector3(0, 1.6, 0.3)), true)
		boca.add_child(kit.box(Vector3(1.1, 0.12, 0.12), "bronce", Vector3(0, 3.0, 0.3)), true)
		_armar_ht(boca, q[0], q[1])
	_tendido_ht(Vector2(-5.0, -4.2), 0.9, Vector2(1.6, 3.4), 0.5, Vector2(0.9, 0.2), "bronce")
	_tendido_ht(Vector2(6.0, -6.0), 0.9, Vector2(3.8, 3.2), 0.5, Vector2(0.9, 0.2), "bronce")
	var aljibe := Node3D.new()
	aljibe.add_child(kit.cylinder(2.7, 2.5, 1.7, "piedra_sillar", Vector3(0, -1.0, 0), 16), true)
	aljibe.add_child(kit.solid(Vector3(3.9, 0.7, 3.9)), true)
	aljibe.add_child(kit.cylinder(2.25, 2.25, 0.06, "cristal", Vector3(0, 0.66, 0), 16), true)
	_armar_ht(aljibe, 3.0, 5.4)
	for i in 5: # una regla por cada isla vecina, con la marca de lo que se le debe
		var a := TAU * i / 5.0
		_soporte_ht(3.0 + cos(a) * 3.1, 5.4 + sin(a) * 3.1, 0.7, Vector3(0.22, 2.4, 0.08), "madera_tabla", -a + PI * 0.5)
	pon("heno", 11.0, -3.6, 0.4)
	pon("heno", 12.2, -2.4, 1.3)
	pon("carro", 10.6, 0.6, 2.4)
	pon("costal", -8.6, -3.6, 0.9)
	pon("costal", -9.4, -4.6, 2.4)
	pon("costal", -8.0, -4.8, 4.0, 0.9)
	humo(6.0, -9.4, 15.6, 10, 1.2)
	brillo(3.0, 5.4, 1.6, 2.0, 9, Color("83dfff"))
	farol(-1.6, 9.0)
	inscripcion("tablilla", -2.8, 7.6, "Granero de las Nubes", "Devolver una lluvia por cada isla vecina.")
	cofre(premio(2), 12.8, -8.0, -1.2)
	recurso("madera", 12.6, 5.0)
	marca("ht_barlovento", "accion_ht_techo", "herramientas", "Abrí la compuerta de barlovento", -6.8, -3.6, "Un río de vapor sale de la boca del silo. Todavía hay presión en la otra puerta.")
	marca("ht_sotavento", "ht_salida", "herramientas", "Abrí la compuerta de sotavento", 7.8, -5.6, "Una nube cruza el estrecho y empieza a llover sobre los otros cerros.")
	manada("ht_granero_errante", ["granero_errante"], 2, -5.4, 12.0, 3.0)
	manada("ht_espantacielo", ["espantacielo", "espiga_granizo"], 4, 10.6, 9.8, 3.6)
	manada("ht_nube_semilla", ["nube_semilla"], 3, 0.4, -1.6, 3.0)
	zona_mision("ht_silo", "Granero de las Nubes", 17)

## Dos canteros redondos, el verde y el dorado, con el cerezo en el medio. Más abajo, en la ladera, las colmenas de cobre.
func ht_flor() -> void:
	giro = 0.0
	for q: Array in [[-9.0, 4.4, "lavanda", "7aff66"], [-3.0, 7.2, "girasol", "ffbf42"]]:
		var cantero := Node3D.new()
		cantero.add_child(kit.cylinder(2.3, 2.2, 2.3, "piedra_rustica", Vector3(0, -1.4, 0), 14), true)
		cantero.add_child(kit.solid(Vector3(3.3, 0.9, 3.3)), true)
		cantero.add_child(kit.cylinder(2.0, 1.95, 0.1, "pasto_tierra", Vector3(0, 0.86, 0), 14), true)
		_armar_ht(cantero, q[0], q[1])
		for k in 7:
			var r := 0.0 if k == 6 else 1.4
			var mata := Vector2(q[0] + cos(TAU * k / 6.0) * r, q[1] + sin(TAU * k / 6.0) * r)
			planta(q[2], mata.x, mata.y, 1.3, 0.92 + _cota(q[0], q[1]) - _cota(mata.x, mata.y))
		brillo(q[0], q[1], 1.8, 1.8, 7, Color(q[3] as String))
	planta("cerezo", -5.6, 1.4, 1.3)
	pon("escalera_mano", -4.8, 1.8, 1.0)
	banderines(Vector3(-8.0, 2.4, 6.2), Vector3(-4.6, 2.4, 8.2), 5)
	_soporte_ht(-8.0, 6.2, 1.1, Vector3(0.14, 2.8, 0.14))
	_soporte_ht(-4.6, 8.2, 1.1, Vector3(0.14, 2.8, 0.14))
	for q: Array in [[7.6, 8.4, 0.2], [9.6, 10.6, -0.5], [6.4, 11.6, 0.9]]:
		var colmena := Node3D.new()
		colmena.add_child(kit.block(Vector3(1.3, 1.2, 1.3), "madera_viga", Vector3(0, -0.8, 0)), true)
		for k in 4:
			colmena.add_child(kit.cylinder(0.62 - k * 0.11, 0.56 - k * 0.12, 0.34, "bronce", Vector3(0, 0.4 + k * 0.32, 0), 14), true)
		colmena.add_child(kit.box(Vector3(0.3, 0.14, 0.1), "obsidiana", Vector3(0, 0.5, -0.58)), true)
		_armar_ht(colmena, q[0], q[1], q[2])
	pon("cerca", 4.2, 13.6, 0.3, 1.0, -0.3)
	pon("cerca", 1.2, 14.2, 0.1, 1.0, -0.2)
	pon("olla", 11.4, 7.6, 0.4, 0.8)
	pon("caja", 12.2, 8.8, 0.9)
	brillo(8.0, 10.0, 2.0, 1.8, 9, Color("ffb35c"))
	farol(-6.0, 9.8)
	inscripcion("tablilla", -8.6, 9.4, "Cantero de Cobre", "De la verde a la dorada. El revés se hace en otoño.")
	cofre(premio(2), 13.4, 10.6, 1.9)
	recurso("hierba", -11.4, 7.2)
	marca("ht_flor_verde", "accion_ht_polen", "herramientas", "Sacudí el polen sobre la flor verde", -11.0, 2.2, "Una hebra azul queda pegada al guante.")
	marca("ht_flor_dorada", "ht_cruce", "herramientas", "Cruzar el polen", -0.4, 8.8, "Los pétalos se cierran alrededor de la hebra.")
	manada("ht_abeja_cobre", ["abeja_cobre"], 4, 7.8, 14.0, 2.6)
	manada("ht_pistilo_electrico", ["pistilo_electrico", "abeja_cobre"], 2, -7.6, -0.6, 1.8)
	manada("ht_pistilo_bajo", ["pistilo_electrico"], 2, 13.6, 5.4, 2.4)
	zona_mision("ht_flor", "Cantero de Cobre", 17)

## El pueblo: casas de paja alrededor de un embudo enorme que junta la lluvia, la mesa larga de Dante y el vivero de Nela.
func ht_huerta() -> void:
	giro = 0.0
	_refugio_ht(-15.6, -4.0, RegionKit.face(-15.6, -4.0, -8.0, -1.4)) # la cocina de Dante
	_refugio_ht(-5.0, -15.0, RegionKit.face(-5.0, -15.0, -2.0, -4.0), "teja") # el rancho de Tula
	_refugio_ht(9.4, -13.4, RegionKit.face(9.4, -13.4, 2.0, -2.0)) # el depósito de Cora
	_refugio_ht(16.0, 3.6, RegionKit.face(16.0, 3.6, 5.0, 2.0), "teja") # el taller de Siro, bajito para no subir a ningún lado
	_silo_ht(0,0,1.86,4)
	var embudo := Node3D.new() # el paraguas dado vuelta: lo que cae arriba baja al silo
	embudo.add_child(kit.cylinder(0.5, 3.9, 1.5, "bronce", Vector3(0, 8.0, 0), 16), true)
	embudo.add_child(kit.cylinder(0.24, 0.24, 2.2, "bronce", Vector3(0, 5.9, 0), 8), true)
	for k in 3:
		var pata := Node3D.new()
		pata.rotation.y = TAU * k / 3.0
		pata.add_child(kit.block(Vector3(0.26, 9.6, 0.26), "madera_viga", Vector3(0, -1.2, -3.0)), true)
		embudo.add_child(pata, true)
	_armar_ht(embudo, 0, 0, 0.5)
	# El vivero: armazón de madera, vidrio a los costados y techo a dos aguas.
	var vivero := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		vivero.add_child(kit.block(Vector3(0.14, 1.6, 7.0), "madera_tabla", Vector3(lado * 2.3, -0.8, 0)), true)
		vivero.add_child(kit.box(Vector3(0.05, 1.7, 7.0), "cristal", Vector3(lado * 2.3, 0.8, 0)), true)
		for k in 4:
			vivero.add_child(kit.box(Vector3(0.16, 3.4, 0.16), "madera_viga", Vector3(lado * 2.3, -0.8, -3.42 + k * 2.28)), true)
		vivero.add_child(kit.box(Vector3(0.18, 0.18, 7.2), "madera_viga", Vector3(lado * 2.3, 2.5, 0)), true)
	for k in 4:
		vivero.add_child(kit.gable(5.0, 0.16, 1.4, "madera_viga", Vector3(0, 2.64, -3.42 + k * 2.28)), true)
	vivero.add_child(kit.box(Vector3(0.18, 0.18, 7.2), "madera_viga", Vector3(0, 3.96, 0)), true)
	_armar_ht(vivero, -12.0, 11.0, 0.5)
	for lado: float in [-1.0, 1.0]:
		var hilera := _dentro_ao(-12.0, 11.0, 0.5, lado * 1.35, 0)
		for j in 4:
			var mata := _dentro_ao(-12.0, 11.0, 0.5, lado * 1.5, -2.4 + j * 1.6)
			planta("lavanda" if j % 2 == 0 else "flor_a", mata.x, mata.y, 1.1)
		brillo(hilera.x, hilera.y, 2.0, 1.1, 6, Color("b8ff9a"))
	_sin_pasto(-12, 11, 4)
	# La mesa de las seis, con el silbato del tren colgado de la viga.
	for q: Vector2 in [Vector2(-11.2, -4.2), Vector2(-5.4, -4.2), Vector2(-11.2, 1.8), Vector2(-5.4, 1.8)]:
		_soporte_ht(q.x, q.y, 1.4, Vector3(0.2, 4.0, 0.2))
	for z_: float in [-4.2, 1.8]:
		_tendido_ht(Vector2(-11.6, z_), 3.3, Vector2(-5.0, z_), 3.3, Vector2(0.18, 0.18), "madera_viga")
	for i in 5:
		_tendido_ht(Vector2(-11.2 + i * 1.45, -4.8), 3.45, Vector2(-11.2 + i * 1.45, 2.4), 3.45, Vector2(0.12, 0.12), "madera_viga")
	pon("mesa", -9.2, -1.2)
	pon("mesa", -7.35, -1.2)
	pon("velas", -8.3, -1.2, 0.0, 0.7, 1.05)
	pon("olla", -12.6, -0.6, 0.4)
	fogata(-12.6, 1.4)
	pon("lena", -14.0, 1.4, PI * 0.5)
	brillo(-8.3, -1.2, 2.8, 1.8, 9, Color("ffcf8a"))
	# El banco de injertos, el rincón de Siro y los sacos que Cora no termina de devolver.
	_semillero_ht(5.6, 13.4, "girasol", PI * 0.5 + 0.25)
	_semillero_ht(1.0, 16.6, "lavanda", PI * 0.5 - 0.1)
	pon("mesa_alquimia", 7.6, 9.4, RegionKit.face(7.6, 9.4, 5.0, 10.6))
	pon("herramientas", 9.4, 10.6, -0.8)
	pon("banco_carpintero", 11.2, 6.4, -0.4)
	pon("rueda", 12.6, 7.4, 1.0)
	pon("escalera_mano", 12.4, -0.6, PI * 0.5, 1.0, 0.1).rotation.x = PI * 0.5 # acostada en el piso, que es como a él le gusta
	_poste_ht(9.6, -2.6, 3.0, 0.5)
	pon("nido", 9.6, -2.6, 0.0, 0.4, 2.95)
	pon("costal", 5.6, -9.0, 0.4)
	pon("costal", 6.6, -8.2, 2.2, 0.9)
	pon("caja", 4.4, -9.8, 0.2)
	pon("pozo", -1.6, 10.4, 0.3)
	planta("cerezo", 4.4, 5.4, 1.2)
	planta("arbol_joven", -17.4, 5.0, 1.2)
	planta("cerezo", 18.4, -6.4, 1.1)
	plantas(["flor_a","lavanda"],20,17,21,0.5,1.2)
	banderines(Vector3(-5.4, 3.4, -4.2), Vector3(9.6, 3.2, -2.6), 14)
	for q: Vector2 in [Vector2(-3.6, -8.6), Vector2(4.6, 1.4), Vector2(-6.0, 7.0), Vector2(12.0, -7.0)]:
		farol(q.x, q.y)
	inscripcion("tablilla", 0.8, 6.4, "La Huerta del Trueno", "Si la cosecha truena, no muerdas la raíz.")
	for q: Array in [["ht_tula1", 5.6, 10.4, 7.6, 9.4], ["ht_tula2", 3.4, 15.2, 4.4, 13.8], ["ht_siro1", 10.8, 4.8, 11.2, 6.4], ["ht_siro2", 8.0, -3.6, 9.6, -2.6],
			["ht_cora1", 4.2, -8.0, 5.6, -9.0], ["ht_cora2", 2.6, -2.6, 0.0, 0.0], ["ht_nela1", -9.4, 6.6, -12.0, 11.0], ["ht_nela2", -7.0, 11.8, -9.0, 11.6],
			["ht_dante1", -11.2, -2.4, -12.6, -0.6], ["ht_dante2", -13.0, 3.2, -14.0, 1.4], ["ht_pozo", -3.4, 9.4, -1.6, 10.4], ["ht_cerezo", 2.6, 4.2, 4.4, 5.4],
			["ht_mesa1", -9.6, -3.1, -9.2, -1.2], ["ht_mesa2", -8.2, -3.1, -8.2, -1.2], ["ht_mesa3", -6.8, -3.1, -7.2, -1.2], ["ht_mesa4", -9.2, 0.7, -9.2, -1.2],
			["ht_mesa5", -7.2, 0.7, -7.2, -1.2], ["ht_embudo", -2.8, 2.6, 0.0, 0.0]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("tula", 5.6, 10.4)
	_vecino("siro", 10.8, 4.8)
	_vecino("cora", 4.2, -8.0)
	_vecino("nela", -9.4, 6.6)
	_vecino("dante", -11.2, -2.4)
	zona_mision("ht_huerta", "La Huerta del Trueno", 22)

## Una tetera del tamaño de una casa. El rocío sube por el pico, se enfría en el caño y gotea en tres palanganas.
func ht_tetera() -> void:
	giro = 1.9
	var tetera := Node3D.new()
	tetera.add_child(kit.block(Vector3(5.2, 1.9, 5.2), "ladrillo_oscuro", Vector3(0, -1.0, 0)), true)
	tetera.add_child(kit.box(Vector3(1.5, 0.6, 0.1), "obsidiana", Vector3(0, 0.15, 2.6)), true)
	tetera.add_child(kit.cylinder(1.9, 2.7, 1.5, "bronce", Vector3(0, 0.9, 0), 16), true)
	tetera.add_child(kit.cylinder(2.7, 1.5, 2.0, "bronce", Vector3(0, 2.4, 0), 16), true)
	tetera.add_child(kit.solid(Vector3(4.2, 3.5, 4.2), Vector3(0, 0.9, 0)), true)
	tetera.add_child(kit.cylinder(1.6, 1.2, 0.35, "hierro", Vector3(0, 4.4, 0), 14), true)
	tetera.add_child(kit.cylinder(0.3, 0.42, 0.6, "madera_viga", Vector3(0, 4.75, 0), 10), true)
	for q: Array in [[Vector3(-3.0, 3.4, 0), Vector3(1.8, 0.3, 0.3)], [Vector3(-3.8, 2.0, 0), Vector3(0.3, 1.7, 0.3)], [Vector3(-3.0, 1.8, 0), Vector3(1.8, 0.3, 0.3)]]:
		tetera.add_child(kit.box(q[1], "madera_viga", q[0]), true)
	var pico := Node3D.new()
	pico.position = Vector3(2.2, 2.0, 0)
	pico.rotation.z = -0.8
	pico.add_child(kit.cylinder(0.62, 0.34, 2.9, "bronce", Vector3.ZERO, 12), true)
	tetera.add_child(pico, true)
	_armar_ht(tetera, -5.0, -7.6)
	_sin_pasto(-5.0, -7.6, 4)
	humo(-0.7, -7.6, 4.3, 14, 0.8)
	# El serpentín baja de poste en poste hasta las palanganas.
	var codos := [[-0.8, -7.6, 3.9], [4.0, -8.6, 3.2], [8.6, -5.4, 2.5], [9.6, -0.4, 1.9], [6.4, 3.4, 1.5]]
	for i in codos.size() - 1:
		var u: Array = codos[i]
		var v: Array = codos[i + 1]
		_tendido_ht(Vector2(u[0], u[1]), u[2], Vector2(v[0], v[1]), v[2], Vector2(0.2, 0.2), "bronce")
		_soporte_ht(v[0], v[1], float(v[2]) * 0.5 - 0.5, Vector3(0.2, float(v[2]) + 1.0, 0.2))
	for i in range(2, 5):
		var q: Array = codos[i]
		var palangana := Node3D.new()
		palangana.add_child(kit.cylinder(0.55, 0.85, 0.95, "marmol_aguja", Vector3(0, -0.4, 0), 14), true)
		palangana.add_child(kit.cylinder(0.74, 0.74, 0.05, "cristal", Vector3(0, 0.47, 0), 14), true)
		_armar_ht(palangana, float(q[0]) + 0.9, float(q[1]) + 0.5)
	marca("ht_rocio_1", "accion_ht_infusion", "herramientas", "Llená el cucharón con rocío", 10.8, -4.2, "El metal se empaña. El rocío tiene olor a pasto recién cortado.")
	marca("ht_rocio_2", "accion_ht_infusion", "herramientas", "Llená el cucharón otra vez", 11.8, 0.8, "Esta palangana tiene gusto a hierro. Sirve igual.")
	marca("ht_rocio_3", "accion_ht_infusion", "herramientas", "Juntá las últimas gotas", 8.6, 4.6, "La última gota tarda. Cae cuando dejás de mirarla.")
	_refugio_ht(-11.6, 3.0, RegionKit.face(-11.6, 3.0, 0, 3.0))
	# Una merienda que se levantó y se fue: quedaron las sillas corridas.
	pon("mesa", -1.4, 4.6, 0.3)
	pon("silla", -1.0, 6.2, 2.7)
	pon("silla", -3.4, 5.4, -1.2)
	pon("silla", 0.6, 3.0, 0.7, 1.0, 0.3).rotation.x = PI * 0.5
	pon("frasco", -1.4, 4.6, 0.0, 2.0, 1.18)
	pon("barril", -8.2, 6.6)
	pon("barril", -9.0, 7.6)
	pon("lena", -9.2, -9.4, 0.4)
	brillo(-5.0, -4.4, 1.0, 2.0, 8, Color("ff9a4a"))
	brillo(8.4, -0.4, 1.4, 1.5, 7, Color("a8e6ff"))
	farol(-3.4, 9.6)
	inscripcion("tablilla", -5.4, 9.0, "Casa del Rocío", "El primer vapor es para las flores. El segundo se sirve con pan.")
	cofre(premio(2), -14.2, -3.6, 0.8)
	recurso("hierba", 13.0, -8.0)
	manada("ht_taza_tempestad", ["taza_tempestad"], 3, 1.4, 11.4, 3.0)
	manada("ht_cucharon_cielo", ["cucharon_cielo", "taza_tempestad"], 2, 2.6, -2.2, 2.4)
	manada("ht_caldera_rocio", ["caldera_rocio"], 2, 5.0, -13.2, 2.6)
	zona_mision("ht_tetera", "Casa del Rocío", 17)

## Un parral largo que baja por el filo de la loma, con el lagar de un lado y los toneles del otro.
func ht_parra() -> void:
	giro = 0.0
	for i in 6:
		var z_ := -6.0 + i * 3.4
		for lado: float in [-1.0, 1.0]:
			_soporte_ht(8.0 + lado * 2.1, z_, 1.2, Vector3(0.22, 4.4, 0.22))
			if i < 5:
				_tendido_ht(Vector2(8.0 + lado * 2.1, z_), 3.4, Vector2(8.0 + lado * 2.1, z_ + 3.4), 3.4, Vector2(0.24, 0.24), "madera_viga")
		_tendido_ht(Vector2(5.4, z_), 3.55, Vector2(10.6, z_), 3.55, Vector2(0.2, 0.2), "madera_viga")
		if i < 5:
			for k in 3:
				planta("helecho", 6.5 + k * 1.5, z_ + 1.7, 1.3, 3.3) # la parra enredada arriba
				_armar_ht(_lana(kit.cylinder(0.05, 0.22, 0.55, "tela", Vector3.ZERO, 8), "lana_azul"), 6.9 + k * 1.1, z_ + 1.0 + k * 0.7, 0.0, 2.9)
			# un sol de bronce por tramo: el que maduró cada cosecha
			var sol := Node3D.new()
			sol.add_child(kit.cylinder(0.42, 0.42, 0.08, "oro", Vector3.ZERO, 14), true)
			sol.add_child(kit.box(Vector3(0.03, 0.8, 0.03), "hierro", Vector3(0, 0.08, 0)), true)
			_armar_ht(sol, 8.0, z_, 0.0, 2.72)
	var lagar := Node3D.new()
	lagar.add_child(kit.cylinder(1.9, 1.9, 2.0, "madera_tabla", Vector3(0, -1.0, 0), 16), true)
	lagar.add_child(kit.solid(Vector3(2.9, 1.0, 2.9)), true)
	lagar.add_child(kit.cylinder(1.65, 1.65, 0.05, "obsidiana", Vector3(0, 0.98, 0), 16), true)
	for lado: float in [-1.0, 1.0]:
		lagar.add_child(kit.block(Vector3(0.3, 4.4, 0.3), "madera_viga", Vector3(lado * 2.2, -1.0, 0)), true)
	lagar.add_child(kit.box(Vector3(5.0, 0.36, 0.4), "madera_viga", Vector3(0, 3.2, 0)), true)
	lagar.add_child(kit.cylinder(0.14, 0.14, 1.9, "hierro", Vector3(0, 1.6, 0), 8), true)
	lagar.add_child(kit.cylinder(1.4, 1.4, 0.22, "madera_viga", Vector3(0, 1.4, 0), 14), true)
	_armar_ht(lagar, 1.4, 6.4, 0.5)
	for q: Array in [[13.6, -1.8, 0.2], [14.2, -0.6, 0.9], [13.4, 0.6, 0.0]]:
		pon("barril", q[0], q[1], q[2], 1.15)
	pon("carro", 13.6, 4.4, 1.4)
	pon("caja", 3.6, 9.2, 0.3)
	pon("caja", 4.4, 9.8, 1.1, 0.8)
	pon("escalera_mano", 5.4, 1.6, -PI * 0.5)
	brillo(8.0, -2.6, 2.4, 1.7, 8, Color("ffcf6a"))
	brillo(8.0, 7.6, 2.4, 1.7, 8, Color("ffcf6a"))
	farol(4.4, -7.6)
	inscripcion("tablilla", 6.0, -8.8, "Parral de los Soles", "Una uva por taza. Dos si llueve.")
	cofre(premio(2), 12.4, 9.4, -1.6)
	recurso("madera", 14.0, -5.4)
	marca("ht_uva_1", "ht_uva", "herramientas", "Exprimir la uva", 7.2, -2.4, "Una gota violeta cambia el color de toda la taza.")
	marca("ht_uva_2", "ht_uva", "herramientas", "Exprimir la uva más alta", 8.8, 9.2, "Esta maduró mirando para adentro. Es la más dulce.")
	manada("ht_comadreja_vid", ["comadreja_vid"], 3, 3.4, 1.4, 2.4)
	manada("ht_oruga_siete", ["oruga_siete"], 2, 8.0, 4.0, 1.8)
	manada("ht_racimo_ojo", ["racimo_ojo", "comadreja_vid"], 4, 11.0, -11.4, 2.8)
	zona_mision("ht_parra", "Parral de los Soles", 17)

## El acueducto baja de pila en pila hasta el aljibe, y las flores de noche crecen a lo largo del agua que pierde.
func ht_riego() -> void:
	giro = 1.4
	var pilas := [[-13.0, -5.6, 5.2], [-8.0, -7.4, 4.6], [-3.0, -8.2, 4.0], [2.0, -8.0, 3.4], [7.0, -6.6, 2.8]]
	for i in pilas.size():
		var q: Array = pilas[i]
		var alto: float = q[2]
		_soporte_ht(q[0], q[1], alto * 0.5 - 0.7, Vector3(1.0, alto + 1.2, 1.0), "piedra_rustica", 0.3 - i * 0.16)
		if i > 0:
			var u: Array = pilas[i - 1]
			_tendido_ht(Vector2(u[0], u[1]), float(u[2]) + 0.1, Vector2(q[0], q[1]), alto + 0.1, Vector2(0.9, 0.24), "bronce")
	_tendido_ht(Vector2(7.0, -6.6), 2.9, Vector2(10.4, -4.4), 1.5, Vector2(0.9, 0.24), "bronce")
	var aljibe := Node3D.new()
	aljibe.add_child(kit.cylinder(2.5, 2.3, 2.3, "piedra_sillar", Vector3(0, -1.0, 0), 16), true)
	aljibe.add_child(kit.solid(Vector3(3.6, 1.3, 3.6)), true)
	aljibe.add_child(kit.cylinder(2.0, 2.0, 0.06, "cristal", Vector3(0, 1.26, 0), 16), true)
	aljibe.add_child(kit.cylinder(0.18, 0.18, 1.5, "bronce", Vector3(-1.8, 1.2, 1.0), 8), true)
	aljibe.add_child(kit.cylinder(0.6, 0.6, 0.12, "bronce", Vector3(-1.8, 2.6, 1.0), 14), true)
	_armar_ht(aljibe, 11.4, -3.0)
	pon("rueda", -0.6, -6.8, 0.1, 2.6, -0.5)
	_soporte_ht(-0.6, -7.3, 0.6, Vector3(0.3, 2.6, 0.3))
	_semillero_ht(-9.4, -11.6, "lavanda", PI * 0.5 + 0.2)
	_semillero_ht(-0.4, -12.6, "flor_a", PI * 0.5)
	_semillero_ht(7.6, -11.4, "lavanda", PI * 0.5 - 0.3)
	for q: Vector2 in [Vector2(-5.4, -10.2), Vector2(3.4, -11.0), Vector2(9.6, -8.4)]: # estrellas de noche, a ras del agua
		brillo(q.x, q.y, 0.9, 1.4, 6, Color("9a9cff"))
	pon("barril", 4.4, -5.6)
	pon("barril", 5.2, -4.8)
	pon("herramientas", -11.4, -8.4, 2.9)
	farol(2.0, -3.0)
	inscripcion("tablilla", 3.6, -2.2, "Riego de Medianoche", "Cerrar antes del alba. Las estrellas no saben nadar.")
	cofre(premio(2), -13.6, -9.4, 1.0)
	recurso("hierba", 1.6, -15.2)
	marca("ht_llave_1", "ht_llave", "herramientas", "Retirar la llave", 8.2, -1.8, "La llave está cubierta de escarcha.")
	manada("ht_regadera_noche", ["regadera_noche"], 3, -5.0, -3.6, 2.8)
	manada("ht_regadera_alta", ["regadera_noche", "nube_semilla"], 2, 11.0, -11.0, 2.4)
	zona_mision("ht_riego", "Riego de Medianoche", 17)

## Cinco barriletes en ronda, atados a un mismo carretel. Desde el mirador se ve para qué isla va la lluvia.
func ht_hilo() -> void:
	giro = -2.2
	var carretel := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		carretel.add_child(kit.block(Vector3(0.24, 2.4, 0.5), "madera_viga", Vector3(lado * 1.2, -0.7, 0)), true)
	var rollo := Node3D.new()
	rollo.position = Vector3(-1.1, 1.25, 0)
	rollo.rotation.z = -PI * 0.5
	rollo.add_child(kit.cylinder(0.5, 0.5, 2.2, "cuero", Vector3.ZERO, 14), true)
	for h: float in [0.0, 2.08]:
		rollo.add_child(kit.cylinder(0.8, 0.8, 0.12, "madera_tabla", Vector3(0, h, 0), 14), true)
	carretel.add_child(rollo, true)
	carretel.add_child(kit.solid(Vector3(2.2, 1.8, 1.2)), true)
	_armar_ht(carretel, 0.0, 0.0, 0.2)
	for i in 5:
		var a := deg_to_rad(-160.0 + 35.0 * i)
		var en := Vector2(cos(a), sin(a)) * (10.0 + 1.6 * (i % 2))
		var alto := 5.4 + 0.9 * ((i * 2) % 5)
		_barrilete_ht(en.x, en.y, alto, RegionKit.face(en.x, en.y, 0, 0), ["lana_roja", "lana_mostaza", "lana_azul", "pano_verde", "lana_roja"][i])
		_tendido_ht(en, alto + 0.4, Vector2(0, 0), 1.4, Vector2(0.03, 0.03), "paja")
	var mirador := Node3D.new()
	for q: Vector2 in [Vector2(-1.3, -1.3), Vector2(1.3, -1.3), Vector2(-1.3, 1.3), Vector2(1.3, 1.3)]:
		mirador.add_child(kit.block(Vector3(0.24, 4.6, 0.24), "madera_viga", Vector3(q.x, -1.0, q.y)), true)
	mirador.add_child(kit.block(Vector3(3.2, 0.2, 3.2), "madera_tabla", Vector3(0, 2.6, 0)), true)
	for q: Array in [[0.0, -1.5, 3.2, 0.1], [-1.5, 0.0, 0.1, 3.2], [1.5, 0.0, 0.1, 3.2]]:
		mirador.add_child(kit.box(Vector3(q[2], 0.12, q[3]), "madera_viga", Vector3(q[0], 3.5, q[1])), true)
	mirador.add_child(_lana(kit.gable(3.8, 3.8, 1.1, "tela", Vector3(0, 3.6, 0)), "lana_cruda"), true)
	_armar_ht(mirador, 10.4, 6.0, 0.6)
	var pie := _dentro_ao(10.4, 6.0, 0.6, 0, 1.8)
	pon("escalera_mano", pie.x, pie.y, 0.6)
	pon("caja", -4.0, 2.4, 0.5)
	pon("mastil", -10.8, 3.4)
	pon("costal", -4.8, 1.2, 1.4, 0.8)
	brillo(0.0, 1.4, 2.2, 1.7, 8, Color("ffd9a0"))
	brillo(10.4, 6.0, 3.4, 1.4, 7, Color("ffd9a0"))
	farol(-2.6, 6.0)
	inscripcion("tablilla", -0.8, 5.6, "Loma de los Barriletes", "Para saber dónde llueve mañana, cortá el hilo hoy.")
	cofre(premio(2), 10.4, 6.0, 2.4)
	recurso("madera", -13.0, -1.6)
	marca("ht_viento_1", "ht_viento", "herramientas", "Soltar el hilo", 1.4, 2.0, "La cola del barrilete se estira hacia el granero.")
	manada("ht_azadon_fugitivo", ["azadon_fugitivo"], 3, -8.4, 8.8, 3.0)
	manada("ht_barrilete_nimbo", ["barrilete_nimbo"], 2, 0.0, -5.4, 2.6)
	manada("ht_barrilete_alto", ["barrilete_nimbo", "azadon_fugitivo", "veleta_loca"], 3, 5.4, 12.0, 2.6)
	zona_mision("ht_hilo", "Loma de los Barriletes", 17)

# Batán: tinas de teñido, tendales y telares al alcance del camino. Lo armado gira con `rumbo` y las patas van enterradas.
func _viga_bn(dx: float, dz: float, h: float, dim: Vector3, mat := "madera_viga", ang := 0.0) -> void:
	_armazon_ao(_centrado(dim, mat, ang), dx, dz, 0.0, h)

## Paños, hilos y ovillos teñidos con los mismos colores que las criaturas que salieron de ellos.
func _tenir_bn(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = FIELTRO._material(color, FIELTRO.LUCES, FIELTRO.PINTURAS, "batan_")
	return mi

func _tina_bn(dx: float, dz: float, color: Color) -> void:
	var tina := Node3D.new()
	tina.add_child(kit.cylinder(1.35, 1.68, 1.5, "madera_tabla", Vector3(0, -0.3, 0), 14), true)
	tina.add_child(kit.solid(Vector3(2.62, 1.2, 2.62)), true)
	tina.add_child(kit.cylinder(1.56, 1.56, 0.08, "cristal", Vector3.UP * 1.16, 14), true)
	for i in 14:
		var a := TAU * i / 14
		tina.add_child(kit.box(Vector3(0.12, 1.65, 0.12), "hierro", Vector3(1.56 * sin(a), -0.3, 1.56 * cos(a))), true)
	_armazon_ao(tina, dx, dz)
	brillo(dx, dz, 1.48, 2.1, 5.4, color)

func _telar_bn(dx: float, dz: float, ancho: float, alto: float, rumbo := 0.0, pano := "fieltro_crudo") -> void:
	var telar := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		telar.add_child(kit.block(Vector3(0.32, alto + 0.8, 0.42), "madera_viga", Vector3(lado * ancho * 0.5, -0.8, 0)), true)
		telar.add_child(kit.block(Vector3(0.62, 1.1, 2.1), "madera_viga", Vector3(lado * ancho * 0.5, -0.6, 0)), true)
	for h: float in [0.52, alto - 0.31]:
		telar.add_child(kit.block(Vector3(ancho + 0.8, 0.26, 0.32), "madera_tabla", Vector3(0, h, 0)), true)
	for i in 13:
		telar.add_child(_tenir_bn(kit.box(Vector3(0.046, alto - 0.94, 0.06), "tela", Vector3((i - 6) * ancho / 14, 0.68, 0)), "hilo"), true)
	telar.add_child(_tenir_bn(kit.box(Vector3(ancho * 0.88, 1.36, 0.08), "tela", Vector3(0, 0.7, 0.1)), pano), true)
	telar.add_child(kit.solid(Vector3(ancho, alto, 0.2)), true)
	var rodillo := _tenir_bn(kit.cylinder(0.17, 0.17, ancho, "madera_tabla"), pano) # el paño terminado, apoyado en las patas
	rodillo.position = Vector3(ancho * 0.5, 0.66, 0.6)
	rodillo.rotation.z = PI * 0.5
	telar.add_child(rodillo, true)
	_armazon_ao(telar, dx, dz, rumbo)

## Galpón abierto: el frente mira a −Z y el mostrador va contra la pared del fondo.
func _galpon_bn(dx: float, dz: float, rumbo: float) -> void:
	var n := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		n.add_child(kit.block(Vector3(0.26, 3.8, 5.8), "madera_tabla", Vector3(lado * 3, -0.6, 0)), true)
		n.add_child(kit.block(Vector3(0.24, 3.8, 0.24), "madera_viga", Vector3(lado * 2.9, -0.6, -3.9)), true)
		n.add_child(kit.block(Vector3(1.65, 3.8, 0.28), "madera_tabla", Vector3(lado * 2.18, -0.6, -2.69)), true)
	n.add_child(kit.block(Vector3(6, 3.8, 0.26), "madera_viga", Vector3(0, -0.6, 2.85)), true)
	n.add_child(kit.gable(7.4, 8.6, 2.15, "paja", Vector3(0, 3.2, -0.5)), true)
	n.add_child(kit.block(Vector3(4.4, 1.18, 1.1), "madera_tabla", Vector3(0, -0.3, 1.77)), true)
	_armazon_ao(n, dx, dz, rumbo)
	_sin_pasto(dx, dz, 4.2)

## Soga entre dos postes con paños que llegan casi al piso: tapan la vista y dejan pasar.
func _tendal_bn(dx: float, dz: float, n: int, rumbo: float, colores: Array, alto := 3.0) -> void:
	var tendal := Node3D.new()
	var largo := n * 2.1 + 0.6
	for lado: float in [-1.0, 1.0]:
		tendal.add_child(kit.block(Vector3(0.2, alto + 1.2, 0.2), "madera_viga", Vector3(lado * largo * 0.5, -1.0, 0)), true)
	tendal.add_child(_tenir_bn(kit.box(Vector3(largo, 0.06, 0.06), "paja", Vector3(0, alto - 0.03, 0)), "cordel"), true)
	for i in n:
		var pano := Node3D.new()
		pano.position = Vector3((i - (n - 1) * 0.5) * 2.1, alto, 0)
		pano.rotation.x = rng.randf_range(-0.14, 0.14)
		var cae := alto - rng.randf_range(0.45, 0.9)
		pano.add_child(_tenir_bn(kit.box(Vector3(1.8, cae, 0.06), "tela", Vector3(0, -cae, 0)), colores[i % colores.size()]), true)
		tendal.add_child(pano, true)
	_armazon_ao(tendal, dx, dz, rumbo)

## Fardos de estopa en pirámide, cada uno con el papelito de su casa.
func _fardos_bn(dx: float, dz: float, rumbo: float, filas: int) -> void:
	var pila := Node3D.new()
	for fila in filas:
		for i in filas - fila:
			var at := Vector3((i - (filas - fila - 1) * 0.5) * 1.8, fila * 1.1 - 0.15, 0)
			pila.add_child(kit.block(Vector3(1.7, 1.1, 1.2), "paja", at), true)
			for lado: float in [-0.5, 0.5]:
				pila.add_child(kit.box(Vector3(0.14, 1.12, 1.26), "cuero", at + Vector3(lado, 0, 0)), true)
			pila.add_child(_tenir_bn(kit.box(Vector3(0.34, 0.24, 0.06), "tela", at + Vector3(0, 0.45, 0.6)), "papel"), true)
	_armazon_ao(pila, dx, dz, rumbo)

func _ovillo_bn(dx: float, dz: float, r: float, color: String) -> void:
	var ovillo := Node3D.new()
	var bola := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = r
	esfera.height = r * 2.0
	esfera.radial_segments = 20
	esfera.rings = 10
	bola.mesh = esfera
	ovillo.add_child(_tenir_bn(bola, color), true)
	for i in 3:
		var vuelta := Node3D.new()
		vuelta.rotation = Vector3(i * 1.0, i * 0.7, 0.5)
		vuelta.add_child(_tenir_bn(kit.cylinder(r * 1.03, r * 1.03, r * 0.16, "paja", Vector3(0, -r * 0.08, 0), 14), color), true)
		ovillo.add_child(vuelta, true)
	ovillo.add_child(kit.solid(Vector3.ONE * r * 1.4, Vector3(0, -r * 0.7, 0)), true)
	_armazon_ao(ovillo, dx, dz, rng.randf() * TAU, r * 0.9)

## Hilo tirante entre dos puntos del lugar.
func _hilo_bn(a: Vector3, b: Vector3, color: String) -> void:
	var hilo := Node3D.new()
	var largo := a.distance_to(b)
	var tramo := _tenir_bn(kit.box(Vector3(0.05, 0.05, largo), "paja"), color)
	tramo.rotation.x = -asin((b.y - a.y) / largo)
	hilo.add_child(tramo, true)
	_armazon_ao(hilo, (a.x + b.x) * 0.5, (a.z + b.z) * 0.5, RegionKit.face(b.x, b.z, a.x, a.z), (a.y + b.y) * 0.5)

## Mazo colgado sobre su pila de piedra. Sin cabeza, el mango quedó esperando.
func _mazo_bn(dx: float, dz: float, rumbo: float, cabeza := true) -> void:
	var mazo := Node3D.new()
	mazo.add_child(kit.block(Vector3(2.4, 1.16, 2.2), "piedra_rustica", Vector3(0, -0.4, 0)), true)
	mazo.add_child(_tenir_bn(kit.box(Vector3(1.9, 0.14, 1.5), "tela", Vector3(0, 0.76, 0)), "fieltro_crudo"), true)
	for lado: float in [-1.0, 1.0]:
		mazo.add_child(kit.block(Vector3(0.24, 4.1, 0.3), "madera_viga", Vector3(lado * 1.4, -0.6, 0)), true)
	mazo.add_child(kit.box(Vector3(3.1, 0.28, 0.32), "madera_viga", Vector3(0, 3.36, 0)), true)
	mazo.add_child(kit.box(Vector3(0.28, 1.9, 0.35), "madera_viga", Vector3(0, 1.6, 0)), true)
	if cabeza:
		mazo.add_child(kit.block(Vector3(1.5, 0.95, 1.3), "madera_tabla", Vector3(0, 0.88, 0)), true)
		mazo.add_child(_tenir_bn(kit.box(Vector3(1.56, 0.3, 1.36), "tela", Vector3(0, 0.88, 0)), "fieltro_rojo"), true)
	_armazon_ao(mazo, dx, dz, rumbo)

func bn_esquila() -> void:
	giro = -0.8
	# Un corral redondo con doce tramos de cerca y una tranquera: uno por oveja. La que sobra entra igual.
	for i in 13:
		var a := TAU * i / 13 + PI * 0.5
		if i > 0:
			pon("cerca", 2.6 + cos(a) * 6.7, -3.6 + sin(a) * 6.7, -a - PI * 0.5, 1.0, -0.08)
	pon("cerca_puerta", 0.8, 4.0, 1.3) # la tranquera quedó abierta
	pon("mesa", 2.6, -3.6, 0.5)
	pon("herramientas", 5.6, -7.0, -0.6)
	for q: Array in [[0.4, -6.4, 0.7, "lana"], [1.6, -7.2, 0.5, "lana"], [5.2, -1.6, 0.6, "lana_gris"]]:
		_ovillo_bn(q[0], q[1], q[2], q[3])
	_galpon_bn(-10.4, -4.2, -PI * 0.5)
	pon("heno", -8.4, -2.2, 0.2)
	pon("costal", -10.8, -2.2, 1.2)
	marjal("secadero", -8.6, 3.4, 0.5)
	pon("heno", 10.8, -7.6, PI * 0.5)
	pon("carro", 11.6, 3.6, 1.9)
	plantas(["juncos"], 14, 13.0, 16.5)
	farol(-1.2, 4.6)
	brillo(-10.4, -4.2, 2.4, 1.6, 7)
	brillo(2.6, -3.6, 2.6, 1.8, 9, Color("dfe9ee"))
	inscripcion("letrero", 6.4, 5.4, "Majada del Norte", "El rebaño se cuenta dos veces. Si no coinciden, cobrale el pasto al más chico.")
	manada("bn_cordero_vaho", ["cordero_vaho"], 4, 2.6, -1.4, 3.5)
	manada("bn_esquila_larga", ["esquila_larga", "tijereta_lana"], 4, -3.4, 10.0, 4.5)
	manada("bn_tijereta_lana", ["tijereta_lana", "cordero_vaho"], 2, 12.0, -1.6, 3.0)
	cofre(premio(2), -10.8, -6.1, -PI * 0.5)
	marca("bn_cencerro_1", "bn_cencerro", "badajo", "Contar el cencerro", -4.0, -5.6, "Suena grave. Esta se quedó siempre cerca.")
	marca("bn_cencerro_2", "bn_cencerro", "badajo", "Contar el cencerro", 1.2, -10.8, "Adentro hay un trébol seco, puesto de tope.")
	marca("bn_cencerro_3", "bn_cencerro", "badajo", "Contar el cencerro", 9.4, -4.8, "Tiene un tajo. Es la que saltaba la cerca.")
	marca("bn_cencerro_4", "bn_cencerro", "badajo", "Contar el cencerro", 6.9, 2.4, "Está caliente y no hay ninguna oveja atada.")
	marca("accion_bn_lana", "accion_bn_lana", "herramientas", "Separá el vellón más tibio", 3.4, -5.4, "Una gota de lluvia se escapa de la lana y sube hacia el molino.")
	zona_mision("bn_esquila", "Majada del Norte", 17)

func bn_mazos() -> void:
	giro = 0.4
	# El canal mueve la rueda, la rueda el eje y el eje los mazos. Al del medio le falta la cabeza: salió a caminar.
	for i in 6:
		var tramo := Node3D.new()
		for lado: float in [-1.0, 1.0]:
			tramo.add_child(kit.block(Vector3(0.38, 1.35, 2.9), "piedra_rustica", Vector3(lado * 1.05, -0.6, 0)), true)
		tramo.add_child(_tenir_bn(kit.box(Vector3(1.75, 1.0, 2.9), "cristal", Vector3(0, -0.45, 0)), "agua_honda"), true)
		_armazon_ao(tramo, -7.0, -12.4 + i * 2.8)
	for z_: float in [-14.0, 3.2]:
		_viga_bn(-7.0, z_, 0.55, Vector3(2.5, 2.1, 0.24), "madera_tabla")
	var rueda := Node3D.new()
	for i in 10:
		var rayo := Node3D.new()
		rayo.position.y = 3.5
		rayo.rotation.x = TAU * i / 10
		rayo.add_child(kit.box(Vector3(0.17, 2.6, 0.24), "madera_viga"), true)
		rayo.add_child(kit.box(Vector3(1.4, 1.0, 0.16), "madera_tabla", Vector3(0, 2.0, 0)), true)
		for lado: float in [-0.62, 0.62]:
			rayo.add_child(kit.box(Vector3(0.14, 0.24, 1.66), "madera_viga", Vector3(lado, 2.3, 0)), true)
		rueda.add_child(rayo, true)
	rueda.add_child(kit.solid(Vector3(1.4, 5.4, 4.4), Vector3(0, 0.6, 0)), true)
	_armazon_ao(rueda, -7.0, -6.8)
	_viga_bn(0.0, -6.8, 3.5, Vector3(18.4, 0.3, 0.3), "hierro")
	_viga_bn(-9.0, -6.8, 1.4, Vector3(0.4, 4.4, 0.6))
	for i in 3:
		_mazo_bn(-1.6 + i * 4.6, -6.8, 0.0, i != 1)
	_fardos_bn(10.6, -12.4, 0.3, 2)
	pon("banco_carpintero", 1.0, -11.4, 0.1)
	pon("barril", -3.8, -10.2)
	pon("malacate", -10.6, 1.4, 1.2)
	_tendal_bn(3.6, 13.4, 4, 0.15, ["fieltro_gris", "fieltro_crudo"], 2.6)
	farol(-4.4, 1.6)
	brillo(-7.0, -6.8, 3.0, 1.7, 8, Color("6fb2c8"))
	brillo(3.0, -5.0, 3.0, 2.0, 9)
	inscripcion("letrero", -3.4, 5.8, "Batán Viejo", "Un golpe por cada invierno. Después se cierra el canal.")
	manada("bn_mazo_tierno", ["mazo_tierno"], 3, 9.6, 2.6, 4.5)
	manada("bn_leva_de_molino", ["leva_de_molino", "rata_jabon"], 4, 1.0, 7.6, 4.0)
	manada("bn_levas_del_canal", ["leva_de_molino"], 2, -12.8, -3.6, 2.5)
	cofre(premio(2), 13.0, -8.6, -0.7)
	recurso("mineral", 14.4, -3.0)
	marca("bn_huella_1", "bn_huella", "huella", "Seguir la pisada", 5.4, -3.2, "Marcas de fieltro, redondas, saliendo de la pila.")
	marca("bn_huella_2", "bn_huella", "huella", "Seguir la pisada", 7.6, -1.0, "Acá se paró. Alguien le habló bajito.")
	marca("bn_huella_3", "bn_huella", "huella", "Seguir la pisada", 5.0, 1.8, "Dos pasos de más, y al lado, los de un chico descalzo.")
	marca("accion_bn_mazos", "accion_bn_mazos", "herramientas", "Calzá el mazo de fieltro", 3.0, -5.0, "Bajo el mazo quedan las marcas de dos manos pequeñas.")
	marca("bn_palanca", "bn_palanca", "torno", "Cerrar el canal", -10.2, -11.4, "La rueda se queda quieta y alguien pronuncia el nombre de Mateo.")
	zona_mision("bn_mazos", "Batán Viejo", 17)

func bn_manta() -> void:
	giro = 0.78
	# El telar mira al pueblo. De la manta sale un hilo por casa, y en la punta de cada hilo hay un invierno enroscado.
	_telar_bn(0, -7, 14, 7.4, 0.0, "fieltro_azul")
	for i in 5:
		_viga_bn(i * 2.4 - 4.8, -6.76, 5.05, Vector3(2.21, 4.2 + 0.5 * sin(i), 0.17), "tela")
		brillo(i * 2.4 - 4.8, -6, 3.5, 1.3, 4, Color("8dfda3"))
	for q: Array in [[-13.2, 2.4, 0.9, "fieltro_rojo"], [-8.6, 7.6, 0.6, "fieltro_verde"], [-2.2, 11.4, 1.1, "lana"], [4.4, 11.8, 0.7, "fieltro_rosa"], [9.8, 7.8, 0.85, "fieltro_azul"], [13.6, 1.8, 0.6, "lana_parda"]]:
		_ovillo_bn(q[0], q[1], q[2], q[3])
		var alto: float = q[2]
		_hilo_bn(Vector3(clampf(float(q[0]) * 0.5, -6.0, 6.0), 4.4, -6.65), Vector3(q[0], alto * 1.7, q[1]), "hilo_nieve")
	pon("cama", -11.6, -5.0, 0.9)
	pon("silla", -9.8, -3.8, 2.4)
	pon("velas", 9.6, -8.6)
	pon("escalera_mano", 5.4, -7.5, PI)
	inscripcion("letrero", -5.8, 14.0, "Telar Mayor", "Zurcir de adentro hacia afuera para que los sueños encuentren la puerta.")
	manada("bn_manton_viuda", ["manton_viuda"], 3, 0, 3.4, 5.0)
	manada("bn_devanadora_madre", ["devanadora_madre", "ovillo_fatuo"], 2, 1.0, -12.6, 2.5)
	manada("bn_ovillo_fatuo", ["ovillo_fatuo"], 4, 10.4, 2.6, 3.5)
	cofre(premio(2), -4.6, -10.4, PI)
	marca("accion_bn_memoria", "accion_bn_memoria", "herramientas", "Abrí el primer orillo", -7.6, -4.6, "Salen voces de una cocina. El hilo del otro borde todavía está tenso.")
	marca("bn_borde", "bn_borde", "corazon", "Abrir el orillo derecho", 7.6, -4.6, "Cada ovillo rueda hasta la puerta de una casa.")
	zona_mision("bn_manta", "Telar Mayor", 17)

func bn_lavadero() -> void:
	giro = -PI * 0.5
	# La tarima da la espalda al agua. En la soga larga está el muestrario de Mica: cada paño, un cuarto de hora más tarde.
	tarima(0, -8, 15, 5, 0.24)
	_tina_bn(-5, -7, Color("8be9ff"))
	_tina_bn(5, -7, Color("4338cf"))
	marjal("bote", -12.4, -10.8, 0.4)
	var pileta := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		pileta.add_child(kit.block(Vector3(8.0, 1.4, 0.34), "piedra_rustica", Vector3(0, -0.6, lado * 1.1)), true)
		pileta.add_child(kit.block(Vector3(0.34, 1.4, 2.2), "piedra_rustica", Vector3(lado * 3.84, -0.6, 0)), true)
	pileta.add_child(_tenir_bn(kit.box(Vector3(7.4, 1.1, 1.9), "cristal", Vector3(0, -0.5, 0)), "agua"), true)
	for i in 4: # las tablas de fregar, una por hermana
		var tabla := kit.box(Vector3(0.7, 1.0, 0.08), "madera_tabla", Vector3(-2.7 + i * 1.8, 0.35, 0.8))
		tabla.rotation.x = -0.5
		pileta.add_child(tabla, true)
	_armazon_ao(pileta, 3.4, 1.4, 0.2)
	_tendal_bn(-3.0, 10.6, 6, 0.1, ["sabana", "espuma", "pluma_clara", "hilo_azul", "sapo_azul", "fieltro_azul"], 2.8)
	pon("barril", -8.6, -6.2)
	pon("costal", 8.6, -8.6, 0.8)
	pon("caja", 9.0, -7.0, 0.3)
	plantas(["juncos", "nenufar"], 12, 13.5, 16.5)
	farol(-1.8, -4.4)
	brillo(3.4, 1.4, 1.4, 1.5, 7, Color("8be9ff"))
	inscripcion("letrero", 9.8, 5.6, "Lavadero Azul", "Azul de las seis menos cuarto. No dejar al sol.")
	manada("bn_lavandera_agua", ["lavandera_agua"], 3, -8.4, 2.0, 4.5)
	manada("bn_sapo_azulete", ["sapo_azulete"], 4, 11.4, -2.0, 3.5)
	manada("bn_ratas_del_lavadero", ["rata_jabon", "sapo_azulete"], 3, 4.0, 6.4, 3.0)
	manada("bn_espuma", ["rata_jabon"], 2, -8.0, 13.0, 2.5)
	cofre(premio(2), -0.2, -9.4, 0.0, 0.24)
	marca("bn_anil_1", "bn_anil", "frascos", "Juntar el añil", 7.4, 3.2, "Un terrón de azul, mordido por un sapo.")
	marca("bn_anil_2", "bn_anil", "frascos", "Juntar el añil", -7.4, -1.2, "Mancha los dedos. Va a tardar años en irse.")
	marca("bn_anil_3", "bn_anil", "frascos", "Juntar el añil", 12.6, -8.0, "Alguien lo envolvió en un pañuelo con iniciales.")
	marca("bn_anil_4", "bn_anil", "frascos", "Juntar el añil", -11.6, 6.6, "Está seco por fuera. Adentro sigue siendo de tarde.")
	marca("accion_bn_azul", "accion_bn_azul", "muestra", "Recogé una muestra del baño claro", -5, -4, "El paño se vuelve celeste. Todavía le falta un poco de noche.")
	marca("bn_oscuro", "bn_oscuro", "muestra", "Agregar el último azul", 5, -4, "La tela guarda el color exacto del cielo de las seis menos cuarto.")
	zona_mision("bn_lavadero", "Lavadero Azul", 17)

func bn_aldea() -> void:
	giro = 0.0
	# Cinco galpones alrededor de la tina donde cada casa deja su ovillo. Se duerme al fondo y se trabaja en la puerta.
	for c: Array in [[-12.0, -12.0, -PI * 0.75], [0.0, -14.0, PI], [12.0, -12.0, PI * 0.75], [-14.0, 6.0, -PI * 0.5], [14.0, 6.0, PI * 0.5]]:
		_galpon_bn(c[0], c[1], c[2])
		var rumbo: float = c[2]
		var cama := _dentro_ao(c[0], c[1], rumbo, -2.0, -0.4)
		pon("cama", cama.x, cama.y, rumbo)
		var baul := _dentro_ao(c[0], c[1], rumbo, 2.2, -1.9)
		pon("baul", baul.x, baul.y, rumbo + PI * 0.5)
	_telar_bn(0, 13, 6, 3.7, PI, "fieltro_rosa")
	_tina_bn(0, 0, Color("a3eaba"))
	for q: Array in [[-2.4, -1.4, 0.34, "fieltro_rojo"], [-2.7, 0.2, 0.28, "fieltro_verde"], [2.4, -1.2, 0.3, "hilo_azul"], [2.7, 0.4, 0.36, "lana"], [1.6, -2.4, 0.26, "fieltro_rosa"]]:
		_ovillo_bn(q[0], q[1], q[2], q[3])
	# Adela: el heno, los costales de lana y una cerca que nadie salta.
	pon("heno", -5.2, -12.8, 0.3)
	pon("costal", -7.2, -14.2, 0.9)
	for i in 3:
		pon("cerca", -13.6 + i * 3.3, -5.2, 0.0)
	# León: un mazo chico, para probar los paños con dos golpes y ni uno más.
	_mazo_bn(6.0, -8.6, 0.3)
	pon("herramientas", 4.6, -12.4, -0.4)
	# Mica: su tina propia y tres muestras al viento. Nico: el abrigo del nieto, en un maniquí.
	_tina_bn(-7.4, 1.8, Color("6f86ff"))
	_tendal_bn(-15.6, -1.4, 3, PI * 0.5, ["hilo_azul", "pluma_clara", "fieltro_azul"], 2.6)
	pon("maniqui_base", 7.4, 7.2)
	pon("maniqui_poste", 7.4, 7.2, 0.0, 1.2)
	var abrigo := Node3D.new()
	abrigo.add_child(_tenir_bn(kit.box(Vector3(0.9, 1.1, 0.42), "tela", Vector3(0, 0.45, 0)), "fieltro_pardo"), true)
	for lado: float in [-1.0, 1.0]:
		var manga := _tenir_bn(kit.box(Vector3(0.26, 1.35, 0.28), "tela", Vector3(lado * 0.72, 0.14, 0)), "fieltro_pardo")
		manga.rotation.z = lado * 0.16
		abrigo.add_child(manga, true)
	_armazon_ao(abrigo, 7.4, 7.2, 0.4)
	pon("banco_carpintero", 14.2, -1.4, PI * 0.5)
	# La mesa de todos: después del batán se cena temprano, para alcanzar a contar lo que se soñó.
	pon("mesa", -1.0, 6.2)
	pon("mesa", 0.85, 6.2)
	pon("velas", 0.0, 6.2, 0.0, 0.7, 1.05)
	pon("olla", 4.0, 6.2)
	pon("lena", 5.8, 4.2, 0.6)
	pon("pozo", 8.6, -2.6)
	brillo(0.0, 6.2, 2.6, 1.8, 9, Color("ffcf8a"))
	brillo(4.0, 6.2, 1.3, 1.6, 7, Color("ffb060"))
	banderines(Vector3(-9.6, 3.2, -9.0), Vector3(-3.0, 3.2, -10.0), 7)
	banderines(Vector3(9.6, 3.2, -9.0), Vector3(3.0, 3.2, -10.0), 7)
	for lado: float in [-1.0, 1.0]:
		farol(lado * 6, 10)
		marjal("secadero", lado * 9, 14)
	farol(-3.6, -7.0)
	inscripcion("letrero", 3.8, 16.4, "El Batán de la Niebla", "Cada casa entrega un ovillo con su nombre. Los hilos de los chicos se devuelven sin lavar.")
	for q: Array in [["bn_adela1", -5.6, -10.9, -5.2, -12.8], ["bn_adela2", -9.4, -6.6, -9.4, -4.0], ["bn_leon1", 6.6, -6.2, 6.0, -8.6], ["bn_leon2", 0.4, -14.2, 0.4, -17.0],
			["bn_luna1", 0.0, 10.8, 0.0, 13.0], ["bn_luna2", 9.0, -9.0, 5.0, -5.0], ["bn_mica1", -9.2, 3.8, -7.4, 1.8], ["bn_mica2", -13.6, -1.4, -16.0, -1.4],
			["bn_nico1", 8.6, 5.6, 7.4, 7.2], ["bn_nico2", 12.8, -1.4, 15.0, -1.4],
			["bn_mesa1", -1.4, 4.3, -1.0, 6.2], ["bn_mesa2", 1.2, 4.3, 0.8, 6.2], ["bn_mesa3", -1.4, 8.1, -1.0, 6.2], ["bn_mesa4", 1.2, 8.1, 0.8, 6.2],
			["bn_mesa5", -3.2, 6.2, -1.0, 6.2], ["bn_olla", 4.6, 7.8, 4.0, 6.2], ["bn_pozo", 6.4, -2.6, 8.6, -2.6], ["bn_tina", -1.8, -3.2, 0.0, 0.0], ["bn_camino", 0.6, 17.4, 0.6, 24.0]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("adela", -5.6, -10.9)
	_vecino("leon", 6.6, -6.2)
	_vecino("luna", 0.0, 10.8)
	_vecino("mica", -9.2, 3.8)
	_vecino("nico", 8.6, 5.6)
	zona_mision("bn_aldea", "El Batán de la Niebla", 22)

func bn_aguja() -> void:
	giro = PI * 0.5
	# El primer abrigo de Nico, el que salió grande de verdad: el cuerpo hace de carpa y las mangas, de túnel.
	var abrigo := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		var pano := Node3D.new()
		pano.position.y = 4.1
		pano.rotation.x = lado * 0.45
		pano.add_child(kit.solid(Vector3(6.0, 4.9, 0.16), Vector3(0, -4.9, 0)), true)
		pano.add_child(_tenir_bn(kit.box(Vector3(6.0, 4.9, 0.16), "tela", Vector3(0, -4.9, 0)), "fieltro_pardo"), true)
		for i in 3:
			pano.add_child(_tenir_bn(kit.box(Vector3(0.9, 0.7, 0.24), "tela", Vector3(-1.8 + i * 1.7, -1.6 - i * 0.9, 0)), ["fieltro_verde", "fieltro_rojo", "arpillera"][i]), true)
			var boton := kit.cylinder(0.24, 0.24, 0.36, "bronce", Vector3(0.4, -1.0 - i * 1.1, -0.18), 14)
			boton.rotation.x = PI * 0.5
			pano.add_child(boton, true)
		abrigo.add_child(pano, true)
		for pared: float in [-1.0, 1.0]:
			abrigo.add_child(kit.solid(Vector3(4.6, 2.4, 0.18), Vector3(lado * 5.0, -0.6, pared * 1.0)), true)
			abrigo.add_child(_tenir_bn(kit.box(Vector3(4.6, 2.4, 0.18), "tela", Vector3(lado * 5.0, -0.6, pared * 1.0)), "fieltro_pardo"), true)
			abrigo.add_child(_tenir_bn(kit.box(Vector3(0.7, 2.5, 0.3), "tela", Vector3(lado * 7.1, -0.6, pared * 1.05)), "fieltro_rojo"), true)
		abrigo.add_child(kit.solid(Vector3(4.6, 0.18, 2.2), Vector3(lado * 5.0, 1.8, 0)), true)
		abrigo.add_child(_tenir_bn(kit.box(Vector3(4.6, 0.18, 2.2), "tela", Vector3(lado * 5.0, 1.8, 0)), "fieltro_pardo"), true)
		abrigo.add_child(_tenir_bn(kit.box(Vector3(0.7, 0.3, 2.4), "tela", Vector3(lado * 7.1, 1.8, 0)), "fieltro_rojo"), true)
	abrigo.add_child(_tenir_bn(kit.box(Vector3(6.2, 0.3, 0.5), "tela", Vector3(0, 3.95, 0)), "fieltro_rojo"), true)
	_armazon_ao(abrigo, -3.0, -3.4, 0.25)
	_sin_pasto(-3.0, -3.4, 5.0)
	_galpon_bn(9.6, -9.4, PI * 0.8)
	_telar_bn(-11.4, 8.4, 3.4, 3.6, 2.2, "arpillera")
	_telar_bn(12.8, 4.4, 3.4, 3.6, -PI * 0.5, "fieltro_verde")
	_viga_bn(1.8, 4.2, 0.3, Vector3(3.7, 1.5, 1.55), "madera_tabla")
	pon("libros", 1.0, 4.2, 0.6, 1.0, 1.05)
	pon("maniqui_base", 5.2, 1.4)
	pon("maniqui_poste", 5.2, 1.4, 0.0, 1.4)
	var estante := _dentro_ao(9.6, -9.4, PI * 0.8, -2.55, 0.0)
	pon("estanteria", estante.x, estante.y, PI * 1.3)
	farol(4.8, 6.6)
	brillo(-3.0, -3.4, 1.8, 1.8, 8, Color("ffcf8a"))
	brillo(9.6, -9.4, 2.2, 1.4, 7)
	inscripcion("letrero", -1.6, 7.4, "Casa de los Remiendos", "Se zurcen puños, codos y recuerdos de infancia.")
	manada("bn_alfiletero_erizo", ["alfiletero_erizo"], 4, 6.4, 11.2, 4.0)
	manada("bn_bobina_mellada", ["bobina_mellada", "costurero_flaco"], 4, 2.6, -11.6, 3.0)
	manada("bn_costurero_flaco", ["costurero_flaco"], 2, -8.6, -12.2, 3.0)
	cofre(premio(2), -7.6, -2.2, 0.25 + PI * 0.5)
	marca("accion_bn_zurcido", "accion_bn_zurcido", "herramientas", "Sacá la aguja de hueso", -3.0, -3.4, "La aguja tiene un ojo grande como una avellana.")
	zona_mision("bn_aguja", "Casa de los Remiendos", 17)

func bn_secado() -> void:
	giro = -2.4
	# Calles de sábanas. El viento las cambia de lugar, así que nadie sabe del todo qué hay a la vuelta.
	for i in 6:
		var bx := i * 3 - 7.5
		marjal("pilote", bx, -7, 0, Vector3(1, 4.4, 1), -0.4)
		if i < 5:
			_viga_bn(bx + 1.5, -7, 2.31, Vector3(2.72, 2.2 + 0.5 * sin(i), 0.078), "tela", 0.12 * sin(i))
	_viga_bn(0, -7, 3.57, Vector3(15.6, 0.075, 0.08), "cuero")
	_tendal_bn(-6.2, -1.6, 4, 0.2, ["sabana", "sabana", "fieltro_gris"])
	_tendal_bn(6.6, 0.4, 4, -0.15, ["fieltro_rosa", "sabana", "sabana"])
	_tendal_bn(-2.0, 6.2, 5, 0.05, ["sabana", "fieltro_crudo"], 3.3)
	_tendal_bn(10.8, 8.4, 2, 1.2, ["luto"], 3.3) # las penas, aparte, como pide el cartel
	for x_: float in [-13.4, -8.4]:
		marjal("pilote", x_, 9.6, 0, Vector3(1, 2.0, 1), -0.2)
	banderines(Vector3(-13.4, 1.75, 9.6), Vector3(-8.4, 1.75, 9.6), 8) # la ropa de bebé
	var marco := Node3D.new() # el bastidor donde Nico estira los bolsillos
	for lado: float in [-1.0, 1.0]:
		marco.add_child(kit.block(Vector3(0.18, 3.2, 0.18), "madera_viga", Vector3(lado * 0.95, -0.7, 0)), true)
	for h: float in [0.7, 2.3]:
		marco.add_child(kit.box(Vector3(2.1, 0.16, 0.16), "madera_viga", Vector3(0, h, 0)), true)
	for q: Array in [[-0.62, 0.86, 0.5, 1.44], [0.62, 0.86, 0.5, 1.44], [0.0, 0.86, 0.74, 0.42], [0.0, 1.86, 0.74, 0.44]]:
		marco.add_child(_tenir_bn(kit.box(Vector3(q[2], q[3], 0.05), "tela", Vector3(q[0], q[1], 0)), "fieltro_pardo"), true)
	_armazon_ao(marco, 1.6, -12.4)
	pon("costal", -4.4, -9.6, 0.4)
	pon("barril", 8.8, -9.4)
	farol(1.4, 2.6)
	brillo(1.6, -11.6, 2.2, 1.6, 6, Color("ffcf8a"))
	brillo(-6.2, 2.0, 2.6, 1.6, 9)
	inscripcion("letrero", 3.0, 10.6, "Tendederos del Sur", "Prohibido secar penas junto a ropa de bebé.")
	manada("bn_golondrina_nudo", ["golondrina_nudo"], 4, 0.6, -3.6, 4.0)
	manada("bn_sabanon", ["sabanon", "sombrero_fieltro"], 2, 11.6, 3.4, 2.5)
	manada("bn_sombrero_fieltro", ["sombrero_fieltro"], 3, -8.0, 3.0, 3.0)
	manada("bn_calle_del_fondo", ["sabanon", "golondrina_nudo"], 2, -10.4, -10.4, 3.0)
	cofre(premio(2), 13.6, -5.0, -1.2)
	marca("bn_tendido_1", "bn_tendido", "estandarte", "Colgar el paño", -1.4, -1.2, "El paño toma aire. Por un momento parece una vela.")
	marca("bn_tendido_2", "bn_tendido", "estandarte", "Colgar el paño", 5.4, 5.0, "Un pájaro de cordel se posa, elige el azul y se va.")
	marca("bn_tendido_3", "bn_tendido", "estandarte", "Colgar el paño", -11.6, 1.2, "Gotea. Donde cae la gota el pasto queda de tarde.")
	marca("bn_ventana", "bn_ventana", "herramientas", "Coser el marco", 1.6, -10.8, "Una cara diminuta asoma por la ventana y sonríe.")
	zona_mision("bn_secado", "Tendederos del Sur", 17)

func bn_nombre() -> void:
	giro = 2.8
	# Los fardos cierran el paso en caracol: para llegar al libro hay que pasar por delante de todos los nombres.
	_galpon_bn(-6, -8, PI)
	pon("libros", -6.8, -9.8, 0.4, 1.0, 0.88)
	pon("estanteria", -8.4, -7.6, PI * 0.5)
	for q: Array in [[2.6, -9.4, 0.0, 3], [9.6, -5.4, PI * 0.5, 3], [7.2, 2.4, -0.35, 2], [0.2, 2.2, 0.2, 2], [-10.6, 1.6, PI * 0.5, 2], [12.6, 6.4, 1.1, 1]]:
		_fardos_bn(q[0], q[1], q[2], q[3])
	pon("heno", 3.6, -2.6, 0.8) # un fardo abierto a los apurones: alguien buscaba el suyo
	pon("heno", 5.0, -3.6, -0.4, 0.8)
	pon("carro", -4.6, 7.0, 0.5)
	pon("malacate", 5.4, -11.8, 0.3)
	marjal("hongos", -13.0, 6.0, 0.7)
	farol(-2.2, -4.0)
	brillo(-6, -8, 2.2, 1.6, 7)
	brillo(5.0, -4.6, 2.2, 1.4, 8)
	inscripcion("letrero", -0.8, -4.6, "Depósito de Estopa", "Si le falta un nombre al fardo buscá adentro.")
	manada("bn_estopa_blanda", ["estopa_blanda"], 4, 4.4, -5.6, 3.0)
	manada("bn_estopa_del_patio", ["estopa_blanda", "bobina_mellada"], 2, 9.6, 9.8, 3.0)
	manada("bn_agujas_perdidas", ["alfiletero_erizo", "tijereta_lana"], 3, -4.4, 12.0, 4.0)
	cofre(premio(2), 11.8, -9.8, -0.6)
	marca("bn_lista", "bn_lista", "lista", "Leer la lista de Adela", -4.8, -7.8, "Doce ovejas. La decimotercera línea es una fecha de entierro.")
	zona_mision("bn_nombre", "Depósito de Estopa", 17)

func bn_trama() -> void:
	giro = 2.36
	# Tres telares en ronda tejen entre todos una sola tela. Los hilos cruzan por arriba y se juntan en el poste.
	_viga_bn(0, 0, 1.9, Vector3(0.4, 5.8, 0.4))
	for i in 3:
		var a := TAU * i / 3 + 0.5
		var alto := 3.3 + i * 0.41
		_telar_bn(cos(a) * 9.4, sin(a) * 9.4, 4.4, alto, -a - PI * 0.5, ["fieltro_rojo", "fieltro_verde", "fieltro_azul"][i])
		for k: float in [-1.0, 0.0, 1.0]:
			_hilo_bn(Vector3(0, 4.7, 0), Vector3(cos(a) * 9.4 - sin(a) * k * 1.8, alto - 0.1, sin(a) * 9.4 + cos(a) * k * 1.8), ["hilo_rojo", "hilo", "hilo_azul"][i])
	for q: Array in [[2.2, 0.6, 0.45, "hilo_rojo"], [-1.4, 1.9, 0.4, "hilo_azul"], [-1.8, -1.6, 0.5, "hilo"]]:
		_ovillo_bn(q[0], q[1], q[2], q[3])
	_viga_bn(-11.6, -5.6, 0.3, Vector3(1.12, 1.5, 6.0), "madera_tabla")
	pon("silla", -9.8, -4.4, -PI * 0.5)
	pon("silla", -9.8, -7.0, -PI * 0.5)
	pon("barril", 5.0, -10.8)
	pon("rueda", -13.2, 2.6, 0.9)
	farol(6.4, -3.2)
	farol(-6.0, -9.8)
	brillo(0, 0, 3.4, 2.0, 10, Color("bcffef"))
	inscripcion("letrero", -9.6, 0.4, "Patio de las Lanzaderas", "Aceitar con agua de niebla y hacer pasar la punta por la izquierda.")
	manada("bn_huso_espiral", ["huso_espiral"], 3, 3.6, -7.0, 3.5)
	manada("bn_lanzadera_rota", ["lanzadera_rota"], 4, 1.6, 6.4, 4.0)
	manada("bn_trama_cruzada", ["huso_espiral", "lanzadera_rota"], 2, 13.4, -3.4, 2.5)
	cofre(premio(2), -5.6, 13.0, 2.6)
	recurso("esencia", 12.0, 9.6)
	marca("bn_lanzadera", "bn_lanzadera", "engranaje", "Tomar la lanzadera", 0.9, -1.1, "El hilo tira hacia el telar mayor.")
	zona_mision("bn_trama", "Patio de las Lanzaderas", 17)

# El Pozo de los Minutos. El agua sube y se paga con tiempo: cada lugar es un renglón de esa cuenta, y todos comparten las piezas del reloj.
func _obra_pm(obra: Node3D, dx: float, dz: float, rumbo := 0.0, dy := 0.0) -> void:
	var at := _en(dx, dz)
	kit.add(root, obra, at.x, at.y, rumbo - giro, dy, "Pozo")

## Pieza torcida: `at` es su centro.
func _sesgo_pm(obra: Node3D, size: Vector3, mat: String, at: Vector3, gira: Vector3, choca := false) -> void:
	var eje := Node3D.new()
	eje.position = at
	eje.rotation = gira
	eje.add_child(kit.box(size, mat, Vector3(0, -size.y * 0.5, 0)), true)
	if choca:
		eje.add_child(kit.solid(size, Vector3(0, -size.y * 0.5, 0)), true)
	obra.add_child(eje, true)

## Soga, cadena o palo entre dos puntos.
func _soga_pm(obra: Node3D, a: Vector3, b: Vector3, grueso := 0.06, mat := "paja") -> void:
	var tira := kit.box(Vector3(grueso, a.distance_to(b), grueso), mat, a)
	tira.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	obra.add_child(tira, true)

## Esfera de reloj parada, mirando al frente, con sus doce marcas y la hora puesta.
func _esfera_pm(obra: Node3D, r: float, at: Vector3, hora: float, mat := "revoque") -> void:
	var disco := kit.cylinder(r, r, 0.2, mat, at + Vector3(0, 0, 0.1), 28)
	disco.rotation.x = -PI * 0.5
	obra.add_child(disco, true)
	for i in 12:
		var a := TAU * i / 12.0
		_sesgo_pm(obra, Vector3(r * 0.1, r * (0.28 if i % 3 == 0 else 0.15), 0.1), "hierro", at + Vector3(-sin(a) * r * 0.82, cos(a) * r * 0.82, -0.13), Vector3(0, 0, a))
	for q: Array in [[hora, 0.5, 0.13], [hora * 12.0, 0.76, 0.08]]:
		var a: float = TAU * float(q[0]) / 12.0
		var largo: float = r * float(q[1])
		_sesgo_pm(obra, Vector3(r * float(q[2]), largo, 0.08), "bronce", at + Vector3(-sin(a) * largo * 0.45, cos(a) * largo * 0.45, -0.2), Vector3(0, 0, a))

## Discos apilados: monedas, pesas o platos, según el material.
func _pila_pm(dx: float, dz: float, n: int, r: float, alto: float, mat: String) -> void:
	var pila := Node3D.new()
	pila.add_child(kit.cylinder(r * 1.15, r * 1.15, 0.5, "piedra_rustica", Vector3(0, -0.5, 0), 12), true)
	for i in n:
		pila.add_child(kit.cylinder(r, r, alto * 0.9, mat, Vector3(sin(i * 2.3) * r * 0.16, i * alto - 0.05, cos(i * 1.7) * r * 0.16), 16), true)
	pila.add_child(kit.solid(Vector3(r * 1.7, n * alto, r * 1.7)), true)
	_obra_pm(pila, dx, dz)

## Apoya un modelo sobre una obra: `alto` se mide desde el suelo del centro de la obra, no desde el que tiene debajo.
func _posa_pm(modelo: String, cx: float, cz: float, dx: float, dz: float, rumbo: float, escala: float, alto: float) -> void:
	var centro := _en(cx, cz)
	var at := _en(dx, dz)
	pon(modelo, dx, dz, rumbo, escala, alto + kit.y(centro.x, centro.y) - kit.y(at.x, at.y))

## Las cañas del viento, de la grave a la aguda, atadas con dos travesaños.
func _canas_pm(dx: float, dz: float, n: int, rumbo := 0.0) -> void:
	var flauta := Node3D.new()
	for i in n:
		var alto := 4.6 - i * 2.8 / n
		var eje := (i - (n - 1) * 0.5) * 0.52
		flauta.add_child(kit.cylinder(0.23, 0.21, alto + 0.8, "paja", Vector3(eje, -0.8, 0), 10), true)
		flauta.add_child(kit.cylinder(0.15, 0.15, 0.04, "obsidiana", Vector3(eje, alto, 0), 10), true)
		flauta.add_child(kit.box(Vector3(0.18, 0.12, 0.1), "obsidiana", Vector3(eje, 1.2 + (i % 3) * 0.26, -0.19)), true)
	for h: float in [0.6, 1.62]:
		flauta.add_child(kit.box(Vector3(n * 0.52 + 0.5, 0.16, 0.6), "madera_viga", Vector3(0, h - 0.1, 0.08)), true)
	flauta.add_child(kit.solid(Vector3(n * 0.52 + 0.4, 2.4, 0.6)), true)
	_obra_pm(flauta, dx, dz, rumbo)

func _horno_pm(dx: float, dz: float, rumbo := 0.0) -> void:
	var horno := Node3D.new()
	horno.add_child(kit.cylinder(1.6, 1.5, 1.9, "ladrillo_oscuro", Vector3(0, -0.6, 0), 14), true)
	horno.add_child(kit.cylinder(1.5, 0.5, 1.1, "revoque", Vector3(0, 1.3, 0), 14), true)
	horno.add_child(kit.cylinder(0.42, 0.36, 1.3, "ladrillo_oscuro", Vector3(0, 2.3, 0), 10), true)
	horno.add_child(kit.box(Vector3(1.0, 0.9, 0.3), "obsidiana", Vector3(0, 0.15, -1.5)), true)
	horno.add_child(kit.box(Vector3(1.5, 0.95, 0.7), "piedra_tallada", Vector3(0, -0.78, -1.7)), true)
	horno.add_child(kit.box(Vector3(1.4, 0.24, 0.4), "piedra_tallada", Vector3(0, 1.05, -1.5)), true)
	horno.add_child(kit.solid(Vector3(2.8, 2.6, 2.8)), true)
	_obra_pm(horno, dx, dz, rumbo)
	var boca := _dentro_ao(dx, dz, rumbo, 0, -1.9)
	brillo(boca.x, boca.y, 0.7, 1.8, 6, Color("ff9a48"))
	humo(dx, dz, 3.6, 12, 0.6)

## La rueda de alfarero, con el jarro a medio levantar.
func _rueda_pm(dx: float, dz: float) -> void:
	var rueda := Node3D.new()
	rueda.add_child(kit.cylinder(0.75, 0.75, 0.24, "piedra_tallada", Vector3.ZERO, 16), true)
	rueda.add_child(kit.cylinder(0.12, 0.12, 0.9, "madera_viga", Vector3(0, -0.2, 0), 8), true)
	rueda.add_child(kit.cylinder(0.45, 0.45, 0.1, "madera_tabla", Vector3(0, 0.7, 0), 16), true)
	rueda.add_child(kit.cylinder(0.16, 0.26, 0.36, "revoque", Vector3(0, 0.8, 0), 12), true)
	rueda.add_child(kit.solid(Vector3(1.0, 0.8, 1.0)), true)
	_obra_pm(rueda, dx, dz)

## Estera con almohada: en esta zona se hace fila acostado.
func _estera_pm(dx: float, dz: float, rumbo: float, color: String) -> void:
	var estera := Node3D.new()
	estera.add_child(_lana(kit.box(Vector3(1.0, 0.4, 2.1), "tela", Vector3(0, -0.34, 0)), color), true)
	estera.add_child(_lana(kit.box(Vector3(0.7, 0.2, 0.4), "tela", Vector3(0, 0.05, -0.75)), "lana_cruda"), true)
	_obra_pm(estera, dx, dz, rumbo)

# Las bocas del acuífero comparten el mecanismo que convierte agua en tiempo: unas marcan la hora y otras cuelgan los pañuelos de quien pagó.
func _brocal_pm(dx: float, dz: float, reloj := false, rumbo := 0.0) -> void:
	var pozo := Node3D.new()
	pozo.add_child(kit.cylinder(2.5, 2.3, 0.95, "piedra_rustica", Vector3(0, -0.8, 0), 16), true)
	pozo.add_child(kit.cylinder(1.75, 1.6, 1.15, "revoque", Vector3.ZERO, 16), true)
	pozo.add_child(kit.solid(Vector3(2.9, 1.15, 2.9)), true)
	pozo.add_child(kit.cylinder(1.36, 1.36, 0.06, "cristal", Vector3.UP * 1.12, 16), true)
	for lado: float in [-1.0, 1.0]:
		pozo.add_child(kit.box(Vector3(0.24, 4, 0.24), "madera_viga", Vector3(1.65 * lado, 0, 0)), true)
		_sesgo_pm(pozo, Vector3(0.14, 1.0, 0.14), "madera_viga", Vector3(1.32 * lado, 3.45, 0), Vector3(0, 0, 0.78 * lado))
	pozo.add_child(kit.box(Vector3(4.4, 0.32, 0.32), "madera_viga", Vector3.UP * 3.76), true)
	if reloj:
		_esfera_pm(pozo, 1.2, Vector3(0, 2.46, 0), 10.9)
	else:
		var tambor := kit.cylinder(0.22, 0.22, 3.2, "madera_viga", Vector3(1.6, 2.7, 0), 10)
		tambor.rotation.z = PI * 0.5
		pozo.add_child(tambor, true)
		for i in 6:
			_sesgo_pm(pozo, Vector3(0.1, 0.5, 0.5), "paja", Vector3(-0.3 + i * 0.12, 2.7, 0), Vector3(0, 0, 0.12))
		_soga_pm(pozo, Vector3(0, 2.05, 0), Vector3(0, 2.7, 0))
		pozo.add_child(kit.cylinder(0.3, 0.42, 0.62, "madera_tabla", Vector3.UP * 1.25, 12), true)
		pozo.add_child(kit.cylinder(0.4, 0.43, 0.08, "hierro", Vector3.UP * 1.62, 12), true)
		for lado: float in [-1.0, 1.0]:
			_soga_pm(pozo, Vector3(0.4 * lado, 1.8, 0), Vector3(0, 2.1, 0), 0.05, "hierro")
		_soga_pm(pozo, Vector3(1.9, 2.7, 0), Vector3(1.9, 3.2, 0), 0.08, "hierro") # la manija
		pozo.add_child(kit.box(Vector3(0.34, 0.08, 0.08), "hierro", Vector3(2.0, 3.16, 0)), true)
		for i in 7: # un pañuelo por balde
			pozo.add_child(_lana(kit.box(Vector3(0.26, 0.4 + (i * 5 % 3) * 0.12, 0.05), "tela", Vector3(-1.35 + i * 0.45, 3.24 - (i * 5 % 3) * 0.12, -0.2)), ["lana_roja", "lana_mostaza", "lana_azul", "pano_verde", "lana_cruda"][i % 5]), true)
	_obra_pm(pozo, dx, dz, rumbo)

func _parral_pm(dx: float, dz: float, uvas := false, rumbo := 0.0, color := "") -> void:
	var arcos := Node3D.new()
	for lx: float in [-2.0, 2.0]:
		for lz: float in [-3.0, 3.0]:
			arcos.add_child(kit.block(Vector3(0.2, 4.4, 0.2), "madera_viga", Vector3(lx, -1.0, lz)), true)
			_soga_pm(arcos, Vector3(lx * 1.45, -1.2, lz * 1.12), Vector3(lx, 3.3, lz), 0.05)
	for i in 9:
		var lz := -3.0 + 0.75 * i
		var liston := kit.box(Vector3(4.6, 0.13, 0.35 if uvas else 0.79), "madera_viga" if uvas else "tela", Vector3(0, 3.45 - 0.18 * sin(i * PI / 8.0), lz))
		arcos.add_child(_lana(liston, color) if color != "" else liston, true)
		if uvas:
			arcos.add_child(kit.cylinder(0.08, 0.35, 0.64, "cristal", Vector3(sin(i * 4.0) * 1.65, 2.75, lz), 7), true)
			for k in 3:
				arcos.add_child(_lana(kit.box(Vector3(0.7, 0.08, 0.6), "tela", Vector3(sin(i * 2.7 + k * 2.1) * 1.9, 3.5 + k * 0.05, lz + cos(i + k * 2.0) * 0.3)), "pano_verde"), true)
		else:
			for lado: float in [-1.0, 1.0]: # el fleco
				var fleco := kit.box(Vector3(0.05, 0.34, 0.6), "tela", Vector3(2.28 * lado, 3.18 - 0.18 * sin(i * PI / 8.0), lz))
				arcos.add_child(_lana(fleco, color) if color != "" else fleco, true)
	_obra_pm(arcos, dx, dz, rumbo)

func pm_boca() -> void:
	giro = -0.6
	# El primer pozo da un balde por minuto. La cola se acostó a esperar, enroscada alrededor de la boca, y ahí siguen las esteras.
	_brocal_pm(0, -2, false, 0.5)
	var asa := Node3D.new() # el asa que brotó: sale del suelo, pasa por encima del pozo y da la hora con la sombra
	for lado: float in [-1.0, 1.0]:
		asa.add_child(kit.block(Vector3(0.7, 4.6, 0.7), "bronce", Vector3(3.6 * lado, -1.2, 0)), true)
		asa.add_child(kit.cylinder(0.75, 0.6, 1.3, "piedra_tallada", Vector3(3.6 * lado, -0.9, 0), 10), true)
	for i in 9:
		var a := PI * i / 8.0
		_sesgo_pm(asa, Vector3(0.62, 1.5, 0.62), "bronce", Vector3(cos(a) * 3.6, 3.4 + sin(a) * 3.0, 0), Vector3(0, 0, a))
	_soga_pm(asa, Vector3(0, 3.95, 0), Vector3(0, 6.3, 0), 0.12, "hierro")
	_obra_pm(asa, 0, -2, 0.5 + PI * 0.5)
	for i in 8: # la espiral de la siesta: estera, almohada y jarro
		var a := 0.9 + i * 0.62
		var r := 4.9 + i * 0.72
		_estera_pm(cos(a) * r, sin(a) * r - 2.0, -a, ["lana_mostaza", "lana_roja", "arpillera", "lana_azul"][i % 4])
		if i % 2 == 0:
			tinaja(cos(a + 0.2) * (r + 0.2), sin(a + 0.2) * (r + 0.2) - 2.0, 0.55 + i * 0.05)
	# El balde del gigante, volcado y desfondado.
	var balde := Node3D.new()
	for i in 11:
		var a := TAU * i / 13.0 - 2.3
		_sesgo_pm(balde, Vector3(0.95, 0.14, 3.0), "madera_tabla", Vector3(sin(a) * 1.9, 1.7 - cos(a) * 1.9, 0), Vector3(0, 0, a), true)
		for lz: float in [-1.1, 1.1]:
			_sesgo_pm(balde, Vector3(1.0, 0.08, 0.2), "hierro", Vector3(sin(a) * 2.0, 1.7 - cos(a) * 2.0, lz), Vector3(0, 0, a))
	_obra_pm(balde, 10.5, 1.5, 1.1)
	_parral_pm(8.6, -7.6, false, 0.9, "lana_mostaza")
	pon("cama", 7.6, -8.2, 0.9)
	pon("cama", 9.6, -7.0, 0.9)
	# El poste de medir: un aro por balde, y falta uno.
	var poste := Node3D.new()
	poste.add_child(kit.block(Vector3(0.3, 4.4, 0.3), "madera_viga", Vector3(0, -0.8, 0)), true)
	for i in 10:
		if i != 6:
			poste.add_child(kit.cylinder(0.27, 0.27, 0.1, "paja", Vector3(0, 0.5 + i * 0.3, 0), 10), true)
	poste.add_child(kit.box(Vector3(1.5, 0.16, 0.16), "madera_viga", Vector3(0.6, 3.3, 0)), true)
	_soga_pm(poste, Vector3(1.2, 0.3, 0), Vector3(1.2, 3.3, 0))
	_obra_pm(poste, -6.4, 2.6, 0.8)
	pon("malacate", 4.6, 9.6, 0.7)
	pon("carro", -9.6, 7.2, -0.5)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 9, 13.5, 17.0, 0.6, 1.1)
	farol(-3.8, -6.6)
	farol(6.4, 4.8)
	brillo(0, -2, 2.4, 2.0, 8)
	inscripcion("letrero", -2.4, 12.6, "Boca de la Siesta", "Prohibido beber del balde mientras sube. La tasa se cobra dos veces.")
	manada("pm_baldista", ["baldista"], 3, -2.0, 4.6, 3.5)
	manada("pm_torno_solar", ["torno_solar", "baldista"], 2, 5.4, 11.6, 3.0)
	manada("pm_avispa_aljibe", ["avispa_aljibe"], 4, 4.4, -9.6, 4.5)
	cofre(premio(2), 11.4, -5.4, 2.0)
	marca("accion_pm_asa", "accion_pm_asa", "estandarte", "Atá el pañuelo al asa", 2.6, -4.6, "Un hilo plateado sube del agua. La sombra del asa avanza un palmo.")
	marca("pm_medida_1", "pm_medida", "herramientas", "Compará los nudos con el poste", -5.4, 1.6, "Falta exactamente un nudo por balde.")
	marca("pm_medida_2", "pm_medida", "torno", "Medí la soga del brocal", -2.6, -2.4, "La soga del pozo tiene los nudos que faltan. Están atados del lado de adentro.")
	zona_mision("pm_boca", "Boca de la Siesta", 17)

func pm_balanza() -> void:
	giro = -0.45
	# Acá se pesaban los años en público. La romana quedó con la última operación hecha: una cuna contra tres sillones.
	var fiel := Node3D.new()
	fiel.add_child(kit.cylinder(2.4, 2.0, 1.5, "piedra_tallada", Vector3(0, -1.0, 0), 12), true)
	fiel.add_child(kit.solid(Vector3(3.0, 0.5, 3.0)), true)
	fiel.add_child(kit.block(Vector3(0.7, 7.4, 0.7), "hierro", Vector3(0, 0.4, 0)), true)
	fiel.add_child(kit.box(Vector3(1.2, 0.4, 1.2), "bronce", Vector3(0, 7.3, 0)), true)
	_sesgo_pm(fiel, Vector3(12.4, 0.42, 0.42), "hierro", Vector3(0, 7.9, 0), Vector3(0, 0, 0.2))
	_sesgo_pm(fiel, Vector3(0.2, 2.6, 0.2), "oro", Vector3(-0.26, 9.2, 0), Vector3(0, 0, 0.2)) # la aguja del fiel
	for q: Array in [[-6.0, 6.7, 0.5], [6.0, 9.1, 3.4]]:
		var px: float = q[0]
		var arriba: float = q[1]
		var plato: float = q[2]
		for k in 4:
			var a := PI * 0.25 + PI * 0.5 * k
			_soga_pm(fiel, Vector3(px + cos(a) * 1.75, plato + 0.2, sin(a) * 1.75), Vector3(px, arriba, 0), 0.07, "hierro")
		fiel.add_child(kit.cylinder(1.3, 2.1, 0.3, "bronce", Vector3(px, plato, 0), 18), true)
		fiel.add_child(kit.solid(Vector3(3.0, 0.3, 3.0), Vector3(px, plato, 0)), true)
	_obra_pm(fiel, 0, -1.0, 0.3)
	var cuna := _dentro_ao(0, -1.0, 0.3, -6.0, 0)
	_posa_pm("caja", 0, -1.0, cuna.x, cuna.y, 0.5, 1.1, 0.8)
	_posa_pm("manta", 0, -1.0, cuna.x, cuna.y, 0.5, 0.12, 1.68)
	for k in 3:
		var sillon := _dentro_ao(0, -1.0, 0.3, 6.0 + cos(k * 2.1) * 1.0, sin(k * 2.1) * 1.0)
		_posa_pm("silla", 0, -1.0, sillon.x, sillon.y, k * 2.1 + 1.0, 1.0, 3.7)
	# La escalera de pesas, de la que se levanta con un dedo a la que no movió nadie.
	for i in 6:
		_pila_pm(-9.4 + i * 1.9, 9.6 - i * 0.35, 1 + i / 2, 0.42 + i * 0.13, 0.5 + i * 0.09, "hierro")
	_brocal_pm(-9.4, -8.8, true, 0.85)
	pon("puesto_mercado", 9.6, -6.6, 1.0)
	pon("puesto_mercado", 6.0, -11.8, 0.3)
	_pila_pm(11.2, -3.8, 5, 0.3, 0.16, "bronce")
	pon("costal", 8.0, -9.6, 0.5)
	pon("costal", 3.2, -10.4, 2.1, 0.8)
	pon("mesa", -11.6, 1.2, 1.4)
	pon("libros", -11.6, 1.2, 0.4, 0.8, 1.05)
	pon("silla", -13.0, 1.4, -1.5)
	_banco_ao(-4.4, 11.6, 3.0, 0.2)
	_banco_ao(-13.2, -4.0, 3.0, -1.6)
	plantas(["roca_f", "roca_b", "arbol_muerto_a"], 8, 14.0, 17.0, 0.6, 1.0)
	farol(-4.0, -6.6)
	farol(4.4, 4.6)
	brillo(0, -1, 5.0, 2.2, 13)
	inscripcion("letrero", -7.6, 5.4, "Plaza de las Pesas", "Un minuto de infancia pesa tanto como tres de vejez.")
	manada("pm_pesador_ayer", ["pesador_ayer"], 2, 1.6, 3.4, 3.0)
	manada("pm_escudilla_tiempo", ["escudilla_tiempo"], 4, 6.6, -7.4, 4.0)
	manada("pm_polvo_azul", ["polvo_azul", "escudilla_tiempo"], 3, -8.4, -4.0, 3.5)
	cofre(premio(2), 12.6, -7.6, 2.1)
	marca("accion_pm_pesos", "accion_pm_pesos", "carga", "Cambiá la pesa por la moneda", 0.8, -3.9, "Los dos platillos se inclinan hacia el mismo lado.")
	zona_mision("pm_balanza", "Plaza de las Pesas", 17)

func pm_reloj() -> void:
	giro = 0.0
	# La cuesta entera es la esfera. El rey se sienta en el eje, de espaldas a su cámara, para que la sombra de todas las horas sea suya.
	casa_adobe(9.6, 0, PI * 0.5, 11, 4, 5)
	var fachada := Node3D.new()
	fachada.add_child(kit.block(Vector3(3.4, 3.4, 0.9), "piedra_tallada", Vector3(0, 5.2, -0.9)), true)
	for lado: float in [-1.0, 1.0]:
		fachada.add_child(kit.block(Vector3(0.7, 7.6, 0.7), "piedra_sillar", Vector3(3.6 * lado, -1.6, -2.5)), true)
		fachada.add_child(kit.cylinder(0.5, 0.1, 1.4, "bronce", Vector3(3.6 * lado, 6.0, -2.5), 8), true)
	_esfera_pm(fachada, 2.7, Vector3(0, 8.1, -1.6), 11.95)
	for i in 5: # la corona que encarga cada vez que nace
		var a := PI * 0.25 * (i - 2)
		_sesgo_pm(fachada, Vector3(0.5, 1.3 + 0.5 * (1 - i % 2), 0.4), "oro", Vector3(sin(a) * 3.3, 8.1 + cos(a) * 3.3, -1.5), Vector3(0, 0, -a))
	_obra_pm(fachada, 9.6, 0, PI * 0.5)
	var estrado := Node3D.new()
	estrado.add_child(kit.cylinder(2.7, 2.3, 1.8, "piedra_sillar", Vector3(0, -1.5, 0), 18), true)
	estrado.add_child(kit.cylinder(1.9, 1.8, 0.26, "oro", Vector3(0, 0.28, 0), 18), true)
	estrado.add_child(kit.solid(Vector3(3.2, 0.5, 3.2)), true)
	_obra_pm(estrado, -1, 0)
	pon("trono", -1, 0, PI * 0.5, 0.9, 0.5)
	for i in 12: # las horas en el suelo; la de la puerta la gastaron los pies
		if i != 3:
			var a := TAU * i / 12.0
			pon("reloj_marca_larga" if i % 3 == 0 else "reloj_marca", -1.0 + sin(a) * 7.0, -cos(a) * 7.0, -a, 1.4, -0.18)
	pon("reloj_aguja_larga", -3.6, -8.6, 0.4)
	pon("reloj_aguja_corta", -8.6, 2.6, 1.9)
	pon("reloj_aguja_larga", 3.2, 6.8, 2.7, 0.8)
	espejo_sol(-6.4, -11.0, 9.6, 0, 1.6)
	espejo_sol(-5.2, 11.4, 9.6, 0, 1.6)
	# Un pozo con candado y la fila de jarros vacíos que esperan desde antes de la corona.
	_brocal_pm(-12.4, -3.6, true, 1.2)
	var tapa := Node3D.new()
	tapa.add_child(kit.box(Vector3(3.0, 0.14, 3.0), "hierro", Vector3(0, 1.18, 0)), true)
	tapa.add_child(kit.box(Vector3(0.5, 0.6, 0.3), "bronce", Vector3(0, 1.0, -1.7)), true)
	_obra_pm(tapa, -12.4, -3.6, 1.2)
	for i in 5:
		tinaja(-13.4 + i * 0.3, 0.2 + i * 1.7, 0.5 + (i * 3 % 4) * 0.12)
	pon("estatua_llorona", 4.6, -6.4, 0.6, 1.0, -0.33)
	pon("candelabro", 5.0, 2.5, 0.0, 1.0, -0.16)
	pon("candelabro", 5.0, -2.5, 0.0, 1.0, -0.16)
	farol(-8.8, -7.0)
	farol(2.0, 10.6)
	brillo(-1, 0, 4.2, 2.0, 10)
	brillo(7.0, 0, 8.2, 2.4, 12, Color("ffd680"))
	inscripcion("letrero", -13.6, 9.6, "Cámara del Instante", "El rey vivirá mientras quede una sola familia con sed.")
	manada("pm_custodia_siesta", ["custodia_siesta"], 2, 2.6, 4.4, 3.0)
	manada("pm_rey_instante", ["rey_instante", "escriba_duna"], 2, -4.4, 0.0, 2.5)
	manada("pm_escriba_duna", ["escriba_duna", "polvo_azul"], 3, -7.0, -7.4, 3.5)
	cofre(premio(2), 7.4, 8.6, 0.7)
	marca("pm_aguja_1", "pm_aguja", "engranaje", "Trabá la aguja de las horas", -7.4, 2.0, "Deja de moverse. En algún lado, alguien termina de almorzar.")
	marca("pm_aguja_2", "pm_aguja", "engranaje", "Trabá la aguja de los minutos", -4.0, -7.4, "Tira de vos un momento y afloja. Tenés la mano un minuto más vieja.")
	marca("pm_aguja_3", "pm_aguja", "engranaje", "Trabá la aguja de los segundos", 2.0, 7.4, "Late como un pulso. Después, no.")
	marca("accion_pm_instante", "accion_pm_instante", "altar", "Retirá el cristal del reloj", 5.4, 0.0, "Bajo el cristal, miles de sombras diminutas esperan que alguien abra la mano.")
	zona_mision("pm_reloj", "Cámara del Instante", 17)

func pm_jarros() -> void:
	giro = 0.0
	# El Jarro Mayor está en lo alto de la loma y pierde. Los demás se fueron acomodando cuesta abajo, de a pares, para tomar de lo que cae.
	var mayor := Node3D.new()
	mayor.add_child(kit.cylinder(1.3, 2.3, 2.6, "revoque", Vector3(0, -0.7, 0), 20), true)
	mayor.add_child(kit.cylinder(2.3, 1.2, 1.7, "revoque", Vector3(0, 1.9, 0), 20), true)
	mayor.add_child(kit.cylinder(1.0, 1.3, 0.8, "revoque", Vector3(0, 3.6, 0), 18), true)
	mayor.add_child(kit.cylinder(2.36, 2.36, 0.22, "ladrillo_oscuro", Vector3(0, 1.75, 0), 20), true)
	mayor.add_child(kit.solid(Vector3(3.4, 4.2, 3.4)), true)
	for lado: float in [-1.0, 1.0]:
		_soga_pm(mayor, Vector3(2.0 * lado, 2.4, 0), Vector3(2.7 * lado, 3.4, 0), 0.34, "revoque")
		_soga_pm(mayor, Vector3(1.1 * lado, 4.1, 0), Vector3(2.72 * lado, 3.3, 0), 0.34, "revoque")
	var pico := kit.cylinder(0.3, 0.22, 1.2, "bronce", Vector3(0, 1.25, -1.8), 12) # el grifo
	pico.rotation.x = -PI * 0.5
	mayor.add_child(pico, true)
	mayor.add_child(kit.cylinder(0.2, 0.26, 0.5, "bronce", Vector3(0, 0.85, -2.9), 12), true)
	mayor.add_child(kit.box(Vector3(0.9, 0.12, 0.12), "bronce", Vector3(0, 1.75, -2.4)), true)
	mayor.add_child(kit.box(Vector3(0.12, 0.4, 0.12), "bronce", Vector3(0, 1.45, -2.4)), true)
	mayor.add_child(kit.cylinder(0.05, 0.1, 2.2, "cristal", Vector3(0, -1.3, -2.9), 8), true)
	_obra_pm(mayor, 0.6, 7.4, 0.606)
	for i in 6: # la acequia: baja con la loma hasta la pileta
		var tramo := Node3D.new()
		for lado: float in [-1.0, 1.0]:
			tramo.add_child(kit.box(Vector3(0.24, 1.1, 2.1), "ladrillo_oscuro", Vector3(0.45 * lado, -0.9, 0)), true)
		tramo.add_child(kit.box(Vector3(0.7, 0.8, 2.1), "cristal", Vector3(0, -0.75, 0)), true)
		var fuera := Node3D.new()
		tramo.rotation.x = -0.36
		fuera.add_child(tramo, true)
		_obra_pm(fuera, -1.6 - i * 1.13, 4.2 - i * 1.64, 0.606)
		var par := 0.95 - i * 0.09
		for lado: float in [-1.0, 1.0]:
			if i < 5 or lado > 0.0: # el último quedó sin compañero
				tinaja(-1.6 - i * 1.13 + lado * 1.4, 4.2 - i * 1.64 - lado * 1.0, par)
	var pileta := Node3D.new()
	pileta.add_child(kit.cylinder(2.0, 2.0, 1.9, "piedra_rustica", Vector3(0, -1.2, 0), 16), true)
	pileta.add_child(kit.cylinder(1.75, 1.75, 0.06, "cristal", Vector3(0, 0.67, 0), 16), true)
	pileta.add_child(kit.solid(Vector3(3.2, 0.7, 3.2)), true)
	_obra_pm(pileta, -9.0, -6.6)
	casa_adobe(12.6, 1.6, PI * 0.5)
	pon("estanteria", 14.2, 0.2, PI * 0.5, 1.0, -0.1)
	pon("cama", 13.2, 2.7, PI, 1.0, -0.15)
	_horno_pm(5.0, 3.6, 0.9)
	pon("lena", 6.6, 6.0, 0.5)
	_rueda_pm(8.2, 2.0)
	pon("silla", 8.0, 0.85, PI)
	farol(8.6, 6.2)
	farol(-4.4, 8.2)
	brillo(0.6, 7.4, 5.4, 2.2, 11)
	brillo(-9.0, -6.6, 1.6, 1.6, 7, Color("8fd8ff"))
	inscripcion("letrero", 3.4, 0.4, "Alfar de los Grifos", "Maite sólo vende los jarros de a pares.")
	manada("pm_iguana_jarro", ["iguana_jarro"], 4, -8.0, 2.0, 4.0)
	manada("pm_alacran_grifo", ["alacran_grifo"], 3, 2.6, -2.6, 3.0)
	manada("pm_iguanas_loma", ["iguana_jarro", "alacran_grifo"], 2, 7.4, 9.2, 3.0)
	cofre(premio(2), -2.0, 11.0, -0.2)
	marca("pm_jarro_1", "pm_jarro", "frascos", "Escuchá el jarro", -4.6, 5.2, "Suena a mar. Nunca vio uno.")
	marca("pm_jarro_2", "pm_jarro", "frascos", "Escuchá el jarro", -1.4, -0.8, "Está lleno y callado. Este no fue.")
	marca("pm_jarro_3", "pm_jarro", "frascos", "Escuchá el jarro", -7.6, 0.0, "Traga. Despacio, como quien no quiere que lo oigan.")
	marca("accion_pm_grifo", "accion_pm_grifo", "barril", "Tapá el jarro poroso", -5.6, -4.8, "El tapón ajusta. Ni una gota toca la arena.")
	zona_mision("pm_jarros", "Alfar de los Grifos", 17)

func pm_pozo() -> void:
	giro = 0.0
	# Cinco casas que se miran por encima del brocal. En el suelo hay un reloj de sol: en esta plaza todos saben cuánto tardaron.
	for c: Array in [[-15.6, -2.6, 6.4], [-9.6, -13.6, 6.0], [4.0, -16.4, 6.6], [15.8, -5.4, 6.4], [12.2, 12.4, 6.0]]:
		casa_adobe(c[0], c[1], atan2(c[0], c[1]), c[2])
		var cama := _dentro_ao(c[0], c[1], atan2(c[0], c[1]), 1.55, 0.75)
		pon("cama", cama.x, cama.y, atan2(c[0], c[1]) + PI)
		var fondo := _dentro_ao(c[0], c[1], atan2(c[0], c[1]), -1.2, 1.6)
		pon("estanteria", fondo.x, fondo.y, atan2(c[0], c[1]))
	_brocal_pm(0, 0, false, 0.35)
	_sin_pasto(0, 0, 9.0)
	for i in 12:
		var a := TAU * i / 12.0
		pon("reloj_marca_larga" if i % 3 == 0 else "reloj_marca", sin(a) * 6.6, -cos(a) * 6.6, -a)
	var sombra := Node3D.new() # la sombra pintada del brocal: marca siempre las tres y diez
	sombra.add_child(kit.box(Vector3(0.5, 0.3, 3.0), "obsidiana", Vector3(0, -0.27, -4.3)), true)
	_sesgo_pm(sombra, Vector3(0.75, 0.3, 0.75), "obsidiana", Vector3(0, -0.12, -5.8), Vector3(0, PI * 0.25, 0))
	_obra_pm(sombra, 0, 0, -1.66)
	# Mora: nueve jarros, uno por verano, y las velas de hoy.
	for i in 9:
		tinaja(-11.4 - i * 0.12, -8.6 + i * 1.25 if i < 4 else -6.6 + i * 1.25, 0.45 + i * 0.04)
	pon("mesa", -9.8, -5.6, PI * 0.5)
	pon("velas", -9.8, -5.6, 0.0, 0.8, 1.05)
	# Yago: el puesto de las pesas, con una romana de mano que quedó inclinada.
	pon("puesto_mercado", -3.6, -10.4, 0.2)
	_pila_pm(-1.2, -11.2, 3, 0.36, 0.26, "hierro")
	_pila_pm(-0.4, -10.4, 2, 0.26, 0.2, "bronce")
	pon("costal", -6.4, -9.6, 0.8)
	# Elisa: el banco de grabar y el reloj de donde sale el rey.
	var campanil := Node3D.new()
	campanil.add_child(kit.block(Vector3(1.6, 4.6, 1.3), "piedra_tallada", Vector3(0, -0.6, 0)), true)
	campanil.add_child(kit.box(Vector3(2.0, 0.3, 1.7), "bronce", Vector3(0, 3.95, 0)), true)
	campanil.add_child(kit.gable(2.0, 1.7, 0.9, "teja", Vector3(0, 4.25, 0)), true)
	campanil.add_child(kit.box(Vector3(0.7, 1.1, 0.1), "madera_tabla", Vector3(0, 0.7, -0.66)), true) # la puertita del rey
	_esfera_pm(campanil, 0.95, Vector3(0, 2.85, -0.72), 3.17)
	_obra_pm(campanil, 9.8, -11.6, 0.7)
	pon("banco_carpintero", 6.6, -10.8, 0.2)
	pon("yunque", 8.2, -13.6, 0.6, 0.9)
	_pila_pm(5.2, -11.4, 6, 0.2, 0.08, "cristal")
	# Maite: el horno, la rueda y los dos jarros a la sombra.
	_horno_pm(17.4, 1.6, 1.3)
	_rueda_pm(12.0, 0.8)
	tinaja(14.4, 3.6, 0.7)
	tinaja(14.6, 5.0, 0.7)
	# Aníbal: las cañas y el hilo que cruza hasta el asiento de su hermano.
	_canas_pm(16.6, 8.4, 6, 1.1)
	pon("silla", 8.0, 7.4, 0.8)
	var hilo := Node3D.new()
	_soga_pm(hilo, Vector3(0, 0.9, 0), Vector3(-8.0, 1.6, 1.0), 0.03, "tela")
	_obra_pm(hilo, 16.0, 8.4, 0.0)
	# La sombra de todos: la mesa larga y, al lado, las esteras de la siesta.
	_parral_pm(-7.6, 9.4, false, 0.5, "lana_roja")
	_parral_pm(-3.0, 13.4, false, 0.5, "lana_mostaza")
	pon("mesa", -8.0, 9.8, 0.5 + PI * 0.5)
	pon("mesa", -7.1, 8.2, 0.5 + PI * 0.5)
	pon("olla", -11.4, 12.4)
	brillo(-11.4, 12.4, 1.2, 1.8, 7, Color("ffb060"))
	for i in 3:
		_estera_pm(-4.2 + i * 1.3, 13.9 - i * 0.6, 0.5, ["lana_azul", "arpillera", "pano_verde"][i])
	pon("carro", 3.4, 15.4, 0.3)
	pon("barril", 5.8, 17.0)
	pon("lena", -13.6, 11.0, 0.9)
	banderines(Vector3(-12.6, 3.4, -5.6), Vector3(-1.65, 3.9, -0.6), 9)
	banderines(Vector3(1.65, 3.9, 0.6), Vector3(9.4, 3.4, 9.6), 9)
	for q: Vector2 in [Vector2(-5.6, -5.4), Vector2(6.0, -5.8), Vector2(5.2, 5.6), Vector2(-13.8, 6.4), Vector2(0.6, 18.0)]:
		farol(q.x, q.y)
	brillo(0, 0, 3.4, 1.8, 14)
	plantas(["roca_f", "arbol_muerto_c"], 7, 20.0, 22.5, 0.6, 1.1)
	inscripcion("padron", -6.6, 3.4, "Padrón de nacimientos", "Mora figura nueve veces. Cada verano, con la misma edad.")
	inscripcion("letrero", 1.8, 10.6, "El Pozo de los Minutos", "Cada casa cuelga un pañuelo en el torno al sacar agua. No quedan dos del mismo año.")
	marca("pm_panuelo_1", "pm_panuelo", "estandarte", "Mirá el pañuelo del torno", 2.4, 2.4, "Celeste, con una M bordada. El hilo todavía huele a nuevo.")
	marca("pm_panuelo_2", "pm_panuelo", "huella", "Mirá el pañuelo del suelo", -8.4, -0.6, "La misma M, la misma puntada torcida. Este tiene ocho veranos de sol.")
	marca("pm_panuelo_3", "pm_panuelo", "nido", "Mirá el pañuelo del alero", 10.0, -7.6, "Un pájaro hizo nido con él. La M está del lado de adentro.")
	for q: Array in [["pm_mora1", -2.6, -1.6, 0.0, 0.0], ["pm_mora2", -10.2, -2.6, -11.6, -2.4], ["pm_mora3", -9.8, -7.4, -9.8, -5.6],
			["pm_yago1", -3.4, -8.6, -3.6, -10.4], ["pm_yago2", -5.0, -6.8, 0.0, 0.0], ["pm_yago3", 0.6, -8.8, -0.4, -10.4],
			["pm_elisa1", 6.4, -9.6, 6.6, -10.8], ["pm_elisa2", 8.4, -9.8, 9.8, -11.6], ["pm_elisa3", 3.0, -8.4, 0.0, 0.0],
			["pm_maite1", 11.0, 0.2, 12.0, 0.8], ["pm_maite2", 14.6, 0.9, 17.4, 1.6], ["pm_maite3", 12.8, 4.6, 14.6, 4.2],
			["pm_anibal1", 14.6, 7.6, 16.6, 8.4], ["pm_anibal2", 9.2, 5.6, 8.0, 7.4], ["pm_anibal3", 7.2, 9.4, 8.0, 7.4],
			["pm_mesa1", -9.9, 9.0, -8.0, 9.8], ["pm_mesa2", -8.8, 7.0, -7.1, 8.2], ["pm_mesa3", -5.4, 9.2, -7.1, 8.2], ["pm_mesa4", -6.2, 11.0, -8.0, 9.8], ["pm_mesa5", -9.4, 11.4, -8.0, 9.8],
			["pm_olla", -11.4, 10.8, -11.4, 12.4], ["pm_sombra", -0.6, 12.0, -2.8, 13.2]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("mora", -2.6, -1.6)
	_vecino("yago", -3.4, -8.6)
	_vecino("elisa", 6.4, -9.6)
	_vecino("maite", 11.0, 0.2)
	_vecino("anibal", 14.6, 7.6)
	zona_mision("pm_pozo", "El Pozo de los Minutos", 22)

func pm_toldos() -> void:
	giro = 0.0
	# Una calle hecha para que la cruce el viento: entra por las cañas, corre bajo las lonas y termina en la caja, que lo repite.
	for q: Array in [[-14.4, -5.6, -PI * 0.5, 5.4], [-14.6, 3.4, -PI * 0.5, 5.0], [-1.0, -7.4, PI * 0.5, 5.0], [-0.8, 1.6, PI * 0.5, 5.6]]:
		casa_adobe(q[0], q[1], q[2], q[3], 4.0)
	_parral_pm(-7.6, -6.4, false, 0.08, "lana_roja")
	_parral_pm(-7.4, 0.8, false, -0.06, "lana_mostaza")
	_parral_pm(-7.7, 8.0, false, 0.1, "lana_azul")
	_canas_pm(-7.6, -12.6, 9, PI)
	var caja := Node3D.new() # la caja de resonancia: madera hueca con el último toldo de parche
	caja.add_child(kit.block(Vector3(5.6, 3.4, 1.6), "madera_tabla", Vector3(0, -1.0, 0)), true)
	for lado: float in [-1.0, 1.0]:
		caja.add_child(kit.box(Vector3(0.3, 3.9, 1.9), "madera_viga", Vector3(2.8 * lado, -1.2, 0)), true)
	var boca := kit.cylinder(0.85, 0.85, 0.1, "obsidiana", Vector3(0, 1.3, -0.78), 20)
	boca.rotation.x = -PI * 0.5
	caja.add_child(boca, true)
	for i in 5:
		_soga_pm(caja, Vector3(-0.5 + i * 0.25, 0.1, -0.95), Vector3(-0.5 + i * 0.25, 2.6, -0.95), 0.03, "bronce")
	caja.add_child(kit.box(Vector3(1.5, 0.16, 0.24), "madera_viga", Vector3(0, 0.05, -0.88)), true)
	_obra_pm(caja, -8.0, 13.4)
	banderines(Vector3(-11.8, 3.2, -9.4), Vector3(-3.6, 3.8, -10.0), 8)
	banderines(Vector3(-11.8, 3.2, 5.6), Vector3(-3.4, 4.0, 4.6), 8)
	pon("puesto_mercado", -11.0, -1.2, -PI * 0.5, 0.9)
	pon("baul", -4.4, 6.6, 1.2, 1.0, -0.12)
	pon("costal", -10.8, 8.4, 0.6, 1.0, -0.12)
	pon("silla", -5.0, -11.4, 2.6)
	pon("rueda", -12.4, 8.0, 1.3)
	farol(-10.6, -10.0)
	farol(-4.6, 11.4)
	brillo(-7.6, -6.4, 2.6, 1.6, 8)
	brillo(-7.7, 8.0, 2.6, 1.6, 8, Color("9fc4ff"))
	inscripcion("letrero", -11.6, 12.0, "Calle de los Toldos", "El último toldo hace de caja de resonancia.")
	manada("pm_abanico_sed", ["abanico_sed"], 3, -7.4, -3.0, 3.5)
	manada("pm_cuerda_danza", ["cuerda_danza"], 4, -7.6, 5.0, 4.0)
	manada("pm_toldo_plegado", ["toldo_plegado", "abanico_sed"], 2, -5.4, 11.2, 2.5)
	cofre(premio(2), -12.4, -10.2, -2.2)
	marca("pm_tensar_1", "pm_tensar", "mastil", "Tirá de la driza roja", -4.9, -5.0, "La lona sube un palmo y da una nota ancha, de tambor.")
	marca("pm_tensar_2", "pm_tensar", "mastil", "Tirá de la driza mostaza", -10.4, 2.4, "La arena tiembla bajo tus pies.")
	marca("pm_tensar_3", "pm_tensar", "mastil", "Tirá de la driza azul", -4.8, 8.6, "Los tres panos golpean juntos. Lo sentís en los dientes.")
	marca("accion_pm_soplo", "accion_pm_soplo", "badajo", "Afiná la flauta al viento", -7.6, -11.0, "La primera nota levanta un remolino que recorre los toldos.")
	zona_mision("pm_toldos", "Calle de los Toldos", 17)

func pm_lagar() -> void:
	giro = 0.7
	# El vendimiador pisaba, prensaba y brindaba en el mismo lugar. Las piedras con copa son sus invitados: ninguna le rechazó un trago.
	var lagar := Node3D.new()
	lagar.add_child(kit.cylinder(2.9, 2.8, 1.5, "piedra_sillar", Vector3(0, -0.6, 0), 20), true)
	lagar.add_child(_lana(kit.cylinder(2.45, 2.45, 0.08, "tela", Vector3(0, 0.86, 0), 20), "lana_roja"), true)
	lagar.add_child(kit.solid(Vector3(4.6, 0.9, 4.6)), true)
	lagar.add_child(kit.cylinder(1.5, 1.5, 0.3, "madera_tabla", Vector3(0, 1.1, 0), 18), true)
	lagar.add_child(kit.box(Vector3(0.6, 1.5, 0.6), "madera_viga", Vector3(0, 1.4, 0)), true)
	for lado: float in [-1.0, 1.0]:
		lagar.add_child(kit.block(Vector3(0.4, 5.0, 0.4), "madera_viga", Vector3(-4.0, -0.7, 0.62 * lado)), true)
	lagar.add_child(kit.box(Vector3(0.5, 0.4, 1.9), "madera_viga", Vector3(-4.0, 4.1, 0)), true)
	_sesgo_pm(lagar, Vector3(11.0, 0.6, 0.6), "madera_viga", Vector3(1.0, 3.1, 0), Vector3(0, 0, -0.07))
	lagar.add_child(kit.cylinder(0.17, 0.17, 2.4, "madera_viga", Vector3(5.8, 0.9, 0), 10), true) # el husillo y la piedra que hace fuerza
	lagar.add_child(kit.cylinder(1.0, 0.95, 1.2, "piedra_rustica", Vector3(5.8, -0.1, 0), 14), true)
	lagar.add_child(kit.solid(Vector3(1.6, 1.1, 1.6), Vector3(5.8, 0, 0)), true)
	lagar.add_child(kit.box(Vector3(0.5, 0.2, 1.0), "piedra_tallada", Vector3(0, 0.45, -3.1)), true)
	_obra_pm(lagar, -5.0, -3.0, 0.25)
	tinaja(-5.8, -6.8, 1.0)
	_parral_pm(5.0, -8.4, true, 0.0)
	_parral_pm(10.6, -6.8, true, 0.0)
	_parral_pm(8.4, 3.6, true, 0.35)
	pon("mesa", 8.4, 3.6, 0.35)
	for lado: float in [-1.0, 1.0]:
		var asiento := _dentro_ao(8.4, 3.6, 0.35, 0, 1.0 * lado)
		pon("silla", asiento.x, asiento.y, 0.35 + (0.0 if lado > 0.0 else PI))
	pon("frasco", 8.2, 3.4, 0.0, 1.6, 1.15)
	pon("frasco", 8.7, 3.8, 0.0, 1.6, 1.15)
	for i in 6: # los convidados de piedra
		var a := 1.9 + i * 0.42
		var piedra := Node3D.new()
		var alto := 1.1 + (i * 5 % 4) * 0.3
		piedra.add_child(kit.boulder(Vector3(1.3, alto * 2.0, 1.1), "piedra_rustica", 31 + i, Vector3(0, 0.1, 0)), true)
		piedra.add_child(kit.solid(Vector3(1.0, alto, 0.9)), true)
		piedra.add_child(kit.block(Vector3(0.4, 0.95, 0.4), "piedra_tallada", Vector3(0, -0.3, -1.0)), true)
		piedra.add_child(kit.cylinder(0.05, 0.13, 0.26, "cristal", Vector3(0, 0.65, -1.0), 8), true)
		_obra_pm(piedra, cos(a) * 11.6, sin(a) * 11.6, atan2(cos(a) * 11.6 - 0.0, sin(a) * 11.6 - 4.0))
	pon("barril", 2.0, -7.0)
	pon("barril", 2.3, -6.0, 0.6)
	pon("carro", 3.0, 7.6, 2.4)
	pon("escalera_mano", 7.6, -8.6, 1.57)
	pon("costal", 7.8, -5.2, 0.9)
	for i in 3:
		tinaja(-11.4 + i * 0.9, -7.8 - i * 1.7, 1.2)
	farol(0.4, 2.0)
	farol(12.2, 0.4)
	brillo(8.4, 3.6, 2.6, 1.8, 8, Color("ffd090"))
	brillo(-5.0, -3.0, 4.4, 1.8, 10)
	inscripcion("letrero", 3.4, 0.6, "Lagar de Piedra", "En memoria del vendimiador que brindaba hasta con las piedras.")
	manada("pm_uva_piedra", ["uva_piedra"], 2, -8.6, 3.6, 3.0)
	manada("pm_mirlo_ocre", ["mirlo_ocre"], 4, 7.8, -7.4, 5.0)
	manada("pm_acordeon_duna", ["acordeon_duna", "uva_piedra"], 3, -1.4, 7.4, 3.5)
	cofre(premio(2), -1.4, -9.0, -2.99)
	marca("pm_parra", "pm_parra", "vela", "Dejá la jarra", 6.4, 5.0, "Alguien brinda con vos.")
	zona_mision("pm_lagar", "Lagar de Piedra", 17)

func pm_camino() -> void:
	giro = -0.25
	# La casa crece un cuarto por cada viaje que no termina. Los marcos de los que faltan ya están clavados, cada uno más lejos que el anterior.
	casa_adobe(-3.0, -10.4, PI, 12.0, 5.0)
	var marcos := Node3D.new()
	var lejos := 0.0
	for i in 4:
		for lado: float in [-1.0, 1.0]:
			marcos.add_child(kit.block(Vector3(0.3, 4.4, 0.3), "madera_viga", Vector3(lejos, -1.6, 2.2 * lado)), true)
		marcos.add_child(kit.box(Vector3(0.36, 0.3, 5.0), "madera_viga", Vector3(lejos, 2.75, 0)), true)
		var paso := 1.6 + i * 0.9
		if i < 3:
			marcos.add_child(kit.box(Vector3(paso, 0.2, 0.2), "madera_viga", Vector3(lejos + paso * 0.5, 2.85, 2.2)), true)
		lejos += paso
	_obra_pm(marcos, 5.0, -10.4)
	for i in 11: # la alfombra de la entrada se fue estirando sola hasta el camino
		var pano := Node3D.new()
		pano.add_child(_lana(kit.box(Vector3(1.7, 0.6, 1.75), "tela", Vector3(0, -0.54, 0)), "lana_roja" if i % 2 == 0 else "lana_mostaza"), true)
		pano.add_child(_lana(kit.box(Vector3(0.5, 0.6, 0.5), "tela", Vector3(0, -0.53, 0)), "lana_azul"), true)
		_obra_pm(pano, -3.0 - sin(i * 0.33) * 3.4, -5.6 + i * 1.62, cos(i * 0.33) * 0.6)
	lejos = 1.0
	for i in 6: # mojones: una legua, otra legua, y cada vez hay que caminar más
		var a := -0.35 + lejos * 0.115
		var mojon := Node3D.new()
		mojon.add_child(kit.block(Vector3(0.55, 1.3 + i * 0.16, 0.4), "piedra_tallada", Vector3(0, -0.4, 0)), true)
		mojon.add_child(kit.cylinder(0.3, 0.12, 0.3, "piedra_rustica", Vector3(0, 0.9 + i * 0.16, 0), 8), true)
		for k in i + 1:
			mojon.add_child(kit.box(Vector3(0.36, 0.05, 0.06), "hierro", Vector3(0, 0.12 + k * 0.13, -0.2)), true)
		_obra_pm(mojon, cos(a) * 9.4, sin(a) * 9.4, atan2(cos(a), sin(a)))
		lejos += 1.6 + i * 1.3
	# El telar de sogas: tres carretes y las cuerdas de medir colgadas, con un nudo por minuto.
	var telar := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		telar.add_child(kit.block(Vector3(0.24, 3.4, 0.24), "madera_viga", Vector3(2.2 * lado, -0.6, 0)), true)
	telar.add_child(kit.box(Vector3(4.8, 0.2, 0.2), "madera_viga", Vector3(0, 2.7, 0)), true)
	telar.add_child(kit.box(Vector3(4.4, 0.14, 0.14), "hierro", Vector3(0, 0.83, 0)), true)
	for i in 3:
		var carrete := kit.cylinder(0.5, 0.5, 0.8, "paja", Vector3(-1.0 + i * 1.4, 0.9, 0), 14)
		carrete.rotation.z = PI * 0.5
		telar.add_child(carrete, true)
	for i in 5:
		var cuelga := -1.8 + i * 0.9
		_soga_pm(telar, Vector3(cuelga, 1.0 + (i % 2) * 0.4, -0.14), Vector3(cuelga, 2.75, -0.14), 0.05)
		for k in 4:
			telar.add_child(kit.box(Vector3.ONE * 0.12, "paja", Vector3(cuelga, 1.5 + k * 0.3, -0.14)), true)
	telar.add_child(kit.solid(Vector3(4.4, 1.4, 0.6)), true)
	_obra_pm(telar, 4.4, -4.4, 0.7)
	pon("tienda_lona", -11.4, -1.6, -1.3)
	fogata(-10.4, 3.4)
	pon("carro", 4.0, 9.6, -0.8, 1.0, -0.12)
	pon("baul", 1.4, 10.8, 0.5)
	pon("caja", 7.4, 11.4, 0.2, 1.0, -0.08)
	pon("costal", -8.6, 5.2, 1.2)
	pon("estanteria", -7.0, -12.0, PI)
	pon("cama", -0.2, -11.0, 0.0)
	farol(-6.6, -6.4)
	farol(1.6, 5.4)
	brillo(4.4, -4.4, 2.8, 1.6, 8)
	inscripcion("letrero", 1.4, -6.2, "Casa de las Leguas", "Se presta cuerda con un nudo por minuto.")
	manada("pm_alfombra_larga", ["alfombra_larga"], 3, -5.4, 3.0, 4.0)
	manada("pm_escribas_camino", ["escriba_duna", "alfombra_larga"], 2, 5.8, 3.0, 3.0)
	cofre(premio(2), 12.2, -9.2, 2.2)
	marca("pm_soga", "pm_soga", "torno", "Descolgá la cuerda de medir", 3.4, -5.8, "Los nudos están separados por un palmo.")
	zona_mision("pm_camino", "Casa de las Leguas", 17)

func pm_ceca() -> void:
	giro = 0.0
	# La ceca se come la duna: la arena baja por la canaleta, entra a la prensa y sale con cara de rey. Arriba quedó clavada la moneda que se escapó.
	var fugada := Node3D.new()
	_esfera_pm(fugada, 3.6, Vector3(0, 1.6, 0), 8.2, "cristal")
	fugada.add_child(kit.solid(Vector3(6.0, 5.0, 0.4)), true)
	for i in 5:
		_sesgo_pm(fugada, Vector3(0.42, 0.9 + 0.4 * (1 - i % 2), 0.16), "oro", Vector3((i - 2) * 0.5, 2.5, -0.26), Vector3.ZERO)
	var volcada := Node3D.new()
	fugada.rotation.z = 0.22
	volcada.add_child(fugada, true)
	_obra_pm(volcada, -4.6, 1.2, PI * 0.5 + 0.2)
	var prensa := Node3D.new()
	prensa.add_child(kit.block(Vector3(3.4, 1.3, 2.4), "piedra_sillar", Vector3(0, -0.7, 0)), true)
	for lado: float in [-1.0, 1.0]:
		prensa.add_child(kit.block(Vector3(0.6, 4.2, 0.9), "hierro", Vector3(1.2 * lado, 0.5, 0)), true)
	prensa.add_child(kit.box(Vector3(3.4, 0.8, 1.2), "hierro", Vector3(0, 4.3, 0)), true)
	prensa.add_child(kit.cylinder(0.24, 0.24, 3.6, "bronce", Vector3(0, 2.3, 0), 12), true)
	prensa.add_child(kit.cylinder(0.7, 0.5, 0.8, "hierro", Vector3(0, 1.6, 0), 14), true)
	prensa.add_child(kit.cylinder(0.62, 0.7, 0.4, "piedra_tallada", Vector3(0, 0.6, 0), 14), true)
	prensa.add_child(kit.cylinder(0.5, 0.5, 0.1, "cristal", Vector3(0, 1.0, 0), 16), true)
	_soga_pm(prensa, Vector3(-3.0, 5.75, -0.6), Vector3(3.0, 5.75, 0.6), 0.2, "hierro") # el volante, con una bola en cada punta
	for lado: float in [-1.0, 1.0]:
		prensa.add_child(kit.boulder(Vector3.ONE * 1.1, "hierro", 5, Vector3(3.0 * lado, 5.75, 0.6 * lado)), true)
	_obra_pm(prensa, -14.2, -0.6, -1.2)
	var canaleta := Node3D.new()
	var lecho := Node3D.new()
	lecho.add_child(kit.box(Vector3(7.4, 0.14, 1.1), "madera_tabla", Vector3.ZERO), true)
	lecho.add_child(kit.box(Vector3(7.2, 0.16, 0.8), "paja", Vector3(0, 0.1, 0)), true)
	for lado: float in [-1.0, 1.0]:
		lecho.add_child(kit.box(Vector3(7.4, 0.5, 0.12), "madera_tabla", Vector3(0, 0, 0.55 * lado)), true)
	lecho.rotation.z = 0.36
	canaleta.add_child(lecho, true)
	for k in 3:
		for lado: float in [-1.0, 1.0]:
			canaleta.add_child(kit.block(Vector3(0.18, 2.6, 0.18), "madera_viga", Vector3(-2.8 + k * 2.6, -2.9 + (k - 1) * 0.95, 0.7 * lado)), true)
	_obra_pm(canaleta, -9.0, -3.0, 0.15, 1.1)
	casa_adobe(-12.6, -9.2, PI + 0.15, 5.4, 4.0, 3.4)
	casa_adobe(-12.8, 9.0, 0.1, 5.0, 4.0)
	pon("mesa", -12.0, -9.6, 0.2)
	pon("estanteria", -13.8, 9.9, 0.1, 1.0, -0.12)
	for q: Array in [[-15.8, 3.2, 9, 0.4], [-14.6, 4.0, 5, 0.4], [-16.4, -3.6, 12, 0.34], [-10.4, 1.4, 4, 0.5]]:
		_pila_pm(q[0], q[1], q[2], q[3], 0.12, "cristal")
	pon("costal", -11.2, -5.6, 0.4, 1.0, -0.15)
	pon("costal", -12.8, -4.0, 1.9, 0.9, -0.1)
	pon("yunque", -15.8, 1.2, 0.7)
	espejo_sol(-9.0, 6.8, -14.2, -0.6, 1.0)
	farol(-16.2, -1.2)
	farol(-10.8, 4.8)
	brillo(-14.2, -0.6, 3.0, 2.2, 10)
	brillo(-6.4, 1.2, 2.4, 1.6, 7, Color("bfe8ff"))
	inscripcion("letrero", -12.2, 5.6, "Ceca de Arena", "Las piezas sin fecha no pagan tributo.")
	manada("pm_lagarto_clepsidra", ["lagarto_clepsidra"], 3, -11.4, 2.8, 3.0)
	manada("pm_moneda_ultima", ["moneda_ultima", "lagarto_clepsidra"], 3, -13.8, -4.6, 2.5)
	cofre(premio(2), -11.6, 9.6, 0.1)
	marca("pm_cuno_1", "pm_cuno", "muestra", "Levantá la moneda lisa", -12.4, 0.6, "La cara lisa no refleja el sol.")
	marca("pm_cuno_2", "pm_cuno", "muestra", "Sacá la moneda de la canaleta", -9.8, -4.6, "Tiene la corona, pero sin cabeza abajo.")
	marca("pm_cuno_3", "pm_cuno", "muestra", "Tomá la moneda del yunque", -15.0, 2.2, "Todavía está tibia. Nadie la gastó.")
	marca("pm_cuno_4", "pm_cuno", "muestra", "Desenterrá la moneda", -8.8, 3.4, "En el canto dice «vale por una tarde».")
	zona_mision("pm_ceca", "Ceca de Arena", 17)

# --- El Mirador de las Lentes (Cordillera de Cristal): talladores de lentes y la Gran Lente que copia lo que mira ---

## Disco de vidrio parado, con aro de bronce: una lente de verdad, del tamaño que se pida.
func _vidrio_ml(padre: Node3D, r: float, at: Vector3, inclina := 0.0, rumbo := 0.0, mat := "cristal") -> void:
	var eje := Node3D.new()
	eje.position = at
	eje.rotation = Vector3(PI * 0.5 - inclina, rumbo, 0.0)
	eje.add_child(kit.cylinder(r, r, 0.08, mat, Vector3.ZERO, 20), true)
	for i in 16: # el aro, en dieciséis tramos de bronce
		var a := TAU * i / 16.0
		var tramo := kit.box(Vector3(r * 0.42, 0.16, 0.16), "bronce", Vector3(cos(a) * r, -0.04, sin(a) * r))
		tramo.rotation.y = -a + PI * 0.5
		eje.add_child(tramo, true)
	padre.add_child(eje, true)

## Casa de tallador: piedra baja, techo de teja con nieve y, en el frente, la ventana redonda que es su vidriera.
func casa_tallador(dx: float, dz: float, rumbo: float, w := 6.0, d := 5.0) -> void:
	var h := 2.6
	var casa := Node3D.new()
	casa.add_child(kit.box(Vector3(w + 0.6, 1.2, d + 0.6), "piedra_rustica", Vector3(0, -1.0, 0)), true)
	for q: Array in [[Vector3(w, h, 0.5), Vector3(0, 0, d * 0.5 - 0.25)], [Vector3(0.5, h, d), Vector3(-w * 0.5 + 0.25, 0, 0)], [Vector3(0.5, h, d), Vector3(w * 0.5 - 0.25, 0, 0)]]:
		casa.add_child(kit.box(q[0], "piedra_tallada", q[1]), true)
		casa.add_child(kit.solid(q[0], q[1]), true)
	for s: float in [-1.0, 1.0]: # el frente, con la puerta a un costado y la vidriera en el medio
		casa.add_child(kit.box(Vector3(w * 0.5 - 0.7, h, 0.5), "piedra_tallada", Vector3(s * (w * 0.25 + 0.35), 0, -d * 0.5 + 0.25)), true)
		casa.add_child(kit.solid(Vector3(w * 0.5 - 0.7, h, 0.5), Vector3(s * (w * 0.25 + 0.35), 0, -d * 0.5 + 0.25)), true)
	casa.add_child(kit.box(Vector3(1.6, 0.6, 0.5), "madera_viga", Vector3(0, h - 0.6, -d * 0.5 + 0.25)), true)
	_vidrio_ml(casa, 0.75, Vector3(-w * 0.25 - 0.35, 1.5, -d * 0.5 - 0.02))
	casa.add_child(kit.gable(w + 0.8, d + 1.0, 1.9, "teja", Vector3(0, h, 0)), true)
	casa.add_child(kit.gable(w + 0.9, d * 0.6, 1.92, "nieve", Vector3(0, h + 0.08, d * 0.2)), true)
	casa.add_child(kit.cylinder(0.3, 0.26, 2.2, "piedra_rustica", Vector3(w * 0.3, h + 0.7, d * 0.25), 8), true)
	var at := _en(dx, dz)
	kit.add(root, casa, at.x, at.y, rumbo - giro, 0.0, "CasaTallador")
	var tiro := Vector2(w * 0.3, d * 0.25).rotated(-rumbo) + Vector2(dx, dz)
	humo(tiro.x, tiro.y, h + 1.9, 10, 0.6)
	_sin_pasto(dx, dz, maxf(w, d) * 0.6)

## Tendedero de lentes: un travesaño con discos colgados, como ropa al sol.
func tendedero_ml(dx: float, dz: float, rumbo: float, n := 5) -> void:
	var t := Node3D.new()
	var largo := n * 0.9 + 0.6
	for s: float in [-1.0, 1.0]:
		t.add_child(kit.box(Vector3(0.16, 2.2, 0.16), "madera_viga", Vector3(s * largo * 0.5, 0.0, 0)), true)
	t.add_child(kit.box(Vector3(largo, 0.1, 0.1), "madera_viga", Vector3(0, 2.1, 0)), true)
	t.add_child(kit.solid(Vector3(largo, 2.2, 0.3)), true)
	for i in n:
		var rr := 0.3 + 0.06 * (i % 2)
		var x := -largo * 0.5 + 0.75 + i * 0.9
		_vidrio_ml(t, rr, Vector3(x, 1.55, 0), 0.0, 0.0, "hielo" if i % 3 == 2 else "cristal")
		t.add_child(kit.box(Vector3(0.03, 2.1 - 1.55 - rr + 0.05, 0.03), "tela", Vector3(x, 1.55 + rr - 0.05, 0)), true) # el hilo
	var at := _en(dx, dz)
	kit.add(root, t, at.x, at.y, rumbo - giro, 0.0, "TendederoDeLentes")

## Muela de pulir parada en su eje, con el banco al lado.
func muela_ml(dx: float, dz: float, rumbo: float, r := 1.0) -> void:
	var m := Node3D.new()
	var rueda := kit.cylinder(r, r, 0.35, "piedra_partida", Vector3(0.175, r + 0.3, 0), 18) # acostada: crece hacia -x
	rueda.rotation.z = PI * 0.5
	m.add_child(rueda, true)
	var eje := kit.cylinder(0.09, 0.09, 1.2, "hierro", Vector3(0.6, r + 0.3, 0), 8)
	eje.rotation.z = PI * 0.5
	m.add_child(eje, true)
	for s: float in [-1.0, 1.0]:
		m.add_child(kit.box(Vector3(0.2, r + 0.6, 0.4), "madera_viga", Vector3(s * 0.55, 0.0, 0)), true)
		for f: float in [-1.0, 1.0]: # patas del banco
			m.add_child(kit.box(Vector3(0.1, 0.68, 0.1), "madera_viga", Vector3(s * 0.7, 0.0, -r - 0.6 + f * 0.28)), true)
	m.add_child(kit.box(Vector3(1.6, 0.12, 0.7), "madera_tabla", Vector3(0, 0.68, -r - 0.6)), true)
	m.add_child(kit.solid(Vector3(1.4, r * 2.0 + 0.3, 1.0)), true)
	var at := _en(dx, dz)
	kit.add(root, m, at.x, at.y, rumbo - giro, 0.0, "MuelaDePulir")

## Torre redonda de piedra con techo cónico de pizarra.
func torre_ml(dx: float, dz: float, alto: float, r: float) -> void:
	var t := Node3D.new()
	t.add_child(kit.cylinder(r * 1.1, r, alto, "piedra_tallada", Vector3(0, -0.6, 0), 14), true)
	t.add_child(kit.cylinder(r * 1.3, 0.1, r * 1.6, "teja", Vector3(0, alto - 0.6, 0), 14), true)
	t.add_child(kit.cylinder(r * 1.22, r * 0.95, 0.3, "nieve", Vector3(0, alto - 0.5, 0), 14), true)
	t.add_child(kit.solid(Vector3(r * 1.6, alto, r * 1.6), Vector3(0, -0.6, 0)), true)
	var at := _en(dx, dz)
	kit.add(root, t, at.x, at.y, 0.0, 0.0, "TorreMirador")

## La Gran Lente: dos pilares, la horca de bronce y el vidrio grande, inclinado hacia donde sale la aurora.
func gran_lente_ml(dx: float, dz: float, rumbo: float, r: float, rota := false) -> void:
	var g := Node3D.new()
	for s: float in [-1.0, 1.0]:
		g.add_child(kit.box(Vector3(1.4, r * 2.0 + 1.0, 1.4), "piedra_tallada", Vector3(s * (r + 1.0), -0.5, 0)), true)
		g.add_child(kit.solid(Vector3(1.4, r * 2.0 + 1.0, 1.4), Vector3(s * (r + 1.0), -0.5, 0)), true)
		g.add_child(kit.box(Vector3(0.9, 0.5, 0.9), "bronce", Vector3(s * (r + 1.0), r * 2.0 + 0.5, 0)), true)
		g.add_child(kit.box(Vector3(0.5, 0.3, 0.3), "bronce", Vector3(s * (r + 0.05), r + 0.65, 0)), true) # el perno donde gira el vidrio
	g.add_child(kit.box(Vector3(r * 2.0 + 2.4, 0.35, 0.35), "bronce", Vector3(0, r * 2.0 + 0.6, 0)), true)
	if rota: # lo que dejó Ventura: el aro vacío y el vidrio en pedazos al pie
		_vidrio_ml(g, r, Vector3(0, r + 0.8, 0), 0.6, 0.0, "obsidiana")
		for i in 7:
			g.add_child(kit.boulder(Vector3(1.0, 0.25, 0.8) * rng.randf_range(0.6, 1.4), "hielo", i, Vector3(rng.randf_range(-r, r), 0.0, rng.randf_range(-2.0, 2.0))), true)
	else:
		_vidrio_ml(g, r, Vector3(0, r + 0.8, 0), 0.6)
	var at := _en(dx, dz)
	kit.add(root, g, at.x, at.y, rumbo - giro, 0.0, "GranLente")

## Lápida de vidrio esmerilado: los talladores entierran a los suyos con una lente encima, para que miren el cielo.
func lapida_ml(dx: float, dz: float, rumbo: float) -> void:
	var l := Node3D.new()
	l.add_child(kit.box(Vector3(0.9, 1.1, 0.18), "piedra_tallada", Vector3(0, -0.2, 0)), true)
	_vidrio_ml(l, 0.24, Vector3(0, 0.55, -0.11))
	l.add_child(kit.box(Vector3(1.0, 0.12, 1.9), "piedra_partida", Vector3(0, 0.0, 1.0)), true)
	var at := _en(dx, dz)
	kit.add(root, l, at.x, at.y, rumbo - giro, -0.1, "LapidaDeVidrio")

func ml_aldea() -> void:
	giro = 0.0
	# Ronda abierta al este, hacia el taller: las vidrieras de las casas miran todas al centro, donde se pule.
	for q: Array in [[-15, -9, 6.2, 5.0, 1.0], [-17, 6, 6.0, 5.2, 2.0], [-6, 17, 5.8, 5.0, 2.9], [8, 16, 6.4, 5.0, -2.6], [-3, -18, 6.0, 5.2, 0.1], [11, -14, 5.6, 4.8, -0.6]]:
		casa_tallador(q[0], q[1], q[4], q[2], q[3])
	_sin_pasto(0, 0, 9.0)
	muela_ml(0.0, 0.0, 0.3, 1.2)
	tendedero_ml(-6.5, 5.5, 0.9)
	tendedero_ml(6.0, 6.0, -0.8, 4)
	tendedero_ml(-6.0, -6.5, 2.4, 6)
	pon("banco_carpintero", 3.4, -3.6, 0.5)
	pon("mesa", -3.6, -1.6, 1.2)
	pon("silla", -4.6, -0.4, 2.6)
	pon("silla", -2.4, -0.6, -0.4)
	pon("estanteria", 12.4, -9.6, -0.8)
	pon("pozo", 13.0, 4.0)
	fogata(4.0, 10.0)
	pon("silla", 2.4, 11.4, 2.8)
	pon("silla", 5.8, 11.6, 3.6)
	for q: Array in [["caja", -12.4, -2.4], ["barril", -10.6, 10.6], ["costal", 9.6, -6.0], ["herramientas", 2.0, -5.2], ["lena", -1.0, 13.6], ["carro", 16.0, -2.0], ["baul", -14.0, 1.6]]:
		pon(q[0], q[1], q[2], rng.randf() * TAU)
	for q: Vector2 in [Vector2(-9, -12), Vector2(10, -10), Vector2(-12, 11), Vector2(12, 11), Vector2(17, 2)]:
		farol(q.x, q.y)
	brillo(0, 0, 4.0, 1.2, 18.0)
	inscripcion("regla", 6.0, -1.0, "La regla del Mirador", "La aurora se mira con los ojos. Nunca por vidrio. Ni por el vidrio de una ventana: por eso de noche cerramos los postigos.")
	_punto("ml_muela", 1.6, -1.8, Vector2(0, 0))
	_punto("ml_mesa", -3.4, -0.4, Vector2(-3.6, -1.6))
	_punto("ml_fogon", 3.2, 8.6, Vector2(4, 10))
	_punto("ml_banco", 3.0, -2.4, Vector2(3.4, -3.6))
	_punto("ml_tendedero", -5.4, 4.4, Vector2(-6.5, 5.5))
	_punto("ml_estante", 11.0, -8.4, Vector2(12.4, -9.6))
	_punto("ml_pozo", 11.4, 4.4, Vector2(13, 4))
	_punto("ml_camino", 15.4, 1.0, Vector2(30, 0))
	_punto("ml_casa_socorro", -4.6, -15.2, Vector2(-3, -18))
	_punto("ml_tendedero_sur", -4.8, -5.4, Vector2(-6, -6.5))
	_vecino("genaro", 1.6, -1.8)
	_vecino("florinda", 11.0, -8.4)
	_vecino("socorro", -4.6, -15.2)
	_vecino("olimpia", 3.2, 8.6)
	_vecino("teodoro", 3.0, -2.4)
	plantas(["pino_nevado_a", "pino_nevado_b", "roca_helada_a", "cristal_c"], 20, 26.0, 34.0, 0.7, 1.3)
	descubrir(24)
	zona_mision("ml_aldea", "El Mirador de las Lentes", 24.0)

func ml_taller() -> void:
	giro = 0.0
	# El taller de Ventura: la casa más grande, con la torre desde donde probaba las lentes. Desde que se fue, nadie entra.
	casa_tallador(0.0, 2.0, PI, 8.0, 6.0)
	torre_ml(6.0, -2.0, 9.0, 2.0)
	tendedero_ml(-6.0, -5.0, 0.4, 3)
	muela_ml(-7.0, 4.0, 1.4, 0.8)
	pon("mesa_alquimia", -2.4, -4.4, 0.2)
	pon("estanteria", 2.4, -4.6, PI)
	pon("escombros", 9.0, 4.0, 0.6)
	pon("cartel", -4.0, -9.0, 0.1)
	for i in 6: # lentes de prueba, todas partidas con el mismo golpe
		var at := _en(rng.randf_range(-6.0, 6.0), rng.randf_range(-9.0, -5.0))
		kit.add(root, kit.boulder(Vector3(0.6, 0.12, 0.5), "hielo", i), at.x, at.y, rng.randf() * TAU, 0.05, "LentePartida")
	marca("pagina_ventura_1", "pagina_ventura", "papeles", "Leer la página del cuaderno", -2.4, -3.6, "«Probé con el cielo de marzo. La aurora no trae letras: trae caras. La de la Florinda, la del Genaro. Las mías, siete.»")
	marca("pagina_ventura_2", "pagina_ventura", "papeles", "Leer la página del cuaderno", 2.6, -3.8, "«Lo que la lente mira, la lente se lo queda. A la mañana encontré en la nieve un Genaro de vidrio puliendo nada.»")
	marca("pagina_ventura_3", "pagina_ventura", "papeles", "Leer la página del cuaderno", 7.4, 0.4, "«La voy a romper. Si la arma alguien, que la tape: un vidrio tapado no mira. Me voy al nido a ver si se puede deshacer lo hecho.»")
	manada("ml_buriles", ["buril_saltarin"], 2, -6.0, 8.0, 4.0)
	manada("ml_reflejos", ["reflejo_tardio"], 2, 4.0, 8.0, 4.0)
	inscripcion("puerta", 0.0, -2.0, "En la puerta, con tiza", "No miren adentro por la ventana. Ventura.")
	brillo(6.0, -2.0, 8.4, 1.0, 10.0, Color("9fd8ff"))
	cofre(premio(2), -6.0, 1.0, 1.2)
	zona_mision("ml_taller", "El Taller de Ventura", 17.0)

func ml_cantera() -> void:
	giro = 0.0
	# De acá sale el cuarzo. La pared del oeste está cortada en escalones; en el fondo quedó la piedra que nadie quiso.
	for q: Array in [[-14, -4, 1.4, 1.3], [-13, 7, 1.7, 1.1], [-6, -14, 0.2, 1.2], [8, -14, -0.4, 1.0]]:
		risco(q[0], q[1], q[2], q[3])
	plantas(["cristal_gigante"], 3, 6.0, 11.0, 0.8, 1.3)
	plantas(["cristal_a", "cristal_b", "cristal_c"], 18, 4.0, 13.0, 0.6, 1.6)
	pon("malacate", -8.0, 0.0, 1.5)
	pon("carro", 3.0, 4.0, 0.7)
	pon("pico", 4.4, 5.6, 2.0)
	pon("pico", -2.0, -6.4, 0.6)
	pon("escalera_mano", -11.0, -8.0, 1.2, 1.0, -0.4)
	pon("caja", 5.6, 2.4, 0.3)
	muela_ml(9.0, 6.0, -0.9, 0.7)
	fogata(1.0, 9.0)
	marca("lente_tirada_1", "lente_tirada", "lente", "Levantar la lente tirada", -4.0, 2.0, "Está tallada a mano. Mirándola de canto se ve la cara de un tallador, con los ojos cerrados.")
	marca("lente_tirada_2", "lente_tirada", "lente", "Levantar la lente tirada", 6.0, -6.0, "Otra cara. Ésta sonríe, como si le hubieran dicho que se quede quieta un segundo.")
	marca("lente_tirada_3", "lente_tirada", "lente", "Levantar la lente tirada", -7.0, 9.0, "Esta lente está vacía. Lo que tenía adentro ya salió.")
	manada("ml_copias_talladores", ["copia_tallador"], 3, -2.0, -2.0, 6.0)
	manada("ml_cuarzos", ["cuarzo_bruto"], 2, -9.0, -7.0, 3.0)
	manada("ml_prismas", ["prisma_reptante"], 2, 8.0, 0.0, 4.0)
	inscripcion("tabla", 0.0, 11.0, "Cuenta de la cantera", "Benicio, catorce piedras. Benicio, doce. Benicio, nueve. Después la letra cambia y ya no hay más Benicio.")
	recurso("esencia", 11.0, -8.0)
	cofre(premio(2), -12.0, 2.0, 1.4)
	zona_mision("ml_cantera", "La Cantera de Cuarzo", 17.0)

func ml_lago() -> void:
	giro = 0.0
	# El Ojo: la laguna redonda que dio nombre al pueblo. Helada, y abajo del hielo se mueven cosas claras.
	var hielo := kit.cylinder(12.0, 12.0, 2.0, "hielo", Vector3.ZERO, 32)
	var at := _en(0, 0)
	kit.add(root, hielo, at.x, at.y, 0.0, -1.92, "ElOjo") # base en el fondo: solo asoma la tapa
	_sin_pasto(0, 0, 12.0)
	for i in 3: # agujeros de pesca con su banquito
		var a := TAU * i / 3.0 + 0.4
		pon("silla", cos(a) * 7.0 + 1.0, sin(a) * 7.0, -a)
	pon("barca", 13.6, 3.0, 1.2, 0.9, -0.2)
	pon("costal", 14.0, -2.0, 0.4)
	pon("cerca", -15.0, 4.0, 1.5)
	tendedero_ml(-14.0, -6.0, 1.2, 3)
	marca("agujero_ojo_1", "agujero_ojo", "fisura", "Tapar el agujero con nieve", 6.0, 3.0, "Abajo, una cara de vidrio mira para arriba. Cuando la tapás, se le cierran los ojos.")
	marca("agujero_ojo_2", "agujero_ojo", "fisura", "Tapar el agujero con nieve", -5.0, 5.4, "Un pescado de cuarzo da vueltas. Se aburre y se va.")
	marca("agujero_ojo_3", "agujero_ojo", "fisura", "Tapar el agujero con nieve", -1.0, -7.0, "El último está tibio, como si alguien hubiera respirado ahí abajo hace un momento.")
	manada("ml_garzas", ["garza_escarcha"], 2, 3.0, -3.0, 6.0)
	manada("ml_gotas", ["gota_lente"], 3, -4.0, 0.0, 6.0)
	manada("ml_zorros", ["zorro_facetado"], 2, 14.0, -8.0, 4.0)
	inscripcion("tabla", 14.6, 6.0, "Cartel de Olimpia", "Se pesca con la boca cerrada. Si algo te mira desde abajo, no le contestes.")
	brillo(0, 0, 0.6, 0.8, 16.0, Color("9fe8ff"))
	plantas(["pino_nevado_a", "roca_helada_c"], 10, 14.5, 16.5, 0.6, 1.1)
	zona_mision("ml_lago", "El Ojo", 17.0)

func ml_lente() -> void:
	giro = 0.0
	# Arriba de la loma, de cara al norte: la Gran Lente. Alguien juntó los pedazos y la armó otra vez, con resina y paciencia.
	gran_lente_ml(0.0, -3.0, PI, 3.6)
	torre_ml(-10.0, 4.0, 7.0, 2.2)
	pon("escalinata", 0.0, 7.0, PI, 0.8)
	pon("mesa_alquimia", 8.0, 3.0, -1.2)
	pon("velas", 8.0, 3.0, 0.0, 0.8, 0.9)
	pon("baul", 9.6, 5.4, 2.2)
	for i in 3: # los velos de Socorro, doblados al lado del pilar
		pon("costal", -5.6 + i * 0.9, 2.6, rng.randf() * TAU, 0.7)
	marca("velo_lente_1", "velo_lente", "estandarte", "Tender el velo sobre la lente", -3.4, -1.2, "La tela se pega al vidrio por el frío. Del otro lado algo deja de mirarte.")
	marca("velo_lente_2", "velo_lente", "estandarte", "Tender el velo sobre la lente", 3.4, -1.4, "Segundo velo. La lente se pone opaca, como un ojo cansado.")
	marca("velo_lente_3", "velo_lente", "estandarte", "Tender el velo sobre la lente", 0.0, -6.4, "Último velo, del lado de atrás. Arriba, la aurora sigue escribiendo y ya nadie la copia.")
	manada("ml_ninos", ["copia_nino"], 2, -4.0, 9.0, 4.0)
	manada("ml_marcos", ["marco_vacio"], 2, 5.0, 8.0, 4.0)
	manada("ml_ojos", ["ojo_buey"], 2, -9.0, -6.0, 3.0)
	inscripcion("pilar", 4.8, -3.0, "Rayado en el pilar", "Vidrio mío, mostrame a Benicio una vez más. Una sola. Después te tapo.")
	brillo(0.0, -3.0, 6.0, 1.6, 16.0, Color("6dffc4"))
	recurso("esencia", -12.0, -4.0)
	cofre("raro", 11.0, -6.0, -0.8)
	zona_mision("ml_lente", "La Gran Lente", 20.0)

func ml_galeria() -> void:
	giro = 0.0
	# La galería donde se secaban las lentes grandes antes de venderlas: filas de vidrios parados. Ahí salieron las primeras copias.
	for fila in 3:
		for i in 5:
			var g := Node3D.new()
			g.add_child(kit.box(Vector3(0.2, 3.0, 0.2), "madera_viga", Vector3(-1.0, 0.0, 0)), true)
			g.add_child(kit.box(Vector3(0.2, 3.0, 0.2), "madera_viga", Vector3(1.0, 0.0, 0)), true)
			g.add_child(kit.box(Vector3(1.8, 2.6, 0.06), "cristal" if (fila + i) % 3 else "hielo", Vector3(0, 0.25, 0)), true)
			g.add_child(kit.solid(Vector3(2.2, 3.0, 0.3)), true)
			var at := _en(-8.0 + i * 4.0, -6.0 + fila * 6.0)
			kit.add(root, g, at.x, at.y, (fila - 1) * 0.15 - giro, 0.0, "VidrioSecando")
	pon("galpon", 0.0, -13.0, 0.0, 0.9)
	pon("escombros", 9.0, 9.0, 1.2)
	pon("caja", -9.0, 10.0, 0.4)
	manada("ml_velos", ["velo_pulidor"], 2, -4.0, 3.0, 4.0)
	manada("ml_halos", ["halo_errante"], 2, 6.0, -3.0, 4.0)
	manada("ml_anteojos", ["anteojo_largo"], 2, 0.0, 10.0, 4.0)
	inscripcion("tabla", -11.0, -1.0, "Pedido de la Ciudad", "Veinte lentes de anteojo, cuatro de catalejo, una de faro. Que no miren el cielo mientras secan.")
	brillo(0, 0, 3.0, 1.0, 14.0, Color("c79bff"))
	cofre(premio(3), 10.0, -9.0, -0.4)
	zona_mision("ml_galeria", "La Galería de los Vidrios", 17.0)

func ml_pulidero() -> void:
	giro = 0.0
	# El molino de pulir de Teodoro: el arroyo mueve el eje y el eje mueve tres muelas. Ahora se mueven solas.
	var casa := Node3D.new()
	casa.add_child(kit.box(Vector3(7.0, 3.2, 5.0), "madera_tabla", Vector3(0, -0.2, 0)), true)
	casa.add_child(kit.solid(Vector3(7.0, 3.2, 5.0), Vector3(0, -0.2, 0)), true)
	casa.add_child(kit.gable(7.8, 6.0, 2.0, "teja", Vector3(0, 3.0, 0)), true)
	var rueda := kit.cylinder(2.4, 2.4, 0.6, "madera_viga", Vector3(4.1, 2.0, 0), 16) # acostada: crece hacia -x, pegada a la pared
	rueda.rotation.z = PI * 0.5
	casa.add_child(rueda, true)
	var at := _en(0, -6)
	kit.add(root, casa, at.x, at.y, 0.2 - giro, 0.0, "MolinoDePulir")
	_sin_pasto(0, -6, 5.0)
	for q: Vector3 in [Vector3(-6, 3, 0.4), Vector3(0, 5, 0.0), Vector3(6, 3, -0.4)]:
		muela_ml(q.x, q.y, q.z, 0.9)
	pon("barril", -8.0, -3.0, 0.5)
	pon("caja", 8.6, -2.6, 1.1)
	marca("eje_pulidero_1", "eje_pulidero", "torno", "Trabar el eje con una cuña", -6.0, 1.4, "La muela da media vuelta más, de puro empecinada, y se queda quieta.")
	marca("eje_pulidero_2", "eje_pulidero", "torno", "Trabar el eje con una cuña", 0.0, 3.4, "Chirría. Escupe una chispa. Se rinde.")
	marca("eje_pulidero_3", "eje_pulidero", "torno", "Trabar el eje con una cuña", 6.0, 1.4, "La tercera tenía tallado un nombre en el borde: Benicio. Teodoro no la quiso tirar.")
	manada("ml_muelas", ["muela_suelta"], 3, 0.0, 8.0, 6.0)
	inscripcion("tabla", -3.0, -10.0, "En la puerta del molino", "Las muelas se paran de noche. Si de noche andan, no son mías.")
	recurso("madera", 9.0, 8.0)
	cofre(premio(2), -9.0, 7.0, 0.6)
	zona_mision("ml_pulidero", "El Pulidero", 17.0)

func ml_nido() -> void:
	giro = 0.0
	# En lo más alto, la aurora baja hasta tocar la piedra. Ventura armó acá su última carpa, entre agujas de cuarzo.
	for i in 9:
		var a := TAU * i / 9.0
		colmillo_hielo(cos(a) * 11.0, sin(a) * 11.0, rng.randf_range(5.0, 9.0), rng.randf_range(0.5, 0.9), rng.randf_range(-0.2, 0.2), a)
	plantas(["cristal_gigante"], 2, 3.0, 6.0, 0.9, 1.2)
	pon("tienda_lona", -3.0, 3.0, 0.8, 0.9)
	pon("baul", -1.4, 4.6, 2.0)
	fogata(-5.0, 5.4)
	marca("campamento_ventura_1", "campamento_ventura", "papeles", "Leer lo último que escribió Ventura", -2.0, 1.6, "«Se deshace mirándola sin vidrio, con los ojos. Me quedo a mirarla hasta que se vayan todas. Si me ves de vidrio, no soy yo: el de verdad está mirando para arriba.»")
	manada("ml_polillas", ["polilla_aurora"], 3, 4.0, -2.0, 6.0)
	manada("ml_auroras", ["aurora_caida"], 2, -4.0, -6.0, 4.0)
	manada("ml_ciervos", ["ciervo_vitral"], 2, 6.0, 6.0, 3.0)
	brillo(0, 0, 9.0, 2.2, 22.0, Color("6dffc4"))
	brillo(0, 0, 4.0, 1.2, 14.0, Color("c79bff"))
	recurso("esencia", 8.0, -7.0)
	zona_mision("ml_nido", "El Nido de Auroras", 17.0)

func ml_camposanto() -> void:
	giro = 0.0
	# Los talladores se entierran con una lente encima, mirando el cielo. La de Benicio es la única que alguien limpia todos los días.
	for fila in 3:
		for i in 4:
			lapida_ml(-6.0 + i * 4.0, -6.0 + fila * 5.0, PI + rng.randf_range(-0.1, 0.1))
	for q: Vector2 in [Vector2(-10, -10), Vector2(10, -10), Vector2(10, 10), Vector2(-10, 10)]:
		pon("cerca", q.x, q.y, atan2(q.y, q.x))
	pon("velas", 6.0, 4.4, 0.0, 0.7)
	pon("arbol_ahorcado", -12.0, 2.0, 0.6, 0.8)
	inscripcion("lapida", 6.0, 3.6, "Benicio, hijo de Socorro", "Cortaba la piedra mejor que nadie. Se lo llevó la cantera. Miralo de día, que de noche la lente lo confunde.")
	manada("ml_caracoles", ["caracol_espiral"], 2, -3.0, 9.0, 4.0)
	manada("ml_lupas", ["lupa_andante"], 2, 9.0, -2.0, 3.0)
	brillo(6.0, 4.0, 1.4, 0.9, 6.0, Color("ffc46a"))
	cofre(premio(2), -11.0, -6.0, 0.8)
	zona_mision("ml_camposanto", "El Camposanto Claro", 15.0)

# Aduana. Todo atiende hacia +Z: ventanillas, cajones y bocinas. El frente de cada pieza se gira con `rumbo`.
func _pieza_ao(dx: float, dz: float, h: float, w: float, alto: float, fondo: float, mat := "hierro", inclinacion := 0.0) -> void:
	_armazon_ao(_centrado(Vector3(w, alto, fondo), mat, inclinacion), dx, dz, 0.0, h)

## Lo que va armado junto cuelga de un solo nodo a la altura del suelo en su centro, y las patas se entierran para no quedar en el aire.
func _armazon_ao(obra: Node3D, dx: float, dz: float, rumbo := 0.0, dy := 0.0) -> void:
	var at := _en(dx, dz)
	kit.add(root, obra, at.x, at.y, rumbo - giro, dy, "Aduana")

## Un punto de adentro de una pieza girada, en metros del lugar.
func _dentro_ao(dx: float, dz: float, rumbo: float, lx: float, lz: float) -> Vector2:
	return Vector2(lx, lz).rotated(-rumbo) + Vector2(dx, dz)

func _arco_ao(dx: float, dz: float, h := 5.0, rumbo := 0.0) -> void:
	var arco := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		arco.add_child(kit.block(Vector3(0.8, h + 1.6, 1.2), "hierro", Vector3(lado * 3.0, -1.1, 0)), true)
		arco.add_child(kit.box(Vector3(1.1, 0.5, 1.5), "bronce", Vector3(lado * 3.0, h * 0.45, 0)), true)
		var dintel := _centrado(Vector3(4, 0.65, 1.1), "cristal", -lado * 0.49)
		dintel.position = Vector3(lado * 1.5, h + 0.8, 0)
		arco.add_child(dintel, true)
	var clave := _centrado(Vector3(1.6, 1.6, 1.6), "hierro", PI / 4)
	clave.position.y = h + 1.5
	arco.add_child(clave, true)
	_armazon_ao(arco, dx, dz, rumbo)

func _fichero_ao(dx: float, dz: float, filas: int, rumbo := 0.0) -> void:
	var mueble := Node3D.new()
	mueble.add_child(kit.block(Vector3(5, filas * 1.2 + 1.1, 1.25), "madera_viga", Vector3(0, -1.1, 0)), true)
	mueble.add_child(kit.box(Vector3(5.3, 0.16, 1.5), "madera_tabla", Vector3(0, filas * 1.2, 0)), true)
	for i in filas:
		for j in 4:
			var sale := 0.55 if rng.randf() < 0.14 else 0.0 # el que quedó abierto, con las fichas asomando
			var en := Vector3(j * 1.2 - 1.8, i * 1.2 + 0.07, 0.63 + sale)
			mueble.add_child(kit.box(Vector3(1.1, 1.0, 0.16), "hierro", en), true)
			mueble.add_child(kit.box(Vector3(0.44, 0.16, 0.18), "cristal", en + Vector3(0, 0.5, 0.14)), true)
			if sale > 0.0:
				mueble.add_child(kit.box(Vector3(0.96, 0.7, 0.5), "madera_tabla", en + Vector3(0, 0.1, -0.3)), true)
				mueble.add_child(kit.box(Vector3(0.8, 0.28, 0.34), "tela", en + Vector3(0, 0.76, -0.28)), true)
	_armazon_ao(mueble, dx, dz, rumbo)

func _bocina_ao(dx: float, dz: float, rumbo := 0.0) -> void:
	var voz := Node3D.new()
	voz.add_child(kit.cylinder(0.65, 0.18, 2.8, "hierro", Vector3(0, -0.4, 0), 8), true)
	var cono := kit.cylinder(0.16, 1.15, 1.8, "cristal", Vector3(0, 2.3, 0), 12)
	cono.rotation.x = 1.1
	voz.add_child(cono, true)
	voz.add_child(kit.solid(Vector3(1, 2.5, 1)), true)
	_armazon_ao(voz, dx, dz, rumbo)

## Cuarto de retenido: puerta, ventanilla con reja para atender desde adentro, techo de teja, y la cama al fondo.
func _cuarto_ao(dx: float, dz: float, rumbo: float) -> void:
	var c := Node3D.new()
	c.add_child(kit.block(Vector3(5.2, 4.0, 0.25), "revoque", Vector3(0, -1.0, -2.3)), true)
	for lado: float in [-1.0, 1.0]:
		c.add_child(kit.block(Vector3(0.25, 4.0, 4.8), "revoque", Vector3(lado * 2.5, -1.0, 0)), true)
		c.add_child(kit.box(Vector3(0.34, 4.1, 0.34), "madera_viga", Vector3(lado * 2.5, -1.0, 2.35)), true)
	c.add_child(kit.block(Vector3(0.3, 4.0, 0.25), "revoque", Vector3(0.1, -1.0, 2.3)), true)
	c.add_child(kit.block(Vector3(2.2, 2.1, 0.25), "revoque", Vector3(1.35, -1.0, 2.3)), true) # de la ventanilla para abajo
	c.add_child(kit.block(Vector3(5.0, 0.7, 0.25), "revoque", Vector3(0, 2.3, 2.3)), true)
	c.add_child(kit.block(Vector3(2.4, 0.12, 0.9), "madera_tabla", Vector3(1.35, 1.1, 2.4)), true) # el mostrador
	for i in 5:
		c.add_child(kit.box(Vector3(0.05, 1.1, 0.05), "hierro", Vector3(0.55 + i * 0.4, 1.22, 2.3)), true)
	c.add_child(kit.box(Vector3(0.7, 0.42, 0.08), "bronce", Vector3(-1.0, 2.44, 2.46)), true) # el número de turno
	c.add_child(kit.box(Vector3(0.16, 0.26, 0.04), "hierro", Vector3(-1.0, 2.52, 2.51)), true)
	c.add_child(kit.gable(5.4, 5.9, 1.6, "teja", Vector3(0, 3.0, 0)), true)
	c.add_child(kit.solid(Vector3(5.2, 0.8, 4.8), Vector3(0, 3.0, 0)), true)
	_armazon_ao(c, dx, dz, rumbo)
	_sin_pasto(dx, dz, 4.0)
	var luz_en := _dentro_ao(dx, dz, rumbo, 0.0, 0.0)
	brillo(luz_en.x, luz_en.y, 2.2, 1.3, 6.5, Color("ffcf8a"))

## Techo de teja sobre postes, sin paredes.
func _cobertizo_ao(dx: float, dz: float, ancho: float, fondo: float, rumbo := 0.0) -> void:
	var c := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		for i in 3:
			c.add_child(kit.block(Vector3(0.28, 4.4, 0.28), "madera_viga", Vector3((i - 1) * (ancho * 0.5 - 0.2), -1.2, lado * (fondo * 0.5 - 0.2))), true)
		c.add_child(kit.box(Vector3(ancho, 0.26, 0.3), "madera_viga", Vector3(0, 3.0, lado * (fondo * 0.5 - 0.2))), true)
	c.add_child(kit.gable(ancho + 0.8, fondo + 1.0, fondo * 0.26, "teja", Vector3(0, 3.2, 0)), true)
	_armazon_ao(c, dx, dz, rumbo)
	_sin_pasto(dx, dz, minf(ancho, fondo) * 0.5)

## Vara con cosas colgadas: abrigos con mangas o, si no, paños y hojas.
func _vara_ao(dx: float, dz: float, n: int, rumbo: float, mat := "tela", abrigos := true) -> void:
	var vara := Node3D.new()
	var largo := n * 1.15 + 0.5
	for lado: float in [-1.0, 1.0]:
		vara.add_child(kit.block(Vector3(0.2, 3.6, 0.2), "hierro", Vector3(lado * largo * 0.5, -1.0, 0)), true)
	vara.add_child(kit.box(Vector3(largo + 0.3, 0.12, 0.12), "bronce", Vector3(0, 2.5, 0)), true)
	for i in n:
		var cuelga := Node3D.new()
		cuelga.position = Vector3((i - (n - 1) * 0.5) * 1.15, 2.5, 0)
		cuelga.rotation = Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.25, 0.25), 0)
		var alto := rng.randf_range(1.3, 1.8)
		if abrigos:
			cuelga.add_child(kit.box(Vector3(0.05, 0.25, 0.05), "hierro", Vector3(0, -0.22, 0)), true)
			cuelga.add_child(kit.box(Vector3(0.74, alto, 0.26), ["tela", "cuero", "pelaje"][i % 3], Vector3(0, -0.25 - alto, 0)), true)
			for lado: float in [-1.0, 1.0]:
				var manga := _centrado(Vector3(0.2, alto * 0.75, 0.2), ["tela", "cuero", "pelaje"][i % 3], lado * 0.16)
				manga.position = Vector3(lado * 0.46, -0.28 - alto * 0.38, 0)
				cuelga.add_child(manga, true)
			for j in 3:
				cuelga.add_child(kit.box(Vector3(0.08, 0.08, 0.05), "bronce", Vector3(0, -0.6 - j * 0.32, 0.14)), true)
		else:
			cuelga.add_child(kit.box(Vector3(0.95, alto, 0.05), mat, Vector3(0, -alto, 0)), true)
		vara.add_child(cuelga, true)
	_armazon_ao(vara, dx, dz, rumbo)

## Banco de espera: el que se sienta ya perdió el turno.
func _banco_ao(dx: float, dz: float, largo: float, rumbo := 0.0) -> void:
	var b := Node3D.new()
	b.add_child(kit.block(Vector3(largo, 0.12, 0.6), "madera_tabla", Vector3(0, 0.45, 0)), true)
	b.add_child(kit.block(Vector3(largo, 0.6, 0.1), "madera_tabla", Vector3(0, 0.57, -0.28)), true)
	for lado: float in [-1.0, 1.0]:
		b.add_child(kit.box(Vector3(0.14, 1.0, 0.5), "hierro", Vector3(lado * (largo * 0.5 - 0.2), -0.55, 0)), true)
	_armazon_ao(b, dx, dz, rumbo)

func ao_sello() -> void:
	giro = 0.6
	# Una fila que da tres vueltas para nadie. Al final muerden el papel: los lebreles duermen al costado, en casillas numeradas.
	for i in 3:
		pon("baranda", -1.4 if i % 2 == 0 else 1.4, 11.0 - i * 3.0)
		pon("baranda", -3.4 if i % 2 == 0 else 3.4, 9.5 - i * 3.0, PI * 0.5, 0.7)
	_arco_ao(0, 0.5, 5.0)
	_cuarto_ao(8.4, 2.0, -PI * 0.5)
	pon("mesa", 9.0, 0.2, PI * 0.5)
	# La prensa del lacre.
	_pieza_ao(-5, -0.5, 0.55, 4, 1.1, 1.2, "madera_viga")
	_pieza_ao(-5, -0.5, 2.7, 0.6, 2.6, 0.6)
	_pieza_ao(-5, -0.5, 1.6, 1.3, 0.32, 1, "cristal")
	for q: Vector2 in [Vector2(-10.6, 4.4), Vector2(-11.4, 7.6), Vector2(-10.6, 10.8)]:
		var casilla := Node3D.new()
		for lado: float in [-1.0, 1.0]:
			casilla.add_child(kit.block(Vector3(0.14, 1.5, 2.2), "madera_tabla", Vector3(lado * 0.9, -0.3, 0)), true)
		casilla.add_child(kit.block(Vector3(1.9, 1.5, 0.14), "madera_tabla", Vector3(0, -0.3, -1.05)), true)
		casilla.add_child(kit.gable(2.6, 2.3, 0.8, "teja", Vector3(0, 1.2, 0)), true)
		casilla.add_child(kit.box(Vector3(0.36, 0.3, 0.06), "bronce", Vector3(0, 1.3, 1.16)), true)
		_armazon_ao(casilla, q.x, q.y, PI * 0.5)
	# El carro de las peras, volcado donde lo pararon.
	pon("carro", 6.6, 9.4, 0.5)
	for q: Vector2 in [Vector2(5.0, 11.4), Vector2(6.1, 12.0), Vector2(8.6, 11.2)]:
		pon("caja", q.x, q.y, q.x * 1.7)
	pon("costal", 4.6, 9.2, 0.8)
	farol(3.6, 12.6)
	farol(-7.4, 2.2)
	brillo(-5, -0.5, 2.4, 2, 7, Color("ff6a5a"))
	inscripcion("letrero", 1.6, 14.4, "Garita del Lacre", "Las mordeduras del lebrel tienen valor de firma.")
	manada("ao_lebrel_lacre", ["lebrel_lacre"], 3, -7.4, 7.6, 3.5)
	manada("ao_cola_volada", ["pasaporte_alado", "mosca_rubrica"], 4, 8.0, 8.0, 5.0)
	manada("ao_mosca_rubrica", ["mosca_rubrica"], 2, 2.0, -5.0, 2.5)
	cofre(premio(2), 10.1, 3.0, PI)
	marca("pera_mordida_1", "pera_mordida", "huella", "Mirá la pera mordida", 4.0, 13.4, "Tres mordiscos chicos, de nena. El cuarto es de perro.")
	marca("pera_mordida_2", "pera_mordida", "huella", "Mirá la pera mordida", -1.6, 8.0, "Esta hizo la fila entera. Tiene un número de turno clavado en el cabito.")
	marca("pera_mordida_3", "pera_mordida", "huella", "Mirá la pera mordida", -9.0, 5.8, "El corazón de la pera está en el plato del lebrel, limpio. Al lado hay lacre fresco.")
	marca("accion_ao_rastro", "accion_ao_rastro", "muestra", "Levantá la impresión en lacre", -5.0, 1.0, "Una pera mordida aparece en el papel. Debajo, un número de casillero.")
	zona_mision("ao_sello", "Garita del Lacre", 17)

func ao_llaves() -> void:
	giro = -0.35
	# Cuatro paredes de casilleros se vigilan entre sí alrededor de una llave que no abre ninguno. El cero lo pusieron lejos, de penitencia.
	_fichero_ao(7.0, 2.4, 5)
	_fichero_ao(13.2, 7.8, 4, -PI * 0.5)
	_fichero_ao(7.0, 13.6, 3, PI)
	_arco_ao(0.2, 8.0, 5.0, PI * 0.5)
	var llave := Node3D.new()
	llave.add_child(kit.block(Vector3(0.5, 5.2, 0.5), "bronce", Vector3(0, -0.8, 0)), true)
	llave.add_child(kit.box(Vector3(0.8, 0.3, 0.8), "oro", Vector3(0, 3.6, 0)), true)
	for i in 10: # el ojo de la llave
		var gajo := _centrado(Vector3(0.95, 0.42, 0.42), "bronce", TAU * i / 10.0 + PI * 0.5)
		gajo.position = Vector3(cos(TAU * i / 10.0) * 1.2, 5.6 + sin(TAU * i / 10.0) * 1.2, 0)
		llave.add_child(gajo, true)
	for i in 3:
		llave.add_child(kit.block(Vector3(1.3 - i % 2 * 0.5, 0.35, 0.4), "bronce", Vector3(0.7, 0.4 + i * 0.6, 0)), true)
	_armazon_ao(llave, 7.0, 8.0, 0.5)
	pon("umbral", 7.0, 8.0, 0.0, 1.3)
	# El casillero cero.
	var cero := Node3D.new()
	cero.add_child(kit.block(Vector3(1.8, 3.2, 1.5), "hierro", Vector3(0, -0.8, 0)), true)
	cero.add_child(kit.box(Vector3(1.4, 1.9, 0.14), "bronce", Vector3(0, 0.2, 0.75)), true)
	for i in 8:
		var gajo := _centrado(Vector3(0.24, 0.12, 0.1), "oro", TAU * i / 8.0 + PI * 0.5)
		gajo.position = Vector3(cos(TAU * i / 8.0) * 0.26, 1.3 + sin(TAU * i / 8.0) * 0.36, 0.86)
		cero.add_child(gajo, true)
	_armazon_ao(cero, -12.0, 1.0, 0.7)
	for i in 5: # la cadena que lo separa de los demás
		_pieza_ao(-13.6 + i * 1.5, 4.6 - i * 0.7, 0.35, 0.16, 1.5, 0.16)
	pon("baul", 3.2, 12.4, 0.8)
	pon("caja", 10.8, 4.6, 0.3)
	pon("barril", 11.7, 12.2)
	farol(3.4, 4.6)
	brillo(7.0, 8.0, 4.6, 2.4, 10)
	brillo(-11.3, 2.2, 1.6, 1.4, 5, Color("ffcf6a"))
	inscripcion("letrero", -3.4, 11.2, "Consigna de las Mil Llaves", "Las llaves de los recuerdos se entregan a cambio de otro recuerdo.")
	manada("ao_ordenador_llaves", ["ordenador_llaves"], 2, 7.0, 7.4, 4.0)
	manada("ao_candado_sordo", ["candado_sordo"], 3, -10.4, 5.6, 4.0)
	manada("ao_valija_viuda", ["valija_viuda", "candado_sordo"], 2, -2.0, 14.0, 3.0)
	cofre(premio(2), 11.2, 11.0, -2.2)
	marca("llave_suelta_1", "llave_suelta", "engranaje", "Descolgá la llave", 4.6, 4.2, "Pesa como una casa chica. En el ojo dice «cocina».")
	marca("llave_suelta_2", "llave_suelta", "engranaje", "Descolgá la llave", 11.6, 8.8, "Está tibia. Alguien la apretó hasta hace un rato.")
	marca("llave_suelta_3", "llave_suelta", "engranaje", "Descolgá la llave", 5.4, 11.8, "Los dientes dibujan una cordillera. Falta un pico.")
	marca("llave_suelta_4", "llave_suelta", "engranaje", "Descolgá la llave", -4.6, 7.0, "Es de juguete. Igual la confiscaron.")
	marca("accion_ao_caja", "accion_ao_caja", "lista", "Abrí el casillero cero", -11.0, 2.6, "Sale una carcajada y se va volando. Queda la lista: tiene más nombres que habitantes.")
	zona_mision("ao_llaves", "Consigna de las Mil Llaves", 17)

func ao_juicio() -> void:
	giro = -PI * 0.5
	# El público se sienta en ronda y mira la jaula. El estrado mira para otro lado.
	_arco_ao(0, -9, 10)
	pon("estandarte", 0, -8.2, PI, 1.6, 10.6)
	_pieza_ao(0, -5, 0.72, 7, 1.44, 2, "piedra_rustica")
	_pieza_ao(0, -6.6, 0.45, 4, 0.9, 1.4, "piedra_rustica")
	pon("trono", 0, -7.0, PI, 0.8, 0.86)
	for lado: float in [-1.0, 1.0]:
		_bocina_ao(5.2 * lado, -4.4, -lado * 0.8)
		pon("estatua_llorona", 8.4 * lado, -7.4, -lado * 0.6)
		pon("candelabro", 2.6 * lado, -5.0, 0.0, 0.8, 1.42)
	pon("jaula", 0, 1.0, 0.4, 1.4, 3.3)
	pon("umbral", 0, 1.0, 0.0, 1.2)
	for fila in 3:
		for i in 6:
			var a := (i - 2.5) * 0.36 + (0.1 if i > 2 else -0.1)
			var lejos := 8.0 + fila * 2.1
			_banco_ao(sin(a) * lejos, -3.0 + cos(a) * lejos, 2.2 + fila * 0.4, a + PI)
	brillo(0, -4.0, 3.2, 2.4, 10, Color("ffd68a"))
	brillo(0, 1.0, 2.6, 1.4, 6)
	farol(-11.8, 0.4)
	farol(11.8, 0.4)
	inscripcion("letrero", -2.4, 13.4, "Tribunal de Nadie", "El prefecto se declara inocente de todo lo que no recuerda.")
	manada("ao_testigo_hueco", ["testigo_hueco"], 3, 0, 4.6, 6.0)
	manada("ao_prefecto_nadie", ["prefecto_nadie", "ujier_pliegue"], 2, 0, -1.6, 2.5)
	manada("ao_ujier_pliegue", ["ujier_pliegue"], 2, 11.0, -8.6, 3.0)
	cofre(premio(2), 2.8, -12.4, PI)
	marca("accion_ao_fallo", "accion_ao_fallo", "papeles", "Estampá la lista en el estrado", 0, -3.2, "El estrado pronuncia uno por uno los nombres confiscados. Nadie objeta.")
	zona_mision("ao_juicio", "Tribunal de Nadie", 17)

func ao_sastre() -> void:
	giro = 1.2
	# Bajo techo se corta y se cose. Afuera hacen cola los maniquíes, y al fondo está el bolsillo donde cabe un invierno.
	_cobertizo_ao(-2.0, -3.0, 9.0, 6.0)
	pon("mesa", -3.6, -3.0)
	pon("mesa", -1.8, -3.0)
	pon("banco_carpintero", 1.2, -4.2)
	_vara_ao(-2.0, -5.0, 6, 0.0, "tela", false)
	for i in 4: # carreteles
		var hilo := Node3D.new()
		hilo.add_child(kit.cylinder(0.42, 0.42, 0.12, "madera_tabla", Vector3.ZERO, 14), true)
		hilo.add_child(kit.cylinder(0.3, 0.3, 0.7, ["tela", "nieve", "cuero", "oro"][i], Vector3(0, 0.12, 0), 14), true)
		hilo.add_child(kit.cylinder(0.42, 0.42, 0.12, "madera_tabla", Vector3(0, 0.82, 0), 14), true)
		_armazon_ao(hilo, -5.6 + i * 0.95, -0.9 + i % 2 * 0.5, i * 0.7)
	_fichero_ao(4.4, -6.0, 2, -0.3)
	for i in 5: # la cola, cada uno con la medida del que no volvió a buscar su traje
		var d := Vector2(4.6 + i * 1.7, -0.4 + sin(i * 1.3) * 0.7)
		pon("maniqui_base", d.x, d.y, i, 1.2)
		pon("maniqui_poste", d.x, d.y, i, 1.5)
		pon("maniqui_cabeza", d.x, d.y, i * 0.8, 1.4, 2.06)
		var traje := Node3D.new()
		traje.add_child(kit.box(Vector3(0.62, 0.75, 0.34), "tela" if i % 2 == 0 else "cuero", Vector3(0, 1.1, 0)), true)
		traje.add_child(kit.box(Vector3(0.8, 0.18, 0.38), "tela", Vector3(0, 1.72, 0)), true)
		if i != 3: # a este le falta la manga del copo
			traje.add_child(kit.box(Vector3(0.17, 0.8, 0.2), "tela", Vector3(0.42, 0.98, 0)), true)
		traje.add_child(kit.solid(Vector3(0.6, 1.9, 0.5)), true)
		_armazon_ao(traje, d.x, d.y, i * 0.8)
	# El bolsillo: boca arriba, con botón y puntadas, lleno de nieve.
	var bolsillo := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		var falda := _centrado(Vector3(0.3, 4.2, 4.4), "tela", lado * 0.2)
		falda.position = Vector3(lado * 2.2, 0.8, 0)
		bolsillo.add_child(falda, true)
	bolsillo.add_child(kit.block(Vector3(4.6, 4.6, 0.3), "tela", Vector3(0, -1.2, -2.1)), true)
	bolsillo.add_child(kit.block(Vector3(4.2, 2.6, 0.3), "tela", Vector3(0, -1.2, 2.1)), true)
	bolsillo.add_child(kit.block(Vector3(4.0, 2.2, 4.0), "nieve", Vector3(0, -1.0, 0)), true)
	bolsillo.add_child(kit.boulder(Vector3(3.6, 1.6, 3.4), "nieve", 2, Vector3(-0.2, 1.3, -0.2)), true)
	var boton := kit.cylinder(0.5, 0.5, 0.16, "bronce", Vector3(0, 0.7, 2.26), 14)
	boton.rotation.x = PI * 0.5
	bolsillo.add_child(boton, true)
	for i in 7:
		bolsillo.add_child(kit.box(Vector3(0.34, 0.07, 0.06), "nieve", Vector3(i * 0.6 - 1.8, 1.24, 2.26)), true)
	_armazon_ao(bolsillo, -11.0, 1.4, 0.9)
	brillo(-2.0, -3.0, 2.6, 2, 8, Color("ffcf8a"))
	brillo(-11.0, 1.4, 3.2, 1.8, 7, Color("bfe6ff"))
	farol(8.6, 2.0)
	inscripcion("letrero", 3.4, 2.0, "Taller del Forro", "Dobladillos con garantía contra deshielos.")
	manada("ao_canilla_hueso", ["canilla_hueso"], 4, 0.6, 6.0, 5.0)
	manada("ao_sastre_bolsillo", ["sastre_bolsillo", "canilla_hueso"], 2, -10.0, -4.4, 3.0)
	cofre(premio(2), -5.4, -4.6, 0.4)
	marca("accion_ao_forro", "accion_ao_forro", "herramientas", "Descosé el bolsillo interior", -8.4, 3.6, "Empieza a nevar dentro del bolsillo. Después, afuera, un poquito.")
	zona_mision("ao_sastre", "Taller del Forro", 17)

func ao_patio() -> void:
	giro = 0.0
	# Los que no pudieron pagar la entrada se quedaron a vivir en los cuartos de retenidos. Tres al fondo, uno por ala, y el comedor en el medio.
	for c: Array in [[-14.8, -8.0, PI * 0.5], [-5.4, -15.8, 0.0], [0.0, -15.8, 0.0], [5.4, -15.8, 0.0], [15.0, -8.0, -PI * 0.5]]:
		_cuarto_ao(c[0], c[1], c[2])
		var rumbo: float = c[2]
		var cama := _dentro_ao(c[0], c[1], rumbo, 1.55, -1.1)
		pon("cama", cama.x, cama.y, rumbo + PI)
		var baul := _dentro_ao(c[0], c[1], rumbo, -1.8, -1.85)
		pon("baul", baul.x, baul.y, rumbo)
	# Lo que cada uno trajo escondido: estantes de llaves, la caja de peras, los expedientes, los discos y las telas.
	pon("estanteria", -16.75, -7.85, PI * 0.5)
	pon("yunque", -13.2, -9.8, 0.4, 0.8)
	pon("caja", -7.4, -15.2, 0.3)
	pon("costal", -6.2, -17.6, 0.2, 0.8)
	pon("estanteria", -0.3, -17.72)
	pon("libros", -1.9, -15.6, 0.7)
	_pieza_ao(3.4, -15.4, 0.5, 0.7, 1.0, 1.6, "madera_tabla") # la mesa del fonógrafo
	var disco := Node3D.new()
	disco.add_child(kit.cylinder(0.34, 0.34, 0.05, "obsidiana", Vector3(0, 1.0, 0.3), 14), true)
	disco.add_child(kit.cylinder(0.06, 0.34, 0.6, "bronce", Vector3(0, 1.1, -0.35), 10), true)
	_armazon_ao(disco, 3.4, -15.4)
	pon("estanteria", 16.95, -8.25, -PI * 0.5)
	pon("maniqui_base", 13.4, -6.0)
	pon("maniqui_poste", 13.4, -6.0, 0.0, 1.4)
	# El comedor de tránsito.
	_cobertizo_ao(1.6, -6.0, 9.0, 6.4)
	pon("mesa", 0.0, -6.0)
	pon("mesa", 1.85, -6.0)
	pon("velas", 0.9, -6.0, 0.0, 0.7, 1.05)
	pon("olla", 5.0, -6.0)
	pon("barril", 5.2, -4.2)
	brillo(5.0, -6.0, 1.3, 1.7, 7, Color("ffb060"))
	brillo(0.9, -6.0, 2.6, 1.8, 9, Color("ffcf8a"))
	# La entrada, la ventanilla de despacho, la cola y los ficheros contra el barranco.
	_arco_ao(-15.4, 1.0, 7, PI * 0.5)
	_arco_ao(11.2, -14.6, 5, -PI * 0.25)
	_pieza_ao(-9, -1.0, 0.6, 1.4, 1.2, 6.0, "madera_tabla")
	_pieza_ao(-9.4, -1.0, 3.6, 4, 0.22, 7.4, "tela", 0.14)
	for z_: float in [-4.4, 2.4]:
		_pieza_ao(-8.0, z_, 1.8, 0.24, 4.4, 0.24)
		_pieza_ao(-10.8, z_, 1.5, 0.24, 3.9, 0.24)
	for i in 3:
		_banco_ao(-4.6, -3.4 + i * 1.7, 2.6, -PI * 0.5)
	_fichero_ao(-9.4, 4.8, 3, PI)
	_fichero_ao(-3.8, 4.6, 4, PI)
	_bocina_ao(7.6, -1.4, -PI * 0.5)
	_bocina_ao(-9.6, -11.6, PI * 0.3)
	_vara_ao(11.6, -3.2, 3, -PI * 0.5)
	pon("campana", 8.6, -11.4, -0.6)
	pon("pozo", -11.6, -13.6)
	pon("lena", 7.6, -5.0, PI * 0.5)
	banderines(Vector3(-8.0, 3.4, -4.4), Vector3(-2.6, 3.2, -8.8), 6)
	for q: Vector2 in [Vector2(-12.4, -3.6), Vector2(3.2, -1.4), Vector2(8.4, -9.0)]:
		farol(q.x, q.y)
	inscripcion("aviso", -13.2, 3.6, "Tarifa de entrada", "Se admite un recuerdo por persona. El resto será depositado en consigna.")
	inscripcion("letrero", -1.4, 1.6, "La Aduana del Olvido", "Las personas sin nombre pasan primero.")
	for q: Array in [["ao_dalia1", -10.6, -1.0, -6.0, -1.0], ["ao_dalia2", -4.4, -14.6, -4.4, -11.0], ["ao_edgar1", -7.0, 3.0, -7.0, 6.0], ["ao_edgar2", -14.0, -8.9, -10.0, -8.9],
			["ao_felisa1", -6.6, -1.7, -4.0, -1.7], ["ao_felisa2", 1.0, -14.6, 1.0, -11.0], ["ao_omar1", 10.2, -3.2, 13.0, -3.2], ["ao_omar2", 13.8, -6.8, 10.0, -6.8],
			["ao_rita1", 5.8, -1.4, 9.0, -1.4], ["ao_rita2", 6.4, -14.6, 6.4, -11.0],
			["ao_mesa1", -0.4, -7.9, 0.0, -6.0], ["ao_mesa2", 2.0, -7.9, 1.8, -6.0], ["ao_mesa3", -0.4, -4.1, 0.0, -6.0], ["ao_mesa4", 2.2, -4.1, 1.8, -6.0],
			["ao_mesa5", 3.8, -7.9, 2.6, -6.0], ["ao_olla", 6.6, -6.6, 5.0, -6.0], ["ao_campana", 7.4, -10.0, 8.6, -11.4], ["ao_puerta", -12.6, 0.6, -16.0, 0.6], ["ao_pozo", -9.8, -13.8, -11.6, -13.6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("dalia", -10.6, -1.0)
	_vecino("edgar", -7.0, 3.0)
	_vecino("felisa", -6.6, -1.7)
	_vecino("omar", 10.2, -3.2)
	_vecino("rita", 5.8, -1.4)
	zona_mision("ao_patio", "La Aduana del Olvido", 22)

func ao_discos() -> void:
	giro = 2.6
	# Un tornamesa del tamaño de una pista de baile. Las bocinas subieron la loma para oír mejor y ya no bajan.
	var plato := Node3D.new()
	plato.add_child(kit.cylinder(3.5, 3.5, 2.6, "madera_viga", Vector3(0, -1.4, 0), 14), true)
	plato.add_child(kit.solid(Vector3(5.6, 2.6, 5.6), Vector3(0, -1.4, 0)), true)
	plato.add_child(kit.cylinder(3.2, 3.2, 0.12, "obsidiana", Vector3(0, 1.2, 0), 14), true)
	for i in 3:
		plato.add_child(kit.cylinder(2.8 - i * 0.6, 2.8 - i * 0.6, 0.02 + i * 0.012, "hierro" if i % 2 == 0 else "obsidiana", Vector3(0, 1.32, 0), 14), true)
	plato.add_child(kit.cylinder(0.8, 0.8, 0.08, "oro", Vector3(0, 1.32, 0), 14), true)
	plato.add_child(kit.cylinder(0.1, 0.06, 0.4, "bronce", Vector3(0, 1.4, 0), 8), true)
	plato.add_child(kit.cylinder(0.5, 0.4, 3.4, "bronce", Vector3(4.2, -1.2, 0), 12), true)
	var brazo := kit.box(Vector3(0.24, 0.24, 3.4), "bronce", Vector3(3.1, 1.9, 1.2))
	brazo.rotation = Vector3(0.1, -0.75, 0)
	plato.add_child(brazo, true)
	plato.add_child(kit.cylinder(0.05, 0.2, 0.55, "cristal", Vector3(2.0, 1.36, 2.3), 8), true)
	_armazon_ao(plato, -3.0, -1.6, 0.3)
	_bocina_ao(2.6, 5.4, PI * 0.95)
	_bocina_ao(-3.2, 7.0, PI)
	_bocina_ao(-9.4, 5.6, PI * 0.85)
	_fichero_ao(-11.2, -5.4, 2, PI * 0.5)
	_fichero_ao(5.6, 0.6, 2, -PI * 0.55)
	for i in 3: # butacas para los que venían a oír irse a alguien
		pon("silla", -5.6 + i * 2.4, -6.8 + absf(i - 1) * 0.5, PI + (i - 1) * 0.25, 1.1)
	brillo(-3.0, -1.6, 3.4, 2.6, 10)
	brillo(-3.2, 5.6, 2.4, 1.4, 7, Color("ff9ad0"))
	farol(2.4, -4.4)
	inscripcion("letrero", 1.2, -8.4, "Fonoteca de las Partidas", "El silencio también ocupa espacio.")
	manada("ao_gramofono_ciego", ["gramofono_ciego"], 2, 6.4, -5.2, 3.5)
	manada("ao_polilla_vinilo", ["polilla_vinilo"], 4, -7.0, 10.6, 4.5)
	manada("ao_fonoteca_baja", ["gramofono_ciego", "polilla_vinilo"], 2, -9.6, -10.0, 3.0)
	cofre(premio(2), -13.4, -4.8, PI * 0.5)
	recurso("esencia", 4.4, 9.8)
	marca("accion_ao_surco", "accion_ao_surco", "torno", "Dale vuelta al disco", -0.4, -4.6, "El reverso tiene un surco que empieza en el centro. Va hacia afuera, como quien se va.")
	zona_mision("ao_discos", "Fonoteca de las Partidas", 17)

func ao_canal() -> void:
	giro = PI
	# La tinta baja del tintero grande, cuesta abajo y de esclusa en esclusa, hasta que ya no se lee.
	for i in 10:
		var tramo := Node3D.new()
		for lado: float in [-1.0, 1.0]:
			tramo.add_child(kit.block(Vector3(2.9, 1.7, 0.38), "piedra_rustica", Vector3(0, -1.0, lado * 1.05)), true)
		tramo.add_child(kit.box(Vector3(2.9, 1.3, 1.75), "obsidiana", Vector3(0, -0.92, 0)), true)
		if i % 3 == 1:
			tramo.add_child(kit.block(Vector3(0.2, 1.9, 1.8), "hierro", Vector3(-1.3, -0.4, 0)), true)
			tramo.add_child(kit.box(Vector3(0.36, 0.3, 2.6), "bronce", Vector3(-1.3, 1.5, 0)), true)
		_armazon_ao(tramo, 10.4 - i * 2.8, -1.0)
	var tintero := Node3D.new()
	tintero.add_child(kit.cylinder(2.0, 1.7, 3.6, "cristal", Vector3(0, -1.0, 0), 14), true)
	tintero.add_child(kit.cylinder(0.9, 1.1, 0.8, "bronce", Vector3(0, 2.6, 0), 14), true)
	tintero.add_child(kit.solid(Vector3(3.2, 3.6, 3.2), Vector3(0, -1.0, 0)), true)
	_armazon_ao(tintero, 13.6, -1.0)
	pon("pluma_grande", 13.6, -1.0, 0.8, 4.0, 2.8)
	_arco_ao(-5.4, -1.0, 5, PI * 0.5)
	var puente := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		puente.add_child(kit.block(Vector3(2.4, 1.5, 0.7), "piedra_rustica", Vector3(0, -1.0, lado * 1.7)), true)
		puente.add_child(kit.block(Vector3(2.4, 1.2, 0.6), "piedra_rustica", Vector3(0, -1.0, lado * 2.3)), true)
	puente.add_child(kit.block(Vector3(2.4, 0.22, 3.2), "madera_tabla", Vector3(0, 0.7, 0)), true)
	_armazon_ao(puente, 2.6, -1.0)
	_vara_ao(2.0, 5.4, 6, 0.15, "cera", false) # los pliegos lavados, puestos a secar sin nombre
	_vara_ao(-4.8, 7.6, 4, -0.2, "cera", false)
	pon("mesa", 7.4, 4.0, 0.3)
	pon("barril", 9.0, 4.4)
	pon("barril", 9.7, 3.5)
	brillo(13.6, -1.0, 2.0, 2.2, 8)
	brillo(-5.4, -1.0, 3.0, 1.6, 7)
	farol(4.6, 2.4)
	inscripcion("letrero", 9.6, 1.6, "Canal del Tintero", "La tinta procede de nombres tachados.")
	manada("ao_aguatero_tinta", ["aguatero_tinta"], 2, 7.0, -6.4, 4.0)
	manada("ao_cangrejo_sellos", ["cangrejo_sellos"], 4, -9.6, 3.6, 4.5)
	manada("ao_tendedero", ["mosca_rubrica", "aguatero_tinta"], 3, -1.0, 11.0, 4.0)
	cofre(premio(2), -10.6, -5.2, 0.3)
	recurso("mineral", -3.0, -9.4)
	marca("ao_tinta", "ao_tinta", "papeles", "Mojá el papel", 6.4, 0.9, "La tinta se aferra al papel. Donde había una mancha aparece una letra de mujer.")
	zona_mision("ao_canal", "Canal del Tintero", 17)

func ao_anden() -> void:
	giro = PI * 0.5
	# La vía acompaña la loma y sigue derecho donde la loma se termina. El tren también.
	for i in 12:
		var en := -15.0 + i * 2.4
		var via := Node3D.new()
		for lado: float in [-1.0, 1.0]:
			via.add_child(kit.box(Vector3(2.5, 0.3, 0.2), "hierro", Vector3(0, 0.1, lado)), true)
		for k in 2:
			via.add_child(kit.box(Vector3(0.5, 0.5, 3.2), "madera_viga", Vector3(k * 1.2 - 0.6, -0.35, 0)), true)
		_armazon_ao(via, en, -5.6, 0.0, 0.0 if en < 7.0 else _cota(6.6, -5.6) - _cota(en, -5.6))
	var anden := Node3D.new()
	anden.add_child(kit.block(Vector3(13, 2.4, 2.6), "piedra_rustica", Vector3(0, -1.9, 0)), true)
	anden.add_child(kit.box(Vector3(13, 0.06, 0.4), "oro", Vector3(0, 0.5, -1.05)), true)
	for i in 4:
		anden.add_child(kit.block(Vector3(0.24, 3.3, 0.24), "hierro", Vector3(i * 3.6 - 5.4, 0.5, 0.8)), true)
	anden.add_child(kit.gable(12.4, 3.4, 0.9, "teja", Vector3(0, 3.8, 0)), true)
	for lado: float in [-1.0, 1.0]:
		anden.add_child(kit.block(Vector3(2.6, 0.12, 0.6), "madera_tabla", Vector3(lado * 3.4, 0.95, 0.7)), true)
		anden.add_child(kit.block(Vector3(2.6, 0.5, 0.3), "hierro", Vector3(lado * 3.4, 0.5, 0.7)), true)
	var reloj := kit.cylinder(0.7, 0.7, 0.16, "nieve", Vector3(0, 3.1, 0.08), 14) # sin agujas: el tren siempre está por llegar
	reloj.rotation.x = -PI * 0.5
	anden.add_child(reloj, true)
	anden.add_child(kit.box(Vector3(0.1, 0.6, 0.1), "hierro", Vector3(0, 3.6, 0)), true)
	_armazon_ao(anden, -4.0, -1.8)
	_bocina_ao(5.2, -1.6, PI * 0.5)
	pon("baul", -11.6, -1.2, 0.4)
	pon("caja", -12.4, -2.0, 1.1)
	pon("farol_arcano", -13.8, -2.2)
	brillo(-13.8, -2.2, 4.2, 2, 9, Color("ffd68a"))
	brillo(-4.0, -1.8, 3.2, 1.6, 8, Color("ffd68a"))
	brillo(9.0, -5.6, 1.4, 2.4, 9)
	inscripcion("letrero", -9.0, 0.6, "Andén sin Tren", "La vía termina en la última nota del silbato.")
	manada("ao_farol_ausentes", ["farol_ausentes"], 3, -9.0, -9.0, 3.5)
	manada("ao_equipaje_solo", ["valija_viuda", "farol_ausentes"], 2, 4.0, -2.4, 2.2)
	cofre(premio(2), -14.6, -7.8, 0.9)
	marca("senal_anden_1", "senal_anden", "faro", "Encendé la señal", -11.6, -3.8, "La llama sale verde. Nadie sube.")
	marca("senal_anden_2", "senal_anden", "faro", "Encendé la señal", -1.0, -7.8, "Esta sale ámbar. Los rieles zumban bajito.")
	marca("senal_anden_3", "senal_anden", "faro", "Encendé la señal", 7.0, -3.6, "Roja, donde ya casi no hay suelo. Muy lejos, algo contesta.")
	marca("ao_musica", "ao_musica", "alarma", "Poné el disco", 5.6, -3.2, "Un silbato da paso a una voz de barítono. Canta mal y no le importa.")
	zona_mision("ao_anden", "Andén sin Tren", 17)

func ao_paso() -> void:
	giro = PI
	# Dos carriles. El de ida se achica, el de vuelta está cerrado tres veces, y en el medio queda lo que la gente soltó para arrepentirse más liviana.
	for i in 3:
		var z_ := 10.0 - i * 6.0
		_arco_ao(0, z_, 7.0 - i)
		_pieza_ao(1.4, z_, 1.15, 2.4, 0.25, 0.25, "cristal", 0.4)
		pon("reja", 5.0, z_)
		_pieza_ao(6.6, z_, 1.6, 0.6, 4.0, 0.8, "piedra_rustica")
	for i in 6:
		pon("baranda", 6.8, 8.5 - i * 2.9, PI * 0.5, 0.72)
	for q: Array in [["baul", -4.4, 7.4, 0.5], ["caja", -5.3, 6.5, 1.2], ["costal", -4.6, 5.6, 0.2], ["caja", -4.2, 1.6, 0.6], ["baul", -5.2, 0.8, 2.4], ["urna", -4.4, -0.2, 0.0]]:
		pon(q[0], q[1], q[2], q[3])
	pon("espejo", 0, -8.6, 0.0, 1.1) # para que cada cual vea quién es el que no vuelve
	brillo(0, -7.4, 2.8, 2.2, 9)
	farol(-3.9, 11.6)
	farol(4.0, -1.0)
	inscripcion("letrero", 3.9, 12.8, "Paso de los Arrepentidos", "Para desandar el camino se requiere una copia sellada.")
	manada("ao_torniquete_vivo", ["torniquete_vivo"], 2, 0, 1.0, 2.6)
	manada("ao_arrepentidos", ["torniquete_vivo", "pasaporte_alado"], 3, -8.0, 9.0, 4.5)
	cofre("raro", 5.2, -5.4, PI)
	recurso("esencia", 5.0, 5.0)
	marca("ao_cruce", "ao_cruce", "torno", "Validá la lista", -1.4, -4.4, "El torniquete marca salida definitiva. Después lo piensa y marca regreso.")
	zona_mision("ao_paso", "Paso de los Arrepentidos", 17)

func ao_indice() -> void:
	giro = 0.4
	# El índice se abre como un fichero de escritorio: seis hojas alrededor del eje. Los búhos anidan arriba y clasifican lo que cae.
	for i in 6:
		var a := TAU * i / 6.0
		var filas := 3 + i % 3
		_fichero_ao(cos(a) * 7.6, sin(a) * 7.6, filas, -a)
		if i % 2 == 0:
			pon("nido", cos(a) * 7.6, sin(a) * 7.6, a, 0.62, filas * 1.2 + 0.14)
	var eje := Node3D.new()
	eje.add_child(kit.cylinder(1.7, 1.4, 5.6, "madera_viga", Vector3(0, -0.6, 0), 14), true)
	eje.add_child(kit.solid(Vector3(2.6, 5.6, 2.6), Vector3(0, -0.6, 0)), true)
	for i in 4:
		eje.add_child(kit.cylinder(1.78 - i * 0.07, 1.78 - i * 0.07, 0.16, "bronce", Vector3(0, 0.4 + i * 1.3, 0), 14), true)
	_armazon_ao(eje, 0, 0)
	pon("nido", 0, 0, 0.5, 1.1, 4.9)
	pon("escalera_mano", 1.75, 0, -PI * 0.5)
	for i in 9: # fichas que nadie reclamó
		var d := Vector2.from_angle(i * 2.4) * (2.8 + i * 0.35)
		_armazon_ao(kit.box(Vector3(0.5, 0.03, 0.34), "cera"), d.x, d.y, i * 1.1, 0.03)
	brillo(0, 2.4, 2.2, 2.0, 9)
	brillo(0, 0, 6.2, 1.8, 10, Color("ffd68a"))
	farol(9.4, 6.2)
	inscripcion("letrero", 11.6, 4.4, "Índice de Nidos", "El cero se archiva bajo la letra de su antiguo dueño.")
	manada("ao_buho_indice", ["buho_indice"], 3, 0, 11.6, 4.0)
	manada("ao_fichas_caidas", ["polilla_vinilo", "buho_indice"], 3, 10.6, -7.0, 3.5)
	manada("ao_ronda_indice", ["cangrejo_sellos"], 2, -11.4, 0.0, 2.5)
	cofre(premio(2), -4.0, -9.8, 0.4)
	marca("ao_ficha", "ao_ficha", "lista", "Sacá la ficha", 0.4, 2.6, "El cero tiene forma de boca abierta. Está archivado en la R, de risa.")
	zona_mision("ao_indice", "Índice de Nidos", 17)

func ao_horno() -> void:
	giro = 0.9
	# Tres bocas: originales, copias y copias de las copias. La del medio nunca se apagó.
	var horno := Node3D.new()
	for lado: float in [-1.0, 1.0]:
		horno.add_child(kit.block(Vector3(2, 7.4, 4), "piedra_rustica", Vector3(lado * 3.0, -1.4, 0)), true)
	horno.add_child(kit.block(Vector3(6, 3, 4), "piedra_rustica", Vector3(0, 3.5, 0)), true)
	horno.add_child(kit.block(Vector3(4, 5.0, 1), "cristal", Vector3(0, -1.4, -1.2)), true)
	horno.add_child(kit.block(Vector3(2.6, 5.5, 2.6), "ladrillo_oscuro", Vector3(0, 6.5, -0.4)), true)
	horno.add_child(kit.box(Vector3(3.0, 0.4, 3.0), "hierro", Vector3(0, 11.6, -0.4)), true)
	for i in 5:
		horno.add_child(kit.box(Vector3(0.14, 1.7, 0.14), "hierro", Vector3(i * 0.8 - 1.6, 0.0, 1.5)), true)
	_armazon_ao(horno, -4.0, -8.2)
	pon("fuego", -4.0, -7.6, 0.0, 1.8, 0.1)
	humo(-4.0, -8.6, 12.0, 30, 1.6)
	for q: Vector2 in [Vector2(-10.8, -5.6), Vector2(3.6, -7.6)]:
		var boca := Node3D.new()
		boca.add_child(kit.cylinder(1.9, 1.3, 3.6, "ladrillo_oscuro", Vector3(0, -1.0, 0), 14), true)
		boca.add_child(kit.solid(Vector3(3.0, 3.6, 3.0), Vector3(0, -1.0, 0)), true)
		boca.add_child(kit.box(Vector3(1.3, 1.1, 0.5), "hierro", Vector3(0, 0.5, 1.5)), true)
		boca.add_child(kit.box(Vector3(0.9, 0.7, 0.12), "cristal", Vector3(0, 0.7, 1.72)), true)
		boca.add_child(kit.cylinder(0.4, 0.34, 2.2, "hierro", Vector3(0, 2.6, 0), 10), true)
		_armazon_ao(boca, q.x, q.y, 0.35 if q.x < 0.0 else -0.35)
		brillo(q.x, q.y + 2.4, 1.2, 1.6, 6, Color("ff8a3a"))
	for i in 7: # resmas que esperan turno
		var resma := Node3D.new()
		for k in 3 + i % 3:
			resma.add_child(kit.box(Vector3(0.8, 0.22, 0.6), "cera" if k % 2 == 0 else "cuero", Vector3(sin(k * 2.0) * 0.05, k * 0.22 - 0.1, 0)), true)
		_armazon_ao(resma, 0.4 + i % 4 * 1.05, -2.6 + int(i / 4.0) * 1.1, i * 0.5)
	pon("carro", 5.2, -0.6, 2.6)
	pon("lena", -8.0, -2.6, 0.3)
	for i in 3: # ceniza de actas
		_armazon_ao(kit.boulder(Vector3(2.2, 0.9, 1.8), "nieve", i + 3, Vector3.ZERO), -13.0 + i * 1.6, -0.6 + i * 1.7)
	brillo(-4.0, -5.4, 1.4, 4, 10, Color("ff8a3a"))
	farol(1.2, 1.0)
	inscripcion("letrero", -5.6, 1.4, "Horno de las Actas", "Alimentar sólo con originales. Las copias arden dos veces.")
	manada("ao_salamandra_folio", ["salamandra_folio"], 3, -3.0, -2.6, 3.5)
	manada("ao_resmas", ["mosca_rubrica", "salamandra_folio"], 2, 8.0, 3.0, 2.5)
	cofre(premio(2), 7.4, -7.4, -0.9)
	marca("ao_quema_1", "ao_quema", "polvora", "Quemá la orden original", -4.0, -5.0, "El humo pronuncia tu nombre y se dispersa.")
	marca("ao_quema_2", "ao_quema", "polvora", "Quemá la copia", -10.0, -3.4, "Arde dos veces, como avisaron. La segunda, con ganas.")
	marca("ao_quema_3", "ao_quema", "polvora", "Quemá la copia de la copia", 2.8, -5.0, "Esta ya no decía nada. Igual hace un ruido de alivio.")
	zona_mision("ao_horno", "Horno de las Actas", 17)

func ao_perchas() -> void:
	giro = PI * 0.5
	# Las perchas subieron a la loma para que se vean desde lejos. Ninguna de las personas que las usaban miró para arriba.
	_arco_ao(-4.6, 6.4, 4.5)
	_vara_ao(-10.4, 8.0, 5, 0.35)
	_vara_ao(-9.6, 12.2, 5, -0.2)
	_vara_ao(-3.2, 11.0, 6, 0.1)
	_vara_ao(2.0, 10.4, 3, 0.5)
	_vara_ao(-2.6, 14.6, 4, -0.1)
	# El gancho del borde: un solo abrigo, el más chico.
	_vara_ao(0.4, 6.0, 1, -0.6)
	pon("fogata", -6.4, 14.0) # apagada, con nieve arriba
	_armazon_ao(kit.boulder(Vector3(1.5, 0.7, 1.4), "nieve", 4, Vector3(0, 0.45, 0)), -6.4, 14.0)
	_banco_ao(-6.4, 16.0, 2.6, PI)
	for i in 6:
		_armazon_ao(kit.boulder(Vector3(2.6, 0.5, 2.0), "nieve", i, Vector3.ZERO), -11.0 + i * 2.4, 9.6 + sin(i * 2.1) * 2.6)
	brillo(-5.0, 10.0, 2.8, 2.2, 11, Color("bfe6ff"))
	brillo(0.4, 6.0, 2.2, 1.4, 5, Color("ffcf8a"))
	farol(-7.0, 7.4)
	inscripcion("letrero", -1.4, 7.8, "Perchero de Invierno", "Un abrigo sin reclamar sigue siendo de quien tirita.")
	manada("ao_boton_equipaje", ["boton_equipaje"], 4, -7.0, 10.2, 4.0)
	manada("ao_abrigos_ajenos", ["boton_equipaje", "sastre_bolsillo"], 2, 1.4, 13.2, 2.5)
	cofre(premio(2), -11.8, 13.0, 2.4)
	marca("ao_abrigo_1", "ao_abrigo", "carga", "Palpá el abrigo", -10.0, 9.2, "Bolsillo derecho: un boleto. Izquierdo: el mismo boleto, más viejo.")
	marca("ao_abrigo_2", "ao_abrigo", "carga", "Palpá el abrigo", -2.6, 12.2, "Está tibio, y no hay nadie adentro. No es este.")
	marca("ao_abrigo_3", "ao_abrigo", "carga", "Descolgá el abrigo chico", 0.0, 7.2, "Los dedos se te pegan al botón helado. Del puño cae un copo. Es este.")
	zona_mision("ao_perchas", "Perchero de Invierno", 17)


# --- El Contrafuerte (Cumbres Eternas): la fortaleza de un solo cuerpo que apuntala la montaña ---

## Altura del suelo en el lugar, contada desde el pie del nodo raíz.
func _cota(dx: float, dz: float) -> float:
	var at := _en(dx, dz)
	return kit.y(at.x, at.y) - root.position.y

## Pone algo a una altura fija del lugar, sin importar cómo baje el suelo. Solo para lugares con giro 0.
func _fijo(n: Node3D, en: Vector3, rumbo := 0.0, nombre_ := "Obra") -> Node3D:
	n.position = en
	n.rotation.y = rumbo
	n.name = nombre_
	root.add_child(n, true)
	return n

## Bloque macizo apoyado y un poco hundido en el suelo.
func _bloque_cf(size: Vector3, mat: String, dx: float, dz: float, rumbo := 0.0, hundido := 0.4) -> Node3D:
	var at := _en(dx, dz)
	return kit.add(root, kit.block(size, mat), at.x, at.y, rumbo - giro, -hundido, "Bloque")

## Muro de `a` a `b` con la coronación siempre a la altura `techo`, aunque el suelo baje. Cada vano es [dónde a lo largo, ancho, alto].
func _pared_cf(a: Vector2, b: Vector2, techo: float, vanos := [], remate := true, grosor := 1.4) -> void:
	var largo := a.distance_to(b)
	var base := INF
	for i in int(largo) + 1:
		base = minf(base, _cota(a.x + (b.x - a.x) * i / largo, a.y + (b.y - a.y) * i / largo))
	base -= 0.8
	var muro := Node3D.new()
	var desde := 0.0
	for v: Array in vanos + [[largo, 0.0, 0.0]]:
		var hasta: float = v[0] - v[1] * 0.5
		var ancho := hasta - desde
		if ancho > 0.05:
			muro.add_child(kit.block(Vector3(ancho, techo - base, grosor), "piedra_sillar", Vector3(desde + ancho * 0.5, base, 0)), true)
			muro.add_child(kit.box(Vector3(ancho, 2.6, grosor + 0.4), "piedra_partida", Vector3(desde + ancho * 0.5, base, 0)), true) # zócalo
			for i in int(ancho / 5.0): # aspilleras
				muro.add_child(kit.box(Vector3(0.26, 1.3, grosor + 0.06), "obsidiana", Vector3(desde + ancho * (i + 0.5) / int(ancho / 5.0), techo - 2.7, 0)), true)
		if v[1] > 0.0:
			var en := a.lerp(b, v[0] / largo)
			var dintel: float = _cota(en.x, en.y) + v[2]
			muro.add_child(kit.block(Vector3(v[1], techo - dintel, grosor), "piedra_sillar", Vector3(v[0], dintel, 0)), true)
			muro.add_child(kit.box(Vector3(v[1] + 1.0, 0.6, grosor + 0.3), "piedra_tallada", Vector3(v[0], dintel, 0)), true)
			for s: float in [-0.5, 0.5]:
				muro.add_child(kit.box(Vector3(0.5, dintel - base, grosor + 0.3), "piedra_tallada", Vector3(v[0] + s * (v[1] + 0.5), base, 0)), true)
		desde = v[0] + v[1] * 0.5
	if remate:
		muro.add_child(kit.box(Vector3(largo + 1.8, 0.35, grosor + 0.4), "piedra_tallada", Vector3(largo * 0.5, techo - 0.35, 0)), true)
	_fijo(muro, Vector3(a.x, 0, a.y), atan2(-(b.y - a.y), b.x - a.x), "Muro")

## Pretil con almenas sobre un adarve que está a la altura `en_y`.
func _almenas_cf(a: Vector2, b: Vector2, en_y: float) -> void:
	var largo := a.distance_to(b)
	var tira := Node3D.new()
	tira.add_child(kit.box(Vector3(largo, 0.8, 0.6), "piedra_sillar", Vector3(largo * 0.5, 0, 0)), true)
	tira.add_child(kit.solid(Vector3(largo, 1.4, 0.6), Vector3(largo * 0.5, 0, 0)), true)
	var n := int(largo / 3.4)
	for i in n:
		tira.add_child(kit.box(Vector3(2.0, 0.8, 0.6), "piedra_sillar", Vector3(largo * (i + 0.5) / n, 0.8, 0)), true)
		if zona == &"cumbres_eternas":
			tira.add_child(kit.box(Vector3(2.1, 0.16, 0.7), "nieve", Vector3(largo * (i + 0.5) / n, 1.58, 0)), true)
	_fijo(tira, Vector3(a.x, en_y, a.y), atan2(-(b.y - a.y), b.x - a.x), "Almenas")

## Rampa de piedra que arranca en `en` y sube `alto` a lo largo de +Z, con la baranda del lado de −X. `hondo`: cuánto baja bajo el arranque.
func _rampa_cf(en: Vector3, largo: float, alto: float, rumbo := 0.0, hondo := 0.8) -> void:
	var subida := Vector2(largo, alto)
	var rampa := Node3D.new()
	for i in 24:
		rampa.add_child(kit.box(Vector3(3.0, hondo + alto * (i + 0.5) / 24.0, largo / 24.0), "piedra_partida", Vector3(0, -hondo, largo * (i + 0.5) / 24.0)), true)
	for i in 4: # para no meterse por debajo
		rampa.add_child(kit.solid(Vector3(3.0, hondo - 0.3 + alto * i / 4.0, largo / 4.0), Vector3(0, -hondo, largo * (i + 0.5) / 4.0)), true)
	var cuesta := kit.solid(Vector3(3.0, 0.5, subida.length()))
	cuesta.rotation.x = -subida.angle()
	cuesta.position = Vector3(0, alto * 0.5, largo * 0.5) - cuesta.basis.y * 0.5
	rampa.add_child(cuesta, true)
	var baranda := kit.block(Vector3(0.35, 1.1, subida.length()), "piedra_tallada")
	baranda.rotation.x = -subida.angle()
	baranda.position = Vector3(-1.6, alto * 0.5, largo * 0.5) - baranda.basis.y * 0.3
	rampa.add_child(baranda, true)
	_fijo(rampa, en, rumbo, "Rampa")

## Techo a dos aguas con la cumbrera a lo largo de X, tímpanos de piedra, nieve arriba y pendientes que se pueden pisar.
func _techo_cf(largo: float, fondo: float, alto: float, en: Vector3, rumbo := 0.0, macizo := true) -> void:
	var t := Node3D.new()
	t.add_child(kit.gable(largo, fondo, alto, "teja"), true)
	t.add_child(kit.gable(largo + 0.3, fondo - 1.0, alto * (fondo - 1.0) / fondo - 0.15, "piedra_sillar", Vector3(0, 0.02, 0)), true)
	if zona == &"cumbres_eternas":
		t.add_child(kit.gable(largo - 0.3, fondo * 0.7, alto * 0.7, "nieve", Vector3(0, alto * 0.3 + 0.18, 0)), true)
	if macizo:
		var falda := Vector2(fondo * 0.5, alto)
		for s: float in [-1.0, 1.0]:
			var cuesta := kit.solid(Vector3(largo, 0.3, falda.length()))
			cuesta.rotation.x = s * falda.angle()
			cuesta.position = Vector3(0, alto * 0.5, s * fondo * 0.25) - cuesta.basis.y * 0.3
			t.add_child(cuesta, true)
	_fijo(t, en, rumbo, "Techo")

## Viga gigante de `a` a `b` (metros del lugar), zunchada con hierro cada seis metros.
func _viga_cf(a: Vector3, b: Vector3, grueso: float, mat := "madera_viga", zunchos := true) -> void:
	var largo := a.distance_to(b)
	var v := Node3D.new()
	v.add_child(kit.block(Vector3(grueso, largo, grueso), mat), true)
	if zunchos:
		for i in int(largo / 6.0) + 1:
			v.add_child(kit.box(Vector3(grueso + 0.24, 0.5, grueso + 0.24), "hierro", Vector3(0, minf(0.6 + i * 6.0, largo - 0.8), 0)), true)
	v.position = a
	v.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	v.name = "Viga"
	root.add_child(v, true)

## Mano de bronce: palma en `en`, con el dorso hacia `dorso`. `cierre` levanta los dedos (positivo, hacia el dorso; negativo, agarrando).
func _mano_cf(en: Vector3, dorso: Vector3, cierre: float, escala := 1.0) -> void:
	var m := Node3D.new()
	m.add_child(kit.block(Vector3(5.0, 1.2, 4.6), "bronce", Vector3(0, -0.3, 0)), true)
	if cierre < 0.0: # la muñeca, donde calza la viga
		m.add_child(kit.cylinder(1.7, 1.2, 1.3, "bronce", Vector3(0, 0.8, 0), 14), true)
		m.add_child(kit.cylinder(1.9, 1.9, 0.3, "oro", Vector3(0, 0.95, 0), 14), true)
	for i in 5: # cuatro dedos para arriba de la cuesta y el pulgar al costado
		var pulgar := i == 4
		var nudillo := Node3D.new()
		nudillo.position = Vector3(2.4, 0.0, 0.6) if pulgar else Vector3(-1.85 + i * 1.23, 0.0, -2.2)
		nudillo.rotation = Vector3(cierre, -1.1 if pulgar else (1.5 - i) * 0.09, 0)
		var largo: float = 1.9 if pulgar else [2.2, 2.6, 2.5, 2.0][i]
		nudillo.add_child(kit.box(Vector3(1.0, 0.9, largo), "bronce", Vector3(0, -0.1, -largo * 0.5)), true)
		var punta := Node3D.new()
		punta.position = Vector3(0, 0.0, -largo)
		punta.rotation.x = cierre * 1.6
		punta.add_child(kit.box(Vector3(0.86, 0.76, largo * 0.8), "bronce", Vector3(0, -0.05, -largo * 0.4)), true)
		punta.add_child(kit.box(Vector3(0.6, 0.12, 0.5), "oro", Vector3(0, 0.67 if cierre < 0.0 else -0.13, -largo * 0.62)), true) # la uña
		nudillo.add_child(punta, true)
		m.add_child(nudillo, true)
	var arriba := dorso.normalized()
	var derecha := (Vector3.RIGHT - arriba * arriba.x).normalized()
	m.basis = Basis(derecha, arriba, derecha.cross(arriba)).scaled(Vector3.ONE * escala)
	m.position = en
	m.name = "ManoDeBronce"
	root.add_child(m, true)

## Uno de los puntales del fuerte: zapata, crique de bronce con su rosca, viga de cincuenta metros y la mano contra la ladera.
func _puntal_cf(dx: float, hasta: float) -> void:
	var pie := _cota(dx, -26.0)
	var crique := Node3D.new()
	crique.add_child(kit.block(Vector3(4.0, 2.0, 4.4), "piedra_partida", Vector3(0, -0.8, 0)), true)
	crique.add_child(kit.box(Vector3(3.4, 0.4, 3.8), "piedra_tallada", Vector3(0, 1.2, 0)), true)
	crique.add_child(kit.cylinder(0.8, 0.8, 1.9, "bronce", Vector3(0, 1.6, 0), 14), true)
	for i in 5:
		crique.add_child(kit.cylinder(1.0, 0.86, 0.16, "oro", Vector3(0, 1.75 + i * 0.32, 0), 14), true)
	for i in 4: # los mangos de la rueda
		var mango := kit.box(Vector3(0.18, 0.18, 1.5), "hierro", Vector3(0, 1.62, 0))
		mango.rotation.y = i * PI * 0.5
		mango.position += mango.basis.z * 1.3
		crique.add_child(mango, true)
	_fijo(crique, Vector3(dx, pie, -26.0), 0.0, "Crique")
	var apoyo := Vector3(dx, _cota(dx, hasta), hasta)
	var normal := Vector3(_cota(dx - 2.0, hasta) - _cota(dx + 2.0, hasta), 4.0, _cota(dx, hasta - 2.0) - _cota(dx, hasta + 2.0)).normalized()
	_mano_cf(apoyo + normal * 0.3, normal, -0.14)
	_viga_cf(Vector3(dx, pie + 3.3, -26.0), apoyo + normal * 2.4, 2.2)

## Plomada de bronce con la punta a la altura `punta`, colgada de `cuelga` metros de cadena.
func _plomada_cf(dx: float, punta: float, dz: float, medida: float, cuelga: float) -> void:
	var pl := Node3D.new()
	pl.add_child(kit.cylinder(0.05, 1.7, 3.0, "bronce", Vector3.ZERO, 14), true)
	pl.add_child(kit.cylinder(1.7, 1.45, 1.6, "bronce", Vector3(0, 3.0, 0), 14), true)
	pl.add_child(kit.cylinder(1.8, 1.8, 0.3, "oro", Vector3(0, 2.95, 0), 14), true)
	pl.add_child(kit.cylinder(1.45, 0.3, 0.9, "bronce", Vector3(0, 4.6, 0), 14), true)
	pl.add_child(kit.cylinder(0.14 / medida, 0.14 / medida, cuelga / medida, "hierro", Vector3(0, 5.4, 0), 8), true)
	pl.add_child(kit.solid(Vector3(2.4, 4.0, 2.4), Vector3(0, 1.5, 0)), true)
	pl.scale = Vector3.ONE * medida
	_fijo(pl, Vector3(dx, punta, dz), 0.0, "Plomada")

## Alero de cuatro postes, con techo de teja.
func _alero_cf(dx: float, dz: float, w: float, d: float) -> void:
	var tope := -INF
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		tope = maxf(tope, _cota(dx + s.x * w * 0.5, dz + s.y * d * 0.5) + 2.9)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var en := Vector2(dx + s.x * w * 0.5, dz + s.y * d * 0.5)
		var pie := _cota(en.x, en.y) - 0.3
		_fijo(kit.block(Vector3(0.28, tope - pie, 0.28), "madera_viga"), Vector3(en.x, pie, en.y), 0.0, "Poste")
	_techo_cf(d + 0.8, w + 0.8, 1.3, Vector3(dx, tope, dz), PI * 0.5, false)

## Hilera de picas clavadas, cada una con el casco del que la dejó.
func _picas_cf(dx: float, dz: float, n: int, rumbo: float, paso := 1.1) -> void:
	for i in n:
		var pica := Node3D.new()
		pica.add_child(kit.cylinder(0.05, 0.04, 2.6, "madera_tabla", Vector3(0, -0.4, 0), 8), true)
		pica.add_child(kit.cylinder(0.02, 0.09, 0.12, "hierro", Vector3(0, 2.1, 0), 8), true)
		pica.add_child(kit.cylinder(0.09, 0.01, 0.42, "hierro", Vector3(0, 2.2, 0), 8), true)
		if i % 3 != 2: # algunos cascos ya se volaron
			pica.add_child(kit.cylinder(0.26, 0.24, 0.16, "bronce", Vector3(0, 1.66, 0), 14), true)
			pica.add_child(kit.cylinder(0.2, 0.06, 0.24, "hierro", Vector3(0, 1.8, 0), 14), true)
		pica.rotation = Vector3(rng.randf_range(-0.08, 0.08), 0, rng.randf_range(-0.08, 0.08))
		var en := Vector2((i - (n - 1) * 0.5) * paso, 0).rotated(-rumbo) + Vector2(dx, dz)
		var at := _en(en.x, en.y)
		kit.add(root, pica, at.x, at.y, rumbo, 0.0, "Pica")

## Una bota de reglamento.
func _bota_cf(at: Vector3) -> Node3D:
	var b := Node3D.new()
	b.add_child(kit.box(Vector3(0.22, 0.06, 0.52), "corteza_muerta", Vector3(0, 0, -0.1)), true)
	b.add_child(kit.box(Vector3(0.2, 0.16, 0.46), "cuero", Vector3(0, 0.06, -0.1)), true)
	b.add_child(kit.cylinder(0.12, 0.15, 0.42, "cuero", Vector3(0, 0.16, 0.08), 14), true)
	b.add_child(kit.cylinder(0.165, 0.165, 0.06, "pelaje", Vector3(0, 0.55, 0.08), 14), true)
	b.position = at
	return b

func cf_fuerte() -> void:
	giro = 0.0
	# Está construido de espaldas al valle: el muro cierra el sur, las alas bajan a los costados y el fondo queda abierto a la montaña, que es lo que cuida.
	_sin_pasto(0, 3, 40.0)
	_pared_cf(Vector2(-38.7, 28), Vector2(38.7, 28), 7.9, [[38.7, 6.0, 5.0]], false)
	_pared_cf(Vector2(-26.7, 16), Vector2(26.7, 16), 7.9, [[12.7, 2.6, 3.0], [26.7, 6.0, 5.0], [40.7, 2.6, 3.0]], false)
	for s: float in [-1.0, 1.0]:
		_pared_cf(Vector2(s * 38.0, 27.3), Vector2(s * 38.0, 15.3), 7.9, [], false)
		_pared_cf(Vector2(s * 4.4, 16.7), Vector2(s * 4.4, 27.3), 7.9, [], false)
		_pared_cf(Vector2(s * 38.0, 15.3), Vector2(s * 38.0, -21.3), 7.2)
		_pared_cf(Vector2(s * 38.7, -22), Vector2(s * 25.3, -22), 7.2)
		_techo_cf(37.8, 14.2, 4.5, Vector3(s * 32.0, 7.2, -3.6), PI * 0.5)
	_pared_cf(Vector2(-26, 15.3), Vector2(-26, -21.3), 7.2, [[19.3, 2.6, 3.0]])
	_pared_cf(Vector2(26, 15.3), Vector2(26, -21.3), 7.2, [[29.3, 2.6, 3.0]])
	# El adarve: cuatro losas parejas sobre el ala del frente.
	for i in 4:
		_fijo(kit.block(Vector3(19.4, 0.5, 13.4), "losa"), Vector3(-29.1 + i * 19.4, 7.9, 22.0), 0.0, "Adarve")
	_almenas_cf(Vector2(-38.7, 28.4), Vector2(38.7, 28.4), 8.4)
	_almenas_cf(Vector2(-38.4, 16.0), Vector2(-38.4, 28.1), 8.4)
	_almenas_cf(Vector2(38.4, 28.1), Vector2(38.4, 16.0), 8.4)
	_almenas_cf(Vector2(-24.6, 15.6), Vector2(22.0, 15.6), 8.4)
	# La rampa que sube al adarve, pegada al ala del este.
	var pie := _cota(23.7, -7.0)
	_rampa_cf(Vector3(23.7, pie, -7.0), 22.3, 8.4 - pie)
	# La torre del plomo, sobre el portón, con el brazo que mira a la montaña.
	for q: Vector2 in [Vector2(-4, 18), Vector2(4, 18), Vector2(-4, 26), Vector2(4, 26)]:
		_fijo(kit.block(Vector3(1.8, 6.6, 1.8), "piedra_sillar"), Vector3(q.x, 8.4, q.y), 0.0, "Pilar")
	_fijo(kit.block(Vector3(10.4, 3.0, 10.4), "piedra_sillar"), Vector3(0, 15.0, 22.0), 0.0, "TorreDelPlomo")
	_fijo(kit.box(Vector3(11.0, 0.5, 11.0), "piedra_tallada"), Vector3(0, 14.8, 22.0), 0.0, "Cornisa")
	_techo_cf(11.4, 12.0, 5.0, Vector3(0, 18.0, 22.0))
	_viga_cf(Vector3(0, 16.3, 18.0), Vector3(0, 16.3, 4.6), 1.2)
	for s: float in [-1.0, 1.0]: # las riostras del brazo
		_viga_cf(Vector3(s * 4.0, 12.0, 17.4), Vector3(0, 15.9, 9.0), 0.6, "madera_viga", false)
	var marca_suelo := _cota(0, 6)
	_plomada_cf(0, marca_suelo + 2.1, 6, 1.0, 15.7 - marca_suelo - 7.5)
	for i in 16: # el cuadrante donde Casto lee para qué lado se corre el mundo
		var a := TAU * i / 16.0
		_bloque_cf(Vector3(0.8 if i % 4 == 0 else 0.4, 0.16, 0.2), "oro" if i % 4 == 0 else "bronce", cos(a) * 2.5, 6.0 + sin(a) * 2.5, -a, 0.1)
	# Los cinco puntales y sus manos.
	_puntal_cf(0.0, -68.0)
	for s: float in [-1.0, 1.0]:
		_puntal_cf(s * 16.0, -66.0)
		_puntal_cf(s * 32.0, -62.0)
	for s: float in [-1.0, 1.0]: # el frente: estandartes y antorchas a los lados del portón
		pon("estandarte", s * 6.5, 29.0, 0.0, 1.3, 6.6 - _cota(s * 6.5, 29.0))
		pon("brasero", s * 4.6, 31.0)
		brillo(s * 4.6, 31.0, 1.8, 1.6, 9.0, Color("ffb060"))
	# Patio: la mesa larga, la cocina, el pozo, el archivo y el brasero de la noche.
	for i in 3:
		pon("mesa", 18.4, 6.6 + i * 1.9, PI * 0.5)
	pon("candelabro", 19.8, 8.5)
	pon("brasero", -21.2, -10.8)
	brillo(-21.2, -10.8, 1.6, 2.0, 9.0, Color("ffb060"))
	pon("lena", -21.0, -14.4, 0.5)
	_alero_cf(18.4, -4.0, 4.0, 5.0)
	pon("olla", 17.0, -4.0)
	brillo(17.0, -4.0, 1.4, 1.6, 8.0, Color("ffb060"))
	pon("estante", 19.9, -4.0, -PI * 0.5)
	pon("costal", 18.8, -6.0, 0.6)
	pon("barril", 18.6, -2.2)
	pon("pozo", 10.0, -14.0)
	_alero_cf(-22.6, 6.0, 4.0, 9.0)
	pon("mesa_alquimia", -21.4, 6.0, PI * 0.5)
	for i in 3:
		pon("estanteria", -24.5, 3.0 + i * 3.0, PI * 0.5)
		pon("libros", -23.0, 2.6 + i * 3.4, i * 1.3)
	pon("caja", -21.6, 9.4, 0.3)
	# Ala del oeste: el dormitorio. Ala del este: el taller de roscas. Al frente, la sala de armas y la despensa.
	for i in 9:
		pon("cama", -36.0, -19.0 + i * 3.8, PI * 0.5)
		if i % 2 == 0:
			pon("baul", -28.0, -19.0 + i * 3.8, -PI * 0.5)
	pon("forja", 35.0, -18.0)
	pon("yunque", 32.6, -16.4, 0.4)
	pon("banco_carpintero", 36.0, -10.0, PI * 0.5)
	pon("banco_carpintero", 36.0, -5.0, PI * 0.5)
	pon("rueda", 36.4, 0.0, PI * 0.5)
	for i in 4: # roscas de repuesto, paradas en fila
		var at := _en(29.0, -4.0 + i * 3.6)
		kit.add(root, kit.cylinder(0.8, 0.8, 1.6, "bronce", Vector3.ZERO, 14), at.x, at.y, 0.0, -0.1, "Rosca")
		kit.add(root, kit.solid(Vector3(1.3, 1.5, 1.3)), at.x, at.y, 0.0, 0.0, "RoscaSolida")
	for i in 5:
		pon("barril", 14.0 + i * 3.4, 26.2, i)
		pon("caja", 15.4 + i * 3.6, 25.0, i * 0.7)
		pon("costal", -10.0 - i * 3.6, 18.4, i)
	for i in 3:
		pon("estante", -12.0 - i * 6.0, 26.6, PI)
	_picas_cf(-22.0, 21.6, 9, 0.0)
	for q: Vector2 in [Vector2(-32, -10), Vector2(-32, 8), Vector2(32, -12), Vector2(32, 6), Vector2(-20, 22), Vector2(20, 22), Vector2(0, 22)]:
		brillo(q.x, q.y, 3.4, 1.3, 13.0, Color("ffb878"))
	for q: Vector2 in [Vector2(-23, -20), Vector2(22, -19), Vector2(-7, 14), Vector2(7, 14)]:
		farol(q.x, q.y)
	banderines(Vector3(-24.6, 5.4, -14.0), Vector3(-4.0, 6.4, 14.6), 14)
	for q: Array in [["fuerte_plomo", 0, 1.6, 0, 6], ["fuerte_patio", -6, 2, 0, 6], ["fuerte_porton", 5, 12.5, 0, 20], ["fuerte_rueda", -4.4, -20.4, 0, -26],
			["fuerte_puntal", 4.4, -20.5, 3, -26], ["fuerte_rancho", 16, 6, 18, 6], ["fuerte_brasero", -18.6, -9, -21, -9], ["fuerte_olla", 14.8, -4, 17, -4],
			["fuerte_pozo", 11.8, -12.4, 10, -14], ["fuerte_archivo", -18.8, 6, -21, 6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("griselda", 4.4, -19.4)
	_vecino("casto", 0.8, 1.2)
	_vecino("leopoldo", 14.4, -4)
	_vecino("ciriaco", -6, 3)
	_vecino("praxedes", -18.4, 6)
	marca("puntal_flojo_1", "puntal_flojo", "torno", "Apretar la rosca del puntal", -27.6, -26.0, "La rosca muerde. Arriba, cincuenta metros más lejos, la mano cierra un dedo.")
	marca("puntal_flojo_2", "puntal_flojo", "torno", "Apretar la rosca del puntal", -11.6, -26.0, "Media vuelta. La viga cruje, después suspira.")
	marca("puntal_flojo_3", "puntal_flojo", "torno", "Apretar la rosca del puntal", 11.6, -26.0, "Una vuelta entera. Algo, del otro lado de la piedra, contesta con otra vuelta.")
	marca("puntal_flojo_4", "puntal_flojo", "torno", "Apretar la rosca del puntal", 27.6, -26.0, "La última. En el patio, el plomo se corre un dedo a la derecha.")
	marca("soltar_puntal_1", "soltar_puntal", "torno", "Soltar el puntal", -20.4, -26.0, "La rosca gira sola, contenta. La mano de bronce se abre y la montaña no se mueve.")
	marca("soltar_puntal_2", "soltar_puntal", "torno", "Soltar el puntal", 4.4, -26.0, "Se afloja el del medio. Del otro lado se oye un golpe seco: ellos también soltaron.")
	marca("soltar_puntal_3", "soltar_puntal", "torno", "Soltar el puntal", 20.4, -26.0, "El último. Nadie respira. La montaña sigue ahí, parada, como estuvo siempre.")
	manada("cf_dianas", ["gallo_diana"], 2, -26, 40, 3.0)
	inscripcion("porton", 7.4, 32.0, "Sobre el portón", "El que llega del valle golpea y espera. Estamos de espaldas, pero oímos. Lo que cuidamos está del otro lado.")
	inscripcion("libro", 6.4, 13.4, "Libro de guardia, primera hoja", "Orden única: que no se venga abajo. Firman ochenta. Cuarenta quedan de este lado. Cuarenta entran por la grieta, a empujar desde adentro. El relevo, en primavera.")
	recurso("mineral", 34.0, -31.0)
	recurso("hierba", -36.0, 34.0)
	cofre("raro", 33.0, 22.0, PI * 0.5, 8.4 - _cota(33.0, 22.0))
	zona_mision("cf_fuerte", "El Contrafuerte", 44.0)

func cf_boca() -> void:
	giro = 0.0
	# La Grieta: por acá entró la Contraguardia hace ciento doce inviernos. Dos lajas caídas una contra la otra y un frío que sale empujando.
	for s: float in [-1.0, 1.0]:
		var laja := kit.block(Vector3(3.0, 15.0, 9.0), "roca_helada", Vector3.ZERO)
		laja.rotation.z = s * 0.4
		_fijo(laja, Vector3(s * 6.6, _cota(s * 6.0, -14.0) - 1.6, -14.0), 0.0, "Laja")
		_fijo(kit.block(Vector3(0.6, 5.4, 0.6), "madera_viga"), Vector3(s * 2.4, _cota(s * 2.4, -9.0) - 0.4, -9.0), 0.0, "Marco")
		risco(s * 13.0, -13.0, s * -0.3, 1.5)
		pon("brasero", s * 4.2, -7.4)
		brillo(s * 4.2, -7.4, 1.6, 1.3, 7.0, Color("9fd8ff"))
	var umbral := maxf(_cota(-2.4, -9.0), _cota(2.4, -9.0)) + 4.7
	_fijo(kit.block(Vector3(6.2, 0.6, 0.7), "madera_viga"), Vector3(0, umbral, -9.0), 0.0, "Dintel")
	for q: Vector2 in [Vector2(10.4, 4.6), Vector2(8.0, 10.0)]:
		_fijo(kit.block(Vector3(q.x, q.y, 0.8), "obsidiana"), Vector3(0, _cota(0, -16.0) - 1.0, -16.0 - q.y * 0.02), 0.0, "Oscuridad")
	for i in 5: # las tablas que pusieron de este lado, y que alguien rompió desde adentro
		var tabla := kit.block(Vector3(4.4, 0.24, 0.16), "madera_tabla")
		tabla.rotation = Vector3(0.0, 0.0, [0.1, -0.16, 0.5, -0.06, 0.12][i])
		_fijo(tabla, Vector3([0.0, 0.2, -1.6, 0.0, -0.1][i], _cota(0, -8.6) + [0.5, 1.1, 1.9, 3.4, 4.0][i], -8.6), 0.0, "Tabla")
	_picas_cf(-8.0, -1.0, 8, PI * 0.5)
	_picas_cf(8.0, -1.0, 8, -PI * 0.5)
	_picas_cf(0.0, 8.0, 7, 0.0, 1.6)
	pon("mesa", -5.4, 6.0, 0.5)
	pon("pieza_estandarte", 4.0, 4.0, PI)
	marca("turno_cumplido_1", "turno_cumplido", "alarma", "Tocar el fin de turno", -5.0, -3.0, "Un golpe. Adentro, en lo hondo, cuarenta pares de botas dejan de moverse.")
	marca("turno_cumplido_2", "turno_cumplido", "alarma", "Tocar el fin de turno", 5.0, -3.0, "Dos golpes. Alguien pregunta la hora con una voz de piedra.")
	marca("turno_cumplido_3", "turno_cumplido", "alarma", "Tocar el fin de turno", 0.0, 12.0, "Tres golpes. Fin de turno. Nadie se anima a salir primero.")
	marca("orden_relevo", "orden_relevo", "mastil", "Leer la orden de relevo", 0.0, -5.6, "'Contraguardia: relevados. Suelten a la cuenta de tres, y vuelvan a casa.' Adentro, cuarenta gargantas cuentan.")
	manada("cf_empujadores", ["empujador_hondo"], 2, 0.0, 1.0, 3.0)
	manada("cf_centinelas_oeste", ["centinela_perdido"], 2, -10.0, 5.0, 3.0)
	manada("cf_centinelas_este", ["centinela_perdido"], 2, 10.0, 5.0, 3.0)
	manada("cf_cerrojos", ["murcielago_cerrojo"], 3, 8.0, -7.0, 3.0)
	inscripcion("tabla", -9.6, -4.4, "Tabla de turnos", "Primer turno: Contraguardia, cuarenta. Segundo turno: a designar. Tercer turno: a designar. La tinta de 'a designar' está repasada muchas veces.")
	recurso("esencia", 12.0, -4.0)
	cofre(premio(2), -12.0, 9.0, 0.9)
	zona_mision("cf_boca", "La Grieta", 17.0)

func cf_cantera() -> void:
	giro = 0.0
	# De acá salió la piedra del fuerte. Los bancales suben al oeste y al norte; en el piso quedó un bloque a medio partir, con las cuñas puestas.
	for k in 3:
		for i in 6:
			_bloque_cf(Vector3(3.2, 1.7 * (k + 1), 3.9), "piedra_partida", -8.0 - k * 3.2 + rng.randf_range(-0.3, 0.3), -9.0 + i * 3.9, rng.randf_range(-0.03, 0.03))
		for i in 5:
			_bloque_cf(Vector3(3.9, 1.7 * (k + 1), 3.2), "piedra_partida", -5.2 + i * 3.9, -8.6 - k * 3.2 + rng.randf_range(-0.3, 0.3), rng.randf_range(-0.03, 0.03))
	for s: float in [-1.0, 1.0]: # el bloque a medio partir
		_bloque_cf(Vector3(2.0, 2.2, 4.0), "piedra_sillar", 1.0 + s * 1.12, 1.0, s * 0.04, 0.2)
	for i in 5:
		var at := _en(1.0, -0.6 + i * 0.8)
		kit.add(root, kit.box(Vector3(0.24, 0.7, 0.34), "bronce"), at.x, at.y, 0.0, 1.7, "Cuna")
	for i in 6: # sillares listos, apilados de a tres
		_bloque_cf(Vector3(1.6, 1.0, 1.0), "piedra_sillar", 9.0 + (i % 2) * 1.8 if i < 4 else 9.9, 8.0 + (i / 2) * 1.1 if i < 4 else 8.5 + (i - 4) * 1.1, 0.0, 0.05 if i < 4 else -0.95)
	pon("malacate", 6.0, -3.0, 0.8)
	pon("carro", 10.0, 2.0, 1.2)
	pon("pico", 3.6, 3.4, 0.6)
	pon("pico", -4.0, 6.0, 2.1)
	pon("escalera_mano", -6.0, 3.0, PI * 0.5)
	pon("herramientas", 6.4, 6.6, -0.6)
	fogata(4.0, 10.0)
	plantas(["roca_helada_c"], 8, 11.0, 16.0, 0.5, 0.9)
	manada("cf_hombros", ["hombro_cantera"], 3, -1.0, 6.0, 5.0)
	manada("cf_andamios", ["andamio_suelto"], 2, 9.0, -1.0, 3.0)
	manada("cf_arietes", ["ariete_escarabajo"], 2, 12.0, 12.0, 3.0)
	inscripcion("tabla", 1.0, 12.4, "Regla de cantero", "Se saca una piedra, se pone una cuña. Se sacan dos, se pide permiso. Se sacan tres y se corre.")
	recurso("mineral", 13.0, -5.0)
	cofre(premio(2), -12.6, 14.6, 0.7)
	zona_mision("cf_cantera", "La Cantera de los Hombros", 17.0)

func cf_potrero() -> void:
	giro = 0.0
	# El potrero de la comida. La olla de Leopoldo se escapó para acá y se trajo a las otras.
	for i in 20:
		if i in [4, 5]: # la tranquera, que nadie cierra desde que se fueron las mulas de verdad
			continue
		var a := TAU * i / 20.0
		pon("cerca", cos(a) * 11.0, sin(a) * 9.0, atan2(-cos(a) * 9.0, -sin(a) * 11.0))
	pon("galpon", -5.0, -13.4, PI)
	pon("heno", -8.0, -12.0, 0.3)
	pon("heno", -1.4, -12.6, 1.1)
	pon("carro", 13.4, 5.0, 1.9)
	for q: Vector2 in [Vector2(-5.0, -3.0), Vector2(5.0, -4.0)]: # bebederos con la tapa de hielo
		_bloque_cf(Vector3(3.0, 0.9, 1.1), "piedra_tallada", q.x, q.y, 0.2, 0.2)
		var at := _en(q.x, q.y)
		kit.add(root, kit.box(Vector3(2.6, 0.06, 0.7), "hielo"), at.x, at.y, 0.2, 0.68, "Agua")
	pon("heno", 3.0, 4.4, 0.8)
	pon("lena", -13.0, 6.0, 0.4)
	fogata(-13.0, 9.0)
	plantas(["pino_nevado_a", "pino_nevado_b", "tocon"], 7, 13.6, 16.0, 0.7, 1.1)
	marca("raiz_sopa_1", "raiz_sopa", "muestra", "Arrancar la raíz de sopa", -7.0, 2.0, "Sale con un tirón y un quejido. Huele a cebolla y a abrigo mojado.")
	marca("raiz_sopa_2", "raiz_sopa", "muestra", "Arrancar la raíz de sopa", 7.4, 1.0, "Ésta estaba abrazada a una piedra. Las separás con respeto.")
	marca("raiz_sopa_3", "raiz_sopa", "muestra", "Arrancar la raíz de sopa", 0.0, -6.0, "Gorda y torcida. Leopoldo va a llorar de alegría.")
	manada("cf_mulas", ["mula_canto"], 3, -3.0, 3.0, 4.0)
	manada("cf_marmitas", ["marmita_brava"], 3, 5.0, -1.0, 4.0)
	inscripcion("tabla", 2.0, 11.4, "Aviso del ranchero", "Si ve una olla caminando, no la corra. Háblele de sal.")
	recurso("hierba", -12.0, -5.0)
	cofre(premio(2), -5.0, -13.0, PI)
	zona_mision("cf_potrero", "El Potrero de las Marmitas", 16.0)

func cf_garita() -> void:
	giro = 0.0
	# La Garita del Plomo Viejo: el primer plomo del fuerte, que sigue marcando el centro de hace un siglo, y una garita que lo mira de reojo.
	var pie := maxf(_cota(6.0, 3.0), maxf(_cota(4.4, 1.4), _cota(7.6, 4.6)))
	for q: Array in [[Vector3(3.4, 4.2, 0.4), 6.0, 1.4], [Vector3(0.4, 4.2, 2.8), 4.5, 3.0], [Vector3(0.4, 4.2, 2.8), 7.5, 3.0]]:
		_fijo(kit.block(q[0], "piedra_sillar"), Vector3(q[1], pie - 1.0, q[2]), 0.0, "Garita")
	_fijo(kit.box(Vector3(3.8, 0.3, 3.6), "piedra_tallada"), Vector3(6.0, pie + 3.0, 2.9), 0.0, "Cornisa")
	_techo_cf(3.8, 4.4, 1.9, Vector3(6.0, pie + 3.2, 2.9), PI * 0.5)
	pon("silla", 6.0, 3.0, PI)
	pon("brasero", 9.6, 5.6)
	brillo(9.6, 5.6, 1.6, 1.8, 9.0, Color("ffb060"))
	var alto := _cota(-5, -4) + 7.2
	for i in 3: # el trípode, con una pata más corta que las otras dos
		var a := TAU * i / 3.0 + 0.5
		var en := Vector2(-5.0 + cos(a) * 3.8, -4.0 + sin(a) * 3.8)
		_viga_cf(Vector3(en.x, _cota(en.x, en.y) - 0.4, en.y), Vector3(-5.0 - cos(a) * 0.35, alto, -4.0 - sin(a) * 0.35), 0.4, "madera_viga", false)
	_plomada_cf(-5.0, _cota(-5, -4) + 0.7, -4.0, 0.55, 3.2)
	ronda(["menhir"], 7, 14.4, 0.8, 0.5)
	pon("caja", 3.0, -5.0, 0.6)
	pon("libros", 3.0, -5.0, 0.2, 1.0, 0.8)
	plantas(["roca_helada_b", "roca_helada_c"], 9, 11.0, 15.5, 0.5, 1.0)
	marca("hoja_parte_1", "hoja_parte", "papeles", "Juntar la hoja del parte", 3.4, 6.4, "'Sin novedad.' Abajo, en letra chica: 'Hoy la montaña empujó primero.'")
	marca("hoja_parte_2", "hoja_parte", "papeles", "Juntar la hoja del parte", -9.0, 3.0, "'Sin novedad.' Alguien dibujó una puerta del lado de adentro.")
	marca("plomada_vieja", "plomada_vieja", "inscripcion", "Leer la marca del plomo viejo", -5.0, 0.6, "Está quieto. La marca es de hace ciento doce años y el plomo sigue encima. Lo que se corrió fue el fuerte.")
	manada("cf_garitas", ["caracol_garita"], 2, 9.0, -6.0, 4.0)
	manada("cf_plomadas", ["plomada_viva"], 2, -9.0, 8.0, 3.0)
	inscripcion("pared", 8.8, 0.4, "Rayado en la garita", "Si el plomo se mueve, avisar. Si no se mueve, avisar también, que ya me está dando miedo.")
	recurso("madera", 12.0, 3.0)
	cofre(premio(2), -11.0, -7.0, 1.0)
	zona_mision("cf_garita", "La Garita del Plomo Viejo", 16.0)

func cf_polvorin() -> void:
	giro = 0.0
	# El Polvorín Mojado: redondo, medio enterrado y con el techo cónico. La pólvora se humedeció hace décadas; los tambores, no.
	var pie := _cota(0, -6)
	var casa := Node3D.new()
	casa.add_child(kit.cylinder(5.4, 5.0, 4.6, "piedra_sillar", Vector3(0, -1.0, 0), 14), true)
	casa.add_child(kit.cylinder(5.5, 5.5, 0.4, "piedra_tallada", Vector3(0, 3.4, 0), 14), true)
	casa.add_child(kit.cylinder(6.0, 0.2, 3.4, "teja", Vector3(0, 3.7, 0), 14), true)
	casa.add_child(kit.cylinder(4.3, 0.16, 2.5, "nieve", Vector3(0, 4.85, 0), 14), true)
	casa.add_child(kit.cylinder(0.3, 0.05, 1.0, "bronce", Vector3(0, 7.0, 0), 14), true)
	for i in 3: # tres cajas cruzadas hacen de cilindro
		var c := kit.solid(Vector3(9.6, 4.6, 5.4), Vector3(0, -1.0, 0))
		c.rotation.y = i * PI / 3.0
		casa.add_child(c, true)
	casa.add_child(kit.box(Vector3(2.0, 3.4, 0.5), "obsidiana", Vector3(0, -0.8, 5.05)), true)
	for s: float in [-1.0, 1.0]:
		casa.add_child(kit.box(Vector3(0.4, 3.6, 0.7), "madera_viga", Vector3(s * 1.2, -0.8, 5.1)), true)
	casa.add_child(kit.box(Vector3(3.0, 0.4, 0.8), "madera_viga", Vector3(0, 2.7, 5.1)), true)
	_fijo(casa, Vector3(0, pie, -6.0), 0.0, "Polvorin")
	ventisquero(-6.4, -8.0, 1.2, 9.0, 1.8)
	ventisquero(6.4, -8.4, -1.2, 9.0, 1.6)
	ventisquero(0.0, -12.6, 0.0, 10.0, 2.0)
	for i in 6: # barriles al sol, a ver si se secan
		pon("barril", -9.0 + (i % 3) * 1.1, 1.0 + (i / 3) * 1.2, i)
	for i in 4:
		pon("barril", 6.0 + i * 1.3, 2.0 + (i % 2) * 0.8, i * 2.0)
	_alero_cf(-8.0, 1.6, 3.6, 5.0)
	pon("carro", 8.0, 8.0, 2.6)
	pon("costal", 9.0, 6.0, 1.0)
	marca("hoja_parte_3", "hoja_parte", "papeles", "Juntar la hoja del parte", 2.8, 1.4, "'Sin novedad.' El que firma escribió su nombre dos veces, para no olvidárselo.")
	marca("hoja_parte_4", "hoja_parte", "papeles", "Juntar la hoja del parte", -4.0, 9.0, "'Sin novedad. Se oye a los de adentro cantar el santo y seña. Nadie contesta.'")
	marca("raiz_sopa_4", "raiz_sopa", "muestra", "Arrancar la raíz de sopa", 11.0, -1.0, "Creció con gusto a pólvora. Para la sopa del domingo.")
	marca("raiz_sopa_5", "raiz_sopa", "muestra", "Arrancar la raíz de sopa", -12.0, -2.0, "Se resiste. Ganás vos, por poco.")
	marca("raiz_sopa_6", "raiz_sopa", "muestra", "Arrancar la raíz de sopa", 3.0, 12.0, "Chiquita, pero con carácter.")
	manada("cf_tambores", ["tambor_ordenes"], 2, -1.0, 5.0, 4.0)
	manada("cf_quirquinchos", ["quirquincho_canon"], 2, 10.0, 11.0, 3.0)
	inscripcion("tabla", 4.4, -0.2, "Cartel del polvorín", "Prohibido fumar. Prohibido estornudar. Prohibido tocar el tambor, que contestan.")
	recurso("mineral", -13.0, 6.0)
	cofre(premio(2), 9.0, -6.0, -1.2)
	zona_mision("cf_polvorin", "El Polvorín Mojado", 16.0)

func cf_cuna() -> void:
	giro = 0.0
	# La Cuña Madre: la primera que clavaron, antes de que hubiera fuerte. Partió la roca en dos y ahí sigue, haciendo fuerza.
	for s: float in [-1.0, 1.0]:
		var media := Node3D.new()
		media.add_child(kit.boulder(Vector3(7.0, 9.0, 9.0), "roca_helada", 3 + int(s), Vector3(0, 2.4, 0)), true)
		media.add_child(kit.solid(Vector3(4.6, 6.0, 6.4), Vector3(0, -0.6, 0)), true)
		media.add_child(kit.boulder(Vector3(4.4, 1.6, 5.4), "nieve", 7, Vector3(0, 6.3, 0)), true)
		_fijo(media, Vector3(s * 4.0, _cota(s * 4.0, -4.0), -4.0), s * 0.2, "RocaPartida")
	var cuna := Node3D.new()
	var hoja := kit.gable(4.4, 3.4, 9.0, "bronce")
	hoja.rotation = Vector3(PI, PI * 0.5, 0) # el filo para abajo, a lo largo de la rajadura
	cuna.add_child(hoja, true)
	cuna.add_child(kit.block(Vector3(3.9, 1.0, 4.9), "bronce", Vector3(0, -0.1, 0)), true)
	cuna.add_child(kit.box(Vector3(4.1, 0.3, 5.1), "oro", Vector3(0, 0.2, 0)), true)
	cuna.add_child(kit.solid(Vector3(3.0, 7.0, 2.6), Vector3(0, -7.0, 0)), true)
	_fijo(cuna, Vector3(0, _cota(0, -4) + 9.4, -4.0), 0.0, "CunaMadre").rotation.z = 0.09
	for q: Vector2 in [Vector2(-8, 5), Vector2(0, 8), Vector2(8, 5)]: # los pedestales de los mariscales, vacíos
		_bloque_cf(Vector3(2.0, 1.3, 2.0), "piedra_tallada", q.x, q.y, 0.0, 0.2)
		_bloque_cf(Vector3(2.4, 0.4, 2.4), "marmol_aguja", q.x, q.y, 0.0, 0.1)
	for s: float in [-1.0, 1.0]: # los mazos con que la clavaron
		var at := _en(s * 9.6, -1.0)
		var mazo := Node3D.new()
		mazo.add_child(kit.cylinder(0.12, 0.12, 3.4, "madera_viga", Vector3.ZERO, 8), true)
		mazo.add_child(kit.block(Vector3(1.6, 0.9, 0.9), "hierro", Vector3(0, -0.2, 0)), true)
		kit.add(root, mazo, at.x, at.y, s * 0.7, 0.1, "Mazo")
	manada("cf_mariscales", ["mariscal_pedestal"], 2, 3.0, 5.0, 4.0)
	manada("cf_arcos", ["arco_andante"], 2, -8.0, 0.0, 4.0)
	brillo(0, 1.0, 2.0, 1.4, 11.0, Color("ffcf8a"))
	inscripcion("tabla", 3.4, 2.6, "Placa de la Cuña Madre", "Clavada por ochenta brazos el primer día. Antes de clavarla nadie probó si hacía falta. Consta para el que venga.")
	recurso("mineral", -11.0, 8.0)
	cofre(premio(2), 6.0, 11.0, 2.8)
	zona_mision("cf_cuna", "La Cuña Madre", 16.0)

func cf_caido() -> void:
	giro = 0.0
	# El Puntal Caído: el sexto. Se quebró hace cuarenta años, no pasó nada, y nadie quiso anotarlo.
	_viga_cf(Vector3(-15.0, _cota(-15, -9) + 1.0, -9.0), Vector3(-1.6, _cota(-1.6, -1.0) + 0.9, -1.0), 2.2)
	_viga_cf(Vector3(1.6, _cota(1.6, 2.0) + 0.9, 2.0), Vector3(15.4, _cota(15.4, 10.0) + 1.0, 10.0), 2.2)
	for i in 6: # astillas de la quebradura
		var en := Vector3(rng.randf_range(-1.0, 1.0), 0, rng.randf_range(-0.6, 1.6))
		en.y = _cota(en.x, en.z) + rng.randf_range(0.0, 0.5)
		_viga_cf(en, en + Vector3(rng.randf_range(-1.6, 1.6), rng.randf_range(0.5, 1.5), rng.randf_range(-1.2, 1.2)), 0.3, "madera_tabla", false)
	_mano_cf(Vector3(-14.0, _cota(-14, -13) + 0.2, -13.4), Vector3(0.1, 1.0, 0.1), 0.42, 0.9) # quedó con la palma para arriba, como pidiendo
	_bloque_cf(Vector3(4.0, 1.8, 4.4), "piedra_partida", 13.6, 14.0, 0.5, 0.8)
	pon("escombros", 4.0, -3.0, 0.4)
	pon("escombros", -4.0, 4.0, 2.0)
	pon("carro", -9.0, 7.0, 0.8)
	pon("escalera_mano", 7.0, 3.6, 2.6)
	pon("tienda_lona", 8.0, -9.0, -0.6)
	fogata(5.0, -7.0)
	plantas(["pino_nevado_a", "roca_helada_c", "tocon"], 9, 13.0, 17.0, 0.6, 1.1)
	manada("cf_ballestas", ["ballesta_zancuda"], 2, 9.0, -2.0, 4.0)
	manada("cf_gatos", ["gato_tornillo"], 3, -6.0, 6.0, 4.0)
	manada("cf_gargolas", ["gargola_desague"], 3, -9.0, -3.0, 3.0)
	inscripcion("tabla", 2.4, -5.0, "Papel clavado en la viga", "Se cayó el sexto puntal. La montaña no se cayó. No sé a quién se le avisa una cosa así. Mejor a nadie.")
	recurso("madera", 0.0, 9.0)
	cofre("raro", -14.0, -3.6, 0.8)
	zona_mision("cf_caido", "El Puntal Caído", 18.0)

func cf_botas() -> void:
	giro = 0.0
	# El Botinero: las botas de los que entraron, en formación. Cada tanto dan un paso al norte y nadie las ve darlo.
	for fila in 4:
		for i in 6:
			if (fila * 6 + i) % 5 == 3: # los huecos son las que se fueron
				continue
			var par := Node3D.new()
			par.add_child(_bota_cf(Vector3(-0.16, 0, 0)), true)
			par.add_child(_bota_cf(Vector3(0.16, 0, -0.16 if i % 2 == 0 else 0.0)), true)
			var at := _en(-5.0 + i * 2.0, -5.0 + fila * 2.2)
			kit.add(root, par, at.x, at.y, rng.randf_range(-0.12, 0.12), 0.0, "Botas")
	for s: float in [-1.0, 1.0]: # las perchas del botinero
		for i in 2:
			poste_callado(s * 9.0, -4.0 + i * 5.0, 2.6)
		var alto := maxf(_cota(s * 9.0, -4.0), _cota(s * 9.0, 1.0)) + 2.3
		_viga_cf(Vector3(s * 9.0, alto, -4.6), Vector3(s * 9.0, alto, 1.6), 0.16, "madera_viga", false)
		for i in 4:
			var colgada := Node3D.new()
			colgada.add_child(_bota_cf(Vector3(0, -0.9, 0)), true)
			colgada.add_child(kit.box(Vector3(0.03, 0.5, 0.03), "cuero", Vector3(0, -0.4, 0.08)), true)
			_fijo(colgada, Vector3(s * 9.0, alto, -3.4 + i * 1.3), s * 0.4 * i, "BotaColgada")
	pon("banco_carpintero", 5.0, 8.0, 0.2)
	pon("barril", 6.8, 8.6)
	fogata(1.0, 8.4)
	pon("pieza_estandarte", 0.0, -9.0, 0.0)
	pon("pieza_estandarte", -6.0, -9.6, 0.2)
	plantas(["roca_helada_c", "tocon"], 7, 11.0, 14.5, 0.5, 0.9)
	var n := 0
	for q: Array in [[-7.0, 4.0, "Número treinta y nueve. Adentro hay un papel: 'para la vuelta'."], [-2.0, 6.0, "Está tibia. Preferís no pensar por qué."],
			[4.0, 4.6, "La suela está gastada del lado del talón: el que la usaba empujaba para atrás."], [7.0, -7.0, "Alguien la lustró esta mañana."],
			[-4.0, -7.6, "Tiene los cordones atados con doble nudo, como los ata una madre."], [2.4, -8.0, "Intenta dar un paso. La agarrás a tiempo."],
			[11.0, 4.0, "La última. Del número de Ciriaco, justo."]]:
		n += 1
		marca("bota_suelta_%d" % n, "bota_suelta", "carga", "Juntar la bota", q[0], q[1], q[2])
	marca("hoja_parte_5", "hoja_parte", "papeles", "Juntar la hoja del parte", -11.0, 7.0, "'Sin novedad. Entramos descalzos para no hacer ruido. Que alguien nos cuide las botas.'")
	manada("cf_botas_oeste", ["botas_huerfanas"], 3, -6.0, 0.0, 4.0)
	manada("cf_botas_este", ["botas_huerfanas"], 3, 6.0, 0.0, 4.0)
	manada("cf_jirones", ["estandarte_jirones"], 2, 0.0, -11.0, 3.0)
	inscripcion("tabla", -3.0, 10.4, "Cartel del botinero", "Contraguardia: dejar acá las botas, con nombre. Se devuelven a la salida. Cuarenta pares recibidos. Pares devueltos, ninguno.")
	recurso("hierba", 12.0, -3.0)
	cofre(premio(2), -11.4, -5.0, 1.3)
	zona_mision("cf_botas", "El Botinero", 15.0)


# --- El Castillo sin Blasón (Valle de Ceniza): fortaleza con planta de escudo, a la que le picaron el campo ---

func _pintar_bl(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = BLASON._material(color, BLASON.LUCES, BLASON.PINTURAS, "blason_")
	return mi

## Escudo de piedra de `w` metros de ancho, con el campo vacío. El origen queda donde empieza la punta. `tajos`: golpes de cincel.
func _escudo_bl(w: float, campo := "marmol_aguja", tajos := 0) -> Node3D:
	var e := Node3D.new()
	for capa: Array in [[1.0, 0.09, "piedra_tallada"], [0.8, 0.115, campo]]:
		var ancho: float = w * capa[0]
		e.add_child(kit.box(Vector3(ancho, w * (0.55 if capa[0] == 1.0 else 0.45), w * capa[1]), capa[2]), true)
		var punta := kit.gable(w * capa[1], ancho, ancho * 0.6, capa[2])
		punta.rotation = Vector3(PI, PI * 0.5, 0)
		e.add_child(punta, true)
	for i in tajos:
		var tajo := kit.box(Vector3(w * 0.05, w * 0.26, w * 0.13), "piedra_partida", Vector3(w * (0.3 * sin(i * 2.4)), w * (0.02 + 0.2 * cos(i * 1.7)), 0))
		tajo.rotation.z = i * 1.9
		e.add_child(tajo, true)
	e.add_child(kit.solid(Vector3(w * 0.8, w, w * 0.12), Vector3(0, -w * 0.45, 0)), true)
	return e

## Torre redonda con techo cónico; la coronación queda a la altura `techo`. Solo para lugares con giro 0.
func _torre_bl(dx: float, dz: float, r: float, techo: float) -> void:
	var base := _cota(dx, dz)
	for s: Vector2 in [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r)]:
		base = minf(base, _cota(dx + s.x, dz + s.y))
	base -= 0.8
	var alto := techo - base
	var t := Node3D.new()
	t.add_child(kit.cylinder(r * 1.06, r, alto, "piedra_sillar", Vector3.ZERO, 14), true)
	t.add_child(kit.cylinder(r * 1.24, r * 1.12, 2.6, "piedra_partida", Vector3.ZERO, 14), true)
	t.add_child(kit.cylinder(r * 1.1, r * 1.1, 0.4, "piedra_tallada", Vector3(0, alto * 0.62, 0), 14), true)
	t.add_child(kit.cylinder(r * 1.05, r * 1.26, 0.7, "piedra_tallada", Vector3(0, alto - 0.7, 0), 14), true)
	t.add_child(kit.cylinder(r * 1.4, 0.05, r * 1.7, "teja", Vector3(0, alto, 0), 14), true)
	t.add_child(kit.cylinder(0.14, 0.02, 1.2, "oro", Vector3(0, alto + r * 1.7 - 0.2, 0), 8), true)
	for i in 4:
		var giro_ := i * PI * 0.5 + 0.4
		t.add_child(kit.box(Vector3(0.28, 1.3, 0.3), "obsidiana", Vector3(sin(giro_) * r, alto - 3.0, cos(giro_) * r)), true)
		t.get_child(-1).rotation.y = giro_
	for i in 2: # dos cajas cruzadas alcanzan para lo redondo
		var tapa := kit.solid(Vector3(r * 1.8, alto, r * 1.8))
		tapa.rotation.y = i * PI * 0.25
		t.add_child(tapa, true)
	_fijo(t, Vector3(dx, base, dz), 0.0, "Torre")

## Casa sobre su solar de piedra, `alza` metros más arriba que el suelo del centro, con dos escalones al frente.
func _solar_bl(modelo: String, dx: float, dz: float, rumbo: float, alza: float) -> void:
	_bloque_cf(Vector3(11.0, 1.8 + alza, 9.4), "piedra_partida", dx, dz, rumbo, 1.8)
	pon(modelo, dx, dz, rumbo, 1.0, alza)
	for i in 2:
		var lejos := 5.05 + i * 0.7
		var alto := _cota(dx, dz) + alza * (2 - i) / 3.0
		_fijo(kit.block(Vector3(6.0, 2.0, 0.7), "piedra_tallada"), Vector3(dx - sin(rumbo) * lejos, alto - 2.0, dz - cos(rumbo) * lejos), rumbo, "Escalon")

func bl_castillo() -> void:
	giro = 0.0
	# Visto desde arriba, el castillo entero es un escudo: jefe recto al norte y punta al sur. El portón mira al este, a las casas de afuera.
	_sin_pasto(0, 4, 32.0)
	_sin_pasto(37, 0, 9.0)
	var a := Vector2(-28, -24)
	var b := Vector2(28, -24)
	var vuelta := [Vector2(28, 6), Vector2(21, 23), Vector2(0, 37), Vector2(-21, 23), Vector2(-28, 6)]
	_pared_cf(a, b, 6.4)
	_pared_cf(b, vuelta[0], 6.4, [[15.0, 5.0, 4.4]])
	_pared_cf(a, vuelta[4], 6.4, [[15.0, 2.6, 3.0]])
	_almenas_cf(a, b, 6.4)
	_almenas_cf(b, Vector2(28, -14.4), 6.4)
	_almenas_cf(Vector2(28, -3.6), vuelta[0], 6.4)
	_almenas_cf(a, vuelta[4], 6.4)
	for i in 4:
		_pared_cf(vuelta[i], vuelta[i + 1], 6.4)
		_almenas_cf(vuelta[i], vuelta[i + 1], 6.4)
	for q: Array in [[-28, -24, 4.0, 10.0], [28, -24, 4.0, 10.0], [21, 23, 3.4, 8.6], [-21, 23, 3.4, 8.6], [0, 38, 4.4, 12.0], [29.5, -14.8, 2.2, 10.4], [29.5, -3.2, 2.2, 10.4]]:
		_torre_bl(q[0], q[1], q[2], q[3])
	for s: float in [-1.0, 1.0]:
		_fijo(kit.block(Vector3(2.4, 11.0, 2.4), "piedra_sillar"), Vector3(s * 28.0, -2.6, 6.0), 0.0, "Pilar")
		_fijo(kit.box(Vector3(2.9, 0.5, 2.9), "piedra_tallada"), Vector3(s * 28.0, 8.2, 6.0), 0.0, "Capitel")
	# La cámara del portón, con el primer escudo borrado.
	_fijo(kit.block(Vector3(3.0, 3.2, 8.4), "piedra_sillar"), Vector3(28.0, 6.4, -9.0), 0.0, "Camara")
	_techo_cf(9.2, 4.2, 2.4, Vector3(28.0, 9.6, -9.0), PI * 0.5)
	_fijo(_escudo_bl(3.2, "marmol_aguja", 7), Vector3(29.6, 7.9, -9.0), PI * 0.5, "EscudoPicado")
	for q: Array in [[-12, 4.6, -24.8, 0.0], [12, 4.6, -24.8, 0.0], [-28.8, 4.6, -17, PI * 0.5], [-28.8, 4.6, 0, PI * 0.5], [28.8, 4.6, 1.6, PI * 0.5]]:
		_fijo(_escudo_bl(2.2, "marmol_aguja", 5), Vector3(q[0], q[1], q[2]), q[3], "EscudoPicado")
	# El adarve del jefe y la rampa que sube.
	for i in 4:
		_fijo(kit.block(Vector3(12.0, 0.5, 2.4), "losa"), Vector3(-18.0 + i * 12.0, 5.5, -22.1), 0.0, "Adarve")
		_fijo(kit.block(Vector3(0.9, 8.5, 0.9), "piedra_sillar"), Vector3(-18.0 + i * 12.0, -3.0, -21.4), 0.0, "Pilar")
	var pie := _cota(6.0, -19.4)
	_rampa_cf(Vector3(6.0, pie, -19.4), 16.0, 6.0 - pie, PI * 0.5, 2.6)
	_fijo(kit.block(Vector3(3.0, 9.4, 3.0), "piedra_partida"), Vector3(23.5, -3.4, -19.4), 0.0, "Descanso")
	# La torre del homenaje: la sala abajo y, arriba, el escudo más grande del valle, liso.
	_pared_cf(Vector2(-7.5, -1.5), Vector2(7.5, -1.5), 6.0, [[7.5, 3.0, 3.4]], false)
	_pared_cf(Vector2(-7.5, -14.5), Vector2(7.5, -14.5), 6.0, [], false)
	for s: float in [-1.0, 1.0]:
		_pared_cf(Vector2(s * 6.8, -2.2), Vector2(s * 6.8, -13.8), 6.0, [], false)
	_fijo(kit.block(Vector3(15.6, 8.0, 15.0), "piedra_sillar"), Vector3(0, 6.0, -8.0), 0.0, "Homenaje")
	for q: Array in [[Vector3(16.2, 0.4, 15.6), 5.8], [Vector3(16.6, 0.5, 16.0), 14.0]]:
		_fijo(kit.box(q[0], "piedra_tallada"), Vector3(0, q[1], -8.0), 0.0, "Cornisa")
	for i in 3: # ventanas pasantes al este y al oeste
		_fijo(kit.box(Vector3(15.8, 2.6, 1.1), "piedra_tallada"), Vector3(0, 9.0, -12.0 + i * 4.0), 0.0, "Marco")
		_fijo(kit.box(Vector3(15.9, 2.1, 0.6), "obsidiana"), Vector3(0, 9.25, -12.0 + i * 4.0), 0.0, "Ventana")
	_almenas_cf(Vector2(-6.4, -0.6), Vector2(6.4, -0.6), 14.5)
	_almenas_cf(Vector2(-6.4, -15.4), Vector2(6.4, -15.4), 14.5)
	for s: float in [-1.0, 1.0]:
		_almenas_cf(Vector2(s * 7.8, -14.2), Vector2(s * 7.8, -1.8), 14.5)
		for t: float in [-15.4, -0.6]: # garitas voladas en las cuatro esquinas
			var garita := Node3D.new()
			garita.add_child(kit.cylinder(0.3, 1.5, 1.8, "piedra_tallada", Vector3(0, 9.4, 0), 14), true)
			garita.add_child(kit.cylinder(1.45, 1.45, 5.8, "piedra_sillar", Vector3(0, 11.2, 0), 14), true)
			garita.add_child(kit.cylinder(2.0, 0.05, 3.0, "teja", Vector3(0, 17.0, 0), 14), true)
			garita.add_child(kit.cylinder(0.1, 0.02, 0.9, "oro", Vector3(0, 19.8, 0), 8), true)
			garita.add_child(kit.solid(Vector3(2.4, 8.0, 2.4), Vector3(0, 9.6, 0)), true)
			_fijo(garita, Vector3(s * 7.8, 0, t), 0.0, "Garita")
	_techo_cf(12.6, 11.4, 5.4, Vector3(0, 14.5, -8.0))
	_fijo(_escudo_bl(6.0, "marmol_aguja", 11), Vector3(0, 10.2, -0.4), 0.0, "EscudoPicado")
	_fijo(_escudo_bl(4.4, "marmol_aguja", 9), Vector3(0, 10.4, -15.6), 0.0, "EscudoPicado")
	var bandera := Node3D.new() # blanca, porque no hay nada que ponerle
	bandera.add_child(kit.cylinder(0.12, 0.07, 6.0, "madera_viga", Vector3.ZERO, 8), true)
	bandera.add_child(_tenir_bn(kit.box(Vector3(3.2, 1.7, 0.05), "tela", Vector3(1.65, 4.1, 0)), "sabana"), true)
	_fijo(bandera, Vector3(0, 19.4, -8.0), 0.3, "Bandera")
	# La sala.
	for i in 12:
		_bloque_cf(Vector3(3.9, 0.4, 2.8), "losa_rota", -4.0 + (i % 3) * 4.0, -12.4 + int(i / 3.0) * 2.95, 0.0, 0.34)
	_bloque_cf(Vector3(5.0, 0.9, 2.6), "piedra_tallada", 0, -12.4, 0.0, 0.6)
	pon("trono", 0, -12.6, PI, 0.9, 0.3)
	_fijo(_escudo_bl(1.7, "marmol_aguja", 5), Vector3(0, 4.75, -13.8), 0.0, "EscudoPicado")
	for s: float in [-1.0, 1.0]:
		for i in 2:
			pon("mesa", s * 4.6, -9.0 + i * 1.9, PI * 0.5)
			_fijo(_tenir_bn(kit.box(Vector3(0.08, 3.0, 1.5), "tela"), "sabana"), Vector3(s * 6.02, 2.4, -10.6 + i * 5.2), 0.0, "Tapiz")
		pon("candelabro", s * 3.4, -11.4)
		brillo(s * 3.4, -11.4, 2.0, 1.4, 9.0, Color("ffc890"))
		pon("silla", s * 3.3, -7.6, s * PI * 0.5)
		pon("brasero", s * 3.0, 1.4)
		brillo(s * 3.0, 1.4, 1.6, 1.7, 10.0, Color("ffb060"))
	# El patio tiene marcado en el suelo un escudo vacío: ahí se probaban los campos antes de pintarlos.
	var borde := [Vector2(-7, 7), Vector2(7, 7), Vector2(7, 14), Vector2(5, 19), Vector2(0, 24), Vector2(-5, 19), Vector2(-7, 14)]
	for i in borde.size():
		var desde: Vector2 = borde[i]
		var tramo: Vector2 = borde[(i + 1) % borde.size()] - desde
		var partes := ceili(tramo.length() / 1.4)
		for k in partes:
			var en: Vector2 = desde + tramo * ((k + 0.5) / partes)
			_armazon_ao(kit.box(Vector3(tramo.length() / partes + 0.05, 0.42, 0.34), "marmol_aguja"), en.x, en.y, -tramo.angle(), -0.3)
	for q: Array in [[1, "rojo", "gules", -3.4, 10.0, "La roja va primera. Al apoyarla, la línea del borde se entibia."],
			[2, "azul", "azur", 3.4, 10.0, "La azul. El suelo suena hueco, como una copa."], [3, "verde", "sinople", -3.0, 15.0, "La verde. Entre dos losas asoma un brote que no estaba."],
			[4, "púrpura", "purpura", 3.0, 15.0, "La púrpura. En las cuadras, todos los caballos levantan la cabeza."], [5, "plateada", "plata", 0.0, 19.4, "La plateada, en la punta. El escudo del suelo queda esperando."]]:
		_armazon_ao(_pintar_bl(kit.cylinder(0.75, 0.6, 0.5, "marmol_aguja", Vector3.ZERO, 14), q[2]), q[3], q[4], 0.0, -0.2)
		marca("piedra_color_%d" % q[0], "piedra_color", "muestra", "Asentar la piedra %s" % q[1], q[3], q[4] + 0.9, q[5])
	# Cuadras de Nuño al oeste; al este, las pinturas de Jimena y el banco de Gertrudis.
	_solar_bl("establo", -20.5, 2.0, -PI * 0.5, 0.6)
	pon("heno", -15.0, 6.6, 0.4)
	pon("heno", -15.4, -4.0, 1.2)
	pon("rueda", -16.0, -6.4, 0.7)
	pon("pozo", -13.0, 11.0)
	_alero_cf(21.0, 1.0, 4.0, 7.0)
	pon("mesa", 21.6, -0.8, PI * 0.5)
	pon("mesa", 21.6, 1.0, PI * 0.5)
	pon("estante", 22.6, 3.4, -PI * 0.5)
	for q: Array in [["gules", -1.4], ["azur", -0.5], ["sinople", 0.4], ["purpura", 1.3]]: # los cuencos de color
		_fijo(_pintar_bl(kit.cylinder(0.14, 0.2, 0.18, "marmol_aguja", Vector3.ZERO, 14), q[0]), Vector3(21.5, _cota(21.5, q[1]) + 1.1, q[1]), 0.0, "Cuenco")
	_alero_cf(16.6, 14.0, 4.6, 4.6)
	pon("banco_carpintero", 17.4, 14.0, PI * 0.5)
	pon("yunque", 15.4, 15.4, 0.5)
	pon("escombros", 19.4, 17.0, 0.8)
	for i in 3:
		_armazon_ao(_escudo_bl(1.2, "marmol_aguja", 3), 13.6 + i * 1.5, 17.6, 0.2 * i, 0.72)
	fogata(0, 28.4)
	for q: Array in [[-2.2, 28.0, PI * 0.5], [2.2, 28.0, -PI * 0.5], [0.2, 30.8, 0.0]]:
		pon("silla", q[0], q[1], q[2])
	pon("lena", -4.6, 30.0, 0.5)
	pon("olla", 1.0, 26.6)
	pon("barril", 8.6, 25.6)
	pon("caja", 9.8, 24.6, 0.6)
	pon("costal", -8.4, 25.2, 1.0)
	# Las pocas casas de afuera, al amparo del portón.
	_solar_bl("casa_c", 39.5, -17.5, 2.65, 0.6)
	_solar_bl("casa_b", 41.0, 1.5, 0.69, 0.28)
	_solar_bl("casa_a", 31.5, 29.5, -0.1, 0.65)
	pon("carro", 33.2, 9.5, 1.2)
	for q: Vector2 in [Vector2(34.8, -6.3), Vector2(24.0, -5.0), Vector2(10.0, 4.0), Vector2(-10.0, 4.0), Vector2(-24.4, -12.6), Vector2(9.6, 20.0), Vector2(-9.6, 20.0)]:
		farol(q.x, q.y)
	plantas(["pasto_a", "pasto_b", "flor_a", "helecho"], 16, 41.0, 45.0, 0.8, 1.2)
	for q: Array in [["blason_trono", 1.9, -10.2, 0, 0], ["blason_mesa", -2.4, -5.4, -4.6, -8], ["blason_campo", 0, 5.4, 0, 14], ["blason_rey", -4.6, 2.6, 0, -8],
			["blason_fogon", -3.0, 26.4, 0, 28.4], ["blason_cuadra", -13.4, 1.0, -20, 1], ["blason_pozo", -11.0, 10.0, -13, 11], ["blason_pinturas", 19.2, 0.4, 22, 0.4],
			["blason_banco", 15.4, 13.0, 17.4, 14], ["blason_porton", 24.0, -9.0, 32, -9], ["blason_heno", -14.0, -2.6, -15.4, -4]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("urraca", 1.9, -10.2)
	_vecino("fadrique", -4.6, 2.6)
	_vecino("gertrudis", 15.4, 13.0)
	_vecino("nuno", -13.4, 1.0)
	_vecino("jimena", 19.2, 0.4)
	marca("escudo_picado_1", "escudo_picado", "fisura", "Palpar el escudo del portón", 32.6, -11.4, "Los golpes van todos de izquierda a derecha. El que picó lloraba, o tenía apuro.")
	marca("escudo_picado_2", "escudo_picado", "fisura", "Palpar el escudo del muro norte", 12.0, -26.6, "Bajo el polvo queda un hueco con forma de garra. Está tibio.")
	marca("escudo_picado_3", "escudo_picado", "fisura", "Palpar el escudo del muro oeste", -30.8, -17.0, "Alguien dejó sin picar una sola uña de león. Es preciosa.")
	marca("escudo_picado_4", "escudo_picado", "fisura", "Palpar el escudo de la sala", 3.0, -12.6, "Éste lo picaron despacio, de noche, con la vela apoyada en el trono.")
	inscripcion("porton", 32.4, -6.6, "Placa del portón", "Aquí hubo un escudo. Por orden de la condesa ya no lo hay. Se ruega no preguntar.")
	inscripcion("regla", -6.2, 1.2, "Regla del rey de armas", "Los colores se nombran siempre en el mismo orden: rojo, azul, verde, púrpura y plata. Donde no hay color, es campo libre: ahí se puede pisar.")
	manada("bl_leones", ["leon_rampante"], 3, -36, -25, 3.0)
	recurso("hierba", -38.0, 14.0)
	recurso("madera", 20.0, 36.0)
	cofre("raro", -21.0, -22.1, PI, 6.0 - _cota(-21.0, -22.1))
	zona_mision("bl_castillo", "El Castillo sin Blasón", 46.0)

func bl_liza() -> void:
	giro = 0.35
	# La liza de justas. Desde que no hay colores nadie sabe contra quién justa, y los animales siguen corriendo la barrera.
	_sin_pasto(0, 0, 12.0)
	for i in 11:
		var tramo := Node3D.new()
		tramo.add_child(kit.block(Vector3(0.22, 2.1, 0.22), "madera_viga", Vector3(-1.0, -0.5, 0)), true)
		for h: float in [0.35, 0.95]:
			tramo.add_child(kit.block(Vector3(2.06, 0.46, 0.1), "madera_tabla", Vector3(0, h, 0)), true)
		tramo.add_child(_tenir_bn(kit.box(Vector3(1.96, 0.8, 0.16), "tela", Vector3(0, 0.62, 0)), "sabana"), true)
		if i == 10:
			tramo.add_child(kit.block(Vector3(0.22, 2.1, 0.22), "madera_viga", Vector3(1.0, -0.5, 0)), true)
		_armazon_ao(tramo, -10.0 + i * 2.0, 0)
	# La tribuna, con tres gradas y un toldo que perdió las listas.
	var tribuna := Node3D.new()
	for i in 3:
		tribuna.add_child(kit.block(Vector3(10.0, 1.4 + i * 0.42, 1.3), "madera_tabla", Vector3(0, -1.0, i * 1.3)), true)
	for s: float in [-1.0, 1.0]:
		tribuna.add_child(kit.block(Vector3(0.24, 4.6, 0.24), "madera_viga", Vector3(s * 5.2, -1.0, -0.5)), true)
		tribuna.add_child(kit.block(Vector3(0.24, 4.6, 0.24), "madera_viga", Vector3(s * 5.2, -1.0, 3.2)), true)
	tribuna.add_child(kit.box(Vector3(10.8, 0.2, 0.2), "madera_viga", Vector3(0, 3.5, -0.5)), true)
	tribuna.add_child(kit.box(Vector3(10.8, 0.2, 0.2), "madera_viga", Vector3(0, 3.5, 3.2)), true)
	tribuna.add_child(_tenir_bn(kit.gable(11.2, 5.0, 1.3, "tela", Vector3(0, 3.68, 1.35)), "sabana"), true)
	for i in 5: # el faldón de la tribuna, un escudo por casa, todos lisos
		var chico := _escudo_bl(0.9)
		chico.position = Vector3(-4.0 + i * 2.0, 3.2, -0.62)
		tribuna.add_child(chico, true)
	_armazon_ao(tribuna, 0, 8.4)
	# El estafermo: gira si le pegan al escudo y devuelve el golpe con la bolsa.
	var estafermo := Node3D.new()
	estafermo.add_child(kit.cylinder(0.2, 0.16, 3.0, "madera_viga", Vector3(0, -0.6, 0), 8), true)
	estafermo.add_child(kit.solid(Vector3(0.4, 2.4, 0.4)), true)
	estafermo.add_child(kit.box(Vector3(3.4, 0.2, 0.2), "madera_viga", Vector3(0, 2.0, 0)), true)
	var blanco := _escudo_bl(1.1, "marmol_aguja", 4)
	blanco.position = Vector3(-1.5, 1.8, -0.15)
	estafermo.add_child(blanco, true)
	estafermo.add_child(kit.cylinder(0.03, 0.03, 0.7, "hierro", Vector3(1.55, 1.34, 0), 8), true)
	estafermo.add_child(_tenir_bn(kit.cylinder(0.3, 0.16, 0.7, "tela", Vector3(1.55, 0.7, 0), 14), "arpillera"), true)
	_armazon_ao(estafermo, 2.0, -6.4, 0.5)
	pon("tienda_lona", -10.6, -9.0, 0.7)
	pon("tienda_lona", 10.8, -9.6, -0.8)
	# El lancero.
	var lancero := Node3D.new()
	for s: float in [-1.0, 1.0]:
		lancero.add_child(kit.block(Vector3(0.2, 1.7, 0.2), "madera_viga", Vector3(s * 1.5, -0.5, 0)), true)
	lancero.add_child(kit.box(Vector3(3.2, 0.16, 0.24), "madera_viga", Vector3(0, 1.0, 0)), true)
	_armazon_ao(lancero, -4.6, -10.4)
	for i in 5:
		pon("lanza", -5.8 + i * 0.6, -10.3, 0.0, 1.0, 0.68)
	pon("heno", 13.0, 3.0, 0.9)
	pon("costal", 7.4, 9.0, 0.3)
	for s: float in [-1.0, 1.0]:
		farol(s * 6.6, 6.4)
		_tendal_bn(s * 12.6, 8.4, 1, 0.4 * s, ["sabana"], 3.0)
	marca("huella_justa_1", "huella_justa", "huella", "Mirar la huella de casco", -8.0, 1.6, "Herradura de yegua. La media vuelta la dio sola, sin jinete que se la pidiera.")
	marca("huella_justa_2", "huella_justa", "huella", "Mirar la huella de casco", 3.0, -2.0, "Al lado hay una pisada de dos dedos, enorme. Iban a la par.")
	marca("huella_justa_3", "huella_justa", "huella", "Mirar la huella de casco", 11.6, 0.8, "Acá se frenaron las dos. Hay pelo blanco en la barrera y ni una gota de sangre.")
	marca("yegua_nuno", "yegua_nuno", "corral", "Hablarle bajito a la yegua", 14.0, 5.4, "Huele la manga, reconoce el establo y apoya la frente. Va a volver sola, a su paso.")
	manada("bl_unicornios", ["unicornio_barda"], 2, -11.0, 4.6, 3.0)
	manada("bl_avestruces", ["avestruz_herradura"], 3, 7.0, -3.0, 3.6)
	manada("bl_rampantes", ["leon_rampante"], 3, 3.0, -12.4, 3.0)
	inscripcion("tabla", -8.0, 7.4, "Tablero de justas", "Rojo contra azul: suspendida. Verde contra púrpura: suspendida. Plata contra nadie: también suspendida, por las dudas.")
	recurso("hierba", 15.4, -3.6)
	cofre(premio(2), -10.8, -6.6, 0.7)
	zona_mision("bl_liza", "La Liza sin Colores", 17.0)

func bl_canteria() -> void:
	giro = -0.5
	# Donde tiraron los escudos picados. La cantera los hizo y la cantera los recibió de vuelta.
	_sin_pasto(0, 0, 9.0)
	for q: Array in [[0.0, -1.0, 6.4, 5.0, 5.4, 4], [3.4, 0.8, 3.6, 2.6, 3.2, 7], [-3.2, 0.6, 3.8, 3.0, 3.0, 9]]:
		var mole := Node3D.new()
		mole.add_child(kit.boulder(Vector3(q[2], q[3], q[4]), "roca", q[5], Vector3(0, q[3] * 0.3, 0)), true)
		mole.add_child(kit.solid(Vector3(q[2] * 0.7, q[3] * 0.72, q[4] * 0.7), Vector3(0, -0.2, 0)), true)
		_armazon_ao(mole, q[0], q[1])
	for i in 11: # los que quedaron de pie, clavados contra la mole
		var ang := i * TAU / 11.0 + 0.2
		var w := 1.5 + 0.5 * (i % 3)
		var caido := Node3D.new()
		caido.rotation = Vector3(-0.34, 0, 0.16 * sin(i * 2.1))
		var escudo := _escudo_bl(w, "marmol_aguja", 4)
		escudo.position.y = w * 0.42 # la punta, enterrada
		caido.add_child(escudo, true)
		var firme := Node3D.new()
		firme.add_child(caido, true)
		_armazon_ao(firme, cos(ang) * (4.9 + 0.5 * (i % 2)), -0.4 + sin(ang) * (4.5 + 0.5 * (i % 2)), PI * 0.5 - ang)
	for i in 5: # y la pila, acostados
		var plano := _escudo_bl(1.7, "marmol_aguja", 3)
		plano.rotation = Vector3(PI * 0.5, 0, i * 0.7)
		var hoja := Node3D.new()
		hoja.add_child(plano, true)
		_armazon_ao(hoja, 8.6, 5.0, i * 0.9, 0.08 + i * 0.19)
	# La grúa de madera, con un escudo a medio bajar.
	var grua := Node3D.new()
	grua.add_child(kit.block(Vector3(0.5, 8.0, 0.5), "madera_viga", Vector3(0, -0.8, 0)), true)
	for r: float in [0.0, PI * 0.5]:
		var pata := kit.box(Vector3(3.2, 0.36, 0.36), "madera_viga", Vector3(0, -0.1, 0))
		pata.rotation.y = r
		grua.add_child(pata, true)
	grua.add_child(kit.box(Vector3(5.4, 0.36, 0.36), "madera_viga", Vector3(1.8, 6.9, 0)), true)
	var tornapunta := kit.box(Vector3(0.24, 3.0, 0.24), "madera_viga", Vector3(0.1, 4.9, 0))
	tornapunta.rotation.z = -PI * 0.25
	grua.add_child(tornapunta, true)
	grua.add_child(kit.cylinder(0.04, 0.04, 2.6, "cuero", Vector3(4.2, 4.3, 0), 8), true)
	var colgado := _escudo_bl(1.8, "marmol_aguja", 5)
	colgado.position = Vector3(4.2, 3.4, 0)
	grua.add_child(colgado, true)
	_armazon_ao(grua, -8.2, -5.6, 0.5)
	pon("malacate", -9.8, -3.0, 0.8)
	pon("banco_carpintero", 5.6, 9.6, 0.3)
	pon("yunque", 3.6, 10.4, 0.9)
	pon("caja", 7.6, 10.6, 0.5)
	pon("carro", 10.6, -5.8, 2.2)
	pon("escombros", 1.0, 6.6, 0.6)
	pon("escombros", -6.8, 5.0, 2.0)
	for i in 3: # bloques sin tallar
		_bloque_cf(Vector3(1.6, 1.4, 1.1), "piedra_partida", -12.0 + i * 0.4, 1.4 + i * 1.7, i * 0.3, 0.3)
	farol(2.2, 9.0)
	var n := 0
	for q: Array in [[-7.4, 2.4, "Media garra y una nube de polvo."], [-3.6, 7.4, "Un ojo de águila. Mira para el lado del castillo."], [4.4, 6.0, "Tres escamas en fila, limpias como recién talladas."],
			[8.6, 0.6, "Un pedazo de corona, con el filo gastado de tanto pasarle el dedo."], [2.6, -8.0, "Atrás tiene letra de Gertrudis: 'perdón'."]]:
		n += 1
		marca("cascote_escudo_%d" % n, "cascote_escudo", "muestra", "Juntar el cascote", q[0], q[1], q[2])
	manada("bl_brazos", ["brazo_armado"], 3, -9.0, 9.0, 3.0)
	manada("bl_osos", ["oso_collarin"], 2, 12.0, 0.6, 3.0)
	manada("bl_torres", ["torre_donjonada"], 2, 3.0, -12.0, 3.0)
	inscripcion("tabla", 4.0, 8.2, "Cuenta de la cantera", "Escudos hechos en cuarenta años: ciento doce. Escudos picados en una noche: ciento doce. Jornales cobrados por lo segundo: ninguno.")
	recurso("mineral", -13.0, -4.0)
	recurso("mineral", 9.0, -10.6)
	cofre(premio(2), -5.0, -10.0, 0.4)
	zona_mision("bl_canteria", "La Cantera de los Escudos", 16.0)

func bl_tumba() -> void:
	giro = 0.8
	# El templete del hijo de la condesa. Es el único escudo que nadie picó: se lo encargaron liso.
	_sin_pasto(0, 0, 8.0)
	var templo := Node3D.new()
	templo.add_child(kit.block(Vector3(10.4, 1.7, 8.8), "piedra_partida", Vector3(0, -1.3, 0)), true)
	templo.add_child(kit.block(Vector3(5.0, 1.4, 0.9), "piedra_tallada", Vector3(0, -1.3, -4.8)), true)
	templo.add_child(kit.block(Vector3(9.2, 1.0, 7.6), "piedra_tallada", Vector3(0, -0.24, 0)), true)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var en := Vector3(s * 3.8, 0.74, -3.0 + i * 3.0)
			templo.add_child(kit.cylinder(0.62, 0.52, 0.3, "marmol_aguja", en, 14), true)
			templo.add_child(kit.cylinder(0.42, 0.36, 3.7, "marmol_aguja", en + Vector3.UP * 0.3, 14), true)
			templo.add_child(kit.box(Vector3(1.0, 0.3, 1.0), "marmol_aguja", en + Vector3.UP * 3.96), true)
			templo.add_child(kit.solid(Vector3(0.7, 4.0, 0.7), en), true)
		templo.add_child(kit.box(Vector3(0.9, 0.6, 7.4), "piedra_tallada", Vector3(s * 3.8, 4.98, 0)), true)
		templo.add_child(kit.box(Vector3(8.4, 0.6, 0.9), "piedra_tallada", Vector3(0, 4.98, s * 3.2)), true)
	var techo := kit.gable(8.2, 9.4, 2.3, "teja", Vector3(0, 5.56, 0))
	techo.rotation.y = PI * 0.5
	templo.add_child(techo, true)
	var timpano := kit.gable(8.3, 8.4, 2.0, "piedra_tallada", Vector3(0, 5.57, 0))
	timpano.rotation.y = PI * 0.5
	templo.add_child(timpano, true)
	var liso := _escudo_bl(2.4)
	liso.position = Vector3(0, 2.7, 3.2)
	templo.add_child(liso, true)
	templo.add_child(kit.block(Vector3(1.0, 0.7, 0.7), "piedra_tallada", Vector3(0, 0.7, 3.2)), true) # la peana donde calza la punta
	_armazon_ao(templo, 0, 0)
	pon("sarcofago", 0, 0.4, 0.0, 1.0, 0.76)
	for s: float in [-1.0, 1.0]:
		pon("candelabro", s * 1.9, 1.6, 0.0, 1.0, 0.76)
		brillo(s * 1.9, 1.6, 2.6, 1.3, 7.0, Color("ffd6a0"))
		for i in 3:
			planta("pino_cipres", s * (7.0 + i * 0.6), -8.0 + i * 5.4, 0.9 + 0.1 * i, -0.05)
	pon("estatua_llorona", -3.6, -7.4, 0.3)
	plantas(["lavanda", "flor_b", "pasto_a"], 14, 6.6, 10.0, 0.8, 1.2)
	for i in 4: # el sendero de losas
		_bloque_cf(Vector3(1.5, 0.3, 1.0), "losa_rota", 0.3 * sin(i * 2.0), -5.8 - i * 1.7, 0.2 * i, 0.22)
	marca("lapida_hijo", "lapida_hijo", "lapida", "Leer la lápida", 2.0, -6.1, "'Llevó el escudo más pesado del valle. Ojalá le hubiéramos dado uno vacío.' La letra es de la condesa.")
	manada("bl_guivernos", ["guiverno_anudado"], 2, -10.0, 5.0, 3.0)
	manada("bl_bichas", ["bicha_coronada"], 2, 10.4, -4.0, 3.0)
	manada("bl_crecientes", ["creciente_volteado"], 3, 3.0, 11.0, 3.0)
	inscripcion("ofrenda", -2.4, -5.6, "Papel bajo una piedra", "Le traje la herradura de su primer caballo. No quise dársela a nadie más. N.")
	recurso("esencia", -11.4, -4.0)
	cofre(premio(2), 9.0, 9.4, -2.4)
	zona_mision("bl_tumba", "El Templete Liso", 15.0)

func bl_tinas() -> void:
	giro = 0.2
	# Las tinas de Jimena, en el orden de siempre. La quinta es la que nadie pide y la que más tarda.
	_sin_pasto(0, 0, 9.0)
	for i in 5:
		var ang := -PI * 0.5 + (i - 2) * 0.62
		_tina_bn(cos(ang) * 7.4, sin(ang) * 7.4, Color(["d8443a", "4a7ad8", "4fae68", "a05ab8", "dfe6ee"][i]))
		_armazon_ao(_pintar_bl(kit.cylinder(0.42, 0.3, 0.7, "marmol_aguja", Vector3.ZERO, 14), ["gules", "azur", "sinople", "purpura", "plata"][i]), cos(ang) * 4.9, sin(ang) * 4.9, 0.0, -0.2)
	_tendal_bn(-9.0, 5.4, 4, 0.5, ["fieltro_rojo", "fieltro_azul", "fieltro_verde", "sabana"], 3.0)
	_tendal_bn(8.6, 7.4, 3, -0.6, ["sabana", "fieltro_azul", "fieltro_rojo"], 2.7)
	pon("mesa", 0, 1.0, 0.1)
	pon("mesa", 2.1, 1.3, -0.2)
	pon("mesa_alquimia", -3.4, 1.6, 0.4)
	pon("estante", 4.6, 3.6, -2.2)
	pon("olla", -1.8, -3.4)
	pon("lena", 11.6, -2.4, 0.5)
	pon("barril", 5.8, 2.0)
	pon("costal", -5.6, 3.0, 0.8)
	pon("pozo", -11.4, -3.0)
	farol(-2.0, 3.4)
	plantas(["lavanda", "flor_a", "flor_b", "girasol"], 20, 10.6, 15.0, 0.8, 1.3)
	marca("pigmento_1", "pigmento", "frascos", "Juntar tierra roja", 3.0, 11.0, "Mancha los dedos como si siempre hubieran sido de ese color.")
	marca("pigmento_2", "pigmento", "frascos", "Juntar flor azul machacada", -13.0, 2.0, "Huele a lluvia y a tinta.")
	marca("pigmento_3", "pigmento", "frascos", "Juntar moho verde", -8.4, 11.0, "Se queja un poco. Es moho con carácter.")
	marca("pigmento_4", "pigmento", "frascos", "Juntar baya púrpura", 13.4, 2.6, "Una reventó en el bolsillo. Ahora el bolsillo es púrpura.")
	marca("pigmento_5", "pigmento", "frascos", "Juntar limadura de plata", 0.4, 6.0, "Pesa más que las otras cuatro juntas.")
	manada("bl_mirletas", ["mirleta_sembrada"], 4, -5.0, 12.0, 3.0)
	manada("bl_panteras", ["pantera_jironada"], 2, 12.6, -5.6, 2.6)
	manada("bl_soles", ["sol_figurado"], 2, 0.0, -12.6, 2.6)
	inscripcion("tabla", 1.0, 3.6, "Receta clavada en la mesa", "Rojo, azul, verde, púrpura, plata. Si se cambia el orden, el paño queda marrón y la culpa es de una. Firma: la que ya probó.")
	recurso("hierba", -13.6, 6.4)
	cofre(premio(2), 7.0, 11.4, -2.6)
	zona_mision("bl_tinas", "Las Cinco Tinas", 16.0)

func bl_yelmos() -> void:
	giro = -0.9
	# El yelmo del gigante que alguna vez sostuvo el escudo de la casa. Se sacó la armadura y no dijo adónde iba.
	_sin_pasto(0, -1, 7.0)
	var yelmo := Node3D.new()
	yelmo.add_child(kit.cylinder(3.0, 3.3, 5.0, "hierro", Vector3(0, -1.4, 0), 14), true)
	yelmo.add_child(kit.cylinder(3.3, 2.3, 1.5, "hierro", Vector3(0, 3.58, 0), 14), true)
	yelmo.add_child(kit.cylinder(2.3, 0.5, 0.9, "hierro", Vector3(0, 5.06, 0), 14), true)
	yelmo.add_child(kit.cylinder(3.42, 3.42, 0.34, "oro", Vector3(0, 3.4, 0), 14), true)
	yelmo.add_child(kit.box(Vector3(0.4, 4.6, 0.5), "oro", Vector3(0, -1.0, -3.34)), true) # el nervio de la visera
	for i in 3:
		yelmo.add_child(kit.box(Vector3(3.0, 0.24, 0.6), "obsidiana", Vector3(0, 2.7 - i * 0.6, -3.1)), true)
	for i in 7: # el penacho
		var pluma := _pintar_bl(kit.cylinder(0.34, 0.08, 2.9, "marmol_aguja", Vector3(0, 5.6, 0), 8), "blanco")
		pluma.rotation.x = 0.25 + i * 0.06
		pluma.position = Vector3(sin(i * 2.0) * 0.3, 5.5 - i * 0.12, -0.6 + i * 0.3)
		yelmo.add_child(pluma, true)
	yelmo.add_child(kit.solid(Vector3(4.6, 5.4, 4.6), Vector3(0, -1.0, 0)), true)
	yelmo.rotation = Vector3(0.12, 0, 0.26)
	var peso := Node3D.new()
	peso.add_child(yelmo, true)
	_armazon_ao(peso, -1.0, -2.0)
	for i in 9: # la tierra que levantó al caer
		var ang := i * TAU / 9.0
		_armazon_ao(kit.boulder(Vector3(2.4, 1.3, 1.8), "terreno", i, Vector3.ZERO), -1.0 + cos(ang) * 4.0, -2.0 + sin(ang) * 4.0, ang)
	# La espada, clavada hasta la mitad, y el guantelete que la soltó.
	var espada := Node3D.new()
	espada.add_child(kit.block(Vector3(1.1, 6.6, 0.26), "hierro", Vector3(0, -1.4, 0)), true)
	espada.add_child(kit.box(Vector3(0.24, 6.6, 0.36), "piedra_tallada", Vector3(0, -1.4, 0)), true)
	espada.add_child(kit.block(Vector3(3.6, 0.5, 0.6), "oro", Vector3(0, 5.2, 0)), true)
	espada.add_child(kit.cylinder(0.24, 0.24, 2.0, "cuero", Vector3(0, 5.68, 0), 14), true)
	espada.add_child(kit.cylinder(0.5, 0.36, 0.6, "oro", Vector3(0, 7.64, 0), 14), true)
	espada.rotation = Vector3(0.1, 0, -0.14)
	var hoja := Node3D.new()
	hoja.add_child(espada, true)
	_armazon_ao(hoja, 7.4, 2.0, 0.6)
	var guante := Node3D.new()
	var puno := kit.cylinder(0.75, 1.1, 1.7, "hierro", Vector3(0, 0.4, 0.8), 14)
	puno.rotation.x = PI * 0.5
	guante.add_child(puno, true)
	guante.add_child(kit.block(Vector3(1.7, 0.9, 1.7), "hierro", Vector3(0, -0.2, 0)), true)
	for i in 4:
		guante.add_child(kit.box(Vector3(0.36, 0.36, 1.3), "hierro", Vector3(-0.63 + i * 0.42, 0.02 + 0.04 * (i % 2), -1.4)), true)
	_armazon_ao(guante, 7.0, 6.4, -0.5)
	var tumbado := Node3D.new() # el escudo, boca arriba: sirve de mesa, de tablado y de cama a los yelmos
	var grande := _escudo_bl(5.0, "marmol_aguja", 9)
	grande.rotation.x = PI * 0.5
	tumbado.add_child(grande, true)
	_armazon_ao(tumbado, -8.4, 5.6, 0.7, 0.1)
	pon("escombros", 3.0, -7.6, 0.4)
	planta("arbol_muerto_a", 11.6, -7.0, 1.0, -0.05)
	plantas(["roca_c", "pasto_b", "helecho"], 12, 11.0, 15.0, 0.6, 1.1)
	farol(2.6, 5.6)
	manada("bl_yelmos_o", ["yelmo_lambrequin"], 3, -8.0, 10.4, 3.0)
	manada("bl_yelmos_e", ["torre_donjonada"], 2, 11.4, -2.0, 3.0)
	manada("bl_yelmos_n", ["brazo_armado"], 2, -6.0, -10.6, 3.0)
	inscripcion("tabla", 3.6, 3.6, "Raspado en el filo", "Tenante del escudo de la casa, veinte generaciones. Hoy me dijeron que no hay nada que sostener. Me voy a sentar.")
	recurso("mineral", 12.6, 6.0)
	cofre(premio(2), -4.6, -7.4, 0.3)
	zona_mision("bl_yelmos", "El Yelmo del Tenante", 16.0)

func bl_halconera() -> void:
	giro = 1.3
	# La halconera, sin halcones: la tomaron los grifos y las águilas de dos cabezas, que no entran por la puerta.
	_sin_pasto(0, 0, 6.0)
	var torre := Node3D.new()
	torre.add_child(kit.cylinder(4.0, 3.7, 2.4, "piedra_partida", Vector3(0, -1.0, 0), 14), true)
	torre.add_child(kit.cylinder(3.4, 3.2, 8.4, "revoque", Vector3(0, 1.2, 0), 14), true)
	for h: float in [4.4, 9.4]:
		torre.add_child(kit.cylinder(3.7, 3.7, 0.3, "piedra_tallada", Vector3(0, h, 0), 14), true)
	for i in 8: # las bocas por donde salían a cazar, con su percha
		var ang := i * TAU / 8.0
		var boca := Node3D.new()
		boca.rotation.y = ang
		for h: float in [2.2, 6.2]:
			boca.add_child(kit.box(Vector3(1.1, 1.4, 0.4), "piedra_tallada", Vector3(0, h, -3.3)), true)
			boca.add_child(kit.box(Vector3(0.8, 1.1, 0.5), "obsidiana", Vector3(0, h + 0.14, -3.3)), true)
			boca.add_child(kit.box(Vector3(0.1, 0.1, 1.5), "madera_viga", Vector3(0, h - 0.1, -3.9)), true)
			boca.add_child(kit.box(Vector3(0.9, 0.1, 0.1), "madera_viga", Vector3(0, h - 0.02, -4.5)), true)
		torre.add_child(boca, true)
	torre.add_child(kit.cylinder(4.3, 3.0, 1.6, "teja", Vector3(0, 9.66, 0), 14), true)
	torre.add_child(kit.cylinder(3.0, 3.0, 0.5, "paja", Vector3(0, 11.2, 0), 14), true) # el nido que reemplazó a la punta del techo
	for i in 12:
		var rama := kit.box(Vector3(0.14, 0.14, 3.0), "madera_viga", Vector3(cos(i * TAU / 12.0) * 2.8, 11.4 + 0.12 * (i % 3), sin(i * TAU / 12.0) * 2.8))
		rama.rotation = Vector3(0.12 * sin(i * 3.0), -i * TAU / 12.0, 0)
		torre.add_child(rama, true)
	for i in 3:
		torre.add_child(_pintar_bl(kit.cylinder(0.5, 0.16, 0.9, "marmol_aguja", Vector3(cos(i * 2.1), 11.6, sin(i * 2.1)), 14), "blanco"), true) # los huevos
	for i in 2:
		var tapa := kit.solid(Vector3(6.2, 12.4, 6.2), Vector3(0, -1.0, 0))
		tapa.rotation.y = i * PI * 0.25
		torre.add_child(tapa, true)
	_armazon_ao(torre, 0, 0)
	for q: Array in [[-7.6, -4.6, 0.3], [-9.0, 1.4, 0.0], [6.6, -7.4, -0.5]]: # las perchas de abajo
		var percha := Node3D.new()
		percha.add_child(kit.block(Vector3(0.18, 2.2, 0.18), "madera_viga", Vector3(0, -0.5, 0)), true)
		percha.add_child(kit.box(Vector3(2.0, 0.16, 0.16), "madera_viga", Vector3(0, 1.6, 0)), true)
		percha.add_child(kit.box(Vector3(0.8, 0.22, 0.24), "cuero", Vector3(0.3, 1.57, 0)), true)
		_armazon_ao(percha, q[0], q[1], q[2])
	pon("nido", 8.4, 4.4, 0.4)
	pon("nido", -5.4, 8.8, 1.7)
	pon("mesa", 5.4, 7.6, 0.6)
	pon("caja", 7.2, 8.0, 0.2)
	pon("costal", 3.8, 8.4, 1.0)
	plantas(["arbol_haya", "arbol_abedul"], 4, 12.6, 15.0, 0.9, 1.2)
	farol(4.0, 5.6)
	manada("bl_grifos", ["grifo_tenante"], 2, -10.6, -3.0, 3.0)
	manada("bl_aguilas", ["aguila_bicefala"], 2, 10.6, -2.0, 3.0)
	manada("bl_mirletas_h", ["mirleta_sembrada"], 3, 0.0, 12.0, 3.0)
	inscripcion("tabla", 6.0, 5.8, "Libro del halconero", "Lunes: faltan dos halcones. Martes: sobra un águila, y tiene una cabeza de más. Miércoles: dejo el guante en la mesa y me voy.")
	recurso("madera", 11.6, 8.0)
	cofre(premio(2), -11.4, 5.0, 1.8)
	zona_mision("bl_halconera", "La Halconera Tomada", 16.0)

func bl_estanque() -> void:
	giro = -0.2
	# El estanque de la cadena. Los cisnes de la casa llevaban collar, y el collar se quedó sin casa.
	_sin_pasto(0, 0, 9.0)
	for i in 18:
		var ang := i * TAU / 18.0
		_bloque_cf(Vector3(0.9, 1.5, 2.5), "piedra_tallada", cos(ang) * 6.8, sin(ang) * 6.8, -ang, 0.95)
	var nivel_agua := -INF # el agua va pareja, apenas por encima del punto más alto del fondo
	for i in 12:
		for r: float in [0.0, 3.0, 6.2]:
			nivel_agua = maxf(nivel_agua, _cota(cos(i * TAU / 12.0) * r, sin(i * TAU / 12.0) * r))
	_armazon_ao(kit.cylinder(6.6, 6.6, 0.5, "cristal", Vector3.ZERO, 14), 0, 0, 0.0, nivel_agua - 0.38)
	brillo(0, 0, 1.0, 1.0, 9.0, Color("a8d8e8"))
	for i in 8: # los postes y la cadena, de uno en uno
		var ang := i * TAU / 8.0
		var poste := Node3D.new()
		poste.add_child(kit.block(Vector3(0.34, 2.2, 0.34), "piedra_tallada", Vector3(0, -0.6, 0)), true)
		poste.add_child(kit.cylinder(0.26, 0.1, 0.3, "oro", Vector3(0, 1.58, 0), 8), true)
		_armazon_ao(poste, cos(ang) * 9.0, sin(ang) * 9.0, -ang)
		if i == 2: # acá la cortaron
			continue
		var cuerda := 2.0 * 9.0 * sin(PI / 8.0)
		var medio := ang + PI / 8.0
		var cadena := Node3D.new()
		for k in 13:
			var t := (k + 0.5) / 13.0
			var eslabon := kit.box(Vector3(0.12, 0.26, 0.6) if k % 2 == 0 else Vector3(0.26, 0.12, 0.6), "hierro", Vector3(0, 1.3 - 2.2 * t * (1.0 - t), (t - 0.5) * cuerda))
			eslabon.rotation.x = atan((0.5 - t) * 4.4 / cuerda)
			cadena.add_child(eslabon, true)
		_armazon_ao(cadena, cos(medio) * 9.0 * cos(PI / 8.0), sin(medio) * 9.0 * cos(PI / 8.0), -medio)
	pon("barca", 1.6, -1.6, 0.8, 1.0, nivel_agua - _cota(1.6, -1.6) + 0.05)
	for i in 7:
		planta("nenufar", cos(i * 2.4) * (2.0 + i * 0.5), sin(i * 2.4) * (2.0 + i * 0.5), 1.0, nivel_agua + 0.12 - _cota(cos(i * 2.4) * (2.0 + i * 0.5), sin(i * 2.4) * (2.0 + i * 0.5)))
	var cisne := Node3D.new() # el pedestal del cisne mayor: quedaron las patas
	cisne.add_child(kit.block(Vector3(1.6, 2.4, 1.6), "piedra_tallada", Vector3(0, -0.8, 0)), true)
	cisne.add_child(kit.box(Vector3(2.0, 0.24, 2.0), "marmol_aguja", Vector3(0, 1.6, 0)), true)
	for s: float in [-1.0, 1.0]:
		cisne.add_child(_pintar_bl(kit.cylinder(0.12, 0.08, 0.7, "marmol_aguja", Vector3(s * 0.3, 1.84, 0), 8), "blanco"), true)
	_armazon_ao(cisne, -11.6, -4.0, 0.5)
	planta("sauce", 11.6, -6.6, 1.1, -0.05)
	planta("sauce", -8.0, 11.0, 0.9, -0.05)
	plantas(["juncos", "helecho", "juncos"], 12, 10.4, 14.0, 0.8, 1.2)
	farol(3.4, 10.8)
	manada("bl_delfines", ["delfin_ondeado"], 3, 11.0, 4.0, 3.0)
	manada("bl_cisnes", ["cisne_cadena"], 3, -4.6, -11.6, 3.0)
	manada("bl_lises_e", ["lis_errante"], 2, -11.6, 4.6, 2.6)
	inscripcion("tabla", 1.4, 11.8, "Chapa del collar", "Pertenezco a la casa de la condesa. Debajo, a pico y con otra letra: 'pertenecía'.")
	recurso("hierba", 6.0, -12.0)
	cofre(premio(2), 12.6, -1.4, -1.6)
	zona_mision("bl_estanque", "El Estanque de la Cadena", 16.0)

func bl_encina() -> void:
	giro = 2.1
	# La encina del escudo se arrancó sola, con raíces y todo, y se fue a caminar. Esto es lo que dejó: el pozo y la hermana, que no llegó lejos.
	_sin_pasto(0, 0, 8.0)
	for i in 14:
		if i % 7 == 3: # por acá salió, y por acá se entra
			continue
		var ang := i * TAU / 14.0
		var grumo := Node3D.new()
		grumo.add_child(kit.boulder(Vector3(2.8, 1.7, 2.0), "terreno", i, Vector3(0, 0.1, 0)), true)
		grumo.add_child(kit.solid(Vector3(1.8, 0.6, 1.3)), true)
		_armazon_ao(grumo, -5.0 + cos(ang) * 4.6, -2.0 + sin(ang) * 4.6, -ang + PI * 0.5)
	_armazon_ao(kit.cylinder(3.9, 3.9, 0.5, "barro", Vector3.ZERO, 14), -5.0, -2.0, 0.0, -0.36)
	for i in 9: # raíces cortadas que asoman del pozo
		var raiz := kit.cylinder(0.3, 0.05, 2.4 + 0.4 * (i % 3), "corteza", Vector3.ZERO, 8)
		raiz.rotation = Vector3(0.9 + 0.2 * (i % 2), i * TAU / 9.0, 0)
		var pie := Node3D.new()
		pie.add_child(raiz, true)
		_armazon_ao(pie, -5.0 + sin(i * TAU / 9.0) * 1.6, -2.0 + cos(i * TAU / 9.0) * 1.6, 0.0, -0.3)
	# La hermana, tumbada: tronco, cepellón de raíces y copa seca.
	var tronco := Node3D.new()
	tronco.add_child(kit.cylinder(1.35, 0.85, 11.0, "corteza", Vector3.ZERO, 14), true)
	tronco.add_child(kit.cylinder(1.9, 1.35, 1.2, "corteza", Vector3(0, -0.6, 0), 14), true)
	tronco.add_child(kit.solid(Vector3(1.9, 11.0, 1.9)), true)
	for i in 11:
		var brazo := kit.cylinder(0.42, 0.06, 3.0 + 0.5 * (i % 3), "corteza", Vector3(0, -0.2, 0), 8)
		brazo.rotation = Vector3(1.75 + 0.2 * (i % 2), i * TAU / 11.0, 0)
		tronco.add_child(brazo, true)
	for i in 7:
		var rama := kit.cylinder(0.34, 0.05, 3.8 - 0.3 * (i % 3), "corteza", Vector3(0, 7.4 + i * 0.55, 0), 8)
		rama.rotation = Vector3(0.75, i * 2.4, 0)
		tronco.add_child(rama, true)
	tronco.rotation.z = -PI * 0.5 - 0.05
	var caida := Node3D.new()
	caida.add_child(tronco, true)
	_armazon_ao(caida, 0.6, 5.4, 0.35, 1.35)
	for i in 5: # las bellotas de oro que se le cayeron al salir del escudo
		var bellota := Node3D.new()
		bellota.add_child(kit.cylinder(0.05, 0.24, 0.4, "oro", Vector3(0, -0.06, 0), 8), true)
		bellota.add_child(kit.cylinder(0.29, 0.1, 0.18, "corteza_muerta", Vector3(0, 0.32, 0), 8), true)
		_armazon_ao(bellota, 3.0 + 1.7 * sin(i * 2.2), -4.6 + 2.2 * cos(i * 1.4))
	pon("lena", 6.0, -9.4, 0.6)
	plantas(["arbol_roble_viejo"], 2, 12.6, 14.0, 0.9, 1.1)
	plantas(["helecho", "raiz_a", "hongo_a", "roca_musgo_a"], 16, 9.6, 15.0, 0.7, 1.2)
	farol(5.6, -1.0)
	manada("bl_arboles", ["arbol_arrancado"], 2, -11.4, 3.0, 2.8)
	manada("bl_jabalies", ["jabali_defensa"], 3, 9.6, -5.0, 3.0)
	manada("bl_lises", ["lis_errante"], 3, -1.0, -11.6, 3.0)
	inscripcion("tabla", 3.4, 1.8, "Tablita al pie del pozo", "Se plantó con la casa y la casa la puso en el escudo. Salió por su cuenta un martes. Dejó la sombra.")
	recurso("madera", 12.0, 6.4)
	recurso("esencia", -12.0, -5.4)
	cofre("raro", -5.0, -2.0, 0.6)
	zona_mision("bl_encina", "El Hueco de la Encina", 16.0)


# --- El Palacio de la Última Pieza (Reino Sumergido): ruina sin vecinos, hundida un piso, con la cúpula en los huesos ---

func _pintar_pu(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = SALON._material(color, SALON.LUCES, SALON.PINTURAS, "salon_")
	return mi

func _aro_pu(r: float, grueso: float, color: String, at := Vector3.ZERO, gira := Vector3.ZERO) -> MeshInstance3D:
	var malla := TorusMesh.new()
	malla.inner_radius = r - grueso
	malla.outer_radius = r + grueso
	malla.rings = 28
	malla.ring_segments = 6
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.position = at
	mi.rotation = gira
	return _pintar_pu(mi, color)

## Piso redondo que se puede pisar hasta el borde. `at` es la base.
func _disco_pu(r: float, alto: float, mat: String, at := Vector3.ZERO) -> Node3D:
	var d := Node3D.new()
	d.position = at
	d.add_child(kit.cylinder(r, r, alto, mat, Vector3.ZERO, 14), true)
	for i in 7: # siete cajas cruzadas cubren los catorce lados
		var tapa := kit.solid(Vector3(r * 1.95, alto, r * 0.446))
		tapa.rotation.y = i * PI / 7.0
		d.add_child(tapa, true)
	return d

## Columna con el pie un piso más abajo; `alto` se mide desde el suelo. Rota, queda a media altura y sin capitel.
func _columna_pu(alto: float, r: float, rota := false) -> Node3D:
	var c := Node3D.new()
	var tope := alto * 0.55 if rota else alto
	c.add_child(kit.cylinder(r, r * 0.86, tope + 1.2, "marmol_aguja", Vector3(0, -1.2, 0), 14), true)
	c.add_child(kit.cylinder(r * 1.3, r * 1.18, 1.7, "musgo", Vector3(0, -1.2, 0), 14), true)
	c.add_child(_aro_pu(r * 1.02, 0.08, "oro_verde", Vector3(0, tope * 0.5, 0)), true)
	if rota:
		c.add_child(kit.boulder(Vector3(r * 1.7, 0.9, r * 1.7), "marmol_aguja", 4, Vector3(0, tope, 0)), true)
	else:
		c.add_child(kit.cylinder(r * 0.86, r * 1.35, 0.6, "piedra_tallada", Vector3(0, alto - 0.8, 0), 14), true)
		c.add_child(kit.box(Vector3(r * 2.9, 0.24, r * 2.9), "marmol_aguja", Vector3(0, alto - 0.22, 0)), true)
	c.add_child(kit.solid(Vector3(r * 1.7, tope + 1.2, r * 1.7), Vector3(0, -1.2, 0)), true)
	return c

## Arco entre dos columnas, con su cornisa. Nace a la altura de los capiteles y va a lo largo de X.
func _arcada_pu(vano: float, ancho: float) -> Node3D:
	var arco := Node3D.new()
	var r := (vano - ancho) * 0.5
	for i in 7:
		var a := PI * (i + 0.5) / 7.0
		_sesgo_pm(arco, Vector3(r * 0.48, 0.5, ancho), "marmol_aguja", Vector3(cos(a) * r, sin(a) * r, 0), Vector3(0, 0, a - PI * 0.5))
	for s: float in [-1.0, 1.0]:
		arco.add_child(kit.box(Vector3(ancho * 0.5, r + 0.34, ancho * 0.9), "piedra_tallada", Vector3(s * (vano * 0.5 - ancho * 0.25), 0, 0)), true)
	arco.add_child(kit.box(Vector3(0.5, 0.9, ancho * 1.24), "losa", Vector3(0, r - 0.4, 0)), true)
	arco.add_child(kit.box(Vector3(vano + 0.24, 0.6, ancho * 1.36), "marmol_aguja", Vector3(0, r + 0.3, 0)), true)
	arco.add_child(_pintar_pu(kit.box(Vector3(vano + 0.24, 0.14, ancho * 1.5), "bronce", Vector3(0, r + 0.9, 0)), "oro_verde"), true)
	return arco

## Nervio de la cúpula: arranca en `r` metros hacia +Z y se cierra hacia el centro a medida que sube.
func _costilla_pu(r: float, alto: float, tramos: int) -> Node3D:
	var c := Node3D.new()
	for i in tramos:
		for capa: Array in [[0.0, 0.8, "marmol_aguja"], [0.4, 0.3, "bronce"]]:
			var a := Vector3(0, sin(i * 0.2) * alto, cos(i * 0.2) * r + capa[0])
			var b := Vector3(0, sin(i * 0.2 + 0.2) * alto, cos(i * 0.2 + 0.2) * r + capa[0])
			_soga_pm(c, a, b + (b - a).normalized() * 0.12, capa[1], capa[2])
	return c

## Concha de vieira parada, abierta en abanico hacia arriba. El origen es la charnela.
func _concha_pu(r: float, color: String, otro: String) -> Node3D:
	var c := Node3D.new()
	for i in 9:
		var gajo := _pintar_pu(kit.cylinder(r * 0.05, r * 0.2, r * (1.0 if i % 2 == 0 else 0.95), "marmol_aguja", Vector3.ZERO, 8), color if i % 2 == 0 else otro)
		gajo.rotation.z = (i - 4) * 0.34
		gajo.scale.z = 0.4
		c.add_child(gajo, true)
	c.add_child(_pintar_pu(kit.box(Vector3(r * 0.5, r * 0.16, r * 0.24), "marmol_aguja", Vector3(0, -r * 0.08, 0)), otro), true)
	return c

## Cortinado con barral; `alto` es lo que cae desde el barral hasta la base.
func _cortina_pu(ancho: float, alto: float, color: String) -> Node3D:
	var c := Node3D.new()
	var pliegues := ceili(ancho / 0.4)
	for i in pliegues:
		var sube := 0.0 if i % 5 != 3 else alto * 0.24 # los paños que ya se comió el mar
		c.add_child(_pintar_pu(kit.box(Vector3(ancho / pliegues + 0.05, alto - sube, 0.16), "tela", Vector3((i + 0.5) * ancho / pliegues - ancho * 0.5, sube, 0.07 if i % 2 == 0 else -0.07)), color), true)
	c.add_child(_pintar_pu(kit.box(Vector3(ancho + 0.5, 0.14, 0.14), "bronce", Vector3(0, alto - 0.04, 0)), "oro_verde"), true)
	return c

func _arpa_pu() -> Node3D:
	var arpa := Node3D.new()
	arpa.add_child(_pintar_pu(kit.box(Vector3(1.5, 0.24, 0.6), "madera_tabla"), "caoba"), true)
	arpa.add_child(_pintar_pu(kit.cylinder(0.12, 0.09, 2.7, "oro", Vector3(-0.62, 0.2, 0), 8), "oro"), true)
	_soga_pm(arpa, Vector3(0.62, 0.2, 0), Vector3(0.2, 1.9, 0), 0.24, "madera_tabla")
	_soga_pm(arpa, Vector3(-0.62, 2.84, 0), Vector3(-0.2, 2.5, 0), 0.16, "oro")
	_soga_pm(arpa, Vector3(-0.24, 2.52, 0), Vector3(0.22, 1.86, 0), 0.16, "oro")
	for i in 7:
		var t := (i + 1) / 8.0
		_soga_pm(arpa, Vector3(0.62 - 0.42 * t, 0.2 + 1.7 * t, 0), Vector3(0.2 - 0.8 * t, 1.92 + 0.86 * t, 0), 0.02, "paja")
	arpa.add_child(kit.solid(Vector3(1.4, 2.6, 0.5)), true)
	return arpa

func _abrigo_pu(color: String, largo := 1.2) -> Node3D:
	var a := Node3D.new() # cuelga: el origen es el gancho
	a.add_child(kit.box(Vector3(0.04, 0.16, 0.04), "hierro", Vector3(0, -0.12, 0)), true)
	for q: Array in [[0.34, 0.2, largo, -largo - 0.16, 0.0], [0.13, 0.1, largo * 0.62, -largo * 0.62 - 0.2, -0.3], [0.13, 0.1, largo * 0.62, -largo * 0.62 - 0.2, 0.3]]:
		var pano := _pintar_pu(kit.cylinder(q[0], q[1], q[2], "tela", Vector3(q[4], q[3], 0), 8), color)
		pano.scale.z = 0.6
		a.add_child(pano, true)
	return a

## Perchero de caño con los abrigos que nadie volvió a buscar.
func _perchero_pu(dx: float, dz: float, rumbo: float, colores: Array) -> void:
	var p_ := Node3D.new()
	var largo := colores.size() * 0.8 + 0.4
	for s: float in [-1.0, 1.0]:
		p_.add_child(kit.block(Vector3(0.12, 2.6, 0.12), "hierro", Vector3(s * largo * 0.5, -0.6, 0)), true)
		p_.add_child(kit.box(Vector3(0.14, 0.5, 1.0), "hierro", Vector3(s * largo * 0.5, -0.4, 0)), true)
	p_.add_child(kit.box(Vector3(largo, 0.08, 0.08), "hierro", Vector3(0, 1.92, 0)), true)
	for i in colores.size():
		var abrigo := _abrigo_pu(colores[i], 1.0 + 0.16 * (i % 3))
		abrigo.position = Vector3((i - (colores.size() - 1) * 0.5) * 0.8, 1.96, 0)
		abrigo.rotation.y = 1.1 + sin(i * 2.3) * 0.4
		p_.add_child(abrigo, true)
	_armazon_ao(p_, dx, dz, rumbo)

func pu_palacio() -> void:
	giro = 0.0
	# Se entra por el norte: dos brazos de columnas abrazan el patio y llevan a la rotonda; atrás, la sala del trono; al oeste, la torre de las mareas.
	_sin_pasto(0, 6, 18.0)
	_sin_pasto(0, 32, 11.0)
	_sin_pasto(0, -24, 14.0)
	var c := Vector3(0, 0, 6)
	# La pista: tres escalones redondos por encima del agua.
	for q: Array in [[15.8, 0.3, "piedra_partida"], [15.0, 0.6, "losa_rota"], [14.2, 0.9, "marmol_aguja"]]:
		_fijo(_disco_pu(q[0], 1.4 + q[1], q[2]), c + Vector3(0, -1.4, 0), 0.0, "Pista")
	var taraceas := Node3D.new()
	for q: Array in [[13.2, 0.07, "oro_verde"], [9.4, 0.05, "loza_azul"], [5.0, 0.07, "oro_verde"], [1.6, 0.05, "nacar"]]:
		taraceas.add_child(_aro_pu(q[0], q[1], q[2]), true)
	for i in 14:
		var raya := _pintar_pu(kit.box(Vector3(0.24, 0.05, 4.2), "marmol_aguja"), "loza_azul" if i % 2 == 0 else "nacar")
		raya.rotation.y = TAU * i / 14.0
		raya.position = Vector3(sin(raya.rotation.y), 0, cos(raya.rotation.y)) * 7.2 + Vector3(0, -0.02, 0)
		taraceas.add_child(raya, true)
	_fijo(taraceas, c + Vector3(0, 0.9, 0), 0.0, "Taraceas")
	# Dieciséis columnas y sus arcos. Por el este se vino abajo un gajo entero.
	var entera := _columna_pu(8.6, 0.72)
	var rota := _columna_pu(8.6, 0.72, true)
	var arcada := _arcada_pu(2.0 * 16.8 * sin(PI / 16.0), 1.1)
	for i in 16:
		var a := TAU * (i + 0.5) / 16.0
		_fijo((rota if i == 4 else entera).duplicate() as Node3D, c + Vector3(sin(a), 0, cos(a)) * 16.8, a, "Columna")
		if i != 3 and i != 4:
			a = TAU * (i + 1) / 16.0
			_fijo(arcada.duplicate() as Node3D, c + Vector3(sin(a), 0, cos(a)) * 16.8 * cos(PI / 16.0) + Vector3(0, 8.6, 0), a, "Arcada")
	entera.free()
	rota.free()
	arcada.free()
	# La cúpula en los huesos: siete nervios de ocho, uno a medio caer, y los aros que los cosen.
	var nervio := _costilla_pu(16.4, 13.0, 7)
	for i in 8:
		var a := TAU * (i * 2 + 0.5) / 16.0
		if i != 2:
			_fijo(_costilla_pu(16.4, 13.0, 4) if i == 5 else nervio.duplicate() as Node3D, c + Vector3(0, 12.4, 0), a, "Nervio")
		for k: int in [2, 4, 6]:
			if i in [1, 2] or (i in [4, 5] and k == 6):
				continue
			var medio := a + PI / 8.0
			var r := 16.4 * cos(k * 0.2)
			_fijo(kit.box(Vector3(2.0 * r * sin(PI / 8.0), 0.36, 0.36), "marmol_aguja"), c + Vector3(sin(medio), 0, cos(medio)) * r * cos(PI / 8.0) + Vector3(0, 12.2 + sin(k * 0.2) * 13.0, 0), medio, "Aro")
	nervio.free()
	for i: int in [0, 3, 6, 7]: # los paños de vidrio que aguantaron
		var medio := TAU * (i * 2 + 1.5) / 16.0
		var pano := Node3D.new()
		pano.add_child(_pintar_pu(kit.box(Vector3(8.6, 5.3, 0.1), "cristal"), "agua" if i % 2 == 0 else "cristal"), true)
		pano.rotation.x = -0.68
		_fijo(pano, c + Vector3(sin(medio), 0, cos(medio)) * 13.95 + Vector3(0, 17.5, 0), medio, "Vitral")
	var linterna := Node3D.new()
	linterna.add_child(_aro_pu(2.9, 0.5, "oro_verde"), true)
	linterna.add_child(kit.box(Vector3(5.8, 0.3, 0.3), "bronce", Vector3(0, -0.1, 0)), true)
	linterna.add_child(kit.box(Vector3(0.3, 0.3, 5.8), "bronce", Vector3(0, -0.1, 0)), true)
	_fijo(linterna, c + Vector3(0, 25.3, 0), 0.0, "Linterna")
	# La araña grande, que nunca se apagó.
	var arana := Node3D.new()
	_soga_pm(arana, Vector3(0, 2.6, 0), Vector3(0, 16.2, 0), 0.16, "bronce")
	arana.add_child(_pintar_pu(kit.cylinder(0.2, 0.44, 2.8, "oro", Vector3.ZERO, 14), "oro"), true)
	for q: Array in [[3.4, 0.0, 14], [2.0, 1.5, 8]]:
		arana.add_child(_aro_pu(q[0], 0.12, "oro", Vector3(0, q[1], 0)), true)
		for i: int in q[2]:
			var a := TAU * i / int(q[2])
			var en := Vector3(sin(a) * q[0], q[1], cos(a) * q[0])
			if i % 2 == 0:
				_soga_pm(arana, Vector3(0, q[1] + 0.8, 0), en, 0.08, "bronce")
			arana.add_child(_pintar_pu(kit.cylinder(0.1, 0.09, 0.5, "cera", en, 8), "cera"), true)
			arana.add_child(_pintar_pu(kit.cylinder(0.08, 0.01, 0.34, "cera", en + Vector3(0, 0.5, 0), 8), "fulgor"), true)
			arana.add_child(_pintar_pu(kit.cylinder(0.02, 0.13, 0.8, "cristal", en + Vector3(0, -0.86, 0), 8), "cristal"), true)
	_fijo(arana, c + Vector3(0, 9.2, 0), 0.3, "Arana")
	brillo(0, 6, 8.4, 3.4, 24.0, Color("a8f0e8"))
	# El palco de la orquesta, sobre el borde oeste de la pista.
	_fijo(kit.block(Vector3(4.6, 2.7, 8.4), "madera_tabla"), Vector3(-10.0, -1.4, 6.0), 0.0, "Palco")
	for i in 5:
		pon("silla", -9.2 - 1.4 * (i % 2), 3.0 + i * 1.5, -PI * 0.5, 1.0, 1.3)
	_fijo(_arpa_pu(), Vector3(-11.4, 1.3, 9.4), 1.2, "Arpa")
	_fijo(_concha_pu(3.4, "nacar", "loza_azul"), Vector3(-12.1, 1.56, 6.0), PI * 0.5, "Concha")
	# La sala del trono.
	_fijo(kit.block(Vector3(16.8, 2.28, 21.6), "losa_rota"), Vector3(0, -1.4, 30.4), 0.0, "Piso")
	for s: float in [-1.0, 1.0]:
		_pared_cf(Vector2(s * 9.1, 23.4), Vector2(s * 9.1, 41.0), 7.4, [[5.0, 2.4, 4.6], [11.6, 2.4, 4.6]])
		for i in 4:
			_viga_cf(Vector3(s * 9.0, 7.2, 25.4 + i * 4.8), Vector3(0, 11.6, 25.4 + i * 4.8) if i != 1 else Vector3(s * 5.4, 8.96, 25.4 + i * 4.8), 0.6, "marmol_aguja", false)
		for q: Array in [[31.7, "terciopelo"], [38.4, "terciopelo_azul"]]:
			_fijo(_cortina_pu(3.0, 4.5, q[1]), Vector3(s * 8.2, 1.9, q[0]), PI * 0.5, "Cortina")
		pon("candelabro", s * 5.2, 33.6, 0.0, 1.2, 0.88)
		_fijo(_columna_pu(6.2, 0.5, s > 0.0), Vector3(s * 5.6, 0, 24.4), 0.0, "Columna")
	_pared_cf(Vector2(-9.1, 41.2), Vector2(9.1, 41.2), 9.4, [[9.1, 5.6, 7.7]])
	_fijo(kit.block(Vector3(5.8, 4.0, 1.4), "piedra_sillar"), Vector3(0, -1.4, 41.2), 0.0, "Antepecho")
	var roseton := Node3D.new()
	roseton.add_child(_aro_pu(2.4, 0.24, "oro_verde", Vector3.ZERO, Vector3(PI * 0.5, 0, 0)), true)
	for q: Array in [[2.3, "agua", 0.0], [0.9, "vino", -0.06]]:
		var vidrio := _pintar_pu(kit.cylinder(q[0], q[0], 0.1, "cristal", Vector3(0, 0, -0.05 + q[2]), 14), q[1])
		vidrio.rotation.x = PI * 0.5
		roseton.add_child(vidrio, true)
	for i in 6:
		_sesgo_pm(roseton, Vector3(0.12, 4.7, 0.18), "bronce", Vector3.ZERO, Vector3(0, 0, i * PI / 6.0))
	_fijo(roseton, Vector3(0, 5.2, 41.2), 0.0, "Roseton")
	_fijo(kit.block(Vector3(8.0, 2.7, 5.4), "piedra_tallada"), Vector3(0, -1.4, 37.4), 0.0, "Estrado")
	_fijo(kit.block(Vector3(5.6, 3.1, 3.6), "piedra_tallada"), Vector3(0, -1.4, 38.2), 0.0, "Estrado")
	pon("trono", 0, 38.4, 0.0, 1.25, 1.7)
	brillo(0, 35.4, 4.4, 2.2, 13.0, Color("ff9a86"))
	# El ala este, con las ventanas del piso de abajo asomando a ras del agua.
	_fijo(kit.block(Vector3(15.0, 9.4, 9.0), "piedra_sillar"), Vector3(31.0, -2.0, 11.0), 0.0, "Ala")
	for q: Array in [[Vector3(15.6, 0.5, 9.6), 2.9], [Vector3(15.8, 0.6, 9.8), 7.1]]:
		_fijo(kit.box(q[0], "piedra_tallada"), Vector3(31.0, q[1], 11.0), 0.0, "Cornisa")
	for i in 4:
		for alto_: float in [-0.9, 3.9]:
			_fijo(kit.box(Vector3(1.9, 2.5, 9.3), "marmol_aguja"), Vector3(25.6 + i * 3.6, alto_, 11.0), 0.0, "Marco")
			_fijo(_pintar_pu(kit.box(Vector3(1.4, 2.1, 9.4), "obsidiana"), "hueco" if (i + int(alto_)) % 2 == 0 else "agua"), Vector3(25.6 + i * 3.6, alto_ + 0.2, 11.0), 0.0, "Ventana")
	_techo_cf(9.4, 10.0, 3.4, Vector3(33.9, 7.7, 11.0))
	# La torre de las mareas, que se fue recostando.
	var torreon := Node3D.new()
	torreon.add_child(kit.cylinder(4.3, 3.6, 21.0, "piedra_sillar", Vector3(0, -3.0, 0), 14), true)
	for i in 5: # una faja por cada marca que dejó el agua
		var r := lerpf(4.3, 3.6, (3.8 + i * 3.4) / 21.0) + 0.14
		torreon.add_child(kit.cylinder(r, r, 0.5, "musgo" if i < 3 else "piedra_tallada", Vector3(0, 0.8 + i * 3.4, 0), 14), true)
	torreon.add_child(kit.box(Vector3(4.4, 4.6, 1.4), "piedra_tallada", Vector3(0, 9.7, -3.4)), true)
	_esfera_pm(torreon, 1.9, Vector3(0, 12.0, -4.2), 6.0, "marmol_aguja")
	torreon.add_child(kit.cylinder(3.6, 4.7, 1.0, "piedra_tallada", Vector3(0, 17.6, 0), 14), true)
	torreon.add_child(kit.cylinder(4.7, 4.7, 0.4, "losa", Vector3(0, 18.6, 0), 14), true)
	for i in 7:
		torreon.add_child(kit.cylinder(0.3, 0.26, 3.6, "marmol_aguja", Vector3(sin(TAU * i / 7.0) * 3.9, 18.9, cos(TAU * i / 7.0) * 3.9), 8), true)
	torreon.add_child(kit.cylinder(1.0, 0.4, 1.4, "bronce", Vector3(0, 19.9, 0), 14), true)
	_soga_pm(torreon, Vector3(0, 21.2, 0), Vector3(0, 22.6, 0), 0.12, "bronce")
	torreon.add_child(kit.cylinder(5.0, 0.1, 4.8, "teja", Vector3(0, 22.4, 0), 14), true)
	torreon.add_child(_pintar_pu(kit.cylinder(0.14, 0.02, 1.6, "oro", Vector3(0, 27.0, 0), 8), "oro"), true)
	for i in 2:
		var tapa := kit.solid(Vector3(6.4, 21.0, 6.4), Vector3(0, -3.0, 0))
		tapa.rotation.y = i * PI * 0.25
		torreon.add_child(tapa, true)
	torreon.rotation.z = 0.09
	_fijo(torreon, Vector3(-32.0, 0, 11.0), 0.0, "TorreMareas")
	# Los dos brazos. Al del oeste le faltan arcos.
	var chica := _columna_pu(5.4, 0.5)
	var trunca := _columna_pu(5.4, 0.5, true)
	var vano := 2.0 * 26.7 * sin(PI / 30.0)
	var arquito := _arcada_pu(vano, 0.8)
	for s: float in [-1.0, 1.0]:
		for i in 7:
			var a := 0.6 + i * PI / 15.0
			var en := Vector3(s * (4.0 + sin(a) * 26.7), 0, -24.0 + cos(a) * 26.7)
			var falta := s < 0.0 and i in [3, 4]
			_fijo((trunca if falta else chica).duplicate() as Node3D, en, s * a, "Columna")
			if i < 6 and not (s < 0.0 and i in [2, 3, 4]):
				a += PI / 30.0
				_fijo(arquito.duplicate() as Node3D, Vector3(s * (4.0 + sin(a) * 26.7 * cos(PI / 30.0)), 5.4, -24.0 + cos(a) * 26.7 * cos(PI / 30.0)), s * a, "Arcada")
	chica.free()
	trunca.free()
	arquito.free()
	# El patio de los carruajes.
	for i in 14:
		_bloque_cf(Vector3(2.7, 0.8, 3.6), "losa_rota", -1.5 + 3.0 * (i % 2), -36.6 + int(i / 2.0) * 4.0, 0.05 * sin(i * 2.1), 0.7)
	for s: float in [-1.0, 1.0]:
		for i in 2:
			var en := Vector2(s * (7.0 + i * 1.6), -17.0 - i * 10.0)
			_bloque_cf(Vector3(1.6, 1.9, 1.6), "piedra_tallada", en.x, en.y, 0.0, 1.0)
			pon("estatua_llorona" if i == 0 else "estatua_guardian", en.x, en.y, s * PI * 0.5 + 0.4 * i, 1.1, 0.88)
		farol(s * 4.6, -13.4)
		farol(s * 4.6, -34.0)
	pon("fuente", 15.0, -27.0)
	for q: Array in [["columna_caida", 22.6, 2.0, 0.6, 1.3], ["columna_caida", 19.0, -2.6, 2.2, 1.1], ["escombros", 20.4, 5.0, 0.4, 1.6], ["escombros", 13.0, 3.6, 1.9, 1.2],
			["escombros", -20.4, -24.0, 0.8, 1.4], ["columna_caida", -16.6, -22.0, 1.0, 1.0], ["columna_coral", -24.0, 27.0, 0.3, 1.0], ["columna_coral", 22.0, 30.0, 2.0, 0.8], ["columna_coral", -27.0, -6.0, 1.2, 0.7]]:
		pon(q[0], q[1], q[2], q[3], q[4], 0.9 if q[1] == 13.0 else 0.0)
	pon("columna_coral", 14.0, 38.0, 0.0, 0.8)
	# Misiones, carteles y quién baila hoy.
	marca("compas_1", "compas_vals", "huella", "Pararse en la primera huella", 0.0, 1.4, "Un. El piso está tibio donde bailaron más de setenta años seguidos.", 0.9)
	marca("compas_2", "compas_vals", "huella", "Pararse en la segunda huella", 4.4, 8.2, "Dos. Arriba, la araña empieza a girar despacio, para el otro lado.", 0.9)
	marca("compas_3", "compas_vals", "huella", "Pararse en la tercera huella", -3.8, 9.6, "Tres. El agua de los escalones se queda quieta: está mirando.", 0.9)
	marca("atril_4", "atril_orquesta", "papeles", "Leer el atril del violonchelo", -7.2, 4.4, "'Vals en la menor. Al llegar al final, volver al principio.' Debajo, en lápiz: 'Hoy no.'", 0.9)
	marca("libro_visitas", "libro_visitas", "papeles", "Firmar la despedida en el libro de visitas", 0.0, 32.6, "Última hoja, un solo renglón libre. Al firmar, todas las velas de la sala se inclinan hacia la salida.", 0.88)
	inscripcion("entrada", 3.4, -10.8, "Cartel de la entrada", "Esta noche se baila. Se ruega dejar los abrigos en el guardarropa, el apuro en la puerta y el mar afuera.")
	inscripcion("torre", -26.6, 8.0, "Marcas en la torre", "Cinco rayas en la piedra, cada una con su fecha. La sexta dice nada más: 'Acá prometió esperar.'")
	manada("pu_lacayos", ["lacayo_percha"], 4, 0.0, -30.0, 5.0)
	manada("pu_valses", ["pareja_vals"], 4, 5.0, 7.0, 4.0)
	manada("pu_orquesta", ["chelo_espada"], 3, -6.0, -2.0, 3.0)
	manada("pu_aranas", ["arana_caireles"], 2, 12.4, -19.0, 4.0)
	manada("pu_mayordomos", ["morsa_mayordomo"], 2, 0.0, 29.0, 3.4)
	manada("pu_cortinas", ["morena_cortina"], 3, -20.0, 30.0, 4.0)
	manada("pu_armarios", ["armario_ballenato"], 2, 27.0, 24.0, 4.0)
	recurso("esencia", 34.0, -4.0)
	recurso("mineral", -30.0, 24.0)
	cofre("raro", 5.4, 39.0, 0.0, 0.88)
	zona_mision("pu_palacio", "El Palacio de la Última Pieza", 46.0)

## Carpa hecha con un mantel de gala: cuatro parantes, cumbrera y puntilla. Abierta al frente.
func _carpa_pu(dx: float, dz: float, rumbo: float, w: float, d: float, color: String) -> void:
	var t := Node3D.new()
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		t.add_child(kit.block(Vector3(0.18, 3.1, 0.18), "madera_viga", Vector3(s.x * w * 0.5, -0.6, s.y * d * 0.5)), true)
	t.add_child(_pintar_pu(kit.gable(w + 0.8, d + 0.9, 1.5, "tela", Vector3(0, 2.4, 0)), color), true)
	for s: float in [-1.0, 1.0]:
		for i in int(w / 0.5):
			t.add_child(_pintar_pu(kit.box(Vector3(0.36, 0.34, 0.05), "tela", Vector3((i + 0.5) * w / int(w / 0.5) - w * 0.5, 2.12, s * (d * 0.5 + 0.38))), "encaje"), true)
	t.add_child(_pintar_pu(kit.box(Vector3(w, 2.6, 0.08), "tela", Vector3(0, -0.1, d * 0.5)), color), true)
	t.add_child(kit.solid(Vector3(w, 2.4, 0.2), Vector3(0, 0, d * 0.5)), true)
	_armazon_ao(t, dx, dz, rumbo)

func pu_campamento() -> void:
	giro = 0.0
	# Los que esperan que termine el baile. Todo lo que hay acá salió del palacio con la marea.
	_sin_pasto(0, 0, 16.0)
	# El tablero de mareas de Gaspar, con la regla que mide el agua, y la mesa de remates.
	var tablero := Node3D.new()
	for s: float in [-1.0, 1.0]:
		tablero.add_child(kit.block(Vector3(0.26, 4.6, 0.26), "madera_viga", Vector3(s * 2.3, -0.7, 0)), true)
	tablero.add_child(kit.block(Vector3(4.9, 2.4, 0.16), "madera_tabla", Vector3(0, 0.9, 0)), true)
	for i in 6: # subió, bajó, subió… y la última fila en blanco
		tablero.add_child(kit.box(Vector3(4.3, 0.04, 0.05), "hierro", Vector3(0, 1.1 + i * 0.36, -0.1)), true)
		if i > 0:
			tablero.add_child(_pintar_pu(kit.box(Vector3(0.7 + 0.5 * absf(sin(i * 1.3)), 0.18, 0.04), "losa", Vector3(-1.2 + 0.4 * i, 1.18 + i * 0.36, -0.1)), "loza_azul" if i % 2 == 0 else "coral"), true)
	tablero.add_child(_pintar_pu(kit.gable(5.4, 1.2, 0.5, "madera_tabla", Vector3(0, 3.6, 0)), "terciopelo_azul"), true)
	_armazon_ao(tablero, 0, 2.4)
	var regla := Node3D.new()
	regla.add_child(kit.block(Vector3(0.3, 6.8, 0.3), "madera_viga", Vector3(0, -0.8, 0)), true)
	for i in 6:
		regla.add_child(_pintar_pu(kit.box(Vector3(0.34, 0.5, 0.34), "losa", Vector3(0, 0.2 + i, 0)), "loza" if i % 2 == 0 else "coral"), true)
	regla.add_child(_pintar_pu(kit.box(Vector3(1.4, 0.8, 0.04), "tela", Vector3(0.84, 5.0, 0)), "seda_verde"), true)
	_armazon_ao(regla, 3.8, 1.0)
	pon("mesa", -4.4, 1.6, 0.2)
	for i in 5: # copas y soperas con su precio
		_armazon_ao(_pintar_pu(kit.cylinder(0.07 + 0.03 * (i % 2), 0.13, 0.26, "hierro", Vector3.ZERO, 14), "plata" if i % 2 == 0 else "oro"), -5.0 + i * 0.3, 1.6 - i * 0.06, 0.0, 1.06)
	pon("baul", -6.2, 2.6, 0.8)
	# El palco de Matilde: el mismo donde estaba parada la noche que la sacaron.
	_carpa_pu(-13.0, -4.0, -PI * 0.5, 5.0, 4.0, "terciopelo")
	pon("silla", -11.6, -5.0, -1.2)
	pon("mesa", -12.6, -3.4, 0.3)
	pon("espejo", -14.0, -5.6, 1.2, 0.5)
	_perchero_pu(-12.4, -8.4, 0.2, ["raso", "encaje", "seda_verde"])
	# El taller de Teófilo, con todo lo que tuvo cuerdas.
	_carpa_pu(13.0, -5.0, PI * 0.5, 5.4, 4.4, "seda_verde")
	pon("banco_carpintero", 12.4, -5.6, -PI * 0.5)
	_armazon_ao(_arpa_pu(), 13.4, -1.0, -0.7)
	_armazon_ao(_arpa_pu(), 15.8, 0.2, 0.9)
	pon("estanteria", 13.6, -8.6, PI)
	# La cocina de Eufemia y la mesa larga.
	fogata(7.6, 8.6)
	pon("olla", 9.4, 9.6, 0.4)
	pon("olla", 9.0, 7.0, 1.7, 0.8)
	for i in 3:
		pon("mesa", 3.4 + i * 0.1, 10.8 + i * 1.85, PI * 0.5)
		for s: float in [-1.0, 1.0]:
			pon("silla", 3.5 + s * 1.2, 10.8 + i * 1.85, s * PI * 0.5 + 0.2 * sin(i * 3.0 + s))
	_pila_pm(11.4, 10.6, 7, 0.34, 0.1, "marmol_aguja")
	_pila_pm(12.2, 9.4, 12, 0.3, 0.1, "marmol_aguja")
	pon("estante", 12.0, 12.6, -0.7)
	pon("costal", 10.4, 12.8, 0.5)
	# La campana de Berta cuelga de su cabria sobre la pileta donde la prueba.
	var cabria := Node3D.new()
	for i in 3:
		var a := TAU * i / 3.0
		_soga_pm(cabria, Vector3(sin(a) * 3.0, -0.5, cos(a) * 3.0), Vector3(-sin(a) * 0.2, 5.4, -cos(a) * 0.2), 0.26, "madera_viga")
	_soga_pm(cabria, Vector3(0, 3.4, 0), Vector3(0, 5.2, 0), 0.08)
	cabria.add_child(kit.cylinder(1.0, 0.55, 2.0, "bronce", Vector3(0, 1.3, 0), 14), true)
	cabria.add_child(kit.cylinder(1.12, 1.12, 0.2, "hierro", Vector3(0, 1.24, 0), 14), true)
	cabria.add_child(kit.cylinder(0.55, 0.1, 0.24, "hierro", Vector3(0, 3.28, 0), 14), true)
	for i in 3:
		var a := TAU * (i + 0.5) / 3.0
		var ojo := _pintar_pu(kit.cylinder(0.24, 0.24, 0.1, "cristal", Vector3(sin(a) * 0.78, 2.3, cos(a) * 0.78), 14), "agua")
		ojo.rotation = Vector3(PI * 0.5, a, 0)
		cabria.add_child(ojo, true)
	cabria.add_child(kit.solid(Vector3(1.8, 2.4, 1.8), Vector3(0, 1.0, 0)), true)
	_armazon_ao(cabria, -10.0, 9.0, 0.4)
	var pileta := Node3D.new()
	for i in 10:
		var a := TAU * i / 10.0
		var tabla := kit.box(Vector3(1.02, 1.1, 0.14), "madera_tabla", Vector3(sin(a) * 1.5, -0.4, cos(a) * 1.5))
		tabla.rotation.y = a
		pileta.add_child(tabla, true)
	pileta.add_child(_pintar_pu(kit.cylinder(1.46, 1.46, 0.9, "cristal", Vector3(0, -0.4, 0), 14), "agua"), true)
	pileta.add_child(kit.solid(Vector3(2.4, 0.7, 2.4)), true)
	_armazon_ao(pileta, -10.0, 9.0)
	pon("barril", -13.6, 8.0)
	pon("caja", -13.2, 10.4, 0.5)
	# Los catres y las luces.
	_carpa_pu(0.6, -13.6, PI, 6.4, 4.2, "lino")
	pon("cama", -1.2, -13.4)
	pon("cama", 1.2, -13.4)
	for q: Vector2 in [Vector2(-7.0, -8.0), Vector2(7.4, -9.0), Vector2(-5.4, 7.6), Vector2(6.6, 3.8), Vector2(0.4, 19.0)]:
		farol(q.x, q.y)
	banderines(Vector3(-11.0, 2.6, -1.5), Vector3(3.8, 5.4, 1.0), 9)
	banderines(Vector3(3.8, 5.4, 1.0), Vector3(10.8, 2.6, -2.3), 6)
	plantas(["juncos", "pasto_a", "helecho"], 12, 17.0, 20.0, 0.8, 1.2)
	for q: Array in [["salon_palco", -10.4, -4.0, -14, -4], ["salon_silla", -10.2, -6.4, 0, -20], ["salon_tablero", 0.0, 0.8, 0, 3], ["salon_remate", -4.4, 0.4, -4.4, 2], ["salon_regla", 4.8, 0.0, 3.8, 1],
			["salon_taller", 11.0, -5.6, 14, -5.6], ["salon_arpa", 12.0, -0.2, 13.4, -1], ["salon_fogon", 6.0, 7.6, 7.6, 8.6], ["salon_ollas", 8.0, 10.6, 9.4, 9.6], ["salon_mesa", 1.4, 12.6, 4, 12.6],
			["salon_cabria", -7.4, 8.4, -10, 9], ["salon_barril", -12.4, 11.8, -13.2, 10.4], ["salon_orilla", 1.6, 19.6, 4, 40], ["salon_catre", 0.0, -10.6, 0, -14]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("matilde", -10.4, -4.0)
	_vecino("teofilo", 11.0, -5.6)
	_vecino("eufemia", 6.0, 7.6)
	_vecino("berta", -7.4, 8.4)
	_vecino("gaspar", 0.0, 0.8)
	inscripcion("tabla", 2.4, 16.8, "Cartel del campamento", "Objetos recuperados del palacio. Si reconoce el suyo, lléveselo. Si reconoce el de la reina, déjelo donde está.")
	recurso("madera", -17.0, 2.0)
	recurso("hierba", 17.0, 8.0)
	cofre(premio(2), 16.6, -9.4, -1.0)
	zona_mision("pu_campamento", "El Campamento de los Invitados", 20.0)

func pu_embarcadero() -> void:
	giro = 0.4
	# Acá bajaban de las góndolas. El muelle sigue entero; los que venían, no volvieron a venir.
	for i in 6:
		_bloque_cf(Vector3(3.06, 1.9, 3.0), "losa" if i % 2 == 0 else "losa_rota", -11.0 + i * 3.0, 0.0, 0.0, 1.2)
	for i in 3:
		_bloque_cf(Vector3(3.0, 1.9, 3.02), "losa_rota", 4.0, -3.0 - i * 3.0, 0.0, 1.2)
	for i in 2: # los escalones que bajan al agua
		_bloque_cf(Vector3(0.6, 1.55 - i * 0.2, 3.0), "piedra_tallada", -12.8 - i * 0.6, 0.0, 0.0, 1.2)
	var bolardo := Node3D.new()
	bolardo.add_child(kit.cylinder(0.26, 0.22, 2.2, "madera_viga", Vector3(0, -0.6, 0), 8), true)
	bolardo.add_child(_aro_pu(0.3, 0.06, "lino", Vector3(0, 1.2, 0)), true)
	bolardo.add_child(_pintar_pu(kit.cylinder(0.32, 0.1, 0.3, "oro", Vector3(0, 1.56, 0), 14), "oro_verde"), true)
	bolardo.add_child(kit.solid(Vector3(0.44, 2.2, 0.44), Vector3(0, -0.6, 0)), true)
	for q: Vector2 in [Vector2(-10.0, 2.2), Vector2(-4.0, 2.2), Vector2(2.0, 2.2), Vector2(6.0, -4.0)]:
		_armazon_ao(bolardo.duplicate() as Node3D, q.x, q.y)
	_armazon_ao(bolardo, 6.0, -10.0)
	pon("barca", -7.0, 3.6, PI * 0.5 + 0.1, 1.2, 0.0)
	pon("barca", 7.6, -7.0, 0.2, 1.2, 0.0)
	var dada_vuelta := pon("barca", -1.0, 6.4, 1.1, 1.1, 0.86)
	dada_vuelta.rotation.z = PI
	# La carroza de la reina: una vieira con ruedas, clavada de costado.
	var carroza := Node3D.new()
	carroza.add_child(_pintar_pu(kit.box(Vector3(2.0, 0.9, 2.6), "madera_tabla", Vector3(0, 0.6, 0)), "nacar"), true)
	carroza.add_child(_pintar_pu(kit.box(Vector3(1.6, 0.3, 0.9), "tela", Vector3(0, 1.5, 0.6)), "terciopelo"), true)
	var respaldo := _concha_pu(2.3, "nacar", "coral")
	respaldo.position = Vector3(0, 1.3, 1.3)
	carroza.add_child(respaldo, true)
	for q: Vector2 in [Vector2(-1.1, -1.0), Vector2(1.1, -1.0), Vector2(-1.1, 1.0), Vector2(1.1, 1.0)]:
		carroza.add_child(_aro_pu(0.72, 0.09, "oro_verde", Vector3(q.x, 0.6, q.y), Vector3(0, 0, PI * 0.5)), true)
		for i in 3:
			_sesgo_pm(carroza, Vector3(0.07, 1.4, 0.07), "bronce", Vector3(q.x, 0.6, q.y), Vector3(i * PI / 3.0, 0, 0))
	_soga_pm(carroza, Vector3(0, 0.8, -1.2), Vector3(0, 0.3, -3.8), 0.16, "madera_viga")
	carroza.add_child(kit.solid(Vector3(2.2, 2.0, 2.8)), true)
	carroza.rotation.z = 0.12
	_armazon_ao(carroza, 10.6, 3.0, -0.7)
	# El arco por donde se entraba, con los faroles de la fila.
	for s: float in [-1.0, 1.0]:
		_armazon_ao(_columna_pu(4.4, 0.42), 4.0 + s * 2.4, -12.4)
		farol(-7.0 + s * 3.0, -2.4)
	var arco := _arcada_pu(4.8, 0.7)
	_armazon_ao(arco, 4.0, -12.4, 0.0, 4.4)
	pon("escombros", -11.4, -7.0, 0.7)
	pon("columna_coral", -13.0, 9.0, 0.4, 0.6)
	planta("juncos", 12.0, -9.0, 1.0)
	marca("pedazo_invitacion_1", "pedazo_invitacion", "papeles", "Juntar el pedazo de invitación", -4.0, -4.6, "'…tiene el honor de invitar a…' El nombre se lo llevó el agua, con mucho cuidado de no romper el resto.")
	marca("burbuja_aire_1", "burbuja_aire", "frascos", "Tapar la burbuja con el frasco", -10.4, 5.6, "Adentro se oye un compás de violín, clarito, y después alguien que tose.")
	marca("burbuja_aire_2", "burbuja_aire", "frascos", "Tapar la burbuja con el frasco", 2.0, 9.6, "Esta guarda una risa de mujer. Pesa más que las otras.")
	marca("burbuja_aire_3", "burbuja_aire", "frascos", "Tapar la burbuja con el frasco", 9.6, -2.4, "Un aplauso corto, de guantes mojados. Cabe justo.")
	manada("pu_espejos_n", ["lenguado_espejo"], 3, -4.0, 10.6, 3.6)
	manada("pu_espejos_s", ["lenguado_espejo"], 2, 11.0, -9.4, 2.6)
	manada("pu_caballitos", ["caballito_trono"], 2, -9.0, -7.6, 3.4)
	inscripcion("tabla", -1.0, -2.2, "Aviso del muelle", "Las góndolas esperan a sus dueños hasta el fin del baile. No se cobra estadía: nadie pensó que haría falta.")
	recurso("mineral", 13.0, 6.6)
	cofre(premio(2), 4.0, -8.8, 0.0, 0.7)
	zona_mision("pu_embarcadero", "El Embarcadero de Gala", 16.0)

func pu_guardarropa() -> void:
	giro = 0.9
	# Se fueron en seis horas y sin abrigo. El ropero quedó más grande que la casa donde estaba.
	_sin_pasto(0, 0, 13.0)
	var ropero := Node3D.new()
	ropero.add_child(_pintar_pu(kit.box(Vector3(8.0, 1.0, 4.4), "madera_tabla", Vector3(0, -0.7, 0)), "nogal"), true)
	ropero.add_child(kit.solid(Vector3(8.0, 1.0, 4.4), Vector3(0, -0.7, 0)), true)
	for q: Array in [[Vector3(8.0, 6.4, 0.3), Vector3(0, 0.3, 2.05)], [Vector3(0.3, 6.4, 4.4), Vector3(-3.85, 0.3, 0)], [Vector3(0.3, 6.4, 4.4), Vector3(3.85, 0.3, 0)], [Vector3(8.4, 0.4, 4.8), Vector3(0, 6.7, 0)]]:
		ropero.add_child(_pintar_pu(kit.box(q[0], "madera_tabla", q[1]), "caoba"), true)
		ropero.add_child(kit.solid(q[0], q[1]), true)
	ropero.add_child(_pintar_pu(kit.box(Vector3(9.0, 0.36, 5.2), "madera_tabla", Vector3(0, 7.1, 0)), "nogal"), true)
	var copete := _concha_pu(1.7, "nogal", "caoba")
	copete.position = Vector3(0, 7.59, -1.9)
	ropero.add_child(copete, true)
	for s: float in [-1.0, 1.0]: # las dos hojas, abiertas de par en par
		var hoja := Node3D.new()
		hoja.add_child(_pintar_pu(kit.box(Vector3(3.7, 6.2, 0.2), "madera_tabla", Vector3(-s * 1.85, 0, 0)), "caoba"), true)
		hoja.add_child(_pintar_pu(kit.box(Vector3(2.5, 4.4, 0.26), "hielo", Vector3(-s * 1.85, 0.9, 0)), "azogue"), true)
		hoja.add_child(_pintar_pu(kit.box(Vector3(0.12, 0.7, 0.4), "oro", Vector3(-s * 3.4, 2.7, 0)), "oro"), true)
		hoja.add_child(kit.solid(Vector3(3.7, 6.2, 0.2), Vector3(-s * 1.85, 0, 0)), true)
		hoja.position = Vector3(s * 3.8, 0.35, -2.25)
		hoja.rotation.y = -s * (1.9 if s > 0.0 else 2.2)
		ropero.add_child(hoja, true)
	ropero.add_child(kit.box(Vector3(7.5, 0.16, 0.16), "bronce", Vector3(0, 5.7, 0.7)), true)
	for i in 8:
		var tapado := _abrigo_pu(["pano_negro", "terciopelo", "raso", "terciopelo_azul", "lino", "seda_verde", "pano_negro", "encaje"][i], 1.6 + 0.3 * sin(i * 2.0))
		tapado.scale = Vector3.ONE * 1.6
		tapado.position = Vector3(-3.15 + i * 0.9, 5.78, 0.7)
		tapado.rotation.y = 1.2 + 0.3 * sin(i * 1.7)
		ropero.add_child(tapado, true)
	_armazon_ao(ropero, 0, 9.0)
	_bloque_cf(Vector3(5.0, 0.7, 0.8), "piedra_tallada", 0, 6.4, 0.0, 0.52) # el peldaño del ropero
	# Los percheros de la fila, cada uno como lo dejó la corriente.
	_perchero_pu(-9.0, 2.6, 1.3, ["pano_negro", "terciopelo_azul", "lino", "pano_negro"])
	_perchero_pu(-6.2, -5.4, 0.4, ["raso", "terciopelo", "pano_negro", "seda_verde", "lino"])
	_perchero_pu(1.4, -9.6, -0.2, ["terciopelo_azul", "encaje", "pano_negro"])
	_perchero_pu(8.6, -4.6, -0.9, ["pano_negro", "raso", "terciopelo_azul", "terciopelo"])
	# El mostrador con las chapas numeradas y la montaña de sombreros.
	_bloque_cf(Vector3(4.6, 1.6, 0.9), "madera_tabla", 9.2, 3.4, -1.2, 0.55)
	for i in 4:
		_armazon_ao(_pintar_pu(kit.cylinder(0.11, 0.11, 0.04, "oro", Vector3.ZERO, 14), "oro_verde"), 9.2 - 0.36 * (i - 1.5), 3.4 - 0.93 * (i - 1.5), 0.0, 1.04)
	for q: Array in [[4.6, -3.0, 0.0, "pano_negro"], [5.3, -2.5, 0.0, "terciopelo"], [4.9, -2.2, 0.0, "lino"], [4.9, -2.6, 0.34, "terciopelo_azul"]]:
		var galera := Node3D.new()
		galera.add_child(_pintar_pu(kit.cylinder(0.42, 0.42, 0.06, "tela", Vector3(0, -0.02, 0), 14), q[3]), true)
		galera.add_child(_pintar_pu(kit.cylinder(0.23, 0.27, 0.42, "tela", Vector3(0, 0.02, 0), 14), q[3]), true)
		_armazon_ao(galera, q[0], q[1], q[0], q[2])
	farol(-3.6, 3.2)
	farol(5.6, 5.0)
	pon("baul", -11.6, -3.0, 0.7)
	pon("maniqui_base", -2.6, -1.2)
	pon("maniqui_poste", -2.6, -1.2)
	plantas(["juncos", "helecho"], 8, 13.0, 15.0, 0.8, 1.1)
	marca("pedazo_invitacion_2", "pedazo_invitacion", "papeles", "Juntar el pedazo de invitación", 7.6, 1.6, "'…al baile de esta noche, que durará…' Falta justo la parte que importaba.")
	marca("abrigo_abuelo", "abrigo_abuelo", "carga", "Buscar en el abrigo con olor a resina", -4.6, -3.8, "En el bolsillo de adentro hay una cuerda de violonchelo enrollada y un boleto de ida. De vuelta, ninguno.")
	manada("pu_perchas", ["lacayo_percha"], 3, -4.0, -11.6, 3.0)
	manada("pu_roperos", ["armario_ballenato"], 2, 11.4, -9.0, 3.0)
	manada("pu_faldas", ["medusa_mirinaque"], 3, -11.0, 7.6, 3.0)
	inscripcion("tabla", 6.6, 1.0, "Reglamento del guardarropa", "Sin chapa no hay abrigo. Sin abrigo, el invitado puede volver a la pista, donde hace calor.")
	recurso("madera", 12.6, 6.4)
	cofre("raro", 2.6, 9.8, 0.0, 0.32)
	zona_mision("pu_guardarropa", "El Guardarropa de los Ausentes", 16.0)

func pu_barca() -> void:
	giro = 0.0
	# La barca de la orquesta, varada con la proa en la arena y la popa en el agua. Desde acá se fueron, y acá dejaron las partituras.
	_sin_pasto(0, 0, 10.0)
	for q: Array in [[Vector3(12.0, 2.4, 6.0), 0.0], [Vector3(1.6, 2.4, 4.8), -6.7], [Vector3(1.4, 2.5, 3.2), -8.1], [Vector3(1.6, 2.4, 4.8), 6.7], [Vector3(1.4, 2.5, 3.2), 8.1]]:
		_fijo(kit.block(q[0], "madera_viga"), Vector3(q[1], -1.5, 0), 0.0, "Casco")
	for s: float in [-1.0, 1.0]:
		_fijo(_pintar_pu(kit.box(Vector3(12.0, 0.22, 0.2), "bronce"), "oro_verde"), Vector3(0, 0.6, s * 3.06), 0.0, "Regala")
		var voluta := Node3D.new()
		voluta.add_child(_pintar_pu(kit.box(Vector3(0.5, 2.8, 0.5), "madera_tabla"), "caoba"), true)
		voluta.add_child(_aro_pu(0.5, 0.16, "oro", Vector3(-s * 0.1, 3.0, 0), Vector3(PI * 0.5, 0, 0)), true)
		_fijo(voluta, Vector3(s * 8.4, 0.8, 0), 0.0, "Voluta")
	for i in 2:
		_fijo(kit.block(Vector3(2.4, 1.2 + i * 0.3, 0.6), "madera_tabla"), Vector3(-2.0, -0.9, -3.9 + i * 0.6), 0.0, "Escalon")
	# La concha acústica y el clave que quedó abierto.
	_fijo(_concha_pu(4.8, "nacar", "loza_azul"), Vector3(1.0, 1.24, 2.5), 0.0, "Concha")
	var clave := Node3D.new()
	clave.add_child(_pintar_pu(kit.box(Vector3(2.0, 0.34, 1.1), "madera_tabla", Vector3(0, 0.7, 0)), "laca"), true)
	clave.add_child(_pintar_pu(kit.box(Vector3(1.8, 0.05, 0.3), "colmillo", Vector3(0, 0.99, -0.66)), "marfil"), true)
	clave.add_child(_pintar_pu(kit.box(Vector3(2.0, 0.3, 0.36), "madera_tabla", Vector3(0, 0.7, -0.7)), "laca"), true)
	for i in 9:
		clave.add_child(_pintar_pu(kit.box(Vector3(0.09, 0.05, 0.18), "madera_tabla", Vector3(-0.8 + i * 0.2, 1.03, -0.6)), "laca"), true)
	var tapa := _pintar_pu(kit.box(Vector3(2.0, 1.1, 0.06), "madera_tabla", Vector3(0, 1.02, 0.52)), "laca")
	tapa.rotation.x = 0.3
	clave.add_child(tapa, true)
	for q: Vector2 in [Vector2(-0.85, -0.6), Vector2(0.85, -0.6), Vector2(-0.85, 0.4), Vector2(0.85, 0.4)]:
		clave.add_child(_pintar_pu(kit.cylinder(0.05, 0.09, 0.72, "oro", Vector3(q.x, 0, q.y), 8), "oro"), true)
	clave.add_child(kit.solid(Vector3(2.0, 1.0, 1.4), Vector3(0, 0, -0.15)), true)
	_fijo(clave, Vector3(3.6, 0.9, 0.4), 0.3, "Clave")
	_fijo(_arpa_pu(), Vector3(-4.6, 0.9, 1.6), 0.5, "Arpa")
	for q: Array in [[-3.2, 0.0, 0.3], [-1.4, 0.9, 0.0], [0.8, 0.9, -0.1], [2.0, -1.4, 0.5]]:
		_posa_pm("silla", 0, 0, q[0], q[1], q[2], 1.0, 0.9)
	# El palo de los faroles.
	_fijo(kit.block(Vector3(0.3, 7.0, 0.3), "madera_viga"), Vector3(-6.6, 0.4, 1.4), 0.0, "Palo")
	banderines(Vector3(-6.6, 7.2, 1.4), Vector3(8.4, 4.2, 0), 12)
	brillo(1.0, 0.0, 3.4, 2.0, 12.0, Color("ffd9a0"))
	pon("escombros", -11.0, 4.0, 0.5)
	pon("ofrenda_mar", 10.4, -8.6, 0.8, 0.7)
	pon("columna_coral", 11.8, 6.0, 0.4, 0.7)
	for i in 5:
		planta("juncos", 8.0 + i * 1.3, 9.6 - 0.8 * i, 1.0, -0.05)
	farol(-5.4, -5.0)
	marca("atril_1", "atril_orquesta", "papeles", "Leer el atril del primer violín", -3.0, -1.4, "'Vals en la menor.' En la última página, con otra tinta: 'Al compás 32, dejar de tocar. Todos. Sin mirarla.'", 0.9 - _cota(-3.0, -1.4))
	marca("atril_2", "atril_orquesta", "papeles", "Leer el atril de la flauta", 0.4, -1.9, "'Si frenamos juntos, no puede echarle la culpa a ninguno.' Hay once firmas y una mancha de sal.", 0.9 - _cota(0.4, -1.9))
	manada("pu_gramofonos", ["nautilo_gramofono"], 3, -8.6, -8.4, 3.4)
	manada("pu_claves", ["langosta_clavecin"], 2, 4.0, -10.6, 3.4)
	manada("pu_chelos", ["chelo_espada"], 2, -10.6, 9.0, 3.0)
	inscripcion("tabla", -4.0, -4.6, "Chapa de la barca", "Orquesta de Su Majestad. Doce músicos, un repertorio, ningún descanso.")
	recurso("madera", 3.0, 11.0)
	cofre(premio(2), 5.6, 1.8, 0.2, 0.9 - _cota(5.6, 1.8))
	zona_mision("pu_barca", "La Barca de la Orquesta", 16.0)

## Caballito de calesita ensartado en su caño; `alto` es a cuánto quedó del piso.
func _corcel_pu(color: String, alto: float) -> Node3D:
	var c := Node3D.new()
	c.add_child(kit.cylinder(0.05, 0.05, 4.4, "bronce", Vector3.ZERO, 8), true)
	c.add_child(_pintar_pu(kit.box(Vector3(0.46, 0.56, 1.3), "madera_tabla", Vector3(0, alto, 0)), color), true)
	_soga_pm(c, Vector3(0, alto + 0.3, -0.5), Vector3(0, alto + 1.1, -0.9), 0.32, "madera_tabla")
	_pintar_pu(c.get_child(-1) as MeshInstance3D, color)
	c.add_child(_pintar_pu(kit.box(Vector3(0.26, 0.3, 0.62), "madera_tabla", Vector3(0, alto + 0.94, -1.12)), color), true)
	c.add_child(_pintar_pu(kit.box(Vector3(0.1, 0.8, 0.2), "tela", Vector3(0, alto + 0.44, -0.52)), "oro"), true)
	c.add_child(_pintar_pu(kit.box(Vector3(0.54, 0.14, 0.5), "tela", Vector3(0, alto + 0.5, 0.05)), "terciopelo"), true)
	for i in 3: # la cola de pez, enroscada
		_sesgo_pm(c, Vector3(0.34 - i * 0.08, 0.6, 0.2), "bronce", Vector3(0, alto + 0.1 - i * 0.22, 0.78 + 0.2 * sin(i * 1.4)), Vector3(0.9 - i * 0.7, 0, 0))
		_pintar_pu(c.get_child(-1).get_child(0) as MeshInstance3D, color)
	c.add_child(kit.solid(Vector3(0.5, 1.4, 1.4), Vector3(0, alto - 0.2, 0)), true)
	return c

func pu_glorieta() -> void:
	giro = 0.0
	# La calesita de los chicos. El eje cedió y quedó toda ladeada, como una falda en pleno giro.
	_sin_pasto(0, 0, 9.0)
	_fijo(_disco_pu(7.6, 1.3, "losa_rota"), Vector3(0, -1.2, 0), 0.0, "Vereda")
	var calesita := Node3D.new()
	calesita.add_child(_disco_pu(6.4, 1.6, "madera_tabla", Vector3(0, -1.2, 0)), true)
	calesita.add_child(_aro_pu(6.4, 0.12, "oro_verde", Vector3(0, 0.36, 0)), true)
	calesita.add_child(_pintar_pu(kit.cylinder(1.1, 0.9, 4.8, "madera_tabla", Vector3(0, 0.3, 0), 14), "caoba"), true)
	calesita.add_child(kit.solid(Vector3(1.8, 4.8, 1.8), Vector3(0, 0.3, 0)), true)
	for i in 7: # espejos del eje
		var a := TAU * i / 7.0
		var luna := _pintar_pu(kit.box(Vector3(0.6, 1.8, 0.08), "hielo", Vector3(sin(a) * 1.02, 1.6, cos(a) * 1.02)), "azogue")
		luna.rotation.y = a
		calesita.add_child(luna, true)
	calesita.add_child(_pintar_pu(kit.cylinder(7.0, 0.3, 2.8, "tela", Vector3(0, 5.0, 0), 14), "lino"), true)
	calesita.add_child(_pintar_pu(kit.cylinder(6.9, 7.0, 0.5, "tela", Vector3(0, 4.55, 0), 14), "terciopelo"), true)
	for i in 14:
		var a := TAU * i / 14.0
		_soga_pm(calesita, Vector3(sin(a) * 6.95, 5.0, cos(a) * 6.95), Vector3(sin(a) * 0.3, 7.8, cos(a) * 0.3), 0.2, "tela")
		_pintar_pu(calesita.get_child(-1) as MeshInstance3D, "terciopelo" if i % 2 == 0 else "oro_verde")
	calesita.add_child(_pintar_pu(kit.cylinder(0.3, 0.05, 1.2, "oro", Vector3(0, 7.7, 0), 8), "oro"), true)
	for i in 8:
		var a := TAU * i / 8.0
		var corcel := _corcel_pu(["nacar", "loza_azul", "coral", "marfil"][i % 4], 0.9 + 0.35 * sin(i * 2.2))
		corcel.position = Vector3(sin(a) * 4.6, 0.38, cos(a) * 4.6)
		corcel.rotation.y = a + PI * 0.5
		calesita.add_child(corcel, true)
	calesita.rotation.z = 0.06
	_fijo(calesita, Vector3(0, 0.1, 0), 0.0, "Calesita")
	brillo(0, 0, 3.6, 2.0, 11.0, Color("ffc8a0"))
	# La boletería con forma de caracol y los bancos de los que miraban.
	var boleteria := Node3D.new()
	boleteria.add_child(_pintar_pu(kit.cylinder(1.2, 1.2, 2.9, "madera_tabla", Vector3(0, -0.5, 0), 14), "coral"), true)
	for i in 4:
		boleteria.add_child(_pintar_pu(kit.cylinder(1.5 - i * 0.36, 1.2 - i * 0.36, 0.5, "marmol_aguja", Vector3(0.1 * sin(i * 2.0), 2.36 + i * 0.44, 0.1 * cos(i * 2.0)), 14), "nacar" if i % 2 == 0 else "loza_azul"), true)
	boleteria.add_child(_pintar_pu(kit.box(Vector3(1.1, 0.9, 0.5), "obsidiana", Vector3(0, 1.1, -1.0)), "hueco"), true)
	boleteria.add_child(kit.box(Vector3(1.4, 0.1, 0.7), "bronce", Vector3(0, 1.02, -1.1)), true)
	boleteria.add_child(kit.solid(Vector3(2.0, 3.6, 2.0), Vector3(0, -0.5, 0)), true)
	_fijo(boleteria, Vector3(-9.4, _cota(-9.4, -7.0), -7.0), -2.2, "Boleteria")
	for q: Array in [[10.0, -3.0, 1.3], [9.6, 4.4, 1.9], [-10.4, 2.4, -1.4]]:
		_bloque_cf(Vector3(3.0, 1.0, 0.8), "piedra_tallada", q[0], q[1], q[2], 0.52)
	farol(6.4, -8.4)
	farol(-8.6, 6.0)
	pon("columna_coral", 11.6, 9.0, 0.7, 0.7)
	plantas(["juncos", "helecho", "pasto_a"], 9, 12.6, 15.0, 0.8, 1.1)
	marca("atril_3", "atril_orquesta", "papeles", "Leer el atril del organillo", 3.0, -9.4, "'Para los chicos, la misma pieza pero más ligera.' Al margen: 'A las once los acostamos y seguimos. Mañana se los explico.'")
	marca("cuchara_plata_5", "cuchara_plata", "herramientas", "Juntar la cuchara de plata", -7.4, -9.6, "Tiene grabado un caballito. Alguien le dio la sopa a un chico sin bajarlo de la calesita.")
	manada("pu_copas_c", ["copa_anemona"], 3, 11.0, -9.4, 3.0)
	manada("pu_polveras", ["globo_polvera"], 4, -6.0, 11.0, 3.4)
	manada("pu_bailarines", ["pareja_vals"], 2, 8.8, 9.8, 2.8)
	inscripcion("tabla", -7.0, -5.8, "Tarifa de la calesita", "Una vuelta: gratis. Dos vueltas: gratis. Bajarse: preguntar a Su Majestad.")
	recurso("esencia", -13.0, 8.0)
	cofre(premio(2), -12.6, -6.4, -1.0)
	zona_mision("pu_glorieta", "La Calesita Ladeada", 16.0)

func pu_colina() -> void:
	giro = -0.65
	# Los que se fueron volvían cada verano a sentarse acá, a escuchar de lejos. Cada silla es de alguien.
	_sin_pasto(0, 0, 12.0)
	for fila in 3:
		for i in 5 + fila * 2:
			var a := (i - (4 + fila * 2) * 0.5) * (0.3 - fila * 0.045)
			var r := 7.0 + fila * 2.4
			if (i + fila * 3) % 7 == 5: # la que se llevó el viento
				continue
			pon("silla", sin(a) * r, -6.0 + cos(a) * r, a + 0.12 * sin(i * 4.0 + fila))
			if (i + fila) % 4 == 0:
				_armazon_ao(_abrigo_pu(["lino", "terciopelo_azul", "raso"][fila], 0.6), sin(a) * (r + 0.28), -6.0 + cos(a) * (r + 0.28), a, 1.24)
	# La bocina con la que arrimaban la música.
	var bocina := Node3D.new()
	bocina.add_child(kit.block(Vector3(0.24, 3.0, 0.24), "madera_viga", Vector3(0, -0.6, 0)), true)
	var trompa := Node3D.new()
	trompa.add_child(_pintar_pu(kit.cylinder(0.12, 0.3, 1.2, "oro", Vector3.ZERO, 14), "oro_verde"), true)
	trompa.add_child(_pintar_pu(kit.cylinder(0.3, 1.1, 1.0, "oro", Vector3(0, 1.18, 0), 14), "oro"), true)
	trompa.add_child(_aro_pu(1.1, 0.07, "oro_verde", Vector3(0, 2.18, 0)), true)
	trompa.position = Vector3(0, 2.3, 0.5)
	trompa.rotation.x = -1.2
	bocina.add_child(trompa, true)
	_armazon_ao(bocina, 0, -6.4)
	# El mirador: una pared baja con la foto de cómo era.
	_bloque_cf(Vector3(7.0, 1.7, 0.7), "piedra_partida", 0.0, -9.4, 0.0, 0.8)
	_bloque_cf(Vector3(3.2, 1.5, 0.7), "piedra_partida", 5.0, -8.6, -0.5, 0.8)
	_armazon_ao(_columna_pu(3.4, 0.4), -4.4, -9.2)
	_armazon_ao(_columna_pu(3.4, 0.4, true), 7.4, -7.2)
	var estampa := Node3D.new() # el palacio entero, en relieve
	estampa.add_child(_pintar_pu(kit.box(Vector3(2.6, 1.5, 0.1), "marmol_aguja"), "loza"), true)
	estampa.add_child(_pintar_pu(kit.cylinder(0.5, 0.06, 0.5, "marmol_aguja", Vector3(0, 0.7, 0.04), 14), "loza_azul"), true)
	estampa.add_child(_pintar_pu(kit.box(Vector3(1.7, 0.5, 0.06), "marmol_aguja", Vector3(0, 0.22, 0.06)), "loza_azul"), true)
	estampa.add_child(_pintar_pu(kit.box(Vector3(0.18, 1.0, 0.06), "marmol_aguja", Vector3(-0.98, 0.22, 0.06)), "loza_azul"), true)
	_armazon_ao(estampa, 0.0, -9.4, 0.0, 0.88)
	fogata(11.6, -1.6)
	pon("mesa", -11.6, 0.6, 1.2)
	pon("frasco", -11.5, 0.3, 0.4, 1.0, 1.06)
	pon("velas", -11.7, 1.0, 0.0, 1.0, 1.06)
	pon("tienda_lona", -11.0, 7.4, 2.2)
	planta("sauce", 11.6, 8.0, 1.0, -0.05)
	planta("sauce", -12.6, -4.0, 0.9, -0.05)
	plantas(["pasto_a", "flor_a", "pasto_b"], 14, 11.0, 15.0, 0.8, 1.2)
	farol(5.4, -4.4)
	marca("pedazo_invitacion_3", "pedazo_invitacion", "papeles", "Juntar el pedazo de invitación", -7.4, 0.4, "'…hasta la última pieza.' Lo usaban de señalador en el libro de asistencia.")
	manada("pu_alfombras", ["raya_alfombra"], 3, -11.0, -8.6, 3.0)
	manada("pu_abanicos", ["pez_abanico"], 4, 10.8, -7.6, 3.4)
	manada("pu_biombos", ["biombo_caminante"], 2, 6.4, 11.6, 3.0)
	inscripcion("tabla", 2.4, -7.8, "Libro de asistencia", "Verano 1: ciento cuarenta. Verano 20: sesenta y dos. Verano 51: nueve. Verano 70: Matilde.")
	recurso("hierba", 13.0, 3.0)
	cofre(premio(2), -13.4, 3.6, 1.8)
	zona_mision("pu_colina", "La Colina de las Sillas", 16.0)

func pu_jardin() -> void:
	giro = 0.2
	# El laberinto de los novios: un caracol de coral recortado que se entra bailando y se sale mareado.
	_sin_pasto(0, 0, 13.0)
	for i in 34:
		var a := i * 0.36 if i < 14 else 5.04 + (i - 14) * 0.27
		var r := 3.6 + a * 0.72
		if i in [9, 22]: # dos portillos para los que se arrepienten
			continue
		var seto := Node3D.new()
		var largo := r * (0.38 if i < 14 else 0.29) + 0.2
		seto.add_child(_pintar_pu(kit.box(Vector3(largo, 1.9 + 0.12 * (i % 3), 0.7), "marmol_aguja", Vector3(0, -0.5, 0)), "coral"), true)
		seto.add_child(kit.solid(Vector3(largo, 2.0, 0.7), Vector3(0, -0.5, 0)), true)
		if i % 4 == 1: # recortes: bola y cono, una y una
			if i % 8 == 1:
				seto.add_child(_pintar_pu(kit.boulder(Vector3(1.0, 1.0, 1.0), "marmol_aguja", i, Vector3(0, 1.84, 0)), "coral"), true)
			else:
				seto.add_child(_pintar_pu(kit.cylinder(0.5, 0.06, 1.3, "marmol_aguja", Vector3(0, 1.38, 0), 14), "coral"), true)
		_armazon_ao(seto, sin(a) * r, cos(a) * r, a - atan(0.72 / r))
	# La pareja del centro.
	_bloque_cf(Vector3(2.6, 1.2, 2.6), "piedra_tallada", 0, 0, 0.3, 0.6)
	for s: float in [-1.0, 1.0]:
		pon("estatua_guardian" if s < 0.0 else "estatua_llorona", s * 0.62, 0, s * PI * 0.5 + 0.3, 1.0, 0.58)
	brillo(0, 0, 3.0, 1.6, 9.0, Color("ff9a90"))
	# Los arcos de la entrada y la reja que no cierra.
	_armazon_ao(_columna_pu(3.6, 0.36), 9.6, 8.0)
	_armazon_ao(_columna_pu(3.6, 0.36), 6.2, 10.8)
	_armazon_ao(_arcada_pu(4.4, 0.6), 7.9, 9.4, atan2(2.8, 3.4), 3.6)
	pon("reja_ornamental", 11.6, 6.0, 1.0)
	for q: Array in [[-11.0, -8.6, 0.8], [12.6, -5.0, 0.6], [-12.0, 7.0, 0.7]]:
		pon("columna_coral", q[0], q[1], q[0], q[2])
	pon("urna", 4.6, 12.0)
	pon("urna", 10.8, 9.6)
	farol(5.0, 13.4)
	marca("pedazo_invitacion_4", "pedazo_invitacion", "papeles", "Juntar el pedazo de invitación", 1.9, 1.9, "'Se ruega despedirse antes de salir.' Es la única línea subrayada.")
	marca("cuchara_plata_6", "cuchara_plata", "herramientas", "Juntar la cuchara de plata", -2.0, -1.8, "Estaba clavada en la tierra, de punta, como quien marca hasta dónde llegó.")
	manada("pu_faldas_j", ["medusa_mirinaque"], 3, -8.0, 11.6, 3.0)
	manada("pu_copas_j", ["copa_anemona"], 3, 11.0, -10.0, 3.0)
	manada("pu_pulpos_j", ["pulpo_candelabro"], 3, -12.8, -1.0, 2.8)
	inscripcion("tabla", 8.6, 11.8, "Instrucciones del laberinto", "Entrar de a dos. Si se pierden, bailen: la salida está siempre del lado del hombro izquierdo.")
	recurso("hierba", 1.0, -13.4)
	cofre(premio(2), -2.2, 1.6, -0.9)
	zona_mision("pu_jardin", "El Laberinto de los Novios", 16.0)

func pu_cocinas() -> void:
	giro = -0.5
	# Las cocinas estaban aparte, por el humo. Setenta años de vajilla sucia, apilada por si alguien vuelve a lavarla.
	_sin_pasto(0, 0, 12.0)
	var horno := Node3D.new()
	horno.add_child(kit.block(Vector3(6.4, 3.8, 3.4), "ladrillo_oscuro", Vector3(0, -0.8, 0)), true)
	horno.add_child(kit.box(Vector3(6.8, 0.36, 3.8), "piedra_tallada", Vector3(0, 2.9, 0)), true)
	horno.add_child(kit.block(Vector3(2.2, 5.4, 2.0), "ladrillo_oscuro", Vector3(1.4, 3.1, 0.4)), true)
	horno.add_child(kit.box(Vector3(2.6, 0.4, 2.4), "piedra_tallada", Vector3(1.4, 8.3, 0.4)), true)
	for s: float in [-1.0, 1.0]:
		horno.add_child(_pintar_pu(kit.box(Vector3(1.8, 1.4, 0.3), "obsidiana", Vector3(s * 1.6, 0.6, -1.6)), "hueco"), true)
		for i in 5: # el arco de cada boca
			var a := PI * (i + 0.5) / 5.0
			_sesgo_pm(horno, Vector3(0.7, 0.4, 0.5), "piedra_tallada", Vector3(s * 1.6 + cos(a) * 1.0, 2.0 + sin(a) * 0.6, -1.66), Vector3(0, 0, a - PI * 0.5))
	_armazon_ao(horno, 0, 9.0)
	humo(1.2, 9.2, 8.4, 18, 1.2)
	brillo(0, 6.6, 1.4, 1.4, 8.0, Color("ffb070"))
	# Torres de platos: algunas más altas que quien las mira.
	for q: Array in [[-7.6, 4.0, 22, 0.5], [-9.0, 2.4, 14, 0.46], [-6.4, 1.6, 27, 0.42], [7.8, 1.0, 19, 0.52], [9.4, 2.6, 25, 0.46], [8.4, -1.4, 9, 0.6]]:
		_pila_pm(q[0], q[1], q[2], q[3], 0.12, "marmol_aguja")
	for i in 6: # la torre que se vino abajo
		var plato := Node3D.new()
		plato.add_child(_pintar_pu(kit.cylinder(0.3, 0.52, 0.1, "marmol_aguja", Vector3(0, -0.05, 0), 14), "loza" if i % 2 == 0 else "loza_azul"), true)
		plato.rotation = Vector3(0.3 * sin(i * 2.0), 0, 0.3 * cos(i * 3.0))
		_armazon_ao(plato, 5.4 - i * 0.8, -4.4 + 0.7 * sin(i * 2.4), 0.0, 0.14)
	# La mesada larga, los ganchos con ollas y la pileta.
	for i in 3:
		pon("mesa", -2.4 + i * 1.9, 1.0, 0.0, 1.05)
	for q: Array in [["cuchillo", -2.6, 1.0, 0.5], ["cucharon", 0.0, 1.1, 1.2], ["frasco", 1.6, 0.9, 0.0]]:
		pon(q[0], q[1], q[2], q[3], 1.0, 1.12)
	var ganchos := Node3D.new()
	for s: float in [-1.0, 1.0]:
		ganchos.add_child(kit.block(Vector3(0.24, 4.2, 0.24), "madera_viga", Vector3(s * 3.4, -0.7, 0)), true)
	ganchos.add_child(kit.box(Vector3(7.2, 0.26, 0.26), "madera_viga", Vector3(0, 3.4, 0)), true)
	for i in 6: # cacerolas colgadas, de mayor a menor
		var r := 0.46 - i * 0.05
		ganchos.add_child(kit.box(Vector3(0.05, 0.5, 0.05), "hierro", Vector3(-2.7 + i * 1.08, 2.96, 0)), true)
		ganchos.add_child(_pintar_pu(kit.cylinder(r * 0.86, r, r * 1.1, "bronce", Vector3(-2.7 + i * 1.08, 3.0 - r * 1.1, 0), 14), "oro_verde" if i % 2 == 0 else "hierro"), true)
	_armazon_ao(ganchos, -0.4, -7.4, 0.2)
	pon("fuente", -9.6, -7.6, 0.4, 0.7)
	for q: Array in [["olla", 3.6, -9.6, 0.4], ["olla", 5.0, -8.8, 1.9], ["barril", 10.4, 6.0, 0.0], ["costal", 9.6, 7.4, 0.6], ["costal", 11.2, 7.4, 2.0], ["caja", -11.6, 6.4, 0.7]]:
		pon(q[0], q[1], q[2], q[3])
	farol(-4.6, 5.0)
	farol(4.8, 5.2)
	for q: Array in [[1, -9.4, 5.6, "Estaba debajo de un plato limpio. El único limpio."], [2, -4.4, -0.8, "Doblada por la mitad: alguien abrió un frasco apurado."],
			[3, 3.6, 3.4, "Sirve de péndulo, dice una nota atada. No dice para qué."], [4, 7.0, -7.2, "Todavía tiene gusto a sopa. Mejor no averiguar cuál."]]:
		marca("cuchara_plata_%d" % q[0], "cuchara_plata", "herramientas", "Juntar la cuchara de plata", q[1], q[2], q[3])
	manada("pu_soperas_n", ["cangrejo_sopera"], 4, -3.0, -11.4, 3.0)
	manada("pu_soperas_s", ["cangrejo_sopera"], 3, 11.4, -4.6, 2.8)
	manada("pu_mesas", ["tortuga_mesa"], 2, -11.8, -2.0, 2.6)
	manada("pu_pulpos_c", ["pulpo_candelabro"], 2, 8.6, 10.8, 2.6)
	inscripcion("tabla", -1.6, 4.4, "Pizarra de las cocinas", "Menú de hoy: sopa. Menú de mañana: sopa. Que nadie le diga a la reina que se terminó lo otro.")
	recurso("mineral", 1.0, -13.4)
	cofre(premio(2), -12.0, 8.0, 2.2)
	zona_mision("pu_cocinas", "Las Cocinas de la Loza Eterna", 15.0)


# --- El Alcázar Repartido (Archipiélago): un castillo cortado en cuatro con la isla y todo, cosido de noche con puentes ---

const PISO_RP := 20.5 ## altura del piso alto del Indiviso: de ahí cuelgan los puentes, también los que arma otra cabecera

func _pintar_rp(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = REPARTO._material(color, REPARTO.LUCES, REPARTO.PINTURAS, "reparto_")
	return mi

func _caja_rp(size: Vector3, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_rp(kit.box(size, "madera_tabla", at), color)

## Muro del castillo de `a` a `b`, almenado, que en `b` termina en el corte limpio de la sierra. Solo con giro 0.
func _muro_rp(a: Vector2, b: Vector2, techo: float, vanos := []) -> void:
	_pared_cf(a, b, techo, vanos, false)
	_almenas_cf(a, b, techo)
	var base := _cota(b.x, b.y) - 1.0
	var tapa := Node3D.new()
	tapa.add_child(_caja_rp(Vector3(0.2, techo + 0.8 - base, 1.86), "corte_piedra"), true)
	for i in 7: # los dientes de la sierra quedaron marcados
		_sesgo_pm(tapa, Vector3(0.24, 0.07, 1.8), "piedra_partida", Vector3(0.02, 1.6 + i * (techo - base - 1.6) / 7.0, 0), Vector3(0.22, 0, 0))
	var sigue := (b - a).normalized()
	_fijo(tapa, Vector3(b.x + sigue.x * 0.02, base, b.y + sigue.y * 0.02), atan2(-sigue.y, sigue.x), "Corte")

## Raya de tiza de `a` a `b`, pegada al suelo. Solo con giro 0.
func _raya_rp(a: Vector2, b: Vector2, ancho := 0.34) -> void:
	var n := maxi(1, int(a.distance_to(b) / 2.0))
	for i in n:
		var de := a.lerp(b, float(i) / n)
		var hasta := a.lerp(b, float(i + 1) / n)
		var p0 := Vector3(de.x, _cota(de.x, de.y), de.y)
		var p1 := Vector3(hasta.x, _cota(hasta.x, hasta.y), hasta.y)
		var tira := Node3D.new()
		var largo := p0.distance_to(p1)
		tira.add_child(_caja_rp(Vector3(ancho, 0.14, largo + 0.1), "tiza", Vector3(0, -0.08, largo * 0.5)), true)
		_fijo(tira, p0, atan2(p1.x - p0.x, p1.z - p0.z), "Tiza")
		tira.rotation.x = -asin((p1.y - p0.y) / largo)

## Baldosas grandes de salón a ras del suelo, de `a` a `b`, cortadas derecho en el borde.
func _baldosas_rp(a: Vector2, b: Vector2, paso := 3.6) -> void:
	var n := Vector2i(((b - a) / paso).round())
	var lado := (b - a) / Vector2(n)
	for j in n.y:
		for i in n.x:
			var en := a + lado * Vector2(i + 0.5, j + 0.5)
			var losa := _bloque_cf(Vector3(lado.x - 0.06, 0.5, lado.y - 0.06), "losa" if (i + j) % 2 == 0 else "marmol_aguja", en.x, en.y, 0.0, 0.44)
			losa.rotation.z = atan((_cota(en.x + 1.5, en.y) - _cota(en.x - 1.5, en.y)) / 3.0) # acostada sobre la cuesta
			losa.rotation.x = -atan((_cota(en.x, en.y + 1.5) - _cota(en.x, en.y - 1.5)) / 3.0)

## Media campana en su horca: seis duelas de bronce y del otro lado, nada. El corte mira a −Z.
func _media_campana_rp(dx: float, dz: float, rumbo: float) -> void:
	var horca := Node3D.new()
	for s: float in [-1.0, 1.0]:
		horca.add_child(kit.block(Vector3(0.26, 3.9, 0.26), "madera_viga", Vector3(s * 1.1, -0.6, 0)), true)
		_sesgo_pm(horca, Vector3(0.16, 1.1, 0.16), "madera_viga", Vector3(s * 0.78, 2.9, 0), Vector3(0, 0, s * 0.8))
	horca.add_child(kit.box(Vector3(2.8, 0.28, 0.32), "madera_viga", Vector3(0, 3.3, 0)), true)
	horca.add_child(kit.box(Vector3(0.12, 0.5, 0.12), "hierro", Vector3(0, 2.86, 0.06)), true)
	for i in 6:
		var a := PI * (i + 0.5) / 6.0 - PI * 0.5
		for q: Array in [[0.46, 1.9, 0.95, 0.24], [0.6, 1.56, 0.4, 0.5]]:
			var duela := Node3D.new()
			duela.position = Vector3(sin(a) * q[0], q[1], cos(a) * q[0])
			duela.rotation.y = a
			_sesgo_pm(duela, Vector3(q[0] * 0.56, q[2], 0.08), "bronce", Vector3(0, q[2] * 0.5, 0), Vector3(-q[3], 0, 0))
			_pintar_rp(duela.get_child(-1).get_child(0) as MeshInstance3D, "laton")
			horca.add_child(duela, true)
	horca.add_child(_caja_rp(Vector3(0.8, 0.12, 0.46), "laton", Vector3(0, 2.78, 0.2)), true)
	horca.add_child(kit.box(Vector3(0.05, 1.1, 0.05), "hierro", Vector3(0, 1.72, 0.1)), true)
	horca.add_child(kit.cylinder(0.09, 0.09, 0.26, "hierro", Vector3(0, 1.5, 0.1), 8), true)
	_armazon_ao(horca, dx, dz, rumbo)

## Media mesa: dos patas, un corte claro y un barril que hace de las otras dos. El corte mira a +X.
func _media_mesa_rp(dx: float, dz: float, rumbo: float) -> void:
	var mesa := Node3D.new()
	mesa.add_child(_caja_rp(Vector3(1.7, 0.12, 1.6), "roble", Vector3(0, 0.82, 0)), true)
	mesa.add_child(_caja_rp(Vector3(0.05, 0.13, 1.61), "corte", Vector3(0.85, 0.815, 0)), true)
	mesa.add_child(_caja_rp(Vector3(1.4, 0.14, 0.1), "roble", Vector3(-0.1, 0.69, 0)), true)
	for s: float in [-1.0, 1.0]:
		mesa.add_child(_caja_rp(Vector3(0.14, 0.92, 0.14), "roble", Vector3(-0.68, -0.09, s * 0.62)), true)
	mesa.add_child(_pintar_rp(kit.cylinder(0.3, 0.27, 0.9, "madera_tabla", Vector3(0.44, -0.08, 0), 14), "gris"), true)
	mesa.add_child(kit.solid(Vector3(1.7, 0.94, 1.6)), true)
	# Media torta, tapada a medias.
	for i in 4:
		var a := PI * (i + 0.5) / 4.0 + PI * 0.5
		_sesgo_pm(mesa, Vector3(0.26, 0.2, 0.2), "tela", Vector3(-0.3 + cos(a) * 0.13, 1.04, sin(a) * 0.13), Vector3(0, -a, 0))
		_pintar_rp(mesa.get_child(-1).get_child(0) as MeshInstance3D, "bizcocho" if i % 2 == 0 else "crema")
	_armazon_ao(mesa, dx, dz, rumbo)

## Un renglón del testamento, grabado en la baldosa que le tocó a cada cuarto.
func _renglon_rp(id: String, dx: float, dz: float, titulo_: String, texto: String) -> void:
	_bloque_cf(Vector3(1.9, 0.7, 1.3), "marmol_aguja", dx, dz, 0.0, 0.6)
	inscripcion(id, dx, dz, titulo_, texto)

## Puente colgado de noche entre `a` y `b` (metros del lugar, a la altura del piso): tramos de unos doce metros sobre
## caballetes que bajan hasta el fondo. `adorno` es de qué se disculpa cada uno. Solo con giro 0.
func _puente_rp(a: Vector3, b: Vector3, comba: float, adorno: String) -> void:
	var n := roundi(Vector2(b.x - a.x, b.z - a.z).length() / 12.0)
	var p_: Array[Vector3] = []
	for i in n + 1:
		p_.append(a.lerp(b, float(i) / n) + Vector3(0, comba * sin(PI * i / n), 0))
	var rumbo := atan2(b.x - a.x, b.z - a.z)
	var lado := Vector3(cos(rumbo), 0, -sin(rumbo))
	for i in n:
		var largo := p_[i].distance_to(p_[i + 1])
		var tira := snappedf(largo, 0.25) + 0.25 # medidas redondas: los tramos comparten las mallas
		var tramo := Node3D.new()
		tramo.add_child(kit.solid(Vector3(3.2, 0.3, largo + 0.4), Vector3(0, -0.3, largo * 0.5)), true)
		var tablas := int(largo / 1.4)
		for k in tablas: # cada tablón de una madera distinta, ninguno del todo derecho
			var tabla := _caja_rp(Vector3(3.3, 0.12, snappedf(largo / tablas, 0.02) - 0.07), ["pino", "roble", "gris", "pino", "corte"][(i * 3 + k * 2) % 5], Vector3(0.07 * sin(i * 5.0 + k * 2.3), -0.12, (k + 0.5) * largo / tablas))
			tabla.rotation.y = 0.16 if i == 0 and k == 2 else 0.018 * sin(k * 3.1 + i)
			tramo.add_child(tabla, true)
		for s: float in [-1.0, 1.0]:
			tramo.add_child(kit.box(Vector3(0.26, 0.36, tira), "madera_viga", Vector3(s * 1.1, -0.48, largo * 0.5)), true)
			tramo.add_child(kit.box(Vector3(0.17, 1.5, 0.17), "madera_viga", Vector3(s * 1.56, -0.4, 0.1)), true)
			tramo.add_child(kit.box(Vector3(0.07, 0.07, tira), "paja", Vector3(s * 1.56, 0.92, largo * 0.5)), true)
			tramo.add_child(kit.solid(Vector3(0.1, 1.3, largo), Vector3(s * 1.62, -0.1, largo * 0.5)), true)
			match adorno:
				"olla":
					tramo.add_child(kit.box(Vector3(0.04, 0.3, 0.04), "paja", Vector3(s * 1.56, 0.64, largo * 0.5 + s)), true)
					tramo.add_child(_pintar_rp(kit.cylinder(0.24, 0.32, 0.42, "bronce", Vector3(s * 1.56, 0.24, largo * 0.5 + s), 14), "laton" if (i + int(s)) % 2 == 0 else "herrumbre"), true)
				"puerta": # portazos viejos: cada puerta que se cerró de golpe quedó de pared
					var z_ := largo * (0.32 if s < 0.0 else 0.7)
					tramo.add_child(_caja_rp(Vector3(0.1, 1.7, 1.1), ["verde", "celeste", "amarillo", "pino"][(i * 2 + int(s > 0.0)) % 4], Vector3(s * 1.72, -0.3, z_)), true)
					tramo.add_child(_caja_rp(Vector3(0.14, 0.5, 0.7), "gris", Vector3(s * 1.72, 0.7, z_)), true)
					tramo.add_child(_caja_rp(Vector3(0.26, 0.1, 0.1), "laton", Vector3(s * 1.72, 0.46, z_ + 0.42)), true)
				"cebolla":
					for k in 5:
						tramo.add_child(_pintar_rp(kit.cylinder(0.12, 0.05, 0.22, "cuero", Vector3(s * 1.56, 0.7 - 0.12 * (k % 2), 1.6 + k * largo * 0.18), 8), "guante" if k % 3 > 0 else "pluma"), true)
				"frazada":
					tramo.add_child(_caja_rp(Vector3(0.16, 0.76, 2.1 - 0.5 * (i % 2)), ["rojo", "azul", "raya", "papel"][(i + int(s > 0.0) * 2) % 4], Vector3(s * 1.56, 0.26, largo * (0.4 if s < 0.0 else 0.62))), true)
		if i % 3 == 0: # farolitos de color de tiza
			tramo.add_child(_pintar_rp(kit.cylinder(0.13, 0.13, 0.3, "vidrio", Vector3(1.56, 1.1, 0.1), 8), "raya_viva"), true)
			brillo(p_[i].x, p_[i].z, p_[i].y + 1.5 - _cota(p_[i].x, p_[i].z), 1.2, 9.0, Color("ffe08a"))
		_fijo(tramo, p_[i], atan2(p_[i + 1].x - p_[i].x, p_[i + 1].z - p_[i].z), "Tramo")
		tramo.rotation.x = -asin((p_[i + 1].y - p_[i].y) / largo)
		if i == 0:
			continue
		var tope := p_[i].y - 0.48
		var pie := INF
		for s: float in [-2.3, 0.0, 2.3]:
			pie = minf(pie, _cota(p_[i].x + lado.x * s, p_[i].z + lado.z * s) - 0.7)
		var eje := Vector3(p_[i].x, 0, p_[i].z)
		var caballete := Node3D.new()
		var cabezal := kit.box(Vector3(3.7, 0.36, 0.5), "madera_viga", eje + Vector3(0, tope - 0.36, 0))
		cabezal.rotation.y = rumbo
		caballete.add_child(cabezal, true)
		for s: float in [-1.0, 1.0]:
			_soga_pm(caballete, eje + lado * s * 2.2 + Vector3(0, pie, 0), eje + lado * s * 1.25 + Vector3(0, tope - 0.2, 0), 0.4, "madera_viga")
			var tranco := kit.solid(Vector3(0.8, tope - pie, 0.5), eje + lado * s * 1.72 + Vector3(0, pie, 0))
			tranco.rotation.y = rumbo
			caballete.add_child(tranco, true)
		for k in int((tope - pie) / 4.6): # travesaños y riostras
			var h0 := pie + 2.2 + k * 4.6
			var abre := lerpf(2.2, 1.25, (h0 - pie) / (tope - pie)) + 0.3
			_soga_pm(caballete, eje - lado * abre + Vector3(0, h0, 0), eje + lado * abre + Vector3(0, h0, 0), 0.2, "madera_viga")
			var cruza := 1.0 if k % 2 == 0 else -1.0
			if h0 + 3.6 < tope:
				_soga_pm(caballete, eje - lado * cruza * abre + Vector3(0, h0, 0), eje + lado * cruza * (abre - 0.5) + Vector3(0, h0 + 3.6, 0), 0.16, "madera_viga")
		_fijo(caballete, Vector3.ZERO, 0.0, "Caballete")

func rp_indiviso() -> void:
	giro = 0.0
	# El Indiviso: la torre del padre, la única que la sierra no pudo. Sale del lago, entera, con una escalera que le da la vuelta y tres puentes.
	var piso := PISO_RP - root.position.y
	_fijo(_disco_pu(8.3, piso + 1.1, "piedra_sillar"), Vector3(0, -1.6, 0), 0.0, "Torre")
	var piel := Node3D.new()
	piel.add_child(kit.cylinder(8.75, 8.5, 1.9, "piedra_partida", Vector3(0, -1.6, 0), 14), true)
	for h: float in [6.2, 12.4]:
		piel.add_child(kit.cylinder(8.5, 8.5, 0.45, "piedra_tallada", Vector3(0, h, 0), 14), true)
	for i in 12: # ventanas que miran a las cuatro islas sin preferir ninguna
		var a := TAU * i / 12.0 + 0.2
		var h := 3.4 + (i % 3) * 5.6
		if absf(fposmod(a - deg_to_rad(105.0), TAU) / deg_to_rad(340.0) * piso - h - 0.8) < 1.9:
			h -= 2.6 # que no la tape la escalera
		var hueco := Node3D.new()
		hueco.add_child(kit.box(Vector3(0.9, 2.0, 0.5), "piedra_tallada", Vector3(0, -0.2, 0)), true)
		hueco.add_child(_caja_rp(Vector3(0.5, 1.5, 0.56), "hueco"), true)
		hueco.position = Vector3(sin(a) * 8.15, h, cos(a) * 8.15)
		hueco.rotation.y = a
		piel.add_child(hueco, true)
	# La sierra de Amílcar, clavada donde perdió los dientes.
	var hoja := Node3D.new()
	hoja.add_child(_pintar_rp(kit.cylinder(2.7, 2.7, 0.12, "hierro", Vector3(0, -0.06, 0), 14), "herrumbre"), true)
	hoja.add_child(_pintar_rp(kit.cylinder(0.5, 0.5, 0.3, "hierro", Vector3(0, -0.15, 0), 14), "hierro"), true)
	for i in 5:
		var a := 2.6 + i * 0.26
		_sesgo_pm(hoja, Vector3(0.4, 0.12, 0.5), "hierro", Vector3(sin(a) * 2.75, 0, cos(a) * 2.75), Vector3(0, a, 0))
	hoja.rotation = Vector3(0, 0.5, PI * 0.5 - 0.12)
	hoja.position = Vector3(sin(3.4) * 9.2, 1.5, cos(3.4) * 9.2)
	piel.add_child(hoja, true)
	_fijo(piel, Vector3.ZERO, 0.0, "Piel")
	# La escalera de losas empotradas: arranca al este, da casi una vuelta y llega arriba entre dos puentes.
	var desde := deg_to_rad(105.0)
	var vuelta := deg_to_rad(340.0)
	var escalera := Node3D.new()
	for i in 96:
		var a := desde + vuelta * (i + 0.5) / 96.0
		var losa := kit.box(Vector3(0.74, 0.42, 3.4), "piedra_tallada" if i % 8 > 0 else "piedra_partida", Vector3(sin(a) * 9.8, piso * (i + 1) / 96.0 - 0.42, cos(a) * 9.8))
		losa.rotation.y = a
		escalera.add_child(losa, true)
		if i % 6 == 3: # la ménsula que la sostiene y el poste de la soga
			var alto := piso * (i + 1) / 96.0
			_soga_pm(escalera, Vector3(sin(a) * 8.0, alto - 2.6, cos(a) * 8.0), Vector3(sin(a) * 11.0, alto - 0.4, cos(a) * 11.0), 0.34, "piedra_partida")
			escalera.add_child(kit.box(Vector3(0.14, 1.15, 0.14), "hierro", Vector3(sin(a) * 11.35, alto - 0.1, cos(a) * 11.35)), true)
			if i + 6 < 96:
				var b := a + vuelta / 16.0
				_soga_pm(escalera, Vector3(sin(a) * 11.35, alto + 0.95, cos(a) * 11.35), Vector3(sin(b) * 11.35, alto + 0.95 + piso / 16.0, cos(b) * 11.35), 0.07, "paja")
	for i in 32: # debajo de cada tres losas, una cuesta para el pie; afuera, un tope
		var a := desde + vuelta * (i + 0.5) / 32.0
		var alto := piso * (i + 0.5) / 32.0 + 0.1
		for q: Array in [[Vector3(2.4, 0.4, 3.4), 9.8, -0.4], [Vector3(2.5, 1.2, 0.12), 11.45, 0.0]]:
			var cuesta := kit.solid(q[0])
			cuesta.rotation = Vector3(0, a, atan(piso / (vuelta * 9.8)))
			cuesta.position = Vector3(sin(a) * q[1], alto, cos(a) * q[1]) + cuesta.basis.y * q[2]
			escalera.add_child(cuesta, true)
	_fijo(escalera, Vector3.ZERO, 0.0, "Escalera")
	# El piso alto, con pretil salvo donde llegan los puentes y la escalera.
	_fijo(_disco_pu(8.9, 0.6, "losa"), Vector3(0, piso - 0.6, 0), 0.0, "Terraza")
	var corona := Node3D.new()
	corona.add_child(kit.cylinder(8.3, 9.0, 0.9, "piedra_tallada", Vector3(0, piso - 1.5, 0), 14), true)
	for i in 24:
		var grados := i * 15.0
		var libre := false
		for boca: float in [-21.0, 116.0, 265.6, 82.0]:
			libre = libre or absf(wrapf(grados - boca, -180.0, 180.0)) < (18.0 if boca == 82.0 else 14.0)
		if libre:
			continue
		var a := deg_to_rad(grados)
		var merlon := kit.block(Vector3(2.2, 0.9, 0.5), "piedra_sillar", Vector3(sin(a) * 8.45, piso - 0.05, cos(a) * 8.45))
		merlon.rotation.y = a
		if i % 2 == 0:
			merlon.add_child(kit.box(Vector3(1.1, 0.7, 0.5), "piedra_sillar", Vector3(0, 0.88, 0)), true)
		corona.add_child(merlon, true)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var columna := Node3D.new()
		columna.add_child(kit.cylinder(0.34, 0.28, 4.6, "piedra_tallada", Vector3(0, -0.05, 0), 14), true)
		columna.add_child(kit.box(Vector3(0.95, 0.3, 0.95), "piedra_tallada", Vector3(0, 4.4, 0)), true)
		columna.add_child(kit.solid(Vector3(0.55, 4.6, 0.55)), true)
		columna.position = Vector3(sin(a) * 5.4, piso, cos(a) * 5.4)
		columna.rotation.y = a
		corona.add_child(columna, true)
	corona.add_child(kit.cylinder(6.1, 6.1, 0.5, "madera_viga", Vector3(0, piso + 4.65, 0), 14), true)
	corona.add_child(kit.cylinder(6.6, 0.2, 4.0, "teja", Vector3(0, piso + 5.1, 0), 14), true)
	corona.add_child(kit.cylinder(0.12, 0.05, 2.6, "madera_viga", Vector3(0, piso + 8.9, 0), 8), true)
	for i in 4: # un banderín por hermano, del mismo palo
		var a := deg_to_rad([-40.0, 50.0, 140.0, 230.0][i])
		var trapo := _caja_rp(Vector3(0.05, 0.42, 1.5), ["azul", "rojo", "verde", "amarillo"][i], Vector3(sin(a) * 0.8, piso + 10.8 - i * 0.44, cos(a) * 0.8))
		trapo.rotation.y = a
		corona.add_child(trapo, true)
	_fijo(corona, Vector3.ZERO, 0.0, "Corona")
	# La silla del viejo, que gira: miraba un cuarto de hora a cada hijo.
	var silla := Node3D.new()
	silla.add_child(_disco_pu(1.7, 0.34, "marmol_aguja", Vector3(0, -0.02, 0)), true)
	silla.add_child(_pintar_rp(kit.cylinder(0.62, 0.62, 0.1, "bronce", Vector3(0, 0.3, 0), 14), "laton"), true)
	for i in 5: # la rosca
		silla.add_child(_pintar_rp(kit.cylinder(0.17 + 0.05 * (i % 2), 0.17 + 0.05 * (i % 2), 0.09, "bronce", Vector3(0, 0.38 + i * 0.08, 0), 14), "laton"), true)
	silla.add_child(_caja_rp(Vector3(1.0, 0.16, 0.95), "roble", Vector3(0, 0.78, 0)), true)
	silla.add_child(_caja_rp(Vector3(0.86, 0.12, 0.8), "rojo", Vector3(0, 0.92, 0)), true)
	silla.add_child(_caja_rp(Vector3(1.0, 1.5, 0.14), "roble", Vector3(0, 0.9, 0.46)), true)
	silla.add_child(_caja_rp(Vector3(0.74, 1.0, 0.1), "rojo", Vector3(0, 1.2, 0.36)), true)
	for s: float in [-1.0, 1.0]:
		silla.add_child(_caja_rp(Vector3(0.12, 0.42, 0.8), "roble", Vector3(s * 0.48, 0.9, 0.05)), true)
		silla.add_child(_pintar_rp(kit.boulder(Vector3(0.24, 0.24, 0.24), "oro", 1, Vector3(s * 0.44, 2.46, 0.46)), "laton"), true)
	silla.add_child(kit.solid(Vector3(0.9, 2.2, 0.8), Vector3(0, 0.3, 0.1)), true)
	_fijo(silla, Vector3(0, piso, 0), 0.6, "Silla")
	brillo(0, 0, piso + 3.6, 2.2, 13.0, Color("ffe2a0"))
	# Dos de los puentes que llegan. El del este lo pone su cabecera y el cuarto une el sur con el medio.
	_puente_rp(Vector3(-8.15, piso, -0.63), Vector3(-143, _cota(-143, -11) + 0.12, -11), 3.0, "olla")
	_puente_rp(Vector3(-2.95, piso, 7.65), Vector3(-32, _cota(-32, 83) + 0.12, 83), 1.5, "frazada")
	marca("raya_tiza_norte", "raya_tiza", "tiza", "Borrar la raya del puente del norte", -145.0, -10.8, "Sale con el codo. Abajo, la piedra del norte y la de la torre son del mismo color.")
	(root.get_child(-1) as Node3D).rotation.y = -1.65
	marca("raya_tiza_medio", "raya_tiza", "tiza", "Borrar la raya del puente del medio", -32.9, 85.4, "Se va con dos pasadas. Debajo hay otra raya más vieja y, debajo, pisadas de chico.")
	(root.get_child(-1) as Node3D).rotation.y = -0.37
	marca("silla_giratoria", "silla_giratoria", "obra", "Sentarse a escuchar la lectura", 0.4, -0.9, "'No la partan. Y si la parten, que cada uno cuide lo del otro.' La silla da la vuelta entera, sin que nadie la empuje, y no se para en ninguno.", piso + 0.35 - _cota(0.4, -0.9))
	cofre("raro", 3.2, 6.6, -2.7, piso - _cota(3.2, 6.6))
	inscripcion("tabla", 10.6, -6.4, "Chapa al pie de la torre", "Aquí la sierra perdió veintidós dientes y don Amílcar, la paciencia. Queda indivisa hasta nuevo aviso.")
	manada("rp_armaduras_t", ["media_armadura"], 2, -11.0, 12.4, 3.0)
	manada("rp_balanzas_t", ["balanza_zancuda"], 2, 14.2, 8.0, 3.0)
	manada("rp_paraguas_t", ["murcielago_paraguas"], 3, -13.6, -9.6, 3.4)
	recurso("esencia", 5.0, -15.4)
	recurso("mineral", -16.0, 2.4)
	kit.trigger(root, "rp_indiviso", x, z, Vector3(34, 38, 34), "El Indiviso") # alta: vale llegar por arriba o por el agua

func rp_norte() -> void:
	giro = 0.0
	# El Cuarto del Norte. A Sabina le tocó el fogón, media mesa y todo el orgullo.
	_sin_pasto(-1, -1, 14.0)
	_muro_rp(Vector2(-13, -12), Vector2(9.4, -12), 6.4)
	_muro_rp(Vector2(-13, -12), Vector2(-13, 9.4), 6.4, [[14.0, 2.6, 3.2]])
	_torre_bl(-13, -12, 3.3, 10.6)
	_baldosas_rp(Vector2(-12, -11), Vector2(9.4, 9.4))
	_raya_rp(Vector2(10.0, -15.0), Vector2(10.0, 10.0))
	_raya_rp(Vector2(10.0, 10.0), Vector2(-15.0, 10.0))
	# El fogón: la campana sube y, donde empezaría la chimenea, hay cielo.
	var fogon := Node3D.new()
	fogon.add_child(kit.block(Vector3(4.6, 2.6, 1.6), "ladrillo_oscuro", Vector3(0, -0.7, 0)), true)
	fogon.add_child(_caja_rp(Vector3(2.4, 1.3, 0.3), "hueco", Vector3(0, 0.1, 0.7)), true)
	fogon.add_child(kit.box(Vector3(5.0, 0.3, 2.0), "piedra_tallada", Vector3(0, 1.9, 0.1)), true)
	for i in 5:
		fogon.add_child(kit.box(Vector3(3.8 - i * 0.44, 0.46, 1.5 - i * 0.1), "ladrillo_oscuro", Vector3(0, 2.2 + i * 0.44, 0)), true)
	fogon.add_child(_caja_rp(Vector3(2.06, 0.08, 1.14), "corte_piedra", Vector3(0, 4.42, 0)), true)
	fogon.add_child(_caja_rp(Vector3(1.0, 0.04, 0.6), "hueco", Vector3(0, 4.49, 0)), true)
	for i in 4:
		fogon.add_child(_pintar_rp(kit.cylinder(0.2 - i * 0.02, 0.24 - i * 0.02, 0.3, "bronce", Vector3(-1.5 + i, 2.2, 0.75), 14), "laton" if i % 2 == 0 else "herrumbre"), true)
	_armazon_ao(fogon, -3.4, -10.4)
	pon("olla", -3.4, -9.7, 0.3, 0.8, 0.1)
	brillo(-3.4, -9.0, 1.0, 1.8, 8.0, Color("ffb060"))
	humo(-3.4, -10.4, 4.6, 16, 1.0)
	_media_mesa_rp(1.6, -2.2, 0.3)
	pon("silla", 0.4, -0.5, RegionKit.face(0.4, -0.5, 1.6, -2.2))
	pon("silla", 1.0, -4.0, RegionKit.face(1.0, -4.0, 1.6, -2.2))
	pon("estanteria", 4.6, -10.7, PI)
	pon("costal", 6.6, -10.2, 0.5)
	pon("barril", 7.8, -10.3)
	_estera_pm(-6.4, -3.6, 0.2, "lana_roja")
	# La ventana al sur: un pedazo de pared que quedó en pie nada más que para eso.
	var vista := Node3D.new()
	for q: Array in [[Vector3(1.9, 5.0, 1.0), -2.35, 0.0], [Vector3(1.9, 5.0, 1.0), 2.35, 0.0], [Vector3(2.8, 1.9, 1.0), 0.0, 0.0], [Vector3(2.8, 1.1, 1.0), 0.0, 3.9]]:
		vista.add_child(kit.block(q[0], "piedra_sillar", Vector3(q[1], q[2], 0)), true)
	vista.add_child(kit.box(Vector3(3.2, 0.16, 1.4), "piedra_tallada", Vector3(0, 1.88, 0)), true)
	vista.add_child(kit.box(Vector3(0.1, 2.0, 0.1), "madera_viga", Vector3(0, 1.95, 0)), true)
	vista.add_child(_caja_rp(Vector3(0.9, 1.6, 0.1), "raya", Vector3(-0.92, 2.3, -0.54)), true)
	for s: float in [-1.0, 1.0]:
		vista.add_child(_caja_rp(Vector3(0.12, 5.04, 1.06), "corte_piedra", Vector3(s * 3.32, 0, 0)), true)
	_fijo(vista, Vector3(-7.4, _cota(-7.4, 7.6) - 0.8, 7.6), 0.0, "Ventana")
	pon("velas", -6.6, 7.4, 0.0, 0.8, 1.24)
	_media_campana_rp(6.4, -7.6, 0.4)
	marca("media_campana_norte", "media_campana", "obra", "Golpear la media campana del norte", 6.2, -8.3, "Suena a mitad de nota. Del sur, un segundo después, llega el resto.")
	# La soga de la ropa: medio saco, media camisa, medio delantal.
	for z_: float in [0.6, 7.4]:
		_bloque_cf(Vector3(0.18, 3.0, 0.18), "madera_viga", 8.0, z_, 0.0, 0.5)
	var ropa := Node3D.new()
	_soga_pm(ropa, Vector3(0, 2.3, -3.4), Vector3(0, 2.3, 3.4), 0.05)
	for i in 4:
		ropa.add_child(_caja_rp(Vector3(0.07, 0.9 + 0.25 * (i % 2), 0.55), ["papel", "azul", "raya", "rojo"][i], Vector3(0, 1.4 - 0.25 * (i % 2), -2.3 + i * 1.5)), true)
		ropa.add_child(_caja_rp(Vector3(0.09, 0.34, 0.5), ["papel", "azul", "raya", "rojo"][i], Vector3(0, 1.94, -1.86 + i * 1.5)), true)
	_armazon_ao(ropa, 8.0, 4.0)
	farol(-10.4, 5.0)
	farol(4.8, 7.2)
	plantas(["flor_a", "pasto_a", "helecho"], 12, 17.0, 20.0, 0.8, 1.2)
	for q: Array in [["reparto_fogon", -3.0, -8.4, -3.4, -10.4], ["reparto_media_mesa", 0.4, -0.5, 1.6, -2.2], ["reparto_ventana", -7.4, 6.2, -7.4, 12.0], ["reparto_campana_norte", 5.2, -6.0, 6.4, -7.6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("sabina", -2.0, -7.6)
	_renglon_rp("renglon", 3.4, 4.2, "Baldosa del Cuarto del Norte", "'No la partan.' El resto del renglón sigue del otro lado de la raya.")
	inscripcion("tabla", 12.4, 7.0, "Cartel de doña Sabina", "PRIVADO. Se atiende de este lado. Si viene de parte de mi hermano, golpee igual.")
	marca("sobre_volado_1", "sobre_volado", "papeles", "Juntar el sobre", 15.4, 11.6, "Para Sabina. Remitente: 'nadie'. Letra de Ramiro.")
	marca("vellon_lana_5", "vellon_lana", "vellon", "Juntar el vellón", -17.6, 4.4, "Huele a lavanda y a siesta. El colchón pasó por acá anoche, buscando.")
	manada("rp_armaduras_n", ["media_armadura"], 3, 19.6, 4.0, 2.8)
	manada("rp_llaves_n", ["llave_sin_puerta"], 3, 11.6, 18.6, 3.0)
	manada("rp_gallinas_n", ["gallina_inventario"], 4, -20.4, -3.0, 2.6)
	recurso("hierba", 14.0, -9.6)
	recurso("madera", -4.0, 17.4)
	cofre(premio(2), -9.4, -7.8, 2.4)
	zona_mision("rp_norte", "El Cuarto del Norte", 22.0)

func rp_noreste() -> void:
	giro = 0.0
	# El cuarto de Ofelia, que se llevó una valija y dejó la chimenea. Los muebles esperan tapados.
	_sin_pasto(0, -3, 12.0)
	_muro_rp(Vector2(10, -12), Vector2(-9.4, -12), 7.2)
	_muro_rp(Vector2(10, -12), Vector2(10, -0.6), 7.2)
	_torre_bl(10, -12, 2.3, 14.0)
	_baldosas_rp(Vector2(-9.4, -11), Vector2(9.0, 0.0), 3.4)
	_raya_rp(Vector2(-10.0, -15.0), Vector2(-10.0, 1.0))
	_raya_rp(Vector2(-10.0, 1.0), Vector2(10.6, 1.0))
	# La chimenea sin fogón: se ve de las cuatro islas y hace cuarenta años que no tira humo.
	var chimenea := Node3D.new()
	chimenea.add_child(kit.block(Vector3(3.0, 5.4, 1.7), "ladrillo_oscuro", Vector3(0, 1.4, 0)), true)
	for s: float in [-1.0, 1.0]:
		chimenea.add_child(kit.block(Vector3(0.7, 2.2, 1.7), "ladrillo_oscuro", Vector3(s * 1.15, -0.7, 0)), true)
	chimenea.add_child(_caja_rp(Vector3(1.7, 1.5, 0.2), "hueco", Vector3(0, -0.1, -0.7)), true)
	for i in 3:
		chimenea.add_child(kit.box(Vector3(2.9 - i * 0.4, 0.5, 1.66 - i * 0.1), "ladrillo_oscuro", Vector3(0, 6.75 + i * 0.46, 0)), true)
	chimenea.add_child(kit.block(Vector3(1.7, 6.6, 1.36), "ladrillo_oscuro", Vector3(0, 8.0, 0)), true)
	chimenea.add_child(kit.box(Vector3(2.2, 0.5, 1.8), "piedra_tallada", Vector3(0, 14.5, 0)), true)
	_armazon_ao(chimenea, -3.6, -10.4)
	pon("nido", -3.6, -10.4, 0.4, 1.3, 14.96)
	marca("papel_ofelia", "papel_ofelia", "papeles", "Sacar el papel de Ofelia de la chimenea", -3.6, -8.5, "'Que cada uno.' Y abajo, con lápiz: 'me fui para no tener que elegir de qué lado sentarme'.")
	# Lo tapado: se adivina un piano, un sillón, un reloj y algo con orejas.
	for q: Array in [[3.0, -8.6, 2.4, 1.2, 1.3, "crema"], [6.6, -4.2, 1.3, 1.3, 1.3, "papel"], [7.4, -9.6, 0.8, 2.3, 0.8, "crema"], [-7.0, -6.0, 1.0, 0.9, 1.7, "papel"]]:
		var bulto := Node3D.new()
		bulto.add_child(_caja_rp(Vector3(q[2], q[3] + 0.2, q[4]), q[5], Vector3(0, -0.1, 0)), true)
		bulto.add_child(_caja_rp(Vector3(q[2] + 0.2, 0.36, q[4] + 0.2), q[5], Vector3(0, -0.08, 0)), true)
		bulto.add_child(_caja_rp(Vector3(q[2] * 0.6, 0.12, q[4] * 0.6), q[5], Vector3(0.1, q[3] + 0.06, 0)), true)
		bulto.add_child(kit.solid(Vector3(q[2], q[3], q[4])), true)
		_armazon_ao(bulto, q[0], q[1], 0.4 * sin(float(q[0])))
	for s: float in [-1.0, 1.0]:
		_armazon_ao(_caja_rp(Vector3(0.14, 0.5, 0.2), "papel"), -7.0 + s * 0.26, -6.4, 0.4 * sin(-7.0), 0.9)
	# La rayuela, que cruza la raya del reparto como si nada.
	for i in 8:
		var fila: float = -4.4 + i * 1.02
		for s: float in ([-0.5, 0.5] if i in [2, 5] else [0.0]):
			_armazon_ao(_caja_rp(Vector3(0.92, 0.1, 0.92), "tiza" if i % 2 == 0 else "celeste"), -1.0 + s, fila, 0.0, 0.03)
	# La hamaca, colgada de una sola soga.
	var hamaca := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_soga_pm(hamaca, Vector3(s * 2.0, -0.4, 0.9), Vector3(s * 1.7, 3.2, 0), 0.2, "madera_viga")
		_soga_pm(hamaca, Vector3(s * 2.0, -0.4, -0.9), Vector3(s * 1.7, 3.2, 0), 0.2, "madera_viga")
		hamaca.add_child(kit.solid(Vector3(0.4, 3.0, 1.0), Vector3(s * 1.85, 0, 0)), true)
	hamaca.add_child(kit.box(Vector3(4.0, 0.22, 0.22), "madera_viga", Vector3(0, 3.1, 0)), true)
	_soga_pm(hamaca, Vector3(-0.34, 0.86, 0), Vector3(-0.4, 3.1, 0), 0.05)
	_sesgo_pm(hamaca, Vector3(0.9, 0.08, 0.32), "madera_tabla", Vector3(0, 0.58, 0), Vector3(0, 0, -0.7))
	_armazon_ao(hamaca, -13.6, -4.0, 0.9)
	pon("baul", 1.0, -3.0, 0.7)
	pon("reloj_aguja_larga", -8.4, -9.6, 0.3, 1.0, 0.04)
	farol(-8.0, -2.0)
	farol(6.8, -1.2)
	plantas(["flor_a", "pasto_a", "pasto_b"], 10, 14.0, 17.0, 0.8, 1.2)
	_renglon_rp("renglon", 3.6, -2.8, "Baldosa del Cuarto del Este", "'Que cada uno.' Nadie barrió la hoja seca que hay encima. Será por no decidir.")
	inscripcion("tabla", -11.6, 3.2, "Tablita en la entrada", "Vuelvo cuando termine de no elegir. Ofelia. (La fecha está raspada con la uña.)")
	manada("rp_puertas_e", ["puerta_sin_llave"], 2, -15.6, 4.4, 2.6)
	manada("rp_paraguas_e", ["murcielago_paraguas"], 3, 3.8, -16.4, 2.8)
	manada("rp_escaleras_e", ["escalera_huerfana"], 2, -14.4, -12.0, 2.8)
	recurso("esencia", -5.6, 5.0)
	recurso("madera", 14.0, -9.0)
	cofre("raro", 7.6, -7.0, -1.4)
	zona_mision("rp_noreste", "El Cuarto Vacío de Ofelia", 20.0)

func rp_portazo() -> void:
	giro = 0.0
	# La cabecera del Portazo, el puente más largo: Renata le puso las puertas que le faltaron al original.
	_puente_rp(Vector3(-141.64, PISO_RP - root.position.y, 72.43), Vector3(-9, _cota(-9, 8) + 0.12, 8), 3.0, "puerta")
	marca("raya_tiza_este", "raya_tiza", "tiza", "Borrar la raya del puente del este", -6.6, 6.8, "De este lado no hay nadie que la vuelva a pintar. Igual costó.")
	(root.get_child(-1) as Node3D).rotation.y = -1.12
	# Un marco con su puerta, solo, abierto, por si vuelve. Y las que todavía faltan clavar, apiladas.
	var marco := Node3D.new()
	for s: float in [-1.0, 1.0]:
		marco.add_child(kit.block(Vector3(0.28, 3.2, 0.34), "madera_viga", Vector3(s * 0.94, -0.6, 0)), true)
	marco.add_child(kit.box(Vector3(2.4, 0.3, 0.44), "madera_viga", Vector3(0, 2.5, 0)), true)
	marco.add_child(kit.box(Vector3(1.7, 0.3, 0.5), "piedra_tallada", Vector3(0, -0.22, 0)), true)
	var hoja := Node3D.new()
	hoja.add_child(_caja_rp(Vector3(1.5, 2.36, 0.1), "amarillo", Vector3(0.75, 0.12, 0)), true)
	hoja.add_child(kit.solid(Vector3(1.5, 2.36, 0.12), Vector3(0.75, 0.12, 0)), true)
	hoja.add_child(_caja_rp(Vector3(0.1, 0.1, 0.3), "laton", Vector3(1.34, 1.1, 0)), true)
	for h: float in [0.4, 1.4]:
		hoja.add_child(_caja_rp(Vector3(1.0, 0.7, 0.14), "gris", Vector3(0.75, h, 0)), true)
	hoja.position.x = -0.8
	hoja.rotation.y = 1.9
	marco.add_child(hoja, true)
	_armazon_ao(marco, 1.6, 1.2, 0.5)
	for i in 5:
		_armazon_ao(_caja_rp(Vector3(1.1, 0.12, 2.1), ["verde", "celeste", "pino", "amarillo", "gris"][i]), 5.6, -2.6, 0.4 + 0.12 * sin(i * 2.0), i * 0.12 - 0.02)
	_armazon_ao(kit.solid(Vector3(1.1, 0.6, 2.1)), 5.6, -2.6, 0.4)
	pon("silla", -1.4, -3.4, 0.4)
	pon("cartel", -3.0, 5.0, -0.7)
	farol(-3.4, 8.0)
	inscripcion("tabla", 3.4, 4.6, "Letrero del puente", "EL PORTAZO. La tía Ofelia se fue dando uno, y un portazo sin puerta deja mucho eco. Las puertas las puse yo. R.")
	manada("rp_llaves_p", ["llave_sin_puerta"], 2, 8.4, 5.6, 2.4)
	recurso("madera", -4.6, -6.4)
	zona_mision("rp_portazo", "El Portazo", 10.0)

func rp_medio() -> void:
	giro = 0.0
	# El cuarto de Bruno, que hoy es carpintería, correo y fogón de paso. De acá salen dos puentes.
	_sin_pasto(3, 3, 13.0)
	_muro_rp(Vector2(13, 13), Vector2(13, -8.4), 5.6, [[15.0, 3.0, 3.4]])
	_muro_rp(Vector2(13, 13), Vector2(-5.4, 13), 5.6)
	_baldosas_rp(Vector2(-5.4, -8.4), Vector2(12.0, 12.0), 3.4)
	_raya_rp(Vector2(-6.0, 15.0), Vector2(-6.0, -9.0))
	_raya_rp(Vector2(-6.0, -9.0), Vector2(15.0, -9.0))
	# Medio techo de salón: las cabriadas quedaron al aire, cortadas a lápiz.
	var alero := _cota(8, 8) + 5.0
	for q: Vector2 in [Vector2(3.4, 4.6), Vector2(8.0, 4.6), Vector2(3.4, 11.6)]:
		var pie := _cota(q.x, q.y) - 0.5
		_fijo(kit.block(Vector3(0.44, alero - pie, 0.44), "madera_viga"), Vector3(q.x, pie, q.y), 0.0, "Poste")
	_fijo(kit.box(Vector3(10.0, 0.4, 0.4), "madera_viga"), Vector3(8.0, alero - 0.4, 4.6), 0.0, "Viga")
	_techo_cf(9.8, 9.0, 3.2, Vector3(8.0, alero, 8.4))
	for s: float in [-1.0, 1.0]:
		var par := Node3D.new()
		_soga_pm(par, Vector3(0, 0, s * 4.4), Vector3(0, 3.1, 0), 0.26, "madera_tabla")
		_pintar_rp(par.get_child(0) as MeshInstance3D, "corte")
		_fijo(par, Vector3(2.96, alero, 8.4), 0.0, "Cabriada")
	# La carpintería.
	pon("banco_carpintero", 8.6, 9.4, 0.0)
	pon("herramientas", 11.2, 8.2, 1.4)
	pon("caja", 10.8, 10.8, 0.3)
	for q: Array in [[4.6, 9.8, 5, 0.1], [2.0, -5.4, 7, 1.3]]: # tablones estacionándose
		for i in int(q[2]):
			_armazon_ao(_caja_rp(Vector3(4.2 - 0.3 * (i % 3), 0.13, 1.1), ["pino", "corte", "roble", "pino", "gris"][i % 5]), q[0], q[1], q[3] + 0.05 * sin(i * 2.0), i * 0.13 - 0.03)
		var pila := kit.solid(Vector3(4.0, q[2] * 0.13, 1.1))
		_armazon_ao(pila, q[0], q[1], q[3])
	# El quinto puente, recién empezado: tres tablones sobre caballetes.
	var quinto := Node3D.new()
	for s: float in [-1.4, 1.4]:
		for t: float in [-0.6, 0.6]:
			_soga_pm(quinto, Vector3(s, -0.2, t * 1.3), Vector3(s, 0.86, t * 0.6), 0.12, "madera_viga")
		quinto.add_child(kit.box(Vector3(0.18, 0.16, 1.7), "madera_viga", Vector3(s, 0.8, 0)), true)
	for i in 3:
		quinto.add_child(_caja_rp(Vector3(3.6 - i * 0.7, 0.1, 0.46), "corte", Vector3(-0.35 * i, 0.95, -0.5 + i * 0.5)), true)
	quinto.add_child(kit.solid(Vector3(3.4, 1.0, 1.5)), true)
	_armazon_ao(quinto, 8.8, -3.6, 0.5)
	# El correo: media casilla, con media ranura.
	var casilla := Node3D.new()
	casilla.add_child(_caja_rp(Vector3(1.1, 2.4, 1.5), "azul", Vector3(0, -0.2, 0)), true)
	casilla.add_child(_caja_rp(Vector3(0.08, 2.42, 1.52), "corte", Vector3(0.56, -0.2, 0)), true)
	casilla.add_child(_caja_rp(Vector3(1.3, 0.18, 1.8), "roble", Vector3(-0.05, 2.18, 0)), true)
	casilla.add_child(_caja_rp(Vector3(0.62, 0.1, 0.08), "hueco", Vector3(0.24, 1.5, -0.74)), true)
	for i in 6: # cartas que no entraron
		casilla.add_child(_caja_rp(Vector3(0.34, 0.03, 0.24), "papel", Vector3(-0.3 + 0.12 * i, 2.36 + i * 0.03, -0.3 + 0.1 * sin(i * 2.0))), true)
		casilla.get_child(-1).rotation.y = i * 0.8
	casilla.add_child(kit.solid(Vector3(1.2, 2.4, 1.5)), true)
	_armazon_ao(casilla, -11.0, -4.6, 0.5)
	pon("tablon_misiones", -13.6, -2.4, 0.9)
	pon("silla", -8.4, -6.6, RegionKit.face(-8.4, -6.6, -1.8, -1.6))
	fogata(-1.8, -1.6)
	for q: Array in [[-0.2, 0.4, 0.8], [-3.8, -2.6, 1.9]]:
		_bloque_cf(Vector3(2.0, 0.72, 0.5), "madera_viga", q[0], q[1], q[2], 0.26)
	pon("lena", 1.6, -1.6, 0.7)
	# La cabecera de la Cebolla: el puente llega del sur y la raya lo espera.
	marca("raya_tiza_sur", "raya_tiza", "tiza", "Borrar la raya del puente del sur", -27.3, -11.0, "Es la más gorda de las cuatro. La repasaron todos los días.")
	(root.get_child(-1) as Node3D).rotation.y = -0.72
	pon("cartel", -25.4, -6.0, 0.8)
	farol(-23.6, -11.4)
	farol(5.8, 2.2)
	farol(-8.4, -9.8)
	plantas(["pasto_a", "flor_a", "helecho"], 12, 17.0, 20.5, 0.8, 1.2)
	for q: Array in [["reparto_banco", 8.4, 7.6, 8.6, 9.4], ["reparto_cabecera", -23.4, -8.0, -29.0, -9.0], ["reparto_fogata", -0.8, -0.2, -1.8, -1.6], ["reparto_tablones", 3.8, 7.6, 4.6, 9.8], ["reparto_casilla", -10.0, -6.4, -11.0, -4.6], ["reparto_silla", -8.4, -6.6, -1.8, -1.6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("renata", 6.6, 6.8)
	_vecino("lisandro", -9.0, -8.2)
	_renglon_rp("renglon", 6.2, 0.4, "Baldosa del Cuarto del Medio", "'Y si la parten.' Alguien le pasó cera todas las semanas de su vida.")
	inscripcion("tabla", -21.0, -5.4, "Los puentes, en letra de Renata", "Al sur, la Cebolla. A la torre, el Hacete el Dormido. De la torre, la Olla al norte y el Portazo al este. Ninguno existe.")
	manada("rp_tablones_m", ["ciempies_tablones"], 2, 22.4, -9.0, 2.6)
	manada("rp_perros_m", ["perro_tironeado"], 3, 8.0, -19.6, 3.0)
	manada("rp_hormigas_m", ["hormiga_mudanza"], 4, -20.0, 14.0, 2.8)
	recurso("madera", -4.6, 18.0)
	recurso("hierba", -13.0, -14.0)
	cofre(premio(2), 10.6, -6.4, 0.9)
	zona_mision("rp_medio", "El Cuarto del Medio", 24.0)

func rp_sur() -> void:
	giro = 0.0
	# El Cuarto del Sur. A Ramiro le tocó la puerta de adelante, sin llave, y la mitad izquierda de lo demás.
	_sin_pasto(-1, 1, 14.0)
	_muro_rp(Vector2(-13, 12), Vector2(-13, -9.4), 5.8, [[12.0, 4.6, 4.2]])
	_muro_rp(Vector2(-13, 12), Vector2(9.4, 12), 5.8)
	var base := _cota(-13, 12) - 1.2
	_fijo(kit.block(Vector3(5.8, 9.8 - base, 5.8), "piedra_sillar"), Vector3(-13, base, 12), 0.0, "Cubo")
	_fijo(kit.box(Vector3(6.4, 0.6, 6.4), "piedra_tallada"), Vector3(-13, 9.4, 12), 0.0, "Cornisa")
	_techo_cf(6.6, 6.6, 3.0, Vector3(-13, 10.0, 12), 0.0, false)
	_baldosas_rp(Vector2(-12, -9.4), Vector2(9.4, 11.0))
	_raya_rp(Vector2(-15.0, -10.0), Vector2(10.0, -10.0))
	_raya_rp(Vector2(10.0, -10.0), Vector2(10.0, 14.0))
	# Las dos hojas del portón, abiertas para adentro, con una cerradura enorme para la que nadie tiene llave.
	for s: float in [-1.0, 1.0]:
		var hoja := Node3D.new()
		hoja.add_child(kit.solid(Vector3(2.2, 4.0, 0.2), Vector3(1.1, -0.1, 0)), true)
		hoja.add_child(_caja_rp(Vector3(2.2, 4.0, 0.2), "verde", Vector3(1.1, -0.1, 0)), true)
		for h: float in [0.5, 3.0]:
			hoja.add_child(kit.box(Vector3(2.0, 0.22, 0.26), "hierro", Vector3(1.0, h, 0)), true)
		if s > 0.0:
			hoja.add_child(_caja_rp(Vector3(0.34, 0.5, 0.28), "herrumbre", Vector3(1.94, 1.2, 0)), true)
		_armazon_ao(hoja, -12.2, s * 2.3, s * -0.3)
	_media_campana_rp(-9.2, -5.6, -1.2)
	marca("media_campana_sur", "media_campana", "obra", "Golpear la media campana del sur", -8.5, -5.4, "Le falta el agudo. Cruza el agua, y del norte contesta el pedazo que le falta.")
	# Media escalera, que sube hasta donde llegó la herencia. Arriba hay un cofre, porque algo tenía que haber.
	for i in 11:
		var alto := 0.36 * (i + 1)
		var pie := _cota(-7.6 + i * 0.7, 10.2) - 0.4
		var piso := _cota(-7.6, 10.2) + alto
		_fijo(kit.block(Vector3(0.72 if i < 10 else 2.2, piso - pie, 2.0), "piedra_tallada"), Vector3(-7.6 + i * 0.7 + (0.74 if i == 10 else 0.0), pie, 10.2), 0.0, "Peldano")
	_fijo(_caja_rp(Vector3(0.1, 2.6, 2.04), "corte_piedra"), Vector3(1.28, _cota(-7.6, 10.2) + 1.38, 10.2), 0.0, "Corte")
	cofre(premio(2), 0.3, 10.2, PI * 0.5, 3.96 + _cota(-7.6, 10.2) - _cota(0.3, 10.2))
	# El medio dormitorio: media cama, medio ropero, un solo zapato.
	var cama := Node3D.new()
	cama.add_child(_caja_rp(Vector3(1.1, 0.34, 2.3), "roble", Vector3(0, 0.12, 0)), true)
	cama.add_child(_caja_rp(Vector3(1.06, 0.26, 2.1), "raya", Vector3(0, 0.44, 0)), true)
	cama.add_child(_caja_rp(Vector3(1.1, 0.12, 1.3), "rojo", Vector3(-0.02, 0.62, -0.4)), true)
	cama.add_child(_caja_rp(Vector3(0.7, 0.18, 0.5), "papel", Vector3(-0.1, 0.68, 0.75)), true)
	cama.add_child(_caja_rp(Vector3(1.12, 1.4, 0.12), "roble", Vector3(0, -0.1, 1.18)), true)
	cama.add_child(_caja_rp(Vector3(0.05, 1.2, 0.13), "corte", Vector3(0.56, 0.1, 1.185)), true)
	cama.add_child(_caja_rp(Vector3(0.05, 0.6, 2.32), "corte", Vector3(0.55, 0.11, 0)), true)
	for q: Vector2 in [Vector2(-0.46, 1.0), Vector2(-0.46, -1.0)]:
		cama.add_child(_caja_rp(Vector3(0.14, 0.4, 0.14), "roble", Vector3(q.x, -0.24, q.y)), true)
	for t: float in [-0.9, 0.9]: # del lado que falta la sostienen libros
		cama.add_child(_caja_rp(Vector3(0.36, 0.24, 0.3), "verde", Vector3(0.34, -0.1, t)), true)
	cama.add_child(kit.solid(Vector3(1.1, 0.7, 2.3)), true)
	_armazon_ao(cama, 4.6, 9.6)
	var ropero := Node3D.new()
	ropero.add_child(_caja_rp(Vector3(0.9, 2.5, 0.8), "pino", Vector3(0, -0.15, 0)), true)
	ropero.add_child(_caja_rp(Vector3(0.05, 2.52, 0.82), "corte", Vector3(0.46, -0.15, 0)), true)
	ropero.add_child(_caja_rp(Vector3(1.0, 0.16, 0.95), "roble", Vector3(0, 2.33, 0)), true)
	ropero.add_child(kit.solid(Vector3(0.9, 2.4, 0.8)), true)
	_armazon_ao(ropero, 7.2, 10.4)
	pon("velas", 6.0, 10.6)
	# La huerta de cebollas, en hileras muy derechas para que se vean desde el norte.
	for j in 4:
		_bloque_cf(Vector3(6.4, 0.5, 0.7), "barro", 4.6, -7.6 + j * 1.5, 0.0, 0.34)
		for i in 6:
			var mata := Node3D.new()
			mata.add_child(_pintar_rp(kit.cylinder(0.15, 0.06, 0.24, "cuero", Vector3.ZERO, 8), "guante" if (i + j) % 3 > 0 else "pluma"), true)
			for t: float in [-0.3, 0.05, 0.36]:
				_sesgo_pm(mata, Vector3(0.05, 0.5, 0.05), "musgo", Vector3(t * 0.3, 0.42, 0), Vector3(t * 0.5, 0, -t))
			_armazon_ao(mata, 2.0 + i * 1.04, -7.6 + j * 1.5, i * 1.3 + j, 0.12)
	var espanta := Node3D.new() # el espantapájaros, que es medio
	espanta.add_child(kit.box(Vector3(0.14, 2.4, 0.14), "madera_viga", Vector3(0, -0.5, 0)), true)
	espanta.add_child(kit.box(Vector3(0.9, 0.12, 0.12), "madera_viga", Vector3(-0.4, 1.3, 0)), true)
	espanta.add_child(_caja_rp(Vector3(0.42, 0.9, 0.34), "azul", Vector3(-0.2, 0.6, 0)), true)
	espanta.add_child(_caja_rp(Vector3(0.24, 0.36, 0.36), "soga", Vector3(-0.1, 1.6, 0)), true)
	espanta.add_child(_caja_rp(Vector3(0.46, 0.08, 0.7), "cuero", Vector3(-0.2, 1.94, 0)), true)
	_armazon_ao(espanta, 8.6, -5.2, 0.5)
	# El mate, con dos asientos: uno siempre está vacío.
	fogata(-3.6, 1.0)
	pon("silla", -2.2, 2.6, RegionKit.face(-2.2, 2.6, -3.6, 1.0))
	pon("silla", -5.4, 2.2, RegionKit.face(-5.4, 2.2, -3.6, 1.0))
	_media_mesa_rp(6.2, 3.2, 2.9)
	pon("barril", -10.8, 5.6)
	pon("costal", -10.6, 7.0, 0.6)
	pon("azada", 1.0, -3.6, 0.8)
	farol(-10.4, 3.4)
	farol(1.4, 5.6)
	for q: Array in [["reparto_huerta", 1.0, -5.4, 4.6, -5.4], ["reparto_mate", -2.2, 2.6, -3.6, 1.0], ["reparto_porton", -10.0, 0.0, -20.0, 0.0], ["reparto_campana_sur", -7.4, -3.8, -9.2, -5.6], ["reparto_media_cama", 3.4, 8.4, 4.6, 9.6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("ramiro", -1.0, -4.0)
	_renglon_rp("renglon", 5.4, 0.2, "Baldosa del Cuarto del Sur", "'Cuide lo del otro.' Alrededor, el piso está gastado en forma de alguien parado.")
	inscripcion("tabla", -15.6, 4.4, "Cartel del portón", "Está abierto. Estuvo abierto siempre. No hace falta que avise.")
	manada("rp_tortas_s", ["torta_repartida"], 3, 18.6, 5.0, 3.0)
	manada("rp_guantes_s", ["guante_zurdo"], 3, 17.0, -15.0, 2.8)
	manada("rp_bueyes_s", ["buey_yugo"], 2, -8.6, 20.6, 2.6)
	recurso("hierba", 13.6, -3.6)
	recurso("madera", 12.8, 15.4)
	zona_mision("rp_sur", "El Cuarto del Sur", 22.0)

func rp_cebolla() -> void:
	giro = 0.0
	# La cabecera sur de la Cebolla. Los tíos se pelearon por cómo se corta una, y Renata esperó a que se durmieran.
	_puente_rp(Vector3(8, _cota(8, -3) + 0.12, -3), Vector3(64, _cota(64, -67) + 0.12, -67), 2.0, "cebolla")
	# Las trenzas puestas a secar.
	var secadero := Node3D.new()
	for s: float in [-1.0, 1.0]:
		secadero.add_child(kit.block(Vector3(0.2, 3.0, 0.2), "madera_viga", Vector3(s * 1.7, -0.5, 0)), true)
	secadero.add_child(kit.box(Vector3(3.9, 0.18, 0.2), "madera_viga", Vector3(0, 2.4, 0)), true)
	for i in 4:
		for k in 4:
			secadero.add_child(_pintar_rp(kit.cylinder(0.13, 0.06, 0.24, "cuero", Vector3(-1.2 + i * 0.8 + 0.07 * (k % 2), 2.12 - k * 0.27, 0), 8), "guante" if k % 2 == 0 else "pluma"), true)
	_armazon_ao(secadero, -3.6, -4.4, 0.6)
	_bloque_cf(Vector3(2.4, 0.8, 0.6), "madera_viga", 0.6, 3.4, 0.4, 0.34)
	pon("cartel", 2.0, -5.4, 0.5)
	pon("costal", -5.0, -2.6, 0.8)
	pon("caja", -5.8, -4.0, 0.3)
	farol(2.4, 0.4)
	inscripcion("tabla", 0.6, -2.0, "Letrero del puente", "LA CEBOLLA. Por la pelea de cómo se corta. Lloraron los dos y le echaron la culpa a ella. R.")
	manada("rp_alambres_c", ["alambrado_errante"], 2, -8.0, 5.0, 2.6)
	recurso("hierba", -2.0, 8.0)
	zona_mision("rp_cebolla", "La Cebolla", 11.0)

func rp_medianera() -> void:
	giro = 0.0
	# La Medianera: treinta metros de pared en medio del agua. No sostiene nada, no separa nada y tiene dos puertas.
	var a := Vector2(-13.6, -4.4)
	var b := Vector2(13.0, 4.4)
	_pared_cf(a, b, 5.2, [[6.4, 1.7, 4.0], [21.6, 1.7, 4.0]], true, 1.0)
	var rumbo := atan2(-(b.y - a.y), b.x - a.x)
	for t: float in [-7.6, 7.6]: # los umbrales, a la altura de las veredas
		var u := _dentro_ao(-0.3, 0, rumbo, t, 0.0)
		_bloque_cf(Vector3(1.8, 1.54, 1.6), "piedra_tallada", u.x, u.y, rumbo, 0.4)
	# Una vereda de tablas de cada lado, iguales hasta en los clavos.
	for s: float in [-1.0, 1.0]:
		var vereda := Node3D.new()
		vereda.add_child(kit.solid(Vector3(25.0, 0.3, 2.4), Vector3(0, 0.85, 0)), true)
		for i in 17:
			vereda.add_child(_caja_rp(Vector3(1.4, 0.14, 2.4), ["pino", "gris", "roble"][i % 3], Vector3(-11.8 + i * 1.475, 1.01, 0)), true)
		for i in 6:
			for t: float in [-1.0, 1.0]:
				vereda.add_child(kit.box(Vector3(0.24, 1.9, 0.24), "madera_viga", Vector3(-11.5 + i * 4.6, -0.9, t)), true)
		for t: float in [-1.0, 1.0]:
			var rampa := Node3D.new() # las puntas bajan al agua
			var tabla := kit.block(Vector3(3.0, 0.16, 2.2), "madera_tabla", Vector3(t * 1.4, -0.16, 0))
			rampa.add_child(tabla, true)
			rampa.position = Vector3(t * 12.4, 1.15, 0)
			rampa.rotation.z = -t * 0.44
			vereda.add_child(rampa, true)
		var v := _dentro_ao(-0.3, 0, rumbo, 0.0, s * 1.9)
		_armazon_ao(vereda, v.x, v.y, rumbo)
	for s: float in [-1.0, 1.0]: # el mismo cuadro, la misma escalera y la misma maceta de los dos lados
		var q := _dentro_ao(-0.3, 0, rumbo, 2.0, s * 0.55)
		var cuadro := Node3D.new()
		cuadro.add_child(_caja_rp(Vector3(1.9, 1.4, 0.12), "laton"), true)
		cuadro.add_child(_caja_rp(Vector3(1.6, 1.1, 0.16), "celeste", Vector3(0, 0.15, 0)), true)
		cuadro.add_child(_caja_rp(Vector3(0.5, 0.5, 0.2), "piedra", Vector3(s * 0.3, 0.3, 0)), true)
		_armazon_ao(cuadro, q.x, q.y, rumbo, 2.2)
		var e := _dentro_ao(-0.3, 0, rumbo, -2.4, s * 0.95)
		pon("escalera_mano", e.x, e.y, rumbo + (PI if s > 0.0 else 0.0), 1.0, 1.15)
	# Los mojones de verdad, que siguen la línea hasta donde se cansaron.
	for t: float in [-16.6, -15.4, 15.4, 16.6]:
		var m := _dentro_ao(-0.3, 0, rumbo, t, 0.0)
		var mojon := Node3D.new()
		mojon.add_child(_pintar_rp(kit.cylinder(0.34, 0.26, 1.9, "piedra_sillar", Vector3(0, -0.6, 0), 8), "piedra"), true)
		mojon.add_child(_caja_rp(Vector3(0.62, 0.16, 0.62), "tiza", Vector3(0, 0.9, 0)), true)
		_armazon_ao(mojon, m.x, m.y, t * 0.7)
	pon("barca", 3.0, 7.4, 1.9, 1.0, 0.4)
	pon("barca", -4.0, -7.6, 1.5, 1.0, 0.4)
	marca("torno_hilo_2", "torno_hilo", "torno", "Aflojar el torno de la Medianera", -8.5, -0.7, "El hilo se afloja y la pared entera suspira. Se le cae un ladrillo, contento.", 1.15)
	marca("sobre_volado_3", "sobre_volado", "papeles", "Juntar el sobre", 6.9, 0.4, "Para Ramiro. Remitente: 'una vecina'. Hay una sola vecina.", 1.15)
	plantas(["juncos"], 10, 12.0, 16.0, 0.9, 1.3)
	brillo(-0.6, -2.6, 3.4, 1.4, 10.0)
	brillo(0.6, 3.0, 3.4, 1.4, 10.0)
	inscripcion("tabla", 10.4, 8.0, "Acta de la Medianera", "Se levanta esta pared para que nadie vea al otro. Se le hacen dos puertas por si alguien necesita algo.")
	manada("rp_mojones_a", ["mojon_caminante"], 3, 6.6, -10.4, 3.0)
	manada("rp_mojones_b", ["mojon_caminante"], 3, -8.4, 11.0, 3.0)
	manada("rp_alambres_m", ["alambrado_errante"], 2, -15.0, -8.6, 2.4)
	recurso("esencia", 14.6, -7.0)
	cofre(premio(2), 5.3, 3.9, 2.8, 1.15)
	zona_mision("rp_medianera", "La Medianera", 18.0)

func rp_restos() -> void:
	giro = 0.5
	# El Montón de los Restos: lo que no daba justo. Siete sillas, una rueda, tres cucharones y un reloj que atrasa para todos.
	_sin_pasto(0, 0, 9.0)
	for i in 9:
		var a := i * TAU / 9.0
		_bloque_cf(Vector3(2.3 + 0.3 * sin(i * 2.0), 1.8, 1.7), ["madera_tabla", "madera_viga", "madera_tabla"][i % 3], sin(a) * 3.5, cos(a) * 3.5, a + 0.2 * sin(i * 3.0), 0.5)
	_bloque_cf(Vector3(5.0, 1.7, 5.0), "madera_tabla", 0, 0, 0.3, 0.5)
	for i in 5:
		var a := i * TAU / 5.0 + 0.4
		var arcon := kit.block(Vector3(1.9, 1.24, 1.3), "madera_tabla")
		_pintar_rp(arcon.get_child(0) as MeshInstance3D, ["verde", "roble", "celeste", "pino", "gris"][i])
		_armazon_ao(arcon, sin(a) * 1.8, cos(a) * 1.8, a, 1.18)
	_armazon_ao(kit.block(Vector3(2.2, 1.4, 2.0), "madera_viga"), 0, 0, 0.8, 1.18)
	# Arriba de todo, el reloj: no hubo forma de repartir la hora.
	var reloj := Node3D.new()
	reloj.add_child(_caja_rp(Vector3(0.95, 2.8, 0.7), "roble"), true)
	reloj.add_child(_caja_rp(Vector3(1.2, 0.2, 0.9), "roble", Vector3(0, 2.75, 0)), true)
	_esfera_pm(reloj, 0.4, Vector3(0, 2.2, -0.4), 4.0)
	reloj.add_child(_caja_rp(Vector3(0.5, 1.2, 0.06), "hueco", Vector3(0, 0.4, -0.35)), true)
	reloj.add_child(_pintar_rp(kit.cylinder(0.15, 0.15, 0.05, "oro", Vector3(0.1, 0.6, -0.4), 14), "laton"), true)
	reloj.add_child(kit.solid(Vector3(0.95, 2.9, 0.7)), true)
	reloj.rotation.z = 0.08
	var peana := Node3D.new()
	peana.add_child(reloj, true)
	_armazon_ao(peana, 0, 0, 0.8, 2.55)
	for q: Array in [[3.2, 1.6, 0.4, 1.28], [-3.4, 0.9, 2.0, 1.28], [1.0, 3.5, 3.4, 1.28], [-1.8, -3.0, 5.0, 1.28], [6.4, -1.0, 1.2, 0.0], [-6.0, 3.6, 4.4, 0.0], [5.0, 4.8, 2.6, 0.0]]: # las siete sillas
		pon("silla", q[0], q[1], q[2], 1.0, q[3])
	pon("rueda", 3.4, -3.4, 0.9, 1.2, 0.0)
	for q: Array in [["cucharon", -3.0, 2.4, 0.4, 1.3], ["cucharon", 2.4, -2.6, 1.8, 1.3], ["cucharon", 0.4, -3.7, 3.0, 1.3], ["olla", -0.8, 3.7, 0.0, 1.28], ["libros", 3.7, -0.4, 0.6, 1.28], ["baul", 0.6, 1.9, 0.5, 2.4]]:
		pon(q[0], q[1], q[2], q[3], 1.0, q[4])
	pon("cama", -7.2, -3.6, 0.9)
	pon("carro", 7.8, 2.6, 2.4)
	pon("cartel", 0.2, 7.2, 0.0)
	pon("mesa", -5.2, 7.0, 0.7)
	farol(-3.0, 7.6)
	farol(5.6, -5.4)
	for q: Array in [[1, -6.6, -5.6, "Está tibio."], [2, 8.6, -4.8, "Tiene un botón adentro. De un pijama grande."], [3, -8.8, 5.4, "Alguien contó ovejas acá, y las ovejas se quedaron."], [4, 2.8, -9.6, "Cruje: hay una galletita de hace cuarenta años."]]:
		marca("vellon_lana_%d" % q[0], "vellon_lana", "vellon", "Juntar el vellón", q[1], q[2], q[3])
	marca("sobre_volado_4", "sobre_volado", "papeles", "Juntar el sobre", 6.8, 7.4, "Para don Amílcar. Adentro no hay carta: hay un cuarto de pan.")
	inscripcion("tabla", 2.0, 6.6, "Cartel del Montón", "Restos. No divisibles por cuatro. Llevar solo si hacen falta de verdad. Devolver nunca.")
	manada("rp_colchones_a", ["colchon_dividido"], 3, -11.6, -4.8, 2.8)
	manada("rp_colchones_b", ["colchon_dividido"], 2, 3.0, 13.0, 2.6)
	manada("rp_grullas_r", ["grulla_escritura"], 4, 11.6, -3.0, 3.2)
	manada("rp_carretas_r", ["carreta_coja"], 2, -8.8, 11.0, 2.8)
	manada("rp_carretillas_r", ["caballo_carretilla"], 2, 0.8, -13.6, 2.8)
	recurso("madera", 12.8, 5.4)
	recurso("mineral", -13.0, 2.6)
	cofre("raro", -4.2, -6.0, 0.8)
	zona_mision("rp_restos", "El Montón de los Restos", 17.0)

func rp_aserradero() -> void:
	giro = 0.0
	# El aserradero de Amílcar. Entraba una cosa y salían cuatro; ahora entra la gente y sale con dudas.
	_sin_pasto(0, 0, 12.0)
	# La sierra grande, bajo su tinglado.
	var tope := _cota(4, -4) + 5.6
	for q: Vector2 in [Vector2(-1.4, -8.0), Vector2(9.4, -8.0), Vector2(-1.4, 0.2), Vector2(9.4, 0.2)]:
		var pie := _cota(q.x, q.y) - 0.5
		_fijo(kit.block(Vector3(0.42, tope - pie, 0.42), "madera_viga"), Vector3(q.x, pie, q.y), 0.0, "Poste")
	_techo_cf(12.0, 9.6, 2.4, Vector3(4.0, tope, -3.9))
	for z_: float in [-8.0, 0.2]:
		_fijo(kit.box(Vector3(12.0, 0.4, 0.4), "madera_viga"), Vector3(4.0, tope - 0.36, z_), 0.0, "Solera")
	var sierra := Node3D.new()
	for s: float in [-1.0, 1.0]: # la mesada, con la ranura al medio
		sierra.add_child(kit.block(Vector3(6.0, 1.3, 1.1), "madera_viga", Vector3(0, -0.3, s * 0.72)), true)
		sierra.add_child(kit.block(Vector3(0.3, 2.7, 0.3), "madera_viga", Vector3(0, -0.2, s * 1.42)), true)
	var disco := Node3D.new()
	disco.add_child(_pintar_rp(kit.cylinder(1.9, 1.9, 0.1, "hierro", Vector3(0, -0.05, 0), 14), "acero"), true)
	for i in 22:
		var a := TAU * i / 22.0
		_sesgo_pm(disco, Vector3(0.34, 0.1, 0.34), "hierro", Vector3(sin(a) * 1.9, 0, cos(a) * 1.9), Vector3(0, a + 0.5, 0))
	disco.position.y = 1.5
	disco.rotation.x = PI * 0.5
	sierra.add_child(disco, true)
	sierra.add_child(kit.solid(Vector3(3.8, 3.4, 0.3)), true)
	var barra := _pintar_rp(kit.cylinder(0.14, 0.14, 3.0, "hierro", Vector3(0, 1.5, -1.5), 8), "hierro")
	barra.rotation.x = PI * 0.5
	sierra.add_child(barra, true)
	_armazon_ao(sierra, 4.0, -4.0, 0.0)
	# Todo lo que pasó por la hoja: los pedazos quedaron parejos, y separados.
	for q: Array in [[-6.6, -7.4, 0.3, Vector3(0.8, 2.3, 0.8), "pino"], [-10.0, -3.2, 1.2, Vector3(1.1, 0.8, 0.9), "roble"], [10.8, 5.0, 0.6, Vector3(0.7, 1.5, 0.7), "verde"], [-3.0, 10.4, 2.0, Vector3(1.3, 0.6, 1.2), "gris"]]:
		for i in 4:
			var pedazo := Node3D.new()
			var s := Vector2(-0.5 if i % 2 == 0 else 0.5, -0.5 if i < 2 else 0.5)
			var medida: Vector3 = q[3]
			pedazo.add_child(_caja_rp(medida + Vector3(0, 0.12, 0), q[4], Vector3(0, -0.12, 0)), true)
			pedazo.add_child(_caja_rp(Vector3(0.05, medida.y - 0.04, medida.z - 0.04), "corte", Vector3(-s.x * medida.x, 0.02, 0)), true)
			pedazo.add_child(_caja_rp(Vector3(medida.x - 0.04, medida.y - 0.04, 0.05), "corte", Vector3(0, 0.02, -s.y * medida.z)), true)
			pedazo.add_child(kit.solid(medida), true)
			var en := _dentro_ao(q[0], q[1], q[2], s.x * (medida.x + 0.5), s.y * (medida.z + 0.5))
			_armazon_ao(pedazo, en.x, en.y, q[2])
	# El pizarrón: cuatro por un cuarto, cien veces.
	var pizarra := Node3D.new()
	for s: float in [-1.0, 1.0]:
		pizarra.add_child(kit.block(Vector3(0.26, 4.3, 0.26), "madera_viga", Vector3(s * 3.0, -0.6, 0)), true)
	pizarra.add_child(_caja_rp(Vector3(5.8, 2.6, 0.12), "hueco", Vector3(0, 0.9, 0)), true)
	pizarra.add_child(kit.solid(Vector3(5.8, 2.9, 0.2), Vector3(0, 0.7, 0)), true)
	for h: float in [0.78, 3.48]:
		pizarra.add_child(kit.box(Vector3(6.1, 0.14, 0.22), "madera_viga", Vector3(0, h, 0)), true)
	for i in 8:
		var o := Vector3(2.2 - (i % 4) * 1.45, 2.6 if i < 4 else 1.35, -0.08)
		for q: Array in [[Vector3(0.05, 0.3, 0.04), Vector3(0, 0.36, 0), 0.0], [Vector3(0.5, 0.05, 0.04), Vector3(0, 0.12, 0), 0.0], [Vector3(0.05, 0.36, 0.04), Vector3(-0.06, -0.14, 0), 0.0],
				[Vector3(0.05, 0.24, 0.04), Vector3(0.08, -0.06, 0), -0.5], [Vector3(0.3, 0.05, 0.04), Vector3(0, -0.18, 0), 0.0], [Vector3(0.24, 0.04, 0.04), Vector3(-0.68, 0.12, 0), 0.0]]:
			_sesgo_pm(pizarra, q[0], "nieve", o + q[1], Vector3(0, 0, q[2]))
	_armazon_ao(pizarra, -5.4, 4.6, -0.66)
	# La balanza de fiel torcido: de un lado una piedra, del otro una pluma, y no hay caso.
	var balanza := Node3D.new()
	balanza.add_child(kit.block(Vector3(1.2, 0.7, 1.2), "piedra_tallada", Vector3(0, -0.4, 0)), true)
	balanza.add_child(kit.block(Vector3(0.24, 4.0, 0.24), "bronce", Vector3(0, 0.2, 0)), true)
	_soga_pm(balanza, Vector3(-2.3, 3.6, 0), Vector3(2.3, 4.2, 0), 0.18, "bronce")
	for s: float in [-1.0, 1.0]:
		var cuelga := 3.9 + s * 0.3
		for t: float in [-0.6, 0.6]:
			_soga_pm(balanza, Vector3(s * 2.3 + t, cuelga - 2.2, 0), Vector3(s * 2.3, cuelga, 0), 0.04, "hierro")
		balanza.add_child(_pintar_rp(kit.cylinder(0.5, 0.8, 0.16, "bronce", Vector3(s * 2.3, cuelga - 2.3, 0), 14), "laton"), true)
	balanza.add_child(kit.boulder(Vector3(0.8, 0.7, 0.8), "roca", 2, Vector3(-2.3, 1.72, 0)), true)
	_armazon_ao(balanza, 6.6, 9.0, 0.7)
	pon("pluma", 8.36, 7.52, 0.4, 1.0, 2.07)
	pon("lena", 0.6, 6.6, 0.4)
	pon("herramientas", 8.6, -1.6, 0.9)
	pon("silla", -0.4, 3.6, RegionKit.face(-0.4, 3.6, -5.4, 4.6))
	# El linde: la primera raya que se tiró en la isla, para probar la tiza.
	_raya_rp(Vector2(-14.0, 0.6), Vector2(-5.0, 0.6))
	farol(-2.4, 1.6)
	farol(1.6, 11.0)
	for q: Array in [["reparto_pizarra", -4.0, 2.8, -5.4, 4.6], ["reparto_sierra", 4.0, -1.6, 4.0, -4.0], ["reparto_taburete", -0.4, 3.6, -5.4, 4.6], ["reparto_linde", -7.6, -0.8, -14.0, 0.6]]:
		_punto(q[0], q[1], q[2], Vector2(q[3], q[4]))
	_vecino("amilcar", -2.6, 0.2)
	marca("torno_hilo_1", "torno_hilo", "torno", "Aflojar el torno del aserradero", 10.6, 1.4, "Gira solo tres vueltas, como quien se saca los zapatos.")
	inscripcion("tabla", 2.4, 8.2, "Tarifario del partidor", "Pan: cuatro cortes. Casa: once. Familia: no se cobra, pero avise antes para que me vaya.")
	manada("rp_metros_a", ["metro_plegable"], 4, 16.6, -13.8, 3.0)
	manada("rp_balanzas_a", ["balanza_zancuda"], 2, 16.0, 10.6, 2.8)
	manada("rp_tablones_a", ["ciempies_tablones"], 2, -12.0, -18.0, 2.8)
	recurso("madera", -12.6, 6.4)
	recurso("mineral", 0.0, 15.4)
	cofre(premio(2), -11.6, 9.0, 2.2)
	zona_mision("rp_aserradero", "El Aserradero de Amílcar", 20.0)

func rp_barca() -> void:
	giro = 0.0
	# La Barca Partida: la usaban los cuatro. Quedó media, de proa, con la manta de la familia puesta a secar desde entonces.
	_sin_pasto(0, 0, 9.0)
	var casco := Node3D.new()
	for i in 8:
		var t := i / 8.0
		var medio := 2.5 * (1.0 - t * t * 0.86)
		var alza := 1.3 * t * t
		casco.add_child(kit.block(Vector3(medio * 1.5, 0.34, 1.16), "madera_viga", Vector3(0, -0.36 + alza, 0.5 + i * 1.1)), true)
		for s: float in [-1.0, 1.0]:
			_sesgo_pm(casco, Vector3(0.16, 1.9, 1.18), "madera_tabla", Vector3(s * (medio * 0.75 + 0.42), 0.76 + alza, 0.5 + i * 1.1), Vector3(0, s * 0.09 * i * 0.6, -s * 0.44), true)
			_pintar_rp(casco.get_child(-1).get_child(0) as MeshInstance3D, "celeste" if i % 2 == 0 else "azul")
			_sesgo_pm(casco, Vector3(0.34, 0.14, 1.2), "madera_viga", Vector3(s * (medio * 0.75 + 0.84), 1.66 + alza, 0.5 + i * 1.1), Vector3(0, s * 0.09 * i * 0.6, 0))
	_soga_pm(casco, Vector3(0, 0.9, 8.9), Vector3(0, 3.9, 9.9), 0.4, "madera_viga") # la roda
	# El corte, a popa, donde se ve de qué estaba hecha.
	casco.add_child(_caja_rp(Vector3(3.8, 0.36, 0.1), "corte", Vector3(0, -0.36, -0.12)), true)
	for s: float in [-1.0, 1.0]:
		_sesgo_pm(casco, Vector3(0.22, 1.92, 0.1), "madera_tabla", Vector3(s * 2.295, 0.76, -0.12), Vector3(0, 0, -s * 0.44))
		_pintar_rp(casco.get_child(-1).get_child(0) as MeshInstance3D, "corte")
	for i in 3: # los bancos: Sabina, Ramiro, Ofelia; Bruno iba parado
		casco.add_child(kit.block(Vector3([4.4, 4.0, 3.3][i], 0.14, 0.5), "madera_tabla", Vector3(0, 0.62 + 0.16 * i, 1.4 + i * 2.0)), true)
	casco.add_child(kit.block(Vector3(0.26, 7.0, 0.26), "madera_viga", Vector3(0, -0.1, 3.1)), true)
	casco.add_child(kit.box(Vector3(4.6, 0.18, 0.18), "madera_viga", Vector3(0, 5.6, 3.1)), true)
	# La manta de cuatro colores, que nadie quiso cortar.
	for i in 4:
		casco.add_child(_caja_rp(Vector3(1.0, 1.1, 0.08), ["azul", "rojo", "verde", "amarillo"][i], Vector3(-1.55 + (i % 2) * 1.0, 4.5 - (i / 2) * 1.1, 3.0)), true)
	casco.add_child(_caja_rp(Vector3(2.1, 0.14, 0.1), "crema", Vector3(-1.05, 3.34, 3.0)), true)
	_armazon_ao(casco, 1.4, -4.4, 0.35)
	for q: Array in [[-1.6, -4.0, 0.5], [4.4, -3.2, -0.5], [3.8, 2.2, 0.35]]: # calzas
		_bloque_cf(Vector3(1.0, 0.8, 0.8), "madera_viga", q[0], q[1], q[2], 0.3)
	fogata(-6.4, 2.6)
	for q: Array in [["barril", -8.6, -1.4, 0.0], ["costal", -7.6, -2.4, 0.7], ["cana", -5.0, 5.0, 0.6], ["caja", 7.6, 4.4, 0.4]]:
		pon(q[0], q[1], q[2], q[3])
	farol(-3.6, -7.0)
	marca("torno_hilo_3", "torno_hilo", "torno", "Aflojar el torno de la barca", -5.6, -5.4, "Era el que la tenía atada a la mitad que falta. Del otro lado del hilo tiran una vez, y sueltan.")
	marca("sobre_volado_2", "sobre_volado", "papeles", "Juntar el sobre", 6.4, -6.6, "Para Bruno. Lo escribieron los tres, en tres lugares distintos, con la misma falta de ortografía.")
	inscripcion("tabla", -4.4, -1.4, "Tablita clavada en la quilla", "La otra mitad se la llevó la corriente. Si la ve, dígale que acá está la manta.")
	manada("rp_grullas_b", ["grulla_escritura"], 3, 9.4, 9.0, 2.8)
	manada("rp_llaves_b", ["llave_sin_puerta"], 3, -9.8, 8.8, 2.8)
	manada("rp_perros_b", ["perro_tironeado"], 2, 10.8, -4.6, 2.4)
	recurso("esencia", -12.4, -3.6)
	recurso("hierba", 2.0, 12.6)
	cofre(premio(2), 7.8, 1.4, -1.2)
	zona_mision("rp_barca", "La Barca Partida", 15.0)


# --- Punta de Rieles (18–19, 22–23), Ciudad de las Agujas ---
# El último barrio del tranvía. Nunca se pusieron de acuerdo en el nombre, así que el coche pasa y no para.

func _pintar_pr(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = RIELES._material(color, RIELES.LUCES, RIELES.PINTURAS, "rieles_")
	return mi

func _caja_pr(size: Vector3, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_pr(kit.box(size, "madera_tabla", at), color)

func _tubo_pr(abajo: float, arriba: float, alto: float, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_pr(kit.cylinder(abajo, arriba, alto, "hierro", at, 14), color)

## Cilindro acostado a lo largo de X, centrado en `at`.
func _rollo_pr(r: float, largo: float, color: String, at: Vector3) -> MeshInstance3D:
	var c := _tubo_pr(r, r, largo, color, at + Vector3(largo * 0.5, 0, 0))
	c.rotation.z = PI * 0.5
	return c

## Pieza pintada y torcida: `at` es su centro.
func _sesgo_pr(obra: Node3D, size: Vector3, color: String, at: Vector3, gira: Vector3, choca := false) -> void:
	_sesgo_pm(obra, size, "madera_tabla", at, gira, choca)
	_pintar_pr(obra.get_child(-1).get_child(0) as MeshInstance3D, color)

## Caño, cadena o cable pintado entre dos puntos.
func _cable_pr(obra: Node3D, a: Vector3, b: Vector3, grueso: float, color: String) -> void:
	_soga_pm(obra, a, b, grueso)
	_pintar_pr(obra.get_child(-1) as MeshInstance3D, color)

## Letra pintada. Sin girar mira a +Z.
func _letra_pr(obra: Node3D, texto: String, at: Vector3, rumbo := 0.0, pixel := 0.005, color := Color("23283a")) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 72
	l.pixel_size = pixel
	l.modulate = color
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.visibility_range_end = 60.0
	l.position = at
	l.rotation.y = rumbo
	obra.add_child(l, true)

## Punto de rutina que mira bien aunque el lugar esté girado.
func _punto_pr(nombre_: String, dx: float, dz: float, mx: float, mz: float) -> void:
	_punto(nombre_, dx, dz, Vector2(mx, mz))
	(root.get_child(-1) as Node3D).rotation.y -= giro

## Vía de `a` a `b`, apoyada en el suelo cada cuatro metros: balasto, durmientes y dos rieles.
func _via_pr(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 4.0))
	for i in n:
		var p0 := a.lerp(b, float(i) / n)
		var p1 := a.lerp(b, float(i + 1) / n)
		var h0 := _cota(p0.x, p0.y)
		var h1 := _cota(p1.x, p1.y)
		var medio := (p0 + p1) * 0.5
		var tramo := Node3D.new()
		var largo := snappedf(Vector2(p0.distance_to(p1), h1 - h0).length() + 0.1, 0.1)
		tramo.add_child(_caja_pr(Vector3(3.0, 0.5, largo), "piedra", Vector3(0, -0.4, 0)), true)
		for s: float in [-1.0, 1.0]:
			tramo.add_child(_caja_pr(Vector3(0.1, 0.16, largo), "acero", Vector3(s * 0.72, 0.2, 0)), true)
			tramo.add_child(_caja_pr(Vector3(0.22, 0.05, largo), "herrumbre", Vector3(s * 0.72, 0.17, 0)), true)
		for j in 4:
			tramo.add_child(_caja_pr(Vector3(2.4, 0.16, 0.3), "creosota", Vector3(0, 0.05, (j - 1.5) * largo * 0.25)), true)
		_armazon_ao(tramo, medio.x, medio.y, atan2(p1.x - p0.x, p1.y - p0.y), (h0 + h1) * 0.5 - _cota(medio.x, medio.y))
		tramo.rotation.x = -asin(clampf((h1 - h0) / p0.distance_to(p1), -0.5, 0.5))

## Vía en curva alrededor de `centro`, de un ángulo al otro.
func _curva_pr(centro: Vector2, r: float, desde: float, hasta: float) -> void:
	var n := maxi(2, roundi(r * absf(hasta - desde) / 3.6))
	for i in n:
		_via_pr(centro + Vector2.from_angle(lerpf(desde, hasta, float(i) / n)) * r, centro + Vector2.from_angle(lerpf(desde, hasta, float(i + 1) / n)) * r)

## Tope de fin de vía. La cara que recibe el golpe mira a −Z.
func _tope_pr(dx: float, dz: float, rumbo := 0.0) -> void:
	var tope := Node3D.new()
	for s: float in [-1.0, 1.0]:
		tope.add_child(_caja_pr(Vector3(0.3, 1.8, 0.34), "creosota", Vector3(s * 0.8, -0.5, 0)), true)
		_sesgo_pr(tope, Vector3(0.24, 2.0, 0.24), "creosota", Vector3(s * 0.8, 0.35, 0.7), Vector3(-0.8, 0, 0))
		tope.add_child(_caja_pr(Vector3(0.5, 0.5, 0.2), "hierro", Vector3(s * 0.72, 0.62, -0.32)), true)
	tope.add_child(_caja_pr(Vector3(2.6, 0.5, 0.3), "rojo", Vector3(0, 0.62, -0.1)), true)
	for i in 3:
		tope.add_child(_caja_pr(Vector3(0.3, 0.52, 0.32), "blanco", Vector3((i - 1) * 0.9, 0.61, -0.1)), true)
	tope.add_child(kit.solid(Vector3(2.6, 1.3, 1.0), Vector3(0, 0, 0.2)), true)
	_armazon_ao(tope, dx, dz, rumbo)

## Poste de la catenaria: el brazo sale hacia +Z y sostiene el cable a 5,9 m.
func _poste_pr(dx: float, dz: float, rumbo := 0.0, brazo := 2.6) -> void:
	var p_ := Node3D.new()
	p_.add_child(_tubo_pr(0.24, 0.2, 1.4, "hierro", Vector3(0, -0.6, 0)), true)
	p_.add_child(_tubo_pr(0.13, 0.09, 6.4, "verde", Vector3(0, 0.3, 0)), true)
	p_.add_child(_caja_pr(Vector3(0.08, 0.08, brazo + 0.3), "verde", Vector3(0, 6.2, brazo * 0.5)), true)
	_cable_pr(p_, Vector3(0, 5.2, 0), Vector3(0, 6.2, brazo * 0.55), 0.06, "hierro")
	p_.add_child(_tubo_pr(0.09, 0.05, 0.3, "blanco", Vector3(0, 5.92, brazo)), true)
	p_.add_child(kit.solid(Vector3(0.4, 4.0, 0.4)), true)
	_armazon_ao(p_, dx, dz, rumbo)

## Cable de trole de un punto al otro, a la altura de los brazos.
func _hilo_pr(a: Vector2, b: Vector2) -> void:
	var hilo := Node3D.new()
	_cable_pr(hilo, Vector3(0, 5.92, 0), Vector3(b.x - a.x, _cota(b.x, b.y) - _cota(a.x, a.y) + 5.92, b.y - a.y), 0.035, "hierro")
	_armazon_ao(hilo, a.x, a.y)

## Coche de tranvía a lo largo de Z, con la rueda apoyada en el riel. Sin `rodando` queda calzado sobre piedra, como casa.
func _coche_pr(largo: float, color: String, prendido: bool, rodando := true) -> Node3D:
	var c := Node3D.new()
	var caja_ := largo - 1.8
	if rodando:
		for z_: float in [-largo * 0.24, largo * 0.24]:
			for s: float in [-1.0, 1.0]:
				c.add_child(_rollo_pr(0.44, 0.14, "acero", Vector3(s * 0.72, 0.8, z_)), true)
				c.add_child(_rollo_pr(0.16, 0.24, "hierro", Vector3(s * 0.76, 0.8, z_)), true)
			c.add_child(_rollo_pr(0.07, 1.5, "hierro", Vector3(0, 0.8, z_)), true)
		c.add_child(_caja_pr(Vector3(1.1, 0.34, largo * 0.66), "hierro", Vector3(0, 0.62, 0)), true)
	else:
		c.add_child(kit.box(Vector3(2.2, 1.9, largo * 0.88), "piedra_partida", Vector3(0, -0.94, 0)), true)
	c.add_child(_caja_pr(Vector3(2.5, 0.22, largo), "roble", Vector3(0, 0.95, 0)), true)
	c.add_child(_caja_pr(Vector3(2.44, 0.95, caja_), color, Vector3(0, 1.17, 0)), true)
	c.add_child(_caja_pr(Vector3(2.5, 0.1, caja_ + 0.06), "crema", Vector3(0, 1.5, 0)), true)
	c.add_child(_caja_pr(Vector3(2.52, 0.09, caja_ + 0.08), "laton", Vector3(0, 2.06, 0)), true)
	c.add_child(_caja_pr(Vector3(2.3, 0.94, caja_ - 0.14), "ventana" if prendido else "vidrio", Vector3(0, 2.12, 0)), true)
	var vanos := int(caja_ / 1.1)
	for i in vanos + 1:
		c.add_child(_caja_pr(Vector3(2.46, 0.95, 0.14), "crema", Vector3(0, 2.12, lerpf(-0.5, 0.5, float(i) / vanos) * (caja_ - 0.14))), true)
	c.add_child(_caja_pr(Vector3(2.48, 0.3, caja_), "crema", Vector3(0, 3.06, 0)), true)
	c.add_child(_caja_pr(Vector3(2.76, 0.14, largo + 0.2), "creosota", Vector3(0, 3.36, 0)), true)
	c.add_child(_caja_pr(Vector3(1.5, 0.28, largo - 1.4), "crema", Vector3(0, 3.5, 0)), true)
	c.add_child(_caja_pr(Vector3(1.76, 0.1, largo - 1.0), "creosota", Vector3(0, 3.78, 0)), true)
	for t: float in [-1.0, 1.0]: # las dos plataformas, iguales: el coche no tiene atrás
		var punta := t * (largo * 0.5 - 0.08)
		c.add_child(_caja_pr(Vector3(2.3, 0.95, 0.14), color, Vector3(0, 1.17, punta)), true)
		c.add_child(_caja_pr(Vector3(2.4, 0.1, 0.2), "laton", Vector3(0, 2.1, punta)), true)
		for s: float in [-1.0, 1.0]:
			c.add_child(_caja_pr(Vector3(0.1, 1.26, 0.1), "hierro", Vector3(s * 1.1, 2.12, punta)), true)
			c.add_child(_caja_pr(Vector3(0.34, 0.1, 0.8), "roble", Vector3(s * 1.38, 0.62, t * (largo * 0.5 - 0.5))), true)
			c.add_child(_caja_pr(Vector3(0.06, 0.42, 0.7), "hierro", Vector3(s * 1.23, 0.62, t * (largo * 0.5 - 0.5))), true)
		var foco := _tubo_pr(0.24, 0.28, 0.16, "ventana" if prendido else "laton", Vector3(0, 1.72, punta + t * 0.06))
		foco.rotation.x = t * PI * 0.5
		c.add_child(foco, true)
		c.add_child(_caja_pr(Vector3(1.3, 0.4, 0.1), "tinta", Vector3(0, 2.98, punta)), true)
		_letra_pr(c, "0", Vector3(0, 3.17, punta + t * 0.06), 0.0 if t > 0.0 else PI, 0.004, Color("ffd48a"))
	if rodando:
		_cable_pr(c, Vector3(0, 3.86, 0), Vector3(0, 5.7, largo * 0.42), 0.07, "hierro")
	c.add_child(kit.solid(Vector3(2.5, 3.9, largo)), true)
	return c

## Lo que un barrio le agrega a un coche jubilado para vivir adentro: caño de cocina, puerta y escalón.
func _casa_coche_pr(largo: float, color: String, dx: float, dz: float, rumbo: float) -> void:
	var casa := _coche_pr(largo, color, true, false)
	casa.add_child(_tubo_pr(0.16, 0.16, 2.0, "hierro", Vector3(0.5, 3.6, largo * 0.24)), true)
	casa.add_child(_tubo_pr(0.3, 0.12, 0.24, "herrumbre", Vector3(0.5, 5.6, largo * 0.24)), true)
	casa.add_child(_caja_pr(Vector3(0.14, 1.96, 0.96), "pino", Vector3(-1.2, 1.17, 0.0)), true)
	casa.add_child(_caja_pr(Vector3(0.06, 0.1, 0.1), "laton", Vector3(-1.3, 2.05, 0.34)), true)
	for i in 3:
		casa.add_child(kit.block(Vector3(0.42, 1.3 + 0.3 * i, 1.4), "madera_viga", Vector3(-2.3 + 0.42 * i, -0.9, 0)), true)
	for z_: float in [-largo * 0.3, largo * 0.3]: # macetas bajo las ventanas
		casa.add_child(_caja_pr(Vector3(0.3, 0.24, 1.2), "roble", Vector3(-1.36, 1.78, z_)), true)
		casa.add_child(_caja_pr(Vector3(0.26, 0.2, 1.0), "cuero_verde", Vector3(-1.36, 2.0, z_)), true)
	_armazon_ao(casa, dx, dz, rumbo)
	var fuma := Vector2(0.5, largo * 0.24).rotated(-rumbo)
	humo(dx + fuma.x, dz + fuma.y, 6.0, 10, 0.5)

## La pizarrita que Pilar dejó en cada mirador: veintiocho palotes, y el catorce más corto. La cara mira a −Z.
func _cuenta_pr(n: int, dx: float, dz: float, rumbo: float, eco: String, dy := 0.0) -> void:
	var tabla := Node3D.new()
	tabla.add_child(_caja_pr(Vector3(0.12, 1.5, 0.12), "roble", Vector3(0, -0.4, 0.08)), true)
	tabla.add_child(_caja_pr(Vector3(1.0, 0.76, 0.08), "roble", Vector3(0, 0.96, 0)), true)
	tabla.add_child(_caja_pr(Vector3(0.88, 0.64, 0.1), "tinta", Vector3(0, 1.02, 0)), true)
	for i in 28:
		var corto := i == 13
		tabla.add_child(_caja_pr(Vector3(0.018, 0.09 if corto else 0.2, 0.02), "amarillo" if corto else "blanco", Vector3(0.38 - (i % 14) * 0.058, 1.38 - (i / 14) * 0.28, -0.05)), true)
	_armazon_ao(tabla, dx, dz, rumbo, dy)
	marca("cuenta_tiza_%d" % n, "cuenta_tiza", "obra", "Copiar la cuenta de tiza", dx, dz, eco, dy)

func pr_punta() -> void:
	giro = 0.0
	_sin_pasto(0, -4, 12.0)
	_sin_pasto(0, 8, 7.0)
	_via_pr(Vector2(-28, -7), Vector2(28, -7))
	for i in 4:
		_poste_pr(-24.0 + i * 16.0, -9.6)
	for i in 3:
		_hilo_pr(Vector2(-24.0 + i * 16.0, -7), Vector2(-8.0 + i * 16.0, -7))
	# El andén: el más prolijo de la línea, y el único que nadie estrenó.
	var piso := -INF
	for i in 13:
		piso = maxf(piso, maxf(_cota(-12.0 + i * 2.0, -5.0), _cota(-12.0 + i * 2.0, -1.4)) + 0.26)
	_fijo(kit.block(Vector3(24.0, 1.8, 4.0), "losa"), Vector3(0, piso - 1.8, -3.2), 0.0, "Anden")
	_fijo(kit.block(Vector3(25.6, 1.8, 0.8), "piedra_tallada"), Vector3(0, piso - 2.1, -0.8), 0.0, "Escalon")
	for s: float in [-1.0, 1.0]:
		_fijo(kit.block(Vector3(0.8, 1.8, 4.0), "piedra_tallada"), Vector3(s * 12.4, piso - 2.1, -3.2), 0.0, "Escalon")
	_fijo(_caja_pr(Vector3(23.8, 0.05, 0.3), "amarillo"), Vector3(0, piso, -4.9), 0.0, "Filo")
	var alero := Node3D.new()
	for i in 4:
		var x_ := -9.0 + i * 6.0
		alero.add_child(_tubo_pr(0.2, 0.16, 0.5, "hierro", Vector3(x_, 0, 0)), true)
		alero.add_child(_tubo_pr(0.1, 0.09, 3.3, "verde", Vector3(x_, 0.3, 0)), true)
		alero.add_child(kit.solid(Vector3(0.3, 3.4, 0.3), Vector3(x_, 0, 0)), true)
		for s: float in [-1.0, 1.0]:
			_cable_pr(alero, Vector3(x_, 2.7, 0), Vector3(x_, 3.72 + s * 0.12, s * 1.3), 0.08, "verde")
	alero.add_child(_caja_pr(Vector3(20.4, 0.2, 0.16), "verde", Vector3(0, 3.55, 0)), true)
	_sesgo_pr(alero, Vector3(21.0, 0.12, 4.0), "verde", Vector3(0, 3.78, 0), Vector3(-0.09, 0, 0))
	for i in 21: # el fleco de madera del alero
		alero.add_child(_caja_pr(Vector3(0.7, 0.34 + 0.12 * (i % 2), 0.05), "crema", Vector3(-10.0 + i, 3.24 - 0.12 * (i % 2), -1.98)), true)
	_fijo(alero, Vector3(0, piso, -2.6), 0.0, "Alero")
	for x_: float in [-6.0, 6.0]:
		var banco := Node3D.new()
		for s: float in [-1.0, 1.0]:
			banco.add_child(_caja_pr(Vector3(0.1, 0.46, 0.5), "hierro", Vector3(s * 1.2, 0, 0)), true)
			_sesgo_pr(banco, Vector3(0.08, 0.7, 0.08), "hierro", Vector3(s * 1.2, 0.74, 0.26), Vector3(0.2, 0, 0))
		banco.add_child(_caja_pr(Vector3(2.8, 0.08, 0.5), "pino", Vector3(0, 0.44, 0)), true)
		_sesgo_pr(banco, Vector3(2.8, 0.36, 0.06), "pino", Vector3(0, 0.86, 0.3), Vector3(0.2, 0, 0))
		banco.add_child(kit.solid(Vector3(2.8, 0.5, 0.5)), true)
		_fijo(banco, Vector3(x_, piso, -2.6), 0.0, "Banco")
	# El cartel: pintado diecinueve veces y raspado diecinueve.
	var tabla_y := _cota(-16.4, -4.4)
	var cartel := Node3D.new()
	for s: float in [-1.0, 1.0]:
		cartel.add_child(kit.block(Vector3(0.24, 4.3, 0.24), "madera_viga", Vector3(s * 2.3, -0.8, 0)), true)
		cartel.add_child(_tubo_pr(0.16, 0.02, 0.4, "laton", Vector3(s * 2.3, 3.5, 0)), true)
	cartel.add_child(_caja_pr(Vector3(4.7, 1.6, 0.12), "verde", Vector3(0, 1.7, 0)), true)
	cartel.add_child(_caja_pr(Vector3(4.36, 1.3, 0.18), "crema", Vector3(0, 1.85, 0)), true)
	for i in 9: # raspones
		_sesgo_pr(cartel, Vector3(0.5 + 0.17 * (i % 4), 0.05, 0.2), "arena", Vector3(-1.7 + 0.42 * i, 2.2 + 0.4 * sin(i * 2.3), 0), Vector3(0, 0, 0.3 * sin(i * 1.7)))
	_fijo(cartel, Vector3(-16.4, tabla_y, -4.4), 0.0, "Cartel")
	# La Línea Cero.
	var linea := LINEA_CERO.new()
	linea.coche = _coche_pr(10.0, "rojo", true)
	linea.coche.rotation.y = PI * 0.5
	for i in 6: # los pasajeros, contra el vidrio
		for s: float in [-1.0, 1.0]:
			var z_ := -3.0 + i * 1.18
			linea.coche.add_child(_caja_pr(Vector3(0.05, 0.44, 0.44), "pano", Vector3(s * 1.17, 2.14, z_)), true)
			linea.coche.add_child(_caja_pr(Vector3(0.05, 0.26, 0.24), "tinta", Vector3(s * 1.17, 2.6, z_)), true)
			_sesgo_pr(linea.coche, Vector3(0.05, 0.5, 0.1), "tinta", Vector3(s * 1.18, 2.72, z_ + 0.24), Vector3(0.35 * (1.0 if i % 2 == 0 else -0.4), 0, 0))
	linea.add_child(linea.coche, true)
	linea.letras = Node3D.new()
	linea.nombres = Node3D.new()
	for s: float in [-1.0, 1.0]:
		var cara := 0.0 if s > 0.0 else PI
		_letra_pr(linea.letras, "ACÁ", Vector3(0, 2.62, s * 0.13), cara, 0.011)
		_letra_pr(linea.nombres, "Progreso · Concordia · La Perseverancia · Kilómetro Cero · Villa Evelio · Punta Linda\nFin del Riel · Los Fundadores · Nueva Aguja · Lo de Pérez · Lo de Gómez · Pérez y Gómez\nSanta Paciencia · El Descanso · Andén Grande · La Hortensia · La Última · Casi Nada · Sin Nombre", Vector3(0, 2.05, s * 0.13), cara, 0.0012)
	for n: Node3D in [linea.letras, linea.nombres]:
		n.position = Vector3(-16.4, tabla_y - _cota(0, -7), 2.6)
		linea.add_child(n, true)
	_fijo(linea, Vector3(0, _cota(0, -7), -7), 0.0, "LineaCero")
	marca("cartel_aca", "cartel_aca", "obra", "Pintar el nombre en el cartel", -16.4, -3.2, "La pintura agarra a la primera. Diecinueve veces se había descascarado sola.")
	# La boletería, con su reloj.
	var kiosco := Node3D.new()
	kiosco.add_child(kit.block(Vector3(2.8, 0.9, 2.4), "piedra_tallada", Vector3(0, -0.66, 0)), true)
	kiosco.add_child(_caja_pr(Vector3(2.6, 1.0, 2.2), "azul", Vector3(0, 0.24, 0)), true)
	kiosco.add_child(_caja_pr(Vector3(2.4, 1.2, 2.0), "hueco", Vector3(0, 1.24, 0)), true)
	for q: Vector2 in [Vector2(-1.2, -1), Vector2(1.2, -1), Vector2(-1.2, 1), Vector2(1.2, 1)]:
		kiosco.add_child(_caja_pr(Vector3(0.2, 1.24, 0.2), "crema", Vector3(q.x, 1.22, q.y)), true)
	kiosco.add_child(_caja_pr(Vector3(2.4, 1.2, 0.1), "crema", Vector3(0, 1.24, -1.0)), true)
	kiosco.add_child(_caja_pr(Vector3(1.8, 0.08, 0.5), "roble", Vector3(0, 1.22, 1.26)), true)
	for i in 5: # los boletos de vuelta, en ristra
		kiosco.add_child(_caja_pr(Vector3(0.16, 0.5, 0.03), ["papel", "rosa", "celeste", "papel", "rosa"][i], Vector3(-0.7 + i * 0.34, 1.84, 1.04)), true)
	kiosco.add_child(_caja_pr(Vector3(3.2, 0.14, 2.9), "verde", Vector3(0, 2.44, 0)), true)
	kiosco.add_child(_caja_pr(Vector3(2.2, 0.34, 1.9), "verde", Vector3(0, 2.56, 0)), true)
	kiosco.add_child(_caja_pr(Vector3(2.0, 0.36, 0.08), "crema", Vector3(0, 2.08, 1.12)), true)
	_letra_pr(kiosco, "BOLETOS DE VUELTA", Vector3(0, 2.26, 1.17), 0.0, 0.0027)
	kiosco.add_child(_caja_pr(Vector3(0.2, 0.9, 0.2), "verde", Vector3(0, 2.86, 0)), true)
	kiosco.add_child(kit.solid(Vector3(2.6, 2.6, 2.2)), true)
	_esfera_pm(kiosco, 0.62, Vector3(0, 4.2, -0.14), 11.9)
	_armazon_ao(kiosco, 16.6, -2.8, -0.16)
	# Las casas, hechas con los coches que la compañía dio de baja.
	_casa_coche_pr(8.0, "verde", -19.0, 9.6, 3.64)
	_casa_coche_pr(9.2, "azul", 18.6, 12.4, -0.5)
	_casa_coche_pr(7.0, "amarillo", 0.6, 22.6, -1.45)
	# La cocina de Hortensia, al aire, de cara a la vía.
	pon("mesa", -12.0, 4.2, 0.2)
	pon("olla", -11.4, 7.6, 0.4)
	pon("costal", -14.4, 7.4, 1.1)
	for i in 5: # viandas atadas, una por día que falta
		_armazon_ao(_caja_pr(Vector3(0.26, 0.2, 0.26), ["papel", "rosa", "celeste"][i % 3]), -12.5 + i * 0.25, 4.2 + 0.1 * (i % 2), i * 0.7, 1.03)
	for x_: float in [-25.6, -21.4]:
		_bloque_cf(Vector3(0.14, 2.9, 0.14), "madera_viga", x_, 1.4, 0.0, 0.5)
	var ropa := Node3D.new()
	_cable_pr(ropa, Vector3(-2.1, 2.2, 0), Vector3(2.1, 2.2, 0), 0.03, "papel")
	for i in 4: # las camisas de Evelio, planchadas por si acaso
		ropa.add_child(_caja_pr(Vector3(0.62, 0.86, 0.05), ["blanco", "celeste", "blanco", "rosa"][i], Vector3(-1.4 + i * 0.94, 1.32, 0)), true)
		ropa.add_child(_caja_pr(Vector3(0.9, 0.22, 0.05), ["blanco", "celeste", "blanco", "rosa"][i], Vector3(-1.4 + i * 0.94, 1.97, 0)), true)
	_armazon_ao(ropa, -23.5, 1.4)
	marca("canasto_via", "canasto_via", "obra", "Poner la vianda en el gancho de la vía", -20.4, -4.6, "El gancho baja, se balancea y queda esperando. Esta noche, una mano va a tener que asomarse apenas.")
	var gancho := Node3D.new()
	gancho.add_child(_tubo_pr(0.1, 0.08, 3.2, "hierro", Vector3(0, -0.5, 0)), true)
	_cable_pr(gancho, Vector3(0, 2.6, 0), Vector3(0, 2.75, -1.0), 0.06, "hierro")
	_cable_pr(gancho, Vector3(0, 2.75, -1.0), Vector3(0, 2.2, -1.0), 0.03, "laton")
	gancho.add_child(_caja_pr(Vector3(0.44, 0.3, 0.36), "veta", Vector3(0, 1.9, -1.0)), true)
	_armazon_ao(gancho, -20.4, -4.3)
	# El medio del barrio.
	fogata(3.4, 8.6)
	pon("silla", 5.6, 7.4, RegionKit.face(5.6, 7.4, 3.4, 8.6))
	pon("silla", 1.4, 10.2, RegionKit.face(1.4, 10.2, 3.4, 8.6))
	pon("tablon_misiones", 8.8, 3.6, -0.5)
	pon("pozo", -5.4, 13.4, 0.3)
	pon("lena", 6.4, 10.6, 0.8)
	farol(-13.0, 0.6)
	farol(12.8, 1.0)
	farol(9.4, 17.4)
	marca("farol_parada_1", "farol_parada", "faro", "Encender el farol del andén", 10.6, -2.0, "Prende sin una queja. Hace diecinueve años que alguien le cambia el aceite todas las semanas.", piso - _cota(10.6, -2.0))
	for q: Array in [["parada_hortensia1", -10.4, 6.6, -11.4, 7.6], ["parada_hortensia2", -13.6, 4.8, -12.0, 4.2], ["parada_hortensia3", -18.6, -3.4, -18.6, -7.0], ["parada_hortensia4", -23.4, 2.6, -23.5, 1.4],
			["parada_remigio1", 16.4, -0.4, 16.6, -2.8], ["parada_remigio2", 5.6, 7.4, 3.4, 8.6], ["parada_remigio3", 21.6, -4.2, 28.0, -7.0], ["parada_remigio4", 10.4, 1.4, 12.8, 1.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("hortensia", -11.0, 5.8)
	_vecino("remigio", 15.0, 0.4)
	inscripcion("horario", 19.4, -0.8, "Horario de la Línea Cero", "SALE de las Agujas: al anochecer. LLEGA a: (en blanco). PARA en: (en blanco). Y con lápiz, abajo: «Pasa 21:40. Puntualísimo. R.»")
	manada("pr_grillos_p", ["grillo_timbre"], 3, -14.6, 24.0, 2.8)
	manada("pr_bolitas_p", ["bicho_bolita"], 4, 22.0, 20.0, 2.6)
	recurso("hierba", -26.0, 12.6)
	recurso("madera", 12.4, 23.4)
	cofre(premio(2), 23.4, 7.4, -1.9)
	plantas(["flor_a", "pasto_a", "helecho"], 14, 25.0, 28.0, 0.8, 1.2)
	zona_mision("pr_punta", "Punta de Rieles", 28.0)

func pr_cochera() -> void:
	giro = 0.35
	# La cochera vieja: dos fosas, dos coches que no salieron nunca más y el reglamento entero en la pared del fondo.
	for z_: float in [-14.0, -4.0, 6.0]:
		_sin_pasto(0, z_, 9.0)
	for s: float in [-1.0, 1.0]:
		_via_pr(Vector2(s * 4.0, -22.0), Vector2(s * 4.0, 10.0))
	var nave := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for i in 5:
			var z_ := -11.0 + i * 5.5
			nave.add_child(kit.block(Vector3(0.7, 2.2, 0.7), "ladrillo_oscuro", Vector3(s * 8.4, -1.2, z_)), true)
			nave.add_child(_tubo_pr(0.2, 0.16, 5.2, "verde", Vector3(s * 8.4, 1.0, z_)), true)
			nave.add_child(kit.solid(Vector3(0.5, 5.2, 0.5), Vector3(s * 8.4, 1.0, z_)), true)
			_cable_pr(nave, Vector3(s * 8.4, 4.8, z_), Vector3(s * 6.4, 6.1, z_), 0.14, "verde")
			_cable_pr(nave, Vector3(s * 8.4, 6.2, z_), Vector3(0, 9.4, z_), 0.22, "hierro")
		nave.add_child(_caja_pr(Vector3(0.3, 0.4, 23.0), "hierro", Vector3(s * 8.4, 5.9, 0)), true)
		for i in 4:
			if s < 0.0 or i != 1: # por ese hueco entran los monos
				nave.add_child(kit.block(Vector3(0.36, 2.6, 4.8), "ladrillo_oscuro", Vector3(s * 8.4, -1.2, -8.25 + i * 5.5)), true)
		var falda := Vector2(9.0, 3.4)
		for i in 5: # chapas de cada agua: faltan dos
			if (i == 1 and s < 0.0) or (i == 3 and s > 0.0):
				continue
			_sesgo_pr(nave, Vector3(falda.length() + 0.5, 0.12, 4.55), ["herrumbre", "hierro", "herrumbre", "hierro", "hierro"][i], Vector3(s * 4.55, 7.84, -9.2 + i * 4.6), Vector3(0, 0, -s * falda.angle()))
	for i in 5:
		nave.add_child(_caja_pr(Vector3(16.8, 0.26, 0.2), "hierro", Vector3(0, 6.1, -11.0 + i * 5.5)), true)
		nave.add_child(_caja_pr(Vector3(0.12, 3.2, 0.12), "hierro", Vector3(0, 6.2, -11.0 + i * 5.5)), true)
	nave.add_child(kit.block(Vector3(16.8, 7.4, 0.7), "ladrillo_oscuro", Vector3(0, -1.2, 11.6)), true)
	nave.add_child(_caja_pr(Vector3(4.6, 3.0, 0.12), "crema", Vector3(0, 1.1, 11.2)), true)
	nave.add_child(_caja_pr(Vector3(4.9, 0.16, 0.2), "verde", Vector3(0, 4.1, 11.18)), true)
	_letra_pr(nave, "REGLAMENTO DE LA LÍNEA CERO", Vector3(0, 3.7, 11.12), PI, 0.0042)
	_letra_pr(nave, "Art. 1. El coche se detiene\nsolo donde hay un nombre.\nArt. 2. No se aceptan nombres provisorios.\nArt. 3. Saludar es gratis.", Vector3(0, 2.4, 11.12), PI, 0.0042)
	_esfera_pm(nave, 1.0, Vector3(0, 7.6, -11.14), 9.67)
	_armazon_ao(nave, 0, 0)
	_armazon_ao(_coche_pr(9.0, "azul", false), -4.0, 3.6)
	# El otro, levantado sobre tacos y sin ruedas.
	for q: Vector2 in [Vector2(3.1, 0.4), Vector2(4.9, 0.4), Vector2(3.1, 6.0), Vector2(4.9, 6.0)]:
		_bloque_cf(Vector3(0.6, 2.0, 0.6), "madera_viga", q.x, q.y, 0.0, 0.3)
	var alzado := Node3D.new()
	var otro := _coche_pr(8.6, "verde", false, false)
	otro.get_child(0).free() # sin la base de piedra: cuelga de los tacos
	otro.position.y = 0.72
	alzado.add_child(otro, true)
	_armazon_ao(alzado, 4.0, 3.2)
	for i in 5: # las ruedas que le sacaron
		var rueda := Node3D.new()
		rueda.add_child(_tubo_pr(0.46, 0.46, 0.14, "acero"), true)
		rueda.add_child(_tubo_pr(0.18, 0.18, 0.24, "hierro"), true)
		_armazon_ao(rueda, 6.6 + 0.12 * sin(i * 2.0), -3.0, i * 0.5, i * 0.15 - 0.02)
	pon("banco_carpintero", -6.9, -5.4, 1.57)
	pon("herramientas", -6.8, -8.4, 1.57)
	pon("yunque", 0.2, -7.6, 0.4)
	pon("barril", 7.0, -6.0)
	pon("barril", 6.3, -6.7, 1.0)
	pon("escalera_mano", -1.9, 10.8, 0.0)
	# El estante de lo olvidado.
	pon("estanteria", 6.6, 10.7, 0.0)
	for i in 6:
		_armazon_ao(_caja_pr(Vector3(0.24, 0.2 + 0.06 * (i % 3), 0.3), ["cuero", "azul", "papel", "rojo", "roble", "celeste"][i]), 6.0 + 0.24 * i, 9.9, 0.4 * i, -0.02)
	marca("abrigo_catorce", "abrigo_catorce", "obra", "Revisar el abrigo del asiento catorce", 6.2, 9.4, "Es chico, de lana gris. En el bolsillo hay un boleto picado una sola vez: «Asiento 14. Menor. Baja sola». La fecha es de la primera noche.")
	marca("articulo_uno", "articulo_uno", "obra", "Leer el reglamento de la pared", 0.0, 10.2, "«Art. 1. El coche se detiene solo donde hay un nombre.» Alguien subrayó «nombre» con el dedo, en la mugre, y se fue corriendo.")
	_cuenta_pr(2, -9.6, -3.0, 1.57, "Veintiocho ventanas. Una raya más corta en la catorce, siempre en la catorce.")
	farol(-1.0, -13.4)
	brillo(0.0, 6.0, 4.6, 1.8, 12.0, Color("ffd48a"))
	inscripcion("placa", 1.9, 10.4, "Placa de la cochera", "Coches dados de baja: siete. Coches que se bajaron solos: no consta.")
	manada("pr_cachorros_c", ["tranvia_cachorro"], 3, 0.6, -20.6, 3.0)
	manada("pr_inspectores_c", ["inspector_linterna"], 3, 17.6, 4.0, 2.8)
	manada("pr_monos_c", ["mono_pasamanos"], 3, -18.0, 9.0, 3.0)
	recurso("mineral", -14.0, -14.6)
	recurso("madera", 14.4, -12.0)
	cofre("raro", -7.0, 8.6, 1.57)
	zona_mision("pr_cochera", "La Cochera Vieja", 24.0)

func pr_agujas() -> void:
	giro = -0.5
	# Una vía que se abre en cuatro. Casiana elige todas las noches por dónde va a no parar el tranvía.
	_sin_pasto(-9, -4, 8.0)
	_via_pr(Vector2(0, -22), Vector2(0, -8))
	for q: Vector2 in [Vector2(-11.6, 17.4), Vector2(-4.0, 20.0), Vector2(4.0, 20.0), Vector2(11.6, 17.4)]:
		_via_pr(Vector2(0, -8), q)
		_tope_pr(q.x, q.y, atan2(q.x, q.y + 8.0))
	# Las lanzas del cambio, pulidas de tanto uso.
	var cambio := Node3D.new()
	for i in 4:
		_sesgo_pr(cambio, Vector3(0.09, 0.1, 4.6), "acero", Vector3(-0.9 + 0.6 * i, 0.42, 2.2), Vector3(0, -0.36 + 0.24 * i, 0))
	cambio.add_child(_caja_pr(Vector3(6.2, 0.07, 0.1), "hierro", Vector3(-3.0, 0.34, 0.6)), true)
	_armazon_ao(cambio, 0, -8.4)
	# La cabina, sobre patas para ver venir el coche.
	var cabina := Node3D.new()
	for q: Vector2 in [Vector2(-1.8, -1.8), Vector2(1.8, -1.8), Vector2(-1.8, 1.8), Vector2(1.8, 1.8)]:
		cabina.add_child(kit.block(Vector3(0.3, 4.2, 0.3), "madera_viga", Vector3(q.x, -1.0, q.y)), true)
		cabina.add_child(_caja_pr(Vector3(0.18, 1.3, 0.18), "crema", Vector3(q.x, 4.4, q.y)), true)
	for s: float in [-1.0, 1.0]:
		_sesgo_pr(cabina, Vector3(0.14, 4.6, 0.14), "roble", Vector3(0, 1.5, s * 1.8), Vector3(0, 0, s * 0.95))
		_sesgo_pr(cabina, Vector3(0.14, 4.6, 0.14), "roble", Vector3(s * 1.8, 1.5, 0), Vector3(s * 0.95, 0, 0))
	cabina.add_child(kit.block(Vector3(4.6, 0.24, 4.6), "madera_tabla", Vector3(0, 3.2, 0)), true)
	cabina.add_child(_caja_pr(Vector3(3.9, 1.0, 3.9), "verde", Vector3(0, 3.44, 0)), true)
	cabina.add_child(_caja_pr(Vector3(3.6, 1.24, 3.6), "ventana", Vector3(0, 4.42, 0)), true)
	cabina.add_child(kit.solid(Vector3(3.9, 2.4, 3.9), Vector3(0, 3.4, 0)), true)
	cabina.add_child(kit.gable(5.0, 5.0, 1.5, "teja", Vector3(0, 5.7, 0)), true)
	for s: float in [-1.0, 1.0]:
		cabina.add_child(_caja_pr(Vector3(0.05, 0.9, 0.05), "hierro", Vector3(s * 2.2, 3.44, -2.2)), true)
	cabina.add_child(_caja_pr(Vector3(4.6, 0.06, 0.06), "hierro", Vector3(0, 4.34, -2.2)), true)
	_armazon_ao(cabina, -13.0, -9.6, 0.2)
	pon("escalera_mano", -10.6, -8.8, -1.37)
	# El banco de palancas, afuera: adentro no le entraban los brazos.
	var palancas := Node3D.new()
	palancas.add_child(kit.block(Vector3(3.2, 1.0, 0.7), "madera_viga", Vector3(0, -0.6, 0)), true)
	palancas.add_child(_caja_pr(Vector3(3.3, 0.06, 0.8), "laton", Vector3(0, 0.4, 0)), true)
	for i in 5:
		var tumbada := -0.34 if i == 2 else 0.3
		_sesgo_pr(palancas, Vector3(0.09, 1.3, 0.09), ["rojo", "azul", "amarillo", "verde", "blanco"][i], Vector3(-1.2 + i * 0.6, 1.0, -tumbada * 0.6), Vector3(-tumbada, 0, 0))
		_sesgo_pr(palancas, Vector3(0.14, 0.2, 0.14), "laton", Vector3(-1.2 + i * 0.6, 1.62, -tumbada * 1.2), Vector3(-tumbada, 0, 0))
	_armazon_ao(palancas, -6.2, -7.0)
	marca("palanca_ramal_1", "palanca_ramal", "obra", "Trabar la palanca del ramal", -6.2, -6.0, "La palanca amarilla cae hasta el fondo. Lejos, al oeste, un riel se acomoda como quien se hace a un lado.")
	# Dos señales de disco, una para cada humor.
	for q: Array in [[3.6, -12.0, "rojo"], [-3.4, 3.4, "verde"]]:
		var senal := Node3D.new()
		senal.add_child(_tubo_pr(0.1, 0.08, 4.4, "hierro", Vector3(0, -0.6, 0)), true)
		var disco := _tubo_pr(0.5, 0.5, 0.08, q[2], Vector3(0, 3.5, 0.04))
		disco.rotation.x = -PI * 0.5
		senal.add_child(disco, true)
		senal.add_child(_caja_pr(Vector3(0.24, 0.3, 0.24), "laton", Vector3(0, 2.4, 0)), true)
		senal.add_child(kit.solid(Vector3(0.3, 3.0, 0.3)), true)
		_armazon_ao(senal, q[0], q[1], 0.3)
	# La zorra de Casiana, estacionada con traba.
	var zorra := Node3D.new()
	for q: Vector2 in [Vector2(-0.72, -0.8), Vector2(0.72, -0.8), Vector2(-0.72, 0.8), Vector2(0.72, 0.8)]:
		zorra.add_child(_rollo_pr(0.3, 0.12, "hierro", Vector3(q.x, 0.66, q.y)), true)
	zorra.add_child(_caja_pr(Vector3(1.9, 0.14, 2.6), "pino", Vector3(0, 0.8, 0)), true)
	zorra.add_child(_caja_pr(Vector3(0.3, 0.9, 0.3), "hierro", Vector3(0, 0.94, 0)), true)
	_sesgo_pr(zorra, Vector3(0.1, 0.1, 2.2), "roble", Vector3(0, 1.86, 0), Vector3(0.24, 0, 0))
	zorra.add_child(kit.solid(Vector3(1.9, 1.0, 2.6)), true)
	_armazon_ao(zorra, -2.0, 6.0, -0.14)
	fogata(-14.6, -1.4)
	pon("silla", -16.4, -2.4, RegionKit.face(-16.4, -2.4, -14.6, -1.4))
	pon("mesa", -17.6, -5.0, 0.9)
	pon("caja", -9.4, -5.4, 0.3)
	farol(-8.6, -10.6)
	for q: Array in [["parada_casiana1", -6.2, -5.4, -6.2, -7.0], ["parada_casiana2", -16.4, -2.4, -14.6, -1.4], ["parada_casiana3", -4.2, -4.0, 0.0, -8.0], ["parada_casiana4", -9.6, -3.2, 0.0, -22.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("casiana", -7.4, -4.0)
	inscripcion("cuaderno", -8.0, -8.0, "Cuaderno de la guardagujas", "Ramal 1: derecho. Ramal 2: derecho. Ramal 3: derecho. Pueden ir por donde quieran. No paran en ninguno.")
	manada("pr_viboras_a", ["vibora_cambio"], 4, 13.4, -9.0, 2.8)
	manada("pr_semaforos_a", ["semaforo_zancudo"], 2, 8.0, 10.6, 2.4)
	manada("pr_zorras_a", ["zorra_manivela"], 3, -14.4, 14.6, 2.6)
	recurso("mineral", 16.6, 2.6)
	recurso("hierba", -20.0, 6.0)
	cofre(premio(2), -14.4, -14.0, 0.4)
	zona_mision("pr_agujas", "Las Cuatro Agujas", 22.0)

func pr_viaducto() -> void:
	giro = 1.0
	# El viaducto a ninguna parte: subía para esquivar una loma que no estaba. Se quedaron sin presupuesto en el aire.
	for i in 5:
		_sin_pasto(-20.0 + i * 8.0, 0, 3.4)
	var alturas := [_cota(-23.0, 0) - 0.05, 1.5, 3.1, 4.6, 5.9, 6.5]
	var obra := Node3D.new()
	for i in 6:
		var x_ := -23.0 + i * 7.6
		var tope: float = alturas[i] - 0.5
		if i > 0 and i < 5:
			obra.add_child(kit.block(Vector3(1.8, tope + 2.0, 3.0), "ladrillo_oscuro", Vector3(x_, -2.0, 0)), true)
			obra.add_child(kit.box(Vector3(2.3, 0.4, 3.5), "piedra_tallada", Vector3(x_, tope - 0.36, 0)), true)
			obra.add_child(kit.box(Vector3(2.4, 2.2, 3.6), "piedra_partida", Vector3(x_, -2.0, 0)), true)
		if i == 5:
			continue
		var paso := Vector2(7.6, alturas[i + 1] - alturas[i])
		var medio := Vector3(x_ + 3.8, (alturas[i] + alturas[i + 1]) * 0.5 - 0.25, 0)
		if i < 4: # el último tramo no llegó a tener piso
			_sesgo_pm(obra, Vector3(paso.length() + 0.12, 0.5, 4.0), "ladrillo_oscuro", medio, Vector3(0, 0, paso.angle()), true)
			for s: float in [-1.0, 1.0]:
				_sesgo_pr(obra, Vector3(paso.length(), 0.08, 0.08), "hierro", medio + Vector3(0, 1.2, s * 1.9), Vector3(0, 0, paso.angle()))
				for j in 3:
					obra.add_child(_caja_pr(Vector3(0.08, 1.05, 0.08), "hierro", Vector3(x_ + 1.2 + j * 2.5, lerpf(alturas[i], alturas[i + 1], (1.2 + j * 2.5) / 7.6) - 0.02, s * 1.9)), true)
				if i > 0: # el arranque de cada arco
					_sesgo_pm(obra, Vector3(2.4, 0.6, 2.8), "ladrillo_oscuro", Vector3(x_ + 3.8 + s * 2.2, medio.y - 0.82, 0), Vector3(0, 0, paso.angle() - s * 0.6))
			for j in 6:
				_sesgo_pr(obra, Vector3(0.3, 0.14, 2.4), "creosota", Vector3(x_ + 0.7 + j * 1.26, lerpf(alturas[i], alturas[i + 1], (0.7 + j * 1.26) / 7.6) + 0.06, 0), Vector3(0, 0, paso.angle()))
		for s: float in [-1.0, 1.0]: # el riel sigue solo hasta donde le dio el envión
			_sesgo_pr(obra, Vector3(paso.length() + 0.1, 0.16, 0.1), "acero", medio + Vector3(0, 0.46, s * 0.72), Vector3(0, 0, paso.angle()))
	for s: float in [-1.0, 1.0]:
		_sesgo_pr(obra, Vector3(2.6, 0.16, 0.1), "herrumbre", Vector3(16.2, 6.2 + 0.2 * s, s * 0.72), Vector3(0, 0, -0.6 + 0.2 * s))
	# El andamio del último pilar.
	for q: Vector2 in [Vector2(5.4, -2.6), Vector2(9.4, -2.6), Vector2(5.4, 2.6), Vector2(9.4, 2.6)]:
		obra.add_child(_caja_pr(Vector3(0.14, 9.0, 0.14), "pino", Vector3(q.x, -2.0, q.y)), true)
	for s: float in [-1.0, 1.0]:
		for h: float in [1.6, 3.6]:
			obra.add_child(_caja_pr(Vector3(4.6, 0.1, 0.8), "veta", Vector3(7.4, h, s * 2.7)), true)
	_armazon_ao(obra, 0, 0, 0.0)
	for q: Array in [["escombros", 13.8, 2.6, 0.4], ["escombros", 17.0, -3.0, 1.9], ["carro", 0.6, 6.4, 0.5], ["caja", -9.0, 4.4, 0.2], ["barril", -10.2, 4.8, 0.0], ["escalera_mano", 7.4, 3.5, 0.0]]:
		pon(q[0], q[1], q[2], q[3])
	for i in 9: # ladrillos que nadie devolvió
		_armazon_ao(kit.box(Vector3(1.2, 0.34, 0.6), "ladrillo_oscuro"), -4.6 + 0.1 * sin(i * 3.0), 5.4 + 0.66 * (i % 3), 0.05 * sin(i * 1.0), (i / 3) * 0.34 - 0.1)
	_cuenta_pr(3, 3.0, 1.5, 0.0, "Desde acá arriba contó también los techos. Uno. Y las ventanas, veintiocho. La catorce tiene un signo de pregunta.", 5.13 - _cota(3.0, 1.5))
	inscripcion("obra", -19.6, 3.6, "Tablón de obra", "VIADUCTO SUPERIOR. Plazo: 90 días. Motivo de la demora: falta la loma.")
	farol(-21.0, -3.6)
	manada("pr_carneros_v", ["carnero_tope"], 2, -3.6, -12.6, 2.6)
	manada("pr_bancos_v", ["banco_espera"], 3, 14.6, 11.4, 2.8)
	manada("pr_ciguenas_v", ["ciguena_trole"], 3, 19.4, -8.6, 2.8)
	recurso("mineral", 3.4, 13.4)
	recurso("madera", -14.4, 12.4)
	cofre("raro", 6.2, 0.9, -1.57, 5.67 - _cota(6.2, 0.9))
	zona_mision("pr_viaducto", "El Viaducto a Ninguna Parte", 24.0)

func pr_mesa() -> void:
	giro = 0.0
	# La mesa giratoria: daba vuelta los coches para mandarlos de regreso. Nadie regresó, así que gira para no oxidarse.
	_sin_pasto(0, 0, 10.0)
	root.add_child(_disco_pu(8.4, 1.5, "piedra_tallada", Vector3(0, -1.2, 0)), true)
	root.add_child(_pintar_pr(kit.cylinder(7.5, 7.5, 0.1, "hierro", Vector3(0, 0.28, 0), 14), "herrumbre"), true)
	for i in 24:
		var a := TAU * i / 24.0
		_fijo(_caja_pr(Vector3(0.24, 0.05, 0.7), "amarillo" if i % 2 == 0 else "hierro"), Vector3(cos(a) * 7.94, 0.3, sin(a) * 7.94), -a + PI * 0.5, "Marca")
	var puente := Node3D.new()
	puente.add_child(kit.block(Vector3(3.0, 0.2, 14.8), "madera_viga", Vector3.ZERO), true)
	for s: float in [-1.0, 1.0]:
		puente.add_child(_caja_pr(Vector3(0.1, 0.14, 14.8), "acero", Vector3(s * 0.72, 0.2, 0)), true)
		puente.add_child(_caja_pr(Vector3(0.24, 0.44, 14.8), "verde", Vector3(s * 1.5, 0.0, 0)), true)
		# El arco del que cuelga el peso, y las barras para empujar.
		_cable_pr(puente, Vector3(s * 1.5, 0.3, -6.6), Vector3(s * 1.5, 4.4, 0), 0.18, "verde")
		_cable_pr(puente, Vector3(s * 1.5, 0.3, 6.6), Vector3(s * 1.5, 4.4, 0), 0.18, "verde")
		puente.add_child(_caja_pr(Vector3(0.2, 4.3, 0.2), "verde", Vector3(s * 1.5, 0.1, 0)), true)
		puente.add_child(kit.solid(Vector3(0.3, 4.2, 0.3), Vector3(s * 1.5, 0.1, 0)), true)
		_sesgo_pr(puente, Vector3(0.12, 0.12, 2.6), "roble", Vector3(-s * 1.4, 1.0, s * 7.2), Vector3(0, 0.5, 0))
		puente.add_child(_caja_pr(Vector3(0.12, 0.9, 0.12), "hierro", Vector3(-s * 1.4, 0.16, s * 7.0)), true)
	puente.add_child(_caja_pr(Vector3(3.4, 0.24, 0.3), "verde", Vector3(0, 4.3, 0)), true)
	puente.add_child(_tubo_pr(0.24, 0.34, 0.3, "laton", Vector3(0, 4.02, 0)), true)
	_fijo(puente, Vector3(0, 0.36, 0), 0.62, "Puente")
	brillo(0.0, 0.0, 4.0, 2.0, 12.0, Color("ffd48a"))
	for i in 6: # los seis ramales, a distancias desparejas
		var a := 0.95 + i * TAU / 6.0
		var fin: float = [20.6, 15.0, 18.4, 21.0, 16.4, 19.0][i]
		var d := Vector2.from_angle(a)
		_via_pr(d * 8.9, d * fin)
		if i in [1, 2, 4, 5]:
			_tope_pr(d.x * fin, d.y * fin, atan2(d.x, d.y))
	# Dos vagones de carga que quedaron esperando turno.
	for q: Array in [[0.95, 15.4, "rojo"], [0.95 + PI, 16.0, "azul"]]:
		var d := Vector2.from_angle(q[0])
		var vagon := Node3D.new()
		for z_: float in [-1.4, 1.4]:
			for s: float in [-1.0, 1.0]:
				vagon.add_child(_rollo_pr(0.38, 0.14, "acero", Vector3(s * 0.72, 0.74, z_)), true)
		vagon.add_child(_caja_pr(Vector3(2.3, 0.24, 4.8), "creosota", Vector3(0, 0.96, 0)), true)
		for s: float in [-1.0, 1.0]:
			vagon.add_child(_caja_pr(Vector3(0.12, 1.1, 4.8), q[2], Vector3(s * 1.1, 1.2, 0)), true)
			vagon.add_child(_caja_pr(Vector3(2.3, 1.1, 0.12), q[2], Vector3(0, 1.2, s * 2.34)), true)
			for j in 3:
				vagon.add_child(_caja_pr(Vector3(0.1, 1.2, 0.16), "hierro", Vector3(s * 1.18, 1.16, -1.6 + j * 1.6)), true)
		vagon.add_child(kit.boulder(Vector3(2.0, 1.2, 4.2), "piedra_partida", 3, Vector3(0, 1.9, 0)), true)
		vagon.add_child(kit.solid(Vector3(2.3, 2.3, 4.8)), true)
		_armazon_ao(vagon, d.x * q[1], d.y * q[1], atan2(d.x, d.y))
	# La casilla del que la hacía girar.
	var casilla := Node3D.new()
	casilla.add_child(kit.block(Vector3(2.4, 3.2, 2.2), "madera_tabla", Vector3(0, -0.7, 0)), true)
	casilla.add_child(_caja_pr(Vector3(0.9, 1.9, 0.08), "verde", Vector3(-0.4, 0.05, -1.12)), true)
	casilla.add_child(_caja_pr(Vector3(0.7, 0.6, 0.08), "ventana", Vector3(0.7, 1.2, -1.12)), true)
	casilla.add_child(kit.gable(3.0, 2.9, 1.1, "teja", Vector3(0, 2.46, 0)), true)
	_armazon_ao(casilla, 11.6, -4.6, 1.2)
	marca("palanca_ramal_2", "palanca_ramal", "torno", "Trabar la mesa giratoria", 9.4, -3.3, "La mesa da media vuelta más, por costumbre, y se queda quieta. Todas las vías apuntan ahora al mismo lado.")
	inscripcion("libro", 9.8, -6.6, "Libro de vueltas", "Coches girados: ninguno. Vueltas dadas: 6.935. El mecanismo está impecable. Yo estoy un poco mareado.")
	manada("pr_rinos_m", ["rino_quitapiedras"], 2, -2.4, -16.4, 2.6)
	manada("pr_rieles_m", ["riel_encabritado"], 3, -17.6, 5.4, 2.8)
	manada("pr_yacares_m", ["yacare_pinza"], 2, 3.8, 18.0, 2.6)
	recurso("mineral", -13.0, -13.4)
	recurso("esencia", 18.4, 6.6)
	cofre(premio(2), 13.4, -9.4, 1.0)
	farol(9.0, -7.6)
	zona_mision("pr_mesa", "La Mesa Giratoria", 22.0)

func pr_subestacion() -> void:
	giro = 1.25
	# La usina del barrio. Le da corriente a un tranvía que no la necesita y, de paso, a todo lo que se cayó de él.
	_sin_pasto(0, -2, 11.0)
	var usina := Node3D.new()
	usina.add_child(kit.block(Vector3(9.0, 5.4, 5.6), "ladrillo_oscuro", Vector3(0, -1.0, 0)), true)
	usina.add_child(kit.box(Vector3(9.5, 0.3, 6.1), "piedra_tallada", Vector3(0, 4.3, 0)), true)
	usina.add_child(kit.gable(9.8, 6.4, 2.0, "teja", Vector3(0, 4.58, 0)), true)
	for i in 3:
		usina.add_child(kit.box(Vector3(1.5, 0.2, 0.2), "piedra_tallada", Vector3(-3.0 + i * 3.0, 3.5, -2.86)), true)
		if i != 1:
			usina.add_child(_caja_pr(Vector3(1.2, 1.9, 0.1), "ventana", Vector3(-3.0 + i * 3.0, 1.6, -2.84)), true)
			usina.add_child(_caja_pr(Vector3(0.08, 1.9, 0.14), "hierro", Vector3(-3.0 + i * 3.0, 1.6, -2.86)), true)
	usina.add_child(_caja_pr(Vector3(1.5, 2.9, 0.12), "verde", Vector3(0, 0.4, -2.84)), true)
	usina.add_child(_caja_pr(Vector3(1.0, 0.7, 0.05), "amarillo", Vector3(0, 1.9, -2.92)), true)
	_letra_pr(usina, "NO TOCAR\n(EN SERIO)", Vector3(0, 2.25, -2.96), PI, 0.0028)
	usina.add_child(_tubo_pr(0.5, 0.4, 5.0, "herrumbre", Vector3(3.4, 4.6, 1.4)), true)
	_armazon_ao(usina, 0, 9.4)
	humo(3.4, 10.8, 9.8, 14, 0.9)
	# El pórtico de barras: dos arcos y los aisladores colgando.
	var portico := Node3D.new()
	for z_: float in [-3.6, 3.6]:
		for s: float in [-1.0, 1.0]:
			for t: float in [-0.35, 0.35]:
				portico.add_child(_caja_pr(Vector3(0.12, 8.0, 0.12), "hierro", Vector3(s * 6.0 + t, -1.0, z_)), true)
			for i in 6:
				_sesgo_pr(portico, Vector3(0.07, 1.3, 0.07), "hierro", Vector3(s * 6.0, 0.6 + i * 1.08, z_), Vector3(0, 0, 0.62 if i % 2 == 0 else -0.62))
			portico.add_child(kit.solid(Vector3(0.9, 6.0, 0.3), Vector3(s * 6.0, 0, z_)), true)
		portico.add_child(_caja_pr(Vector3(13.0, 0.3, 0.24), "hierro", Vector3(0, 6.8, z_)), true)
		for i in 3:
			var x_ := -3.6 + i * 3.6
			for j in 4:
				portico.add_child(_tubo_pr(0.1 + 0.08 * (j % 2), 0.18 - 0.08 * (j % 2), 0.2, "blanco", Vector3(x_, 6.0 + j * 0.2, z_)), true)
	for i in 3:
		portico.add_child(_caja_pr(Vector3(0.07, 0.07, 7.4), "laton", Vector3(-3.6 + i * 3.6, 5.94, 0)), true)
	_armazon_ao(portico, 0, -1.6)
	# Los tres transformadores, con sus nombres de familia.
	for i in 3:
		var trafo := Node3D.new()
		trafo.add_child(kit.block(Vector3(2.4, 1.0, 1.9), "piedra_tallada", Vector3(0, -0.72, 0)), true)
		trafo.add_child(_caja_pr(Vector3(1.9, 1.7, 1.3), ["verde", "azul", "verde"][i], Vector3(0, 0.28, 0)), true)
		for j in 5: # las aletas
			for s: float in [-1.0, 1.0]:
				trafo.add_child(_caja_pr(Vector3(0.1, 1.3, 0.3), ["verde", "azul", "verde"][i], Vector3(-0.7 + j * 0.35, 0.4, s * 0.76)), true)
		for j in 3:
			for h in 3:
				trafo.add_child(_tubo_pr(0.16 - 0.03 * h, 0.1 - 0.02 * h, 0.2, "blanco", Vector3(-0.6 + j * 0.6, 1.98 + h * 0.2, 0)), true)
			trafo.add_child(_tubo_pr(0.05, 0.03, 0.2, "chispa" if (i + j) % 2 == 0 else "laton", Vector3(-0.6 + j * 0.6, 2.56, 0)), true)
		_cable_pr(trafo, Vector3(0, 2.7, 0), Vector3(0, 5.94, 0), 0.04, "hierro")
		trafo.add_child(kit.solid(Vector3(1.9, 2.4, 1.3)), true)
		_armazon_ao(trafo, -3.6 + i * 3.6, -1.6)
	brillo(0.0, -1.6, 3.4, 2.6, 13.0, Color("9cd8ff"))
	var llave := Node3D.new()
	for s: float in [-1.0, 1.0]:
		llave.add_child(_caja_pr(Vector3(0.12, 2.3, 0.12), "hierro", Vector3(s * 0.5, -0.5, 0.1)), true)
		llave.add_child(_caja_pr(Vector3(0.1, 0.16, 0.14), "laton", Vector3(s * 0.22, 1.5, -0.1)), true)
		llave.add_child(_caja_pr(Vector3(0.1, 0.16, 0.14), "laton", Vector3(s * 0.22, 0.96, -0.1)), true)
		_cable_pr(llave, Vector3(s * 0.22, 1.0, -0.16), Vector3(s * 0.22, 1.5, -0.44), 0.05, "laton")
	llave.add_child(_caja_pr(Vector3(1.2, 1.1, 0.08), "tinta", Vector3(0, 0.75, 0)), true)
	llave.add_child(_caja_pr(Vector3(0.7, 0.1, 0.1), "rojo", Vector3(0, 1.45, -0.44)), true)
	llave.add_child(kit.solid(Vector3(1.2, 1.9, 0.3)), true)
	_armazon_ao(llave, 2.2, 5.9)
	# El alambrado, con el agujero por donde entra todo el mundo.
	for q: Array in [[-7.6, -8.2, 0.0], [-4.2, -8.2, 0.0], [4.4, -8.2, 0.0], [7.8, -8.2, 0.0], [-9.4, -6.4, 1.57], [-9.4, -3.0, 1.57], [9.6, -6.4, 1.57], [9.6, 0.6, 1.4]]:
		pon("cerca", q[0], q[1], q[2])
	pon("caja", -5.8, 5.6, 0.3)
	pon("barril", 5.8, 5.4)
	marca("palanca_ramal_3", "palanca_ramal", "obra", "Bajar la llave de la usina", 2.2, 5.0, "La llave baja con un chispazo celeste. En el pórtico, los tres cables dejan de zumbar cada uno su canción y zumban la misma.")
	_cuenta_pr(4, -6.2, 9.0, 0.4, "«28. Otra vez 28. La 14 no mira para afuera: mira para acá.»")
	inscripcion("parte", 6.4, 7.6, "Parte de la usina", "Consumo de la Línea Cero: nulo. Consumo del barrio: ídem. Consumo de los grillos: preocupante.")
	manada("pr_mantis_s", ["mantis_pantografo"], 2, -15.6, -8.4, 2.6)
	manada("pr_ciguenas_s", ["ciguena_trole"], 2, 15.6, -7.6, 2.6)
	manada("pr_grillos_s", ["grillo_timbre"], 4, -12.6, 12.4, 2.8)
	recurso("esencia", 12.6, 12.0)
	recurso("mineral", 0.8, -15.4)
	cofre("raro", 6.4, 12.8, 2.6)
	farol(2.6, -10.4)
	zona_mision("pr_subestacion", "La Usina del Fondo", 20.0)

func pr_letreros() -> void:
	giro = 0.0
	# Los diecinueve nombres que perdieron, plantados en caracol por el que los pintó.
	_sin_pasto(0, 0, 6.0)
	var nombres := ["Progreso", "Concordia", "La Perseverancia", "Kilómetro Cero", "Villa Evelio", "Punta Linda", "Fin del Riel", "Los Fundadores", "Nueva Aguja", "Lo de Pérez",
		"Lo de Gómez", "Pérez y Gómez", "Santa Paciencia", "El Descanso", "Andén Grande", "La Hortensia", "La Última", "Casi Nada", "Sin Nombre"]
	for i in nombres.size():
		var a := 0.4 + i * 0.62
		var r := 6.4 + i * 0.6
		var letrero := Node3D.new()
		var alto := 1.5 + 0.28 * (i % 3)
		for s: float in ([-0.8, 0.8] if i % 4 == 0 else [0.0]):
			letrero.add_child(kit.box(Vector3(0.14, alto + 1.3, 0.14), "madera_viga", Vector3(s, -0.7, 0.1)), true)
		var ancho := 1.1 + 0.105 * String(nombres[i]).length()
		letrero.add_child(_caja_pr(Vector3(ancho, 0.6, 0.08), ["crema", "celeste", "blanco", "papel", "rosa"][i % 5], Vector3(0, alto, 0)), true)
		letrero.add_child(_caja_pr(Vector3(ancho + 0.14, 0.08, 0.12), ["verde", "roble", "rojo", "azul"][i % 4], Vector3(0, alto + 0.6, 0)), true)
		_letra_pr(letrero, nombres[i], Vector3(0, alto + 0.3, -0.05), PI, 0.0042)
		_sesgo_pr(letrero, Vector3(ancho * 0.92, 0.06, 0.02), "rojo", Vector3(0, alto + 0.3, -0.06), Vector3(0, 0, 0.12 * sin(i * 1.9)))
		if i % 3 == 1:
			_sesgo_pr(letrero, Vector3(ancho * 0.86, 0.06, 0.02), "rojo", Vector3(0, alto + 0.3, -0.065), Vector3(0, 0, -0.16))
		letrero.add_child(kit.solid(Vector3(0.24, alto + 0.6, 0.24), Vector3(0, 0, 0.1)), true)
		_armazon_ao(letrero, cos(a) * r, sin(a) * r, RegionKit.face(cos(a) * r, sin(a) * r, 0, 0) + 0.25 * sin(i * 2.7))
		if i in [3, 6, 9, 14, 18]: # los cinco que hay que leer
			var n := [3, 6, 9, 14, 18].find(i)
			marca("nombre_tachado_%d" % (n + 1), "nombre_tachado", "obra", "Leer el nombre tachado", cos(a) * (r - 1.1), sin(a) * (r - 1.1),
				["«Kilómetro Cero.» Atrás: «Lo tacharon porque daba a entender que no habíamos llegado a nada».", "«Fin del Riel.» Atrás: «Hortensia lloró. Se tachó por unanimidad, la única vez».",
				"«Lo de Pérez.» Atrás: «Tachado por Gómez». Debajo: «Gómez votó dos veces». Debajo: «Pérez también».", "«Andén Grande.» Atrás: «El andén mide veinticuatro metros. No da».",
				"«Sin Nombre.» Atrás: «El coche casi frena con este. Lo juro. Después leyó mejor y siguió»."][n])
	# El taller, que es un toldo y un caballete.
	pon("toldo", 0.0, 1.2, 0.0)
	var caballete := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_cable_pr(caballete, Vector3(s * 0.7, -0.2, -0.1), Vector3(s * 0.1, 2.3, 0.1), 0.09, "roble")
	_cable_pr(caballete, Vector3(0, -0.2, 0.9), Vector3(0, 2.2, 0.1), 0.09, "roble")
	caballete.add_child(_caja_pr(Vector3(1.2, 0.08, 0.2), "roble", Vector3(0, 0.8, -0.1)), true)
	_sesgo_pr(caballete, Vector3(2.0, 0.8, 0.06), "crema", Vector3(0, 1.32, -0.08), Vector3(0.08, 0, 0))
	caballete.add_child(kit.solid(Vector3(1.4, 1.8, 0.5)), true)
	_armazon_ao(caballete, -2.6, -1.2, 0.5)
	for i in 7: # tachos de pintura, chorreados
		var tacho := Node3D.new()
		tacho.add_child(_tubo_pr(0.17, 0.19, 0.36, "acero", Vector3(0, -0.04, 0)), true)
		tacho.add_child(_tubo_pr(0.16, 0.16, 0.03, ["rojo", "azul", "amarillo", "verde", "blanco", "rosa", "tinta"][i], Vector3(0, 0.3, 0)), true)
		tacho.add_child(_caja_pr(Vector3(0.05, 0.2, 0.05), ["rojo", "azul", "amarillo", "verde", "blanco", "rosa", "tinta"][i], Vector3(0.17, 0.1, 0)), true)
		_armazon_ao(tacho, -4.2 + 0.42 * i, 0.4 + 0.3 * (i % 2), i * 0.8)
	pon("mesa", 2.2, -1.6, 0.4)
	pon("silla", 1.8, 2.4, RegionKit.face(1.8, 2.4, 0.0, -1.0))
	pon("escalera_mano", 1.4, 0.7, 0.0)
	farol(3.4, 1.6)
	for q: Array in [["parada_wenceslao1", -2.0, -2.2, -2.6, -1.2], ["parada_wenceslao2", 1.8, 2.4, 0.0, -1.0], ["parada_wenceslao3", 2.0, -2.8, 2.2, -1.6], ["parada_wenceslao4", -3.6, 2.6, -8.0, 6.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("wenceslao", -0.8, -2.6)
	inscripcion("acta", 4.4, -3.0, "Acta de la asamblea", "Orden del día: ponerle nombre a la parada. Resultado: se pasa a cuarto intermedio hasta mañana. (Hay 6.934 hojas iguales debajo.)")
	manada("pr_pavos_l", ["pavo_boletos"], 4, -17.2, -9.6, 2.4)
	manada("pr_monos_l", ["mono_pasamanos"], 2, 16.6, 12.0, 2.4)
	recurso("hierba", -13.0, 14.6)
	recurso("madera", 17.6, -8.0)
	cofre(premio(2), 5.0, 5.4, 0.8)
	zona_mision("pr_letreros", "La Loma de los Nombres", 19.0)

## Pila de durmientes cruzados de a cinco.
func _pila_pr(dx: float, dz: float, rumbo: float, capas: int) -> void:
	var pila := Node3D.new()
	for c in capas:
		for i in 5:
			var palo := _caja_pr(Vector3(2.7, 0.24, 0.36), "creosota" if (i + c) % 3 else "roble", Vector3(0, c * 0.24 - 0.1, (i - 2) * 0.56) if c % 2 == 0 else Vector3((i - 2) * 0.56, c * 0.24 - 0.1, 0))
			palo.rotation.y = 0.0 if c % 2 == 0 else PI * 0.5
			pila.add_child(palo, true)
	pila.add_child(kit.solid(Vector3(2.7, capas * 0.24, 2.7), Vector3(0, -0.1, 0)), true)
	_armazon_ao(pila, dx, dz, rumbo)

func pr_durmientes() -> void:
	giro = 2.2
	# El corralón de los durmientes. Hacen honor al nombre, salvo de noche.
	_sin_pasto(0, 0, 9.0)
	for q: Array in [[-7.0, -6.4, 0.1, 9], [-3.4, -7.0, -0.2, 6], [-8.2, -1.6, 0.3, 7], [6.4, -5.6, 0.7, 10], [8.0, 0.4, 0.0, 5], [4.6, 7.4, -0.4, 8], [-4.8, 7.8, 0.9, 6], [0.6, 10.4, 0.2, 4]]:
		_pila_pr(q[0], q[1], q[2], q[3])
	# La cabria de tres patas, con uno colgado a medio camino.
	var cabria := Node3D.new()
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		_cable_pr(cabria, Vector3(cos(a) * 2.6, -0.5, sin(a) * 2.6), Vector3(0, 6.0, 0), 0.22, "roble")
	cabria.add_child(_rollo_pr(0.3, 0.2, "hierro", Vector3(0, 5.5, 0)), true)
	_cable_pr(cabria, Vector3(0, 5.3, 0), Vector3(0, 3.1, 0), 0.05, "acero")
	for s: float in [-1.0, 1.0]:
		_cable_pr(cabria, Vector3(0, 3.1, 0), Vector3(s * 0.9, 2.4, 0), 0.05, "acero")
	cabria.add_child(_caja_pr(Vector3(2.7, 0.26, 0.38), "creosota", Vector3(0, 2.16, 0)), true)
	_armazon_ao(cabria, 0.4, 0.6)
	# La cama de uno que no podía dormir: almohada, manta y vaso de agua.
	var cama := Node3D.new()
	for z_: float in [-0.9, 0.9]:
		cama.add_child(_caja_pr(Vector3(1.0, 0.44, 0.2), "roble", Vector3(0, -0.14, z_)), true)
	cama.add_child(_caja_pr(Vector3(0.44, 0.28, 2.7), "creosota", Vector3(0, 0.3, 0)), true)
	cama.add_child(_caja_pr(Vector3(0.7, 0.12, 1.7), "celeste", Vector3(0, 0.56, 0.4)), true)
	cama.add_child(_caja_pr(Vector3(0.74, 0.3, 1.7), "celeste", Vector3(0, 0.28, 0.42)), true)
	cama.add_child(_caja_pr(Vector3(0.6, 0.16, 0.4), "blanco", Vector3(0, 0.58, -1.0)), true)
	cama.add_child(_tubo_pr(0.07, 0.08, 0.18, "vidrio", Vector3(0.7, 0.56, -1.0)), true)
	cama.add_child(_caja_pr(Vector3(0.4, 0.62, 0.4), "pino", Vector3(0.7, -0.06, -1.0)), true)
	cama.add_child(kit.solid(Vector3(0.9, 0.6, 2.7)), true)
	_armazon_ao(cama, -1.6, -3.4, 1.1)
	for i in 7: # los que están tirados, roncando
		_armazon_ao(_caja_pr(Vector3(2.7, 0.24, 0.36), "creosota" if i % 2 else "roble"), 1.6 + 1.5 * cos(i * 2.1), -10.6 + 1.3 * sin(i * 1.7), i * 0.9, -0.06)
	pon("carro", 9.8, -8.4, 0.8)
	pon("lena", 2.4, 4.2, 1.2)
	pon("barril", -10.6, 2.2)
	farol(-1.0, 4.6)
	marca("vianda_perdida_2", "vianda_perdida", "carga", "Recuperar la vianda", 3.4, -2.6, "Milanesa. Un durmiente la usaba de almohada y todavía está tibia, no se sabe si de horno o de siesta.")
	inscripcion("cartel", -11.4, -5.0, "Cartel del corralón", "SILENCIO. Hay durmientes. Si uno se levanta y camina, acompañarlo despacio hasta la pila. No despertarlo: se acuerda del árbol.")
	manada("pr_durmientes_d", ["durmiente_sonambulo"], 4, 13.4, 9.4, 3.0)
	manada("pr_yacares_d", ["yacare_pinza"], 2, -14.4, 7.0, 2.6)
	manada("pr_zorras_d", ["zorra_manivela"], 2, 15.6, -4.6, 2.2)
	recurso("madera", -11.4, -12.0)
	recurso("madera", 9.0, 14.6)
	cofre(premio(2), -9.6, 10.6, 2.2)
	zona_mision("pr_durmientes", "El Corralón de los Durmientes", 19.0)

func pr_oficina() -> void:
	giro = -0.2
	# La oficina de la compañía. Se fueron todos menos el expediente.
	_sin_pasto(0, 1, 10.0)
	var casa := Node3D.new()
	casa.add_child(kit.block(Vector3(15.4, 1.6, 12.4), "losa", Vector3(0, -1.36, 0)), true)
	casa.add_child(kit.block(Vector3(9.0, 1.4, 3.6), "piedra_tallada", Vector3(0, -1.36, -7.4)), true) # el umbral del pórtico
	casa.add_child(kit.block(Vector3(15.0, 5.0, 0.6), "piedra_sillar", Vector3(0, 0.2, 5.9)), true)
	for s: float in [-1.0, 1.0]:
		casa.add_child(kit.block(Vector3(0.6, 5.0 if s < 0.0 else 3.2, 12.0), "piedra_sillar", Vector3(s * 7.4, 0.2, 0)), true)
		casa.add_child(kit.block(Vector3(5.6, 5.0, 0.6), "piedra_sillar", Vector3(s * 4.6, 0.2, -5.9)), true)
		casa.add_child(_caja_pr(Vector3(1.5, 2.0, 0.7), "ventana", Vector3(s * 4.8, 1.5, -5.9)), true)
		casa.add_child(kit.box(Vector3(1.9, 0.24, 0.9), "piedra_tallada", Vector3(s * 4.8, 1.28, -5.9)), true)
		casa.add_child(kit.box(Vector3(1.9, 0.3, 0.9), "piedra_tallada", Vector3(s * 4.8, 3.5, -5.9)), true)
		for x_: float in [1.5, 3.9]: # las cuatro columnas
			casa.add_child(kit.cylinder(0.42, 0.34, 4.4, "piedra_tallada", Vector3(s * x_, 0.02, -8.6), 14), true)
			casa.add_child(kit.box(Vector3(1.0, 0.3, 1.0), "piedra_tallada", Vector3(s * x_, 4.4, -8.6)), true)
			casa.add_child(kit.solid(Vector3(0.8, 4.4, 0.8), Vector3(s * x_, 0, -8.6)), true)
	casa.add_child(kit.box(Vector3(4.0, 1.5, 0.6), "piedra_sillar", Vector3(0, 3.7, -5.9)), true)
	casa.add_child(kit.box(Vector3(9.4, 0.6, 3.6), "piedra_tallada", Vector3(0, 4.7, -7.4)), true)
	casa.add_child(kit.gable(9.4, 3.6, 1.6, "teja", Vector3(0, 5.3, -7.4)), true)
	_letra_pr(casa, "COMPAÑÍA GENERAL DE LLEGADAS", Vector3(0, 5.0, -9.22), PI, 0.0055)
	for q: Array in [[-3.6, 3.4, 0.5], [2.6, 2.2, -0.4], [4.8, 3.0, 0.2]]: # las vigas del techo que se cayó
		_sesgo_pr(casa, Vector3(0.3, 0.3, 8.6), "roble", Vector3(q[0], q[1], 1.8), Vector3(0.42 * (1.0 if float(q[2]) > 0.0 else -1.0), q[2], 0))
	# El mostrador, con la reja de atención cerrada desde siempre.
	casa.add_child(kit.block(Vector3(8.0, 1.1, 0.8), "madera_tabla", Vector3(-3.0, 0.22, -2.0)), true)
	casa.add_child(_caja_pr(Vector3(8.2, 0.1, 1.0), "roble", Vector3(-3.0, 1.3, -2.0)), true)
	for i in 15:
		casa.add_child(_caja_pr(Vector3(0.04, 1.1, 0.04), "laton", Vector3(-6.7 + i * 0.52, 1.4, -2.0)), true)
	casa.add_child(_caja_pr(Vector3(7.6, 0.08, 0.08), "laton", Vector3(-3.0, 2.46, -2.0)), true)
	# La mesa de planos.
	casa.add_child(kit.block(Vector3(3.4, 0.9, 2.0), "madera_viga", Vector3(3.0, 0.22, 2.4)), true)
	casa.add_child(_caja_pr(Vector3(3.0, 0.03, 1.7), "azul", Vector3(3.0, 1.12, 2.4)), true)
	for i in 6:
		casa.add_child(_caja_pr(Vector3([2.6, 1.4, 0.03, 0.03, 0.9, 1.8][i], 0.02, [0.03, 0.03, 1.2, 0.8, 0.03, 0.03][i]), "blanco", Vector3([3.0, 2.6, 2.0, 3.8, 3.7, 3.2][i], 1.15, [1.8, 2.2, 2.4, 2.6, 2.9, 3.1][i])), true)
	for i in 8: # expedientes, de piso a techo
		casa.add_child(_caja_pr(Vector3(0.7, 0.4 + 0.1 * (i % 3), 0.9), ["papel", "veta", "papel", "cuero"][i % 4], Vector3(-6.4 + 0.12 * sin(i * 2.0), 0.24 + i * 0.36, 4.6)), true)
	_armazon_ao(casa, 0, 0)
	for q: Array in [["estanteria", -4.4, 5.3, 0.0], ["estanteria", -2.4, 5.3, 0.0], ["estante", 0.4, 5.3, 0.0], ["silla", 3.2, 4.2, 3.3], ["silla", -3.0, 0.2, 0.2], ["libros", -5.4, 0.6, 0.6]]:
		pon(q[0], q[1], q[2], q[3], 1.0, 0.24)
	for i in 9: # oficios volados
		_armazon_ao(_caja_pr(Vector3(0.3, 0.02, 0.42), "papel"), -4.0 + i * 1.1, -0.4 + 1.4 * sin(i * 2.3), i * 0.8, 0.27)
	marca("plano_ingeniera", "plano_ingeniera", "obra", "Leer el plano de la ingeniera", 3.0, 0.8, "La línea entera, a pluma. En la última parada no falta el nombre: hay una llamada con letra chiquita. «Esta la nombran los que bajan. No insistan.»", 0.26)
	inscripcion("nota", -1.4, -4.4, "Nota de la compañía", "Reclamo 6.930: la parada no tiene nombre. Respuesta: diríjase por escrito a la parada, indicando el nombre.")
	farol(-6.4, -8.8)
	farol(6.4, -8.8)
	brillo(0.6, 1.6, 3.6, 1.6, 10.0, Color("ffd48a"))
	manada("pr_inspectores_o", ["inspector_linterna"], 3, 14.6, 4.6, 2.8)
	manada("pr_pavos_o", ["pavo_boletos"], 3, -14.4, -6.4, 2.6)
	manada("pr_bancos_o", ["banco_espera"], 2, -3.0, 14.8, 2.2)
	recurso("esencia", 12.4, -11.4)
	recurso("hierba", -13.6, 9.8)
	cofre("raro", 6.2, -3.8, -1.57, 0.24)
	zona_mision("pr_oficina", "La Compañía General de Llegadas", 18.0)

func pr_curva() -> void:
	giro = 0.0
	# La Curva del Saludo: acá el coche va más despacio, y acá el barrio trajo las sillas.
	_sin_pasto(0, 2, 11.0)
	_via_pr(Vector2(-16, 17), Vector2(-16, 3))
	_curva_pr(Vector2(0, 3), 16.0, -PI, 0.0)
	_via_pr(Vector2(16, 3), Vector2(16, 17))
	for i in 5:
		var a := -PI + PI * i / 4.0
		_poste_pr(cos(a) * 13.4, 3.0 + sin(a) * 13.4, atan2(cos(a), sin(a)))
	for i in 4:
		var a := -PI + PI * i / 4.0
		_hilo_pr(Vector2(cos(a) * 16.0, 3.0 + sin(a) * 16.0), Vector2(cos(a + PI / 4.0) * 16.0, 3.0 + sin(a + PI / 4.0) * 16.0))
	# La platea: cada uno trajo la suya, y nadie se la llevó.
	for f in 2:
		for i in 6 + f * 2:
			var a := -PI * 0.5 + (i - 2.5 - f) * 0.24
			var r := 9.6 - f * 1.9
			var s := Vector2(cos(a) * r, 3.0 + sin(a) * r)
			if (i + f) % 4 == 3:
				_bloque_cf(Vector3(0.9, 0.86, 0.44), "madera_tabla", s.x, s.y, RegionKit.face(s.x, s.y, 0, -13.0), 0.4)
			else:
				pon("silla", s.x, s.y, RegionKit.face(s.x, s.y, cos(a) * 16.0, 3.0 + sin(a) * 16.0))
	# El palco de Pilar: una tarima, un pizarrón y un catalejo.
	var palco := Node3D.new()
	palco.add_child(kit.block(Vector3(4.6, 1.1, 3.4), "madera_viga", Vector3(0, -0.76, 0)), true)
	palco.add_child(_caja_pr(Vector3(4.8, 0.06, 3.6), "pino", Vector3(0, 0.33, 0)), true)
	for s: float in [-1.0, 1.0]:
		palco.add_child(kit.box(Vector3(0.12, 2.6, 0.12), "madera_viga", Vector3(s * 1.5, 0.36, 1.4)), true)
	palco.add_child(_caja_pr(Vector3(3.3, 1.7, 0.1), "roble", Vector3(0, 1.1, 1.4)), true)
	palco.add_child(_caja_pr(Vector3(3.0, 1.44, 0.12), "tinta", Vector3(0, 1.23, 1.39)), true)
	palco.add_child(kit.solid(Vector3(3.2, 2.4, 0.2), Vector3(0, 0.36, 1.4)), true)
	for i in 28: # las veintiocho, en palotes; la catorce sale más corta
		palco.add_child(_caja_pr(Vector3(0.03, 0.12 if i == 13 else 0.26, 0.02), "amarillo" if i == 13 else "blanco", Vector3(1.3 - (i % 14) * 0.2, 2.2 - (i / 14) * 0.44, 1.32)), true)
	_letra_pr(palco, "¿14?", Vector3(0, 1.46, 1.31), PI, 0.004, Color("f0e2b4"))
	_armazon_ao(palco, 0, 6.4)
	pon("telescopio", 1.7, 5.6, 0.0, 0.8, 0.39)
	# Lo que se tira por la ventana y no llega.
	for i in 11:
		var a := -2.6 + i * 0.21
		_armazon_ao(_caja_pr(Vector3(0.28, 0.18, 0.28), ["papel", "rosa", "celeste", "crema"][i % 4]), cos(a) * (18.4 + 0.5 * sin(i * 2.0)), 3.0 + sin(a) * (18.4 + 0.5 * sin(i * 2.0)), i * 0.9, -0.03)
	pon("mesa", -6.4, 6.6, 1.3)
	pon("caja", -7.0, 8.4, 0.5)
	pon("silla", 4.4, 6.6, RegionKit.face(4.4, 6.6, 0.0, -13.0))
	fogata(4.8, 10.4)
	farol(-4.6, 9.6)
	marca("farol_parada_3", "farol_parada", "faro", "Encender el farol de la curva", 0.0, -10.2, "La luz da de lleno en la curva. Por un momento, en el riel mojado se reflejan veintiocho ventanas.")
	marca("vianda_perdida_1", "vianda_perdida", "carga", "Recuperar la vianda", 11.4, -14.4, "Empanadas. Cayó del otro lado de la vía, con la servilleta todavía atada con doble nudo.")
	inscripcion("cartel", -2.8, -8.4, "Tabla clavada en una silla", "Se ruega saludar con las dos manos. Si llora, siéntese en la segunda fila.")
	for q: Array in [["parada_pilar1", 0.0, 4.0, 0.0, 7.8], ["parada_pilar2", 4.4, 6.6, 0.0, -13.0], ["parada_pilar3", -1.0, -3.6, 0.0, -13.0], ["parada_pilar4", 3.6, 9.2, 4.8, 10.4]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("pilar", -2.4, 2.8)
	manada("pr_pelicanos_u", ["pelicano_equipaje"], 4, 4.0, -19.8, 2.8)
	manada("pr_elefantes_u", ["elefante_arenero"], 2, -17.4, -11.6, 2.6)
	manada("pr_bolitas_u", ["bicho_bolita"], 3, 20.0, -4.6, 2.0)
	recurso("hierba", -10.4, 13.4)
	recurso("hierba", 10.8, 15.6)
	cofre(premio(2), -11.6, -1.4, 1.2)
	zona_mision("pr_curva", "La Curva del Saludo", 22.0)

## Barrera de paso a nivel. `sube`: qué tan levantado quedó el brazo, que sale hacia +X.
func _barrera_pr(dx: float, dz: float, rumbo: float, sube: float) -> void:
	var barrera := Node3D.new()
	barrera.add_child(kit.block(Vector3(0.7, 1.9, 0.7), "piedra_tallada", Vector3(0, -0.8, 0)), true)
	barrera.add_child(_rollo_pr(0.2, 0.9, "hierro", Vector3(0, 1.3, 0)), true)
	var brazo := Node3D.new()
	brazo.position = Vector3(0, 1.3, -0.2)
	brazo.rotation.z = sube
	for i in 7:
		brazo.add_child(_caja_pr(Vector3(0.9, 0.2 - 0.012 * i, 0.12), "rojo" if i % 2 == 0 else "blanco", Vector3(0.45 + i * 0.9, -0.1, 0)), true)
	brazo.add_child(_caja_pr(Vector3(0.8, 0.6, 0.4), "hierro", Vector3(-0.7, -0.3, 0)), true)
	barrera.add_child(brazo, true)
	_armazon_ao(barrera, dx, dz, rumbo)

func pr_cruce() -> void:
	giro = -1.0
	# El paso a nivel. La barrera está baja desde la primera noche, y don Gómez sigue esperando para cruzar.
	_sin_pasto(0, 0, 6.0)
	_via_pr(Vector2(-17, 0), Vector2(17, 0))
	for i in 4: # el piso de tablones del cruce
		_armazon_ao(_caja_pr(Vector3(4.6, 0.12, 0.34), "roble"), 0, -0.48 + i * 0.32, 0.0, 0.24)
	for s: float in [-1.0, 1.0]:
		_armazon_ao(_caja_pr(Vector3(4.6, 0.42, 0.6), "roble"), 0, s * 1.24, 0.0, -0.08)
		_armazon_ao(_caja_pr(Vector3(4.8, 0.5, 0.7), "piedra"), 0, s * 1.9, 0.0, -0.32)
	_barrera_pr(-3.4, -3.6, 0.0, 0.04)
	_barrera_pr(3.4, 3.8, PI, 0.95)
	# Las cruces de aviso.
	for q: Array in [[4.2, -5.0, 0.2], [-4.4, 5.2, PI + 0.1]]:
		var cruz := Node3D.new()
		cruz.add_child(_caja_pr(Vector3(0.14, 3.6, 0.14), "blanco", Vector3(0, -0.6, 0.08)), true)
		for s: float in [-1.0, 1.0]:
			_sesgo_pr(cruz, Vector3(1.9, 0.28, 0.06), "blanco", Vector3(0, 2.6, 0), Vector3(0, 0, s * 0.62))
			_sesgo_pr(cruz, Vector3(1.5, 0.1, 0.07), "rojo", Vector3(0, 2.6, -0.01), Vector3(0, 0, s * 0.62))
		cruz.add_child(kit.solid(Vector3(0.24, 2.4, 0.24)), true)
		_armazon_ao(cruz, q[0], q[1], q[2])
	# La garita, redonda como un sombrero.
	var garita := Node3D.new()
	garita.add_child(_tubo_pr(1.3, 1.24, 1.8, "azul", Vector3(0, -0.6, 0)), true)
	garita.add_child(_tubo_pr(1.12, 1.12, 0.9, "ventana", Vector3(0, 1.16, 0)), true)
	for i in 7:
		var a := TAU * i / 7.0
		garita.add_child(_caja_pr(Vector3(0.12, 1.0, 0.12), "crema", Vector3(cos(a) * 1.16, 1.14, sin(a) * 1.16)), true)
	garita.add_child(_tubo_pr(1.7, 0.2, 1.1, "rojo", Vector3(0, 2.1, 0)), true)
	garita.add_child(_tubo_pr(0.1, 0.02, 0.6, "laton", Vector3(0, 3.16, 0)), true)
	garita.add_child(kit.solid(Vector3(2.0, 3.0, 2.0)), true)
	_armazon_ao(garita, -7.6, -5.0)
	pon("campana", -9.6, -3.0, 0.5, 0.8)
	# El carro que espera: mudanza completa, mantel puesto.
	pon("carro", 0.4, -7.6, 1.57, 1.1)
	pon("silla", 2.6, -6.6, 0.6)
	pon("mesa", 3.8, -7.8, 0.4)
	pon("baul", -1.6, -9.6, 0.3)
	_armazon_ao(_tubo_pr(0.09, 0.07, 0.2, "cuero"), 3.6, -7.6, 0.0, 1.03)
	for i in 6: # los almanaques, uno arriba del otro
		_armazon_ao(_caja_pr(Vector3(0.44, 0.05, 0.34), "papel" if i % 2 == 0 else "rosa"), 4.2, -8.0, 0.1 * i, 1.02 + i * 0.05)
	farol(6.8, -3.4)
	marca("farol_parada_2", "farol_parada", "faro", "Encender el farol del cruce", -5.6, -3.0, "Prende rojo, duda, y se pone blanco. La barrera de enfrente baja un poco la cabeza.")
	_cuenta_pr(1, -7.4, -7.4, 0.3, "Palotes de a siete. Veintiocho ventanas por vuelta, y la catorce siempre aparte.")
	marca("vianda_perdida_3", "vianda_perdida", "carga", "Recuperar la vianda", 9.6, 4.6, "Flan. Entero. En diecinueve años de tirar viandas, es la primera vez que un flan sobrevive.")
	inscripcion("nota", 5.6, -6.4, "Nota de don Gómez, en el carro", "Me fui caminando a preguntar a qué hora sube la barrera. Cuiden el mate. (No dice de qué año.)")
	manada("pr_jirafas_x", ["jirafa_barrera"], 2, 11.6, -9.4, 2.4)
	manada("pr_semaforos_x", ["semaforo_zancudo"], 2, -12.4, 6.8, 2.2)
	manada("pr_carneros_x", ["carnero_tope"], 2, 3.4, 13.4, 2.2)
	recurso("hierba", -3.4, 12.4)
	recurso("mineral", 14.4, 4.0)
	cofre(premio(2), -11.4, -8.4, 1.0)
	zona_mision("pr_cruce", "El Paso a Nivel", 17.0)


# --- Los Señuelos (10–11, 16–17), Marjal de los Ecos ---
# El eco se llevaba a la gente con voces prestadas. Un tallador le hizo un pueblo de madera para que se quedara ahí, y el pueblo se lo creyó.

func _pintar_sn(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = SENUELOS._material(color, SENUELOS.LUCES, SENUELOS.PINTURAS, "senuelos_")
	return mi

func _caja_sn(size: Vector3, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_sn(kit.box(size, "madera_tabla", at), color)

func _tubo_sn(abajo: float, arriba: float, alto: float, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_sn(kit.cylinder(abajo, arriba, alto, "madera_tabla", at, 14), color)

## Tubo acostado que sale de `at` hacia -Z.
func _cano_sn(atras: float, adelante: float, largo: float, color: String, at: Vector3) -> MeshInstance3D:
	var c := _tubo_sn(atras, adelante, largo, color, at)
	c.rotation.x = -PI * 0.5
	return c

## Disco de tabla parado, de cara a Z. `at` es su centro.
func _disco_sn(r: float, color: String, at: Vector3, grueso := 0.1) -> MeshInstance3D:
	return _cano_sn(r, r, grueso, color, at + Vector3(0, 0, grueso * 0.5))

## Triángulo de tabla parado, de cara a Z. `at` es el medio de la base.
func _pico_sn(ancho: float, alto: float, color: String, at: Vector3, grueso := 0.14) -> MeshInstance3D:
	var g := _pintar_sn(kit.gable(grueso, ancho, alto, "madera_tabla", at), color)
	g.rotation.y = PI * 0.5
	return g

## Pieza pintada y torcida: `at` es su centro.
func _sesgo_sn(obra: Node3D, size: Vector3, color: String, at: Vector3, gira: Vector3, choca := false) -> void:
	_sesgo_pm(obra, size, "madera_tabla", at, gira, choca)
	_pintar_sn(obra.get_child(-1).get_child(0) as MeshInstance3D, color)

## Palo, soga o puntal entre dos puntos.
func _palo_sn(obra: Node3D, a: Vector3, b: Vector3, grueso: float, color: String) -> void:
	_soga_pm(obra, a, b, grueso)
	_pintar_sn(obra.get_child(-1) as MeshInstance3D, color)

## Tablado con patas hasta el barro, apenas por encima del agua. Devuelve la altura del piso respecto del lugar.
func _tablado_sn(dx: float, dz: float, w: float, d: float, rumbo := 0.0, alto := 0.28, color := "tabla") -> float:
	var h := maxf(_cota(dx, dz), 8.0 - root.position.y) + alto # 8.0: el agua del Marjal
	var piso := Node3D.new()
	var n := maxi(2, roundi(d / 0.8))
	for i in n:
		piso.add_child(_caja_sn(Vector3(w + 0.12 * (i % 3), 0.1, d / n - 0.05), ["mojada", color, color][(i * 5 + int(w)) % 3], Vector3(0, -0.1, (i + 0.5) * d / n - d * 0.5)), true)
	for s: float in [-1.0, 1.0]:
		piso.add_child(_caja_sn(Vector3(0.2, 0.2, d), "mojada", Vector3(s * (w * 0.5 - 0.35), -0.3, 0)), true)
		for q: float in [-1.0, 1.0]:
			piso.add_child(_tubo_sn(0.13, 0.12, 2.0, "verdin", Vector3(s * (w * 0.5 - 0.35), -2.1, q * (d * 0.5 - 0.3))), true)
	piso.add_child(kit.solid(Vector3(w, 0.5, d), Vector3(0, -0.5, 0)), true)
	_nivel_sn(piso, dx, dz, h, rumbo)
	return h

## Pone la obra a una altura fija del lugar, sin importar cómo ondule el barro.
func _nivel_sn(obra: Node3D, dx: float, dz: float, h: float, rumbo := 0.0) -> void:
	_armazon_ao(obra, dx, dz, rumbo, h - _cota(dx, dz))

## Escalón entre el suelo y un piso alto.
func _escalon_sn(dx: float, dz: float, rumbo: float, piso: float, w := 1.6, color := "tabla") -> void:
	var h := (_cota(dx, dz) + piso) * 0.5
	var e := Node3D.new()
	e.add_child(_caja_sn(Vector3(w, 1.2, 0.6), color, Vector3(0, -1.2, 0)), true)
	e.add_child(kit.solid(Vector3(w, 1.2, 0.6), Vector3(0, -1.2, 0)), true)
	_nivel_sn(e, dx, dz, h, rumbo)

## Senda de tablas cruzadas, asentadas en el suelo.
func _senda_sn(puntos: Array, ancho := 1.8) -> void:
	var k := 0
	for j in puntos.size() - 1:
		var a: Vector2 = puntos[j]
		var b: Vector2 = puntos[j + 1]
		var n := int(a.distance_to(b) / 0.95)
		for i in n:
			var q := a.lerp(b, (i + 0.5) / n)
			var t := _caja_sn(Vector3(ancho * (0.9 + 0.05 * (k * 7 % 5)), 0.34, 0.78), ["tabla", "mojada", "verdin", "tabla", "canela"][k * 3 % 5])
			_armazon_ao(t, q.x, q.y, atan2(b.x - a.x, b.y - a.y) + 0.05 * (k * 5 % 3 - 1), -0.2)
			k += 1

## Una casa de mentira: el frente entero, y atrás los puntales. El frente mira a -Z.
## `vanos`: ["puerta", x, color] o ["ventana", x, y, color].
func _fachada_sn(w: float, alto: float, pico: float, color: String, marco: String, vanos: Array, dx: float, dz: float, rumbo: float) -> Node3D:
	var casa := Node3D.new()
	casa.add_child(_caja_sn(Vector3(w, alto + 0.6, 0.16), color, Vector3(0, -0.6, 0)), true)
	casa.add_child(kit.solid(Vector3(w, alto + 0.6, 0.34), Vector3(0, -0.6, 0)), true)
	casa.add_child(_pico_sn(w, pico, color, Vector3(0, alto, 0), 0.16), true)
	var ang := atan2(pico, w * 0.5)
	for s: float in [-1.0, 1.0]:
		_sesgo_sn(casa, Vector3(Vector2(w * 0.5, pico).length() + 0.34, 0.14, 0.5), marco, Vector3(s * (w * 0.25 + 0.1), alto + pico * 0.5 + 0.02, -0.1), Vector3(0, 0, -s * ang))
		casa.add_child(_caja_sn(Vector3(0.22, alto + 0.4, 0.08), marco, Vector3(s * (w * 0.5 - 0.11), -0.4, -0.11)), true)
	for i in int(w / 0.8): # las juntas de las tablas, repasadas con lápiz de carpintero
		casa.add_child(_caja_sn(Vector3(0.03, alto + pico * 0.3, 0.02), "lapiz", Vector3((i + 0.5) * 0.8 - w * 0.5, 0, -0.085)), true)
	for v: Array in vanos:
		if v[0] == "puerta":
			casa.add_child(_caja_sn(Vector3(1.3, 2.32, 0.08), marco, Vector3(v[1], 0, -0.12)), true)
			casa.add_child(_caja_sn(Vector3(1.0, 2.14, 0.06), v[2], Vector3(v[1], 0, -0.17)), true)
			casa.add_child(_disco_sn(0.05, "laton", Vector3(v[1] + 0.36, 1.0, -0.23), 0.08), true)
			casa.add_child(_caja_sn(Vector3(1.4, 0.3, 0.6), "tabla", Vector3(v[1], -0.18, -0.36)), true)
		else:
			casa.add_child(_caja_sn(Vector3(1.2, 1.24, 0.08), marco, Vector3(v[1], v[2], -0.12)), true)
			casa.add_child(_caja_pr(Vector3(0.96, 1.0, 0.06), "ventana", Vector3(v[1], v[2] + 0.12, -0.15)), true)
			casa.add_child(_caja_sn(Vector3(0.06, 1.0, 0.03), marco, Vector3(v[1], v[2] + 0.12, -0.19)), true)
			casa.add_child(_caja_sn(Vector3(0.96, 0.06, 0.03), marco, Vector3(v[1], v[2] + 0.6, -0.19)), true)
			for s: float in [-1.0, 1.0]:
				casa.add_child(_caja_sn(Vector3(0.42, 1.2, 0.06), v[3], Vector3(v[1] + s * 0.84, v[2] + 0.02, -0.12)), true)
			casa.add_child(_caja_sn(Vector3(1.1, 0.2, 0.26), v[3], Vector3(v[1], v[2] - 0.12, -0.24)), true)
			for i in 4: # malvones de viruta, en flor todo el año
				casa.add_child(_tubo_sn(0.05, 0.12, 0.22, ["rojo", "rosado", "rojo", "ocre"][i], Vector3(v[1] - 0.39 + i * 0.26, v[2] + 0.06, -0.26)), true)
	# Del otro lado se ve todo.
	for y_: float in [0.5, alto - 0.5]:
		casa.add_child(_caja_sn(Vector3(w - 0.3, 0.16, 0.12), "tabla", Vector3(0, y_, 0.13)), true)
	for s: float in [-1.0, 1.0]:
		var px := s * (w * 0.5 - 0.6)
		_palo_sn(casa, Vector3(px, alto * 0.86, 0.12), Vector3(px, -0.3, alto * 0.52), 0.14, "cedro")
		casa.add_child(_caja_sn(Vector3(0.24, 0.8, 0.2), "mojada", Vector3(px, -0.5, alto * 0.52 + 0.1)), true)
	_letra_pr(casa, "ACÁ NO VIVE NADIE", Vector3(0, alto * 0.5, 0.1), 0.0, 0.0048, Color("e0a040"))
	_armazon_ao(casa, dx, dz, rumbo)
	return casa

## Un árbol recortado en tabla, con otra tabla cruzada para que haga sombra de los dos lados.
func _arbol_sn(dx: float, dz: float, rumbo: float, alto: float, frutas := "rojo") -> void:
	var a := Node3D.new()
	for k in 2:
		var cara := Node3D.new()
		cara.rotation.y = k * PI * 0.5
		cara.add_child(_caja_sn(Vector3(0.34, alto * 0.6, 0.12), "pardo", Vector3(0, -0.5, 0)), true)
		for q: Array in [[0.0, 0.78, 0.3], [-0.24, 0.58, 0.24], [0.25, 0.6, 0.22]]:
			cara.add_child(_disco_sn(alto * q[2], "verde", Vector3(alto * q[0], alto * q[1], 0.02 * k), 0.1 + 0.02 * absf(q[0]) * 10.0), true)
		for i in 5:
			cara.add_child(_disco_sn(0.12, frutas, Vector3(alto * (0.13 * (i - 2)), alto * (0.62 + 0.13 * (i * 2 % 3)), 0), 0.3), true)
		a.add_child(cara, true)
	a.add_child(kit.solid(Vector3(0.4, alto * 0.6, 0.4)), true)
	_armazon_ao(a, dx, dz, rumbo)

## Silueta de tabla con estaca: gallina.
func _gallina_sn(dx: float, dz: float, rumbo: float, color := "blanco") -> void:
	var g := Node3D.new()
	g.add_child(_caja_sn(Vector3(0.06, 0.5, 0.06), "tabla", Vector3(0, -0.22, 0)), true)
	g.add_child(_disco_sn(0.2, color, Vector3(0, 0.42, 0), 0.06), true)
	g.add_child(_disco_sn(0.1, color, Vector3(0.2, 0.64, 0), 0.062), true)
	g.add_child(_pico_sn(0.34, 0.3, color, Vector3(-0.2, 0.42, 0), 0.055), true)
	g.add_child(_caja_sn(Vector3(0.12, 0.05, 0.05), "ocre", Vector3(0.33, 0.61, 0)), true)
	g.add_child(_pico_sn(0.14, 0.1, "rojo", Vector3(0.2, 0.72, 0), 0.05), true)
	_armazon_ao(g, dx, dz, rumbo)

func sn_pueblo() -> void:
	giro = 0.2
	# La calle hace un codo, para que desde ningún lado se vea que se termina.
	for q: Vector2 in [Vector2(-17, 3), Vector2(-7, 2), Vector2(3, 1), Vector2(8, -8), Vector2(11, -18)]:
		_sin_pasto(q.x, q.y, 7.0)
	_senda_sn([Vector2(-27, 5), Vector2(-14, 4.4), Vector2(-4, 3), Vector2(4, -1.6), Vector2(8.4, -9.4), Vector2(12.6, -25)], 2.6)
	_fachada_sn(5.6, 3.0, 1.8, "verde", "blanco", [["puerta", 0.0, "rojo"], ["ventana", -1.75, 1.0, "blanco"], ["ventana", 1.75, 1.0, "blanco"]], -18.0, -2.4, RegionKit.face(-18.0, -2.4, -16, 6))
	var barberia := _fachada_sn(6.6, 3.5, 1.3, "blanco", "azul", [["puerta", 2.1, "azul"], ["ventana", -1.2, 0.95, "rojo"]], -8.6, -4.4, RegionKit.face(-8.6, -4.4, -6.6, 4))
	for i in 7: # el palo de barbero, a tarascones
		barberia.add_child(_tubo_sn(0.13, 0.13, 0.26, "rojo" if i % 2 == 0 else "blanco", Vector3(3.9, 0.7 + i * 0.25, -0.3)), true)
	barberia.add_child(_tubo_sn(0.18, 0.2, 1.3, "azul", Vector3(3.9, -0.5, -0.3)), true)
	for s: float in [-1.0, 1.0]: # la tijera grande
		_sesgo_sn(barberia, Vector3(0.18, 1.5, 0.08), "gris", Vector3(-1.2 + s * 0.02, 3.3, -0.24), Vector3(0, 0, s * 0.32))
		barberia.add_child(_pintar_sn(_aro_pu(0.17, 0.05, "oro", Vector3(-1.2 + s * 0.26, 2.52, -0.24), Vector3(PI * 0.5, 0, 0)), "ocre"), true)
	_fachada_sn(4.2, 5.2, 2.2, "azul", "ocre", [["puerta", -0.9, "ocre"], ["ventana", 1.0, 0.9, "ocre"], ["ventana", -0.2, 3.3, "ocre"]], -0.6, -9.6, RegionKit.face(-0.6, -9.6, 3.4, -2))
	var capilla := _fachada_sn(5.0, 4.4, 3.8, "blanco", "negro", [["puerta", 0.0, "pardo"], ["ventana", 0.0, 2.9, "gris"]], 2.6, -18.6, RegionKit.face(2.6, -18.6, 10, -15))
	capilla.add_child(_disco_sn(0.42, "ocre", Vector3(0, 5.7, -0.12), 0.1), true) # la campana, pintada en el aire
	capilla.add_child(_caja_sn(Vector3(1.1, 0.16, 0.1), "ocre", Vector3(0, 5.2, -0.12)), true)
	var fonda := _fachada_sn(7.4, 3.2, 1.6, "ocre", "verde", [["puerta", -2.6, "verde"], ["ventana", 0.2, 1.0, "rojo"], ["ventana", 2.5, 1.0, "rojo"]], 3.6, 11.0, RegionKit.face(3.6, 11.0, 0.6, 3))
	fonda.add_child(_tubo_sn(0.34, 0.72, 0.5, "azul", Vector3(-0.2, 3.5, -0.5)), true) # el tazón de la muestra
	fonda.add_child(_tubo_sn(0.62, 0.62, 0.08, "canela", Vector3(-0.2, 3.94, -0.5)), true)
	fonda.add_child(_caja_sn(Vector3(0.7, 1.9, 0.6), "rojo", Vector3(2.4, 3.2, 0.36)), true)
	for i in 3: # el humo es lana en un resorte
		fonda.add_child(_pintar_sn(kit.boulder(Vector3(0.7 + i * 0.24, 0.5, 0.7), "tela", i, Vector3(2.4 + i * 0.16, 5.3 + i * 0.44, 0.36)), "trapo"), true)
	_fachada_sn(5.2, 3.0, 2.0, "rosado", "blanco", [["puerta", 1.3, "canela"], ["ventana", -1.1, 1.0, "verde"]], -9.8, 12.6, RegionKit.face(-9.8, 12.6, -8.6, 4))
	_fachada_sn(4.8, 3.8, 1.6, "gris", "rojo", [["puerta", 0.9, "negro"], ["ventana", -1.0, 1.1, "rojo"]], 14.2, 4.2, RegionKit.face(14.2, 4.2, 6, 0))
	_fachada_sn(5.0, 2.8, 2.4, "canela", "blanco", [["puerta", -1.2, "azul"], ["ventana", 1.1, 0.9, "azul"]], 17.0, -10.4, RegionKit.face(17.0, -10.4, 9, -11))
	# La luna de tabla: Domitila la sube con una soga cuando la otra no viene.
	var luna := Node3D.new()
	luna.add_child(_tubo_sn(0.24, 0.12, 11.4, "cedro", Vector3(0, -0.8, 0)), true)
	luna.add_child(_caja_sn(Vector3(2.6, 0.14, 0.14), "cedro", Vector3(-0.9, 10.2, 0)), true)
	luna.add_child(_pintar_pr(_disco_sn(1.15, "blanco", Vector3(-1.7, 8.8, 0), 0.16), "ventana"), true)
	luna.add_child(_disco_sn(1.3, "blanco", Vector3(-1.7, 8.8, 0), 0.1), true)
	for q: Array in [[-0.4, 0.3, 0.22], [0.36, -0.2, 0.3], [-0.2, -0.56, 0.16]]:
		luna.add_child(_disco_sn(q[2], "blanco", Vector3(-1.7 + q[0], 8.8 + q[1], 0), 0.19), true)
	_palo_sn(luna, Vector3(-1.7, 9.95, 0), Vector3(-1.7, 10.25, 0), 0.05, "soga")
	_palo_sn(luna, Vector3(0.36, 10.2, 0), Vector3(0.3, 1.1, 0), 0.04, "soga")
	luna.add_child(_caja_sn(Vector3(0.3, 0.12, 0.44), "laton", Vector3(0.28, 1.0, 0)), true)
	luna.add_child(kit.solid(Vector3(0.5, 6.0, 0.5)), true)
	_armazon_ao(luna, 5.4, 3.4, 0.7)
	brillo(4.4, 2.4, 8.0, 2.0, 16.0, Color("ffe6b0"))
	# La ropa que vuela aunque no haya viento.
	var ropa := Node3D.new()
	for s: float in [-1.0, 1.0]:
		ropa.add_child(_tubo_sn(0.09, 0.07, 3.2, "tabla", Vector3(s * 3.0, -0.6, 0)), true)
	_palo_sn(ropa, Vector3(-3.0, 2.4, 0), Vector3(3.0, 2.4, 0), 0.03, "soga")
	for i in 4:
		var color: String = ["rojo", "blanco", "azul", "ocre"][i]
		_sesgo_sn(ropa, Vector3(0.7, 1.0, 0.05), color, Vector3(-2.1 + i * 1.4, 2.0, 0.28), Vector3(-0.6, 0, 0))
		_sesgo_sn(ropa, Vector3(1.1, 0.26, 0.05), color, Vector3(-2.1 + i * 1.4, 2.3, 0.07), Vector3(-0.6, 0, 0))
	_armazon_ao(ropa, -16.4, 10.4, 0.25)
	_arbol_sn(-12.4, -7.4, 0.3, 4.6)
	_arbol_sn(8.6, -21.2, 1.0, 5.4, "ocre")
	_arbol_sn(-2.6, 14.4, -0.4, 4.0)
	_arbol_sn(20.6, -2.6, 0.6, 5.0, "rosado")
	_gallina_sn(-13.6, 7.4, 0.4)
	_gallina_sn(-12.7, 8.2, -0.7, "canela")
	_gallina_sn(-14.4, 8.6, 1.4)
	# La mesa de Nicasia: todo servido, todo clavado.
	var mesa := Node3D.new()
	mesa.add_child(_caja_sn(Vector3(4.2, 0.1, 1.0), "canela", Vector3(0, 0.78, 0)), true)
	for s: float in [-1.0, 1.0]:
		mesa.add_child(_caja_sn(Vector3(0.14, 1.1, 0.8), "tabla", Vector3(s * 1.8, -0.32, 0)), true)
	for i in 5:
		mesa.add_child(_tubo_sn(0.12, 0.2, 0.12, "azul" if i % 2 == 0 else "blanco", Vector3(-1.6 + i * 0.8, 0.88, 0.1 - 0.2 * (i % 2))), true)
		mesa.add_child(_tubo_sn(0.17, 0.17, 0.03, "ocre", Vector3(-1.6 + i * 0.8, 0.97, 0.1 - 0.2 * (i % 2))), true)
	mesa.add_child(_tubo_sn(0.24, 0.16, 0.2, "canela", Vector3(0.4, 0.88, 0.28)), true) # el pan
	mesa.add_child(kit.solid(Vector3(4.2, 0.9, 1.0)), true)
	_armazon_ao(mesa, 1.2, 7.4, RegionKit.face(3.6, 11.0, 0.6, 3))
	for q: Array in [[-0.8, 6.0], [1.0, 5.4], [2.8, 5.0]]:
		_armazon_ao(_tubo_sn(0.2, 0.24, 0.8, "rojo"), q[0], q[1], 0.0, -0.35)
	# El sillón de Isidro, con un cliente de prueba que no se queja.
	var sillon := Node3D.new()
	sillon.add_child(_tubo_sn(0.34, 0.2, 0.8, "gris", Vector3(0, -0.4, 0)), true)
	sillon.add_child(_caja_sn(Vector3(0.8, 0.16, 0.8), "rojo", Vector3(0, 0.4, 0)), true)
	_sesgo_sn(sillon, Vector3(0.8, 1.0, 0.14), "rojo", Vector3(0, 1.0, 0.42), Vector3(0.16, 0, 0))
	for s: float in [-1.0, 1.0]:
		sillon.add_child(_caja_sn(Vector3(0.12, 0.12, 0.7), "blanco", Vector3(s * 0.42, 0.72, 0)), true)
	sillon.add_child(kit.solid(Vector3(0.9, 1.0, 0.9)), true)
	_armazon_ao(sillon, -6.2, -0.6, RegionKit.face(-6.2, -0.6, -8.6, -4.4))
	# El atril de la plaza.
	var atril := Node3D.new()
	atril.add_child(_tubo_sn(0.5, 0.42, 0.6, "tabla", Vector3(0, -0.4, 0)), true)
	atril.add_child(_tubo_sn(0.1, 0.1, 1.0, "barniz", Vector3(0, 0.2, 0)), true)
	_sesgo_sn(atril, Vector3(0.8, 0.06, 0.56), "barniz", Vector3(0, 1.2, 0), Vector3(-0.45, 0, 0))
	atril.add_child(kit.solid(Vector3(0.8, 1.2, 0.8)), true)
	_armazon_ao(atril, 2.0, -5.2, RegionKit.face(2.0, -5.2, -2, 0))
	marca("libro_atril", "libro_atril", "obra", "Dejar el libro en el atril", 2.0, -5.0, "En la tapa hay un dibujo de este mismo atril, con un libro encima. El hueco tiene justo esa medida.")
	pon("tablon_misiones", -2.0, 9.4, 2.9)
	for q: Array in [[-22.0, 8.0], [-12.0, 1.4], [6.4, -4.4], [6.0, -14.0], [-3.4, -0.4]]:
		farol(q[0], q[1])
	for q: Array in [["parada_domitila1", 4.0, 2.6, 5.4, 3.4], ["parada_domitila2", -12.6, 3.0, -12.0, 1.4], ["parada_domitila3", 7.4, -5.2, 6.4, -4.4], ["parada_domitila4", -16.6, 1.0, -18.0, -2.4],
			["parada_isidro1", -7.4, 0.4, -6.2, -0.6], ["parada_isidro2", -5.2, -2.2, -4.6, -4.0], ["parada_isidro3", -11.0, 6.0, -13.6, 7.4], ["parada_isidro4", 0.2, -2.8, 2.0, -5.2],
			["parada_nicasia1", 1.8, 9.0, 1.2, 7.4], ["parada_nicasia2", -2.4, 5.6, 1.2, 7.4], ["parada_nicasia3", 9.6, 1.0, 14.2, 4.2], ["parada_nicasia4", 5.4, 7.0, 5.4, 3.4]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("domitila", 3.4, 1.4)
	_vecino("isidro", -8.0, 1.0)
	_vecino("nicasia", 0.8, 9.2)
	inscripcion("ordenanza", 9.8, 2.4, "Ordenanza del pueblo", "Se recuerda a los vecinos que asomarse atrás de las casas trae dolor de cabeza. Desde que hay memoria. (La memoria empieza un martes.)")
	manada("sn_ranas_p", ["rana_trompo"], 3, -15.0, 24.0, 2.6)
	manada("sn_carpinchos_p", ["carpincho_tablon"], 2, 24.0, 12.0, 2.4)
	recurso("hierba", 10.4, 17.6)
	recurso("madera", -22.4, -7.6)
	cofre(premio(2), -10.0, -8.4, 0.4)
	plantas(["juncos", "helecho", "pasto_a"], 16, 24.0, 29.0, 0.8, 1.2)
	zona_mision("sn_pueblo", "Los Señuelos", 28.0)

## Pescado de tabla, colgado de la cola.
func _pez_sn(obra: Node3D, at: Vector3, color: String, largo := 0.6) -> void:
	obra.add_child(_disco_sn(largo * 0.2, color, at + Vector3(0, -largo * 0.55, 0), 0.07), true)
	obra.add_child(_caja_sn(Vector3(largo * 0.3, largo * 0.4, 0.06), color, at + Vector3(0, -largo * 0.6, 0)), true)
	obra.add_child(_pico_sn(largo * 0.4, largo * 0.3, color, at + Vector3(0, -largo * 0.3, 0), 0.05), true)
	obra.add_child(_disco_sn(0.03, "negro", at + Vector3(0, -largo * 0.68, 0), 0.09), true)

func sn_muelle() -> void:
	giro = -0.45
	# El muelle de Eustaquio: una ele larga, una casilla hecha con un bote dado vuelta y cuarenta años sin un pique.
	var piso := _tablado_sn(0, 11.0, 2.4, 8.0)
	_tablado_sn(0, 3.0, 2.4, 8.0)
	_tablado_sn(0, -5.0, 2.4, 8.0)
	_tablado_sn(-4.6, -7.8, 6.8, 2.4)
	_tablado_sn(-10.6, -7.8, 5.2, 5.2)
	_escalon_sn(0, 15.3, 0.0, piso)
	_senda_sn([Vector2(0, 16), Vector2(2.4, 20.5)], 1.6)
	# La baranda, solo donde se cayó alguien una vez.
	var baranda := Node3D.new()
	for i in 5:
		baranda.add_child(_tubo_sn(0.07, 0.06, 1.3, "mojada", Vector3(-1.1, -0.3, 10.0 - i * 3.6)), true)
	_palo_sn(baranda, Vector3(-1.1, 0.9, 10.4), Vector3(-1.1, 0.9, -4.8), 0.08, "tabla")
	baranda.add_child(kit.solid(Vector3(0.14, 1.0, 15.0), Vector3(-1.1, 0, 2.8)), true)
	_nivel_sn(baranda, 0, 0, piso)
	# La casilla: el casco para arriba, la quilla de cumbrera.
	var fondo := _tablado_sn(4.7, 6.4, 7.0, 5.4, 0.0, 0.28, "canela")
	var casco := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var a := 0.24 + k * 0.4
			_sesgo_sn(casco, Vector3(5.8 - k * 0.3, 0.12, 0.92), ["verdin", "azul", "mojada", "azul"][k], Vector3(0, 2.35 * cos(a * 0.92), s * (0.14 + 2.35 * sin(a * 0.92))), Vector3(s * a * 0.95, 0, 0), k == 3)
	casco.add_child(_caja_sn(Vector3(6.2, 0.24, 0.18), "mojada", Vector3(0, 2.26, 0)), true)
	for s: float in [-1.0, 1.0]:
		casco.add_child(_caja_sn(Vector3(4.9, 0.5, 0.14), "mojada", Vector3(0, -0.05, s * 2.42)), true)
	casco.add_child(_caja_sn(Vector3(0.14, 1.7, 3.0), "tabla", Vector3(2.4, 0, 0)), true)
	casco.add_child(_pico_sn(3.0, 0.8, "tabla", Vector3(2.4, 1.7, 0), 0.14), true)
	(casco.get_child(-1) as Node3D).rotation.y = 0.0
	casco.add_child(kit.solid(Vector3(0.2, 2.2, 3.4), Vector3(2.4, 0, 0)), true)
	casco.add_child(_caja_sn(Vector3(0.06, 0.72, 1.9), "mojada", Vector3(-2.95, 1.66, 0)), true)
	_letra_pr(casco, "PESCADO FRESCO\n(mañana)", Vector3(-3.0, 2.02, 0), -PI * 0.5, 0.004, Color("efe8d6"))
	_nivel_sn(casco, 5.2, 6.4, fondo)
	pon("cama", 6.8, 7.2, PI * 0.5, 0.9, fondo - _cota(6.8, 7.2))
	pon("barril", 7.2, 5.2, 0.4, 0.8, fondo - _cota(7.2, 5.2))
	# El tendal: los pescados que talló para no perder la costumbre de limpiarlos.
	var tendal := Node3D.new()
	for s: float in [-1.0, 1.0]:
		tendal.add_child(_tubo_sn(0.1, 0.08, 3.8, "mojada", Vector3(s * 2.4, -1.6, 0)), true)
	for y_: float in [1.3, 2.1]:
		_palo_sn(tendal, Vector3(-2.4, y_, 0), Vector3(2.4, y_, 0), 0.05, "tabla")
		for i in 6:
			_pez_sn(tendal, Vector3(-1.9 + i * 0.76, y_, 0), ["gris", "ocre", "azul", "rosado", "gris", "verde"][(i + int(y_ * 2)) % 6], 0.62)
	_nivel_sn(tendal, -4.8, -10.4, piso)
	# Cuatro cañas, tres líneas que se pueden mirar.
	for q: Array in [[-1, -8.6, 0.0], [1, -12.9, -0.5], [2, -10.6, 0.2], [3, 0.9, 1.2]]:
		var en := Vector2(q[1], -10.2 if q[0] != 3 else -8.6)
		var cana := Node3D.new()
		cana.add_child(_tubo_sn(0.12, 0.1, 0.7, "tabla", Vector3(0, -0.2, 0)), true)
		_palo_sn(cana, Vector3(0, 0.2, 0.1), Vector3(0, 2.3, -2.4), 0.05, "junco_seco")
		_palo_sn(cana, Vector3(0, 2.3, -2.4), Vector3(0, -0.4, -2.7), 0.015, "trapo")
		cana.add_child(_tubo_sn(0.09, 0.09, 0.16, "rojo", Vector3(0, -0.42, -2.7)), true)
		_nivel_sn(cana, en.x, en.y, piso, -q[2])
	marca("linea_muelle_1", "linea_muelle", "obra", "Levantar la línea", -12.9, -9.6, "En la punta hay un gusano de madera, tallado con cariño. No tiene anzuelo.", piso - _cota(-12.9, -9.6))
	marca("linea_muelle_2", "linea_muelle", "obra", "Levantar la línea", -10.6, -9.6, "Otro gusano. Este sonríe. Tampoco tiene anzuelo.", piso - _cota(-10.6, -9.6))
	marca("linea_muelle_3", "linea_muelle", "obra", "Levantar la línea", 0.9, -8.0, "Dos gusanos abrazados. El nudo es perfecto. El anzuelo no está, ni estuvo.", piso - _cota(0.9, -8.0))
	marca("tirar_linea", "tirar_linea", "obra", "Tirar la línea con el anzuelo de verdad", -8.6, -9.6, "El flotador se hunde. Tira. Tira de verdad. Del otro lado hay algo que no quiere venir.", piso - _cota(-8.6, -9.6))
	pon("silla", -9.6, -7.0, 0.2, 1.0, piso - _cota(-9.6, -7.0))
	pon("caja", -12.4, -6.2, 0.5, 0.8, piso - _cota(-12.4, -6.2))
	marjal("bote", 3.6, -2.6, 1.2, Vector3.ONE, 8.0 - root.position.y - _cota(3.6, -2.6) - 0.1)
	farol(2.4, 16.8)
	for q: Array in [["parada_eustaquio1", -8.0, -8.2, -8.6, -10.2], ["parada_eustaquio2", -11.6, -7.4, -10.6, -10.2], ["parada_eustaquio4", -4.8, -8.0, -4.8, -10.4]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
		(root.get_child(-1) as Node3D).position.y = piso + 0.05
	_punto_pr("parada_eustaquio3", 3.8, 18.6, 2.4, 14.0)
	_vecino("eustaquio", -7.2, -7.4)
	(root.get_child(-1) as Node3D).position.y = piso + 0.1
	manada("sn_carpas_m", ["carpa_cuchara"], 4, 11.6, -11.4, 2.8)
	manada("sn_nasas_m", ["nasa_hambrienta"], 2, 14.4, 6.0, 2.0)
	manada("sn_martines_m", ["martin_plomada"], 2, -13.4, 12.6, 2.4)
	recurso("madera", 6.4, 18.4)
	recurso("madera", -6.6, 17.4)
	recurso("madera", -3.4, 18.8)
	recurso("madera", 10.4, 15.6)
	cofre(premio(2), 4.4, 5.4, PI * 0.5, fondo - _cota(4.4, 5.4))
	zona_mision("sn_muelle", "El Muelle sin Pique", 20.0)

## Pared de juncos atados, de `w` metros, con las puntas desparejas. Se apoya en `at` y mira a Z.
func _juncos_sn(obra: Node3D, w: float, alto: float, at: Vector3, rumbo := 0.0) -> void:
	var pared := Node3D.new()
	pared.position = at
	pared.rotation.y = rumbo
	pared.add_child(_caja_sn(Vector3(w, alto, 0.08), "junco_seco"), true)
	for i in int(w / 0.34):
		var x_ := (i + 0.5) * 0.34 - w * 0.5
		pared.add_child(_tubo_sn(0.05, 0.02, alto + 0.3 + 0.14 * (i * 5 % 4), ["junco", "junco_seco", "junco"][i % 3], Vector3(x_, -0.1, 0.06 * (1 - 2 * (i % 2)))), true)
		if i % 4 == 1:
			pared.add_child(_tubo_sn(0.07, 0.06, 0.32, "totora", Vector3(x_, alto + 0.34, -0.05)), true)
	for y_: float in [0.3, alto - 0.3]:
		pared.add_child(_caja_sn(Vector3(w, 0.07, 0.24), "soga", Vector3(0, y_, 0)), true)
	pared.add_child(kit.solid(Vector3(w, alto, 0.24)), true)
	obra.add_child(pared, true)

func sn_puestos() -> void:
	giro = 0.9
	# Los puestos de caza, en medialuna. Cada cazador tapó el suyo a su manera y ninguno volvió a buscar el banquito.
	var centro := Vector2(0, 9)
	for i in 4:
		var a := -2.45 + i * 0.6
		var q := centro + Vector2(cos(a), sin(a)) * 17.0
		var rumbo := RegionKit.face(q.x, q.y, centro.x, centro.y)
		var piso := _tablado_sn(q.x, q.y, 3.8, 3.4, rumbo, 0.3)
		var atras := Vector2(sin(rumbo), cos(rumbo))
		_escalon_sn(q.x + atras.x * 2.05, q.y + atras.y * 2.05, rumbo, piso)
		var puesto := Node3D.new()
		match i:
			0: # con techo a un agua
				_juncos_sn(puesto, 3.6, 1.2, Vector3(0, 0, -1.6))
				for s: float in [-1.0, 1.0]:
					_juncos_sn(puesto, 2.8, 1.8, Vector3(s * 1.8, 0, -0.1), PI * 0.5)
					puesto.add_child(_tubo_sn(0.08, 0.07, 2.5, "mojada", Vector3(s * 1.8, 0, -1.6)), true)
					puesto.add_child(_tubo_sn(0.08, 0.07, 1.9, "mojada", Vector3(s * 1.8, 0, 1.4)), true)
				_sesgo_sn(puesto, Vector3(4.2, 0.18, 3.6), "junco_seco", Vector3(0, 2.28, -0.1), Vector3(0.2, 0, 0))
			1: # el prolijo: ventanita con postigo y repisa para el mate
				_juncos_sn(puesto, 1.2, 2.0, Vector3(-1.2, 0, -1.6))
				_juncos_sn(puesto, 1.2, 2.0, Vector3(1.2, 0, -1.6))
				_juncos_sn(puesto, 1.2, 0.9, Vector3(0, 0, -1.6))
				_sesgo_sn(puesto, Vector3(1.2, 0.06, 0.6), "azul", Vector3(0, 2.1, -1.86), Vector3(0.5, 0, 0))
				puesto.add_child(_caja_sn(Vector3(1.4, 0.08, 0.4), "barniz", Vector3(0, 0.96, -1.42)), true)
				puesto.add_child(_tubo_sn(0.07, 0.09, 0.14, "canela", Vector3(0.3, 1.04, -1.42)), true)
				_juncos_sn(puesto, 2.8, 2.0, Vector3(-1.8, 0, -0.1), PI * 0.5)
			2: # el que se cayó de costado, y así quedó
				_sesgo_sn(puesto, Vector3(3.4, 1.7, 0.12), "junco_seco", Vector3(-0.6, 0.62, -1.2), Vector3(-0.9, 0.2, 0.1), true)
				_juncos_sn(puesto, 2.6, 1.7, Vector3(1.8, 0, -0.1), PI * 0.5)
				_palo_sn(puesto, Vector3(-1.7, 0, 1.0), Vector3(-0.3, 1.9, -1.4), 0.12, "mojada")
			3: # el redondo, como un nido
				for k in 5:
					var b := -0.5 + k * 1.03
					_juncos_sn(puesto, 1.6, 1.4 + 0.16 * (k % 2), Vector3(cos(b + PI) * 1.6, 0, sin(b + PI) * 1.4), PI * 0.5 - b)
		_nivel_sn(puesto, q.x, q.y, piso, rumbo)
		_nivel_sn(_tubo_sn(0.2, 0.24, 0.42, "tabla"), q.x + atras.x * 0.3, q.y + atras.y * 0.3, piso)
		if i == 1:
			marca("lengueta_cana_1", "lengueta_cana", "obra", "Tomar la lengüeta que quedó en la repisa", q.x - atras.x * 0.9, q.y - atras.y * 0.9, "Una lámina de caña del largo de tu brazo. Si la soplás bajito, se ríe.", piso - _cota(q.x - atras.x * 0.9, q.y - atras.y * 0.9))
			var hoja := _caja_sn(Vector3(0.9, 0.03, 0.16), "cuerno")
			_nivel_sn(hoja, q.x - atras.x * 1.36, q.y - atras.y * 1.36, piso + 1.05, rumbo)
		elif i == 3:
			cofre(premio(2), q.x + atras.x * 0.2 + 0.7, q.y + atras.y * 0.2, rumbo + PI, piso - _cota(q.x + atras.x * 0.2 + 0.7, q.y + atras.y * 0.2))
	# El blanco de práctica: una luna de trapo con setenta agujeros. Todos fuera de la luna.
	var blanco := Node3D.new()
	for s: float in [-1.0, 1.0]:
		blanco.add_child(_tubo_sn(0.1, 0.08, 4.4, "mojada", Vector3(s * 1.9, -1.2, 0)), true)
	blanco.add_child(_caja_sn(Vector3(3.7, 2.3, 0.1), "tabla", Vector3(0, 0.7, 0)), true)
	blanco.add_child(kit.solid(Vector3(3.7, 2.3, 0.2), Vector3(0, 0.7, 0)), true)
	blanco.add_child(_disco_sn(0.6, "trapo", Vector3(0.1, 1.9, 0.04), 0.1), true)
	for i in 16:
		var b := i * 2.4
		blanco.add_child(_disco_sn(0.05, "hueco", Vector3(0.1 + cos(b) * (0.8 + 0.055 * i), 1.86 + sin(b) * (0.72 + 0.016 * i), 0.0), 0.13), true)
	_armazon_ao(blanco, centro.x, centro.y + 7.0, 0.0)
	inscripcion("tabla_caza", 4.6, 14.0, "Tabla de caza, a cuchillo", "Patos de Quiroz que me engañaron: IIII IIII IIII. Patos de verdad: I. (Era el pato del vecino. Se devolvió con disculpas.)")
	farol(-4.4, 15.2)
	manada("sn_escopetas_c", ["escopeta_zancuda"], 3, -1.0, 6.0, 2.6)
	manada("sn_perros_c", ["perro_cobrador"], 4, 13.0, 10.6, 2.6)
	manada("sn_botes_c", ["bote_emboscado"], 2, -14.6, 9.4, 2.2)
	recurso("hierba", 9.0, 17.6)
	recurso("hierba", -9.6, 17.0)
	plantas(["juncos"], 26, 5.0, 20.0, 0.8, 1.3)
	zona_mision("sn_puestos", "Los Puestos de Caza", 21.0)

## Un señuelo de los comunes: pato o ganso de una pieza, con el nudo de la soga todavía hecho. Mira a -Z y flota en y = 0.
func _senuelo_sn(color: String, pecho: String, cabeza: String, medida := 1.0) -> Node3D:
	var n := Node3D.new()
	n.add_child(_cano_sn(0.17, 0.27, 0.5, color, Vector3(0, 0.1, 0.42)), true)
	n.add_child(_cano_sn(0.27, 0.18, 0.36, pecho, Vector3(0, 0.1, -0.08)), true)
	_sesgo_sn(n, Vector3(0.26, 0.05, 0.34), color, Vector3(0, 0.24, 0.52), Vector3(0.5, 0, 0))
	n.add_child(_tubo_sn(0.11, 0.08, 0.34, cabeza, Vector3(0, 0.2, -0.3)), true)
	n.add_child(_cano_sn(0.11, 0.09, 0.26, cabeza, Vector3(0, 0.58, -0.2)), true)
	n.add_child(_caja_sn(Vector3(0.1, 0.04, 0.2), "ocre", Vector3(0, 0.53, -0.54)), true)
	n.scale = Vector3.ONE * medida
	return n

func sn_campo() -> void:
	giro = -1.3
	# La flota: todos los patos que Quiroz soltó, dando la misma vuelta desde hace cuarenta años.
	var agua := 8.0 - root.position.y
	for i in 38:
		var a := i * 0.5
		var r := 5.4 + i * 0.36
		var q := Vector2(cos(a), sin(a)) * r
		if i % 9 == 5: # los que se cansaron de girar y ahora caminan
			continue
		var tipo: Array = [["pardo", "canela", "verde"], ["gris", "blanco", "negro"], ["blanco", "blanco", "ocre"], ["pardo", "gris", "canela"]][i % 4]
		var pato := _senuelo_sn(tipo[0], tipo[1], tipo[2], 1.0 + 0.24 * (i % 3))
		pato.rotation.x = 0.05 * (i % 3 - 1)
		_nivel_sn(pato, q.x, q.y, maxf(agua, _cota(q.x, q.y)) - 0.03, -a - PI)
	# En el medio, el poste del que cuelgan todas las sogas.
	var piso := _tablado_sn(0, 0, 3.2, 3.2, 0.4, 0.3)
	_escalon_sn(-0.75, 1.75, 0.4, piso)
	var poste := Node3D.new()
	poste.add_child(_tubo_sn(0.28, 0.18, 6.6, "cedro", Vector3(0, -1.4, 0)), true)
	poste.add_child(kit.solid(Vector3(0.6, 5.0, 0.6)), true)
	for k in 3:
		poste.add_child(_pintar_sn(_aro_pu(0.34 - 0.03 * k, 0.05, "oro", Vector3(0, 3.0 + k * 0.7, 0)), "hierro"), true)
	for k in 9: # las sogas, tirantes hasta el agua
		var a := TAU * k / 9.0
		var r := 5.6 + 1.1 * (k % 3)
		_palo_sn(poste, Vector3(cos(a) * 0.3, 3.0 + 0.7 * (k % 3), sin(a) * 0.3), Vector3(cos(a) * r, agua - piso - 0.05, sin(a) * r), 0.03, "soga")
	var gallo := _senuelo_sn("rojo", "ocre", "blanco", 1.9)
	gallo.position = Vector3(0, 5.2, 0)
	poste.add_child(gallo, true)
	_nivel_sn(poste, 0, 0, piso)
	var tabla := Node3D.new()
	tabla.add_child(_caja_sn(Vector3(1.9, 0.8, 0.08), "mojada", Vector3(0, 1.3, 0)), true)
	tabla.add_child(_caja_sn(Vector3(0.12, 1.6, 0.1), "tabla", Vector3(0, -0.2, -0.06)), true)
	_letra_pr(tabla, "CONTAR DE NOCHE.\nDE DÍA SE CORREN.", Vector3(0, 1.7, 0.05), 0.0, 0.0034, Color("efe8d6"))
	_nivel_sn(tabla, -1.1, -1.2, piso, 0.4)
	marca("lengueta_cana_2", "lengueta_cana", "obra", "Desatar la lengüeta del poste", 0.6, 0.6, "Estaba usada de cuña para que el poste no rechinara. Apenas la sacás, el poste carraspea.", piso - _cota(0.6, 0.6))
	var cuna := _caja_sn(Vector3(0.16, 0.9, 0.04), "cuerno")
	_nivel_sn(cuna, 0.3, 0.26, piso + 0.5, 0.8)
	# La isla de los que se bajaron del agua: un nidal de viruta.
	for q: Array in [[-14.0, -11.0, 1.7], [-16.4, -7.4, 1.2], [-10.6, -14.4, 1.3]]:
		var nido := Node3D.new()
		nido.add_child(_pintar_sn(_aro_pu(q[2] * 0.8, q[2] * 0.26, "oro", Vector3(0, 0.12, 0)), "mimbre"), true)
		for k in 3:
			nido.add_child(_tubo_sn(0.12, 0.05, 0.3, "blanco", Vector3(cos(k * 2.1) * 0.26, 0.08, sin(k * 2.1) * 0.26)), true)
		_armazon_ao(nido, q[0], q[1], q[2], maxf(0.0, agua - _cota(q[0], q[1])))
	inscripcion("censo", 1.1, -0.9, "Censo de patos", "Año 1: ciento doce. Año 12: ciento doce. Año 31: ciento nueve. Año 32: ciento catorce. (Nadie quiso preguntar.)")
	(root.get_child(-1) as Node3D).position.y = piso
	manada("sn_patos_a", ["pato_senuelo"], 4, 11.8, 12.4, 2.8)
	manada("sn_gansos_a", ["ganso_trapo"], 3, -15.2, 9.0, 2.8)
	manada("sn_garzas_a", ["garza_plana"], 2, 15.0, -10.6, 2.4)
	recurso("hierba", -18.0, -11.0)
	recurso("esencia", 6.4, -18.4)
	cofre(premio(2), -12.6, -8.4, 0.9)
	plantas(["juncos", "nenufar"], 22, 8.0, 21.0, 0.8, 1.2)
	zona_mision("sn_campo", "La Flota", 21.0)

## Casa vivida: muros encalados, puerta y ventana de verdad, techo de paja a dos aguas. La puerta mira a -Z.
## `caidas`: tramos del techo que ya no están (0 a 7). Devuelve la altura del piso.
func _casa_vivida_sn(dx: float, dz: float, rumbo: float, w: float, d: float, caidas: Array) -> float:
	var casa := Node3D.new()
	var h := 2.5
	var pico := 1.7
	casa.add_child(kit.block(Vector3(w + 0.5, 0.9, d + 0.5), "piedra_rustica", Vector3(0, -0.75, 0)), true)
	var pared := func(size: Vector3, at: Vector3) -> void:
		casa.add_child(kit.block(size, "revoque", at), true)
	var t := 0.34
	var frente := (w - 1.3) * 0.5
	for s: float in [-1.0, 1.0]:
		pared.call(Vector3(frente, h, t), Vector3(s * (0.65 + frente * 0.5), 0.15, -d * 0.5 + t * 0.5))
	casa.add_child(kit.block(Vector3(1.7, 0.36, t + 0.1), "madera_viga", Vector3(0, h - 0.21, -d * 0.5 + t * 0.5)), true)
	pared.call(Vector3(w, h, t), Vector3(0, 0.15, d * 0.5 - t * 0.5))
	pared.call(Vector3(t, h, d - t * 2.0), Vector3(-w * 0.5 + t * 0.5, 0.15, 0))
	var tramo := (d - t * 2.0 - 1.1) * 0.5
	for s: float in [-1.0, 1.0]:
		pared.call(Vector3(t, h, tramo), Vector3(w * 0.5 - t * 0.5, 0.15, s * (0.55 + tramo * 0.5)))
	pared.call(Vector3(t, 0.95, 1.1), Vector3(w * 0.5 - t * 0.5, 0.15, 0))
	pared.call(Vector3(t, 0.5, 1.1), Vector3(w * 0.5 - t * 0.5, h - 0.35, 0))
	casa.add_child(kit.box(Vector3(t + 0.2, 0.08, 1.3), "madera_viga", Vector3(w * 0.5 - t * 0.5, 1.1, 0)), true)
	var ang := atan2(pico, d * 0.5)
	for s: float in [-1.0, 1.0]:
		casa.add_child(kit.gable(t, d, pico, "revoque", Vector3(s * (w - t) * 0.5, h + 0.15, 0)), true)
		for i in 4:
			if (0 if s < 0.0 else 4) + i in caidas:
				continue
			_sesgo_pm(casa, Vector3(w * 0.27, 0.2, Vector2(d * 0.5, pico).length() + 0.5), "paja", Vector3((i - 1.5) * w * 0.27, h + 0.15 + pico * 0.5 + 0.06, s * (d * 0.25 + 0.12)), Vector3(s * ang, 0, 0))
	for i in 4: # los tirantes quedaron todos
		for s: float in [-1.0, 1.0]:
			_soga_pm(casa, Vector3((i - 1.5) * w * 0.3, h + 0.1 + pico, 0), Vector3((i - 1.5) * w * 0.3, h + 0.05, s * d * 0.5), 0.12, "madera_viga")
	casa.add_child(kit.box(Vector3(w, 0.18, 0.18), "madera_viga", Vector3(0, h + 0.02 + pico, 0)), true)
	_armazon_ao(casa, dx, dz, rumbo)
	_sin_pasto(dx, dz, maxf(w, d) * 0.5)
	_escalon_sn(dx - sin(rumbo) * (d * 0.5 + 0.55), dz - cos(rumbo) * (d * 0.5 + 0.55), rumbo, _cota(dx, dz) + 0.15, 1.5, "mojada")
	return _cota(dx, dz) + 0.15

func sn_taller() -> void:
	giro = 0.55
	# El taller de Quiroz: un galpón abierto con techo de muestras de pintura, y colgado en el medio el último encargo, sin terminar.
	for q: Vector2 in [Vector2(0, 0), Vector2(-6, 0), Vector2(6, 0)]:
		_sin_pasto(q.x, q.y, 6.0)
	var piso := -INF
	for i in 5:
		piso = maxf(piso, _cota(-6.0 + i * 3.0, 0.0))
	piso += 0.12
	var galpon := Node3D.new()
	for i in 7:
		galpon.add_child(_caja_sn(Vector3(13.0, 0.5, 1.2), ["tabla", "canela", "mojada"][i % 3], Vector3(0, -0.5, -3.75 + i * 1.25)), true)
	galpon.add_child(kit.solid(Vector3(13.0, 0.5, 8.7), Vector3(0, -0.5, 0)), true)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			galpon.add_child(_tubo_sn(0.2, 0.16, 4.0, "cedro", Vector3(-6.0 + i * 4.0, -0.5, s * 3.8)), true)
			galpon.add_child(kit.solid(Vector3(0.4, 3.4, 0.4), Vector3(-6.0 + i * 4.0, 0, s * 3.8)), true)
			_palo_sn(galpon, Vector3(-6.0 + i * 4.0, 2.4, s * 3.8), Vector3(-6.0 + i * 4.0, 3.5, s * 2.5), 0.14, "cedro")
		galpon.add_child(_caja_sn(Vector3(13.4, 0.26, 0.24), "cedro", Vector3(0, 3.4, s * 3.8)), true)
	for i in 4:
		galpon.add_child(_caja_sn(Vector3(0.22, 0.26, 7.8), "cedro", Vector3(-6.0 + i * 4.0, 3.4, 0)), true)
	var falda := Vector2(4.5, 1.9)
	for s: float in [-1.0, 1.0]: # las tejuelas: cada una es la prueba de un color
		for i in 9:
			for k in 3:
				_sesgo_sn(galpon, Vector3(1.44, 0.1, falda.length() / 3.0 + 0.16), ["verde", "ocre", "blanco", "azul", "canela", "rojo", "gris", "rosado"][(i * 3 + k * 5 + int(s + 1.0)) % 8], Vector3(-6.0 + i * 1.5, 3.5 + falda.y * (1.0 - (k + 0.5) / 3.0) - 0.03 * k, s * falda.x * (k + 0.5) / 3.0), Vector3(s * falda.angle(), 0, 0))
	galpon.add_child(_caja_sn(Vector3(13.8, 0.2, 0.3), "mojada", Vector3(0, 5.32, 0)), true)
	for i in 4:
		galpon.add_child(_caja_sn(Vector3(0.2, 1.7, 0.2), "cedro", Vector3(-6.0 + i * 4.0, 3.64, 0)), true)
	# El último encargo: medio vecino de tres metros, con el lápiz todavía marcado.
	var gigante := Node3D.new()
	gigante.position = Vector3(0.6, 0.7, 0)
	gigante.add_child(_tubo_sn(0.5, 0.72, 1.3, "balsa", Vector3.ZERO), true)
	gigante.add_child(_caja_sn(Vector3(1.7, 0.4, 0.62), "balsa", Vector3(0, 1.1, 0)), true)
	gigante.add_child(_tubo_sn(0.2, 0.18, 0.34, "balsa", Vector3(0, 1.46, 0)), true)
	gigante.add_child(_tubo_sn(0.3, 0.38, 0.36, "corte", Vector3(0, 1.72, 0)), true)
	gigante.add_child(_tubo_sn(0.38, 0.24, 0.3, "corte", Vector3(0, 2.08, 0)), true)
	_palo_sn(gigante, Vector3(-0.72, 1.3, 0), Vector3(-1.0, 0.3, -0.3), 0.26, "balsa")
	gigante.add_child(_caja_sn(Vector3(0.44, 0.44, 0.44), "balsa", Vector3(-1.02, -0.06, -0.36)), true) # la mano, todavía en bruto
	for i in 3:
		gigante.add_child(_caja_sn(Vector3(0.62, 0.02, 0.02), "lapiz", Vector3(0, 1.9 + i * 0.12, -0.385 + 0.05 * (i / 2))), true)
	for s: float in [-1.0, 1.0]:
		_palo_sn(gigante, Vector3(s * 0.7, 1.45, 0), Vector3(s * 1.1, 2.76, 0), 0.05, "soga")
	gigante.add_child(kit.solid(Vector3(1.4, 2.2, 1.0)), true)
	galpon.add_child(gigante, true)
	galpon.add_child(_caja_sn(Vector3(4.2, 0.2, 0.2), "cedro", Vector3(0, 3.42, 0)), true)
	# La repisa de caras: las que no se decidió a usar.
	galpon.add_child(_caja_sn(Vector3(5.6, 1.9, 0.14), "tabla", Vector3(-3.4, 0, 3.86)), true)
	galpon.add_child(kit.solid(Vector3(5.6, 1.9, 0.3), Vector3(-3.4, 0, 3.8)), true)
	for y_: float in [0.7, 1.4]:
		galpon.add_child(_caja_sn(Vector3(5.4, 0.08, 0.5), "canela", Vector3(-3.4, y_, 3.56)), true)
		for i in 6:
			var c := Vector3(-5.6 + i * 0.88, y_ + 0.08, 3.5)
			galpon.add_child(_tubo_sn(0.12, 0.17, 0.2, ["corte", "balsa", "rosado"][(i + int(y_ * 2)) % 3], c), true)
			galpon.add_child(_tubo_sn(0.17, 0.1, 0.14, ["negro", "canela", "blanco", "pardo"][(i * 3 + int(y_ * 2)) % 4], c + Vector3(0, 0.2, 0)), true)
			galpon.add_child(_caja_sn(Vector3(0.04, 0.07, 0.06), "ocre", c + Vector3(0, 0.12, -0.18)), true)
	_nivel_sn(galpon, 0, 0, piso)
	pon("banco_carpintero", 4.6, 1.8, PI * 0.5, 1.0, piso - _cota(4.6, 1.8))
	pon("herramientas", 5.4, -2.6, 0.4, 1.0, piso - _cota(5.4, -2.6))
	pon("barril", -5.4, -2.8, 0.0, 0.9, piso - _cota(-5.4, -2.8))
	for i in 7: # el barril de los ojos de vidrio
		_nivel_sn(_tubo_sn(0.07, 0.07, 0.07, "ojo"), -5.4 + 0.24 * cos(i * 0.9), -2.8 + 0.24 * sin(i * 0.9), piso + 0.86)
	for q: Array in [[-1.6, -2.6, 1.5], [2.8, -3.0, 1.1], [-2.8, 1.6, 0.9]]: # montones de aserrín
		_nivel_sn(_pintar_sn(kit.boulder(Vector3(q[2], 0.5, q[2]), "madera_tabla", int(q[2] * 10.0)), "corte"), q[0], q[1], piso + 0.06)
	# La casa de Leonor, con humo de verdad.
	var suya := RegionKit.face(10.6, 10.4, 4.0, 6.0)
	var suelo := _casa_vivida_sn(10.6, 10.4, suya, 6.0, 5.0, [])
	for q: Array in [["cama", -1.8, 1.1, 0.9], ["mesa", 1.4, 0.9, 0.8], ["olla", -1.9, -1.2, 0.6]]:
		var en := _dentro_ao(10.6, 10.4, suya, q[1], q[2])
		pon(q[0], en.x, en.y, suya, q[3], suelo - _cota(en.x, en.y))
	var humero := _dentro_ao(10.6, 10.4, suya, 2.2, 1.6)
	_nivel_sn(kit.box(Vector3(0.7, 2.2, 0.7), "piedra_rustica"), humero.x, humero.y, suelo + 2.4, suya)
	humo(humero.x, humero.y, 4.8, 14, 0.7)
	pon("lena", 6.2, 13.4, 0.6)
	fogata(1.8, 9.4)
	pon("silla", 3.4, 10.8, RegionKit.face(3.4, 10.8, 1.8, 9.4))
	# El farol que se ve del otro lado: un palo, una roldana y cuarenta años de aceite.
	var palo := Node3D.new()
	palo.add_child(_tubo_sn(0.18, 0.1, 6.4, "mojada", Vector3(0, -0.6, 0)), true)
	_palo_sn(palo, Vector3(0, 5.6, 0), Vector3(-1.4, 5.8, 0), 0.1, "mojada")
	palo.add_child(_pintar_pr(_tubo_sn(0.2, 0.24, 0.42, "blanco", Vector3(-1.3, 5.0, 0)), "ventana"), true)
	palo.add_child(_tubo_sn(0.3, 0.06, 0.24, "herrumbre", Vector3(-1.3, 5.42, 0)), true)
	palo.add_child(kit.solid(Vector3(0.4, 4.0, 0.4)), true)
	_armazon_ao(palo, -9.8, 7.4, 0.5)
	brillo(-10.9, 8.0, 5.2, 2.2, 13.0, Color("ffcf80"))
	farol(6.8, 5.8)
	_senda_sn([Vector2(0.6, 5.0), Vector2(4.6, 6.6), Vector2(7.4, 8.4)], 1.5)
	inscripcion("lista", -8.2, -3.4, "Lista de encargos de Z. Quiroz", "Vecinos: 14. Gallinas: 3. Una luna. Risas: las que salgan. Entrega: antes de que vuelva a llamar. Cobro: no se cobra.")
	for q: Array in [["parada_leonor1", 3.6, 2.6, 4.6, 1.8], ["parada_leonor2", 0.4, 7.6, 1.8, 9.4], ["parada_leonor3", -8.6, 6.4, -9.8, 7.4], ["parada_leonor4", -3.6, 2.4, -3.4, 3.8]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	for i in [-1, -4]: # los dos que están adentro del galpón
		(root.get_child(i) as Node3D).position.y = piso + 0.05
	_vecino("leonor", 2.6, 6.6)
	manada("sn_cangrejos_t", ["cangrejo_cepillo"], 3, -14.4, -10.0, 2.4)
	manada("sn_mosquitos_t", ["mosquito_barreno"], 3, 11.6, -11.6, 2.4)
	recurso("madera", -4.6, 13.4)
	cofre(premio(2), -5.2, 2.4, PI, piso - _cota(-5.2, 2.4))
	plantas(["juncos", "helecho"], 14, 15.0, 19.0, 0.8, 1.2)
	zona_mision("sn_taller", "El Taller de Quiroz", 20.0)

func sn_orilla() -> void:
	giro = 1.15
	# La Orilla Vieja: el pueblo de verdad, alrededor de una higuera. Se fueron de noche y sin ruido, y dejaron todo como para volver al rato.
	pon("arbol_ahorcado", 0, 0, 0.6, 0.62)
	var banco := Node3D.new() # el banco redondo de la higuera, gastado en dos lugares
	for i in 8:
		var a := TAU * i / 8.0
		var tramo := Node3D.new()
		tramo.position = Vector3(sin(a) * 2.5, 0, cos(a) * 2.5)
		tramo.rotation.y = a
		tramo.add_child(kit.block(Vector3(1.96, 0.9, 0.6), "piedra_rustica", Vector3(0, -0.42, 0)), true)
		tramo.add_child(_caja_sn(Vector3(2.04, 0.08, 0.7), "corte" if i in [1, 4] else "tabla", Vector3(0, 0.48, 0)), true)
		banco.add_child(tramo, true)
	_armazon_ao(banco, 0, 0)
	# Cinco casas: w, d, tramos de techo caídos.
	var casas := [[-13.0, -7.0, 7.0, 5.4, [1, 5, 6]], [-1.6, -15.0, 6.0, 5.0, [2, 3]], [12.6, -10.0, 6.4, 5.6, [0, 1, 4, 5]], [14.6, 4.6, 6.0, 5.0, [6]], [-14.4, 7.6, 6.4, 5.2, [3, 7, 2]]]
	var pisos: Array[float] = []
	var rumbos: Array[float] = []
	for c: Array in casas:
		rumbos.append(RegionKit.face(c[0], c[1], 0, 0))
		pisos.append(_casa_vivida_sn(c[0], c[1], rumbos[-1], c[2], c[3], c[4]))
	# Lo que quedó adentro: casa, modelo, x, z, giro, medida.
	for q: Array in [[0, "cama", -2.2, 1.4, 0.0, 0.95], [0, "mesa", 1.4, 0.4, 0.1, 0.9], [0, "silla", 1.4, -0.9, 3.0, 0.95], [1, "olla", 1.6, 1.3, 0.2, 0.9], [1, "estanteria", -1.4, 1.7, 0.0, 0.8], [1, "silla", 0.0, 0.2, 1.1, 0.95],
			[2, "cama", 2.0, 1.4, 0.0, 0.85], [2, "cama", 0.7, 1.4, 0.0, 0.7], [2, "baul", -2.2, 1.6, 0.0, 0.9], [3, "mesa", -1.2, 1.2, 0.0, 0.8], [3, "banco_carpintero", 1.2, -0.6, 1.5, 0.8], [4, "silla", 1.7, 0.6, -1.5, 0.95], [4, "costal", -2.0, 1.4, 0.7, 0.9]]:
		var c: Array = casas[q[0]]
		var en := _dentro_ao(c[0], c[1], rumbos[q[0]], q[2], q[3])
		pon(q[1], en.x, en.y, rumbos[q[0]] + q[4], q[5], pisos[q[0]] - _cota(en.x, en.y))
	# Cuatro cosas gastadas, una por casa.
	var gastadas := [[0, -2.2, 0.0, "Mirar la cama", "El colchón tiene dos huecos, uno al lado del otro. Uno es más hondo."],
		[1, 1.6, 0.5, "Mirar la olla", "Está quemada por abajo y rayada por adentro. Alguien le raspó el fondo a cucharadas."],
		[2, -2.55, -1.2, "Mirar el marco de la puerta", "Rayitas con fecha, cada vez más altas. La última dice «Ofelita, 9 años, no se queda quieta»."],
		[4, 1.0, 0.6, "Mirar la cuchara de la silla", "Es de peltre y le falta un pedazo de borde, siempre del mismo lado. La gastó una boca zurda."]]
	for i in gastadas.size():
		var g: Array = gastadas[i]
		var c: Array = casas[g[0]]
		var en := _dentro_ao(c[0], c[1], rumbos[g[0]], g[1], g[2])
		marca("cosa_gastada_%d" % (i + 1), "cosa_gastada", "obra", g[3], en.x, en.y, g[4], pisos[g[0]] - _cota(en.x, en.y))
	var alturas := Node3D.new() # las rayitas de la altura de los chicos
	for i in 8:
		alturas.add_child(_caja_sn(Vector3(0.02, 0.025, 0.18 + 0.08 * (i % 2)), "lapiz", Vector3(0, 0.72 + i * 0.085, 0)), true)
	var pared := _dentro_ao(casas[2][0], casas[2][1], rumbos[2], -2.85, -1.2)
	_nivel_sn(alturas, pared.x, pared.y, pisos[2], rumbos[2])
	var cuchara := Node3D.new()
	cuchara.add_child(_caja_sn(Vector3(0.03, 0.02, 0.24), "plomo"), true)
	cuchara.add_child(_tubo_sn(0.045, 0.05, 0.02, "plomo", Vector3(0, 0, -0.15)), true)
	var asiento := _dentro_ao(casas[4][0], casas[4][1], rumbos[4], 1.7, 0.6)
	_nivel_sn(cuchara, asiento.x, asiento.y, pisos[4] + 0.52, 0.7)
	# La peluquería del pueblo era una silla y un espejo contra la pared del sol.
	var espejo := Node3D.new()
	espejo.add_child(kit.block(Vector3(3.6, 2.9, 0.4), "piedra_rustica", Vector3(0, -0.5, 0)), true)
	espejo.add_child(kit.box(Vector3(3.8, 0.16, 0.6), "madera_viga", Vector3(0, 2.4, 0)), true)
	espejo.add_child(_caja_sn(Vector3(1.1, 1.3, 0.08), "barniz", Vector3(0, 0.9, -0.22)), true)
	espejo.add_child(_caja_sn(Vector3(0.9, 1.1, 0.04), "cromo", Vector3(0, 1.0, -0.26)), true)
	espejo.add_child(_caja_sn(Vector3(1.3, 0.08, 0.34), "canela", Vector3(0, 0.78, -0.34)), true)
	espejo.add_child(_tubo_sn(0.05, 0.06, 0.12, "hueco", Vector3(0.4, 0.86, -0.34)), true)
	_armazon_ao(espejo, 3.6, 14.6, 0.1)
	_letra_pr(espejo, "PELUQUERÍA", Vector3(0, 2.3, -0.23), PI, 0.0036)
	pon("silla", 3.4, 12.6, PI + 0.1)
	marca("espejo_barberia", "espejo_barberia", "obra", "Descolgar el espejo de la peluquería", 4.3, 13.5, "Detrás del espejo hay un almanaque de hace cuarenta años, con un turno anotado para el día siguiente.")
	pon("pozo", 7.0, 10.4, 0.4)
	pon("carro", -6.8, 13.0, 0.9)
	pon("cerca", -20.0, 0.6, PI * 0.5)
	pon("cerca", -20.2, 3.6, PI * 0.5 + 0.1)
	_senda_sn([Vector2(0.4, 3.4), Vector2(1.6, 11.0), Vector2(-2.0, 24.0)], 1.5)
	inscripcion("papel", -3.4, 3.4, "Papel clavado en la higuera", "Vecinos: esta noche. Un bulto por casa, los perros con bozal, los chicos dormidos. No se despidan de nada en voz alta. Quiroz se queda a prender las luces de enfrente.")
	manada("sn_vecinos_o", ["vecino_sin_pintar"], 4, 7.4, -1.6, 2.6)
	manada("sn_carpinchos_o", ["carpincho_tablon"], 2, -21.0, -12.0, 2.2)
	manada("sn_perros_o", ["perro_cobrador"], 3, -9.6, 19.0, 2.4)
	recurso("hierba", 20.4, -4.0)
	recurso("madera", 9.4, -18.8)
	var rincon := _dentro_ao(14.6, 4.6, rumbos[3], 1.8, 1.6)
	cofre(premio(2), rincon.x, rincon.y, rumbos[3], pisos[3] - _cota(rincon.x, rincon.y))
	plantas(["pasto_a", "helecho", "flor_b", "tocon"], 24, 8.0, 26.0, 0.8, 1.3)
	zona_mision("sn_orilla", "La Orilla Vieja", 26.0)

## Tocón con la corona de anillos a la vista y un nombre a cuchillo en la corteza. El nombre mira a -Z.
func _tocon_sn(r: float, alto: float, nombre_: String, dx: float, dz: float, rumbo: float) -> void:
	var t := Node3D.new()
	t.add_child(_tubo_sn(r * 1.3, r, alto + 0.5, "corteza", Vector3(0, -0.5, 0)), true)
	t.add_child(_tubo_sn(r * 0.93, r * 0.92, 0.05, "corte", Vector3(0, alto - 0.01, 0)), true)
	for k in 3:
		t.add_child(_tubo_sn(r * (0.72 - 0.22 * k), r * (0.71 - 0.22 * k), 0.012, "canela" if k % 2 == 0 else "corte", Vector3(0.02 * k, alto + 0.036 + 0.006 * k, 0.015 * k)), true)
	for k in 4: # raíces
		var a := k * 1.6 + r * 5.0
		_palo_sn(t, Vector3(cos(a) * r * 0.9, 0.22, sin(a) * r * 0.9), Vector3(cos(a) * r * 2.0, -0.2, sin(a) * r * 2.0), r * 0.3, "corteza")
	if nombre_ != "":
		t.add_child(_caja_sn(Vector3(minf(r * 1.7, 0.16 * nombre_.length()), 0.24, 0.1), "corte", Vector3(0, alto * 0.45, -r * 1.12)), true)
		_letra_pr(t, nombre_, Vector3(0, alto * 0.45 + 0.12, -r * 1.12 - 0.055), PI, 0.0026)
	t.add_child(kit.solid(Vector3(r * 1.8, alto, r * 1.8)), true)
	_armazon_ao(t, dx, dz, rumbo)

## Pila de tablas con separadores.
func _pila_sn(dx: float, dz: float, rumbo: float, filas: int, largo: float) -> void:
	var p_ := Node3D.new()
	for i in filas:
		for s: float in [-1.0, 1.0]:
			p_.add_child(_caja_sn(Vector3(0.12, 0.08, 1.6), "mojada", Vector3(s * largo * 0.34, i * 0.2, 0)), true)
		for k in 4:
			p_.add_child(_caja_sn(Vector3(largo - 0.24 * ((i + k) % 3), 0.12, 0.34), ["corte", "balsa", "canela"][(i * 2 + k) % 3], Vector3(0.05 * (k % 2), i * 0.2 + 0.08, -0.6 + k * 0.4)), true)
	p_.add_child(_caja_sn(Vector3(largo * 0.8, 0.3, 1.4), "mojada", Vector3(0, -0.3, 0)), true)
	p_.add_child(kit.solid(Vector3(largo, filas * 0.2, 1.6)), true)
	_armazon_ao(p_, dx, dz, rumbo)

func sn_tocones() -> void:
	giro = 0.7
	# El monte de donde salió el pueblo. Cada tocón tiene el nombre del vecino que se talló con ese árbol.
	var i := 0
	for q: Array in [["DOMITILA", -4.0, -6.4, 0.62], ["ISIDRO", 3.4, -9.6, 0.5], ["EUSTAQUIO", 9.6, -3.0, 0.7], ["NICASIA", 6.4, 6.4, 0.66], ["LUNA", -8.6, 2.6, 0.95],
			["GALLINA 1", -13.4, -3.6, 0.24], ["GALLINA 2", -12.6, -4.8, 0.22], ["PERRO", 0.6, 10.8, 0.34], ["CAPILLA", 13.8, 5.6, 0.8], ["", -2.6, -14.0, 0.44], ["", 12.4, -11.0, 0.5], ["", -10.8, 11.6, 0.56], ["", 1.6, 17.2, 0.4], ["NO SÉ TODAVÍA", -6.4, 14.0, 0.6]]:
		_tocon_sn(q[3], 0.5 + 0.12 * (i % 4), q[0], q[1], q[2], RegionKit.face(q[1], q[2], 0.0, 0.0))
		i += 1
	i = 0
	for q: Array in [["Domitila", -3.45, -5.2, "Cuarenta anillos y ni uno más. El árbol dejó de crecer el día que ella empezó."], ["Isidro", 2.95, -8.4, "Treinta y ocho anillos. Al lado, a cuchillo: «Este tenía un nudo. Le va a gustar el orden»."],
			["Eustaquio", 8.2, -2.6, "Cincuenta y uno. En el hueco del tocón hay un anzuelo de palo que nunca se terminó."], ["Nicasia", 5.3, 5.5, "Cuarenta y cuatro. Huele a laurel. No es laurel."], ["la luna", -7.0, 2.1, "Noventa y siete anillos. «Para la luna, el más viejo», dice el corte."]]:
		i += 1
		marca("tronco_contado_%d" % i, "tronco_contado", "obra", "Contar los anillos de " + q[0], q[1], q[2], q[3])
	# El aserradero de mano: el tronco en alto, uno tira de arriba y otro de abajo.
	var banco := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			_palo_sn(banco, Vector3(s * 1.7, -0.5, k * 1.0), Vector3(s * 1.7, 2.3, -k * 0.55), 0.2, "cedro")
		banco.add_child(kit.solid(Vector3(0.4, 2.0, 1.6), Vector3(s * 1.7, 0, 0)), true)
	var tronco := _tubo_sn(0.5, 0.42, 5.6, "corteza", Vector3(2.8, 2.2, 0))
	tronco.rotation.z = PI * 0.5
	banco.add_child(tronco, true)
	var cara := _tubo_sn(0.44, 0.44, 0.06, "corte", Vector3(2.84, 2.2, 0))
	cara.rotation.z = PI * 0.5
	banco.add_child(cara, true)
	banco.add_child(_caja_sn(Vector3(2.9, 1.04, 0.03), "hueco", Vector3(1.4, 1.68, 0)), true) # hasta acá llegaron
	banco.add_child(_caja_sn(Vector3(0.14, 2.6, 0.04), "acero", Vector3(0.05, 0.9, 0)), true)
	for y_: float in [0.86, 3.5]:
		banco.add_child(_caja_sn(Vector3(0.1, 0.1, 0.9), "canela", Vector3(0.05, y_, 0)), true)
	_armazon_ao(banco, 0.4, 0.4, 0.5)
	for q: Array in [[0.4, 1.2, 1.7], [1.2, -0.8, 1.2]]:
		_armazon_ao(_pintar_sn(kit.boulder(Vector3(q[2], 0.44, q[2]), "madera_tabla", int(q[2] * 10.0)), "corte"), q[0], q[1], 0.0, 0.04)
	_pila_sn(-13.4, 6.0, 1.2, 5, 3.6)
	_pila_sn(-15.0, -10.0, 0.3, 3, 4.2)
	_pila_sn(8.6, 12.6, -0.7, 4, 3.4)
	# El que cayó mal y no quiso nadie.
	var caido := _tubo_sn(0.62, 0.3, 9.0, "verdin", Vector3(0, 0.2, 0))
	var acostado := Node3D.new()
	caido.rotation.z = PI * 0.5 - 0.02
	caido.position.x = 4.5
	acostado.add_child(caido, true)
	acostado.add_child(kit.solid(Vector3(9.0, 0.8, 0.9)), true)
	_armazon_ao(acostado, 12.6, 14.2, 0.9)
	pon("hacha", -3.0, 5.4, 0.4)
	pon("carro", -5.0, -16.6, 1.9)
	pon("herramientas", 4.4, 1.0, -0.5)
	farol(-6.0, -2.2)
	farol(8.4, 2.4)
	inscripcion("tabla_monte", 2.4, 14.0, "Tabla del monte", "Se tala uno, se planta uno. Z. Quiroz. (Atrás de cada tocón hay un sauce joven, a dos pasos justos.)")
	for q: Array in [[-5.6, -8.4], [4.8, -11.6], [11.4, -4.4], [8.2, 7.6], [-10.8, 3.4], [15.6, 7.2], [-7.6, 16.0], [13.6, -13.0]]:
		planta("arbol_joven", q[0], q[1], 0.8)
	manada("sn_coipos_n", ["coipo_formon"], 4, 11.6, -7.6, 2.8)
	manada("sn_tortugas_n", ["tortuga_tocon"], 2, -14.0, 13.2, 2.4)
	manada("sn_mosquitos_n", ["mosquito_barreno"], 3, -13.0, -14.2, 2.4)
	recurso("madera", 5.4, 16.6)
	recurso("madera", -17.6, 2.0)
	recurso("hierba", 17.4, -1.6)
	cofre(premio(2), -16.0, 5.0, 1.0)
	plantas(["pasto_a", "helecho", "hongo_c"], 18, 10.0, 20.0, 0.8, 1.2)
	zona_mision("sn_tocones", "El Monte Contado", 20.0)

func sn_reclamo() -> void:
	giro = 2.3
	# El Gran Reclamo: un silbato de pato de doce metros. Quiroz le enseñó a tirar risas por encima del agua, para el lado que no era.
	var piso := _tablado_sn(0, 9.4, 4.4, 3.6, 0.0, 1.1)
	for k in 3:
		_escalon_sn(-2.6 - 0.62 * k, 9.8, PI * 0.5, piso * 2.0 - 0.38 * 2.0 * (k + 1) - _cota(-2.6 - 0.62 * k, 9.8), 1.8)
	var base := _cota(0, 0)
	var eje := base + 2.9
	var bocina := Node3D.new()
	bocina.add_child(_cano_sn(0.26, 0.5, 1.6, "canela", Vector3(0, 0, 7.6)), true)
	bocina.add_child(_cano_sn(1.0, 1.24, 3.0, "barniz", Vector3(0, 0, 6.0)), true)
	bocina.add_child(_cano_sn(1.24, 1.24, 1.2, "barniz", Vector3(0, 0, 3.0)), true)
	bocina.add_child(_cano_sn(1.1, 1.5, 2.6, "cedro", Vector3(0, 0, 1.8)), true)
	bocina.add_child(_cano_sn(1.5, 2.3, 3.0, "cedro", Vector3(0, 0, -0.8)), true)
	bocina.add_child(_cano_sn(2.1, 2.1, 0.06, "hueco", Vector3(0, 0, -3.78)), true)
	for q: Array in [[6.0, 1.06], [3.6, 1.28], [2.0, 1.28], [-0.8, 1.54], [-3.8, 2.3]]:
		bocina.add_child(_pintar_sn(_aro_pu(q[1], 0.12, "oro", Vector3(0, 0, q[0]), Vector3(PI * 0.5, 0, 0)), "laton"), true)
	_sesgo_sn(bocina, Vector3(1.3, 0.1, 2.6), "cuerno", Vector3(0, -0.7, -4.4), Vector3(0.12, 0, 0)) # la lengua, reseca
	bocina.add_child(_caja_sn(Vector3(1.6, 0.6, 0.5), "balsa", Vector3(0, -1.5, -3.6)), true)
	bocina.add_child(kit.solid(Vector3(2.4, 2.4, 6.4), Vector3(0, -1.2, 3.0)), true)
	bocina.add_child(kit.solid(Vector3(4.0, 4.4, 3.2), Vector3(0, -2.2, -2.3)), true)
	for z_: float in [4.8, 0.6]: # caballetes
		for s: float in [-1.0, 1.0]:
			_palo_sn(bocina, Vector3(s * 0.8, -0.8, z_), Vector3(s * 2.3, -3.5, z_), 0.3, "mojada")
			_palo_sn(bocina, Vector3(s * 0.8, -0.8, z_), Vector3(s * 0.4, -3.5, z_ + 0.7), 0.22, "mojada")
		bocina.add_child(_caja_sn(Vector3(3.6, 0.24, 0.24), "mojada", Vector3(0, -2.3, z_)), true)
	_nivel_sn(bocina, 0, 0, eje)
	# La boquilla da justo a la altura de una persona parada en la tarima.
	marca("gran_reclamo", "gran_reclamo", "obra", "Poner las lengüetas y soplar", 0, 9.0, "Primero sale aire. Después tos. Y después, enorme, por arriba de todo el Marjal, una mujer que se ríe con la boca llena.", piso - _cota(0, 9.0))
	# El fuelle: dos tapas, un cuero y una manguera hasta la boquilla.
	var fuelle := Node3D.new()
	fuelle.add_child(_caja_sn(Vector3(2.6, 0.16, 3.4), "canela", Vector3(0, 0.2, 0)), true)
	for k in 4:
		fuelle.add_child(_caja_sn(Vector3(2.3 - 0.16 * (k % 2), 0.2, 3.0 - 0.3 * k), "cuero", Vector3(0, 0.36 + 0.2 * k, 0.15 * k)), true)
	_sesgo_sn(fuelle, Vector3(2.6, 0.16, 3.4), "canela", Vector3(0, 1.3, 0.1), Vector3(-0.2, 0, 0))
	_palo_sn(fuelle, Vector3(0, 0.6, 1.4), Vector3(-1.4, 0.9, 3.6), 0.3, "goma")
	for s: float in [-1.0, 1.0]:
		fuelle.add_child(_caja_sn(Vector3(0.24, 0.9, 3.2), "mojada", Vector3(s * 1.0, -0.6, 0)), true)
	fuelle.add_child(kit.solid(Vector3(2.6, 1.3, 3.4)), true)
	_armazon_ao(fuelle, 5.6, 6.2, 0.4)
	# El molinete que lo soplaba solo.
	var molino := Node3D.new()
	for k in 3:
		var a := TAU * k / 3.0
		_palo_sn(molino, Vector3(cos(a) * 1.5, -0.6, sin(a) * 1.5), Vector3(cos(a) * 0.2, 7.0, sin(a) * 0.2), 0.18, "cedro")
	molino.add_child(kit.solid(Vector3(2.0, 4.0, 2.0)), true)
	molino.add_child(_cano_sn(0.24, 0.24, 1.4, "herrumbre", Vector3(0, 7.0, 0.7)), true)
	for k in 8:
		if k == 2: # falta una: se la llevó un ganso
			continue
		var pala := Node3D.new()
		pala.position = Vector3(0, 7.0, -0.66)
		pala.rotation.z = TAU * k / 8.0
		_palo_sn(pala, Vector3.ZERO, Vector3(0, 2.3, 0), 0.07, "tabla")
		_sesgo_sn(pala, Vector3(0.6, 1.5, 0.05), "blanco" if k % 2 == 0 else "rojo", Vector3(0.16, 1.6, 0), Vector3(0, 0.4, 0))
		molino.add_child(pala, true)
	molino.add_child(_caja_sn(Vector3(0.08, 1.0, 1.6), "azul", Vector3(0, 6.7, 1.6)), true)
	_armazon_ao(molino, 9.6, 10.6, 2.6)
	# Los chicos: los reclamos de prueba, plantados en fila de menor a mayor.
	for k in 6:
		var chico := Node3D.new()
		var m := 0.5 + 0.16 * k
		chico.add_child(_tubo_sn(0.08, 0.08, 0.9 + m, "mojada", Vector3(0, -0.6, 0)), true)
		chico.add_child(_cano_sn(0.12 * m + 0.05, 0.3 * m, 1.1 * m, ["ocre", "canela", "rojo", "barniz", "verde", "cedro"][k], Vector3(0, 0.4 + m, 0.5 * m)), true)
		chico.add_child(_cano_sn(0.25 * m, 0.25 * m, 0.02, "hueco", Vector3(0, 0.4 + m, -0.6 * m)), true)
		_armazon_ao(chico, -8.0 - k * 1.1, 2.0 + k * 2.0, 0.4)
	farol(-5.0, 11.6)
	inscripcion("instrucciones", 2.6, 12.0, "Instrucciones del Gran Reclamo", "Soplar parejo. No decir nombres. Si contesta alguien, reírse. Si contesta tu madre, reírse más fuerte y no ir.")
	manada("sn_reclamos_g", ["reclamo_ronco"], 4, -1.0, -11.6, 3.0)
	manada("sn_juncales_g", ["juncal_andante"], 2, -15.0, -4.0, 2.4)
	manada("sn_mosquitos_g", ["mosquito_barreno"], 2, 14.6, -4.0, 2.4)
	recurso("hierba", 6.4, 16.4)
	recurso("esencia", -4.4, 17.4)
	cofre(premio(2), 9.0, 5.0, -0.8)
	plantas(["juncos", "pasto_a", "helecho"], 24, 13.0, 21.0, 0.8, 1.2)
	zona_mision("sn_reclamo", "El Gran Reclamo", 21.0)

func _lapida_sn(texto: String, color: String, dx: float, dz: float, rumbo: float, forma: int) -> void:
	var l := Node3D.new()
	l.add_child(_caja_sn(Vector3(1.0, 1.3, 0.1), color, Vector3(0, -0.5, 0)), true)
	match forma % 3:
		0: l.add_child(_disco_sn(0.5, color, Vector3(0, 0.8, 0), 0.1), true)
		1: l.add_child(_pico_sn(1.0, 0.5, color, Vector3(0, 0.8, 0), 0.1), true)
		2:
			l.add_child(_caja_sn(Vector3(0.24, 0.7, 0.1), color, Vector3(0, 0.8, 0)), true)
			l.add_child(_caja_sn(Vector3(0.7, 0.2, 0.1), color, Vector3(0, 1.06, 0)), true)
	_palo_sn(l, Vector3(0, 0.6, 0.06), Vector3(0, -0.2, 0.7), 0.08, "tabla") # el puntal, como en las casas
	l.add_child(kit.solid(Vector3(1.0, 1.2, 0.2)), true)
	_letra_pr(l, texto, Vector3(0, 0.62, -0.056), PI, 0.0017)
	l.add_child(_caja_sn(Vector3(1.1, 0.24, 1.9), "verdin", Vector3(0, -0.14, -1.1)), true) # la tierra también es una tapa
	for i in 3:
		l.add_child(_tubo_sn(0.03, 0.1, 0.3, ["rojo", "blanco", "ocre"][(i + forma) % 3], Vector3(-0.3 + i * 0.3, 0.1, -0.4)), true)
	_armazon_ao(l, dx, dz, rumbo)

func sn_descanso() -> void:
	giro = -0.35
	# Todo pueblo tiene un cementerio, así que Quiroz les hizo uno. Lo riegan los domingos y no saben a quién le lloran.
	var portal := Node3D.new()
	for s: float in [-1.0, 1.0]:
		portal.add_child(_caja_sn(Vector3(0.5, 3.4, 0.5), "blanco", Vector3(s * 1.8, -0.5, 0)), true)
		portal.add_child(_pico_sn(0.7, 0.5, "negro", Vector3(s * 1.8, 2.9, 0), 0.6), true)
		portal.add_child(kit.solid(Vector3(0.5, 3.0, 0.5), Vector3(s * 1.8, 0, 0)), true)
	portal.add_child(_caja_sn(Vector3(4.6, 0.7, 0.14), "negro", Vector3(0, 3.3, 0)), true)
	for s: float in [-1.0, 1.0]:
		portal.add_child(_caja_sn(Vector3(0.12, 0.6, 0.12), "negro", Vector3(s * 1.7, 2.9, 0)), true)
	_letra_pr(portal, "NADIE, TODAVÍA", Vector3(0, 3.65, -0.08), PI, 0.0052, Color("efe8d6"))
	_letra_pr(portal, "NADIE, TODAVÍA", Vector3(0, 3.65, 0.08), 0.0, 0.0052, Color("efe8d6"))
	_armazon_ao(portal, 0, -14.6)
	# El cerco de ligustro pintado: óvalo abierto en el portal.
	for i in 22:
		var a := -PI * 0.5 + 0.24 + i * (TAU - 0.48) / 21.0
		var q := Vector2(cos(a) * 15.6, sin(a) * 14.6)
		if i == 13: # por acá entran los trofeos
			continue
		var mata := Node3D.new()
		mata.add_child(_caja_sn(Vector3(4.3, 1.5, 0.12), "verde", Vector3(0, -0.5, 0)), true)
		for k in 4:
			mata.add_child(_disco_sn(0.56, "verde", Vector3(-1.6 + k * 1.07, 1.0 + 0.1 * (k % 2), 0.02 * (k % 2)), 0.12), true)
		mata.add_child(kit.solid(Vector3(4.2, 1.3, 0.3)), true)
		_armazon_ao(mata, q.x, q.y, PI * 0.5 - a)
	var i := 0
	for q: Array in [["ACÁ YACE\nTÍO GENARINO\nNo existió, pero\nera buenísimo", "blanco", -6.4, -6.6], ["LA ABUELA\nDE TODOS\n(repartirse)", "gris", -2.6, -7.8], ["SOLDADO\nDESCONOCIDO\nIncluso para mí", "ocre", 3.0, -7.6], ["RESERVADO", "rosado", 6.8, -5.8],
			["DON NADIE\nVecino ejemplar", "gris", -9.6, -0.6], ["PERRO\nQuedó suelto.\nSe borra.", "canela", -6.0, 0.8], ["MUERTO\nDE RISA\n1 de abril", "rojo", 6.4, 0.6], ["ACÁ IBA ALGUIEN\nPERO MEJORÓ", "azul", 10.0, -0.4], ["LA PENA\nDescanse un poco", "blanco", 5.4, 7.0]]:
		_lapida_sn(q[0], q[1], q[2], q[3], RegionKit.face(q[2], q[3], 0.0, -13.0), i)
		i += 1
	# Y la única de piedra.
	var piedra := Node3D.new()
	piedra.add_child(kit.block(Vector3(1.3, 2.0, 0.36), "piedra_tallada", Vector3(0, -0.5, 0)), true)
	piedra.add_child(kit.gable(1.4, 0.44, 0.34, "piedra_tallada", Vector3(0, 1.5, 0)), true)
	piedra.add_child(kit.block(Vector3(1.6, 0.7, 2.6), "piedra_rustica", Vector3(0, -0.4, -1.5)), true)
	_letra_pr(piedra, "ZACARÍAS QUIROZ\ntallador\nHizo compañía", Vector3(0, 1.14, -0.19), PI, 0.0026)
	piedra.add_child(_caja_sn(Vector3(0.5, 0.12, 0.36), "cuero", Vector3(0, 0.3, -1.4)), true)
	for k in 5: # herramientas a los pies, en vez de flores
		piedra.add_child(_tubo_sn(0.03, 0.02, 0.5, "canela" if k % 2 == 0 else "acero", Vector3(-0.5 + k * 0.25, 0.28, -2.5)), true)
	_armazon_ao(piedra, -1.0, 8.6, RegionKit.face(-1.0, 8.6, 0.0, -13.0))
	marca("libro_tallas", "libro_tallas", "obra", "Tomar el libro de tallas de la tumba", -0.9, 5.8, "Tapas de cuero, atado con soga de pato. En la primera hoja: «Pueblo entero, a pedido. Que no se les note»." )
	# Cipreses de tabla y un banco de verdad.
	for q: Array in [[-12.0, -6.4, 5.6], [12.0, -6.6, 5.2], [-11.4, 6.6, 6.2], [11.8, 6.2, 5.8]]:
		var cipres := Node3D.new()
		for k in 2:
			var tabla := _pico_sn(1.7, q[2] - 0.9, "verde", Vector3(0, 0.9, 0), 0.12)
			tabla.rotation.y = k * PI * 0.5
			cipres.add_child(tabla, true)
		cipres.add_child(_caja_sn(Vector3(0.2, 1.6, 0.2), "pardo", Vector3(0, -0.6, 0)), true)
		cipres.add_child(kit.solid(Vector3(0.6, 3.0, 0.6)), true)
		_armazon_ao(cipres, q[0], q[1], 0.4)
	_armazon_ao(kit.block(Vector3(2.2, 0.9, 0.6), "piedra_tallada"), 3.4, 9.6, RegionKit.face(3.4, 9.6, -1.0, 7.0), -0.42)
	_senda_sn([Vector2(0, -19.0), Vector2(0, -4.0), Vector2(-0.4, 4.4)], 1.7)
	farol(1.8, -11.6)
	farol(-3.6, 9.0)
	inscripcion("reglamento", 2.6, -13.2, "Instrucciones para llorar", "Domingos, de 9 a 10. Traer flor (de viruta también vale). Si alguien pregunta por quién, contestar: por las dudas.")
	manada("sn_trofeos_d", ["trofeo_ofendido"], 3, 8.4, 10.0, 2.2)
	manada("sn_tortugas_d", ["tortuga_tocon"], 2, -19.0, 3.4, 2.0)
	manada("sn_garzas_d", ["garza_plana"], 2, 18.4, -4.6, 2.0)
	recurso("hierba", -8.0, 9.4)
	recurso("mineral", 17.0, 9.0)
	cofre(premio(2), -8.8, 5.0, 2.2)
	plantas(["flor_b", "pasto_a"], 18, 6.0, 13.0, 0.7, 1.1)
	zona_mision("sn_descanso", "El Descanso de Nadie", 20.0)

## Poste de amarre con la soga cortada de un hachazo.
func _amarra_sn(dx: float, dz: float, rumbo: float, alto: float, cae := true) -> void:
	var m := Node3D.new()
	m.add_child(_tubo_sn(0.2, 0.17, alto + 1.4, "mojada", Vector3(0, -1.4, 0)), true)
	m.add_child(_tubo_sn(0.22, 0.22, 0.16, "herrumbre", Vector3(0, alto - 0.3, 0)), true)
	for k in 3:
		m.add_child(_pintar_sn(_aro_pu(0.21, 0.04, "oro", Vector3(0, alto * 0.6 + k * 0.08, 0)), "soga"), true)
	if cae:
		_palo_sn(m, Vector3(0, alto * 0.6, -0.2), Vector3(0.1, 0.1, -0.7), 0.05, "soga")
	m.add_child(kit.solid(Vector3(0.4, alto, 0.4)), true)
	_armazon_ao(m, dx, dz, rumbo)

func sn_partida() -> void:
	giro = 2.75
	# De acá se fueron todos, una noche sin luna y sin remos. Doce amarras cortadas para no hacer ruido con los nudos.
	var agua := 8.0 - root.position.y
	var piso := _tablado_sn(0, -5.0, 3.0, 9.0, 0.0, 0.3, "canela")
	_tablado_sn(0, -10.8, 9.0, 2.6, 0.0, 0.3, "canela")
	_escalon_sn(0, -0.2, 0.0, piso)
	# La rampa de piedra por donde bajaron los botes.
	for k in 4:
		_armazon_ao(kit.block(Vector3(6.4 - 0.3 * k, 0.9, 2.3), "losa_rota"), 8.6, 5.0 - k * 2.2, 0.0, -0.72)
	for q: Array in [[-1.9, -2.2, 1.6], [1.9, -2.2, -1.6], [-1.9, -6.4, 1.6], [1.9, -6.4, -1.6], [-4.8, -12.0, 0.4], [-1.6, -12.5, 0.0], [1.6, -12.5, 0.1], [4.8, -12.0, -0.5], [-8.0, -7.0, 0.7], [-10.4, -3.4, 0.9], [12.8, -3.0, -0.7]]:
		_amarra_sn(q[0], q[1], q[2], maxf(agua, _cota(q[0], q[1])) - _cota(q[0], q[1]) + 1.2)
	_amarra_sn(5.4, -8.6, -0.9, agua - _cota(5.4, -8.6) + 1.3, false)
	# El bote que vuelve: lo trae la corriente, con un farol y nadie remando.
	marjal("bote", 7.8, -10.2, 0.8, Vector3(1.1, 1.1, 1.1), agua - _cota(7.8, -10.2) - 0.12)
	var candil := Node3D.new()
	candil.add_child(_tubo_sn(0.05, 0.04, 1.6, "mojada"), true)
	candil.add_child(_pintar_pr(_tubo_sn(0.12, 0.14, 0.3, "blanco", Vector3(0, 1.6, 0)), "ventana"), true)
	candil.add_child(_tubo_sn(0.18, 0.04, 0.14, "herrumbre", Vector3(0, 1.9, 0)), true)
	_nivel_sn(candil, 7.8, -10.2, agua)
	marca("amarra_bote", "amarra_bote", "obra", "Atrapar la soga y atarla", 3.9, -10.4, "Pesa. Del otro lado del farol alguien dice, muy bajito: «¿Abuela?».", piso - _cota(3.9, -10.4))
	# El cobertizo donde se juntaron: bancos en fila, como en misa, mirando al agua.
	var cobertizo := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k in 3:
			cobertizo.add_child(_tubo_sn(0.14, 0.12, 3.4 + 0.5 * (1.0 - absf(k - 1.0)), "mojada", Vector3(s * 3.0, -0.6, -2.4 + k * 2.4)), true)
			cobertizo.add_child(kit.solid(Vector3(0.28, 2.6, 0.28), Vector3(s * 3.0, 0, -2.4 + k * 2.4)), true)
	for s: float in [-1.0, 1.0]:
		_sesgo_sn(cobertizo, Vector3(6.8, 0.14, 2.9), "verdin", Vector3(0, 3.1, s * 1.36), Vector3(s * 0.2, 0, 0))
	for k in 3:
		cobertizo.add_child(_caja_sn(Vector3(4.6, 0.1, 0.44), "tabla", Vector3(0, 0.44, -1.6 + k * 1.5)), true)
		for s: float in [-1.0, 1.0]:
			cobertizo.add_child(_caja_sn(Vector3(0.14, 0.9, 0.4), "tabla", Vector3(s * 1.9, -0.46, -1.6 + k * 1.5)), true)
		cobertizo.add_child(kit.solid(Vector3(4.6, 0.54, 0.44), Vector3(0, 0, -1.6 + k * 1.5)), true)
	_armazon_ao(cobertizo, -4.6, 7.4, 0.12)
	for q: Array in [["baul", -9.4, 5.0, 0.4], ["costal", -9.0, 7.0, 1.0], ["caja", -9.6, 8.6, 0.2], ["silla", 1.6, 5.4, 2.6], ["barril", 0.6, 9.6, 0.0]]:
		pon(q[0], q[1], q[2], q[3], 0.95)
	# Un caballito de madera, atado al poste para que no se fuera solo.
	var caballo := Node3D.new()
	caballo.add_child(_cano_sn(0.17, 0.2, 0.66, "blanco", Vector3(0, 0.62, 0.33)), true)
	_palo_sn(caballo, Vector3(0, 0.66, -0.26), Vector3(0, 1.06, -0.5), 0.17, "blanco")
	_sesgo_sn(caballo, Vector3(0.14, 0.16, 0.36), "blanco", Vector3(0, 1.08, -0.6), Vector3(-0.4, 0, 0))
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			_palo_sn(caballo, Vector3(s * 0.12, 0.56, k * 0.24), Vector3(s * 0.2, 0.1, k * 0.38), 0.07, "rojo")
		_sesgo_sn(caballo, Vector3(0.07, 0.08, 1.2), "rojo", Vector3(s * 0.2, 0.07, 0), Vector3.ZERO)
	_armazon_ao(caballo, 3.4, 7.6, 0.8)
	marca("anzuelo_viejo", "anzuelo_viejo", "obra", "Sacar un anzuelo de verdad del cajón", -10.4, 7.6, "Un cajón de pesca con el nombre raspado. Queda un solo anzuelo, y pincha.")
	_armazon_ao(_caja_sn(Vector3(0.7, 0.5, 0.44), "azul"), -10.9, 7.0, 0.5, -0.1)
	farol(3.0, 2.2)
	farol(-8.0, 1.2)
	inscripcion("lista_bultos", -1.0, 3.6, "Lista de bultos", "Familia Paz: colchón, canario tapado. Familia Ríos: las ollas, sin las tapas (suenan). Los de la higuera: nada, dicen que vuelven el lunes.")
	manada("sn_anguilas_e", ["anguila_viruta"], 4, 14.6, -9.0, 2.8)
	manada("sn_juncales_e", ["juncal_andante"], 3, -14.6, -7.6, 2.6)
	manada("sn_botes_e", ["bote_emboscado"], 2, 11.0, 12.6, 2.4)
	recurso("madera", -13.6, 4.0)
	recurso("hierba", 7.0, 14.6)
	cofre(premio(2), -7.4, 11.6, 0.3)
	plantas(["juncos", "pasto_a"], 22, 12.0, 21.0, 0.8, 1.3)
	zona_mision("sn_partida", "La Noche de los Botes", 21.0)


# --- El Hielo Prometido (19–20, 16–17), Cordillera de Cristal ---
# Hace treinta y un veranos el pueblo prometió cien barras de hielo por año a los chicos con fiebre del bajo. La fiebre se terminó; el hielo, no.

func _pintar_hp(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = HIELO._material(color, HIELO.LUCES, HIELO.PINTURAS, "hielo_")
	return mi

func _caja_hp(size: Vector3, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_hp(kit.box(size, "madera_tabla", at), color)

func _tubo_hp(abajo: float, arriba: float, alto: float, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_hp(kit.cylinder(abajo, arriba, alto, "madera_tabla", at, 14), color)

## Tubo acostado a lo largo de X. `at` es su centro.
func _rollo_hp(r: float, largo: float, color: String, at: Vector3) -> MeshInstance3D:
	var c := _tubo_hp(r, r, largo, color, at + Vector3(largo * 0.5, 0, 0))
	c.rotation.z = PI * 0.5
	return c

## Pieza pintada y torcida: `at` es su centro.
func _sesgo_hp(obra: Node3D, size: Vector3, color: String, at: Vector3, gira: Vector3, choca := false) -> void:
	_sesgo_pm(obra, size, "madera_tabla", at, gira, choca)
	_pintar_hp(obra.get_child(-1).get_child(0) as MeshInstance3D, color)

## Palo, soga o puntal entre dos puntos.
func _palo_hp(obra: Node3D, a: Vector3, b: Vector3, grueso: float, color: String) -> void:
	_soga_pm(obra, a, b, grueso)
	_pintar_hp(obra.get_child(-1) as MeshInstance3D, color)

## Una barra de hielo con el lomo escarchado. `at` es el medio de la base; va a lo largo de X.
func _barra_hp(obra: Node3D, at: Vector3, rumbo := 0.0, medida := Vector3(1.1, 0.4, 0.4)) -> void:
	var b := Node3D.new()
	b.position = at
	b.rotation.y = rumbo
	b.add_child(kit.box(medida, "hielo"), true)
	b.add_child(_caja_hp(Vector3(medida.x * 0.94, 0.03, medida.z * 0.86), "escarcha", Vector3(0, medida.y - 0.005, 0)), true)
	obra.add_child(b, true)

## Pila de barras con aserrín entre capa y capa.
func _pila_hp(dx: float, dz: float, rumbo: float, largo: int, fondo: int, capas: int, falta := 0) -> void:
	var p_ := Node3D.new()
	var ancho := Vector2(largo * 1.16, fondo * 0.46)
	p_.add_child(_caja_hp(Vector3(ancho.x + 0.2, 0.5, ancho.y + 0.2), "tabla", Vector3(0, -0.4, 0)), true)
	for k in capas:
		if k > 0:
			p_.add_child(_caja_hp(Vector3(ancho.x - 0.1, 0.05, ancho.y - 0.08), "aserrin", Vector3(0, 0.08 + k * 0.45, 0)), true)
		for i in largo:
			for j in fondo:
				if k == capas - 1 and i * fondo + j < falta:
					continue
				_barra_hp(p_, Vector3((i + 0.5) * 1.16 - ancho.x * 0.5, 0.1 + k * 0.45, (j + 0.5) * 0.46 - ancho.y * 0.5))
	p_.add_child(kit.solid(Vector3(ancho.x, 0.1 + capas * 0.45, ancho.y)), true)
	_armazon_ao(p_, dx, dz, rumbo)

## Montón de nieve, enterrado hasta la mitad.
func _nieve_hp(dx: float, dz: float, w: float, alto: float, d: float, rumbo := 0.0) -> void:
	_armazon_ao(kit.boulder(Vector3(w, alto * 2.0, d), "nieve", int(absf(dx * 7.0 + dz * 3.0))), dx, dz, rumbo, -0.05)

## Casa de hielero: zócalo de piedra, troncos acostados, alero hondo y nieve en el techo. La puerta mira a -Z.
## `vanos`: ["puerta", x] o ["ventana", x]; `corral`: de qué lado se apoya la leñera (0 si no tiene).
func _casa_hp(w: float, d: float, alto: float, pico: float, color: String, vanos: Array, corral: float, dx: float, dz: float, rumbo: float) -> Node3D:
	var casa := Node3D.new()
	casa.add_child(kit.block(Vector3(w + 0.5, 1.5, d + 0.5), "piedra_rustica", Vector3(0, -1.1, 0)), true)
	casa.add_child(kit.block(Vector3(w - 0.24, alto, d - 0.24), "madera_viga", Vector3(0, 0.4, 0)), true)
	var n := int(alto / 0.42)
	for i in n:
		var y_ := 0.61 + i * 0.42
		for s: float in [-1.0, 1.0]:
			casa.add_child(_rollo_hp(0.22, w + 0.5, "cedro" if i % 3 else "duela", Vector3(0, y_, s * (d * 0.5 - 0.1))), true)
			var lado := _rollo_hp(0.22, d + 0.5, "duela" if i % 3 else "cedro", Vector3.ZERO)
			var eje := Node3D.new()
			eje.position = Vector3(s * (w * 0.5 - 0.1), y_, 0)
			eje.rotation.y = PI * 0.5
			eje.add_child(lado, true)
			casa.add_child(eje, true)
	var y0 := 0.4 + alto
	casa.add_child(kit.gable(w - 0.1, d + 0.1, pico, "madera_tabla", Vector3(0, y0, 0)), true)
	var falda := Vector2(d * 0.5 + 0.9, pico * (d * 0.5 + 0.9) / (d * 0.5))
	for s: float in [-1.0, 1.0]:
		_sesgo_hp(casa, Vector3(w + 1.3, 0.16, falda.length()), "tabla", Vector3(0, y0 + pico + 0.1 - falda.y * 0.5, s * falda.x * 0.5), Vector3(s * falda.angle(), 0, 0))
		_sesgo_hp(casa, Vector3(w + 1.1, 0.3, falda.length() - 0.5), "nieve", Vector3(0, y0 + pico + 0.32 - falda.y * 0.47, s * falda.x * 0.46), Vector3(s * falda.angle(), 0, 0))
	casa.add_child(kit.block(Vector3(0.8, pico + 1.5, 0.8), "piedra_rustica", Vector3(w * 0.28, y0, d * 0.16)), true)
	casa.add_child(_caja_hp(Vector3(1.0, 0.16, 1.0), "nieve", Vector3(w * 0.28, y0 + pico + 1.5, d * 0.16)), true)
	var z_ := -d * 0.5 - 0.14
	for v: Array in vanos:
		if v[0] == "puerta":
			casa.add_child(_caja_hp(Vector3(1.4, 2.3, 0.28), "corte", Vector3(v[1], 0.4, z_ - 0.04)), true)
			casa.add_child(_caja_hp(Vector3(1.1, 2.1, 0.12), color, Vector3(v[1], 0.4, z_ - 0.16)), true)
			casa.add_child(_tubo_hp(0.05, 0.05, 0.1, "laton", Vector3(v[1] + 0.38, 1.35, z_ - 0.26)), true)
			casa.add_child(kit.block(Vector3(1.8, 0.7, 0.9), "piedra_rustica", Vector3(v[1], -0.5, z_ - 0.5)), true)
		else:
			casa.add_child(_caja_hp(Vector3(1.3, 1.2, 0.26), "corte", Vector3(v[1], 1.15, z_ - 0.04)), true)
			casa.add_child(_caja_pr(Vector3(1.04, 0.96, 0.08), "ventana", Vector3(v[1], 1.27, z_ - 0.16)), true)
			casa.add_child(_caja_hp(Vector3(0.07, 0.96, 0.05), "corte", Vector3(v[1], 1.27, z_ - 0.21)), true)
			for s: float in [-1.0, 1.0]:
				casa.add_child(_caja_hp(Vector3(0.46, 1.16, 0.08), color, Vector3(v[1] + s * 0.9, 1.17, z_ - 0.1)), true)
	if corral != 0.0: # la leñera contra la pared
		for i in 9:
			casa.add_child(_rollo_hp(0.17, 1.2, "alce" if i % 2 else "duela", Vector3(corral * (w * 0.5 + 0.85), 0.1 + 0.32 * int(i / 3.0), -0.36 + 0.36 * (i % 3))), true)
		casa.add_child(kit.solid(Vector3(1.2, 1.0, 1.1), Vector3(corral * (w * 0.5 + 0.85), 0, 0)), true)
	_armazon_ao(casa, dx, dz, rumbo)
	_sin_pasto(dx, dz, maxf(w, d) * 0.5 + 0.5)
	return casa

## Trineo de carga parado contra algo o listo en el piso. Mira a -Z.
func _trineo_hp(dx: float, dz: float, rumbo: float, barras: int) -> void:
	var t := Node3D.new()
	for s: float in [-1.0, 1.0]:
		t.add_child(_caja_hp(Vector3(0.1, 0.12, 2.6), "hierro", Vector3(s * 0.5, -0.04, 0)), true)
		_sesgo_hp(t, Vector3(0.1, 0.12, 0.7), "hierro", Vector3(s * 0.5, 0.2, -1.52), Vector3(0.75, 0, 0))
		for z_: float in [-0.9, 0.0, 0.9]:
			t.add_child(_caja_hp(Vector3(0.1, 0.26, 0.1), "cedro", Vector3(s * 0.5, 0.06, z_)), true)
		t.add_child(_caja_hp(Vector3(0.1, 0.07, 2.4), "cedro", Vector3(s * 0.5, 0.25, 0)), true)
	for i in 5:
		t.add_child(_caja_hp(Vector3(1.3, 0.07, 0.36), "tabla" if i % 2 else "duela", Vector3(0, 0.3, -1.0 + i * 0.5)), true)
	for i in barras:
		_barra_hp(t, Vector3(0, 0.37 + 0.41 * int(i / 3.0), -0.6 + 0.55 * (i % 3)))
	t.add_child(kit.solid(Vector3(1.3, 0.4 + 0.41 * ceilf(barras / 3.0), 2.6)), true)
	_armazon_ao(t, dx, dz, rumbo)

## Cartel de tabla con dos patas. El texto mira a -Z.
func _cartel_hp(texto: String, size: Vector2, dx: float, dz: float, rumbo: float, color := "roble", pixel := 0.0036) -> void:
	var c := Node3D.new()
	for s: float in [-1.0, 1.0]:
		c.add_child(_caja_hp(Vector3(0.14, size.y + 1.7, 0.14), "cedro", Vector3(s * (size.x * 0.5 - 0.2), -0.6, 0.08)), true)
	c.add_child(_caja_hp(Vector3(size.x, size.y, 0.08), color, Vector3(0, 1.0, 0)), true)
	c.add_child(_caja_hp(Vector3(size.x + 0.2, 0.12, 0.34), "nieve", Vector3(0, 1.0 + size.y, 0.04)), true)
	c.add_child(kit.solid(Vector3(size.x, size.y + 1.0, 0.24)), true)
	_letra_pr(c, texto, Vector3(0, 1.0 + size.y * 0.5, -0.05), PI, pixel, Color("f2ead8"))
	_armazon_ao(c, dx, dz, rumbo)

## Camita de lazareto: hierro blanco, colchón flaco y manta doblada. La cabecera queda en +Z.
func _camita_hp(obra: Node3D, at: Vector3, rumbo: float, manta: String, hecha := true) -> void:
	var c := Node3D.new()
	c.position = at
	c.rotation.y = rumbo
	for s: float in [-1.0, 1.0]:
		for q: Array in [[0.78, 1.0], [-0.78, 0.7]]:
			c.add_child(_tubo_hp(0.035, 0.035, q[1], "enlozado", Vector3(s * 0.36, 0, q[0])), true)
	for q: Array in [[0.78, 0.96], [0.78, 0.7], [-0.78, 0.66]]:
		c.add_child(_rollo_hp(0.03, 0.72, "enlozado", Vector3(0, q[1], q[0])), true)
	c.add_child(_caja_hp(Vector3(0.72, 0.06, 1.56), "enlozado", Vector3(0, 0.34, 0)), true)
	c.add_child(_caja_hp(Vector3(0.68, 0.14, 1.5), "pano", Vector3(0, 0.4, 0)), true)
	if hecha:
		c.add_child(_caja_hp(Vector3(0.74, 0.06, 0.9), manta, Vector3(0, 0.53, -0.28)), true)
		c.add_child(_caja_hp(Vector3(0.5, 0.12, 0.3), "blanco", Vector3(0, 0.54, 0.54)), true)
	else:
		_sesgo_hp(c, Vector3(0.7, 0.07, 0.8), manta, Vector3(0.24, 0.5, -0.3), Vector3(0.1, 0.5, -0.3))
	c.add_child(kit.solid(Vector3(0.74, 0.6, 1.6)), true)
	obra.add_child(c, true)

## Camino de aserrín pisado sobre la nieve: así no patinan los carros.
func _senda_hp(puntos: Array, ancho := 1.8) -> void:
	for j in puntos.size() - 1:
		var a: Vector2 = puntos[j]
		var b: Vector2 = puntos[j + 1]
		var n := int(a.distance_to(b) / 1.3)
		for i in n:
			var q := a.lerp(b, (i + 0.5) / n)
			_armazon_ao(_tubo_hp(ancho * (0.56 + 0.06 * (i * 3 % 4)), ancho * 0.4, 0.3, "aserrin" if i % 3 else "aserrin_osc"), q.x, q.y, i * 0.8, -0.21)

func hp_pueblo() -> void:
	giro = 0.12
	# El pueblo es una bajada: por el medio pasa la canaleta que trae las barras de la nevera, y las casas se arriman a ella como a un río.
	for q: Vector2 in [Vector2(0, 0), Vector2(8, 9), Vector2(-9, 6), Vector2(4, -12), Vector2(14, 17)]:
		_sin_pasto(q.x, q.y, 8.0)
	_senda_hp([Vector2(-28, 4), Vector2(-14, 3.4), Vector2(-3, 5), Vector2(8, 11), Vector2(17, 24)], 2.4)
	_senda_hp([Vector2(-3, 5), Vector2(-2, -8), Vector2(-7, -24)], 2.0)
	# La canaleta: sobre caballetes, alta donde cruza la calle y baja en el muelle de carga.
	var curso := [Vector3(27, 5.2, -9), Vector3(17, 4.2, -5.6), Vector3(8, 3.4, -1), Vector3(2.4, 2.7, 6), Vector3(3.0, 1.5, 14.6)]
	var canaleta := Node3D.new()
	for i in curso.size() - 1:
		var a: Vector3 = curso[i]
		var b: Vector3 = curso[i + 1]
		var tramo := Node3D.new()
		tramo.position = (a + b) * 0.5
		tramo.rotation = Vector3(asin((b.y - a.y) / a.distance_to(b)), RegionKit.face(a.x, a.z, b.x, b.z), 0)
		var largo := a.distance_to(b) + 0.3
		tramo.add_child(_caja_hp(Vector3(1.0, 0.1, largo), "corte", Vector3(0, -0.1, 0)), true)
		for s: float in [-1.0, 1.0]:
			tramo.add_child(_caja_hp(Vector3(0.1, 0.42, largo), "cedro", Vector3(s * 0.52, -0.1, 0)), true)
		if i != 1:
			_barra_hp(tramo, Vector3(0, 0, largo * (0.2 - 0.14 * i)), PI * 0.5)
		canaleta.add_child(tramo, true)
	_armazon_ao(canaleta, 0, 0)
	for q: Array in [[27, -9, 5.2], [22, -7.3, 4.7], [17, -5.6, 4.2], [12.5, -3.3, 3.8], [8, -1, 3.4], [2.4, 6, 2.7], [2.7, 10.4, 2.1], [3.0, 14.4, 1.5]]:
		var pie := _cota(q[0], q[1])
		var burro := Node3D.new()
		for s: float in [-1.0, 1.0]:
			_palo_hp(burro, Vector3(s * 1.0, pie - _cota(0, 0) - 0.4, 0), Vector3(s * 0.45, q[2] - 0.2, 0), 0.18, "cedro")
		burro.add_child(_caja_hp(Vector3(1.4, 0.16, 0.2), "cedro", Vector3(0, q[2] - 0.32, 0)), true)
		burro.add_child(kit.solid(Vector3(0.5, 2.2, 0.4), Vector3(0.8, pie - _cota(0, 0), 0)), true)
		burro.add_child(kit.solid(Vector3(0.5, 2.2, 0.4), Vector3(-0.8, pie - _cota(0, 0), 0)), true)
		_nivel_sn(burro, q[0], q[1], _cota(0, 0), RegionKit.face(q[0], q[1], 0 if q[1] < 5 else q[0], 2 if q[1] < 5 else 30))
	# El muelle de carga: cien barras justas, contadas a mano, bajo un techo sin paredes.
	_pila_hp(5.2, 19.4, 0.1, 5, 4, 5)
	_trineo_hp(-0.4, 18.4, 0.5, 5)
	var techo := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			techo.add_child(_tubo_hp(0.17, 0.14, 4.6 + 0.5 * k, "cedro", Vector3(s * 3.8, -0.6, k * 1.9)), true)
			techo.add_child(kit.solid(Vector3(0.34, 3.4, 0.34), Vector3(s * 3.8, 0, k * 1.9)), true)
	_sesgo_hp(techo, Vector3(8.8, 0.16, 5.6), "tabla", Vector3(0, 4.05, 0), Vector3(-0.26, 0, 0))
	_sesgo_hp(techo, Vector3(8.6, 0.26, 5.3), "nieve", Vector3(0, 4.26, 0), Vector3(-0.26, 0, 0))
	_armazon_ao(techo, 5.2, 19.4, 0.1)
	_cartel_hp("PARA LOS CHICOS DEL BAJO\nVERANO 31 — CIEN DE CIEN", Vector2(3.4, 0.9), 10.6, 17.4, RegionKit.face(10.6, 17.4, 6, 10), "azul", 0.0032)
	# La romana: una viga que pesa barras contra una bolsa de piedras.
	var romana := Node3D.new()
	romana.add_child(_tubo_hp(0.9, 0.7, 0.7, "tabla", Vector3(0, -0.4, 0)), true)
	romana.add_child(_tubo_hp(0.2, 0.16, 3.4, "cedro", Vector3(0, 0.2, 0)), true)
	_sesgo_hp(romana, Vector3(4.4, 0.2, 0.2), "roble", Vector3(0, 3.5, 0), Vector3(0, 0, 0.1))
	for s: float in [-1.0, 1.0]:
		var y_ := 3.5 + s * 0.2
		for k: float in [-1.0, 1.0]:
			_palo_hp(romana, Vector3(s * 2.0, y_, 0), Vector3(s * 2.0 + k * 0.5, y_ - 1.7, 0), 0.03, "soga")
		romana.add_child(_caja_hp(Vector3(1.3, 0.08, 0.7), "tabla", Vector3(s * 2.0, y_ - 1.78, 0)), true)
	_barra_hp(romana, Vector3(-2.0, 1.6, 0))
	romana.add_child(_pintar_hp(kit.boulder(Vector3(0.8, 0.8, 0.6), "paja", 4, Vector3(2.0, 2.36, 0)), "soga"), true)
	romana.add_child(kit.solid(Vector3(1.6, 3.0, 1.6)), true)
	_armazon_ao(romana, -6.4, 7.6, 0.5)
	# Las casas: ninguna mira a otra, todas miran a la canaleta.
	_casa_hp(6.4, 5.0, 2.5, 2.2, "rojo", [["puerta", -1.4], ["ventana", 1.4]], 1.0, -12.0, -4.6, RegionKit.face(-12.0, -4.6, -4, 4))
	_casa_hp(5.2, 6.2, 2.9, 2.6, "azul", [["puerta", 1.2], ["ventana", -1.1]], -1.0, 15.6, 4.6, RegionKit.face(15.6, 4.6, 8, 8))
	_casa_hp(7.4, 4.8, 2.3, 1.9, "verde", [["ventana", -2.4], ["puerta", 0.0], ["ventana", 2.4]], 0.0, 7.0, -14.6, RegionKit.face(7.0, -14.6, -1, -10))
	_casa_hp(4.6, 4.6, 3.4, 3.0, "uva", [["puerta", 0.0]], 1.0, -17.4, 12.4, RegionKit.face(-17.4, 12.4, -11, 4))
	# La oficina de Rómulo: tres paredes de cajones con todos los remitos de treinta y un años, y la cuarta sin hacer para que entre la luz.
	var ofi := Node3D.new()
	ofi.add_child(kit.block(Vector3(6.0, 1.3, 4.6), "piedra_rustica", Vector3(0, -1.15, 0)), true)
	ofi.add_child(_caja_hp(Vector3(5.8, 0.06, 4.4), "corte", Vector3(0, 0.14, 0)), true)
	for q: Array in [[Vector3(5.8, 2.7, 0.24), Vector3(0, 0.2, 2.1)], [Vector3(0.24, 2.7, 4.2), Vector3(-2.8, 0.2, 0)], [Vector3(0.24, 2.7, 4.2), Vector3(2.8, 0.2, 0)]]:
		ofi.add_child(kit.block(q[0], "madera_viga", q[1]), true)
	for i in 31: # un cajón por verano
		var fila := int(i / 8.0)
		ofi.add_child(_caja_hp(Vector3(0.58, 0.5, 0.42), ["cedro", "duela", "roble"][(i * 2) % 3], Vector3(-2.3 + (i % 8) * 0.655, 0.2 + fila * 0.58, 1.78)), true)
		ofi.add_child(_caja_hp(Vector3(0.3, 0.16, 0.03), "papel", Vector3(-2.3 + (i % 8) * 0.655, 0.36 + fila * 0.58, 1.56)), true)
	_sesgo_hp(ofi, Vector3(7.0, 0.16, 5.8), "tabla", Vector3(0, 3.35, 0), Vector3(-0.16, 0, 0))
	_sesgo_hp(ofi, Vector3(6.8, 0.26, 5.5), "nieve", Vector3(0, 3.56, 0), Vector3(-0.16, 0, 0))
	for s: float in [-1.0, 1.0]:
		ofi.add_child(_tubo_hp(0.13, 0.13, 2.8, "cedro", Vector3(s * 2.75, 0.2, -2.05)), true)
	ofi.add_child(_caja_hp(Vector3(2.2, 0.1, 0.9), "roble", Vector3(-1.0, 0.98, 0.2)), true)
	for s: float in [-1.0, 1.0]:
		ofi.add_child(_caja_hp(Vector3(0.1, 0.8, 0.8), "roble", Vector3(-1.0 + s * 1.0, 0.2, 0.2)), true)
	for i in 3:
		ofi.add_child(_caja_hp(Vector3(0.34, 0.03 + 0.05 * i, 0.46), "papel", Vector3(-1.7 + i * 0.6, 1.08, 0.2)), true)
	ofi.add_child(kit.solid(Vector3(2.2, 0.9, 0.9), Vector3(-1.0, 0.2, 0.2)), true)
	_letra_pr(ofi, "REMITOS", Vector3(0, 2.75, 1.96), PI, 0.006, Color("f2ead8"))
	var ro := RegionKit.face(-9.6, 15.6, -5, 9)
	_armazon_ao(ofi, -9.6, 15.6, ro)
	var suelo_ofi := _cota(-9.6, 15.6) + 0.2
	_escalon_sn(-9.6 - sin(ro) * 2.65, 15.6 - cos(ro) * 2.65, ro, suelo_ofi, 2.6)
	var i_r := 0
	for q: Array in [[-1.7, "El remito del verano 3. Firma: «Recibido, gracias, Hna. Amparo». La letra se cae para la derecha."],
			[-1.1, "El remito del verano 11. «Recibido, gracias, Hna. Amparo». La misma letra, pero apretada, como quien copia."],
			[-0.5, "El remito del verano 30. Hna. Amparo escribió «resivido». La hermana Amparo enseñaba a leer."]]:
		i_r += 1
		var en := _dentro_ao(-9.6, 15.6, ro, q[0], -0.6)
		marca("remito_%d" % i_r, "remito", "obra", "Mirar la firma del remito", en.x, en.y, q[1], suelo_ofi - _cota(en.x, en.y))
	# El puesto de Hipólita: un cucurucho de tres metros y un toldo que no necesita sombra.
	var puesto := Node3D.new()
	puesto.add_child(_caja_hp(Vector3(3.6, 1.4, 1.0), "crema", Vector3(0, -0.3, 0)), true)
	for i in 6:
		puesto.add_child(_caja_hp(Vector3(0.3, 1.0, 0.04), "frutilla", Vector3(-1.5 + i * 0.6, 0.05, -0.51)), true)
	puesto.add_child(_caja_hp(Vector3(3.8, 0.1, 1.3), "roble", Vector3(0, 1.1, 0)), true)
	for i in 5:
		puesto.add_child(_tubo_hp(0.24, 0.24, 0.1, ["chocolate", "limon", "frutilla", "uva", "crema"][i], Vector3(-1.4 + i * 0.7, 1.18, 0.1)), true)
		puesto.add_child(_tubo_hp(0.28, 0.28, 0.08, "estano", Vector3(-1.4 + i * 0.7, 1.12, 0.1)), true)
	for s: float in [-1.0, 1.0]:
		for k: float in [-0.5, 1.6]:
			puesto.add_child(_tubo_hp(0.07, 0.07, 3.0, "blanco", Vector3(s * 1.8, -0.3, k)), true)
	for i in 8:
		_sesgo_hp(puesto, Vector3(0.52, 0.06, 3.0), "frutilla" if i % 2 else "blanco", Vector3(-1.82 + i * 0.52, 2.82, 0.4), Vector3(-0.2, 0, 0))
	puesto.add_child(kit.solid(Vector3(3.8, 1.2, 1.2)), true)
	_armazon_ao(puesto, 0.6, -5.4, RegionKit.face(0.6, -5.4, -3, 0))
	var cono := Node3D.new()
	cono.add_child(_tubo_hp(0.8, 0.8, 0.5, "tabla", Vector3(0, -0.4, 0)), true)
	cono.add_child(_tubo_hp(0.14, 0.62, 1.9, "barquillo", Vector3(0, 0.08, 0)), true)
	cono.add_child(_tubo_hp(0.7, 0.7, 0.16, "barquillo_osc", Vector3(0, 1.9, 0)), true)
	for q: Array in [["frutilla", 0.66, 2.3, 0.0], ["crema", 0.54, 2.95, 0.12], ["chocolate", 0.42, 3.45, -0.08]]:
		var bocha := MeshInstance3D.new()
		var bola := SphereMesh.new()
		bola.radius = q[1]
		bola.height = q[1] * 2.0
		bocha.mesh = bola
		bocha.position = Vector3(q[3], q[2], 0)
		cono.add_child(_pintar_hp(bocha, q[0]), true)
	cono.add_child(kit.solid(Vector3(1.2, 2.6, 1.2)), true)
	_armazon_ao(cono, 4.4, -7.2, 0.3)
	# Sillas del pueblo para una fila de chicos que nunca subió.
	for q: Array in [[-3.6, -3.0, 0.4], [-4.6, -3.8, 0.9], [-5.2, -5.2, 1.3]]:
		pon("silla", q[0], q[1], q[2], 0.8)
	_nieve_hp(11.6, -10.4, 3.0, 0.8, 2.2, 0.4)
	_nieve_hp(-20.6, 6.6, 2.6, 0.7, 3.4, 1.0)
	_nieve_hp(20.4, 11.6, 3.4, 0.9, 2.4, -0.3)
	_trineo_hp(10.6, 6.0, 2.1, 0)
	marca("ultima_carga", "ultima_carga", "obra", "Soltar la última carga", 0.6, 16.4, "El freno salta. Cien barras empiezan a moverse todas juntas, despacio, como quien se levanta de una silla después de mucho.")
	pon("tablon_misiones", -7.2, -0.6, 2.2)
	pon("barril", 2.8, -8.2, 0.3, 0.8)
	for q: Array in [[-4.6, 2.4], [6.4, 8.4], [-13.0, 8.6], [10.4, 13.2], [-5.4, -12.0], [12.4, -8.0]]:
		farol(q[0], q[1])
	for q: Array in [["parada_ildefonsa1", 2.0, 17.8, 5.2, 19.4], ["parada_ildefonsa2", -4.4, 8.6, -6.4, 7.6], ["parada_ildefonsa3", 6.0, 12.6, 3.0, 14.6], ["parada_ildefonsa4", -2.0, 0.6, -3.6, -3.0],
			["parada_romulo1", -7.4, 12.0, -9.6, 15.6], ["parada_romulo2", -6.0, 10.4, -6.4, 7.6], ["parada_romulo3", -13.4, 6.4, -13.0, 8.6], ["parada_romulo4", 0.2, 14.6, 5.2, 19.4],
			["parada_hipolita1", -0.3, -3.9, 0.6, -5.4], ["parada_hipolita2", 3.0, -5.6, 4.4, -7.2], ["parada_hipolita3", -4.0, -1.6, -4.6, -3.8], ["parada_hipolita4", -3.4, -10.4, -5.4, -12.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("ildefonsa", 1.0, 13.0)
	_vecino("romulo", -5.6, 12.6)
	_vecino("hipolita", -0.8, -2.8)
	inscripcion("promesa", -1.6, 9.4, "La promesa, en bronce", "«Cien barras cada verano, mientras haya un chico con fiebre.» Abajo, más chico: «Firmamos todos. Los que no sabían firmar, pusieron la mano.» Hay cuarenta y dos manos en la chapa.")
	manada("hp_pinguinos_p", ["pinguino_sifon"], 3, -21.0, -14.6, 2.4)
	manada("hp_flamencos_p", ["flamenco_termometro"], 2, 24.4, -1.0, 2.0)
	recurso("madera", -21.6, 16.6)
	recurso("mineral", 14.6, -20.6)
	cofre(premio(2), 11.4, -17.4, 0.6)
	plantas(["pino_nevado_a", "pino_nevado_b", "roca_helada_a"], 14, 25.0, 29.0, 0.8, 1.2)
	zona_mision("hp_pueblo", "El Hielo Prometido", 28.0)

func hp_laguna() -> void:
	giro = -0.5
	# El Corte: la laguna rayada como cuaderno, con un rincón ya cosechado y las barras puestas a escurrir.
	var alto := -INF
	for i in 24:
		var a := TAU * i / 24.0
		alto = maxf(alto, _cota(cos(a) * 14.0, sin(a) * 14.0 - 1.0))
	alto += 0.05
	_sin_pasto(0, -1, 17.0)
	# Se arma en paños de cuatro metros. Los del rincón cortado no tienen tapa: ahí se ve el agua.
	var hielo := Node3D.new()
	for i in range(-4, 4):
		for j in range(-4, 4):
			var c := Vector2((i + 0.5) * 3.6, (j + 0.5) * 3.6)
			if c.length() > 13.6:
				continue
			var abierto := i >= 1 and j <= -1 and c.length() < 11.0
			if abierto:
				hielo.add_child(_caja_hp(Vector3(3.6, 1.0, 3.6), "agua_mansa", Vector3(c.x, -1.16, c.y)), true)
				hielo.add_child(kit.solid(Vector3(3.6, 1.0, 3.6), Vector3(c.x, -1.16, c.y)), true)
				continue
			hielo.add_child(kit.box(Vector3(3.56, 1.4, 3.56), "hielo", Vector3(c.x, -1.4, c.y)), true)
			hielo.add_child(kit.solid(Vector3(3.6, 1.4, 3.6), Vector3(c.x, -1.4, c.y)), true)
			if (i * 3 + j * 5) % 4 != 0: # nieve barrida para poder marcar
				hielo.add_child(_caja_hp(Vector3(2.6 + 0.3 * absi(i % 3), 0.05, 2.2 + 0.4 * absi(j % 3)), "escarcha", Vector3(c.x + 0.2, -0.01, c.y - 0.2)), true)
			for k in 3:
				hielo.add_child(_caja_hp(Vector3(3.5, 0.02, 0.05), "azul", Vector3(c.x, 0.0, c.y - 1.2 + k * 1.2)), true)
	for k in 6: # témpanos sueltos en el agua
		_barra_hp(hielo, Vector3(5.0 + (k % 3) * 1.9, -0.46, -2.6 - int(k / 3.0) * 3.0), 0.4 * k - 0.8, Vector3(1.6, 0.44, 0.8))
	_nivel_sn(hielo, 0, -1, alto)
	for i in 26: # la orilla de nieve, con una entrada por el sur
		var a := TAU * i / 26.0
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.42:
			continue
		_nieve_hp(cos(a) * 16.2, sin(a) * 16.2 - 1.0, 4.4, 0.55 + 0.25 * (i % 3), 2.8, -a)
	for k in 3:
		_escalon_sn(-3.0 + k * 3.0, 13.9, 0.0, alto, 2.8)
	# La sierra grande: un volante, dos cigüeñas y un serrucho de tres metros colgado.
	var maquina := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_palo_hp(maquina, Vector3(s * 1.4, 0, 1.3), Vector3(s * 0.9, 3.4, 0), 0.22, "cedro")
		_palo_hp(maquina, Vector3(s * 1.4, 0, -1.3), Vector3(s * 0.9, 3.4, 0), 0.22, "cedro")
		maquina.add_child(_caja_hp(Vector3(0.24, 0.2, 3.2), "tabla", Vector3(s * 1.4, 0, 0)), true)
	maquina.add_child(_caja_hp(Vector3(2.4, 0.26, 0.3), "cedro", Vector3(0, 3.36, 0)), true)
	maquina.add_child(_pintar_hp(_aro_pu(0.8, 0.09, "oro", Vector3(1.25, 2.1, 0), Vector3(0, 0, PI * 0.5)), "rojo"), true)
	maquina.add_child(_rollo_hp(0.08, 2.9, "hierro", Vector3(0, 2.1, 0)), true)
	for k in 3:
		_sesgo_hp(maquina, Vector3(0.06, 1.5, 0.1), "rojo", Vector3(1.25, 2.1, 0), Vector3(k * PI / 3.0, 0, 0))
	maquina.add_child(_caja_hp(Vector3(0.04, 2.6, 0.4), "acero", Vector3(0, 0.05, 0)), true)
	for k in 9:
		maquina.add_child(_caja_hp(Vector3(0.05, 0.12, 0.12), "acero", Vector3(0, 0.1 + k * 0.28, -0.24)), true)
	maquina.add_child(kit.solid(Vector3(2.8, 3.0, 2.0)), true)
	_nivel_sn(maquina, 1.4, -6.2, alto, PI * 0.5)
	# Las barras de hoy, cada una con su marca.
	for q: Array in [[1, -5.4, 0.2, 0.3, "Barra derecha, sin burbujas. En la punta, a punzón: «31»."], [2, -8.6, -4.0, -0.5, "Una rama quedó adentro, con todas las hojas. Esta no la mandan: la guardan para mirarla."], [3, -2.0, 5.4, 1.1, "Al lado, en la nieve, alguien contó con rayitas: noventa y siete, noventa y ocho, noventa y nueve."]]:
		var b := Node3D.new()
		_barra_hp(b, Vector3(0, 0.12, 0), 0.0, Vector3(1.9, 0.6, 0.6))
		for s: float in [-1.0, 1.0]:
			b.add_child(_caja_hp(Vector3(0.14, 0.12, 0.9), "cedro", Vector3(s * 0.6, 0, 0)), true)
		b.add_child(kit.solid(Vector3(1.9, 0.7, 0.6)), true)
		_nivel_sn(b, q[1], q[2], alto, q[3])
		marca("barra_cortada_%d" % q[0], "barra_cortada", "obra", "Marcar la barra", q[1], q[2] + 1.1, q[4], alto - _cota(q[1], q[2] + 1.1))
	# La casilla de la cuadrilla, sobre patines: la corren según dónde se corta.
	var casilla := Node3D.new()
	for s: float in [-1.0, 1.0]:
		casilla.add_child(_caja_hp(Vector3(3.6, 0.24, 0.24), "hierro", Vector3(0, 0, s * 0.9)), true)
	casilla.add_child(_caja_hp(Vector3(3.0, 2.2, 2.2), "tabla_pintada", Vector3(0, 0.24, 0)), true)
	casilla.add_child(_caja_hp(Vector3(0.9, 1.8, 0.06), "azul", Vector3(-0.6, 0.3, -1.12)), true)
	casilla.add_child(_caja_pr(Vector3(0.7, 0.6, 0.06), "ventana", Vector3(0.7, 1.3, -1.12)), true)
	_sesgo_hp(casilla, Vector3(3.6, 0.14, 2.9), "hojalata", Vector3(0, 2.62, 0), Vector3(0.16, 0, 0))
	_sesgo_hp(casilla, Vector3(3.4, 0.18, 2.6), "nieve", Vector3(0, 2.77, 0), Vector3(0.16, 0, 0))
	casilla.add_child(_tubo_hp(0.12, 0.12, 1.2, "hierro", Vector3(1.0, 2.4, 0.4)), true)
	casilla.add_child(kit.solid(Vector3(3.2, 2.5, 2.3)), true)
	_nivel_sn(casilla, -8.4, 5.2, alto, RegionKit.face(-8.4, 5.2, 0, -1))
	_trineo_hp(6.2, 17.6, -1.2, 3)
	_cartel_hp("HIELO DE CUARENTA CENTÍMETROS: SE CORTA.\nDE VEINTE: SE ESPERA.\nDE DIEZ: SE CORRE.", Vector2(4.4, 1.0), 8.4, 14.8, RegionKit.face(8.4, 14.8, 3, 22), "roble", 0.0024)
	farol(-3.8, 17.6)
	manada("hp_alces_l", ["alce_serrador"], 3, -15.4, -13.0, 2.0)
	manada("hp_narvales_l", ["narval_punzon"], 2, 0.6, -10.6, 1.8)
	manada("hp_focas_l", ["foca_barril"], 3, 19.0, 6.0, 2.4)
	recurso("esencia", -18.4, 8.6)
	recurso("hierba", 14.4, 15.4)
	cofre(premio(2), -11.6, 12.8, 2.4)
	plantas(["pino_nevado_b", "roca_helada_c"], 10, 20.0, 23.0, 0.8, 1.1)
	zona_mision("hp_laguna", "El Corte", 23.0)

func hp_camara() -> void:
	giro = 0.8
	# La Nevera Grande: un galpón de tierra y piedra medio enterrado, con las paredes dobles rellenas de aserrín y las filas de barras hasta el techo.
	_sin_pasto(0, 0, 12.0)
	var piso := -INF
	for i in 5:
		for j in 5:
			piso = maxf(piso, _cota(-6.0 + i * 3.0, -8.0 + j * 4.0))
	piso += 0.1
	var nave := Node3D.new()
	nave.add_child(kit.block(Vector3(12.4, 1.4, 17.4), "piedra_rustica", Vector3(0, -1.4, 0)), true)
	nave.add_child(_caja_hp(Vector3(11.0, 0.05, 16.4), "aserrin_osc", Vector3(0, 0, 0)), true)
	for s: float in [-1.0, 1.0]:
		nave.add_child(kit.block(Vector3(1.0, 4.0, 17.4), "piedra_rustica", Vector3(s * 5.7, 0, 0)), true)
		nave.add_child(_caja_hp(Vector3(0.1, 3.6, 16.2), "tabla", Vector3(s * 5.16, 0.1, 0)), true)
		nave.add_child(kit.block(Vector3(3.9, 4.0, 1.0), "piedra_rustica", Vector3(s * 3.75, 0, -8.2)), true)
		_sesgo_hp(nave, Vector3(1.8, 3.2, 0.16), "cedro", Vector3(s * 2.7, 1.7, -9.3), Vector3(0, s * -1.05, 0), true) # las hojas del portón
	nave.add_child(kit.block(Vector3(12.4, 4.0, 1.0), "piedra_rustica", Vector3(0, 0, 8.2)), true)
	nave.add_child(_caja_hp(Vector3(4.2, 0.6, 1.1), "cedro", Vector3(0, 3.5, -8.2)), true)
	var falda := Vector2(6.9, 2.6)
	for s: float in [-1.0, 1.0]:
		var hoja := Node3D.new()
		hoja.position = Vector3(s * falda.x * 0.5, 4.0 + falda.y * 0.5, 0)
		hoja.rotation.z = -s * falda.angle()
		hoja.add_child(kit.block(Vector3(falda.length() + 0.3, 0.3, 18.4), "madera_viga", Vector3(0, -0.15, 0)), true)
		hoja.add_child(_caja_hp(Vector3(falda.length(), 0.7, 18.0), "nieve", Vector3(0, 0.12, 0)), true)
		nave.add_child(hoja, true)
		for z_: float in [-8.2, 8.2]:
			var pi_ := kit.gable(0.8, 12.4, 2.4, "piedra_rustica", Vector3(0, 4.0, z_))
			pi_.rotation.y = PI * 0.5
			if s > 0.0:
				nave.add_child(pi_, true)
	for k in 4:
		nave.add_child(_caja_hp(Vector3(10.6, 0.3, 0.3), "cedro", Vector3(0, 3.7, -6.0 + k * 4.0)), true)
	_nivel_sn(nave, 0, 0, piso)
	_escalon_sn(0, -9.4, 0.0, piso, 3.0)
	# Las filas: tres llenas, una empezada, y lugar marcado para veranos que todavía no llegaron.
	var i_f := 0
	for q: Array in [[-3.4, 4.6, 7, "Fila del verano 31: cien. Barridas, parejas, orgullosas."], [3.4, 4.6, 7, "Fila de reserva: cien. «Por si un verano viene fiero.» Nadie se acuerda del último que vino fiero."],
			[-3.4, -2.6, 6, "Atrás de esta fila hay barras de hace ocho veranos, con el sello de «entregado». Volvieron en el carro, de noche."], [3.4, -2.6, 3, "La fila del verano que viene. Ya la empezaron. Le pusieron un moño."]]:
		i_f += 1
		var fila := Node3D.new()
		for k: int in q[2]:
			for i in 3:
				for j in 2:
					_barra_hp(fila, Vector3((j - 0.5) * 1.3, 0.05 + k * 0.45, (i - 1) * 0.62), 0.0, Vector3(1.24, 0.42, 0.56))
			fila.add_child(_caja_hp(Vector3(2.5, 0.04, 1.8), "aserrin", Vector3(0, 0.46 + k * 0.45, 0)), true)
		fila.add_child(kit.solid(Vector3(2.6, q[2] * 0.45, 1.9)), true)
		_nivel_sn(fila, q[0], q[1], piso)
		var lado := -1.0 if q[0] < 0.0 else 1.0
		marca("fila_nevera_%d" % i_f, "fila_nevera", "obra", "Contar la fila", q[0] - lado * 1.9, q[1], q[3], piso - _cota(q[0] - lado * 1.9, q[1]))
	var mono := Node3D.new()
	mono.add_child(_caja_hp(Vector3(2.66, 0.1, 0.14), "rojo", Vector3(0, 1.38, 0)), true)
	for s: float in [-1.0, 1.0]:
		_sesgo_hp(mono, Vector3(0.6, 0.3, 0.08), "rojo", Vector3(s * 0.3, 1.6, 0), Vector3(0, 0, s * 0.4))
	_nivel_sn(mono, 3.4, -2.6, piso)
	# El guinche que levanta las barras hasta la boca de la canaleta.
	var guinche := Node3D.new()
	guinche.add_child(_tubo_hp(0.24, 0.2, 6.4, "cedro", Vector3(0, -0.6, 0)), true)
	_palo_hp(guinche, Vector3(0, 5.2, 0), Vector3(0, 5.6, -3.6), 0.2, "cedro")
	_palo_hp(guinche, Vector3(0, 3.6, 0), Vector3(0, 5.4, -2.0), 0.14, "cedro")
	_palo_hp(guinche, Vector3(0, 5.55, -3.4), Vector3(0, 2.6, -3.4), 0.05, "soga")
	_barra_hp(guinche, Vector3(0, 1.9, -3.4), 0.3)
	for s: float in [-1.0, 1.0]:
		_palo_hp(guinche, Vector3(0, 2.7, -3.4), Vector3(s * 0.42, 2.2, -3.4), 0.05, "hierro")
	guinche.add_child(kit.solid(Vector3(0.6, 4.0, 0.6)), true)
	_armazon_ao(guinche, -9.6, -7.0, 0.5)
	for q: Array in [[8.6, -11.6, 1.2, 4], [11.4, -7.6, 0.4, 0]]:
		_trineo_hp(q[0], q[1], q[2], q[3])
	_nieve_hp(8.4, 3.0, 4.0, 1.6, 9.0, 0.0)
	_nieve_hp(-8.4, 4.0, 4.0, 1.5, 8.0, 0.1)
	_nieve_hp(1.0, 10.6, 11.0, 1.7, 4.0, 0.0)
	var lampara := Node3D.new()
	lampara.add_child(_caja_hp(Vector3(0.4, 0.46, 0.4), "ojo", Vector3(0, 2.6, 0)), true)
	_palo_hp(lampara, Vector3(0, 3.02, 0), Vector3(0, 3.8, 0), 0.05, "hierro")
	_nivel_sn(lampara, 0, 6.0, piso)
	brillo(0, 5.0, 3.0, 1.6, 10.0, Color("ffd8a0"))
	brillo(0, -3.0, 3.0, 1.4, 9.0, Color("bfe4ff"))
	inscripcion("regla", 4.4, -10.8, "Reglamento de la nevera", "1. La puerta se cierra. 2. La puerta se cierra. 3. Si entrás a llorar, en verano, adentro: no se conserva, pero ayuda.")
	manada("hp_osos_c", ["oso_escarchero"], 2, -15.4, 6.0, 2.4)
	manada("hp_langostinos_c", ["langostino_pica"], 4, 0.4, -16.4, 2.4)
	manada("hp_repartidores_c", ["repartidor_vacio"], 2, 15.8, 1.6, 2.2)
	recurso("mineral", 14.6, 10.6)
	recurso("madera", -13.0, -12.4)
	cofre(premio(2), 0.0, 6.2, 0.0, piso - _cota(0.0, 6.2))
	plantas(["pino_nevado_a", "roca_helada_a", "roca_helada_c"], 10, 18.0, 21.0, 0.8, 1.2)
	zona_mision("hp_camara", "La Nevera Grande", 21.0)

func hp_tranquera() -> void:
	giro = 1.4
	# La tranquera del pueblo: hasta acá llegó Bautista hace un mes. Del otro lado del alambre, su carpa, y ahí se quedó.
	for i in 9:
		var x_ := -16.0 + i * 4.0
		if i == 4 or absf(x_) > 16.5:
			continue
		var z_ := 0.3 * sin(i * 1.3)
		var cerco := Node3D.new()
		for s: float in [-1.0, 1.0]:
			cerco.add_child(_tubo_hp(0.12, 0.1, 1.9, "cedro", Vector3(s * 1.8, -0.6, 0)), true)
		for y_: float in [0.45, 0.95]:
			cerco.add_child(_rollo_hp(0.08, 4.0, "duela", Vector3(0, y_, 0.02 * i)), true)
		cerco.add_child(kit.solid(Vector3(3.8, 1.2, 0.24)), true)
		_armazon_ao(cerco, x_, z_, 0.03 * (i % 3 - 1))
	var porton := Node3D.new() # abierto de par en par: nunca hizo falta empujarlo
	for s: float in [-1.0, 1.0]:
		porton.add_child(_tubo_hp(0.22, 0.18, 4.4, "cedro", Vector3(s * 2.0, -0.6, 0)), true)
		porton.add_child(kit.solid(Vector3(0.44, 3.6, 0.44), Vector3(s * 2.0, 0, 0)), true)
	porton.add_child(_caja_hp(Vector3(5.2, 0.7, 0.16), "azul", Vector3(0, 3.3, 0)), true)
	porton.add_child(_caja_hp(Vector3(5.5, 0.16, 0.5), "nieve", Vector3(0, 4.0, 0)), true)
	_letra_pr(porton, "EL HIELO PROMETIDO", Vector3(0, 3.65, -0.09), PI, 0.0058, Color("f2ead8"))
	_letra_pr(porton, "ABRÍGUESE Y PASE", Vector3(0, 3.65, 0.09), 0.0, 0.0056, Color("f2ead8"))
	for i in 3:
		_sesgo_hp(porton, Vector3(0.12, 0.12, 3.4), "duela", Vector3(-2.3, 0.4 + i * 0.4, 1.8), Vector3(0, -0.15, 0))
	_sesgo_hp(porton, Vector3(0.1, 0.1, 3.5), "duela", Vector3(-2.34, 0.8, 1.8), Vector3(0.24, -0.15, 0))
	_armazon_ao(porton, 0, 0.1)
	_senda_hp([Vector2(0.6, -16.0), Vector2(0, -6.0), Vector2(0, 1.0)], 1.8)
	# El campamento: carpa, fogón y una mochila hecha y deshecha treinta veces.
	pon("tienda_lona", 7.4, -8.4, 2.2)
	fogata(3.8, -6.0)
	pon("silla", 5.2, -4.6, 2.6, 0.9)
	var tronco := Node3D.new()
	tronco.add_child(_rollo_hp(0.3, 2.6, "alce", Vector3(0, 0.16, 0)), true)
	tronco.add_child(kit.solid(Vector3(2.6, 0.44, 0.6)), true)
	_armazon_ao(tronco, 2.2, -8.4, 0.5)
	var mochila := Node3D.new()
	mochila.add_child(_caja_hp(Vector3(0.6, 0.8, 0.4), "cuero", Vector3(0, -0.04, 0)), true)
	mochila.add_child(_caja_hp(Vector3(0.5, 0.36, 0.2), "goma_osc", Vector3(0, 0.1, -0.3)), true)
	mochila.add_child(_rollo_hp(0.15, 0.8, "cuadrille", Vector3(0, 0.9, 0)), true)
	_armazon_ao(mochila, 9.8, -5.6, 0.7)
	# Treinta días de senderito: ida hasta el portón, vuelta a la carpa.
	for i in 11:
		var q := Vector2(6.0, -6.4).lerp(Vector2(0.8, -1.4), i / 10.0) + Vector2(0.5, 0.4) * sin(i * 0.6)
		_armazon_ao(_tubo_hp(0.42, 0.42, 0.24, "tabla" if i % 3 else "duela"), q.x, q.y, i * 0.7, -0.19)
	var cajita := Node3D.new() # lo que trajo de regalo
	cajita.add_child(_caja_hp(Vector3(0.9, 0.5, 0.6), "tabla_pintada", Vector3(0, -0.02, 0)), true)
	cajita.add_child(_caja_hp(Vector3(0.94, 0.06, 0.12), "rojo", Vector3(0, 0.46, 0)), true)
	cajita.add_child(_caja_hp(Vector3(0.12, 0.06, 0.64), "rojo", Vector3(0, 0.465, 0)), true)
	_armazon_ao(cajita, 8.6, -4.2, 0.3)
	inscripcion("cuaderno_bautista", 10.8, -7.4, "Cuaderno abierto, muchas tachaduras", "Buenas tardes, ustedes no me conocen. ~ Hola, soy uno de los. ~ Señora: gracias. ~ ¿Cómo se agradece un hielo?")
	_cartel_hp("AL CORTE ← · → AL LAZARETO\nAL PUEBLO: DERECHO Y PARA ARRIBA", Vector2(3.6, 0.7), -5.0, -4.6, RegionKit.face(-5.0, -4.6, -1, -11), "roble", 0.0026)
	farol(3.0, 1.8)
	for q: Array in [["parada_bautista1", 4.8, -3.6, 0, 0], ["parada_bautista2", 5.4, -7.6, 3.8, -6.0], ["parada_bautista3", 1.2, -1.8, 0, 3], ["parada_bautista4", 9.4, -4.6, 8.6, -4.2]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("bautista", 4.4, -4.2)
	manada("hp_abejorros_t", ["abejorro_granizo"], 3, -12.4, 9.6, 2.0)
	manada("hp_barquillos_t", ["barquillo_zancudo"], 2, 7.6, 14.6, 2.0)
	recurso("hierba", -9.6, -12.0)
	recurso("madera", 13.4, 5.6)
	cofre(premio(2), -14.0, -6.4, 1.8)
	plantas(["pino_nevado_a", "pino_nevado_b", "tocon"], 12, 12.0, 17.4, 0.8, 1.2)
	zona_mision("hp_tranquera", "La Tranquera Abierta", 17.0)

func hp_lazareto() -> void:
	giro = -0.25
	# El lazareto del bajo: donde pasaron las noches de fiebre. Quedaron las paredes, las camitas y la puerta de medir.
	for q: Vector2 in [Vector2(0, 0), Vector2(-7, 0), Vector2(7, 0)]:
		_sin_pasto(q.x, q.y, 6.5)
	var piso := -INF
	for i in 6:
		piso = maxf(piso, maxf(_cota(-10.0 + i * 4.0, -3.6), _cota(-10.0 + i * 4.0, 3.6)))
	piso += 0.12
	var sala := Node3D.new()
	sala.add_child(kit.block(Vector3(21.0, 1.6, 8.4), "piedra_sillar", Vector3(0, -1.6, 0)), true)
	for i in 10: # damero de baldosas
		for j in 4:
			if (i + j) % 2 == 0:
				sala.add_child(_caja_hp(Vector3(2.0, 0.03, 2.0), "enlozado", Vector3(-9.0 + i * 2.0, 0, -3.0 + j * 2.0)), true)
	# Muros a distinta altura: la nieve se fue llevando el techo de este a oeste.
	for i in 7:
		var x_ := -9.0 + i * 3.0
		var h: float = [4.2, 4.2, 4.0, 3.4, 2.2, 1.4, 0.8][i]
		sala.add_child(kit.block(Vector3(1.5, h, 0.4), "revoque", Vector3(x_ - 0.75, 0, 4.0)), true)
		if h > 2.6:
			sala.add_child(kit.block(Vector3(1.5, 0.9, 0.4), "revoque", Vector3(x_ + 0.75, 0, 4.0)), true)
			sala.add_child(kit.block(Vector3(1.5, h - 2.7, 0.4), "revoque", Vector3(x_ + 0.75, 2.7, 4.0)), true)
			sala.add_child(_caja_hp(Vector3(0.08, 1.8, 0.1), "blanco", Vector3(x_ + 0.75, 0.9, 4.0)), true)
		else:
			sala.add_child(kit.block(Vector3(1.5, h * 0.8, 0.4), "revoque", Vector3(x_ + 0.75, 0, 4.0)), true)
		if i != 3:
			sala.add_child(kit.block(Vector3(3.0, maxf(0.7, h - 0.6 * (i % 2)), 0.4), "revoque", Vector3(x_, 0, -4.0)), true)
	sala.add_child(kit.block(Vector3(0.4, 4.2, 8.4), "revoque", Vector3(-10.3, 0, 0)), true)
	var pi_ := kit.gable(0.4, 8.4, 2.4, "revoque", Vector3(-10.3, 4.2, 0))
	sala.add_child(pi_, true)
	for s: float in [-1.0, 1.0]:
		_sesgo_pm(sala, Vector3(6.4, 0.2, 5.4), "teja", Vector3(-7.4, 5.4, s * 2.3), Vector3(s * 0.5, 0, 0))
		_sesgo_hp(sala, Vector3(6.0, 0.24, 4.8), "nieve", Vector3(-7.4, 5.62, s * 2.3), Vector3(s * 0.5, 0, 0))
	for k in 3:
		sala.add_child(_caja_hp(Vector3(0.24, 0.24, 8.0), "cedro", Vector3(-9.0 + k * 2.4, 4.1, 0)), true)
	# Doce camitas de doscientas que hubo. Las del fondo todavía están tendidas.
	for i in 6:
		_camita_hp(sala, Vector3(-8.8 + i * 3.0, 0, 2.7), 0.06 * (i % 3 - 1), ["cuadrille", "pano_cel", "pano_azul"][i % 3], i < 4)
		if i != 3:
			_camita_hp(sala, Vector3(-8.8 + i * 3.0, 0, -2.7), PI + 0.05 * (i % 2), ["pano_cel", "cuadrille", "pano"][i % 3], i < 3)
	_nivel_sn(sala, 0, 0, piso)
	_escalon_sn(0, -4.7, 0.0, piso, 2.8)
	# La puerta de medir: sola, en pie, con una raya por chico y por cumpleaños.
	var puerta := Node3D.new()
	for s: float in [-1.0, 1.0]:
		puerta.add_child(_caja_hp(Vector3(0.24, 2.7, 0.3), "blanco", Vector3(s * 0.76, 0, 0)), true)
	puerta.add_child(_caja_hp(Vector3(1.8, 0.24, 0.34), "blanco", Vector3(0, 2.6, 0)), true)
	puerta.add_child(_caja_hp(Vector3(1.26, 2.56, 0.1), "tabla_pintada", Vector3(0, 0.02, 0)), true)
	for i in 34:
		puerta.add_child(_caja_hp(Vector3(0.16 + 0.06 * (i * 5 % 4), 0.018, 0.02), ["rojo", "azul", "verde", "negro"][i * 3 % 4], Vector3(-0.44 + 0.22 * (i * 7 % 5), 0.62 + i * 0.026, -0.06)), true)
	_letra_pr(puerta, "BAUTI, 6", Vector3(0.26, 1.32, -0.075), PI, 0.0014, Color("c4342c"))
	puerta.add_child(kit.solid(Vector3(1.8, 2.7, 0.34)), true)
	_nivel_sn(puerta, 5.4, 0.2, piso, PI * 0.5)
	marca("marca_altura", "marca_altura", "obra", "Buscar una marca de altura", 4.4, 0.2, "Entre cientos de rayitas, una roja, a la altura de tu cintura: «Bauti, 6 años, sin fiebre». La fecha es de hace treinta y un inviernos.", piso - _cota(4.4, 0.2))
	# El pozo de hielo del lazareto: vacío, y con flores de lata que alguien puso.
	pon("pozo", 7.6, -9.4, 0.4)
	for i in 5:
		var flor := Node3D.new()
		flor.add_child(_tubo_hp(0.02, 0.02, 0.8, "verde", Vector3(0, -0.2, 0)), true)
		flor.add_child(_tubo_hp(0.04, 0.16, 0.12, ["rojo", "limon", "frutilla", "azul", "crema"][i], Vector3(0, 0.56, 0)), true)
		_armazon_ao(flor, 7.6 + cos(i * 1.2) * 1.7, -9.4 + sin(i * 1.2) * 1.7)
	# La hamaca de la convalecencia.
	var hamaca := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			_palo_hp(hamaca, Vector3(s * 1.7, -0.3, k * 0.9), Vector3(s * 1.5, 2.5, 0), 0.12, "cedro")
		for k: float in [-0.3, 0.3]:
			_palo_hp(hamaca, Vector3(s * 0.7 + k, 2.4, 0), Vector3(s * 0.7 + k, 0.56, 0.2 * s), 0.03, "soga")
		hamaca.add_child(_caja_hp(Vector3(0.72, 0.06, 0.3), "rojo", Vector3(s * 0.7, 0.5, 0.2 * s)), true)
	hamaca.add_child(_rollo_hp(0.08, 3.3, "cedro", Vector3(0, 2.46, 0)), true)
	hamaca.add_child(kit.solid(Vector3(3.4, 2.2, 0.8)), true)
	_armazon_ao(hamaca, -5.4, -10.4, 0.6)
	inscripcion("libro_altas", 1.8, -6.6, "Libro de altas, última página", "Hoy se fueron los últimos nueve. Caminando. Ofelia pidió llevarse su cucharita y se la dimos. Avisar a los del hielo que ya está, que gracias, que Dios les pague el frío. — Hna. Amparo")
	manada("hp_bolsas_z", ["bolsa_fiebre"], 4, -14.4, -6.6, 2.6)
	manada("hp_damas_z", ["dama_compresas"], 3, 14.6, 5.4, 2.4)
	manada("hp_frascos_z", ["frasco_tos"], 2, -4.4, 14.0, 2.4)
	recurso("hierba", 12.6, -14.0)
	recurso("hierba", 5.8, 13.4)
	cofre(premio(2), -9.2, 0.0, -PI * 0.5, piso - _cota(-9.2, 0.0))
	plantas(["pasto_a", "tocon", "pino_nevado_b"], 12, 15.0, 21.0, 0.8, 1.2)
	zona_mision("hp_lazareto", "El Lazareto del Bajo", 21.0)

func hp_aserrin() -> void:
	giro = 2.0
	# El Monte de Aserrín: cien años de cepillar para que el hielo duerma tapado. Ya es más alto que las casas.
	_sin_pasto(-2, 0, 14.0)
	var monte := Node3D.new()
	monte.add_child(_tubo_hp(8.6, 5.4, 2.4, "aserrin", Vector3(0, -0.6, 0)), true)
	monte.add_child(_tubo_hp(5.2, 2.2, 2.6, "aserrin_osc", Vector3(0.6, 1.8, 0.4)), true)
	monte.add_child(_tubo_hp(2.2, 0.3, 1.7, "aserrin", Vector3(0.9, 4.4, 0.6)), true)
	monte.add_child(kit.solid(Vector3(9.6, 2.0, 9.6)), true)
	monte.add_child(kit.solid(Vector3(13.4, 1.4, 6.0)), true)
	monte.add_child(kit.solid(Vector3(6.0, 1.4, 13.4)), true)
	monte.add_child(kit.solid(Vector3(5.4, 4.0, 5.4), Vector3(0.6, 0, 0.4)), true)
	for i in 7:
		var a := i * 0.9
		monte.add_child(_pintar_hp(kit.boulder(Vector3(4.4, 1.4, 3.0), "paja", i, Vector3(cos(a) * 7.4, 0.0, sin(a) * 7.4)), "aserrin" if i % 2 else "aserrin_osc"), true)
	_armazon_ao(monte, -2.6, 1.0, 0.0)
	# El caño que lo escupe, desde el cepillo grande.
	var cepillo := Node3D.new()
	cepillo.add_child(_caja_hp(Vector3(3.6, 0.9, 1.4), "hierro", Vector3(0, -0.2, 0)), true)
	cepillo.add_child(_caja_hp(Vector3(5.6, 0.1, 0.9), "acero", Vector3(0, 0.72, 0)), true)
	cepillo.add_child(_rollo_hp(0.4, 1.2, "rojo", Vector3(0, 1.1, 0)), true)
	cepillo.add_child(_caja_hp(Vector3(4.6, 0.2, 0.7), "corte", Vector3(0.8, 0.82, 0)), true)
	cepillo.add_child(_pintar_hp(_aro_pu(0.7, 0.08, "oro", Vector3(-1.4, 0.9, -0.86), Vector3(PI * 0.5, 0, 0)), "hierro"), true)
	for k in 2:
		_sesgo_hp(cepillo, Vector3(0.08, 1.3, 0.08), "hierro", Vector3(-1.4, 0.9, -0.86), Vector3(0, 0, k * PI * 0.5 + 0.3))
	_palo_hp(cepillo, Vector3(0, 1.1, 0.5), Vector3(0, 3.6, 1.8), 0.46, "hojalata")
	_palo_hp(cepillo, Vector3(0, 3.5, 1.6), Vector3(0, 4.6, 5.2), 0.46, "hojalata")
	for q: Array in [[1.8, 3.4], [4.4, 4.1]]:
		cepillo.add_child(_caja_hp(Vector3(0.16, q[1] + 0.4, 0.16), "cedro", Vector3(0, -0.5, q[0])), true)
	cepillo.add_child(kit.solid(Vector3(5.6, 1.3, 1.4)), true)
	_armazon_ao(cepillo, -2.0, -10.6, 0.0)
	# Rollizos apilados y carretillas que esperan.
	for q: Array in [[9.4, -7.6, 0.5, 4], [12.6, 3.6, 1.4, 3]]:
		var pila := Node3D.new()
		for f in int(q[3]):
			for i in int(q[3]) - f:
				var r := _rollo_hp(0.36, 3.8, "alce", Vector3(0, 0.3 + f * 0.62, (i - (int(q[3]) - f - 1) * 0.5) * 0.74))
				pila.add_child(r, true)
				pila.add_child(_rollo_hp(0.32, 3.84, "corte", Vector3(0, 0.3 + f * 0.62, (i - (int(q[3]) - f - 1) * 0.5) * 0.74)), true)
		pila.add_child(kit.solid(Vector3(3.8, 1.6, 2.4)), true)
		_armazon_ao(pila, q[0], q[1], q[2])
	pon("carro", 6.4, 7.6, 0.8)
	pon("banco_carpintero", 5.6, -11.4, 0.2)
	pon("hacha", 8.0, -4.4, 1.0)
	# Las cucharitas: se cayeron del carro hace treinta y un años y los armiños las fueron juntando.
	var i_c := 0
	for q: Array in [[7.4, 2.0, "Una cucharita de lata con una O rayada en el mango."], [-11.6, -5.6, "Dos iniciales y un dibujo de pez."], [-10.4, 9.4, "Tiene marcas de dientes de leche. Muchas."],
			[1.4, 11.2, "Está atada con un hilo rojo a otra, más chica."], [5.0, -7.8, "En el mango dice BAUTI. La B está al revés."]]:
		i_c += 1
		marca("cucharita_perdida_%d" % i_c, "cucharita_perdida", "obra", "Desenterrar la cucharita", q[0], q[1], q[2])
		var cu := Node3D.new()
		_sesgo_hp(cu, Vector3(0.05, 0.6, 0.03), "estano", Vector3(0, 0.2, 0), Vector3(0.3, 0, 0.2))
		cu.add_child(_pintar_hp(kit.boulder(Vector3(0.8, 0.3, 0.8), "paja", i_c, Vector3(0, 0, 0)), "aserrin"), true)
		_armazon_ao(cu, q[0] + 0.4, q[1] + 0.3, i_c * 1.1)
	_cartel_hp("PROHIBIDO TIRARSE DESDE ARRIBA.\n(LOS DOMINGOS, DE A UNO)", Vector2(3.6, 0.7), -12.6, 1.6, RegionKit.face(-12.6, 1.6, -18, 3), "roble", 0.0026)
	farol(4.6, 13.6)
	inscripcion("nota_aserrin", 3.6, -12.8, "Tiza en el cepillo", "Una bolsa por barra. Dos si va lejos. Tres si el que la espera es chico.")
	manada("hp_arminos_a", ["armino_aserrin"], 4, -14.4, -9.4, 2.4)
	manada("hp_pangolines_a", ["pangolin_rallador"], 2, 13.6, 10.6, 2.2)
	manada("hp_sorbeteras_a", ["sorbetera_loca"], 2, 12.6, -13.4, 2.0)
	recurso("madera", 8.8, 13.8)
	recurso("madera", -7.4, 15.6)
	recurso("madera", 16.4, -3.0)
	cofre(premio(2), -5.4, -13.0, 0.5)
	plantas(["pino_nevado_a", "tocon"], 12, 16.0, 19.0, 0.8, 1.3)
	zona_mision("hp_aserrin", "El Monte de Aserrín", 19.5)

func hp_postres() -> void:
	giro = 0.5
	# La Mesa Helada: el postre de despedida para mil doscientos chicos. Lo sirvieron hace diecinueve años, esperaron, y se heló servido.
	for q: Vector2 in [Vector2(-8, 4), Vector2(0, 0), Vector2(8, -4)]:
		_sin_pasto(q.x, q.y, 7.0)
	# La mesa va en tres tramos quebrados, siguiendo la loma.
	var tramos := [Vector3(-9.6, 5.2, 0.55), Vector3(0.0, 0.6, 0.35), Vector3(9.6, -3.4, 0.5)]
	for k in 3:
		var t: Vector3 = tramos[k]
		var mesa := Node3D.new()
		mesa.add_child(_caja_hp(Vector3(8.6, 0.12, 1.7), "roble", Vector3(0, 0.84, 0)), true)
		mesa.add_child(_caja_hp(Vector3(8.7, 0.04, 1.1), "pano", Vector3(0, 0.95, 0)), true)
		for s: float in [-1.0, 1.0]:
			mesa.add_child(_caja_hp(Vector3(8.7, 0.34, 0.03), "cuadrille", Vector3(0, 0.6, s * 0.87)), true)
			for x_: float in [-3.6, 0.0, 3.6]:
				mesa.add_child(_caja_hp(Vector3(0.18, 1.6, 0.18), "cedro", Vector3(x_, -0.75, s * 0.6)), true)
		for i in 9:
			var x_ := -3.8 + i * 0.95
			match (i * 2 + k) % 5:
				0: # budín
					mesa.add_child(_tubo_hp(0.34, 0.24, 0.36, "budin", Vector3(x_, 1.0, 0.1)), true)
					mesa.add_child(_tubo_hp(0.26, 0.24, 0.06, "caramelo", Vector3(x_, 1.35, 0.1)), true)
				1: # copa de tres bochas
					mesa.add_child(_tubo_hp(0.14, 0.03, 0.2, "estano", Vector3(x_, 0.98, -0.2)), true)
					mesa.add_child(_tubo_hp(0.05, 0.2, 0.2, "estano", Vector3(x_, 1.16, -0.2)), true)
					for j in 3:
						mesa.add_child(_pintar_hp(kit.boulder(Vector3(0.24, 0.24, 0.24), "cera", j, Vector3(x_ + cos(j * 2.1) * 0.1, 1.42, -0.2 + sin(j * 2.1) * 0.1)), ["frutilla", "crema", "chocolate"][j]), true)
				2: # tubo_mayor de barquillos
					for j in 4:
						mesa.add_child(_tubo_hp(0.02 + 0.02 * j, 0.14, 0.34, "barquillo", Vector3(x_, 0.98 + j * 0.16, 0.2)), true)
				3: # jarra de jarabe, congelada mientras servía
					mesa.add_child(_tubo_hp(0.16, 0.12, 0.44, "vidrio", Vector3(x_, 0.98, -0.1)), true)
					mesa.add_child(_tubo_hp(0.13, 0.11, 0.3, "jarabe", Vector3(x_, 1.0, -0.1)), true)
					_palo_hp(mesa, Vector3(x_, 1.4, -0.1), Vector3(x_ + 0.34, 1.0, -0.1), 0.05, "jarabe")
				4: # platitos apilados
					for j in 6:
						mesa.add_child(_tubo_hp(0.1, 0.2, 0.05, "enlozado", Vector3(x_, 0.98 + j * 0.05, 0.0)), true)
		mesa.add_child(kit.solid(Vector3(8.6, 1.0, 1.7)), true)
		_armazon_ao(mesa, t.x, t.y, t.z)
		for i in 6: # banquitos bajos: los hicieron a medida
			var p_ := _dentro_ao(t.x, t.y, t.z, -3.6 + i * 1.44, 1.7 if i % 2 else -1.7)
			_armazon_ao(_tubo_hp(0.22, 0.26, 0.66, "rojo" if (i + k) % 3 else "azul"), p_.x, p_.y, 0.0, -0.3)
	# La torta: cinco pisos, cristalizada, con una vela por verano que esperaron.
	var torta := Node3D.new()
	torta.add_child(kit.block(Vector3(3.4, 0.9, 3.4), "piedra_rustica", Vector3(0, -0.6, 0)), true)
	for i in 5:
		var r := 1.5 - 0.26 * i
		torta.add_child(_tubo_hp(r, r * 0.97, 0.56, "crema" if i % 2 else "frutilla", Vector3(0, 0.3 + i * 0.56, 0)), true)
		torta.add_child(_tubo_hp(r + 0.05, r + 0.05, 0.09, "blanco", Vector3(0, 0.78 + i * 0.56, 0)), true)
		for j in 6:
			var a := TAU * j / 6.0 + i * 0.4
			torta.add_child(_pintar_hp(kit.boulder(Vector3(0.18, 0.18, 0.18), "cera", j, Vector3(cos(a) * r, 0.62 + i * 0.56, sin(a) * r)), "guinda"), true)
	for j in 7:
		var a := TAU * j / 7.0
		torta.add_child(_tubo_hp(0.03, 0.03, 0.36, "limon" if j % 2 else "pano_cel", Vector3(cos(a) * 0.28, 3.08, sin(a) * 0.28)), true)
	torta.add_child(kit.solid(Vector3(2.4, 2.6, 2.4), Vector3(0, 0.3, 0)), true)
	_armazon_ao(torta, 2.6, 10.4, 0.3)
	# La cocina de campaña: marmitas y moldes.
	for q: Array in [[-3.4, -9.6, 0.9], [-6.0, -8.2, 0.7]]:
		var marmita := Node3D.new()
		marmita.add_child(_tubo_hp(0.7, 0.9, 0.9, "estano", Vector3(0, 0.2, 0)), true)
		marmita.add_child(_tubo_hp(0.82, 0.82, 0.06, "crema", Vector3(0, 1.02, 0)), true)
		for j in 3:
			_palo_hp(marmita, Vector3(cos(j * 2.1) * 0.7, -0.3, sin(j * 2.1) * 0.7), Vector3(cos(j * 2.1) * 0.6, 0.4, sin(j * 2.1) * 0.6), 0.12, "hierro")
		_palo_hp(marmita, Vector3(0.2, 0.6, 0), Vector3(0.9, 1.9, 0.2), 0.09, "cedro")
		marmita.add_child(kit.solid(Vector3(1.6, 1.1, 1.6)), true)
		marmita.scale = Vector3.ONE * (q[2] + 0.2)
		_armazon_ao(marmita, q[0], q[1], q[2])
	var i_m := 0
	for q: Array in [[-7.6, -11.2, "estrella", "Molde de estrella. En el fondo, raspado con uña: «el de Ofelia, sin pasas»."], [6.6, 4.4, "pez", "Molde de pez. Todavía huele a limón, diecinueve años después."], [-14.6, 0.6, "luna", "Molde de luna. Alguien lo guardó con el postre adentro. Está perfecto."]]:
		i_m += 1
		marca("molde_postre_%d" % i_m, "molde_postre", "obra", "Rescatar el molde de " + q[2], q[0], q[1], q[3])
		var mo := Node3D.new()
		mo.add_child(_caja_hp(Vector3(1.0, 0.7, 0.8), "duela", Vector3(0, -0.2, 0)), true)
		mo.add_child(_tubo_hp(0.26, 0.38, 0.26, "laton", Vector3(0, 0.5, 0)), true)
		mo.add_child(kit.solid(Vector3(1.0, 0.7, 0.8)), true)
		_armazon_ao(mo, q[0], q[1] + 0.9, 0.3 * i_m)
	# Guirnaldas de papel, tiesas de escarcha.
	var postes := [Vector2(-14.0, 9.6), Vector2(-4.6, 6.2), Vector2(4.6, 2.6), Vector2(14.0, 1.0)]
	for k in 4:
		var poste := _tubo_hp(0.12, 0.09, 4.2, "cedro")
		_armazon_ao(poste, postes[k].x, postes[k].y, 0.0, -0.6)
	var guirnalda := Node3D.new()
	for k in 3:
		var a: Vector2 = postes[k]
		var b: Vector2 = postes[k + 1]
		for i in 10:
			var q0 := a.lerp(b, i / 10.0)
			var q1 := a.lerp(b, (i + 1) / 10.0)
			var y0 := lerpf(_cota(a.x, a.y), _cota(b.x, b.y), i / 10.0) - _cota(0, 0) + 3.5 - 0.8 * sin(PI * i / 10.0)
			var y1 := lerpf(_cota(a.x, a.y), _cota(b.x, b.y), (i + 1) / 10.0) - _cota(0, 0) + 3.5 - 0.8 * sin(PI * (i + 1) / 10.0)
			_palo_hp(guirnalda, Vector3(q0.x, y0, q0.y), Vector3(q1.x, y1, q1.y), 0.025, "soga")
			guirnalda.add_child(_caja_hp(Vector3(0.3, 0.34, 0.03), ["rojo", "limon", "azul", "frutilla", "verde"][(i + k) % 5], Vector3(q0.x, y0 - 0.34, q0.y)), true)
	_armazon_ao(guirnalda, 0, 0)
	inscripcion("menu", -1.2, 3.8, "Menú de la fiesta", "Budín, helado, budín otra vez. Que nadie se quede sin repetir. Invitados: 1.200. Sillas: 1.200. Confirmaron: (en blanco)")
	farol(8.4, 7.6)
	manada("hp_glotones_m", ["gloton_granizado"], 4, -6.6, 14.0, 2.4)
	manada("hp_budines_m", ["budin_temblon"], 3, 9.4, -11.6, 2.4)
	recurso("hierba", 15.4, 7.6)
	recurso("esencia", -16.6, -6.0)
	recurso("hierba", 1.4, -15.0)
	cofre(premio(2), 5.4, 11.6, -0.8)
	plantas(["pino_nevado_b", "roca_helada_a", "tocon"], 10, 16.4, 19.0, 0.8, 1.1)
	zona_mision("hp_postres", "La Mesa Helada", 19.5)

func hp_termometro() -> void:
	giro = 2.7
	# El Termómetro Mayor: se ve desde el bajo. Marcaba la fiebre del lazareto y los hieleros sabían, mirándolo, cuánto cortar.
	_sin_pasto(0, 0, 8.0)
	var tubo_mayor := Node3D.new()
	for k in 3:
		tubo_mayor.add_child(_tubo_hp(4.4 - k * 0.8, 4.2 - k * 0.8, 0.9, "tabla", Vector3(0, -0.9 + k * 0.5, 0)), true)
	tubo_mayor.add_child(kit.solid(Vector3(6.0, 0.6, 6.0), Vector3(0, -0.2, 0)), true)
	tubo_mayor.add_child(_tubo_hp(1.5, 1.7, 0.4, "laton", Vector3(0, 0.9, 0)), true)
	var bulbo := MeshInstance3D.new()
	var bola := SphereMesh.new()
	bola.radius = 1.6
	bola.height = 3.2
	bulbo.mesh = bola
	bulbo.position = Vector3(0, 2.6, 0)
	tubo_mayor.add_child(_pintar_hp(bulbo, "mercurio"), true)
	tubo_mayor.add_child(_tubo_hp(0.62, 0.62, 13.0, "vidrio", Vector3(0, 3.8, 0)), true)
	tubo_mayor.add_child(_tubo_hp(0.36, 0.36, 3.4, "mercurio", Vector3(0, 3.8, 0)), true) # treinta y seis y medio, hace treinta años
	tubo_mayor.add_child(_tubo_hp(0.7, 0.2, 0.8, "laton", Vector3(0, 16.7, 0)), true)
	tubo_mayor.add_child(kit.solid(Vector3(2.8, 8.0, 2.8)), true)
	# La escala, sobre un tablón tan alto como el tubo.
	for s: float in [-1.0, 1.0]:
		tubo_mayor.add_child(_caja_hp(Vector3(0.3, 17.4, 0.3), "cedro", Vector3(s * 1.7, -0.4, 1.0)), true)
	for i in 5:
		tubo_mayor.add_child(_caja_hp(Vector3(3.7, 0.2, 0.24), "cedro", Vector3(0, 3.4 + i * 3.1, 1.0)), true)
	tubo_mayor.add_child(_caja_hp(Vector3(2.9, 12.6, 0.1), "enlozado", Vector3(0, 4.0, 0.84)), true)
	for i in 25:
		tubo_mayor.add_child(_caja_hp(Vector3(0.7 if i % 5 == 0 else 0.4, 0.07, 0.04), "rojo" if i > 12 else "negro", Vector3(-1.05, 4.2 + i * 0.5, 0.77)), true)
		if i % 5 == 0:
			_letra_pr(tubo_mayor, str(35 + int(i / 5.0)), Vector3(1.05, 4.24 + i * 0.5, 0.77), PI, 0.0085, Color("c4342c") if i > 12 else Color("23283a"))
	_letra_pr(tubo_mayor, "FIEBRE", Vector3(0.0, 15.4, 0.77), PI, 0.009, Color("c4342c"))
	for k in 4: # vientos
		var a := TAU * (k + 0.5) / 4.0
		var pie := Vector3(cos(a) * 9.0, _cota(cos(a) * 9.0, sin(a) * 9.0) - _cota(0, 0) - 0.2, sin(a) * 9.0)
		_palo_hp(tubo_mayor, Vector3(cos(a) * 1.6, 14.0, sin(a) * 0.9 + 0.4), pie, 0.06, "alambre")
	_armazon_ao(tubo_mayor, 0, 0)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_armazon_ao(kit.boulder(Vector3(1.5, 1.4, 1.4), "roca_helada", k + 2), cos(a) * 9.0, sin(a) * 9.0, 0.0, 0.1)
	marca("termometro_mayor", "termometro_mayor", "obra", "Leer el Termómetro Mayor", 0.4, -5.0, "Treinta y seis y medio. La aguja del registro dejó una raya recta, sin un salto, en treinta años de papel.")
	# La casilla del guarda: el rollo de papel siguió saliendo solo y tapó el piso.
	var casilla := Node3D.new()
	casilla.add_child(kit.block(Vector3(3.4, 1.0, 3.0), "piedra_rustica", Vector3(0, -0.9, 0)), true)
	for q: Array in [[Vector3(3.4, 2.4, 0.2), Vector3(0, 0.1, 1.4)], [Vector3(0.2, 2.4, 2.8), Vector3(-1.6, 0.1, 0)], [Vector3(0.2, 1.0, 2.8), Vector3(1.6, 0.1, 0)]]:
		casilla.add_child(kit.block(q[0], "madera_viga", q[1]), true)
	for s: float in [-1.0, 1.0]:
		casilla.add_child(_caja_hp(Vector3(0.16, 2.4, 0.16), "cedro", Vector3(s * 1.6, 0.1, -1.4)), true)
	_sesgo_hp(casilla, Vector3(4.2, 0.14, 3.9), "hojalata", Vector3(0, 2.66, 0), Vector3(-0.14, 0, 0))
	_sesgo_hp(casilla, Vector3(4.0, 0.2, 3.6), "nieve", Vector3(0, 2.83, 0), Vector3(-0.14, 0, 0))
	casilla.add_child(_caja_hp(Vector3(1.6, 0.9, 0.6), "roble", Vector3(-0.4, 0.1, 1.0)), true)
	casilla.add_child(_rollo_hp(0.26, 0.6, "papel", Vector3(-0.4, 1.24, 1.0)), true)
	for i in 9: # la tira, plegada una y otra vez, se va por la puerta
		_sesgo_hp(casilla, Vector3(0.5, 0.02, 0.62), "papel", Vector3(-0.4 + 0.1 * sin(i * 1.7), 0.17 + 0.03 * (i % 2), 0.6 - i * 0.4), Vector3(0.12 * (1 - 2 * (i % 2)), 0.1 * sin(i), 0))
	_armazon_ao(casilla, 8.4, -7.4, RegionKit.face(8.4, -7.4, 1, -11))
	inscripcion("registro", 4.8, -9.6, "Registro del guarda, última hoja", "Verano 1, día 80: 36 y medio. Día 81: igual. Se lo grité a Telésforo cuando pasó con el carro. Dijo que él avisaba. Yo me jubilo. ¡Qué alegría más grande!")
	farol(-5.4, -7.0)
	pon("silla", 3.2, -8.0, 1.9)
	_nieve_hp(-9.6, 5.4, 4.0, 1.1, 3.0, 0.7)
	_nieve_hp(5.6, 10.6, 5.0, 1.2, 3.0, -0.4)
	manada("hp_flamencos_m", ["flamenco_termometro"], 3, -10.6, -9.0, 2.2)
	manada("hp_abejorros_m", ["abejorro_granizo"], 4, 11.6, 6.4, 2.2)
	recurso("mineral", -13.6, 4.6)
	recurso("mineral", 4.2, 14.4)
	cofre(premio(2), -5.0, 9.6, 2.6)
	plantas(["roca_helada_a", "roca_helada_c", "pino_nevado_b", "cristal_c"], 12, 12.0, 17.0, 0.8, 1.3)
	zona_mision("hp_termometro", "El Termómetro Mayor", 17.5)

func hp_posta() -> void:
	giro = -0.9
	# La parada de Telésforo: donde el camino se abre en dos. La huella buena va al bajo y tiene treinta años de pasto; la otra va al barranco y brilla.
	for q: Vector2 in [Vector2(0, 0), Vector2(5, -7), Vector2(-6, 6)]:
		_sin_pasto(q.x, q.y, 6.0)
	var i_h := 0
	for camino: Array in [[Vector2(-16, 1), Vector2(-7, 0), Vector2(0, -1), Vector2(7, 3), Vector2(16, 5)], [Vector2(0, -1), Vector2(4, -8), Vector2(5, -17)]]:
		for j in camino.size() - 1:
			var a: Vector2 = camino[j]
			var b: Vector2 = camino[j + 1]
			var n := int(a.distance_to(b) / 0.9)
			var lado := (b - a).normalized().orthogonal() * 0.75
			for i in n:
				var q := a.lerp(b, (i + 0.5) / n)
				for s: float in [-1.0, 1.0]:
					var p_ := q + lado * s
					var vieja: bool = camino.size() == 3
					_armazon_ao(_caja_hp(Vector3(0.34, 0.2, 1.0), "tabla" if vieja else "hielo_vivo"), p_.x, p_.y, atan2(b.x - a.x, b.y - a.y), -0.17 if vieja else -0.15)
	for q: Array in [[-10.6, 0.4, "Dos surcos hondos. Treinta viajes cargados, y los treinta pasaron por acá."], [2.8, 1.4, "Acá el carro dobla. El camino del bajo sigue derecho y no tiene una sola marca nueva."],
			[7.6, 4.8, "Astillas de hielo, y aserrín tirado a propósito para que no brille."], [13.6, 6.2, "La huella se acerca al borde, para, y vuelve liviana. Siempre vuelve liviana."]]:
		i_h += 1
		marca("huella_carro_%d" % i_h, "huella_carro", "obra", "Seguir la huella", q[0], q[1], q[2])
	# El galpón del carro: largo, bajo, abierto por el costado.
	var galpon := Node3D.new()
	galpon.add_child(kit.block(Vector3(8.4, 1.0, 5.0), "piedra_rustica", Vector3(0, -0.9, 0)), true)
	galpon.add_child(kit.block(Vector3(8.0, 2.6, 0.3), "madera_viga", Vector3(0, 0.1, 2.2)), true)
	galpon.add_child(kit.block(Vector3(0.3, 2.6, 4.4), "madera_viga", Vector3(-3.9, 0.1, 0)), true)
	for x_: float in [-1.3, 1.3, 3.9]:
		galpon.add_child(_tubo_hp(0.16, 0.14, 3.4, "cedro", Vector3(x_, 0, -2.2)), true)
		galpon.add_child(kit.solid(Vector3(0.3, 3.0, 0.3), Vector3(x_, 0, -2.2)), true)
	_sesgo_hp(galpon, Vector3(9.4, 0.16, 6.2), "tabla", Vector3(0, 3.16, 0), Vector3(-0.14, 0, 0))
	_sesgo_hp(galpon, Vector3(9.2, 0.28, 5.9), "nieve", Vector3(0, 3.38, 0), Vector3(-0.14, 0, 0))
	# El carro nuevo, cargado, con la lona puesta.
	for s: float in [-1.0, 1.0]:
		for x_: float in [-1.0, 1.0]:
			galpon.add_child(_pintar_hp(_aro_pu(0.55, 0.07, "oro", Vector3(x_, 0.7, s * 0.85), Vector3(PI * 0.5, 0, 0)), "roble"), true)
			for k in 3:
				_sesgo_hp(galpon, Vector3(0.05, 1.0, 0.05), "roble", Vector3(x_, 0.7, s * 0.85), Vector3(0, 0, k * PI / 3.0))
	galpon.add_child(_caja_hp(Vector3(3.6, 0.14, 1.5), "rojo", Vector3(0, 0.78, 0)), true)
	for i in 6:
		_barra_hp(galpon, Vector3(-1.1 + (i % 3) * 1.12, 0.92 + 0.42 * int(i / 3.0), 0.0), 0.0, Vector3(1.08, 0.4, 1.2))
	_sesgo_hp(galpon, Vector3(2.4, 0.08, 1.6), "pano_azul", Vector3(-0.8, 1.82, 0), Vector3(0, 0, 0.05))
	_palo_hp(galpon, Vector3(1.8, 0.8, 0), Vector3(3.5, 0.16, 0), 0.12, "cedro")
	galpon.add_child(kit.solid(Vector3(3.8, 1.8, 1.8), Vector3(0, 0.1, 0)), true)
	_armazon_ao(galpon, -6.6, 7.4, RegionKit.face(-6.6, 7.4, -4, -1))
	# La cocina de Telésforo al aire libre: una mesa, dos tazas; una siempre limpia.
	pon("mesa", -1.6, -6.4, 0.4)
	pon("silla", -2.8, -7.2, 1.2)
	pon("silla", -0.4, -5.6, -2.0)
	pon("brasero", 1.0, -8.0, 0.0)
	pon("lena", -9.6, -4.0, 1.1)
	pon("heno", -11.4, 9.0, 0.3)
	var postes := Node3D.new() # la señal de los dos caminos
	postes.add_child(_tubo_hp(0.14, 0.11, 3.6, "cedro", Vector3(0, -0.6, 0)), true)
	postes.add_child(_caja_hp(Vector3(1.7, 0.34, 0.08), "roble", Vector3(0.6, 2.3, -0.12)), true)
	postes.add_child(_caja_hp(Vector3(1.7, 0.34, 0.08), "tabla_pintada", Vector3(-0.6, 1.8, -0.12)), true)
	_letra_pr(postes, "LAZARETO", Vector3(0.6, 2.47, -0.17), PI, 0.0034, Color("8c867a"))
	_letra_pr(postes, "NO HAY PASO", Vector3(-0.6, 1.97, -0.17), PI, 0.0032, Color("23283a"))
	postes.add_child(kit.solid(Vector3(0.4, 3.0, 0.4)), true)
	_armazon_ao(postes, 3.4, -2.6, RegionKit.face(3.4, -2.6, -4, -2))
	farol(-3.6, 1.6)
	inscripcion("almanaque", -2.6, 4.0, "Almanaque del carrero", "Cada viaje, una cruz. Al lado de cada cruz, una palabra: «mañana». Al lado de la última: «mañana, en serio».")
	for q: Array in [["parada_telesforo1", -3.6, 2.8, -6.6, 7.4], ["parada_telesforo2", -2.0, -5.0, -1.6, -6.4], ["parada_telesforo3", -0.6, -2.2, 3.4, -2.6], ["parada_telesforo4", -8.2, -2.6, -9.6, -4.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("telesforo", -3.0, -2.6)
	manada("hp_barquillos_o", ["barquillo_zancudo"], 3, 14.8, -7.6, 2.0)
	manada("hp_pinguinos_o", ["pinguino_sifon"], 2, 7.6, 14.6, 2.0)
	recurso("hierba", 8.6, -13.0)
	recurso("madera", -13.4, -9.4)
	cofre(premio(2), -10.6, 5.0, 1.8)
	plantas(["pino_nevado_a", "pino_nevado_b", "roca_helada_a"], 12, 13.0, 17.4, 0.8, 1.2)
	zona_mision("hp_posta", "La Parada del Carrero", 17.5)

func hp_barranco() -> void:
	giro = 1.1
	# El Barranco de los Cajones: casi tres mil barras tiradas en el mismo lugar. El frío hizo pared, la pared hizo cueva, y la cueva se puso de pie.
	for q: Vector2 in [Vector2(0, 0), Vector2(0, -9), Vector2(0, 9)]:
		_sin_pasto(q.x, q.y, 8.0)
	# Dos paredes de barras viejas, soldadas, que se van cerrando hacia el fondo.
	for s: float in [-1.0, 1.0]:
		for i in 7:
			var q := Vector2(s * (9.4 - i * 0.55), -13.0 + i * 4.0)
			var pared := Node3D.new()
			var capas := 4 + (i * 2 + int(s + 1.0)) % 4
			for k in capas:
				var w := 3.4 - 0.18 * k
				pared.add_child(kit.box(Vector3(w, 0.72, 4.3 - 0.3 * (k % 2)), "hielo", Vector3(s * 0.12 * k, -0.9 + k * 0.7, 0.2 * (k % 3 - 1))), true)
				if k % 2 == 1:
					pared.add_child(_caja_hp(Vector3(w * 0.96, 0.08, 4.0), "aserrin_osc", Vector3(s * 0.12 * k, -0.94 + k * 0.7, 0)), true)
				if (k + i) % 3 == 0: # los cajones asoman
					_sesgo_hp(pared, Vector3(1.2, 0.6, 0.7), "duela", Vector3(-s * (w * 0.5 - 0.2), -0.5 + k * 0.7, 0.8), Vector3(0.2, 0.3 * s, 0.24))
			pared.add_child(_pintar_hp(kit.boulder(Vector3(3.6, 1.2, 4.6), "nieve", i, Vector3(s * 0.12 * capas, -0.9 + capas * 0.7, 0)), "nieve"), true)
			pared.add_child(kit.solid(Vector3(3.4, capas * 0.7 - 0.2, 4.4), Vector3(0, -0.4, 0)), true)
			_armazon_ao(pared, q.x, q.y, s * 0.13)
	# El fondo: la boca del montón, con todo lo que se fue tragando.
	var fondo := Node3D.new()
	for q: Array in [[-3.2, 2.4, 5.0, 0.12], [3.0, 2.2, 5.6, -0.16], [0.0, 6.4, 1.8, 0.0]]:
		if q[1] < 5.0:
			_sesgo_pm(fondo, Vector3(3.2, q[2] + 1.4, 3.0), "hielo", Vector3(q[0], q[2] * 0.5 - 0.6, 1.0), Vector3(0, 0, q[3]), true)
		else:
			_sesgo_pm(fondo, Vector3(9.6, q[2], 3.4), "hielo", Vector3(0, 5.6, 1.0), Vector3(0, 0, 0.06))
	fondo.add_child(_caja_hp(Vector3(5.0, 5.4, 0.3), "azul", Vector3(0, -0.6, 2.3)), true)
	for i in 9: # carámbanos
		var c := _tubo_hp(0.03, 0.18, 0.8 + 0.3 * (i * 5 % 4), "hielo_vivo", Vector3(-3.2 + i * 0.8, 4.0 - 0.3 * (i * 5 % 4), -0.4))
		fondo.add_child(c, true)
	fondo.add_child(_pintar_hp(kit.boulder(Vector3(11.0, 2.6, 5.0), "nieve", 3, Vector3(0, 6.6, 1.4)), "nieve"), true)
	fondo.add_child(kit.solid(Vector3(5.0, 5.0, 0.6), Vector3(0, -0.5, 2.2)), true)
	_armazon_ao(fondo, 0, 16.4)
	# El primer carro: se partió hace veinte años en el borde y Telésforo lo dejó ahí. La carta está abajo del asiento.
	var carro := Node3D.new()
	carro.rotation.z = 0.0
	_sesgo_hp(carro, Vector3(3.4, 0.16, 1.6), "goma_osc", Vector3(0, 0.62, 0), Vector3(0.1, 0, 0.18), true)
	for q: Array in [[-1.2, 0.85, 0.5], [-1.2, -0.85, 0.42]]:
		carro.add_child(_pintar_hp(_aro_pu(0.55, 0.07, "oro", Vector3(q[0], q[2], q[1]), Vector3(PI * 0.5, 0, 0)), "roble"), true)
	carro.add_child(_pintar_hp(_aro_pu(0.55, 0.07, "oro", Vector3(2.4, -0.06, 1.2), Vector3(0.06, 0, 0.05)), "roble"), true)
	_sesgo_hp(carro, Vector3(0.6, 0.12, 1.4), "cuero", Vector3(1.3, 1.24, 0), Vector3(0, 0, 0.18))
	_sesgo_hp(carro, Vector3(0.1, 0.6, 1.4), "duela", Vector3(1.0, 1.0, 0), Vector3(0, 0, 0.18))
	for s: float in [-1.0, 1.0]:
		_palo_hp(carro, Vector3(1.6, 0.8, s * 0.5), Vector3(3.6, -0.1, s * 0.7), 0.1, "cedro")
	_armazon_ao(carro, -3.4, -12.4, 0.7)
	marca("carta_lazareto", "carta_lazareto", "obra", "Buscar abajo del asiento", -2.0, -14.0, "Un sobre abierto y cerrado tantas veces que ya no tiene doblez. «A los señores del hielo: no manden más. No queda ni uno con fiebre. Gracias a ustedes. Hna. Amparo.» Tiene treinta años.")
	# El tablón por donde se vuelca, gastado como un tobogán.
	var rampa := Node3D.new()
	for s: float in [-1.0, 1.0]:
		rampa.add_child(_caja_hp(Vector3(0.2, 2.3, 0.2), "cedro", Vector3(s * 0.9, -0.6, -1.5)), true)
		rampa.add_child(_caja_hp(Vector3(0.2, 1.3, 0.2), "cedro", Vector3(s * 0.9, -0.6, 0.6)), true)
	_sesgo_hp(rampa, Vector3(2.2, 0.14, 4.6), "corte", Vector3(0, 1.0, 0), Vector3(0.42, 0, 0), true)
	_armazon_ao(rampa, 3.4, -14.6)
	for q: Array in [[2.2, -10.2, 0.3], [4.0, -9.4, 1.3], [-0.6, -6.6, 0.8], [1.4, 4.4, 2.2], [-2.6, 7.0, 0.1]]:
		var suelta := Node3D.new()
		_barra_hp(suelta, Vector3(0, -0.08, 0), 0.0, Vector3(1.3, 0.46, 0.46))
		_armazon_ao(suelta, q[0], q[1], q[2])
	farol(6.0, -17.6)
	brillo(0, 13.4, 2.4, 2.2, 13.0, Color("7cc8ff"))
	inscripcion("cruz_carrero", 6.0, -15.4, "Raspado en el tablón", "Verano 2: perdón. Verano 3: perdón. Verano 4: el año que viene les digo. Verano 9: Ildefonsa cantaba mientras cargábamos.")
	manada("hp_mamuts_b", ["mamut_nevera"], 2, 0.0, 9.6, 2.6)
	manada("hp_carros_b", ["carro_hielero"], 3, 0.4, -2.0, 2.6)
	manada("hp_osos_b", ["oso_escarchero"], 2, 14.6, -9.6, 2.2)
	recurso("esencia", -14.0, -8.4)
	recurso("mineral", 15.2, 3.4)
	recurso("esencia", 13.0, 12.0)
	cofre(premio(1), 0.0, 17.4, 0.0)
	plantas(["roca_helada_a", "roca_helada_c", "cristal_a"], 12, 15.0, 21.0, 0.8, 1.4)
	zona_mision("hp_barranco", "El Barranco de los Cajones", 21.0)

# La Corona de Escoria. Un solo origen para que los descansos y las rampas
# compartan cota incluso si cambia el relieve que rodea la plaza.
func _tramo_ce(patio: Node3D, inicio: Vector3, rumbo: float) -> void:
	var tramo := Node3D.new()
	var pendiente := atan2(8.0,32.0)
	var largo := Vector2(32,8).length()
	var puente := Node3D.new()
	puente.rotation.x = pendiente
	puente.add_child(kit.block(Vector3(6,0.6,largo),"piedra_rustica",Vector3(0,-0.6,-largo/2)),true)
	for lado in [-1,1]:
		puente.add_child(kit.block(Vector3(0.38,1.1,largo),"hierro",Vector3(lado*2.81,0,-largo/2)),true)
		for i in range(1,8):
			puente.add_child(kit.box(Vector3(0.54,0.26,0.64),"ladrillo_oscuro",Vector3(lado*2.81,1.1,-largo*i/8)),true)
	tramo.add_child(puente,true)
	for i in range(1,4):
		var h := inicio.y+2*i
		tramo.add_child(kit.block(Vector3(4.6,h+0.37,2.6),"ladrillo_oscuro",Vector3(0,-inicio.y-1,-8*i)),true)
	tramo.position = inicio
	tramo.rotation.y = rumbo
	patio.add_child(tramo,true)

func _ciudadela_ce() -> void:
	var patio := Node3D.new()
	# Tres tramos de ocho metros. El cuarto lado queda abierto a las cuadrillas.
	_tramo_ce(patio,Vector3(20,0,7),0)
	_tramo_ce(patio,Vector3(16,8,-29),PI/2)
	_tramo_ce(patio,Vector3(-20,16,-25),PI)
	for pos: Vector3 in [Vector3(20,8,-29),Vector3(-20,16,-29),Vector3(-20,24,11)]:
		var pie := Vector3(pos.x,-1,pos.z)
		patio.add_child(kit.block(Vector3(8,pos.y+1,8),"ladrillo_oscuro",pie),true)
		for i in range(2,int(pos.y),4):
			patio.add_child(kit.box(Vector3(8.3,0.38,8.3),"hierro",pie+Vector3.UP*i),true)
		for lado in [-1,1]:
			var torre := Vector3(pos.x+lado*3.4,pos.y,pos.z+3.4)
			patio.add_child(kit.block(Vector3(1,4,1),"hierro",torre),true)
			patio.add_child(kit.cylinder(0.86,0.04,3,"ladrillo_oscuro",torre+Vector3.UP*4,8),true)
	# Campanario sobre el último descanso.
	for lado in [-1,1]:
		patio.add_child(kit.block(Vector3(0.8,6,0.8),"hierro",Vector3(-20+lado*2,24,12)),true)
	patio.add_child(kit.block(Vector3(5,0.7,1),"madera_viga",Vector3(-20,30,12)),true)
	patio.add_child(kit.cylinder(1.7,0.68,2.7,"hierro",Vector3(-20,27.3,12),16),true)
	patio.add_child(kit.cylinder(0.21,0.21,1,"hierro",Vector3(-20,26.3,12),8),true)
	# Borde escalonado del cráter de fundición y contrafuertes radiales.
	for i in 24:
		var a := i*TAU/24
		var costilla := Node3D.new()
		costilla.rotation.y = a
		costilla.position = Vector3(0,0,-9)
		var h := 3.0+sin(a*3)+float(i%3)
		costilla.add_child(kit.block(Vector3(3.4,h,3),"piedra_rustica",Vector3(0,-0.4,12)),true)
		costilla.add_child(kit.box(Vector3(3.5,0.3,3.1),"hierro",Vector3(0,h-0.4,12)),true)
		if i%3 == 0:
			costilla.add_child(kit.block(Vector3(1.5,8,2),"ladrillo_oscuro",Vector3(0,0,14)),true)
			costilla.add_child(kit.cylinder(1.3,0.08,4,"hierro",Vector3(0,8,14),8),true)
		patio.add_child(costilla,true)
	kit.add(root,patio,x,z,0,0,"Corona")
	pozo_lava(0,-9,3.4)
	marca("ce_alto","ce_alto","herramientas","Tocá la campana alta",-20,10,"Veintisiete golpes suben desde la mina.",24)
	inscripcion("ascenso",17,10,"Relevo de la guardia","Subí por la rampa oriental. La campana está a tres descansos.")

func _cabrestante_ce(dx: float, dz: float, ancho: float, alto: float) -> void:
	var n := Node3D.new()
	for lado in [-1,1]:
		n.add_child(kit.block(Vector3(0.65,alto,0.75),"hierro",Vector3(ancho*lado,0,0)),true)
	n.add_child(kit.block(Vector3(2*ancho+1,0.55,0.8),"madera_viga",Vector3.UP*alto),true)
	for lado in [-1,1]:
		var px: float = lado*ancho*0.52
		n.add_child(kit.cylinder(0.065,0.065,alto*0.54,"hierro",Vector3(px,alto*0.46,0)),true)
		n.add_child(kit.cylinder(0.55,0.3,1,"ladrillo_oscuro",Vector3(px,alto*0.46-1,0)),true)
	var p := _en(dx,dz)
	kit.add(root,n,p.x,p.y,-giro,0,"Contrapesos")

func _tiro_ce(dx: float, dz: float, alto: float) -> void:
	var n := Node3D.new()
	n.add_child(kit.cylinder(2.1,1.2,alto,"ladrillo_oscuro",Vector3.ZERO,12),true)
	n.add_child(kit.solid(Vector3(3,alto,3)),true)
	for cota in [0.0,0.4,0.8,1.0]:
		var r: float = 2.3-cota*0.9
		n.add_child(kit.cylinder(r,r,0.36,"hierro",Vector3.UP*alto*cota,12),true)
	var p := _en(dx,dz)
	kit.add(root,n,p.x,p.y,-giro,0,"Respiradero")
	brillo(dx,dz,alto+0.5,2,6,Color("ff792a"))

func ce_sonda() -> void:
	giro = 0.14
	_cabrestante_ce(0,-4,3,4)
	yunque_enorme(0,-4,0,0.7)
	for i in 5:
		pon("cristal_b",-8,-6+i*2,0,0.5+i*0.21)
	inscripcion("letrero", 3, 2, "Sismógrafo de Hueso", "Dos golpes son roca. Tres, un pedido de auxilio.")
	manada("ce_grillo_sonda", ["grillo_sonda"], 2, -7, 6, 3.5)
	manada("ce_mantis_caldera", ["mantis_caldera"], 3, 7, 7, 3.5)
	manada("ce_perro_pumita", ["perro_pumita"], 2, 11, 1, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("accion_ce_temblor", "accion_ce_temblor", "herramientas", "Calcá la línea de hueso", 0, -2, "La pirita deja tres rayas y una pausa.")
	zona_mision("ce_sonda", "Sismógrafo de Hueso", 17)

func ce_valvula() -> void:
	giro = -0.79
	_tiro_ce(-4,-5,7)
	_tiro_ce(4,-5,7)
	canal(0,-5,PI/2,8,1.2,true)
	_cabrestante_ce(0,-5,2,5)
	inscripcion("letrero", 3, 2, "Válvula del Carnero", "La llave se guarda en casa del fogonero.")
	manada("ce_carnero_tapon", ["carnero_tapon"], 3, -9, 6, 3.5)
	manada("ce_molino_azufre", ["molino_azufre"], 2, 6, 8, 3.5)
	manada("ce_caracol_toba", ["caracol_toba"], 2, 11, -1, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("accion_ce_presion", "accion_ce_presion", "herramientas", "Abrí la válvula de alivio", 0, -2, "Una bocanada de aire helado sacude las aspas.")
	zona_mision("ce_valvula", "Válvula del Carnero", 17)

func ce_puerta() -> void:
	giro = 0.45
	_cabrestante_ce(0,-6,4,8)
	for lado in [-1,1]:
		_tiro_ce(lado*6,-6,11)
		_tiro_ce(lado*10,-6,7)
	inscripcion("letrero", 3, 2, "Puerta de los Fieles", "El regente prohíbe todo relevo hasta que calle la sirena.")
	manada("ce_alabardero_rojo", ["alabardero_rojo"], 2, -8, 6, 3.5)
	manada("ce_regente_colada", ["regente_colada", "alabardero_rojo"], 2, 0, 10, 3.5)
	manada("ce_mascara_escoria", ["mascara_escoria"], 2, 8, 6, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("accion_ce_salida", "accion_ce_salida", "herramientas", "Levantá el rastrillo", 0, -2, "Las bisagras ceden. Del otro lado hay huellas pequeñas.")
	zona_mision("ce_puerta", "Puerta de los Fieles", 17)

func ce_puente() -> void:
	giro = -0.2
	for zeta in [-5,4]:
		_cabrestante_ce(-5,zeta,2.7,6)
	canal(-5,0,0,11,0.45)
	yunque_enorme(2,-5,PI/3)
	inscripcion("letrero", 3, 2, "Puente de las Cargas", "No subir dos hombres en la misma jaula.")
	manada("ce_hormiga_clavo", ["hormiga_clavo"], 4, -10, 2, 3.5)
	manada("ce_grua_febril", ["grua_febril"], 2, 6, 6, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("accion_ce_carga", "accion_ce_carga", "herramientas", "Soltá el contrapeso", 0, -2, "Una chapa con dos nombres cae al suelo.")
	zona_mision("ce_puente", "Puente de las Cargas", 17)

func ce_corona() -> void:
	giro = 0.0
	_ciudadela_ce()
	for lado in [-1,1]:
		_cabrestante_ce(lado*9,17,3,4)
		yunque_enorme(lado*9,15,0,0.72)
	_tiro_ce(0,23,7)
	inscripcion("letrero", 3, 10, "La Corona de Escoria", "Entrada por el este. Prohibido tocar la campana salvo en caso de rescate.")
	_punto("ce_violeta1", -5, 10)
	_punto("ce_violeta2", -5, 14)
	_vecino("violeta", -5, 10)
	_punto("ce_isaac1", 8, 13)
	_punto("ce_isaac2", 13, 14)
	_vecino("isaac", 8, 13)
	_punto("ce_ada1", 14, 9)
	_punto("ce_ada2", 6, 8)
	_vecino("ada", 14, 9)
	_punto("ce_silvio1", -9, 13)
	_punto("ce_silvio2", -13, 14)
	_vecino("silvio", -9, 13)
	_punto("ce_iris1", 0, 16)
	_punto("ce_iris2", 4, 19)
	_vecino("iris", 0, 16)
	zona_mision("ce_corona", "La Corona de Escoria", 36)

func ce_senales() -> void:
	giro = 1.2
	_cabrestante_ce(0,-5,5,6)
	for i in 3:
		crisol(-7+i*6,-8,i!=1)
	inscripcion("letrero", 3, 2, "Patio de Señales", "Si el humo baja, los de abajo respiran.")
	manada("ce_cobra_humo", ["cobra_humo"], 3, -7, 6, 3.5)
	manada("ce_cometa_carbon", ["cometa_carbon"], 2, 9, 2, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("accion_ce_vuelo", "accion_ce_vuelo", "herramientas", "Recogé la cometa de señales", 0, -2, "La cola tiene una constelación bordada.")
	zona_mision("ce_senales", "Patio de Señales", 17)

func ce_mina() -> void:
	giro = -1.05
	for i in 4:
		pon("cristal_b",i*2-4,-5-i*0.6,0,1.8-i*0.2)
	_cabrestante_ce(-6,0,2.5,4)
	inscripcion("letrero", 3, 2, "Mina de Oro Falso", "El oro de esta veta sólo sirve para escribir.")
	manada("ce_cabra_pirita", ["cabra_pirita"], 3, -6, 7, 3.5)
	manada("ce_erizo_bomba", ["erizo_bomba"], 2, 7, 3, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("ce_pirita", "ce_pirita", "herramientas", "Raspá la veta", 0, -3, "Brillan las escamas.")
	zona_mision("ce_mina", "Mina de Oro Falso", 17)

func ce_chimenea() -> void:
	giro = 0.7
	_tiro_ce(0,-7,14)
	for i in [-1,1]:
		canal(i*4,-6,PI/2,5,1.2,true)
	inscripcion("letrero", 3, 2, "Chimenea de Guardia", "Quien sienta tres golpes repetirá la señal.")
	manada("ce_buitre_yesca", ["buitre_yesca"], 4, -5, 6, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("ce_pulso", "ce_pulso", "herramientas", "Apoyá la vara", 0, -4, "Tres golpes y el mismo silencio.")
	zona_mision("ce_chimenea", "Chimenea de Guardia", 17)

func ce_fosa() -> void:
	giro = -0.4
	for i in 4:
		yunque_enorme(i*3-5,-6,PI/2,0.45)
	_cabrestante_ce(4,2,2,5)
	inscripcion("letrero", 3, 2, "Fosa del Capataz", "Aquí descansa una chapa a la espera de su dueño.")
	manada("ce_pala_huerfana", ["pala_huerfana"], 3, 6, 7, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("ce_chapa", "ce_chapa", "herramientas", "Enterrá la chapa", 0, -4, "La cadena deja de vibrar.")
	zona_mision("ce_fosa", "Fosa del Capataz", 17)

func ce_torre() -> void:
	giro = 1.6
	_tiro_ce(-5,-6,12)
	_cabrestante_ce(0,-5,3,9)
	crisol(5,-6)
	inscripcion("letrero", 3, 2, "Atalaya del Relevo", "La cuerda debe quedar siempre al viento.")
	manada("ce_torre_latido", ["torre_latido"], 2, 6, 5, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("ce_corte", "ce_corte", "herramientas", "Seccioná la cuerda", 1, -4, "Por fin calla la sirena.")
	zona_mision("ce_torre", "Atalaya del Relevo", 17)

func ce_filtro() -> void:
	giro = -0.5
	for i in 5:
		_tiro_ce(i*4-8,-6,4+i%3*2)
	canal(0,-3,PI/2,14,0.8)
	inscripcion("letrero", 3, 2, "Cañaveral de Piedra", "Quitar la ceniza antes del turno noche.")
	manada("ce_junco_basaltico", ["junco_basaltico"], 4, -6, 5, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("ce_aire", "ce_aire", "herramientas", "Limpiá el filtro", 2, -2, "El hollín sale hacia arriba.")
	zona_mision("ce_filtro", "Cañaveral de Piedra", 17)

func ce_pozos() -> void:
	giro = 0.9
	for lado in [-1,1]:
		pozo_lava(6*lado,-6,1.3)
	_cabrestante_ce(0,-5,3,7)
	inscripcion("letrero", 3, 2, "Pozos de Vuelo", "Nunca soltar dos cometas a la vez.")
	manada("ce_raya_termica", ["raya_termica"], 3, 0, 8, 3.5)
	cofre(premio(2), -2, 1)
	brillo(0, -3, 2.5, 2, 8)
	marca("ce_hilo", "ce_hilo", "herramientas", "Soltá la cometa", 0, -3, "El hilo vuelve con un dibujo.")
	zona_mision("ce_pozos", "Pozos de Vuelo", 17)

# --- La Andariega (24–25, 17–18), Desierto de Cristal ---
# Una ciudad que se muda: cada noche, cada vecino saca un ladrillo de atrás y lo pone adelante. Lo que quedó en el camino se cansó de esperar.

func _pintar_an(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = ANDARIEGA._material(color, ANDARIEGA.LUCES, ANDARIEGA.PINTURAS, "andariega_")
	return mi

func _caja_an(size: Vector3, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	var c := _pintar_an(kit.box(size, "madera_tabla", at), color)
	if size.length() < 1.6: # la ciudad tiene cientos de piezas chicas: de lejos no se dibujan
		c.visibility_range_end = 70.0
	return c

## Caja que además frena.
func _bloque_an(obra: Node3D, size: Vector3, color: String, at := Vector3.ZERO) -> void:
	obra.add_child(_caja_an(size, color, at), true)
	obra.add_child(kit.solid(size, at), true)

func _tubo_an(abajo: float, arriba: float, alto: float, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_an(kit.cylinder(abajo, arriba, alto, "madera_tabla", at, 14), color)

## Tubo acostado a lo largo de X. `at` es su centro.
func _rollo_an(r: float, largo: float, color: String, at: Vector3) -> MeshInstance3D:
	var c := _tubo_an(r, r, largo, color, at + Vector3(largo * 0.5, 0, 0))
	c.rotation.z = PI * 0.5
	return c

## Tapa redonda parada: va de `at` hacia +Z.
func _tapa_an(r: float, grueso: float, color: String, at: Vector3) -> MeshInstance3D:
	var c := _tubo_an(r, r, grueso, color, at)
	c.rotation.x = PI * 0.5
	return c

## Pieza pintada y torcida: `at` es su centro.
func _sesgo_an(obra: Node3D, size: Vector3, color: String, at: Vector3, gira: Vector3, choca := false) -> void:
	_sesgo_pm(obra, size, "madera_tabla", at, gira, choca)
	_pintar_an(obra.get_child(-1).get_child(0) as MeshInstance3D, color)

## Palo, soga o cordel entre dos puntos.
func _palo_an(obra: Node3D, a: Vector3, b: Vector3, grueso: float, color: String) -> void:
	_soga_pm(obra, a, b, grueso)
	_pintar_an(obra.get_child(-1) as MeshInstance3D, color)

## Montón de arena, tierra o escombro, enterrado hasta la mitad.
func _monton_an(dx: float, dz: float, w: float, alto: float, d: float, color := "arena", rumbo := 0.0) -> void:
	_armazon_ao(_pintar_an(kit.boulder(Vector3(w, alto * 2.0, d), "paja", int(absf(dx * 7.0 + dz * 3.0))), color), dx, dz, rumbo, -0.05)

## Cartel de tabla con dos patas. El texto mira a -Z.
func _cartel_an(texto: String, size: Vector2, dx: float, dz: float, rumbo: float, color := "madera_azul", pixel := 0.0036) -> void:
	var c := Node3D.new()
	for s: float in [-1.0, 1.0]:
		c.add_child(_caja_an(Vector3(0.12, size.y + 1.7, 0.12), "madera_osc", Vector3(s * (size.x * 0.5 - 0.2), -0.6, 0.08)), true)
	c.add_child(_caja_an(Vector3(size.x, size.y, 0.08), color, Vector3(0, 1.0, 0)), true)
	c.add_child(kit.solid(Vector3(size.x, size.y + 1.0, 0.24)), true)
	_letra_pr(c, texto, Vector3(0, 1.0 + size.y * 0.5, -0.05), PI, pixel, Color("f6f0dc"))
	_armazon_ao(c, dx, dz, rumbo)

## Ladrillos apilados en trabas de a tres, una hilada para cada lado. `falta`: cuántos se llevaron de la última.
func _pila_an(obra: Node3D, at: Vector3, rumbo: float, hiladas: int, falta := 0, color := "ladrillo") -> void:
	var p_ := Node3D.new()
	p_.position = at
	p_.rotation.y = rumbo
	for k in hiladas:
		var f := Node3D.new()
		f.position.y = k * 0.22
		f.rotation.y = PI * 0.5 * (k % 2)
		for i in 3:
			if k == hiladas - 1 and i < falta:
				continue
			f.add_child(_caja_an(Vector3(0.96, 0.21, 0.29), color if (i + k) % 4 else "teja_osc", Vector3(0, 0, (i - 1) * 0.33)), true)
		p_.add_child(f, true)
	p_.add_child(kit.solid(Vector3(1.0, hiladas * 0.22, 1.0)), true)
	obra.add_child(p_, true)

## Carretilla de mudar casas: una rueda grande adelante y dos varas. Mira a -Z.
func _carretilla_an(dx: float, dz: float, rumbo: float, carga := "") -> void:
	var c := Node3D.new()
	c.add_child(_pintar_an(_aro_pu(0.5, 0.09, "oro", Vector3(0, 0.5, -1.0), Vector3(0, 0, PI * 0.5)), "hierro"), true)
	for k in 3:
		_sesgo_an(c, Vector3(0.05, 0.96, 0.07), "madera_osc", Vector3(0, 0.5, -1.0), Vector3(k * PI / 3.0, 0, 0))
	c.add_child(_rollo_an(0.06, 0.62, "hierro", Vector3(0, 0.5, -1.0)), true)
	for s: float in [-1.0, 1.0]:
		_palo_an(c, Vector3(s * 0.28, 0.5, -1.05), Vector3(s * 0.42, 0.78, 1.5), 0.08, "madera_vieja")
		_palo_an(c, Vector3(s * 0.36, 0.62, 0.5), Vector3(s * 0.44, -0.1, 0.62), 0.08, "madera_osc")
	c.add_child(_caja_an(Vector3(0.96, 0.07, 1.4), "madera_vieja", Vector3(0, 0.66, 0.0)), true)
	for q: Array in [[Vector3(0.06, 0.3, 1.4), Vector3(-0.46, 0.7, 0)], [Vector3(0.06, 0.3, 1.4), Vector3(0.46, 0.7, 0)], [Vector3(0.96, 0.4, 0.06), Vector3(0, 0.7, -0.68)]]:
		c.add_child(_caja_an(q[0], "madera_azul", q[1]), true)
	if carga == "ladrillos":
		_pila_an(c, Vector3(0, 0.72, 0.05), 0.0, 3, 1)
	elif carga == "puerta":
		_sesgo_an(c, Vector3(0.84, 1.9, 0.08), "madera_azul", Vector3(0, 1.3, 0.1), Vector3(0.95, 0, 0))
	elif carga == "ventana":
		_sesgo_an(c, Vector3(0.86, 0.9, 0.08), "cal", Vector3(0, 1.1, 0), Vector3(0.4, 0, 0))
		_sesgo_an(c, Vector3(0.66, 0.7, 0.1), "azulejo", Vector3(0, 1.1, 0), Vector3(0.4, 0, 0))
	elif carga == "planta":
		c.add_child(_tubo_an(0.26, 0.36, 0.5, "cano", Vector3(0, 0.72, 0)), true)
		c.add_child(_tubo_an(0.17, 0.14, 1.1, "cactus", Vector3(0, 1.2, 0)), true)
	c.add_child(kit.solid(Vector3(1.0, 1.0, 2.0)), true)
	_armazon_ao(c, dx, dz, rumbo)

## Andamio de cañas de `pisos` pisos contra una pared: el largo va por X.
func _andamio_an(dx: float, dz: float, rumbo: float, largo: float, pisos: int, escalera := true) -> void:
	var a := Node3D.new()
	for i in 3:
		for s: float in [-1.0, 1.0]:
			a.add_child(_tubo_an(0.06, 0.05, pisos * 1.7 + 1.3, "soga", Vector3((i - 1) * largo * 0.48, -0.5, s * 0.55)), true)
	for k in pisos:
		var y_ := (k + 1) * 1.7
		for s: float in [-1.0, 1.0]:
			a.add_child(_rollo_an(0.05, largo + 0.3, "soga", Vector3(0, y_ - 0.06, s * 0.55)), true)
		for s: float in [-0.3, 0.25]:
			a.add_child(_caja_an(Vector3(largo + 0.2 - 0.5 * (k % 2), 0.06, 0.5), "madera_vieja", Vector3(0.2 * (k % 2), y_, s)), true)
	_palo_an(a, Vector3(-largo * 0.48, 0.1, -0.6), Vector3(largo * 0.48, pisos * 1.7, -0.6), 0.06, "soga")
	if escalera:
		for s: float in [-0.22, 0.22]:
			_palo_an(a, Vector3(largo * 0.2 + s, -0.2, -1.4), Vector3(largo * 0.2 + s, 2.1, -0.6), 0.06, "madera_osc")
		for k in 5:
			a.add_child(_caja_an(Vector3(0.44, 0.05, 0.06), "madera_vieja", Vector3(largo * 0.2, 0.22 + k * 0.36, -1.27 + k * 0.13)), true)
	a.add_child(kit.solid(Vector3(largo, 1.9, 1.1)), true)
	_armazon_ao(a, dx, dz, rumbo)

## Lienzo de muralla de `a` a `b`, un tramo por cada alto. Sigue el suelo de a escalones. Cero: ahí ya no queda pared.
func _muralla_an(a: Vector2, b: Vector2, altos: Array, color := "adobe", almenas := true) -> void:
	var n := altos.size()
	var va := b - a
	var largo := va.length() / n
	for i in n:
		var h: float = altos[i]
		if h <= 0.0:
			continue
		var p0 := a.lerp(b, float(i) / n)
		var p1 := a.lerp(b, float(i + 1) / n)
		var c := a.lerp(b, (i + 0.5) / n)
		var pie := minf(minf(_cota(p0.x, p0.y), _cota(p1.x, p1.y)), _cota(c.x, c.y)) - 0.9
		var t := Node3D.new()
		var g := 1.5 if h > 2.0 else 1.1
		_bloque_an(t, Vector3(largo + 0.06, h + 0.9, g), color, Vector3.ZERO)
		t.add_child(_caja_an(Vector3(largo + 0.02, 1.7, g + 0.34), "piedra", Vector3.ZERO), true)
		if h > 2.6: # cada año puso su hilada, y se nota
			t.add_child(_caja_an(Vector3(largo, 0.34, g + 0.07), "ladrillo" if i % 2 else "cal_vieja", Vector3(0, h * 0.5 + 0.4 * (i % 3), 0)), true)
			t.add_child(_caja_an(Vector3(largo, 0.22, g + 0.07), "teja_osc" if i % 2 else "ladrillo", Vector3(0, h * 0.5 + 1.5, 0)), true)
		if h > 4.4 and almenas:
			t.add_child(_caja_an(Vector3(largo + 0.04, 0.2, g + 0.4), "cal_vieja", Vector3(0, h + 0.86, 0)), true)
			for s: float in [-0.27, 0.27]:
				t.add_child(_caja_an(Vector3(largo * 0.3, 0.85, g * 0.5), color, Vector3(s * largo, h + 1.04, 0)), true)
		else: # la última hilada, sin terminar
			for k in 3:
				t.add_child(_caja_an(Vector3(largo * 0.2, 0.24, g * 0.7), "ladrillo" if k % 2 else color, Vector3((k - 1) * largo * 0.31, h + 0.88, 0.1 * (k - 1))), true)
		_nivel_sn(t, c.x, c.y, pie, -va.angle())

## Torre redonda de la muralla. `techo`: "tejas", "cupula" o "" si la están armando o desarmando.
func _torreon_an(dx: float, dz: float, r: float, alto: float, techo: String, color := "adobe") -> void:
	var pie := _cota(dx, dz)
	for s: Vector2 in [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r)]:
		pie = minf(pie, _cota(dx + s.x, dz + s.y))
	var t := Node3D.new()
	t.add_child(_tubo_an(r * 1.12, r, alto + 0.9, color), true)
	t.add_child(_tubo_an(r * 1.24, r * 1.16, 1.8, "piedra"), true)
	for k in int(alto / 2.6):
		t.add_child(_tubo_an(r * 1.09, r * 1.09, 0.26, "ladrillo" if k % 2 else "cal_vieja", Vector3(0, 2.6 + k * 2.2, 0)), true)
	if techo == "tejas":
		t.add_child(_tubo_an(r * 1.05, r * 1.28, 0.6, "cal_vieja", Vector3(0, alto + 0.6, 0)), true)
		t.add_child(_tubo_an(r * 1.4, 0.06, r * 1.2, "teja", Vector3(0, alto + 1.2, 0)), true)
	elif techo == "cupula":
		t.add_child(_tubo_an(r * 1.05, r * 1.25, 0.6, "cal_vieja", Vector3(0, alto + 0.6, 0)), true)
		for q: Array in [[1.0, 0.92, 0.0], [0.92, 0.7, 0.5], [0.7, 0.36, 1.0], [0.36, 0.05, 1.4]]:
			t.add_child(_tubo_an(r * q[0], r * q[1], 0.54, "azulejo", Vector3(0, alto + 1.18 + q[2], 0)), true)
		t.add_child(_tubo_an(0.05, 0.03, 0.9, "bronce", Vector3(0, alto + 3.0, 0)), true)
	else:
		for k in 5: # los dientes de la hilada a medio poner
			var a := k * TAU / 5.0
			t.add_child(_caja_an(Vector3(0.8, 0.3 + 0.24 * (k % 3), 0.5), "ladrillo", Vector3(cos(a) * r * 0.72, alto + 0.84, sin(a) * r * 0.72)), true)
	if alto > 4.0:
		for k in 3:
			var a := k * TAU / 3.0 + 0.5
			var ojo := _caja_an(Vector3(0.3, 1.0, 0.3), "hueco", Vector3(sin(a) * r * 0.96, alto - 1.4, cos(a) * r * 0.96))
			ojo.rotation.y = a
			t.add_child(ojo, true)
	t.add_child(kit.solid(Vector3(r * 1.8, alto, r * 1.8)), true)
	_nivel_sn(t, dx, dz, pie - 0.9)

## Casa entera de la ciudad: paredes de ladrillos de muchos años, vigas que asoman y techo para vivir arriba. La puerta mira a -Z.
## `vanos`: ["puerta", x, 0] o ["ventana", x, alto]; `remate`: "cupula", "viento", "tejas" o "ropa".
func _casa_an(w: float, d: float, alto: float, color: String, remate: String, vanos: Array, dx: float, dz: float, rumbo: float) -> void:
	var casa := Node3D.new()
	_bloque_an(casa, Vector3(w + 0.3, 1.5, d + 0.3), "piedra", Vector3(0, -1.2, 0))
	_bloque_an(casa, Vector3(w, alto, d), color, Vector3(0, 0.3, 0))
	casa.add_child(_caja_an(Vector3(w + 0.06, 0.24, d + 0.06), "ladrillo", Vector3(0, 0.3 + alto * 0.72, 0)), true)
	casa.add_child(_caja_an(Vector3(w + 0.06, 0.14, d + 0.06), "teja_osc", Vector3(0, 0.3 + alto * 0.14, 0)), true)
	var y0 := 0.3 + alto
	var z_ := -d * 0.5
	for i in 4:
		casa.add_child(_caja_an(Vector3(0.17, 0.17, d + 0.9), "madera_osc", Vector3(-w * 0.375 + i * w * 0.25, y0 - 0.42, 0)), true)
	if remate == "tejas":
		casa.add_child(_pintar_an(kit.gable(w, d, 1.7, "madera_tabla", Vector3(0, y0 - 0.02, 0)), color), true)
		var falda := Vector2(d * 0.5 + 0.5, 1.7 * (d * 0.5 + 0.5) / (d * 0.5))
		for s: float in [-1.0, 1.0]:
			_sesgo_an(casa, Vector3(w + 0.8, 0.16, falda.length()), "teja", Vector3(0, y0 + 1.78 - falda.y * 0.5, s * falda.x * 0.5), Vector3(s * falda.angle(), 0, 0))
	else:
		for s: float in [-1.0, 1.0]: # el pretil
			casa.add_child(_caja_an(Vector3(w + 0.1, 0.6, 0.26), color, Vector3(0, y0, s * (d * 0.5 - 0.1))), true)
			casa.add_child(_caja_an(Vector3(0.26, 0.6, d - 0.3), color, Vector3(s * (w * 0.5 - 0.1), y0, 0)), true)
			casa.add_child(_caja_an(Vector3(w + 0.24, 0.1, 0.4), "cal", Vector3(0, y0 + 0.58, s * (d * 0.5 - 0.1))), true)
		casa.add_child(_caja_an(Vector3(w - 0.4, 0.08, d - 0.4), "barro_seco", Vector3(0, y0 - 0.01, 0)), true)
	if remate == "cupula":
		var r := minf(w, d) * 0.34
		casa.add_child(_tubo_an(r * 1.1, r * 1.06, 0.8, "cal", Vector3(0, y0, 0)), true)
		for q: Array in [[1.0, 0.93, 0.0], [0.93, 0.74, 0.3], [0.74, 0.44, 0.56], [0.44, 0.06, 0.78]]:
			casa.add_child(_tubo_an(r * q[0], r * q[1], r * 0.32, "cal_vieja" if q[2] < 0.5 else "cal", Vector3(0, y0 + 0.78 + q[2] * r, 0)), true)
		casa.add_child(_tubo_an(0.05, 0.03, 0.6, "bronce", Vector3(0, y0 + 0.74 + r * 1.08, 0)), true)
	elif remate == "viento": # torre que caza el aire de arriba y lo baja a la cocina
		var q := Vector3(w * 0.24, y0, d * 0.2)
		_bloque_an(casa, Vector3(1.7, 3.2, 1.7), color, q)
		for s: float in [-1.0, 1.0]:
			for k: float in [-0.42, 0.0, 0.42]:
				casa.add_child(_caja_an(Vector3(0.24, 1.3, 0.1), "hueco", q + Vector3(k, 1.6, s * 0.83)), true)
				casa.add_child(_caja_an(Vector3(0.1, 1.3, 0.24), "hueco", q + Vector3(s * 0.83, 1.6, k)), true)
		casa.add_child(_caja_an(Vector3(2.0, 0.2, 2.0), "cal", q + Vector3(0, 3.18, 0)), true)
		casa.add_child(_rollo_an(0.05, 2.5, "madera_osc", q + Vector3(0, 1.3, 0)), true)
	elif remate == "ropa":
		for s: float in [-1.0, 1.0]:
			casa.add_child(_tubo_an(0.06, 0.05, 2.0, "madera_osc", Vector3(s * w * 0.34, y0, 0.3)), true)
		_palo_an(casa, Vector3(-w * 0.34, y0 + 1.9, 0.3), Vector3(w * 0.34, y0 + 1.9, 0.3), 0.03, "hilo")
		for i in 4:
			_sesgo_an(casa, Vector3(w * 0.13, 0.9 - 0.2 * (i % 2), 0.03), ["lienzo", "tela_roja", "indigo", "tela_flor"][i], Vector3((i - 1.5) * w * 0.155, y0 + 1.46 + 0.1 * (i % 2), 0.3), Vector3(0.12 * (i % 2), 0, 0))
	for v: Array in vanos:
		if v[0] == "puerta":
			casa.add_child(_caja_an(Vector3(1.6, 2.0, 0.24), "cal", Vector3(v[1], 0.3, z_ - 0.04)), true)
			casa.add_child(_tapa_an(0.8, 0.22, "cal", Vector3(v[1], 2.3, z_ - 0.15)), true)
			casa.add_child(_caja_an(Vector3(1.14, 1.96, 0.1), "madera_azul", Vector3(v[1], 0.3, z_ - 0.17)), true)
			casa.add_child(_tapa_an(0.57, 0.08, "madera_osc", Vector3(v[1], 2.28, z_ - 0.21)), true)
			casa.add_child(_tubo_an(0.05, 0.05, 0.12, "bronce", Vector3(v[1] + 0.38, 1.2, z_ - 0.25)), true)
			_bloque_an(casa, Vector3(1.8, 0.7, 0.8), "ladrillo", Vector3(v[1], -0.53, z_ - 0.45))
		else:
			var y_: float = v[2]
			casa.add_child(_caja_an(Vector3(1.1, 1.3, 0.2), "cal", Vector3(v[1], y_, z_ - 0.03)), true)
			casa.add_child(_caja_pr(Vector3(0.8, 1.0, 0.08), "ventana", Vector3(v[1], y_ + 0.15, z_ - 0.12)), true)
			for k in 2:
				casa.add_child(_caja_an(Vector3(0.05, 1.0, 0.05), "madera_osc", Vector3(v[1] - 0.14 + k * 0.28, y_ + 0.15, z_ - 0.18)), true)
			for s: float in [-1.0, 1.0]:
				casa.add_child(_caja_an(Vector3(0.4, 1.1, 0.07), "madera_azul", Vector3(v[1] + s * 0.76, y_ + 0.1, z_ - 0.05)), true)
	_armazon_ao(casa, dx, dz, rumbo)
	_sin_pasto(dx, dz, maxf(w, d) * 0.5 + 0.5)

## Casa a medias: la están poniendo o se la están llevando. `h`: alto de [frente izquierdo, frente derecho, fondo, izquierda, derecha].
## El hueco de la puerta mide siempre lo mismo, vara y cuarta: ahí se reconoce la mano de la ciudad.
func _media_an(w: float, d: float, h: Array, color: String, dentro: String, dx: float, dz: float, rumbo: float) -> void:
	var c := Node3D.new()
	_bloque_an(c, Vector3(w + 0.3, 1.0, d + 0.3), "piedra", Vector3(0, -0.92, 0))
	c.add_child(_caja_an(Vector3(w - 0.4, 0.04, d - 0.4), "barro_seco", Vector3(0, 0.07, 0)), true)
	var pano_ := (w - 1.3) * 0.5
	for q: Array in [[Vector3(pano_, h[0], 0.4), Vector3(-0.65 - pano_ * 0.5, 0.06, -d * 0.5 + 0.2)], [Vector3(pano_, h[1], 0.4), Vector3(0.65 + pano_ * 0.5, 0.06, -d * 0.5 + 0.2)],
			[Vector3(w, h[2], 0.4), Vector3(0, 0.06, d * 0.5 - 0.2)], [Vector3(0.4, h[3], d - 0.8), Vector3(-w * 0.5 + 0.2, 0.06, 0)], [Vector3(0.4, h[4], d - 0.8), Vector3(w * 0.5 - 0.2, 0.06, 0)]]:
		var s: Vector3 = q[0]
		var en: Vector3 = q[1]
		if s.y <= 0.0:
			continue
		_bloque_an(c, s, color, en)
		var fino := s.x < s.z # las dos paredes de los costados
		for k in 2: # dientes de la hilada
			var corre := (k - 0.5) * (s.z if fino else s.x) * 0.5
			c.add_child(_caja_an(Vector3(0.36 if fino else s.x * 0.3, 0.22, s.z * 0.3 if fino else 0.36), "ladrillo", en + Vector3(0.0 if fino else corre, s.y - 0.02, corre if fino else 0.0)), true)
		if s.y > 1.4 and dentro != "": # el color que tenía la pieza, ahora a la vista
			var hacia := Vector3(signf(-en.x) * 0.2 if fino else 0.0, 0.1, 0.0 if fino else signf(-en.z) * 0.2)
			c.add_child(_caja_an(Vector3(0.05 if fino else s.x - 0.5, s.y - 0.5, s.z - 0.3 if fino else 0.05), dentro, en + hacia), true)
	_armazon_ao(c, dx, dz, rumbo)
	_sin_pasto(dx, dz, maxf(w, d) * 0.5)

## Calle de baldosas largas, apenas levantadas: se notan las que ya mudaron.
func _calle_an(puntos: Array, ancho := 2.6, salta := 0) -> void:
	for j in puntos.size() - 1:
		var a: Vector2 = puntos[j]
		var b: Vector2 = puntos[j + 1]
		var n := int(a.distance_to(b) / 2.3)
		for i in n:
			if salta > 0 and i % salta == salta - 1:
				continue
			var q := a.lerp(b, (i + 0.5) / n)
			_armazon_ao(_caja_an(Vector3(2.16, 0.5, ancho - 0.3 * (i % 2)), "ladrillo" if i % 3 else "cal_vieja"), q.x, q.y, -(b - a).angle(), -0.43)

## Puesto con toldo. Mira a -Z.
func _puesto_an(dx: float, dz: float, rumbo: float, tela: String, cosas: Array) -> void:
	var p_ := Node3D.new()
	_bloque_an(p_, Vector3(2.8, 1.3, 0.9), "adobe", Vector3(0, -0.4, 0))
	p_.add_child(_caja_an(Vector3(3.0, 0.08, 1.1), "madera_vieja", Vector3(0, 0.88, 0)), true)
	for i in cosas.size():
		p_.add_child(_tubo_an(0.2, 0.26, 0.22 + 0.1 * (i % 2), cosas[i], Vector3(-1.1 + i * 2.2 / maxf(cosas.size() - 1, 1), 0.95, 0)), true)
	for s: float in [-1.0, 1.0]:
		p_.add_child(_tubo_an(0.06, 0.05, 2.9, "madera_osc", Vector3(s * 1.45, -0.4, -1.1)), true)
		p_.add_child(_tubo_an(0.06, 0.05, 3.3, "madera_osc", Vector3(s * 1.45, -0.4, 0.8)), true)
	for i in 5:
		_sesgo_an(p_, Vector3(0.64, 0.05, 2.5), tela if i % 2 == 0 else "lienzo", Vector3(-1.28 + i * 0.64, 2.68, -0.15), Vector3(-0.21, 0, 0))
	_armazon_ao(p_, dx, dz, rumbo)

func an_ciudad() -> void:
	giro = -0.5
	# La ciudad camina hacia -Z. Adelante la muralla crece, en el medio está entera, y atrás ya se la llevaron.
	for q: Vector2 in [Vector2(0, 0), Vector2(0, -17), Vector2(0, -32), Vector2(0, 18), Vector2(0, 33), Vector2(-24, 0), Vector2(24, 0), Vector2(0, -50)]:
		_sin_pasto(q.x, q.y, 9.0)
	_muralla_an(Vector2(-30, -34), Vector2(-14, -43), [4.0, 3.2, 2.6], "ladrillo", false)
	_muralla_an(Vector2(-14, -43), Vector2(-4.4, -43.6), [1.9, 1.3], "ladrillo", false)
	_muralla_an(Vector2(4.4, -43.6), Vector2(14, -44), [0.9, 0.6], "ladrillo", false)
	_muralla_an(Vector2(14, -44), Vector2(31, -33), [1.2, 2.2, 3.4], "ladrillo", false)
	_muralla_an(Vector2(31, -33), Vector2(39, -14), [4.6, 5.2, 5.2], "adobe")
	_muralla_an(Vector2(39, -14), Vector2(39, 10), [5.4, 5.4, 5.4, 5.4], "adobe")
	_muralla_an(Vector2(39, 10), Vector2(31, 30), [5.4, 5.0, 4.2, 3.4], "barro_seco")
	_muralla_an(Vector2(31, 30), Vector2(14, 42), [2.6, 1.6, 0.8, 0.0], "barro_seco", false)
	_muralla_an(Vector2(-14, 43), Vector2(-31, 30), [0.0, 0.7, 1.8, 2.9], "barro_seco", false)
	_muralla_an(Vector2(-31, 30), Vector2(-39, 10), [3.6, 4.6, 5.2, 5.4], "barro_seco")
	_muralla_an(Vector2(-39, 10), Vector2(-38, -15), [5.4, 5.4, 5.4, 5.4], "adobe")
	_muralla_an(Vector2(-38, -15), Vector2(-30, -34), [5.2, 5.0, 4.6], "adobe")
	for q: Array in [[-38.0, -15.0, 2.6, 8.6, "tejas", "adobe"], [39.0, 10.0, 2.8, 8.0, "cupula", "adobe"], [39.0, -14.0, 1.7, 6.6, "tejas", "adobe"], [-39.0, 10.0, 1.7, 6.4, "tejas", "adobe"],
			[-30.0, -34.0, 1.6, 4.6, "", "ladrillo"], [31.0, -33.0, 2.8, 5.8, "", "ladrillo"], [31.0, 30.0, 2.4, 3.4, "", "barro_seco"], [-31.0, 30.0, 1.7, 3.8, "", "barro_seco"],
			[-14.0, -43.0, 1.3, 2.4, "", "ladrillo"], [14.0, -44.0, 1.2, 1.2, "", "ladrillo"]]:
		_torreon_an(q[0], q[1], q[2], q[3], q[4], q[5])
	# La Puerta de Mañana: dos jambas con andamio, y el arco esperando en el piso, numerado.
	var maniana := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_bloque_an(maniana, Vector3(1.9, 4.8 + s * 0.7, 1.9), "ladrillo", Vector3(s * 3.4, -0.9, 0))
		maniana.add_child(_caja_an(Vector3(2.1, 0.3, 2.1), "cal", Vector3(s * 3.4, 2.4, 0)), true)
	_palo_an(maniana, Vector3(-4.6, 4.0, 0.9), Vector3(4.6, 4.2, 0.9), 0.16, "madera_osc")
	_palo_an(maniana, Vector3(0, 4.05, 0.9), Vector3(0, 2.2, 0.9), 0.05, "soga")
	_sesgo_an(maniana, Vector3(0.9, 0.5, 0.7), "cal", Vector3(0, 2.0, 0.9), Vector3(0.1, 0.4, 0.1))
	_armazon_ao(maniana, 0, -43.8)
	_andamio_an(-3.6, -41.6, PI, 3.2, 2)
	for i in 5:
		_monton_an(5.0 + i * 1.3, -39.0 + 0.4 * (i % 2), 1.2, 0.4, 0.8, "cal", i * 0.7)
	_cartel_an("PUERTA DE MAÑANA\n(EN OBRA DESDE SIEMPRE)", Vector2(3.6, 0.9), 6.6, -36.6, RegionKit.face(6.6, -36.6, 0, -28), "indigo", 0.0036)
	marca("punta_cordel", "punta_cordel", "obra", "Atar la punta del cordel", 1.6, -42.0, "El nudo queda firme. Del otro lado, en la plaza, alguien tira una vez, para saludar.")
	# La zanja de la hilada nueva, afuera: a un palmo apareció una pared que ya estaba.
	for i in 6:
		_monton_an(-9.0 + i * 3.6, -48.4 - 0.5 * (i % 2), 3.6, 0.55 + 0.15 * (i % 3), 1.5, "barro_mojado" if i % 2 else "arena")
	var i_c := 0
	for q: Array in [[-6.4, "Un cimiento viejo, justo abajo del nuevo. Encajan como dos manos."], [0.4, "El hueco de una puerta: vara y cuarta. Acá nadie más hace las puertas de vara y cuarta."], [7.0, "En la cal vieja hay una marca de pulgar. Los albañiles de La Andariega firman así."]]:
		i_c += 1
		var ci := Node3D.new()
		_bloque_an(ci, Vector3(4.6, 1.0, 0.9), "piedra", Vector3(0, -0.72, 0))
		for k in 4:
			if k != i_c:
				ci.add_child(_caja_an(Vector3(0.9, 0.2, 0.6), "teja_osc" if k % 2 else "barro_seco", Vector3(-1.6 + k * 1.05, 0.27, 0.06 * k)), true)
		_armazon_ao(ci, q[0], -51.6, 0.04 * i_c)
		marca("cimiento_viejo_%d" % i_c, "cimiento_viejo", "obra", "Limpiar el cimiento viejo", q[0], -53.2, q[1])
	# El taller de la alarifa: la mesa con el plano de la ciudad entera, bajo una lona, pegado a la obra.
	var taller := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			taller.add_child(_tubo_an(0.08, 0.06, 3.2 + 0.3 * k, "madera_osc", Vector3(s * 2.3, -0.4, k * 1.7)), true)
	_sesgo_an(taller, Vector3(5.2, 0.06, 4.1), "tela_roja", Vector3(0, 2.8, 0), Vector3(-0.17, 0, 0))
	taller.add_child(_caja_an(Vector3(2.8, 0.1, 1.5), "regla_madera", Vector3(0, 0.86, 0)), true)
	for s: float in [-1.0, 1.0]:
		taller.add_child(_caja_an(Vector3(0.12, 1.0, 1.2), "madera_osc", Vector3(s * 1.1, -0.12, 0)), true)
	taller.add_child(_caja_an(Vector3(2.3, 0.02, 1.2), "lienzo", Vector3(0, 0.96, 0)), true)
	for i in 9: # el plano, en maqueta: se corre todas las noches un dedo
		taller.add_child(_caja_an(Vector3(0.18, 0.1 + 0.05 * (i % 3), 0.16), ["ladrillo", "adobe", "cal"][i % 3], Vector3(-0.8 + 0.4 * (i % 5), 0.97, -0.3 + 0.5 * int(i / 5.0))), true)
	_palo_an(taller, Vector3(-1.1, 1.02, 0.1), Vector3(1.1, 1.02, 0.1), 0.02, "tela_roja")
	taller.add_child(kit.solid(Vector3(2.8, 0.96, 1.5)), true)
	_armazon_ao(taller, -9.4, -36.4, 0.3)
	marca("hilada_nueva", "hilada_nueva", "obra", "Poner los ladrillos en la hilada nueva", 9.4, -41.4, "Los cinco calzan sin mezcla. Cada uno recuerda al de al lado.")
	# Calles: la Larga cruza de puerta a puerta y conserva el nombre aunque ya no quede una baldosa de las primeras.
	_calle_an([Vector2(0, -42), Vector2(-1.6, -28), Vector2(0, -11.4)], 3.0)
	_calle_an([Vector2(0, 11.4), Vector2(1.8, 26)], 3.0)
	_calle_an([Vector2(1.8, 26), Vector2(0, 42)], 3.0, 2)
	_calle_an([Vector2(-11.4, 0), Vector2(-36, 0)], 2.4)
	_calle_an([Vector2(11.4, 0), Vector2(36, 0)], 2.4)
	# La plaza: el Carretel, con doscientos once años de cordel. La punta sale por arriba de la Puerta de Mañana.
	var plaza := Node3D.new()
	for q: Array in [[11.4, "ladrillo", 0.06], [8.2, "cal_vieja", 0.09], [4.6, "azulejo", 0.12]]:
		plaza.add_child(_tubo_an(q[0], q[0], 0.7, q[1], Vector3(0, q[2] - 0.7, 0)), true)
	for i in 2:
		var tapa := kit.solid(Vector3(16.4, 0.7, 16.4), Vector3(0, -0.6, 0))
		tapa.rotation.y = i * PI * 0.25
		plaza.add_child(tapa, true)
	for i in 12: # las doce varas del reloj de sol
		var a := i * TAU / 12.0
		var ra := _caja_an(Vector3(0.24, 0.05, 1.6), "teja_osc", Vector3(sin(a) * 6.6, 0.07, cos(a) * 6.6))
		ra.rotation.y = a
		plaza.add_child(ra, true)
	_armazon_ao(plaza, 0, 0)
	var carretel := Node3D.new()
	_bloque_an(carretel, Vector3(4.4, 0.5, 2.6), "piedra", Vector3(0, 0.0, 0))
	for s: float in [-1.0, 1.0]:
		_palo_an(carretel, Vector3(s * 1.9, 0.4, 1.0), Vector3(s * 1.9, 2.5, 0), 0.26, "madera_osc")
		_palo_an(carretel, Vector3(s * 1.9, 0.4, -1.0), Vector3(s * 1.9, 2.5, 0), 0.26, "madera_osc")
		carretel.add_child(_rollo_an(1.75, 0.18, "madera_azul", Vector3(s * 1.45, 2.4, 0)), true)
		carretel.add_child(_rollo_an(0.5, 0.26, "bronce", Vector3(s * 1.5, 2.4, 0)), true)
	carretel.add_child(_rollo_an(0.16, 4.6, "hierro", Vector3(0, 2.4, 0)), true)
	for k in 4:
		carretel.add_child(_rollo_an(1.42 - 0.05 * (k % 2), 0.7, "soga" if k % 2 else "hilo", Vector3(-1.05 + k * 0.7, 2.4, 0)), true)
	_palo_an(carretel, Vector3(2.3, 2.4, 0), Vector3(2.3, 1.6, 0.4), 0.14, "hierro")
	carretel.add_child(_rollo_an(0.08, 0.6, "madera_vieja", Vector3(2.6, 1.6, 0.4)), true)
	carretel.add_child(kit.solid(Vector3(3.4, 3.6, 3.0)), true)
	_armazon_ao(carretel, 0, 0, 0.0, 0.08)
	var cordel := Node3D.new()
	var alto_c := [3.7, 6.2, 6.4, 6.0]
	var va_c := [Vector2(0, -0.4), Vector2(3.0, -13), Vector2(1.4, -28), Vector2(3.4, -42.6)]
	for i in 3:
		var a: Vector2 = va_c[i]
		var b: Vector2 = va_c[i + 1]
		_palo_an(cordel, Vector3(a.x, alto_c[i], a.y), Vector3(b.x, alto_c[i + 1], b.y), 0.05, "tela_roja")
		if i < 2:
			cordel.add_child(_tubo_an(0.13, 0.08, alto_c[i + 1] + 1.0, "madera_osc", Vector3(b.x, -0.8, b.y)), true)
			cordel.add_child(kit.solid(Vector3(0.3, 3.0, 0.3), Vector3(b.x, 0, b.y)), true)
	cordel.add_child(_tubo_an(0.08, 0.06, 2.8, "madera_osc", Vector3(3.4, 3.3, -42.6)), true)
	_armazon_ao(cordel, 0, 0)
	marca("carretel", "carretel", "obra", "Mirar el cordel del carretel", -3.4, 1.8, "En la cara de adentro, donde nadie mira, el cordel está gastado siempre del mismo lado. Un cordel que va derecho se gasta parejo.", 0.1)
	# El aljibe rodante y los puestos del mercado: acá hasta el agua viaja.
	var aljibe := Node3D.new()
	aljibe.add_child(_rollo_an(0.95, 3.0, "madera_vieja", Vector3(0, 1.7, 0)), true)
	for k: float in [-1.1, 0.0, 1.1]:
		aljibe.add_child(_rollo_an(0.99, 0.12, "hierro", Vector3(k, 1.7, 0)), true)
	aljibe.add_child(_caja_an(Vector3(2.9, 0.18, 1.2), "madera_osc", Vector3(0, 0.66, 0)), true)
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			aljibe.add_child(_tapa_an(0.62, 0.14, "madera_azul", Vector3(s * 0.95, 0.6, k * 0.72 - 0.07)), true)
	aljibe.add_child(_tubo_an(0.07, 0.07, 0.4, "bronce", Vector3(1.62, 1.0, 0)), true)
	aljibe.add_child(_caja_an(Vector3(0.24, 0.1, 0.1), "bronce", Vector3(1.55, 1.34, 0)), true)
	aljibe.add_child(kit.solid(Vector3(3.2, 2.6, 1.7)), true)
	_armazon_ao(aljibe, 8.4, -6.0, 0.7, 0.04)
	_puesto_an(-8.2, -6.6, RegionKit.face(-8.2, -6.6, 0, 0), "tela_roja", ["cano", "vidrio_verde", "cano", "flor"])
	_puesto_an(-8.6, 6.6, RegionKit.face(-8.6, 6.6, 0, 0), "indigo", ["paja", "teja_viva", "paja", "verde"])
	_puesto_an(8.4, 7.0, RegionKit.face(8.4, 7.0, 0, 0), "tela_flor", ["bronce", "cal", "bronce", "cal"])
	# El medio: las casas enteras.
	_casa_an(7.0, 6.0, 4.4, "adobe", "cupula", [["puerta", 0.0, 0], ["ventana", -2.4, 1.6], ["ventana", 2.4, 1.6]], -17.4, -9.2, RegionKit.face(-17.4, -9.2, 0, -2))
	_casa_an(6.4, 6.0, 3.4, "rosado", "tejas", [["puerta", -1.5, 0], ["ventana", 1.5, 1.4]], -18.0, 9.8, RegionKit.face(-18.0, 9.8, -2, 0))
	_casa_an(6.2, 6.8, 6.6, "cal", "viento", [["puerta", 1.4, 0], ["ventana", -1.6, 1.5], ["ventana", -1.6, 4.4], ["ventana", 1.4, 4.4]], 17.6, -10.0, RegionKit.face(17.6, -10.0, 2, 0))
	_casa_an(7.4, 5.6, 4.0, "barro_seco", "ropa", [["ventana", -2.6, 1.5], ["puerta", 0.0, 0], ["ventana", 2.6, 1.5]], 18.0, 9.6, RegionKit.face(18.0, 9.6, 0, 2))
	_casa_an(5.6, 6.0, 6.0, "adobe", "ropa", [["puerta", 0.0, 0], ["ventana", -1.3, 3.9], ["ventana", 1.3, 3.9]], -29.6, -7.2, PI)
	_casa_an(6.0, 5.6, 3.6, "cal_vieja", "viento", [["puerta", -1.4, 0], ["ventana", 1.4, 1.4]], -29.8, 6.8, 0.0)
	_casa_an(5.8, 5.8, 3.4, "rosado", "cupula", [["puerta", 1.3, 0], ["ventana", -1.4, 1.4]], 29.6, -7.0, PI)
	_casa_an(6.0, 6.2, 5.6, "adobe", "tejas", [["puerta", 0.0, 0], ["ventana", -1.5, 3.6], ["ventana", 1.5, 3.6]], 30.0, 7.2, 0.0)
	# El Barrio de Adelante: casas que están llegando.
	_casa_an(5.4, 5.2, 3.2, "ladrillo", "ropa", [["puerta", -1.2, 0], ["ventana", 1.2, 1.3]], -9.8, -21.0, RegionKit.face(-9.8, -21.0, 0, -20))
	_media_an(5.6, 5.0, [2.4, 1.9, 2.9, 2.9, 2.2], "ladrillo", "", 9.6, -20.6, RegionKit.face(9.6, -20.6, 0, -20))
	_media_an(6.0, 5.4, [1.3, 0.8, 1.6, 1.9, 1.1], "ladrillo", "", -21.0, -24.0, RegionKit.face(-21.0, -24.0, -10, -28))
	_media_an(6.4, 5.4, [0.4, 0.2, 0.6, 0.4, 0.2], "ladrillo", "", 20.6, -25.0, RegionKit.face(20.6, -25.0, 8, -28))
	_andamio_an(12.6, -24.0, 2.0, 3.6, 2, false)
	_andamio_an(-21.6, -20.2, 0.3, 4.0, 1, false)
	# El Barrio de Atrás: casas que se están yendo. La de la cama hecha se va hoy.
	_media_an(6.2, 5.6, [0.6, 2.6, 3.6, 2.9, 1.4], "barro_seco", "indigo", -11.4, 20.4, RegionKit.face(-11.4, 20.4, 0, 18))
	_media_an(6.0, 5.4, [3.4, 3.4, 0.4, 1.4, 1.0], "adobe", "rosado", 12.6, 21.4, RegionKit.face(12.6, 21.4, 0, 20))
	_media_an(5.6, 5.2, [0.2, 0.0, 1.8, 0.8, 0.0], "barro_seco", "cal", -21.8, 22.0, RegionKit.face(-21.8, 22.0, -12, 28))
	_media_an(5.4, 5.0, [0.2, 0.3, 0.0, 0.2, 0.4], "barro_seco", "", 21.6, 23.6, RegionKit.face(21.6, 23.6, 10, 28))
	_media_an(5.6, 5.0, [0.0, 0.2, 0.3, 0.0, 0.2], "barro_seco", "", -9.6, 33.0, RegionKit.face(-9.6, 33.0, 0, 33))
	var r_a := RegionKit.face(-9.6, 33.0, 0, 33)
	var cama := _dentro_ao(-9.6, 33.0, r_a, 1.3, 0.9)
	pon("cama", cama.x, cama.y, r_a, 1.0, 0.1)
	var ropero := _dentro_ao(-9.6, 33.0, r_a, -1.6, 1.5)
	pon("estanteria", ropero.x, ropero.y, r_a, 0.9, 0.1)
	var mesa := _dentro_ao(-21.8, 22.0, RegionKit.face(-21.8, 22.0, -12, 28), 0.6, 0.6)
	pon("mesa", mesa.x, mesa.y, 0.6, 0.9, 0.1)
	# Una puerta sola, con su marco: es lo último que se muda, por si alguien vuelve de noche.
	var sola := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_bloque_an(sola, Vector3(0.34, 2.9, 0.5), "cal", Vector3(s * 0.82, -0.6, 0))
	sola.add_child(_caja_an(Vector3(2.1, 0.34, 0.54), "cal", Vector3(0, 2.28, 0)), true)
	_sesgo_an(sola, Vector3(1.26, 2.2, 0.08), "madera_azul", Vector3(-0.3, 1.18, 0.5), Vector3(0, -0.9, 0))
	sola.add_child(_caja_an(Vector3(1.8, 0.5, 0.9), "ladrillo", Vector3(0, -0.42, 0)), true)
	_letra_pr(sola, "14 ½", Vector3(0, 2.45, -0.29), PI, 0.003, Color("2c3f8c"))
	_armazon_ao(sola, 9.4, 32.6, RegionKit.face(9.4, 32.6, 0, 30))
	# La Puerta de Ayer: el arco entero, sin una sola pared al lado.
	var ayer := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_bloque_an(ayer, Vector3(2.0, 6.0, 2.0), "barro_seco", Vector3(s * 3.6, -0.9, 0))
		ayer.add_child(_caja_an(Vector3(2.3, 0.3, 2.3), "cal_vieja", Vector3(s * 3.6, 3.2, 0)), true)
		_sesgo_an(ayer, Vector3(2.2, 0.8, 1.8), "ladrillo", Vector3(s * 2.0, 5.0, 0), Vector3(0, 0, s * -0.7), true)
	ayer.add_child(_caja_an(Vector3(3.2, 0.9, 1.9), "cal", Vector3(0, 5.1, 0)), true)
	ayer.add_child(kit.solid(Vector3(3.2, 0.9, 1.9), Vector3(0, 5.1, 0)), true)
	_letra_pr(ayer, "PUERTA DE AYER", Vector3(0, 5.55, 0.97), 0.0, 0.0044, Color("6c4428"))
	_letra_pr(ayer, "NO SE OLVIDE NADA", Vector3(0, 5.55, -0.97), PI, 0.0038, Color("6c4428"))
	_armazon_ao(ayer, 0, 42.6)
	# La fila de carretillas de la cuadrilla.
	_carretilla_an(5.8, 27.4, 0.2, "ladrillos")
	_carretilla_an(4.6, 34.8, -0.3, "puerta")
	_carretilla_an(-4.4, 27.4, 0.4, "ventana")
	_carretilla_an(-3.8, 38.4, 0.0, "planta")
	_carretilla_an(-5.8, -14.8, -0.2, "ladrillos")
	for q: Array in [[7.8, 25.2, 0.2, 5, 1], [16.4, 28.6, 0.7, 4, 0], [-16.0, 27.4, 1.1, 3, 2], [-5.6, -30.6, 0.4, 6, 0], [4.8, -31.4, 0.9, 5, 2], [12.4, -36.0, 0.2, 7, 1], [17.0, -32.2, 1.2, 4, 0]]:
		var pila := Node3D.new()
		_pila_an(pila, Vector3(0, -0.12, 0), 0.0, q[3], q[4], "ladrillo" if q[1] < 0.0 else "barro_seco")
		_armazon_ao(pila, q[0], q[1], q[2])
	_cartel_an("BARRIO DE ATRÁS\nHOY: CASAS 9 A 14 ½", Vector2(3.2, 0.9), -5.4, 14.6, RegionKit.face(-5.4, 14.6, 0, 4), "teja_osc", 0.0036)
	_cartel_an("BARRIO DE ADELANTE\nBIENVENIDOS A MAÑANA", Vector2(3.4, 0.9), 5.4, -14.6, RegionKit.face(5.4, -14.6, 0, -4), "indigo", 0.0034)
	pon("tablon_misiones", -4.4, -12.6, RegionKit.face(-4.4, -12.6, 0, 0))
	pon("banco_carpintero", -14.0, -33.4, 0.5)
	pon("silla", 4.8, 3.6, RegionKit.face(4.8, 3.6, 0, 0) + PI, 0.95, 0.1)
	pon("barril", 9.8, -8.8, 0.4, 0.9)
	fogata(-1.6, 30.2)
	humo(-1.6, 30.2, 0.6, 14, 0.5)
	for q: Array in [[-3.6, -9.8], [3.8, 9.6], [-11.8, -2.2], [12.0, 2.4], [-23.6, 2.0], [23.8, -2.0], [-3.8, -24.6], [2.6, -36.2], [4.4, 18.4], [-3.4, 41.0]]:
		farol(q[0], q[1])
	for q: Array in [["parada_eduviges1", -9.0, -34.0, -9.4, -36.4], ["parada_eduviges2", 7.6, -39.4, 9.4, -43.0], ["parada_eduviges3", -2.0, -36.6, 0.0, -43.8], ["parada_eduviges4", -5.4, -26.4, -9.8, -21.0],
			["parada_transito1", 4.0, 26.8, 5.8, 27.4], ["parada_transito2", -5.4, 31.0, -9.6, 33.0], ["parada_transito3", 0.6, 38.0, 0.0, 42.6], ["parada_transito4", -0.2, 27.6, -1.6, 30.2], ["parada_transito5", 7.0, 21.2, 12.6, 21.4],
			["parada_meliton1", 3.4, -1.0, 0.0, 0.0], ["parada_meliton2", 5.2, 3.0, 0.0, 0.0], ["parada_meliton3", 1.4, -11.2, 3.0, -13.0], ["parada_meliton4", -5.8, 4.6, -8.6, 6.6]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("eduviges", -6.2, -33.2)
	_vecino("transito", 2.0, 24.4)
	_vecino("meliton", 3.6, 1.2)
	inscripcion("ordenanza", 3.6, -8.6, "La Ordenanza Única", "Cada vecino, cada noche, un ladrillo: de atrás, adelante. El que no pueda, uno chico. El que tenga dos manos libres, dos. Y así hasta el mar. — Amaranta Vara, año 1.")
	inscripcion("censo", -5.4, 39.6, "Tiza en la Puerta de Ayer", "Salieron: 211 casas, 4 plazas, 1 muralla (la misma). Quedaron: Quiteria, que no quiso. Una mecedora, que nadie contó.")
	manada("an_hienas_c", ["hiena_escombro"], 3, 10.0, 55.0, 2.4)
	manada("an_fenec_c", ["fenec_teja"], 3, -46.0, -30.0, 2.4)
	manada("an_suricatas_c", ["suricata_nivel"], 2, 51.0, 20.0, 2.2)
	manada("an_jerbos_c", ["jerbo_balde"], 3, -50.0, 18.0, 2.4)
	recurso("mineral", 44.6, -28.0)
	recurso("madera", -33.0, 40.0)
	recurso("hierba", 24.0, -47.0)
	cofre(premio(3), 21.6, 24.6, RegionKit.face(21.6, 23.6, 10, 28), 0.12)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 14, 54.0, 60.0, 0.8, 1.3)
	zona_mision("an_ciudad", "La Andariega", 50.0)

func an_primera() -> void:
	giro = 0.7
	# La primera plaza: doscientos once años tapada. Los cimientos repiten, casa por casa, los de la ciudad de ahora.
	_sin_pasto(0, 0, 10.0)
	var ruedo := Node3D.new()
	for i in 14:
		if i == 5 or i == 9:
			continue
		var a := i * TAU / 14.0
		var l := _caja_an(Vector3(2.0, 0.5, 1.3), "cal_vieja" if i % 2 else "ladrillo", Vector3(sin(a) * 4.8, -0.42 + 0.02 * (i % 3), cos(a) * 4.8))
		l.rotation.y = a
		ruedo.add_child(l, true)
	# El pozo de Amaranta: brocal de ladrillo, cigüeñal y un balde nuevo de tan poco uso.
	for i in 10:
		var a := i * TAU / 10.0
		var l := _caja_an(Vector3(0.84, 1.3, 0.4), "ladrillo" if i % 3 else "teja_osc", Vector3(sin(a) * 1.3, -0.5, cos(a) * 1.3))
		l.rotation.y = a
		ruedo.add_child(l, true)
	ruedo.add_child(_tubo_an(1.2, 1.2, 0.5, "agua", Vector3(0, -0.1, 0)), true)
	for s: float in [-1.0, 1.0]:
		ruedo.add_child(_caja_an(Vector3(0.22, 3.0, 0.22), "madera_osc", Vector3(s * 1.7, -0.5, 0)), true)
	ruedo.add_child(_rollo_an(0.14, 3.9, "madera_vieja", Vector3(0, 2.2, 0)), true)
	ruedo.add_child(_rollo_an(0.2, 0.8, "soga", Vector3(0, 2.2, 0)), true)
	_palo_an(ruedo, Vector3(0.1, 2.1, 0), Vector3(0.1, 1.24, 0), 0.04, "soga")
	ruedo.add_child(_tubo_an(0.17, 0.22, 0.36, "madera_azul", Vector3(0.1, 0.9, 0)), true)
	ruedo.add_child(kit.solid(Vector3(2.6, 0.8, 2.6)), true)
	_armazon_ao(ruedo, 0, 0)
	marca("ladrillo_fundadora", "ladrillo_fundadora", "obra", "Leer el ladrillo de la fundadora", 0.0, -2.4, "Es el primero de todos, y está escrito del lado de adentro: «No había mar. Había este pozo y dos familias de más, y la noche antes ya se habían contado los cuchillos. Les di un ladrillo a cada uno para tenerles las manos ocupadas. Torcí el cordel lo justo para que nadie viva hasta verlo. Si estás leyendo: ¿todavía se saludan?»")
	# Los cimientos, a medio destapar.
	_media_an(5.6, 5.0, [0.4, 0.6, 0.9, 0.5, 0.3], "barro_seco", "", -10.0, -4.6, RegionKit.face(-10.0, -4.6, 0, 0))
	_media_an(5.0, 5.0, [0.7, 0.3, 0.4, 0.8, 1.2], "barro_seco", "", 9.4, -6.6, RegionKit.face(9.4, -6.6, 0, 0))
	_media_an(6.2, 4.8, [0.3, 0.5, 1.4, 0.3, 0.9], "barro_seco", "", 2.4, 11.0, RegionKit.face(2.4, 11.0, 0, 0))
	var i_v := 0
	for q: Array in [[-10.0, -4.6, "Vara y cuarta. Igual que en la ciudad."], [9.4, -6.6, "Vara y cuarta otra vez. Y el escalón gastado en el mismo lugar, del lado izquierdo."], [2.4, 11.0, "Vara y cuarta. En la jamba hay un clavo para colgar un farol. Esta es la casa 14 ½."]]:
		i_v += 1
		var fr := _dentro_ao(q[0], q[1], RegionKit.face(q[0], q[1], 0, 0), 0.0, -3.3)
		marca("vara_puerta_%d" % i_v, "vara_puerta", "obra", "Medir el hueco de la puerta", fr.x, fr.y, q[2])
	for q: Array in [[-13.6, 2.4, 5.0, 1.3, 3.4], [13.4, 1.2, 4.4, 1.6, 5.6], [-5.0, 13.6, 6.0, 1.1, 3.4], [4.6, -13.8, 5.4, 1.4, 3.6], [-6.6, -11.4, 3.6, 0.8, 3.0]]:
		_monton_an(q[0], q[1], q[2], q[3], q[4], "arena" if q[0] < 0.0 else "arena_clara", q[1])
	# El arco del año 1, vencido, sostenido por la misma arena que lo tapaba.
	var arco := Node3D.new()
	_sesgo_an(arco, Vector3(0.9, 4.4, 0.9), "ladrillo", Vector3(-1.9, 1.5, 0), Vector3(0, 0, -0.12), true)
	_sesgo_an(arco, Vector3(0.9, 3.0, 0.9), "ladrillo", Vector3(1.9, 0.9, 0), Vector3(0, 0, -0.16), true)
	_sesgo_an(arco, Vector3(4.6, 0.7, 1.0), "cal_vieja", Vector3(0.2, 3.0, 0), Vector3(0, 0, -0.36))
	_letra_pr(arco, "AÑO 1", Vector3(-1.62, 1.9, -0.47), PI, 0.0042, Color("f6f0dc"))
	_armazon_ao(arco, -8.4, 8.4, RegionKit.face(-8.4, 8.4, 0, 0))
	for q: Array in [[6.0, 4.6, 0.8, 3, 1], [-4.6, 6.0, 0.2, 2, 0]]:
		var pila := Node3D.new()
		_pila_an(pila, Vector3(0, -0.1, 0), 0.0, q[3], q[4], "teja_osc")
		_armazon_ao(pila, q[0], q[1], q[2])
	pon("escalera_mano", 11.8, 6.8, 1.0)
	brillo(0, 0, 2.6, 1.2, 8.0, Color("bfe9e4"))
	inscripcion("plano", -3.0, -7.0, "Cascote con un dibujo", "Una plaza, doce casas y una línea que sale de la plaza y se va. Atrás, con otra letra: «Mamá, la línea vuelve».")
	manada("an_capataz_p", ["capataz_primero", "peon_arena"], 3, 0.6, 18.0, 1.6)
	manada("an_peones_p", ["peon_arena"], 3, -16.6, -8.6, 2.0)
	manada("an_jerbos_p", ["jerbo_balde"], 3, 16.0, -9.0, 2.0)
	recurso("mineral", 16.4, 9.6)
	recurso("esencia", -15.6, 11.0)
	cofre(premio(2), 9.0, -7.4, RegionKit.face(9.4, -6.6, 0, 0), 0.1)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 8, 17.0, 21.0, 0.8, 1.2)
	zona_mision("an_primera", "La Primera Plaza", 20.0)

func an_rastro() -> void:
	giro = 1.1
	# El Rastro: por acá pasó la ciudad hace catorce años. Quedan los pisos, las huellas de las ruedas y una pared que no quiso venir.
	_calle_an([Vector2(-22, 1.0), Vector2(-8, -1.4), Vector2(6, 0.6), Vector2(21, -2.4)], 2.4, 3)
	for q: Array in [[-13.0, -9.6, 5.6, 5.0, 0.1], [-3.4, -11.0, 6.4, 5.4, -0.08], [8.6, -9.4, 5.0, 5.8, 0.06], [-8.6, 9.0, 6.0, 5.0, 3.2], [4.6, 10.6, 5.4, 5.4, 3.05]]:
		var piso := Node3D.new() # el piso de una casa que ya vive en otro lado
		_bloque_an(piso, Vector3(q[2], 0.9, q[3]), "barro_seco", Vector3(0, -0.82, 0))
		for i in 3:
			for j in 3:
				if (i + j) % 2 == 0:
					piso.add_child(_caja_an(Vector3(q[2] * 0.26, 0.03, q[3] * 0.26), "azulejo" if q[1] > 0.0 else "cal_vieja", Vector3((i - 1) * q[2] * 0.3, 0.07, (j - 1) * q[3] * 0.3)), true)
		piso.add_child(_caja_an(Vector3(1.6, 0.6, 0.7), "ladrillo", Vector3(0, -0.48, -q[3] * 0.5 - 0.3)), true)
		_armazon_ao(piso, q[0], q[1], q[4] + PI)
	# Los surcos de las carretillas: dos rayas que nunca se cruzan, y van apenas torcidas.
	for s: float in [-1.0, 1.0]:
		for i in 12:
			var x_ := -20.0 + i * 3.4
			_armazon_ao(_caja_an(Vector3(3.2, 0.4, 0.2), "barro_mojado"), x_, 4.2 + s * 0.5 + 0.012 * x_ * x_ * 0.4, -0.01 * x_, -0.37)
	# La pared que se quedó: un pedazo de muralla con su ventana, apuntalado por nadie.
	_muralla_an(Vector2(12.4, 7.4), Vector2(18.0, 12.4), [3.4, 2.2], "barro_seco", false)
	_andamio_an(11.4, 13.4, -0.72, 2.6, 1, false)
	_media_an(5.4, 5.0, [1.8, 0.0, 2.6, 2.2, 0.0], "barro_seco", "azulejo", -16.4, 13.0 - 1.4, 2.6)
	_carretilla_an(-2.0, 3.6, 1.7, "")
	_carretilla_an(14.6, -3.8, -1.2, "ventana")
	var i_l := 0
	for q: Array in [[-13.0, -5.4, "Tiene tiza: «Casa 9, atrás, arriba». Se cayó de alguna carretilla."], [-3.0, -6.4, "Un ladrillo con un dibujo de chico: una casa con ruedas."], [9.4, -4.8, "Este lo mordieron. Los dientes son de hiena y de alguien más."],
			[-7.4, 5.4, "Pesa más que los otros. Adentro suena una moneda."], [5.6, 6.4, "Dice: «Perdón, no pude más». La fecha es de una noche de mucho viento."]]:
		i_l += 1
		var la := Node3D.new()
		_pila_an(la, Vector3(0, -0.1, 0), 0.0, 2, 2, "barro_seco")
		_armazon_ao(la, q[0] + 0.9, q[1] + 0.3, i_l * 0.7)
		marca("ladrillo_marcado_%d" % i_l, "ladrillo_marcado", "obra", "Levantar el ladrillo marcado", q[0], q[1], q[2])
	_cartel_an("USTED ESTÁ AQUÍ\n(ESTUVO)", Vector2(2.8, 0.9), 1.6, -5.2, 0.4, "teja_osc", 0.004)
	farol(-6.0, 1.8)
	pon("silla", -4.6, -12.4, 0.6, 0.95, 0.1)
	inscripcion("rastro", 4.0, 3.4, "Clavado en una estaca", "Avance del mes: un metro. Clima: arena. Novedades: ninguna, por suerte.")
	manada("an_muros_r", ["muro_rezagado"], 2, 17.8, 4.0, 1.8)
	manada("an_dromedarios_r", ["dromedario_azotea"], 2, -19.0, -6.0, 2.2)
	manada("an_hienas_r", ["hiena_escombro"], 4, 2.4, -18.6, 2.4)
	recurso("mineral", 17.8, -12.0)
	recurso("madera", -5.0, 18.8)
	cofre(premio(2), -16.2, 12.0, 2.6, 0.1)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 9, 19.0, 23.0, 0.8, 1.3)
	zona_mision("an_rastro", "El Rastro", 22.0)

func an_cementerio() -> void:
	giro = -0.9
	# Los Quietos: los únicos vecinos que no ponen ladrillo. A cada uno le dejaron un cordel atado, para que supiera por dónde siguieron.
	_sin_pasto(0, 0, 13.0)
	var poste := Node3D.new() # el palo de los cordeles
	poste.add_child(_tubo_an(1.5, 1.2, 0.9, "piedra", Vector3(0, -0.6, 0)), true)
	poste.add_child(_tubo_an(0.2, 0.13, 6.2, "madera_osc", Vector3(0, 0.2, 0)), true)
	poste.add_child(_pintar_an(_aro_pu(0.55, 0.07, "oro", Vector3(0, 5.8, 0), Vector3.ZERO), "bronce"), true)
	for k in 2:
		_sesgo_an(poste, Vector3(1.1, 0.07, 0.07), "bronce", Vector3(0, 5.8, 0), Vector3(0, k * PI * 0.5, 0))
	poste.add_child(kit.solid(Vector3(2.0, 2.4, 2.0)), true)
	var i_t := 0
	for f in 3:
		for i in 5 + f * 2:
			var a := i * TAU / (5 + f * 2) + f * 0.35
			var r := 6.0 + f * 3.6
			if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.3:
				continue
			i_t += 1
			var px := cos(a) * r
			var pz := sin(a) * r
			var cara := RegionKit.face(px, pz, 0, 0)
			var tumba := Node3D.new() # bóveda de media caña, de ladrillo, con puertita
			var ancho := 1.0 + 0.16 * (i_t % 3)
			_bloque_an(tumba, Vector3(ancho, 0.9, 2.0), "ladrillo" if i_t % 3 else "cal", Vector3(0, -0.4, 0))
			tumba.add_child(_tapa_an(ancho * 0.5, 1.96, "cal" if i_t % 2 else "teja_viva", Vector3(0, 0.48, -0.98)), true)
			tumba.add_child(_caja_an(Vector3(ancho * 0.5, 0.56, 0.06), "madera_azul", Vector3(0, 0.04, -1.02)), true)
			tumba.add_child(_tubo_an(0.03, 0.03, 0.3, "bronce", Vector3(0, 0.96, -0.8)), true)
			_armazon_ao(tumba, px, pz, cara)
			if i_t % 2 == 0: # el cordel, de la tumba al palo
				var punta := _dentro_ao(px, pz, cara, 0.0, -0.8)
				_palo_an(poste, Vector3(punta.x, _cota(punta.x, punta.y) + 1.2, punta.y), Vector3(0, 5.7, 0), 0.03, "tela_roja" if i_t % 4 else "hilo")
	_armazon_ao(poste, 0, 0)
	# La tumba de Amaranta Vara, aparte y más grande. No hay nadie adentro: hay un molde de ladrillo.
	var amaranta := Node3D.new()
	_bloque_an(amaranta, Vector3(3.6, 1.1, 4.2), "piedra", Vector3(0, -0.7, 0))
	_bloque_an(amaranta, Vector3(2.4, 1.3, 3.0), "cal", Vector3(0, 0.38, 0.2))
	amaranta.add_child(_tapa_an(1.2, 2.9, "azulejo", Vector3(0, 1.66, -1.25)), true)
	amaranta.add_child(_caja_an(Vector3(1.0, 1.1, 0.1), "hueco", Vector3(0, 0.42, -1.32)), true)
	_sesgo_an(amaranta, Vector3(1.0, 1.1, 0.1), "madera_azul", Vector3(-0.86, 0.95, -1.62), Vector3(0, -0.8, 0))
	_letra_pr(amaranta, "AMARANTA VARA\nLOS ESPERA ADELANTE", Vector3(0, 1.96, -1.27), PI, 0.0024, Color("f6f0dc"))
	_armazon_ao(amaranta, 0.6, 18.0 - 2.0, 0.0)
	marca("tumba_amaranta", "tumba_amaranta", "obra", "Asomarse a la tumba de la fundadora", 0.6, 12.6, "No hay huesos. Hay un molde de ladrillo, y en el fondo del molde, al revés, para que salga derecho: «el primero está en el brocal».")
	# La tapia baja, con un portón que mira para donde se fueron.
	for i in 16:
		var a := i * TAU / 16.0
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.35 or absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.5:
			continue
		var ta := Node3D.new()
		_bloque_an(ta, Vector3(5.4 if i % 5 else 3.0, 1.6, 0.44), "adobe" if i % 2 else "barro_seco", Vector3(0, -0.7, 0))
		_armazon_ao(ta, cos(a) * 17.0, sin(a) * 17.0, -a + PI * 0.5)
	for s: float in [-1.0, 1.0]:
		_torreon_an(s * 3.0, -16.8, 0.7, 2.4, "cupula", "cal")
	var campa := Node3D.new()
	for s: float in [-1.0, 1.0]:
		campa.add_child(_caja_an(Vector3(0.2, 3.4, 0.2), "madera_osc", Vector3(s * 0.8, -0.5, 0)), true)
	campa.add_child(_caja_an(Vector3(2.1, 0.2, 0.26), "madera_osc", Vector3(0, 2.86, 0)), true)
	campa.add_child(_tubo_an(0.42, 0.18, 0.7, "bronce", Vector3(0, 2.18, 0)), true)
	campa.add_child(kit.solid(Vector3(1.8, 2.6, 0.4)), true)
	_armazon_ao(campa, 7.0, -14.2, 0.4)
	for q: Array in [[-4.6, -14.4], [10.6, 11.6], [-11.0, 11.0]]:
		farol(q[0], q[1])
	inscripcion("quietos", 4.8, -13.0, "Placa del portón", "Acá se quedan los Quietos. No están atrasados: están de licencia. Tiren del cordel una vez para saludar, dos para avisar que llegamos.")
	manada("an_fuentes_z", ["fuente_cansada"], 2, -12.4, -16.6, 1.6)
	manada("an_peones_z", ["peon_arena"], 4, 13.4, -15.0, 1.8)
	manada("an_termitas_z", ["termita_viga"], 3, -1.0, 20.4, 1.4)
	recurso("esencia", -20.2, 3.0)
	recurso("hierba", 20.0, 4.0)
	cofre(premio(2), 4.2, 15.6, PI * 0.5)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 8, 18.5, 21.0, 0.8, 1.1)
	zona_mision("an_cementerio", "Los Quietos", 20.0)

func an_quedada() -> void:
	giro = 2.4
	# La casa de Quiteria: la única que no se mudó. Alrededor, la ciudad se fue desarmando hasta que quedó sola en el medio de la calle.
	for q: Vector2 in [Vector2(0, 0), Vector2(0, -8)]:
		_sin_pasto(q.x, q.y, 8.0)
	_casa_an(8.0, 6.4, 3.6, "cal", "tejas", [["ventana", -2.7, 1.4], ["puerta", 0.0, 0], ["ventana", 2.7, 1.4]], 0.0, 4.0, 0.0)
	var galeria := Node3D.new() # la galería, con el lugar de la mecedora marcado en las baldosas
	_bloque_an(galeria, Vector3(8.6, 1.0, 2.8), "ladrillo", Vector3(0, -0.86, 0))
	for i in 4:
		galeria.add_child(_tubo_an(0.11, 0.09, 3.0, "madera_azul", Vector3(-3.9 + i * 2.6, 0.1, -1.1)), true)
	galeria.add_child(_caja_an(Vector3(8.3, 0.16, 0.16), "madera_osc", Vector3(0, 3.06, -1.1)), true)
	_sesgo_an(galeria, Vector3(8.8, 0.12, 3.2), "teja", Vector3(0, 3.42, 0.1), Vector3(-0.2, 0, 0))
	for s: float in [-1.0, 1.0]:
		galeria.add_child(_caja_an(Vector3(0.08, 0.02, 1.2), "cal", Vector3(2.4 + s * 0.3, 0.14, -0.1)), true)
	galeria.add_child(_tubo_an(0.24, 0.32, 0.5, "cano", Vector3(-3.4, 0.12, -0.6)), true)
	galeria.add_child(_tubo_an(0.16, 0.12, 0.9, "cactus", Vector3(-3.4, 0.58, -0.6)), true)
	galeria.add_child(_tubo_an(0.09, 0.02, 0.12, "flor", Vector3(-3.4, 1.46, -0.6)), true)
	_armazon_ao(galeria, 0, -0.9)
	# La vereda y la calle: catorce metros exactos. Después, arena.
	_calle_an([Vector2(-7.0, -5.4), Vector2(7.0, -5.4)], 2.6)
	var cartel := Node3D.new()
	cartel.add_child(_tubo_an(0.08, 0.06, 3.6, "hierro", Vector3(0, -0.6, 0)), true)
	cartel.add_child(_caja_an(Vector3(1.9, 0.44, 0.08), "indigo", Vector3(0, 2.4, 0)), true)
	_letra_pr(cartel, "CALLE LARGA 14", Vector3(0, 2.62, -0.05), PI, 0.0029, Color("f6f0dc"))
	_letra_pr(cartel, "CALLE LARGA 14", Vector3(0, 2.62, 0.05), 0.0, 0.0029, Color("f6f0dc"))
	cartel.add_child(kit.solid(Vector3(0.3, 2.6, 0.3)), true)
	_armazon_ao(cartel, -6.6, -7.4, 0.3)
	# La huerta: tachos, un parral y una bomba de mano que ella sola sabe convencer.
	for i in 8:
		var ta := Node3D.new()
		ta.add_child(_tubo_an(0.3, 0.42, 0.66, "cano" if i % 2 else "cano_osc", Vector3(0, -0.08, 0)), true)
		ta.add_child(_tubo_an(0.15 + 0.03 * (i % 3), 0.1, 0.8 + 0.3 * (i % 3), "cactus" if i % 3 else "cactus_osc", Vector3(0, 0.5, 0)), true)
		ta.add_child(_tubo_an(0.03, 0.12, 0.12, "flor", Vector3(0, 1.28 + 0.3 * (i % 3), 0)), true)
		ta.add_child(kit.solid(Vector3(0.7, 1.2, 0.7)), true)
		_armazon_ao(ta, 7.0 + (i % 4) * 1.5, 1.6 + int(i / 4.0) * 2.0, i * 0.8)
	var parral := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			parral.add_child(_tubo_an(0.09, 0.07, 3.0, "madera_vieja", Vector3(s * 2.0, -0.5, k * 1.6)), true)
		parral.add_child(_caja_an(Vector3(0.1, 0.12, 3.7), "madera_osc", Vector3(s * 2.0, 2.46, 0)), true)
	for i in 5:
		parral.add_child(_caja_an(Vector3(4.5, 0.08, 0.1), "madera_vieja", Vector3(0, 2.57, -1.6 + i * 0.8)), true)
		parral.add_child(_pintar_an(kit.boulder(Vector3(1.9, 0.7, 1.2), "paja", i, Vector3(-1.4 + 0.7 * i, 2.7, -1.0 + 0.5 * i)), "verde"), true)
	_armazon_ao(parral, -9.4, 3.4, 0.2)
	pon("mesa", -9.4, 3.6, 0.2, 0.9)
	pon("silla", -8.0, 2.8, 0.9, 0.95)
	var bomba := Node3D.new()
	_bloque_an(bomba, Vector3(1.1, 0.7, 1.1), "piedra", Vector3(0, -0.4, 0))
	bomba.add_child(_tubo_an(0.16, 0.14, 1.1, "hierro", Vector3(0, 0.28, 0)), true)
	_palo_an(bomba, Vector3(0, 1.3, 0.1), Vector3(0.1, 0.9, 0.9), 0.06, "hierro")
	_palo_an(bomba, Vector3(0, 1.14, 0), Vector3(0, 1.02, -0.5), 0.09, "hierro")
	bomba.add_child(_tubo_an(0.24, 0.3, 0.3, "madera_azul", Vector3(0, 0.29, -0.4)), true)
	_armazon_ao(bomba, 6.6, -2.4, 0.5)
	# El molde de la casa vecina: a los costados, los escalones de los que se fueron.
	for q: Array in [[-13.4, -5.4], [13.0, -5.8], [-12.6, -10.2], [11.4, -10.6]]:
		var esc := Node3D.new()
		_bloque_an(esc, Vector3(1.8, 0.7, 0.9), "ladrillo", Vector3(0, -0.46, 0))
		esc.add_child(_caja_an(Vector3(4.6, 0.4, 0.5), "barro_seco", Vector3(0, -0.28, 0.6 if q[1] > -8.0 else -0.6)), true)
		_armazon_ao(esc, q[0], q[1], 0.05 * q[0] * 0.1)
	farol(-3.8, -7.6)
	farol(5.6, -7.4)
	marca("vereda_quiteria", "vereda_quiteria", "obra", "Apoyar la mecedora en su lugar", 2.4, -3.4, "Los patines calzan en las dos rayas gastadas. Se hamaca sola una vez, como quien prueba el agua, y se queda quieta.")
	inscripcion("lista", -2.8, -7.0, "Papel en la puerta, varias tintas", "Quiteria: mañana venimos por tu casa. ~ Quiteria: mañana sin falta. ~ Quiteria: te guardamos el 14. ~ Quiteria, ¿estás? ~ (Con otra letra:) Estoy.")
	for q: Array in [["parada_quiteria1", 4.8, -4.6, 0.0, -30.0], ["parada_quiteria2", 5.4, -1.0, 7.0, 1.6], ["parada_quiteria3", -7.2, 0.6, -9.4, 3.4], ["parada_quiteria4", 5.0, -3.2, 6.6, -2.4], ["parada_quiteria5", -4.6, -5.6, -30.0, -5.6]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("quiteria", 0.8, -5.0)
	manada("an_cardones_q", ["cardon_maceta"], 3, -7.0, 17.2, 1.8)
	manada("an_fenec_q", ["fenec_teja"], 2, 10.0, 15.6, 1.8)
	recurso("hierba", 13.6, 8.0)
	recurso("hierba", -16.0, 6.0)
	recurso("madera", 2.0, -17.6)
	cofre(premio(2), -5.8, 9.6, 0.4)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 8, 16.0, 19.5, 0.8, 1.2)
	zona_mision("an_quedada", "Calle Larga 14", 19.0)

func an_mar() -> void:
	giro = -1.9
	# El Mar de Mentira: hace noventa años medio pueblo se cansó de caminar y se hizo un puerto acá mismo. No les faltó nada, salvo el agua.
	var muelle := Node3D.new()
	var piso := 0.9
	for i in 12:
		muelle.add_child(_caja_an(Vector3(3.2, 0.14, 1.36), "madera_vieja" if i % 3 else "madera_osc", Vector3(0.04 * (i % 2), piso - 0.14, 8.0 - i * 1.42)), true)
	for s: float in [-1.0, 1.0]:
		muelle.add_child(_caja_an(Vector3(0.2, 0.24, 17.0), "madera_osc", Vector3(s * 1.4, piso - 0.36, 0.2)), true)
		for i in 5:
			muelle.add_child(_tubo_an(0.17, 0.15, piso + (1.6 if i % 2 == 0 else 0.9), "madera_osc", Vector3(s * 1.62, -0.7, 8.0 - i * 3.9)), true)
	muelle.add_child(kit.solid(Vector3(3.2, piso, 17.0), Vector3(0, 0, 0.2)), true)
	_armazon_ao(muelle, 0, -3.0)
	_escalon_sn(0, 6.1, 0.0, piso + _cota(0, -3.0), 2.6)
	_escalon_sn(0, 6.7, 0.0, piso * 0.4 + _cota(0, -3.0), 2.6)
	# Las olas: tablas recortadas y pintadas, en rieles. Alguien las movía con una manija.
	for f in 4:
		for i in 6:
			var ola := Node3D.new()
			var al := 0.7 + 0.14 * ((i + f) % 3)
			ola.add_child(_caja_an(Vector3(2.9, al + 0.3, 0.12), "azulejo" if f % 2 else "indigo", Vector3(0, -0.3, 0)), true)
			ola.add_child(_tapa_an(0.62, 0.1, "agua" if i % 2 else "azulejo", Vector3(-0.6, al - 0.06, -0.05)), true)
			ola.add_child(_caja_an(Vector3(2.7, 0.08, 0.14), "cal", Vector3(0, al - 0.02, 0)), true)
			ola.add_child(kit.solid(Vector3(2.9, al, 0.2)), true)
			var x_ := -10.6 + i * 3.1 + 0.8 * (f % 2)
			if absf(x_) > 3.6:
				_armazon_ao(ola, x_, -7.6 - f * 2.5, 0.05 * (i - 2))
	pon("barca", -5.0, -3.6, 0.3, 1.0, 0.1)
	pon("barca", 6.2, -14.8, 2.2, 0.9, 0.1)
	# El faro: ladrillo a franjas, y arriba una lámpara que todavía busca barcos.
	var faro := Node3D.new()
	faro.add_child(_tubo_an(3.0, 2.7, 1.3, "piedra", Vector3(0, -0.8, 0)), true)
	for k in 5:
		faro.add_child(_tubo_an(2.2 - k * 0.2, 2.02 - k * 0.2, 2.0, "tela_roja" if k % 2 else "cal", Vector3(0, 0.48 + k * 1.98, 0)), true)
	faro.add_child(_tubo_an(1.1, 1.8, 0.5, "madera_osc", Vector3(0, 10.36, 0)), true)
	for i in 8:
		var a := i * TAU / 8.0
		faro.add_child(_tubo_an(0.04, 0.04, 0.9, "hierro", Vector3(cos(a) * 1.66, 10.8, sin(a) * 1.66)), true)
	faro.add_child(_pintar_an(_aro_pu(1.66, 0.05, "oro", Vector3(0, 11.7, 0), Vector3.ZERO), "hierro"), true)
	faro.add_child(_tubo_an(0.8, 0.8, 1.5, "vidrio_verde", Vector3(0, 10.84, 0)), true)
	faro.add_child(_tubo_an(0.34, 0.34, 0.8, "luz_calida", Vector3(0, 11.0, 0)), true)
	faro.add_child(_tubo_an(1.1, 0.06, 1.0, "teja", Vector3(0, 12.3, 0)), true)
	faro.add_child(_caja_an(Vector3(1.1, 2.0, 0.3), "madera_azul", Vector3(0, 0.46, -2.1)), true)
	for q: Array in [[3.4, 0.5], [7.4, -0.6]]:
		faro.add_child(_caja_an(Vector3(0.5, 0.9, 0.4), "hueco", Vector3(sin(q[1]) * 1.62, q[0], -cos(q[1]) * (1.82 - 0.08 * q[0]))), true)
	faro.add_child(kit.solid(Vector3(3.8, 10.0, 3.8)), true)
	_armazon_ao(faro, 11.6, 6.0, RegionKit.face(11.6, 6.0, 2, 8))
	brillo(11.6, 6.0, 11.4, 2.6, 18.0, Color("ffdf9c"))
	# Las sombrillas y las reposeras, en primera fila para ver llegar nada.
	for i in 4:
		var so := Node3D.new()
		so.add_child(_tubo_an(0.05, 0.05, 2.9, "madera_vieja", Vector3(0, -0.5, 0)), true)
		so.add_child(_tubo_an(1.5, 0.1, 0.6, ["tela_roja", "indigo", "tela_flor", "verde"][i], Vector3(0, 2.14, 0)), true)
		so.add_child(kit.solid(Vector3(0.3, 2.0, 0.3)), true)
		_armazon_ao(so, -14.0 + i * 2.9, 6.6 + 0.8 * (i % 2), 0.0)
		var re := Node3D.new()
		_sesgo_an(re, Vector3(0.7, 0.06, 1.1), "lienzo", Vector3(0, 0.34, -0.3), Vector3(0.12, 0, 0))
		_sesgo_an(re, Vector3(0.7, 0.06, 0.9), "lienzo", Vector3(0, 0.62, 0.5), Vector3(-0.85, 0, 0))
		for s: float in [-1.0, 1.0]:
			_palo_an(re, Vector3(s * 0.36, -0.1, -0.7), Vector3(s * 0.36, 0.6, 0.6), 0.06, "madera_osc")
			_palo_an(re, Vector3(s * 0.36, -0.1, 0.6), Vector3(s * 0.36, 0.5, -0.4), 0.06, "madera_osc")
		re.add_child(kit.solid(Vector3(0.8, 0.6, 1.5)), true)
		_armazon_ao(re, -12.8 + i * 2.9, 5.0 + 0.5 * (i % 2), 0.15 * (i - 1))
	var caseta := Node3D.new() # la capitanía: una casilla de tablas con ventanilla
	_bloque_an(caseta, Vector3(3.0, 2.8, 2.4), "madera_azul", Vector3(0, -0.3, 0))
	caseta.add_child(_caja_an(Vector3(3.5, 0.14, 2.9), "cal", Vector3(0, 2.48, 0)), true)
	caseta.add_child(_caja_an(Vector3(1.4, 0.9, 0.1), "hueco", Vector3(0, 1.1, -1.2)), true)
	caseta.add_child(_caja_an(Vector3(1.8, 0.1, 0.5), "madera_vieja", Vector3(0, 1.02, -1.4)), true)
	_letra_pr(caseta, "CAPITANÍA", Vector3(0, 2.24, -1.22), PI, 0.0036, Color("f6f0dc"))
	_armazon_ao(caseta, 5.0, 11.6, RegionKit.face(5.0, 11.6, 0, 6))
	var li := _dentro_ao(5.0, 11.6, RegionKit.face(5.0, 11.6, 0, 6), 0.0, -2.4)
	marca("libro_muelle", "libro_muelle", "obra", "Leer el libro de entradas y salidas", li.x, li.y, "Salidas: ninguna. Entradas: la ciudad, una vez, de lejos. «Hoy se la vio pasar por el este. Ayer por el este. Hace cuarenta años, por el norte. Señor capitán: creo que nos está dando la vuelta.»")
	_cartel_an("PROHIBIDO BAÑARSE\nSIN AGUA", Vector2(2.4, 0.9), -3.4, 9.6, 0.2, "tela_roja", 0.004)
	pon("mastil", 14.4, -5.0, 0.4, 0.8)
	inscripcion("olas", -4.0, 7.2, "Cartelito al lado de la manija", "Marea alta: 20 vueltas. Tormenta: 60. Los domingos, mar planchado, por los abuelos.")
	manada("an_jerbos_m", ["jerbo_balde"], 4, 17.6, -11.0, 2.0)
	manada("an_fuentes_m", ["fuente_cansada"], 2, -18.4, -4.4, 2.0)
	manada("an_termitas_m", ["termita_viga"], 3, 1.6, -20.0, 2.0)
	recurso("madera", -16.0, 13.0)
	recurso("esencia", 18.8, 3.0)
	cofre(premio(2), 0.0, -10.2, 0.0, piso - _cota(0.0, -10.2) + _cota(0.0, -3.0))
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 8, 20.0, 23.0, 0.8, 1.2)
	zona_mision("an_mar", "El Mar de Mentira", 22.0)

func an_trastos() -> void:
	giro = 0.35
	# La Loma de los Trastos: todo lo que alguien dijo que volvía a buscar.
	_sin_pasto(0, 0, 10.0)
	_monton_an(0, 0.6, 15.0, 1.6, 12.0, "arena", 0.4)
	var loma := Node3D.new()
	# Los roperos, apilados como libros.
	for q: Array in [[-3.4, 0.4, 0.0, 0.1, 0.3], [-1.2, 1.0, 1.2, -0.14, -0.4], [2.6, 0.5, 0.6, 0.2, 1.2], [0.4, 1.35, -0.9, 0.06, 0.1]]:
		var ro := Node3D.new()
		ro.position = Vector3(q[0], q[1], q[2])
		ro.rotation = Vector3(0.05, q[4], q[3])
		ro.add_child(_caja_an(Vector3(1.7, 2.2, 0.8), "madera_vieja" if q[0] < 0.0 else "madera_osc"), true)
		ro.add_child(_caja_an(Vector3(1.9, 0.14, 0.94), "madera_osc", Vector3(0, 2.18, 0)), true)
		for s: float in [-1.0, 1.0]:
			ro.add_child(_caja_an(Vector3(0.76, 1.9, 0.06), "madera_azul" if q[1] > 0.9 else "regla_madera", Vector3(s * 0.41, 0.14, -0.41)), true)
			ro.add_child(_tubo_an(0.03, 0.03, 0.16, "bronce", Vector3(s * 0.1, 1.05, -0.46)), true)
		loma.add_child(ro, true)
	# Una cama parada, un reloj sin hora, un baúl, colchones.
	for q: Array in [[Vector3(4.6, 1.0, -1.6), Vector3(1.25, 0.5, 0.1)], [Vector3(-5.4, 0.9, 2.2), Vector3(0.12, 1.0, 0.1)]]:
		var ca := Node3D.new()
		ca.position = q[0]
		ca.rotation = q[1]
		ca.add_child(_caja_an(Vector3(1.2, 0.2, 2.1), "madera_osc"), true)
		ca.add_child(_caja_an(Vector3(1.1, 0.24, 2.0), "lienzo", Vector3(0, 0.18, 0)), true)
		for s: float in [-1.0, 1.0]:
			ca.add_child(_caja_an(Vector3(1.2, 1.0 if s > 0.0 else 0.6, 0.1), "madera_vieja", Vector3(0, 0, s * 1.05)), true)
		loma.add_child(ca, true)
	var reloj := Node3D.new()
	reloj.position = Vector3(-0.4, 1.0, -2.8)
	reloj.rotation = Vector3(0.14, 0.2, -0.2)
	reloj.add_child(_caja_an(Vector3(0.7, 2.6, 0.5), "madera_osc"), true)
	reloj.add_child(_tapa_an(0.3, 0.06, "cal", Vector3(0, 2.14, -0.31)), true)
	_sesgo_an(reloj, Vector3(0.04, 0.24, 0.03), "negro", Vector3(0.04, 2.24, -0.33), Vector3(0, 0, -0.4))
	reloj.add_child(_caja_an(Vector3(0.4, 1.2, 0.04), "hueco", Vector3(0, 0.4, -0.26)), true)
	reloj.add_child(_tapa_an(0.13, 0.03, "bronce", Vector3(0.05, 0.7, -0.3)), true)
	loma.add_child(reloj, true)
	for i in 7: # marcos, tablas y patas asomando
		_sesgo_an(loma, Vector3(0.12, 2.0 + 0.2 * (i % 3), 0.12), "madera_osc" if i % 2 else "madera_vieja", Vector3(cos(i * 0.9) * 4.4, 1.0, sin(i * 0.9) * 3.4), Vector3(0.6 * sin(i * 0.9), 0, -0.6 * cos(i * 0.9)))
	loma.add_child(kit.solid(Vector3(9.0, 2.0, 6.4)), true)
	loma.add_child(kit.solid(Vector3(5.0, 4.0, 3.6)), true)
	_armazon_ao(loma, 0, 0)
	var mece := Node3D.new() # la mecedora buena: arriba de todo, mirando para el lado de la Calle Larga 14
	for s: float in [-1.0, 1.0]:
		for k in 3:
			_sesgo_an(mece, Vector3(0.08, 0.08, 0.56), "madera_osc", Vector3(s * 0.32, 0.07 + 0.05 * absf(k - 1.0), (k - 1) * 0.5), Vector3((1 - k) * 0.2, 0, 0))
		for z_: float in [-0.28, 0.3]:
			mece.add_child(_caja_an(Vector3(0.07, 0.5, 0.07), "madera_vieja", Vector3(s * 0.32, 0.08, z_)), true)
		mece.add_child(_caja_an(Vector3(0.09, 0.06, 0.8), "madera_vieja", Vector3(s * 0.34, 0.84, 0)), true)
		mece.add_child(_caja_an(Vector3(0.06, 0.34, 0.06), "madera_vieja", Vector3(s * 0.34, 0.52, -0.32)), true)
	mece.add_child(_caja_an(Vector3(0.72, 0.08, 0.74), "paja", Vector3(0, 0.52, 0)), true)
	_sesgo_an(mece, Vector3(0.7, 1.1, 0.08), "tela_flor", Vector3(0, 1.06, 0.42), Vector3(0.16, 0, 0))
	mece.add_child(kit.solid(Vector3(0.8, 1.2, 1.0)), true)
	_armazon_ao(mece, 8.6, -7.0, RegionKit.face(8.6, -7.0, 20, 10), -0.02)
	marca("mecedora_buena", "mecedora_buena", "obra", "Cargar la mecedora de Quiteria", 7.4, -8.2, "En el respaldo hay un nombre bordado y una mancha de té. Esta no se levantó con las otras. Estaba esperando a alguien en particular.")
	# Lo que la gente dejó prolijo, con cartelito, para que el dueño lo encuentre rápido.
	var i_t := 0
	for q: Array in [[-9.0, -5.6, 0.6, "«De los Paredes. Volvemos el jueves.» No dice de qué año."], [-10.4, 4.6, 2.0, "Una caja de botones ordenados por color. Falta el azul entero."], [6.4, 9.0, 3.4, "Un tacho con un cardón seco. Las raíces salieron por abajo y caminaron un poco."]]:
		i_t += 1
		var ba := Node3D.new()
		_bloque_an(ba, Vector3(1.3, 0.7, 0.8), "madera_azul" if i_t % 2 else "teja_osc", Vector3(0, -0.05, 0))
		ba.add_child(_rollo_an(0.38, 1.28, "madera_vieja", Vector3(0, 0.62, 0)), true)
		ba.add_child(_caja_an(Vector3(0.2, 0.24, 0.06), "bronce", Vector3(0, 0.46, -0.42)), true)
		_sesgo_an(ba, Vector3(0.5, 0.3, 0.02), "lienzo", Vector3(0.3, 0.44, -0.42), Vector3(0, 0, 0.1))
		_armazon_ao(ba, q[0], q[1], q[2])
		var fr := _dentro_ao(q[0], q[1], q[2], 0.0, -1.4)
		marca("trasto_ajeno_%d" % i_t, "trasto_ajeno", "obra", "Leer el cartelito", fr.x, fr.y, q[3])
	for q: Array in [["silla", 5.6, -11.0, 0.4, 0.95], ["silla", 10.6, -3.6, 2.2, 0.95], ["baul", -6.6, 9.4, 1.0, 0.9], ["mesa", -11.6, -0.6, 0.8, 0.9], ["estanteria", 10.4, 4.2, 4.0, 0.9], ["rueda", -5.0, -9.6, 0.6, 0.9], ["olla", 3.2, 10.4, 0.2, 0.9]]:
		pon(q[0], q[1], q[2], q[3], q[4])
	_cartel_an("DEJE AQUÍ LO QUE\nVA A VOLVER A BUSCAR", Vector2(3.2, 0.9), -2.6, -12.4, 0.1, "madera_azul", 0.0036)
	_carretilla_an(-13.0, -9.0, 0.9, "puerta")
	farol(2.4, -12.0)
	inscripcion("trastos", -3.0, 11.0, "Cuadernito colgado de un ropero", "Regla de la Loma: nada está perdido, está antes. Nada está roto, está después.")
	manada("an_mecedoras_t", ["mecedora_dejada"], 4, 16.6, 6.0, 2.2)
	manada("an_cardones_t", ["cardon_maceta"], 2, -17.6, 5.6, 2.0)
	manada("an_termitas_t", ["termita_viga"], 2, 3.0, 19.0, 2.0)
	recurso("madera", 17.0, -9.4)
	recurso("madera", -13.8, 13.0)
	cofre(premio(2), -7.6, -1.6, 1.4)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 9, 20.0, 23.0, 0.8, 1.2)
	zona_mision("an_trastos", "La Loma de los Trastos", 22.0)

func an_corte() -> void:
	giro = -2.7
	# El Barrial: de acá sale lo que todavía no es ciudad. Gradas de greda, un pisadero redondo y el tendal de adobes al sol.
	_sin_pasto(-7, -4, 9.0)
	_sin_pasto(9, 4, 8.0)
	for f in 3: # las gradas donde se corta la greda, en media luna
		for i in 7 - f:
			var a := PI * 0.62 + (i + 0.5 * f) * 0.3
			var g := Node3D.new()
			_bloque_an(g, Vector3(2.9, 1.4 + f * 0.85, 1.9), ["barro_mojado", "cano_osc", "barro_seco"][f], Vector3(0, -0.8, 0))
			if (i + f) % 2 == 0:
				g.add_child(_caja_an(Vector3(2.5, 0.1, 1.5), "barro_mojado" if f else "cano_osc", Vector3(0.1, 0.58 + f * 0.85, 0)), true)
			_armazon_ao(g, -4.0 + cos(a) * (8.2 + f * 1.8), -3.0 + sin(a) * (8.2 + f * 1.8), -a + PI * 0.5)
	var charco := Node3D.new()
	charco.add_child(_tubo_an(4.4, 4.2, 0.4, "barro_mojado", Vector3(0, -0.33, 0)), true)
	charco.add_child(_tubo_an(2.9, 2.9, 0.1, "agua", Vector3(0.5, 0.02, 0.3)), true)
	_armazon_ao(charco, -5.4, -4.4)
	# La grúa de contrapeso: sube baldes de greda y baja albañiles.
	var grua := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_palo_an(grua, Vector3(s * 1.0, -0.4, 0.9), Vector3(0, 4.4, 0), 0.18, "madera_osc")
		_palo_an(grua, Vector3(s * 1.0, -0.4, -0.9), Vector3(0, 4.4, 0), 0.18, "madera_osc")
	_palo_an(grua, Vector3(-3.0, 3.4, 0), Vector3(4.6, 6.0, 0), 0.2, "madera_vieja")
	grua.add_child(_pintar_an(kit.boulder(Vector3(1.5, 1.4, 1.3), "paja", 5, Vector3(-3.0, 3.0, 0)), "piedra"), true)
	_palo_an(grua, Vector3(4.5, 5.9, 0), Vector3(4.5, 2.2, 0), 0.05, "soga")
	grua.add_child(_tubo_an(0.34, 0.46, 0.6, "madera_azul", Vector3(4.5, 1.66, 0)), true)
	grua.add_child(_tubo_an(0.42, 0.42, 0.06, "barro_mojado", Vector3(4.5, 2.2, 0)), true)
	grua.add_child(kit.solid(Vector3(1.8, 3.0, 1.6)), true)
	_armazon_ao(grua, -1.0, 3.4, 2.3)
	# El pisadero: una noria con dos ruedas de carro que dan vueltas sobre el barro.
	var noria := Node3D.new()
	noria.add_child(_tubo_an(3.5, 3.4, 0.6, "ladrillo", Vector3(0, -0.4, 0)), true)
	noria.add_child(_tubo_an(3.1, 3.1, 0.12, "barro_mojado", Vector3(0, 0.12, 0)), true)
	noria.add_child(_tubo_an(0.2, 0.16, 1.7, "madera_osc", Vector3(0, 0.1, 0)), true)
	noria.add_child(_rollo_an(0.11, 6.4, "madera_vieja", Vector3(0.6, 1.0, 0)), true)
	for s: float in [-1.0, 1.0]:
		noria.add_child(_pintar_an(_aro_pu(0.8, 0.12, "oro", Vector3(s * 1.8, 1.0, 0), Vector3(0, 0, PI * 0.5)), "madera_osc"), true)
		for k in 3:
			_sesgo_an(noria, Vector3(0.08, 1.56, 0.1), "madera_vieja", Vector3(s * 1.8, 1.0, 0), Vector3(k * PI / 3.0, 0, 0))
	noria.add_child(kit.solid(Vector3(4.6, 1.4, 4.6)), true)
	_armazon_ao(noria, 9.6, -7.4, 0.6)
	# El tendal: adobes de canto, en damero. Los de la punta ya tienen huellas de alguien apurado.
	for f in 5:
		var hilera := Node3D.new()
		for i in 8:
			hilera.add_child(_caja_an(Vector3(0.62, 0.32, 0.3), "barro_seco" if f > 1 else "barro_mojado", Vector3(-3.6 + i * 1.02 + 0.3 * (f % 2), -0.06, 0)), true)
		hilera.add_child(kit.solid(Vector3(8.0, 0.3, 0.3), Vector3(0, -0.06, 0)), true)
		_armazon_ao(hilera, 9.6, 3.0 + f * 1.5, 0.06)
	for q: Array in [[4.0, 9.8, 0.3, 5, 1], [15.0, 6.2, 1.1, 4, 0], [14.4, 1.2, 0.2, 3, 2]]:
		var pila := Node3D.new()
		_pila_an(pila, Vector3(0, -0.12, 0), 0.0, q[3], q[4], "barro_seco")
		_armazon_ao(pila, q[0], q[1], q[2])
	var i_b := 0
	for q: Array in [[-9.6, -0.8, "Greda roja, sin piedras. Huele a lluvia de otro siglo."], [-8.4, -7.0, "Greda gris. Se pega a los dedos y no se quiere ir."], [-2.6, -10.0, "Greda blanca, casi cal. La que usan para las esquinas."]]:
		i_b += 1
		var ta := Node3D.new()
		ta.add_child(_pintar_an(kit.boulder(Vector3(1.3, 0.9, 1.1), "paja", i_b), ["cano", "mezcla", "cal_vieja"][i_b - 1]), true)
		_palo_an(ta, Vector3(0.1, 0.2, 0), Vector3(0.5, 1.5, 0.2), 0.05, "madera_osc")
		_armazon_ao(ta, q[0] + 0.8, q[1] + 0.6)
		marca("greda_buena_%d" % i_b, "greda_buena", "obra", "Sacar un pan de greda", q[0], q[1], q[2])
	_carretilla_an(4.0, -3.0, 2.0, "")
	pon("costal", 13.6, -3.0, 0.3)
	pon("costal", 14.4, -2.2, 1.3)
	_cartel_an("PISE FUERTE:\nESTO ES SU CASA", Vector2(2.6, 0.9), 4.6, -12.6, 0.3, "teja_osc", 0.004)
	farol(3.2, 6.4)
	inscripcion("barrial", 6.4, 1.0, "Escrito con el dedo en un adobe", "Este va para la casa 14 ½. Que le toque pared de cocina, que es la que más escucha.")
	manada("an_lombrices_k", ["lombriz_desague"], 3, -18.4, -4.0, 2.2)
	manada("an_hormigueros_k", ["hormiguero_rodillo"], 2, 17.6, 11.0, 2.0)
	manada("an_zarandas_k", ["zaranda_hambrienta"], 3, 6.0, -19.4, 2.0)
	recurso("mineral", -10.4, 12.4)
	recurso("mineral", 18.8, -10.8)
	cofre(premio(2), -6.6, -9.6 + 1.0, 0.8)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 9, 20.0, 23.0, 0.8, 1.3)
	zona_mision("an_corte", "El Barrial", 22.0)

func an_horno() -> void:
	giro = 1.75
	# El Horno Viejo: el único edificio que la ciudad deja donde está, porque nadie quiso cargarlo prendido.
	_sin_pasto(0, 0, 11.0)
	var horno := Node3D.new()
	horno.add_child(_tubo_an(4.9, 4.6, 1.2, "piedra", Vector3(0, -0.7, 0)), true)
	for q: Array in [[4.3, 4.1, 0.46, "ladrillo"], [4.1, 3.6, 1.5, "teja_osc"], [3.6, 2.9, 2.54, "ladrillo"], [2.9, 1.9, 3.58, "teja_osc"], [1.9, 1.2, 4.62, "ladrillo"]]:
		horno.add_child(_tubo_an(q[0], q[1], 1.08, q[3], Vector3(0, q[2], 0)), true)
	horno.add_child(_tubo_an(1.1, 0.8, 2.6, "cano_osc", Vector3(0, 5.66, 0)), true)
	horno.add_child(_tubo_an(1.0, 1.0, 0.26, "hierro", Vector3(0, 7.9, 0)), true)
	for i in 4: # cuatro bocas, y en todas hay fuego
		var a := i * PI * 0.5
		var boca := Node3D.new()
		boca.rotation.y = a
		boca.add_child(_caja_an(Vector3(2.0, 1.2, 1.4), "ladrillo", Vector3(0, 0.3, -3.9)), true)
		boca.add_child(_tapa_an(1.0, 1.4, "ladrillo", Vector3(0, 1.5, -4.6)), true)
		boca.add_child(_caja_an(Vector3(1.2, 1.1, 0.08), "brasa", Vector3(0, 0.4, -4.6)), true)
		boca.add_child(_tapa_an(0.6, 0.08, "brasa", Vector3(0, 1.5, -4.65)), true)
		boca.add_child(_caja_an(Vector3(1.4, 0.12, 0.5), "hierro", Vector3(0, 0.36, -4.8)), true)
		horno.add_child(boca, true)
	for i in 2:
		var ch := kit.solid(Vector3(7.8, 4.0, 7.8))
		ch.rotation.y = i * PI * 0.25
		horno.add_child(ch, true)
	_armazon_ao(horno, 0, 0, 0.3)
	humo(0, 0, 8.2, 34, 1.6)
	brillo(0, -6.0, 1.4, 2.4, 9.0, Color("ff9a4a"))
	brillo(0, 6.0, 1.4, 2.0, 9.0, Color("ff9a4a"))
	# El galpón: techo de cañas y todo lo que espera turno.
	var galpon := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for i in 3:
			galpon.add_child(_tubo_an(0.14, 0.11, 3.5 + 0.8 * (s + 1.0) * 0.5, "madera_osc", Vector3((i - 1) * 3.6, -0.6, s * 1.9)), true)
			galpon.add_child(kit.solid(Vector3(0.3, 2.4, 0.3), Vector3((i - 1) * 3.6, 0, s * 1.9)), true)
		galpon.add_child(_caja_an(Vector3(7.8, 0.18, 0.18), "madera_osc", Vector3(0, 2.84 + 0.8 * (s + 1.0) * 0.5, s * 1.9)), true)
	_sesgo_an(galpon, Vector3(8.6, 0.16, 5.4), "paja", Vector3(0, 3.5, 0), Vector3(-0.206, 0, 0))
	for i in 4:
		_pila_an(galpon, Vector3(-2.7 + i * 1.8, -0.1, 0.9), 0.0, 6 - i, i % 3)
	_armazon_ao(galpon, -11.0, 3.6, RegionKit.face(-11.0, 3.6, -2, -2))
	# El nido del hornero: la envidia de Rosendo. Está mejor hecho que el horno, y lo sabe.
	var nido := Node3D.new()
	nido.add_child(_tubo_an(0.26, 0.2, 3.6, "madera_osc", Vector3(0, -0.6, 0)), true)
	nido.add_child(_tubo_an(0.9, 1.0, 0.24, "madera_vieja", Vector3(0, 2.9, 0)), true)
	for q: Array in [[1.0, 1.24, 0.5, 3.1], [1.24, 1.16, 0.6, 3.58], [1.16, 0.74, 0.5, 4.16], [0.74, 0.1, 0.34, 4.64]]:
		nido.add_child(_tubo_an(q[0], q[1], q[2], "barro_seco" if q[3] < 4.0 else "cano", Vector3(0, q[3], 0)), true)
	nido.add_child(_tapa_an(0.44, 0.2, "hueco", Vector3(0.2, 3.8, -1.22)), true)
	nido.add_child(kit.solid(Vector3(0.6, 4.0, 0.6)), true)
	_armazon_ao(nido, 9.4, 7.0, RegionKit.face(9.4, 7.0, 4, 2))
	marca("nido_hornero", "nido_hornero", "obra", "Mirar cómo está hecho el nido", 7.6, 5.4, "Barro, paja y paciencia: una pared curva adentro de otra pared curva, para que el viento se pierda. Ni una regla. Ni un plano. Ni un ángulo recto.")
	# El patio de enfriar, con los ladrillos que salieron con visita.
	var i_h := 0
	for q: Array in [[7.4, -6.4, "Una patita de fénec, bien marcada. Cruzó corriendo cuando el barro estaba fresco."], [10.4, -2.6, "Un pie de chico, descalzo. Al lado, el del que lo corría."], [4.6, -9.8, "Una huella de rueda. Va para adelante y, dos ladrillos después, vuelve."]]:
		i_h += 1
		var ca := Node3D.new()
		for i in 3:
			for j in 3:
				ca.add_child(_caja_an(Vector3(0.6, 0.28, 0.34), "ladrillo" if (i + j) % 2 else "teja_viva", Vector3((i - 1) * 0.68, -0.08, (j - 1) * 0.44)), true)
		ca.add_child(_caja_an(Vector3(0.18, 0.03, 0.22), "teja_osc", Vector3(0.05, 0.195, 0.02)), true)
		_armazon_ao(ca, q[0], q[1], i_h * 0.6)
		marca("ladrillo_pisado_%d" % i_h, "ladrillo_pisado", "obra", "Apartar el ladrillo pisado", q[0] - 1.3, q[1] - 0.9, q[2])
	pon("lena", -6.8, -7.2, 0.6)
	pon("lena", -8.6, -5.8, 0.9)
	pon("barril", -6.4, 6.6, 0.1, 0.95)
	pon("banco_carpintero", -10.0, -2.6, 1.3)
	_carretilla_an(-4.6, -9.4, 2.6, "ladrillos")
	_cartel_an("HOY SE HORNEA.\nAYER TAMBIÉN.", Vector2(2.6, 0.9), 2.0, -11.6, 0.1, "teja_osc", 0.004)
	farol(-3.4, 9.6)
	inscripcion("horno", 4.4, 9.8, "Ladrillo clavado en la puerta del patio", "No se fía, no se presta, no se apura. Si sale torcido, se pone igual: la ciudad ya lo va a enderezar.")
	for q: Array in [["parada_rosendo1", 1.4, -6.8, 0.0, 0.0], ["parada_rosendo2", -8.6, 0.8, -11.0, 3.6], ["parada_rosendo3", 5.4, 3.0, 9.4, 7.0], ["parada_rosendo4", -6.6, -4.6, -6.8, -7.2], ["parada_rosendo5", 4.6, -5.2, 7.4, -6.4]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("rosendo", 0.4, -8.2)
	manada("an_horneros_h", ["hornero_nido"], 3, -2.0, 20.0, 1.8)
	manada("an_cales_h", ["cal_viva"], 3, 16.6, 14.0, 1.8)
	manada("an_bateas_h", ["batea_revuelta"], 2, 20.0, -9.0, 1.6)
	recurso("madera", -16.4, -8.6)
	recurso("mineral", -13.0, 15.0)
	cofre(premio(2), -12.4, 6.6, 2.4)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 8, 18.0, 21.0, 0.8, 1.2)
	zona_mision("an_horno", "El Horno Viejo", 20.0)

func an_cordel() -> void:
	giro = -0.2
	# El Tendido: las estacas que marcan por dónde va a ir la ciudad. De a una parecen derechas; de arriba, no.
	var tendido := Node3D.new()
	var antes_ := Vector3.ZERO
	var i_e := 0
	for i in 9:
		var t := -1.0 + i * 0.25
		var p_ := Vector2(17.0 * t, -9.0 + 7.4 * t * t) # la curva que nadie dibujó en el plano
		var y_ := _cota(p_.x, p_.y)
		var arriba := Vector3(p_.x, y_ + 1.5, p_.y)
		tendido.add_child(_caja_an(Vector3(0.16, 2.2, 0.16), "madera_vieja" if i % 2 else "madera_osc", Vector3(p_.x, y_ - 0.6, p_.y)), true)
		tendido.add_child(_caja_an(Vector3(0.24, 0.16, 0.24), "tela_roja", Vector3(p_.x, y_ + 1.56, p_.y)), true)
		tendido.add_child(_caja_an(Vector3(0.9, 0.3, 0.9), "cal", Vector3(p_.x, y_ - 0.24, p_.y)), true)
		if i > 0:
			_palo_an(tendido, antes_, arriba, 0.04, "tela_roja")
		antes_ = arriba
		if i % 2 == 0 and i < 8:
			i_e += 1
			marca("estaca_cordel_%d" % i_e, "estaca_cordel", "obra", "Leer la muesca de la estaca", p_.x, p_.y + 1.5, ["«Un dedo a la izquierda.» La letra es de Melitón.", "«Otro dedo a la izquierda. Nadie preguntó.»", "«Igual que papá. Igual que el abuelo. Un dedo.»", "Esta no tiene muesca. Tiene una raya de tiza que apunta a la ciudad, y atrás de la raya se ven unos ladrillos viejos asomando en la arena."][i_e - 1])
	_armazon_ao(tendido, 0, 0)
	# La mira: una torre de cañas para ver derecho.
	var mira := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			_palo_an(mira, Vector3(s * 1.6, -0.5, k * 1.6), Vector3(s * 1.1, 5.2, k * 1.1), 0.16, "madera_osc")
		_palo_an(mira, Vector3(s * 1.55, 0.2, -1.55), Vector3(s * 1.2, 4.2, 1.2), 0.07, "soga")
		_palo_an(mira, Vector3(-1.55, 0.2, s * 1.55), Vector3(1.2, 4.2, s * 1.2), 0.07, "soga")
	mira.add_child(_caja_an(Vector3(2.9, 0.14, 2.9), "madera_vieja", Vector3(0, 5.1, 0)), true)
	for s: float in [-1.0, 1.0]:
		mira.add_child(_caja_an(Vector3(2.9, 0.08, 0.08), "madera_osc", Vector3(0, 6.0, s * 1.4)), true)
		mira.add_child(_caja_an(Vector3(0.08, 0.08, 2.9), "madera_osc", Vector3(s * 1.4, 6.0, 0)), true)
		for k: float in [-1.0, 1.0]:
			mira.add_child(_caja_an(Vector3(0.1, 1.0, 0.1), "madera_osc", Vector3(s * 1.4, 5.1, k * 1.4)), true)
	mira.add_child(_tubo_an(0.07, 0.05, 1.3, "hierro", Vector3(0, 5.2, -0.8)), true)
	_palo_an(mira, Vector3(0, 6.5, -0.2), Vector3(0, 6.6, -1.6), 0.18, "bronce")
	for i in 11:
		mira.add_child(_caja_an(Vector3(0.6, 0.06, 0.08), "madera_vieja", Vector3(0, 0.3 + i * 0.45, 1.66 - i * 0.045)), true)
	for s: float in [-0.32, 0.32]:
		_palo_an(mira, Vector3(s, -0.3, 1.74), Vector3(s, 5.2, 1.16), 0.07, "madera_osc")
	mira.add_child(kit.solid(Vector3(3.0, 5.0, 3.0)), true)
	_armazon_ao(mira, 2.4, 5.6, 0.2)
	marca("mira_curva", "mira_curva", "obra", "Mirar el tendido desde el pie de la mira", 2.0, 2.2, "Con un ojo cerrado, las estacas dejan de ser una fila y son lo que son: un pedazo de rueda. Una rueda grandísima, con la ciudad en el borde.")
	# La mesa de Melitón: plomadas, jalones y un compás que esconde bajo la lona.
	var mesa := Node3D.new()
	mesa.add_child(_caja_an(Vector3(2.4, 0.1, 1.2), "regla_madera", Vector3(0, 0.82, 0)), true)
	for s: float in [-1.0, 1.0]:
		_palo_an(mesa, Vector3(s * 0.9, -0.2, 0.5), Vector3(s * 0.9, 0.84, -0.4), 0.09, "madera_osc")
		_palo_an(mesa, Vector3(s * 0.9, -0.2, -0.5), Vector3(s * 0.9, 0.84, 0.4), 0.09, "madera_osc")
	mesa.add_child(_caja_an(Vector3(1.3, 0.16, 0.9), "arpillera", Vector3(-0.4, 0.92, 0)), true)
	_palo_an(mesa, Vector3(0.5, 1.02, -0.3), Vector3(0.2, 0.98, 0.5), 0.05, "bronce")
	_palo_an(mesa, Vector3(0.5, 1.02, -0.3), Vector3(0.9, 0.98, 0.4), 0.05, "bronce")
	mesa.add_child(kit.solid(Vector3(2.4, 0.9, 1.2)), true)
	_armazon_ao(mesa, -7.4, 4.4, 0.4)
	for i in 5: # el atado de jalones, blanco y rojo
		var ja := Node3D.new()
		for k in 4:
			ja.add_child(_tubo_an(0.05, 0.05, 0.62, "tela_roja" if k % 2 else "cal", Vector3(0, -0.4 + k * 0.6, 0)), true)
		_armazon_ao(ja, 9.4 + 0.9 * i, 6.8 + 0.7 * (i % 2))
	for q: Array in [[-10.6, 0.4, 1.0], [7.6, -0.8, 0.3]]:
		var ov := Node3D.new() # ovillos de cordel del alto de una persona
		ov.add_child(_rollo_an(0.7, 0.9, "hilo", Vector3(0, 0.62, 0)), true)
		for s: float in [-1.0, 1.0]:
			ov.add_child(_rollo_an(0.86, 0.1, "madera_azul", Vector3(s * 0.5, 0.72, 0)), true)
		ov.add_child(kit.solid(Vector3(1.1, 1.5, 1.5)), true)
		_armazon_ao(ov, q[0], q[1], q[2])
	pon("tienda_lona", -4.4, 10.6, 2.8)
	fogata(-0.8, 10.8)
	farol(5.4, 1.4)
	_cartel_an("AL MAR: DERECHO", Vector2(2.6, 0.6), 0.4, -13.4, 0.0, "indigo", 0.0044)
	inscripcion("tendido", -9.4, 7.4, "Tapa de cuaderno de campo", "Oficio de cordelero: tensar, clavar, callar. (La última palabra la agregó otra mano.)")
	manada("an_teros_d", ["tero_estaca"], 4, 14.6, -11.0, 1.8)
	manada("an_saltamontes_d", ["saltamontes_escuadra"], 3, -15.0, -11.0, 1.6)
	manada("an_suricatas_d", ["suricata_nivel"], 3, 13.2, 13.0, 1.6)
	recurso("hierba", -16.6, 6.6)
	recurso("madera", 17.6, 3.4)
	cofre(premio(2), -6.6, 14.4, 0.6)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 7, 16.0, 19.5, 0.8, 1.2)
	zona_mision("an_cordel", "El Tendido", 19.0)


# --- El Vivero de Huecos (28–29, 23–24), Dimensión del Vacío ---
# Todo hueco del mundo (el pozo, el ojal, el ojo de la cerradura, el bolsillo) nació acá de semilla y se vendió con su borde puesto. Uno se plantó sin borde.

func _pintar_vh(mi: MeshInstance3D, color: String) -> MeshInstance3D:
	mi.material_override = VIVERO._material(color, VIVERO.LUCES, VIVERO.PINTURAS, "vivero_")
	return mi

func _caja_vh(size: Vector3, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	var c := _pintar_vh(kit.box(size, "madera_tabla", at), color)
	if size.length() < 1.6: # lo chico no se dibuja de lejos
		c.visibility_range_end = 70.0
	return c

## Caja que además frena.
func _bloque_vh(obra: Node3D, size: Vector3, color: String, at := Vector3.ZERO) -> void:
	obra.add_child(_caja_vh(size, color, at), true)
	obra.add_child(kit.solid(size, at), true)

func _tubo_vh(abajo: float, arriba: float, alto: float, color: String, at := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_vh(kit.cylinder(abajo, arriba, alto, "madera_tabla", at, 16), color)

## Tubo acostado a lo largo de X. `at` es su centro.
func _rollo_vh(r: float, largo: float, color: String, at: Vector3) -> MeshInstance3D:
	var c := _tubo_vh(r, r, largo, color, at + Vector3(largo * 0.5, 0, 0))
	c.rotation.z = PI * 0.5
	return c

## Tapa redonda parada: va de `at` hacia +Z.
func _tapa_vh(r: float, grueso: float, color: String, at: Vector3) -> MeshInstance3D:
	var c := _tubo_vh(r, r, grueso, color, at)
	c.rotation.x = PI * 0.5
	return c

## Aro de caño: acostado si no se lo gira.
func _aro_vh(r: float, grueso: float, color: String, at := Vector3.ZERO, gira := Vector3.ZERO) -> MeshInstance3D:
	return _pintar_vh(_aro_pu(r, grueso, "oro", at, gira), color)

## Pieza pintada y torcida: `at` es su centro.
func _sesgo_vh(obra: Node3D, size: Vector3, color: String, at: Vector3, gira: Vector3, choca := false) -> void:
	_sesgo_pm(obra, size, "madera_tabla", at, gira, choca)
	_pintar_vh(obra.get_child(-1).get_child(0) as MeshInstance3D, color)

## Palo, hilo o raíz entre dos puntos.
func _palo_vh(obra: Node3D, a: Vector3, b: Vector3, grueso: float, color: String) -> void:
	_soga_pm(obra, a, b, grueso)
	_pintar_vh(obra.get_child(-1) as MeshInstance3D, color)

## Montón de tierra o de lo que sea, enterrado hasta la mitad.
func _monton_vh(dx: float, dz: float, w: float, alto: float, d: float, color := "tierra_negra", rumbo := 0.0) -> void:
	_armazon_ao(_pintar_vh(kit.boulder(Vector3(w, alto * 2.0, d), "paja", int(absf(dx * 5.0 + dz * 11.0))), color), dx, dz, rumbo, -0.05)

## Etiqueta de vivero: una estaca y una chapa. El texto mira a -Z.
func _etiqueta_vh(texto: String, size: Vector2, dx: float, dz: float, rumbo: float, color := "cal", pixel := 0.0036) -> void:
	var c := Node3D.new()
	c.add_child(_caja_vh(Vector3(0.16, size.y + 1.5, 0.1), "madera_osc", Vector3(0, -0.6, 0.08)), true)
	c.add_child(_caja_vh(Vector3(size.x, size.y, 0.07), color, Vector3(0, 0.9, 0)), true)
	c.add_child(_caja_vh(Vector3(size.x + 0.12, 0.08, 0.12), "teja_osc", Vector3(0, 0.9 + size.y, 0)), true)
	c.add_child(kit.solid(Vector3(minf(size.x, 1.2), size.y + 0.9, 0.24)), true)
	_letra_pr(c, texto, Vector3(0, 0.9 + size.y * 0.5, -0.05), PI, pixel, Color("2c2030") if color == "cal" or color == "papel" else Color("f6f0dc"))
	_armazon_ao(c, dx, dz, rumbo)

## Ronda de piezas iguales alrededor de un centro, cada una de costado al radio. Va de la pieza `desde` hasta `hasta`, de `n` que darían la vuelta.
func _ronda_vh(obra: Node3D, r: float, n: int, size: Vector3, color: String, otro: String, alto: float, desde := 0, hasta := 0) -> void:
	for i in range(desde, hasta if hasta > 0 else n):
		var a := i * TAU / n
		var p_ := _caja_vh(size, color if i % 3 else otro, Vector3(cos(a) * r, alto, sin(a) * r))
		p_.rotation.y = -a - PI * 0.5
		obra.add_child(p_, true)

## Hueco acostado en el piso: el borde y lo que no hay adentro.
func _hueco_vh(obra: Node3D, r: float, at: Vector3, borde := "teja_viva", grueso := 0.06) -> void:
	obra.add_child(_tubo_vh(r, r, 0.03, "hueco", at), true)
	obra.add_child(_aro_vh(r, grueso, borde, at + Vector3(0, 0.03, 0)), true)

## Maceta de barro. Adentro crece un hueco, un brote o nada. `r` es el de la boca.
func _maceta_vh(obra: Node3D, at: Vector3, r: float, alto: float, crece := "hueco", color := "teja_viva") -> void:
	obra.add_child(_tubo_vh(r * 0.68, r * 0.94, alto * 0.8, color, at), true)
	obra.add_child(_tubo_vh(r * 1.06, r * 1.08, alto * 0.22, color, at + Vector3(0, alto * 0.78, 0)), true)
	obra.add_child(_tubo_vh(r * 0.92, r * 0.92, 0.03, "tierra_negra", at + Vector3(0, alto * 0.985, 0)), true)
	if crece == "hueco":
		_hueco_vh(obra, r * 0.48, at + Vector3(0, alto + 0.01, 0), "borde", r * 0.07)
	elif crece == "brote":
		for k in 3:
			var a := k * TAU / 3.0
			_palo_vh(obra, at + Vector3(0, alto, 0), at + Vector3(cos(a) * r * 0.7, alto + r * (1.3 + 0.3 * k), sin(a) * r * 0.7), r * 0.12, "brote")
			obra.add_child(_aro_vh(r * 0.26, r * 0.08, "borde", at + Vector3(cos(a) * r * 0.7, alto + r * (1.52 + 0.3 * k), sin(a) * r * 0.7), Vector3(PI * 0.5, a, 0)), true)

## Casa maceta: una maceta gigante dada vuelta. El humo sale por el agujero de abajo, que ahora es el de arriba. La puerta redonda mira a -Z.
func _casa_vh(r: float, alto: float, color: String, puerta: String, ventanas: Array, dx: float, dz: float, rumbo: float) -> void:
	var c := Node3D.new()
	c.add_child(_tubo_vh(r * 1.1, r * 1.08, alto * 0.24 + 0.6, color, Vector3(0, -0.6, 0)), true)
	c.add_child(_tubo_vh(r, r * 0.74, alto * 0.78, color, Vector3(0, alto * 0.22, 0)), true)
	c.add_child(_tubo_vh(r * 0.78, r * 0.76, 0.16, "teja_osc", Vector3(0, alto - 0.04, 0)), true)
	c.add_child(_tubo_vh(r * 0.18, r * 0.18, 0.05, "hueco", Vector3(0, alto + 0.1, 0)), true)
	c.add_child(_aro_vh(r * 0.2, 0.07, "lata", Vector3(0, alto + 0.14, 0)), true)
	for k in 2: # las marcas del torno
		c.add_child(_tubo_vh(r * (0.93 - 0.1 * k), r * (0.92 - 0.1 * k), 0.1, "teja_osc", Vector3(0, alto * (0.5 + 0.26 * k), 0)), true)
	var z_ := -r * 1.02
	_bloque_vh(c, Vector3(2.7, 2.6, 0.9), color, Vector3(0, -0.3, z_ + 0.12))
	c.add_child(_tapa_vh(1.32, 0.94, color, Vector3(0, 1.5, z_ - 0.36)), true)
	c.add_child(_tapa_vh(1.02, 0.1, "hueco", Vector3(0, 1.3, z_ - 0.42)), true)
	c.add_child(_aro_vh(1.08, 0.12, "madera_osc", Vector3(0, 1.3, z_ - 0.42), Vector3(PI * 0.5, 0, 0)), true)
	# La hoja, redonda, abierta contra la pared.
	var hoja := Node3D.new()
	hoja.position = Vector3(-1.1, 1.3, z_ - 0.4)
	hoja.rotation.y = 0.7
	hoja.add_child(_tapa_vh(1.0, 0.12, puerta, Vector3(-1.0, 0, -0.06)), true)
	hoja.add_child(_aro_vh(0.18, 0.05, "bronce", Vector3(-1.62, 0, -0.1), Vector3(PI * 0.5, 0, 0)), true)
	for s: float in [-0.5, 0.5]:
		hoja.add_child(_caja_vh(Vector3(1.6, 0.12, 0.05), "hierro", Vector3(-0.85, s, -0.1)), true)
	c.add_child(hoja, true)
	_bloque_vh(c, Vector3(2.0, 0.5, 0.8), "piedra", Vector3(0, -0.38, z_ - 0.7))
	for v: Array in ventanas: # [ángulo desde la puerta, alto, radio]
		var a: float = v[0]
		var y_: float = v[1]
		var rv: float = v[2]
		var ra := r * (1.0 - 0.26 * (y_ - alto * 0.22) / (alto * 0.78)) - 0.06
		var ojo := Node3D.new()
		ojo.position = Vector3(sin(a) * ra, y_, -cos(a) * ra)
		ojo.rotation.y = -a
		ojo.add_child(_tapa_vh(rv, 0.16, "llama", Vector3(0, 0, -0.12)), true)
		ojo.add_child(_aro_vh(rv, 0.09, "madera_osc", Vector3(0, 0, -0.12), Vector3(PI * 0.5, 0, 0)), true)
		ojo.add_child(_caja_vh(Vector3(rv * 2.0, 0.06, 0.06), "madera_osc", Vector3(0, -0.03, -0.16)), true)
		ojo.add_child(_caja_vh(Vector3(0.06, rv * 2.0, 0.06), "madera_osc", Vector3(0, -rv, -0.16)), true)
		c.add_child(ojo, true)
	c.add_child(kit.solid(Vector3(r * 1.75, alto, r * 1.75)), true)
	var chi := kit.solid(Vector3(r * 1.5, alto, r * 1.5))
	chi.rotation.y = PI * 0.25
	c.add_child(chi, true)
	_armazon_ao(c, dx, dz, rumbo)
	_sin_pasto(dx, dz, r + 1.0)

## Camino de tejas partidas.
func _caminito_vh(puntos: Array, ancho := 1.8) -> void:
	var k := 0
	for j in puntos.size() - 1:
		var a: Vector2 = puntos[j]
		var b: Vector2 = puntos[j + 1]
		var n := int(a.distance_to(b) / 1.25)
		for i in n:
			var q := a.lerp(b, (i + 0.5) / n)
			k += 1
			_armazon_ao(_caja_vh(Vector3(1.05, 0.5, ancho * (0.7 + 0.1 * (k * 5 % 4))), "teja_osc" if k * 3 % 5 < 2 else "teja_viva"), q.x, q.y, -(b - a).angle() + 0.09 * (k * 7 % 5 - 2), -0.44)

func vh_vivero() -> void:
	giro = 0.35
	for q: Vector2 in [Vector2(0, 0), Vector2(0, -14), Vector2(12, 0), Vector2(-12, 0), Vector2(0, 12)]:
		_sin_pasto(q.x, q.y, 7.0)
	# La Regadera: cuelga de tres palos y riega sola. Debajo, la pileta donde se prueban los huecos recién repicados.
	var rega := Node3D.new()
	for k in 3:
		var a := k * TAU / 3.0 + 0.5
		_palo_vh(rega, Vector3(cos(a) * 4.0, -0.6, sin(a) * 4.0), Vector3(cos(a) * -0.3, 7.8, sin(a) * -0.3), 0.3, "madera_osc")
		_palo_vh(rega, Vector3(cos(a) * 2.9, 1.8, sin(a) * 2.9), Vector3(cos(a + TAU / 3.0) * 2.9, 1.8, sin(a + TAU / 3.0) * 2.9), 0.12, "madera_vieja")
		var frena := kit.solid(Vector3(0.6, 2.2, 0.6), Vector3(cos(a) * 3.7, 0, sin(a) * 3.7))
		rega.add_child(frena, true)
	_palo_vh(rega, Vector3(0, 7.6, 0), Vector3(0, 5.9, 0), 0.1, "soga")
	rega.add_child(_aro_vh(0.74, 0.09, "esmalte_osc", Vector3(0, 5.25, 0), Vector3(PI * 0.5, 0, 0)), true)
	rega.add_child(_tubo_vh(1.05, 0.9, 1.7, "esmalte", Vector3(0, 3.5, 0)), true)
	rega.add_child(_tubo_vh(1.12, 1.12, 0.14, "esmalte_osc", Vector3(0, 3.44, 0)), true)
	rega.add_child(_tubo_vh(0.96, 0.96, 0.12, "esmalte_osc", Vector3(0, 5.14, 0)), true)
	_palo_vh(rega, Vector3(0.8, 3.9, 0), Vector3(2.3, 5.0, 0), 0.26, "esmalte")
	_sesgo_vh(rega, Vector3(0.24, 0.86, 0.86), "lata", Vector3(2.42, 5.08, 0), Vector3(0, 0, 0.63))
	rega.add_child(_aro_vh(0.7, 0.09, "esmalte_osc", Vector3(-1.05, 4.4, 0), Vector3(PI * 0.5, 0, 0)), true)
	for k in 4: # el chorro
		_palo_vh(rega, Vector3(2.5 + 0.05 * k, 4.95 + 0.1 * (k % 2), -0.27 + 0.18 * k), Vector3(1.5 + 0.35 * k, 0.5, -0.5 + 0.34 * k), 0.03, "ala")
	rega.add_child(_tubo_vh(2.1, 2.5, 0.75, "teja_viva", Vector3(1.4, -0.15, 0)), true)
	rega.add_child(_tubo_vh(2.62, 2.62, 0.2, "teja_osc", Vector3(1.4, 0.5, 0)), true)
	rega.add_child(_tubo_vh(2.3, 2.3, 0.04, "hueco", Vector3(1.4, 0.68, 0)), true)
	rega.add_child(_aro_vh(2.3, 0.07, "borde", Vector3(1.4, 0.7, 0)), true)
	rega.add_child(kit.solid(Vector3(4.2, 0.9, 4.2), Vector3(1.4, 0, 0)), true)
	_armazon_ao(rega, 0, 0)
	brillo(1.4, 0, 1.6, 1.8, 9.0, Color("a45cff"))
	# Las casas: macetas dadas vuelta. La más chica está acostada y es el galpón de las palas.
	_casa_vh(3.5, 5.2, "teja_viva", "esmalte", [[1.1, 2.4, 0.5], [-1.2, 2.6, 0.42], [2.6, 3.4, 0.36]], -15.0, -9.0, RegionKit.face(-15.0, -9.0, -2, -3))
	_casa_vh(2.8, 4.2, "loza_rosa", "indigo", [[1.3, 2.0, 0.44], [-2.0, 2.4, 0.36]], -17.4, 5.4, RegionKit.face(-17.4, 5.4, -3, 1))
	_casa_vh(3.2, 6.4, "teja_viva", "lona_verde", [[1.0, 2.3, 0.4], [-1.1, 3.6, 0.4], [1.9, 4.8, 0.32]], -7.6, 17.0, RegionKit.face(-7.6, 17.0, 0, 5))
	_casa_vh(3.8, 4.6, "teja_osc", "naranja", [[1.15, 2.2, 0.52], [-1.15, 2.2, 0.52], [3.1, 2.8, 0.4]], 11.4, 15.6, RegionKit.face(11.4, 15.6, 3, 4))
	humo(-15.0, -9.0, 5.3, 16, 0.5)
	humo(11.4, 15.6, 4.7, 16, 0.5)
	var galpon := Node3D.new()
	galpon.add_child(_tapa_vh(2.0, 3.8, "teja_viva", Vector3(0, 1.5, -1.6)), true)
	galpon.add_child(_tapa_vh(2.26, 0.9, "teja_osc", Vector3(0, 1.5, -2.4)), true)
	galpon.add_child(_tapa_vh(1.86, 0.1, "hueco", Vector3(0, 1.5, -2.45)), true)
	for k in 3:
		_palo_vh(galpon, Vector3(-1.2 + k * 1.1, -0.3, -2.9), Vector3(-1.0 + k * 0.9, 2.2 + 0.3 * (k % 2), -2.5), 0.08, "madera_vieja")
		galpon.add_child(_caja_vh(Vector3(0.36, 0.5, 0.06), "hierro", Vector3(-1.2 + k * 1.1, -0.16, -2.92)), true)
	galpon.add_child(kit.solid(Vector3(4.2, 3.4, 4.4), Vector3(0, 0, -0.2)), true)
	_armazon_ao(galpon, 19.6, -4.0, RegionKit.face(19.6, -4.0, 8, -4))
	# El Semillero: un mueble de cajoncitos del alto de un árbol. En cada uno hay un puñado de nada, clasificado.
	var semi := Node3D.new()
	_bloque_vh(semi, Vector3(6.6, 5.6, 1.5), "madera_osc", Vector3(0, -0.4, 0))
	semi.add_child(_caja_vh(Vector3(7.2, 0.24, 2.1), "madera_vieja", Vector3(0, 5.2, 0)), true)
	for i in 8:
		for j in 6:
			semi.add_child(_caja_vh(Vector3(0.68, 0.66, 0.1), ["madera_vieja", "cana_osc", "cana_clara"][(i * 2 + j * 3) % 3], Vector3(-2.8 + i * 0.8, 0.34 + j * 0.78, -0.8)), true)
			semi.add_child(_tapa_vh(0.09, 0.06, "bronce" if (i + j) % 4 else "borde", Vector3(-2.8 + i * 0.8, 0.67 + j * 0.78, -0.88)), true)
	for s: float in [-0.3, 0.3]:
		_palo_vh(semi, Vector3(1.7 + s, -0.2, -2.0), Vector3(1.7 + s, 5.3, -0.95), 0.1, "madera_vieja")
	for k in 9:
		semi.add_child(_caja_vh(Vector3(0.6, 0.06, 0.12), "madera_vieja", Vector3(1.7, 0.36 + k * 0.52, -1.93 + k * 0.1)), true)
	_armazon_ao(semi, 17.4, 6.4, RegionKit.face(17.4, 6.4, 4, 2))
	# La mesa de repicar da media vuelta a la plaza.
	var mesa := Node3D.new()
	for i in 6:
		var a := 2.05 + i * 0.36
		var tramo := Node3D.new()
		tramo.position = Vector3(cos(a) * 9.4, 0, sin(a) * 9.4)
		tramo.rotation.y = -a - PI * 0.5
		_bloque_vh(tramo, Vector3(3.3, 0.12, 1.1), "madera_vieja", Vector3(0, 0.84, 0))
		for s: float in [-1.0, 1.0]:
			tramo.add_child(_caja_vh(Vector3(0.14, 1.2, 0.9), "madera_osc", Vector3(s * 1.2, -0.34, 0)), true)
		for k in 3:
			_maceta_vh(tramo, Vector3(-1.0 + k, 0.96, 0.1 * (k % 2)), 0.26 + 0.05 * ((i + k) % 3), 0.4, "hueco" if (i + k) % 3 else "brote", "teja_viva" if k % 2 else "loza")
		mesa.add_child(tramo, true)
	_armazon_ao(mesa, 0, 0)
	# El taller de Jovita: un toldo, la mesa de coser y el costurero que habla.
	var taller := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			taller.add_child(_tubo_vh(0.09, 0.07, 3.3 - 0.3 * k, "madera_osc", Vector3(s * 2.5, -0.4, k * 1.8)), true)
	_sesgo_vh(taller, Vector3(5.8, 0.06, 4.6), "pollera", Vector3(0, 2.9, 0), Vector3(0.16, 0, 0))
	for k in 4: # el toldo tiene ojales en la orilla, y por cada uno pasa una cinta
		taller.add_child(_aro_vh(0.2, 0.05, "lana_roja", Vector3(-2.1 + k * 1.4, 2.5, 2.24), Vector3(0.16, 0, 0)), true)
	taller.add_child(_caja_vh(Vector3(2.9, 0.1, 1.3), "madera_vieja", Vector3(0, 0.84, 0.3)), true)
	for s: float in [-1.0, 1.0]:
		taller.add_child(_caja_vh(Vector3(0.14, 1.1, 1.1), "madera_osc", Vector3(s * 1.2, -0.24, 0.3)), true)
	taller.add_child(_caja_vh(Vector3(1.6, 0.06, 0.9), "indigo", Vector3(0.4, 0.94, 0.3)), true)
	for k in 3:
		taller.add_child(_rollo_vh(0.13, 0.3, ["lana_roja", "polen", "lana_verde"][k], Vector3(-1.1, 1.06, 0.0 + k * 0.32)), true)
	taller.add_child(kit.solid(Vector3(2.9, 0.95, 1.3), Vector3(0, 0, 0.3)), true)
	_armazon_ao(taller, 7.6, -12.0, RegionKit.face(7.6, -12.0, 2, -3))
	var cost := Node3D.new()
	_bloque_vh(cost, Vector3(1.3, 0.9, 0.8), "cana_osc", Vector3(0, -0.08, 0))
	cost.add_child(_caja_vh(Vector3(1.4, 0.1, 0.9), "madera_osc", Vector3(0, 0.82, 0)), true)
	cost.add_child(_caja_vh(Vector3(0.42, 0.56, 0.06), "bronce", Vector3(0, 0.16, -0.42)), true)
	cost.add_child(_tapa_vh(0.1, 0.05, "hueco", Vector3(0, 0.52, -0.46)), true)
	cost.add_child(_caja_vh(Vector3(0.08, 0.24, 0.05), "hueco", Vector3(0, 0.24, -0.44)), true)
	_armazon_ao(cost, 11.6, -9.6, RegionKit.face(11.6, -9.6, 3, -3))
	marca("costurero_jovita", "costurero_jovita", "obra", "Mirar la cerradura del costurero", 10.2, -8.5, "Del otro lado de la cerradura hay luz de farol, una mesa con un tatetí a medio jugar y una mano manchada de grasa que espera su turno.")
	# El mostrador de la entrada: muestras. Se pide por el borde, no por el agujero.
	var most := Node3D.new()
	_bloque_vh(most, Vector3(5.2, 1.5, 1.0), "madera_vieja", Vector3(0, -0.5, 0))
	most.add_child(_caja_vh(Vector3(5.5, 0.1, 1.3), "madera_osc", Vector3(0, 1.0, 0)), true)
	for k in 5:
		_maceta_vh(most, Vector3(-2.1 + k * 1.05, 1.1, 0), 0.34, 0.42, "hueco", ["loza", "teja_viva", "esmalte", "loza_rosa", "teja_osc"][k])
	_armazon_ao(most, 6.8, -20.6, RegionKit.face(6.8, -20.6, 3, -29))
	var arco := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_maceta_vh(arco, Vector3(s * 3.4, -0.2, 0), 1.0, 1.5, "nada", "teja_viva")
		arco.add_child(kit.solid(Vector3(1.8, 1.4, 1.8), Vector3(s * 3.4, 0, 0)), true)
	for i in 8: # una planta de aro que se dejó guiar
		var a := i * PI / 8.0
		var b := (i + 1) * PI / 8.0
		_palo_vh(arco, Vector3(cos(a) * 3.4, 1.2 + sin(a) * 3.8, 0), Vector3(cos(b) * 3.4, 1.2 + sin(b) * 3.8, 0), 0.24, "hoja_osc")
		if i % 2:
			arco.add_child(_aro_vh(0.34, 0.08, "borde", Vector3(cos(a) * 3.75, 1.2 + sin(a) * 4.15, 0), Vector3(PI * 0.5, 0, 0)), true)
	arco.add_child(_caja_vh(Vector3(3.9, 0.95, 0.12), "cal", Vector3(0, 3.7, -0.1)), true)
	for s: float in [-1.5, 1.5]:
		_palo_vh(arco, Vector3(s, 4.6, -0.06), Vector3(s, 4.75, 0), 0.06, "soga")
	_letra_pr(arco, "VIVERO DE HUECOS\nSE VENDEN CON BORDE", Vector3(0, 4.18, -0.18), PI, 0.0052, Color("2c2030"))
	_armazon_ao(arco, 0, -26.4)
	_caminito_vh([Vector2(0, -26), Vector2(-0.6, -14), Vector2(0.6, -5.4)], 2.2)
	_caminito_vh([Vector2(-5.0, -2.6), Vector2(-10.4, -6.2)])
	_caminito_vh([Vector2(3.0, 5.0), Vector2(8.6, 10.6)])
	# El banco de Bernarda, de espaldas a la plaza. Mira para el lado del invernadero grande.
	var banco := Node3D.new()
	_bloque_vh(banco, Vector3(2.4, 0.12, 0.7), "madera_vieja", Vector3(0, 0.44, 0))
	banco.add_child(_caja_vh(Vector3(2.4, 0.6, 0.1), "madera_vieja", Vector3(0, 0.66, 0.36)), true)
	for s: float in [-1.0, 1.0]:
		banco.add_child(_caja_vh(Vector3(0.14, 1.5, 0.76), "madera_osc", Vector3(s * 1.0, -0.36, 0.04)), true)
	_maceta_vh(banco, Vector3(1.9, -0.05, 0.1), 0.4, 0.6, "nada", "loza")
	_armazon_ao(banco, -7.6, -19.0, 0.0)
	pon("carro", 15.6, -14.6, 2.0)
	pon("herramientas", 15.8, -1.0, 1.2)
	pon("costal", 13.6, 3.6, 0.4)
	pon("costal", 13.0, 4.7, 1.9, 0.9)
	farol(-3.4, -9.6)
	farol(6.0, 6.6)
	farol(-10.6, 2.2)
	farol(3.2, -23.4)
	inscripcion("reglas", 3.4, -17.0, "Reglamento, pintado en una maceta", "1. Ningún hueco sale sin borde. 2. Un hueco sin borde no es un hueco: es algo que falta. 3. No se riega de noche. 4. (Tachado.) 4. No se planta por tristeza.")
	for q: Array in [["parada_bernarda1", -7.6, -20.2, -7.6, -30.0], ["parada_bernarda2", -5.4, 5.0, -4.3, 8.4], ["parada_bernarda3", 13.4, 7.4, 17.4, 6.4], ["parada_bernarda4", -10.2, -7.6, -15.0, -9.0], ["parada_bernarda5", -1.8, -23.0, 0.0, -30.0],
			["parada_jovita1", 7.2, -10.2, 7.8, -13.0], ["parada_jovita2", 4.6, -18.4, 6.8, -20.6], ["parada_jovita3", -12.2, 4.2, -17.4, 5.4], ["parada_jovita4", 3.6, 2.8, 1.4, 0.0], ["parada_jovita5", 9.6, -6.6, 11.6, -9.6],
			["parada_evelio1", -7.6, -1.0, -10.0, -0.6], ["parada_evelio2", 14.6, -4.0, 19.6, -4.0], ["parada_evelio3", 12.8, 9.8, 17.4, 6.4], ["parada_evelio4", -4.4, 11.4, -7.6, 17.0], ["parada_evelio5", 0.6, -12.0, 0.0, 0.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("bernarda", -9.4, -21.4)
	_vecino("jovita", 5.2, -9.0)
	_vecino("evelio", -6.2, 1.6)
	manada("vh_chanchas_v", ["chancha_alcancia"], 2, 24.0, -17.5, 1.6)
	manada("vh_vizcachas_v", ["vizcacha_cuevera"], 3, -25.4, 14.0, 1.8)
	recurso("hierba", 22.4, 15.0)
	recurso("esencia", -23.6, -14.0)
	cofre(premio(1), 23.0, 1.6, RegionKit.face(23.0, 1.6, 10, 0))
	plantas(["roca_f", "roca_e"], 6, 26.0, 29.0, 0.7, 1.0)
	zona_mision("vh_vivero", "El Vivero de Huecos", 30.0)

func vh_almacigos() -> void:
	giro = -0.6
	# Seis camas en espiga. En cada una, el mismo hueco a distinta edad: los de adelante, para vender; los del fondo, para esperar.
	var i_c := 0
	for q: Array in [[-10.4, -8.6, 0.5, "ojal", "OJALES"], [-2.6, -12.6, 0.5, "bolsillo", "BOLSILLOS"], [-12.6, 2.2, 0.5, "cerradura", "CERRADURAS"], [-4.4, -2.0, 0.5, "pozo", "POZOS\n(NO REGAR)"], [3.6, -6.2, 0.5, "madriguera", "MADRIGUERAS"], [-6.0, 9.2, 0.5, "bostezo", "BOSTEZOS\n(CONTAGIAN)"]]:
		i_c += 1
		var c := Node3D.new()
		c.add_child(_caja_vh(Vector3(5.6, 0.9, 2.0), "tierra_negra", Vector3(0, -0.52, 0)), true)
		for s: float in [-1.0, 1.0]:
			c.add_child(_caja_vh(Vector3(5.9, 1.05, 0.14), "madera_vieja", Vector3(0, -0.52, s * 1.05)), true)
			c.add_child(_caja_vh(Vector3(0.14, 1.05, 2.1), "madera_osc", Vector3(s * 2.9, -0.52, 0)), true)
		c.add_child(kit.solid(Vector3(5.9, 0.5, 2.2)), true)
		for i in 5:
			for j in 2:
				var at := Vector3(-2.1 + i * 1.05, 0.38, -0.46 + j * 0.92)
				var t := 0.5 + 0.1 * i # crecen a lo largo de la cama
				match q[3]:
					"ojal":
						c.add_child(_caja_vh(Vector3(0.62 * t, 0.03, 0.12), "hueco", at), true)
						c.add_child(_caja_vh(Vector3(0.74 * t, 0.02, 0.24), ["lana_roja", "polen", "lana_verde"][(i + j) % 3], at), true)
					"bolsillo":
						c.add_child(_caja_vh(Vector3(0.62 * t, 0.7 * t, 0.16), "indigo" if (i + j) % 2 else "arpillera", at + Vector3(0, -0.1, 0)), true)
						c.add_child(_caja_vh(Vector3(0.5 * t, 0.03, 0.09), "hueco", at + Vector3(0, 0.7 * t - 0.11, 0)), true)
					"cerradura":
						c.add_child(_caja_vh(Vector3(0.44 * t, 0.8 * t, 0.08), "bronce" if j else "lata", at + Vector3(0, -0.1, 0)), true)
						c.add_child(_tapa_vh(0.09 * t, 0.04, "hueco", at + Vector3(0, 0.5 * t - 0.1, -0.06)), true)
						c.add_child(_caja_vh(Vector3(0.07 * t, 0.24 * t, 0.04), "hueco", at + Vector3(0, 0.24 * t - 0.1, -0.04)), true)
					"pozo":
						c.add_child(_tubo_vh(0.36 * t, 0.36 * t, 0.36 * t, "piedra", at + Vector3(0, -0.05, 0)), true)
						c.add_child(_tubo_vh(0.26 * t, 0.26 * t, 0.03, "hueco", at + Vector3(0, 0.36 * t - 0.06, 0)), true)
					"madriguera":
						_sesgo_vh(c, Vector3(0.8 * t, 0.46 * t, 0.8 * t), "musgo", at + Vector3(0, 0.02, 0.06), Vector3(-0.35, 0.3 * i, 0))
						c.add_child(_tapa_vh(0.17 * t, 0.1, "hueco", at + Vector3(0, 0.14 * t, -0.46 * t)), true)
					_:
						c.add_child(_aro_vh(0.24 * t, 0.07 * t, "rosado", at + Vector3(0, 0.05, 0)), true)
						c.add_child(_tubo_vh(0.22 * t, 0.22 * t, 0.04, "hueco", at + Vector3(0, 0.0, 0)), true)
		_armazon_ao(c, q[0], q[1], q[2])
		var cartel := _dentro_ao(q[0], q[1], q[2], -3.7, -0.8)
		_etiqueta_vh(q[4], Vector2(1.5, 0.6), cartel.x, cartel.y, q[2], "cal", 0.0028)
	# La media sombra, sobre los que se queman.
	var sombra := Node3D.new()
	for s: float in [-1.0, 1.0]:
		for k in 3:
			sombra.add_child(_tubo_vh(0.09, 0.07, 3.4, "madera_osc", Vector3((k - 1) * 3.6, -0.5, s * 2.2)), true)
		_palo_vh(sombra, Vector3(-4.0, 2.86, s * 2.2), Vector3(4.0, 2.86, s * 2.2), 0.08, "soga")
	for k in 4:
		_sesgo_vh(sombra, Vector3(1.7, 0.04, 4.7), "lona_verde" if k % 2 else "arpillera", Vector3(-3.0 + k * 2.0, 2.9, 0), Vector3(0, 0, 0.05 - 0.1 * (k % 2)))
	_armazon_ao(sombra, -4.4, -2.0, 0.5)
	# El tanque de agua oscura, con su manguera.
	var tanque := Node3D.new()
	for k in 4:
		var a := k * TAU / 4.0 + 0.4
		_palo_vh(tanque, Vector3(cos(a) * 1.5, -0.5, sin(a) * 1.5), Vector3(cos(a) * 1.1, 3.0, sin(a) * 1.1), 0.18, "madera_osc")
	tanque.add_child(_tubo_vh(1.6, 1.6, 0.16, "madera_vieja", Vector3(0, 2.94, 0)), true)
	tanque.add_child(_tubo_vh(1.4, 1.4, 2.2, "lata", Vector3(0, 3.1, 0)), true)
	for k in 3:
		tanque.add_child(_tubo_vh(1.44, 1.44, 0.08, "hierro", Vector3(0, 3.3 + k * 0.8, 0)), true)
	tanque.add_child(_tubo_vh(1.5, 0.1, 0.8, "teja_osc", Vector3(0, 5.3, 0)), true)
	_palo_vh(tanque, Vector3(1.3, 3.3, 0), Vector3(1.9, 1.2, -0.4), 0.12, "goma")
	_palo_vh(tanque, Vector3(1.9, 1.2, -0.4), Vector3(2.4, -0.05, -1.4), 0.12, "goma")
	_palo_vh(tanque, Vector3(2.4, 0.03, -1.4), Vector3(1.0, 0.03, -3.6), 0.12, "goma")
	tanque.add_child(kit.solid(Vector3(2.8, 3.0, 2.8)), true)
	_armazon_ao(tanque, 11.6, 4.6, 0.3)
	# Los que nacieron sin que nadie los plantara: en el camino, sin borde, con luz.
	var i_h := 0
	for q: Array in [[2.4, 2.2, 0.8, "Un hueco del tamaño de una silla. Alrededor el pasto está gastado, como si alguien se hubiera sentado mucho tiempo."], [8.6, -11.6, 0.6, "Uno chico y alto, para apoyar una valija."], [4.6, 11.4, 0.9, "Este tiene la forma de dos platos en una mesa. A uno no lo usaron."], [-15.2, -4.2, 0.7, "Un hueco angosto, parado, con altura de persona. Del otro lado no hay nada y sin embargo dan ganas de correrse para dejar pasar."]]:
		i_h += 1
		var h := Node3D.new()
		h.add_child(_tubo_vh(q[2] * 1.5, q[2] * 1.1, 0.3, "tierra_negra", Vector3(0, -0.2, 0)), true)
		_hueco_vh(h, q[2], Vector3(0, 0.1, 0), "borde", 0.05)
		for k in 5:
			var a := k * TAU / 5.0 + i_h
			_palo_vh(h, Vector3(cos(a) * q[2] * 0.9, 0.1, sin(a) * q[2] * 0.9), Vector3(cos(a) * q[2] * 1.7, 0.0, sin(a) * q[2] * 1.7), 0.09, "raiz_c")
		_armazon_ao(h, q[0], q[1], i_h * 1.1)
		marca("hueco_suelto_%d" % i_h, "hueco_suelto", "obra", "Marcar el hueco suelto", q[0] + 0.3, q[1] - q[2] - 0.8, q[3])
	var cobert := Node3D.new() # la casilla del regador
	_bloque_vh(cobert, Vector3(3.4, 2.7, 2.6), "madera_vieja", Vector3(0, -0.4, 0))
	cobert.add_child(_pintar_vh(kit.gable(3.4, 2.6, 1.1, "madera_tabla", Vector3(0, 2.28, 0)), "madera_vieja"), true)
	for s: float in [-1.0, 1.0]:
		_sesgo_vh(cobert, Vector3(3.9, 0.12, 1.9), "lata", Vector3(0, 2.86, s * 0.78), Vector3(s * 0.7, 0, 0))
	cobert.add_child(_caja_vh(Vector3(1.0, 1.9, 0.1), "esmalte_osc", Vector3(-0.6, 0.02, -1.32)), true)
	cobert.add_child(_tapa_vh(0.3, 0.1, "hueco", Vector3(0.95, 1.4, -1.36)), true)
	cobert.add_child(_aro_vh(0.32, 0.06, "cal", Vector3(0.95, 1.4, -1.36), Vector3(PI * 0.5, 0, 0)), true)
	_armazon_ao(cobert, 13.8, -4.6, RegionKit.face(13.8, -4.6, 2, -2))
	pon("barril", 11.2, -6.6, 0.4)
	pon("herramientas", 9.8, -2.2, 0.8)
	farol(0.6, -9.6)
	farol(-9.6, 5.4)
	inscripcion("almacigos", 0.0, 6.4, "Pizarra del repicador", "Hoy: repicar bostezos. Ayer: repicar bostezos (me dormí). Sueltos: 1, 2, 3, 4... Otra vez con forma de alguien. No decirle a Bernarda.")
	manada("vh_bejines_a", ["bejin_hinchado"], 3, 12.6, 14.0, 1.8)
	manada("vh_almacigueras_a", ["almaciguera_inquieta"], 2, -16.6, 11.6, 1.6)
	manada("vh_manzanas_a", ["manzana_agusanada"], 3, 4.0, -19.4, 1.8)
	recurso("hierba", -18.6, -7.4)
	recurso("hierba", 19.6, 2.4)
	cofre(premio(2), 16.4, -8.6, RegionKit.face(16.4, -8.6, 4, -4))
	plantas(["roca_f", "roca_e"], 6, 19.5, 23.0, 0.7, 1.1)
	zona_mision("vh_almacigos", "Los Almácigos", 24.0)

## Costilla de invernadero: medio aro de hierro parado en X. `cae` la inclina a lo largo de Z y `falta` le saca tramos del final.
func _costilla_vh(obra: Node3D, r: float, z_: float, base: float, cae := 0.0, falta := 0) -> void:
	for i in 9 - falta:
		var a := i * PI / 9.0
		var b := (i + 1) * PI / 9.0
		_palo_vh(obra, Vector3(cos(a) * r, base + sin(a) * r * 0.86, z_ + cae * sin(a)), Vector3(cos(b) * r, base + sin(b) * r * 0.86, z_ + cae * sin(b)), 0.16, "esmalte" if absf(cae) < 0.1 else "hierro")

func vh_invernadero() -> void:
	giro = 0.0
	for q: Vector2 in [Vector2(0, -10), Vector2(0, 0), Vector2(0, 10)]:
		_sin_pasto(q.x, q.y, 8.0)
	# El invernadero grande: veintiocho metros de vidrio. La punta norte se fue para adentro del Hoyo; lo que quedó está inclinado hacia allá.
	var nave := Node3D.new()
	var r := 6.6
	for i in 9:
		_costilla_vh(nave, r, 13.0 - i * 3.2, 1.0 if i < 6 else 0.8 - 0.35 * (i - 6), [0.0, 0.0, 0.0, 0.0, 0.0, -0.5, -1.3, -2.3, -3.2][i], [0, 0, 0, 0, 0, 0, 2, 4, 6][i])
	for s: float in [-1.0, 1.0]:
		for k in 8: # el zócalo de ladrillo sigue hasta donde aguantó
			var h := 1.05 if k < 6 else 0.9 - 0.28 * (k - 6)
			_bloque_vh(nave, Vector3(0.5, h + 0.6, 3.2), "teja_viva" if k % 2 else "teja_osc", Vector3(s * r, -0.6, 11.4 - k * 3.2))
		for k in 5: # largueros
			for a: float in [0.7, 1.25]:
				_palo_vh(nave, Vector3(s * cos(a) * r, 1.0 + sin(a) * r * 0.86, 13.0 - k * 3.2), Vector3(s * cos(a) * r, 1.0 + sin(a) * r * 0.86, 9.8 - k * 3.2 + (-0.45 if k == 4 else 0.0)), 0.09, "esmalte")
		for k in 5: # los vidrios que quedan
			for j in 3:
				if (k * 3 + j * 2 + int(s)) % 5 == 0:
					continue
				var a := (j + 0.5) * PI / 6.6
				_sesgo_vh(nave, Vector3(0.05, r * 0.4, 3.0), "ala" if (k + j) % 3 else "membrana_v", Vector3(s * cos(a) * r * 0.985, 1.0 + sin(a) * r * 0.845, 11.4 - k * 3.2), Vector3(0, 0, s * a * 0.98))
	_palo_vh(nave, Vector3(0, 1.0 + r * 0.86 - 0.08, 13.0), Vector3(0, 1.0 + r * 0.86 - 0.08, -2.9), 0.16, "esmalte_osc")
	# El frente sur, con la puerta doble abierta.
	for s: float in [-1.0, 1.0]:
		_bloque_vh(nave, Vector3(4.6, 1.6, 0.4), "teja_viva", Vector3(s * 4.2, -0.6, 13.1))
		nave.add_child(_caja_vh(Vector3(0.24, 4.2, 0.3), "esmalte_osc", Vector3(s * 1.8, -0.4, 13.1)), true)
		for k in 2:
			nave.add_child(_caja_vh(Vector3(0.12, 3.4 - 1.5 * k, 0.14), "esmalte", Vector3(s * (3.2 + k * 1.6), 0.95, 13.1)), true)
		_sesgo_vh(nave, Vector3(1.6, 3.0, 0.08), "ala", Vector3(s * 2.2, 1.7, 14.0), Vector3(0, s * 1.2, 0))
	nave.add_child(_caja_vh(Vector3(4.2, 0.3, 0.34), "esmalte_osc", Vector3(0, 3.7, 13.1)), true)
	nave.add_child(_caja_vh(Vector3(9.0, 0.14, 0.2), "esmalte", Vector3(0, 4.35, 13.05)), true)
	nave.add_child(_caja_vh(Vector3(0.14, 2.8, 0.2), "esmalte", Vector3(0, 3.95, 13.05)), true)
	_armazon_ao(nave, 0, 0)
	_caminito_vh([Vector2(0, 21), Vector2(0, 13), Vector2(0, 0)], 2.0)
	# Adentro: mesadas con lo que quedó plantado.
	for q: Array in [[-3.9, 8.6, 0], [3.9, 6.4, 1], [-3.9, 1.4, 2], [3.9, -1.0, 3]]:
		var me := Node3D.new()
		_bloque_vh(me, Vector3(1.3, 0.12, 4.0), "madera_vieja", Vector3(0, 0.86, 0))
		for s: float in [-1.0, 1.0]:
			me.add_child(_caja_vh(Vector3(1.1, 1.2, 0.14), "madera_osc", Vector3(0, -0.34, s * 1.6)), true)
		for k in 4:
			if (k + int(q[2])) % 4 != 3:
				_maceta_vh(me, Vector3(0.1 * (k % 2), 0.98, -1.4 + k * 0.92), 0.3 + 0.05 * (k % 2), 0.46, "brote" if (k + int(q[2])) % 2 else "hueco", ["teja_viva", "loza", "esmalte", "teja_osc"][(k + int(q[2])) % 4])
		_armazon_ao(me, q[0], q[1], 0.0)
	# La raíz madre entra por el piso, cruza toda la nave y se va por la punta rota.
	var raiz := Node3D.new()
	var antes_ := Vector3(-1.6, -0.3, 6.0)
	for i in 11:
		var p_ := Vector2(1.5 * sin(i * 0.9) - 0.4, 4.6 - i * 2.5)
		var sig := Vector3(p_.x, _cota(p_.x, p_.y) + 0.24 + 0.22 * (i % 2), p_.y)
		_palo_vh(raiz, antes_, sig, 0.34 + 0.05 * i, "raiz_c")
		raiz.add_child(_pintar_vh(kit.boulder(Vector3(1.1 + 0.12 * i, 0.9 + 0.1 * i, 1.1 + 0.12 * i), "paja", i, sig), "raiz_c"), true)
		if i % 2:
			_palo_vh(raiz, sig, Vector3(sig.x + 2.2 * signf(sin(i * 0.9)), _cota(sig.x + 2.2 * signf(sin(i * 0.9)), sig.z - 1.6) - 0.1, sig.z - 1.6), 0.2, "raiz_c")
		antes_ = sig
	_armazon_ao(raiz, 0, 0, 0.0, -_cota(0, 0))
	marca("raiz_madre", "raiz_madre", "obra", "Seguir la raíz con la mano", 2.6, -9.4, "Es una sola raíz. Los cuatro huecos sueltos del almácigo cuelgan de ella, como papas. Va para el norte, cuesta abajo, hacia lo que se comió la otra mitad del invernadero.")
	# Lo que se cayó y nadie levantó.
	for q: Array in [[-5.2, -16.0, 0.9, 0.5], [5.4, -18.4, -0.7, 0.8], [-8.6, -21.0, 0.3, 1.1]]:
		var tr := Node3D.new()
		_costilla_vh(tr, 3.0, 0.0, -1.2, 0.6, 3)
		_armazon_ao(tr, q[0], q[1], q[2])
	for k in 7:
		var vi := Node3D.new()
		_sesgo_vh(vi, Vector3(1.3 + 0.3 * (k % 3), 0.05, 0.9), "ala" if k % 2 else "membrana_v", Vector3(0, 0.16, 0), Vector3(0.16, 0, 0.1 * (k % 3 - 1)))
		_armazon_ao(vi, -4.5 + 1.7 * k, -14.6 - 1.6 * (k * 3 % 4), k * 0.9)
	# La silla de regar de Bernarda, donde la dejó.
	pon("silla", 1.8, 8.8, 0.7)
	var delantal := Node3D.new()
	delantal.add_child(_caja_vh(Vector3(0.1, 2.0, 0.1), "madera_osc", Vector3(0, -0.2, 0)), true)
	_sesgo_vh(delantal, Vector3(0.7, 1.0, 0.05), "lino", Vector3(0, 1.3, -0.1), Vector3(0.08, 0, 0))
	delantal.add_child(_caja_vh(Vector3(0.6, 0.08, 0.1), "madera_osc", Vector3(0, 1.72, -0.03)), true)
	_armazon_ao(delantal, 2.6, 11.0, 0.5)
	pon("barril", 9.0, 12.0, 0.2)
	pon("herramientas", -9.0, 9.6, 1.1)
	farol(-3.2, 16.4)
	farol(9.2, 1.4)
	_etiqueta_vh("INVERNADERO GRANDE\n(LA MITAD)", Vector2(2.6, 0.8), 4.6, 17.0, RegionKit.face(4.6, 17.0, 1, 26), "cal", 0.0036)
	inscripcion("invernadero", -2.2, 11.0, "Libro de siembra, abierto en la última hoja", "Letra de Bernarda: «Lunes. Uno de aljibe, tres de botón. Martes. Nada. Miércoles. Uno del tamaño de Alma, contra la pared del norte. Sin borde: que quede como quedó.»")
	manada("vh_nepentes_i", ["nepente_goloso"], 3, 16.6, -9.0, 1.8)
	manada("vh_floripondios_i", ["floripondio_ronco"], 2, -16.0, -6.0, 1.6)
	manada("vh_picaflores_i", ["picaflor_sacabocado"], 3, 15.6, 14.0, 1.8)
	recurso("hierba", -18.0, 10.0)
	recurso("esencia", 11.6, -20.6)
	cofre(premio(2), -4.4, -6.0, PI * 0.5)
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 7, 25.0, 29.0, 0.8, 1.2)
	zona_mision("vh_invernadero", "El Invernadero Grande", 30.0)

## Planta de cerraduras, guiada en espaldera entre dos postes: tronco, brazos y las chapas colgando como fruta.
func _espaldera_vh(largo: float, pisos: int, dx: float, dz: float, rumbo: float) -> void:
	var e := Node3D.new()
	for s: float in [-1.0, 1.0]:
		e.add_child(_caja_vh(Vector3(0.18, pisos * 0.9 + 1.4, 0.18), "madera_osc", Vector3(s * largo * 0.5, -0.5, 0)), true)
	e.add_child(_tubo_vh(0.2, 0.12, pisos * 0.9 + 0.6, "raiz_c", Vector3(0, -0.4, 0)), true)
	for k in pisos:
		var y_ := 0.75 + k * 0.9
		e.add_child(_rollo_vh(0.025, largo, "hierro", Vector3(0, y_ + 0.12, 0.05)), true)
		for s: float in [-1.0, 1.0]:
			_palo_vh(e, Vector3(0, y_ - 0.2, 0), Vector3(s * largo * 0.44, y_ + 0.08, 0), 0.12 - 0.02 * k, "raiz_c")
			for i in 2:
				var x_ := s * largo * (0.15 + 0.19 * i)
				var en := Vector3(x_, y_ - 0.62, -0.08)
				e.add_child(_caja_vh(Vector3(0.34, 0.56, 0.07), ["bronce", "lata", "hierro", "oro"][(k * 2 + i + int(s > 0.0)) % 4], en), true)
				e.add_child(_tapa_vh(0.07, 0.04, "hueco", en + Vector3(0, 0.36, -0.07)), true)
				e.add_child(_caja_vh(Vector3(0.06, 0.18, 0.04), "hueco", en + Vector3(0, 0.17, -0.05)), true)
				e.add_child(_caja_vh(Vector3(0.3, 0.05, 0.2), "hoja_osc", en + Vector3(0.12, 0.62, 0)), true)
	e.add_child(kit.solid(Vector3(largo, 1.9, 0.5)), true)
	_armazon_ao(e, dx, dz, rumbo)

func vh_cerraduras() -> void:
	giro = 0.9
	# El huerto está en abanico: las hileras apuntan todas a la garita, para que Pancracio vigile sin levantarse.
	for q: Array in [[-0.95, 11.0, 5.0, 3], [-0.95, 17.0, 5.0, 2], [-0.35, 10.0, 4.6, 2], [-0.35, 16.0, 5.0, 3], [0.3, 11.4, 5.0, 3], [0.3, 17.6, 4.6, 2], [0.95, 10.4, 4.6, 2]]:
		var a: float = q[0]
		var d: float = q[1]
		_espaldera_vh(q[2], q[3], sin(a) * d, -cos(a) * d + 5.0, PI * 0.5 - a)
	# La garita es un candado: cuerpo de chapa, arco de hierro y la puerta en el ojo.
	var candado := Node3D.new()
	_bloque_vh(candado, Vector3(5.4, 4.0, 3.6), "bronce", Vector3(0, -0.4, 0))
	for y_: float in [0.1, 3.3]:
		candado.add_child(_caja_vh(Vector3(5.56, 0.24, 3.76), "oro", Vector3(0, y_, 0)), true)
	for i in 10: # el arco
		var a := i * PI / 10.0
		var b := (i + 1) * PI / 10.0
		_palo_vh(candado, Vector3(cos(a) * 1.8, 4.5 + sin(a) * 1.9, 0), Vector3(cos(b) * 1.8, 4.5 + sin(b) * 1.9, 0), 0.52, "acero")
	for s: float in [-1.0, 1.0]:
		candado.add_child(_tubo_vh(0.3, 0.28, 1.1, "acero", Vector3(s * 1.8, 3.5, 0)), true)
	candado.add_child(_tapa_vh(0.92, 0.1, "hueco", Vector3(0, 2.0, -1.88)), true)
	candado.add_child(_aro_vh(0.96, 0.1, "hierro", Vector3(0, 2.0, -1.86), Vector3(PI * 0.5, 0, 0)), true)
	_sesgo_vh(candado, Vector3(1.1, 1.9, 0.1), "hueco", Vector3(0, 0.95, -1.84), Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		candado.add_child(_caja_vh(Vector3(0.12, 1.75, 0.16), "hierro", Vector3(s * 0.6, 0, -1.84)), true)
		candado.add_child(_tapa_vh(0.34, 0.08, "llama", Vector3(s * 1.9, 2.3, -1.85)), true)
		candado.add_child(_aro_vh(0.36, 0.07, "hierro", Vector3(s * 1.9, 2.3, -1.85), Vector3(PI * 0.5, 0, 0)), true)
	_bloque_vh(candado, Vector3(2.0, 0.6, 0.8), "piedra", Vector3(0, -0.46, -2.2))
	_armazon_ao(candado, 0.0, 9.4)
	_sin_pasto(0.0, 9.4, 4.0)
	# Cuatro puertas sueltas, sin pared: el ojo de cada una da a otro lado.
	var i_p := 0
	for q: Array in [[-13.6, 6.4, 1.9, "esmalte", "Un faro, a la hora de la siesta. El farero duerme con el gato en la cara."], [-9.6, 14.0, 2.7, "teja_viva", "Una cocina. Alguien puso dos platos, sacó uno, lo volvió a poner."], [9.8, 12.6, -2.6, "indigo", "Una calle con lluvia. Un perro mira para este lado y mueve la cola."], [14.0, 5.0, -1.8, "lona_verde", "Unas manos que cosen. La izquierda tiene un dedal de lata. Se detienen, buscan lápiz y dibujan una cruz en un tatetí."]]:
		i_p += 1
		var pu := Node3D.new()
		for s: float in [-1.0, 1.0]:
			pu.add_child(_caja_vh(Vector3(0.22, 3.2, 0.3), "madera_osc", Vector3(s * 0.86, -0.5, 0)), true)
		pu.add_child(_caja_vh(Vector3(2.2, 0.26, 0.36), "madera_osc", Vector3(0, 2.66, 0)), true)
		pu.add_child(_caja_vh(Vector3(1.5, 2.66, 0.12), q[3], Vector3(0, 0.02, 0)), true)
		for k in 2:
			pu.add_child(_caja_vh(Vector3(1.1, 0.9, 0.05), "madera_vieja", Vector3(0, 0.26 + k * 1.24, -0.07)), true)
		pu.add_child(_caja_vh(Vector3(0.26, 0.46, 0.08), "bronce", Vector3(0.54, 1.1, -0.1)), true)
		pu.add_child(_tapa_vh(0.06, 0.04, "borde", Vector3(0.54, 1.38, -0.16)), true)
		pu.add_child(_caja_vh(Vector3(0.05, 0.16, 0.04), "hueco", Vector3(0.54, 1.17, -0.14)), true)
		_bloque_vh(pu, Vector3(2.0, 0.4, 0.9), "piedra_osc", Vector3(0, -0.34, 0))
		pu.add_child(kit.solid(Vector3(1.9, 2.6, 0.3)), true)
		_armazon_ao(pu, q[0], q[1], q[2])
		var ante := _dentro_ao(q[0], q[1], q[2], 0.4, -1.3)
		marca("ojo_cerradura_%d" % i_p, "ojo_cerradura", "obra", "Espiar por la cerradura", ante.x, ante.y, q[4])
	# La mesita del tatetí, contra la última puerta.
	var mesita := Node3D.new()
	mesita.add_child(_tubo_vh(0.5, 0.5, 0.08, "madera_vieja", Vector3(0, 0.74, 0)), true)
	mesita.add_child(_tubo_vh(0.1, 0.08, 1.0, "madera_osc", Vector3(0, -0.2, 0)), true)
	mesita.add_child(_caja_vh(Vector3(0.5, 0.02, 0.5), "papel", Vector3(0, 0.82, 0)), true)
	for k in 2:
		mesita.add_child(_caja_vh(Vector3(0.4, 0.02, 0.02), "indigo", Vector3(0, 0.835, -0.07 + 0.14 * k)), true)
		mesita.add_child(_caja_vh(Vector3(0.02, 0.02, 0.4), "indigo", Vector3(-0.07 + 0.14 * k, 0.835, 0)), true)
	mesita.add_child(kit.solid(Vector3(0.8, 0.8, 0.8)), true)
	_armazon_ao(mesita, 11.0, 6.4, 0.3)
	# La cerradura grande, premio del último concurso: nadie tiene puerta donde ponerla.
	var gran := Node3D.new()
	_bloque_vh(gran, Vector3(2.4, 0.9, 1.3), "madera_vieja", Vector3(0, -0.4, 0))
	_sesgo_vh(gran, Vector3(1.9, 2.8, 0.34), "oro", Vector3(0, 1.8, 0.1), Vector3(-0.14, 0, 0))
	_sesgo_vh(gran, Vector3(2.06, 0.2, 0.44), "bronce", Vector3(0, 3.1, -0.08), Vector3(-0.14, 0, 0))
	_sesgo_vh(gran, Vector3(2.06, 0.2, 0.44), "bronce", Vector3(0, 0.62, 0.27), Vector3(-0.14, 0, 0))
	gran.add_child(_tapa_vh(0.36, 0.12, "hueco", Vector3(0, 2.1, -0.18)), true)
	_sesgo_vh(gran, Vector3(0.3, 0.9, 0.1), "hueco", Vector3(0, 1.5, -0.06), Vector3(-0.14, 0, 0))
	_armazon_ao(gran, -5.6, 7.8, RegionKit.face(-5.6, 7.8, -3, -2))
	marca("cerradura_grande", "cerradura_grande", "obra", "Pedir prestada la cerradura grande", -5.2, 6.0, "Pesa como una puerta. Tiene una etiqueta: PRIMER PREMIO. NO CIERRA NADA.")
	pon("banco_carpintero", 5.2, 7.4, -0.5)
	pon("baul", -3.4, 12.4, 0.3)
	farol(3.8, 5.4)
	farol(-10.8, 2.6)
	_etiqueta_vh("HUERTO DE CERRADURAS\nPROHIBIDO PROBAR LLAVES", Vector2(3.0, 0.8), 3.4, -15.4, RegionKit.face(3.4, -15.4, 6, -24), "indigo", 0.0036)
	inscripcion("huerto", 5.2, 2.0, "Tablita de la garita", "Turno de vigilancia: Pancracio. Relevo: Pancracio. Novedades: una puerta golpeó desde adentro. Le dije que pase. No pasó.")
	for q: Array in [["parada_pancracio1", 0.0, 5.4, 0.0, -10.0], ["parada_pancracio2", 11.4, 4.6, 14.0, 5.0], ["parada_pancracio3", 4.6, 5.8, 5.2, 7.4], ["parada_pancracio4", -0.6, -1.4, -3.4, -4.4], ["parada_pancracio5", -6.8, 11.0, -9.6, 14.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("pancracio", 2.0, 4.4)
	manada("vh_hormas_c", ["horma_ratonera"], 3, -18.0, -7.0, 1.6)
	manada("vh_tucanes_c", ["tucan_podador"], 3, 16.0, -13.0, 1.6)
	manada("vh_chanchas_c", ["chancha_alcancia"], 2, -3.0, -20.6, 1.4)
	recurso("mineral", 19.6, -3.0)
	recurso("mineral", -18.6, 10.0)
	cofre(premio(2), 3.8, 14.0, PI)
	plantas(["roca_f", "roca_e"], 5, 20.0, 23.0, 0.7, 1.1)
	zona_mision("vh_cerraduras", "El Huerto de Cerraduras", 24.0)

func vh_ojalera() -> void:
	giro = -0.3
	# El sobretodo de un gigante que lo encargó y no volvió. Cuelga de su percha, con los ojales a la altura de las personas para poder coserlos.
	var abrigo := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_palo_vh(abrigo, Vector3(s * 9.4, -0.8, 1.6), Vector3(s * 8.0, 11.4, 0), 0.5, "madera_osc")
		_palo_vh(abrigo, Vector3(s * 7.2, -0.8, 3.4), Vector3(s * 8.0, 11.2, 0), 0.4, "madera_osc")
		_palo_vh(abrigo, Vector3(s * 0.6, 12.4, 0), Vector3(s * 5.6, 9.9, 0), 0.5, "madera_vieja") # la percha
		abrigo.add_child(kit.solid(Vector3(1.4, 3.0, 2.6), Vector3(s * 8.6, 0, 2.2)), true)
		for k in 4: # cada delantero cae en cuatro paños que se ensanchan
			_sesgo_vh(abrigo, Vector3(1.55, 9.6, 0.24), "lana_verde" if k % 2 else "lona_verde", Vector3(s * (0.85 + k * 1.36), 5.2 - 0.22 * k, -0.2 + 0.24 * (k % 2)), Vector3(0.03, 0, s * (0.02 + 0.022 * k)))
		# Manga, solapa y el bolsillo.
		_sesgo_vh(abrigo, Vector3(1.7, 7.4, 1.0), "lona_verde", Vector3(s * 6.5, 6.3, 0.1), Vector3(0, 0, s * 0.16))
		_sesgo_vh(abrigo, Vector3(1.9, 0.7, 1.2), "pollera", Vector3(s * 7.05, 2.9, 0.1), Vector3(0, 0, s * 0.16))
		_sesgo_vh(abrigo, Vector3(1.3, 3.4, 0.2), "pollera", Vector3(s * 1.2, 8.1, -0.42), Vector3(0.04, 0, s * -0.3))
		_sesgo_vh(abrigo, Vector3(2.3, 2.3, 0.2), "lona_verde", Vector3(s * 3.4, 3.0, -0.34), Vector3(0.03, 0, s * 0.03))
		_sesgo_vh(abrigo, Vector3(2.5, 0.5, 0.26), "pollera", Vector3(s * 3.4, 4.2, -0.34), Vector3(0.03, 0, s * 0.03))
	abrigo.add_child(_rollo_vh(0.3, 17.0, "madera_vieja", Vector3(0, 11.3, 0)), true)
	abrigo.add_child(_aro_vh(0.9, 0.14, "hierro", Vector3(0, 13.0, 0), Vector3(PI * 0.5, 0, 0)), true)
	abrigo.add_child(_tubo_vh(1.5, 1.2, 1.1, "pollera", Vector3(0, 9.6, 0.1)), true)
	for k in 5: # ojales de un lado, botones del otro
		var y_ := 1.5 + k * 1.5
		abrigo.add_child(_caja_vh(Vector3(0.9, 0.18, 0.08), "hueco", Vector3(-0.8, y_, -0.36)), true)
		abrigo.add_child(_caja_vh(Vector3(1.14, 0.42, 0.06), ["lana_roja", "polen", "naranja", "loza_rosa", "borde"][k], Vector3(-0.8, y_ - 0.12, -0.345)), true)
		if k != 1: # falta uno, y todos saben cuál
			abrigo.add_child(_tapa_vh(0.42, 0.16, "cuerno", Vector3(0.9, y_ + 0.1, -0.5)), true)
			abrigo.add_child(_tapa_vh(0.08, 0.04, "hueco", Vector3(0.78, y_ + 0.1, -0.52)), true)
			abrigo.add_child(_tapa_vh(0.08, 0.04, "hueco", Vector3(1.02, y_ + 0.1, -0.52)), true)
	abrigo.add_child(kit.solid(Vector3(11.6, 9.0, 0.9)), true)
	_armazon_ao(abrigo, 0, 8.6)
	_sin_pasto(0, 7.0, 7.0)
	# Tres bastidores altos como puertas, cada uno con un ojal en una etapa.
	var i_b := 0
	for q: Array in [[-10.0, -3.4, -0.7, "lino", "lana_roja", "El tajo está hecho y nada más. Si alguien tira de la tela, se sigue abriendo solo."], [0.4, -8.6, 0.0, "seda", "polen", "La mitad está cosida. Donde hay hilo, el tajo se quedó quieto. Donde no hay, creció un dedo desde ayer."], [10.4, -2.6, 0.8, "arpillera", "lana_verde", "Terminado: puntada, nudo, puntada, nudo, toda la vuelta. El hueco sigue ahí. Ahora sirve para que pase algo."]]:
		i_b += 1
		var ba := Node3D.new()
		ba.add_child(_tapa_vh(1.5, 0.06, q[3], Vector3(0, 1.8, -0.03)), true)
		ba.add_child(_aro_vh(1.52, 0.12, "cana_osc", Vector3(0, 1.8, 0), Vector3(PI * 0.5, 0, 0)), true)
		ba.add_child(_caja_vh(Vector3(1.5, 0.24, 0.05), "hueco", Vector3(0, 1.7, -0.07)), true)
		var cosidas: int = [0, 8, 14][i_b - 1]
		for k in cosidas:
			var t := k * TAU / 14.0
			_sesgo_vh(ba, Vector3(0.09, 0.3, 0.06), q[4], Vector3(cos(t) * 0.84, 1.82 + sin(t) * 0.22, -0.08), Vector3(0, 0, t + PI * 0.5))
		for s: float in [-1.0, 1.0]:
			_palo_vh(ba, Vector3(s * 1.3, -0.4, 0.7), Vector3(s * 1.36, 2.3, 0.02), 0.13, "madera_osc")
			_palo_vh(ba, Vector3(s * 1.3, -0.4, -0.4), Vector3(s * 1.36, 1.3, 0.02), 0.13, "madera_osc")
		ba.add_child(kit.solid(Vector3(2.9, 3.2, 0.5)), true)
		_armazon_ao(ba, q[0], q[1], q[2])
		var ante := _dentro_ao(q[0], q[1], q[2], 0.0, -1.5)
		marca("puntada_ojal_%d" % i_b, "puntada_ojal", "obra", "Mirar cómo está cosido", ante.x, ante.y, q[5])
	# Herramientas a la medida del cliente: la aguja clavada, la tijera, los carreteles y el dedal que hace de casilla.
	var agujon := Node3D.new()
	_palo_vh(agujon, Vector3(0, -0.8, 0), Vector3(1.5, 6.6, 0.4), 0.26, "acero")
	agujon.add_child(_aro_vh(0.36, 0.1, "acero", Vector3(1.62, 7.1, 0.43), Vector3(PI * 0.5, 0, -0.2)), true)
	_palo_vh(agujon, Vector3(1.62, 6.9, 0.43), Vector3(4.6, 1.3, -0.6), 0.09, "lana_roja")
	agujon.add_child(kit.solid(Vector3(0.6, 2.6, 0.6)), true)
	_armazon_ao(agujon, -13.4, 4.0)
	for q: Array in [[-8.8, 3.2, "lana_roja", 0.4], [12.8, 7.2, "polen", 1.2], [15.4, 4.2, "indigo", 0.1]]:
		var ca := Node3D.new()
		ca.add_child(_tubo_vh(0.7, 0.7, 1.7, q[2], Vector3(0, 0, 0)), true)
		for y_: float in [-0.3, 1.5]:
			ca.add_child(_tubo_vh(1.05, 1.05, 0.3, "madera_vieja", Vector3(0, y_, 0)), true)
		ca.add_child(_tubo_vh(0.2, 0.2, 0.04, "hueco", Vector3(0, 1.79, 0)), true)
		ca.add_child(kit.solid(Vector3(1.8, 1.8, 1.8)), true)
		_armazon_ao(ca, q[0], q[1], q[3])
	var tijera := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_palo_vh(tijera, Vector3(s * 0.7, 0.28, 2.6), Vector3(s * -0.8, 0.34, -2.8), 0.34, "acero")
		tijera.add_child(_aro_vh(0.7, 0.16, "esmalte", Vector3(s * 0.95, 0.24, 3.4)), true)
	tijera.add_child(_tubo_vh(0.24, 0.24, 0.6, "bronce", Vector3(0, 0.0, 0.1)), true)
	tijera.add_child(kit.solid(Vector3(1.6, 0.5, 5.0)), true)
	_armazon_ao(tijera, 3.8, 1.4, 0.9)
	var dedal := Node3D.new()
	dedal.add_child(_tubo_vh(1.9, 1.5, 2.9, "lata", Vector3(0, -0.4, 0)), true)
	dedal.add_child(_tubo_vh(2.0, 2.0, 0.24, "acero", Vector3(0, -0.1, 0)), true)
	dedal.add_child(_tubo_vh(1.5, 0.7, 0.6, "lata", Vector3(0, 2.48, 0)), true)
	for i in 9:
		for j in 3:
			var a := (i + 0.5 * (j % 2)) * TAU / 9.0
			if j < 2 and absf(wrapf(a - PI * 1.5, -PI, PI)) < 0.6:
				continue
			var ra := 1.72 - 0.1 * j
			dedal.add_child(_pintar_vh(kit.cylinder(0.12, 0.12, 0.1, "madera_tabla", Vector3(cos(a) * ra, 0.8 + j * 0.62, sin(a) * ra), 8), "hierro"), true)
	_bloque_vh(dedal, Vector3(1.1, 1.9, 0.3), "madera_osc", Vector3(0, -0.1, -1.72))
	dedal.add_child(_caja_vh(Vector3(0.8, 1.7, 0.06), "hueco", Vector3(0, 0, -1.88)), true)
	dedal.add_child(kit.solid(Vector3(3.0, 2.8, 3.0)), true)
	_armazon_ao(dedal, -16.6, -4.0, RegionKit.face(-16.6, -4.0, -8, -6))
	pon("costal", 7.6, 4.8, 0.7)
	pon("escalera_mano", -4.6, 7.4, 0.0)
	farol(-5.4, 1.8)
	farol(6.6, -5.8)
	_etiqueta_vh("OJALERA\nSE COSEN BORDES", Vector2(2.4, 0.8), 3.8, -14.6, RegionKit.face(3.8, -14.6, 1, -24), "pollera", 0.0044)
	inscripcion("ojalera", -5.8, -9.4, "Nota prendida con un alfiler de dos metros", "Señor: su abrigo está listo desde hace nueve años. Le falta un botón, que se nos perdió. No se lo cobramos. Si vuelve, tosa, así lo oímos.")
	manada("vh_perforadoras_j", ["perforadora_mordedora"], 3, 18.0, -9.0, 1.6)
	manada("vh_migalas_j", ["migala_tapadera"], 3, -14.6, -15.0, 1.6)
	manada("vh_picaflores_j", ["picaflor_sacabocado"], 3, 1.0, 19.6, 1.8)
	recurso("hierba", -20.6, 8.0)
	recurso("madera", 20.4, 9.6)
	cofre(premio(2), 0.0, 11.4, PI)
	plantas(["roca_f", "roca_e"], 6, 23.0, 26.5, 0.8, 1.1)
	zona_mision("vh_ojalera", "La Ojalera", 28.0)

func vh_hoyo() -> void:
	giro = 0.5
	# El Hoyo Madre: la falta de Alma, plantada sin borde. Está corrido al norte; del lado sur queda el playón donde siembra la Hortelana.
	var c := Vector2(0, -7.0)
	_sin_pasto(c.x, c.y, 12.0)
	_sin_pasto(0, 13.0, 7.0)
	var hoyo := Node3D.new()
	var piso := _cota(c.x, c.y)
	for q: Array in [[8.2, "hueco", 0.1], [8.6, "tierra_negra", 0.02]]:
		hoyo.add_child(_tubo_vh(q[0], q[0], 1.0, q[1], Vector3(0, float(q[2]) - 1.0 + 0.1, 0)), true)
	for k in 3: # adentro se ven otros bordes, cada vez más abajo
		hoyo.add_child(_aro_vh(6.4 - k * 2.0, 0.09 - 0.02 * k, "borde", Vector3(0.5 * k, 0.2, -0.4 * k)), true)
	for i in 22: # la tierra levantada alrededor, partida en tajadas
		var a := i * TAU / 22.0
		var alto := 0.95 + 0.35 * sin(i * 2.4)
		var t := Node3D.new()
		t.position = Vector3(cos(a) * 9.0, _cota(c.x + cos(a) * 9.0, c.y + sin(a) * 9.0) - piso, sin(a) * 9.0)
		t.rotation.y = -a - PI * 0.5
		_sesgo_vh(t, Vector3(2.9, 0.7, 2.3), "tierra_negra" if i % 3 else "musgo", Vector3(0, alto * 0.42, 0.0), Vector3(-0.5, 0, 0.07 * (i % 3 - 1)))
		t.add_child(kit.solid(Vector3(2.7, alto, 1.5)), true)
		if i % 4 == 1: # raíces cortadas que cuelgan hacia adentro
			_palo_vh(t, Vector3(0.3, 0.5, 0.4), Vector3(0.1, 0.75, -1.4), 0.24, "raiz_c")
			_palo_vh(t, Vector3(0.1, 0.75, -1.4), Vector3(-0.3, 0.14, -2.2), 0.16, "raiz_c")
		hoyo.add_child(t, true)
	_armazon_ao(hoyo, c.x, c.y)
	brillo(c.x, c.y, 2.2, 3.0, 16.0, Color("a45cff"))
	# La otra mitad del invernadero: las costillas entraron de cabeza y ahí se quedaron.
	for q: Array in [[-7.4, -14.6, 0.75, 0.5, 5.0], [5.6, -16.2, -0.5, 0.42, 4.2], [10.4, -10.4, -1.25, 0.55, 3.6]]:
		var co := Node3D.new()
		var peso := Node3D.new()
		peso.rotation.x = q[3]
		_costilla_vh(peso, q[4], 0.0, -0.9)
		for k in 3:
			var a := 0.6 + k * 0.9
			_sesgo_vh(peso, Vector3(1.5, 0.05, 1.7), "ala", Vector3(cos(a) * float(q[4]), -0.9 + sin(a) * float(q[4]) * 0.86, 0.7), Vector3(0, 0, a - PI * 0.5))
		co.add_child(peso, true)
		_armazon_ao(co, q[0], q[1], q[2])
	# En la orilla quedan las cosas que cada uno trajo para llenarlo.
	var corcho := Node3D.new()
	corcho.add_child(_tubo_vh(0.9, 1.2, 1.7, "corcho", Vector3(0, -0.1, 0)), true)
	corcho.add_child(_aro_vh(1.02, 0.07, "hierro", Vector3(0, 0.8, 0)), true)
	corcho.add_child(kit.solid(Vector3(1.9, 1.6, 1.9)), true)
	_armazon_ao(corcho, -10.6, -0.4, 0.4)
	var cadena := Node3D.new()
	for k in 6:
		cadena.add_child(_aro_vh(0.34, 0.08, "hierro", Vector3(k * 0.52, 0.1 + 0.05 * (k % 2), 0.12 * (k % 3)), Vector3(0.5 * (k % 2), 0, 0)), true)
	_armazon_ao(cadena, 9.4, 2.8, 0.6)
	_monton_vh(-3.4, 5.0, 2.6, 0.7, 1.8, "hoja_seca", 0.3)
	_monton_vh(-5.0, 5.6, 1.7, 0.5, 1.4, "pulpa", 0.9)
	marca("remedio_corcho", "remedio_tirado", "obra", "Tirar el tapón de corcho", -8.6, 1.6, "Entra justo. Durante un segundo no hay Hoyo. Después el corcho baja como un barco, y el Hoyo queda dos dedos más ancho.")
	marca("remedio_llave", "remedio_tirado", "obra", "Tirar la cerradura grande", 7.6, 3.6, "La cerradura gira sola, clac, y se cierra. Del otro lado algo abre. El Hoyo queda un paso más ancho.")
	marca("remedio_abono", "remedio_tirado", "obra", "Tirar la carretilla de abono", -1.6, 5.4, "El abono le hace bien. Es lo peor que podía pasar. El Hoyo pega un estirón, contento.")
	var estaca := Node3D.new()
	estaca.add_child(_caja_vh(Vector3(0.16, 1.9, 0.16), "madera_osc", Vector3(0, -0.5, 0)), true)
	estaca.add_child(_rollo_vh(0.16, 0.34, "lana_roja", Vector3(0, 1.24, -0.14)), true)
	for k in 4: # hasta dónde llegaba, semana por semana
		estaca.add_child(_caja_vh(Vector3(0.5, 0.05, 0.03), "cal", Vector3(0, 0.3 + k * 0.22, -0.1)), true)
	_armazon_ao(estaca, 4.0, 5.2, 0.2)
	marca("medida_hoyo", "medida_hoyo", "obra", "Rodear el Hoyo con el hilo", 3.4, 6.4, "El hilo da la vuelta y falta un palmo. Medís de nuevo: faltan dos. Pero donde el hilo rojo quedó tirante, apoyado en la tierra, la orilla no se movió.")
	# Tres tramos del borde nuevo, donde la tierra ya afloja.
	var i_n := 0
	for q: Array in [[-0.42, "Las piedras de otros pozos calzan entre sí como si se conocieran."], [0.0, "Puntada, piedra, puntada, piedra. La tierra deja de caer."], [0.42, "La última entra de canto. El Hoyo suspira y, por primera vez, tiene tamaño."]]:
		i_n += 1
		var a: float = q[0]
		var en := c + Vector2(sin(a), cos(a)) * 10.8
		var pi := Node3D.new()
		for k in 4:
			pi.add_child(_caja_vh(Vector3(0.62, 0.36, 0.44), "piedra" if k % 2 else "teja_viva", Vector3(-0.7 + 0.68 * (k % 3), -0.06 + 0.34 * int(k / 3.0), 0)), true)
		var al_lado := en + Vector2(cos(a), -sin(a)) * 1.7
		_armazon_ao(pi, al_lado.x, al_lado.y, a)
		marca("brocal_nuevo_%d" % i_n, "brocal_nuevo", "obra", "Poner y coser un tramo del borde", en.x, en.y + 0.4, q[1])
	marca("boca_hoyo", "boca_hoyo", "obra", "Dejar en el borde lo que se decidió", 1.4, 4.6, "Queda bien puesto. El Hoyo no lo toca. Lo mira, si es que un hoyo mira.")
	# Los canteros de la Hortelana: siembra sin levantar la cabeza, en surcos derechos, siempre el mismo hueco.
	for j in 3:
		for i in 4:
			var h := Node3D.new()
			h.add_child(_tubo_vh(0.8, 0.6, 0.26, "tierra_negra", Vector3(0, -0.16, 0)), true)
			_hueco_vh(h, 0.4, Vector3(0, 0.1, 0), "borde", 0.04)
			_armazon_ao(h, 8.6 + i * 2.4, 9.8 + j * 2.6)
	var espanta := Node3D.new() # su sombrero de repuesto
	espanta.add_child(_caja_vh(Vector3(0.14, 2.6, 0.14), "madera_osc", Vector3(0, -0.4, 0)), true)
	espanta.add_child(_caja_vh(Vector3(1.7, 0.12, 0.12), "madera_osc", Vector3(0, 1.5, 0)), true)
	espanta.add_child(_caja_vh(Vector3(0.9, 1.1, 0.2), "lino", Vector3(0, 0.62, 0)), true)
	espanta.add_child(_tubo_vh(0.8, 0.76, 0.06, "paja", Vector3(0, 2.16, 0)), true)
	espanta.add_child(_tubo_vh(0.36, 0.28, 0.4, "paja", Vector3(0, 2.2, 0)), true)
	espanta.add_child(kit.solid(Vector3(0.5, 2.4, 0.4)), true)
	_armazon_ao(espanta, 7.0, 16.6, 0.4)
	pon("silla", 6.2, 7.0, 0.4)
	pon("carro", -13.6, 8.6, 1.0)
	farol(-6.4, 9.6)
	farol(12.8, 5.6)
	_etiqueta_vh("NO TIRAR NADA.\nEN SERIO.", Vector2(2.2, 0.8), -3.2, 9.2, RegionKit.face(-3.2, 9.2, 0, 20), "teja_osc", 0.0046)
	inscripcion("hoyo", 1.0, 9.0, "Etiqueta de vivero, atada a una estaca", "Especie: falta de una persona. Sembrado por: Bernarda. Riego: no necesita. Borde: (en blanco). Y abajo, en otra letra: «No es un pozo, no te caés. Te quedás mirando, que es peor.»")
	manada("vh_hortelana_h", ["hortelana_mayor", "jardinero_sin_cara"], 3, -4.6, 18.6, 1.6)
	manada("vh_lampreas_h", ["lamprea_flotante"], 3, 19.0, -9.0, 1.8)
	manada("vh_remolinos_h", ["remolino_podas"], 2, -20.0, -4.0, 1.6)
	recurso("esencia", 16.6, 2.4)
	recurso("esencia", -15.0, -15.6)
	cofre(premio(3), 14.4, -17.6, RegionKit.face(14.4, -17.6, 6, -10))
	plantas(["roca_f", "roca_e", "arbol_muerto_c"], 7, 25.0, 29.0, 0.8, 1.2)
	zona_mision("vh_hoyo", "El Hoyo Madre", 28.0)

## Brocal vencido: el borde de un pozo que ya no está. `clase`: "piedra", "teja", "tabla" o "loza". `cae` lo deja de costado.
func _brocal_vh(r: float, alto: float, clase: String, dx: float, dz: float, rumbo: float, cae := false) -> void:
	var b := Node3D.new()
	var cu := Node3D.new()
	var par: Array = {"piedra": ["piedra", "piedra_osc"], "teja": ["teja_viva", "teja_osc"], "tabla": ["madera_vieja", "madera_osc"], "loza": ["loza", "esmalte"]}[clase]
	var n := 12
	var filas := maxi(1, int(alto / 0.42))
	for k in filas:
		for i in n:
			if clase == "tabla" and k > 0:
				continue
			var a := (i + 0.5 * (k % 2)) * TAU / n
			var pz := _caja_vh(Vector3(TAU * r / n * 1.06, alto if clase == "tabla" else alto / filas, 0.34), par[(i + k) % 2], Vector3(cos(a) * r, k * alto / filas, sin(a) * r))
			pz.rotation.y = -a - PI * 0.5
			cu.add_child(pz, true)
	if clase == "tabla":
		for y_: float in [0.24, 0.76]:
			cu.add_child(_aro_vh(r + 0.2, 0.05, "hierro", Vector3(0, alto * y_, 0)), true)
	else:
		cu.add_child(_aro_vh(r, 0.24, par[1], Vector3(0, alto, 0)), true)
	if cae:
		cu.rotation.x = PI * 0.5
		cu.position = Vector3(0, r + 0.1, -alto * 0.5)
		cu.add_child(kit.solid(Vector3(r * 2.0, alto, r * 2.0)), true)
	else:
		cu.position.y = -0.12
		cu.add_child(_tubo_vh(r * 0.98, r * 0.98, 0.04, "musgo", Vector3(0, alto * 0.3, 0)), true)
		cu.add_child(kit.solid(Vector3(r * 1.85, alto, r * 1.85)), true)
	b.add_child(cu, true)
	_armazon_ao(b, dx, dz, rumbo)

func vh_brocales() -> void:
	giro = 1.2
	# El potrero de los brocales: cuando un pozo se seca, el agujero se va y el borde queda. Los traen acá porque da pena tirarlos.
	for q: Array in [[1.2, 0.9, "piedra", -9.4, -7.0, 0.3, false], [0.95, 0.8, "teja", -2.6, -10.8, 1.1, false], [1.4, 1.1, "loza", 6.0, -8.4, 0.2, false], [1.1, 1.0, "tabla", 11.6, -0.6, 0.7, false], [1.25, 0.85, "piedra", -10.4, 5.0, 0.9, false],
			[1.5, 0.9, "teja", -3.4, 0.4, 0.6, true], [1.0, 0.7, "loza", 14.4, 8.8, -0.8, true], [0.9, 0.7, "tabla", -15.8, -1.0, 0.3, true], [1.2, 0.8, "piedra", 3.4, -16.4, 1.4, true], [0.8, 0.6, "teja", -5.6, 14.8, 0.2, false]]:
		_brocal_vh(q[0], q[1], q[2], q[3], q[4], q[5], q[6])
	var i_b := 0
	for q: Array in [[-9.4, -7.0, 1.9, "«Pozo de los Aguirre. Dio agua cuarenta años y una noche, un zapato.»"], [-2.6, -10.8, 1.7, "«Aquí pedían deseos. Se concedió uno: que hubiera pozo.»"], [6.0, -8.4, 2.1, "«Aljibe del hospital. El eco contestaba mejor que los médicos.»"], [11.6, -0.6, 1.8, "«Pozo de obra. Lo cavaron por error. Fue el mejor.»"], [-10.4, 5.0, 1.95, "«Se secó esperando. No fue culpa de nadie.»"]]:
		i_b += 1
		var hacia := (Vector2(0, 2) - Vector2(q[0], q[1])).normalized() * float(q[2])
		marca("piedra_prestada_%d" % i_b, "piedra_prestada", "obra", "Pedirle una piedra al brocal", float(q[0]) + hacia.x, float(q[1]) + hacia.y, q[3])
	# La torre de brocales apilados: el pocero los guarda como quien guarda platos.
	var pila := Node3D.new()
	for k in 5:
		var pr := 1.5 - 0.13 * k
		pila.add_child(_tubo_vh(pr, pr * 0.97, 0.78, ["piedra", "teja_viva", "loza", "piedra_osc", "teja_osc"][k], Vector3(0.1 * (k % 2), -0.2 + k * 0.76, 0.08 * (k % 3))), true)
		pila.add_child(_aro_vh(pr * 0.96, 0.12, ["piedra_osc", "teja_osc", "esmalte", "piedra", "teja_viva"][k], Vector3(0.1 * (k % 2), 0.54 + k * 0.76, 0.08 * (k % 3))), true)
	pila.add_child(_tubo_vh(0.8, 0.8, 0.05, "hueco", Vector3(0, 3.6, 0)), true)
	pila.add_child(kit.solid(Vector3(2.6, 3.6, 2.6)), true)
	_armazon_ao(pila, 6.6, 11.4)
	# El malacate, para subirlos.
	var grua := Node3D.new()
	for k in 3:
		var a := k * TAU / 3.0 + 0.2
		_palo_vh(grua, Vector3(cos(a) * 2.6, -0.6, sin(a) * 2.6), Vector3(cos(a) * -0.24, 5.6, sin(a) * -0.24), 0.22, "madera_osc")
		grua.add_child(kit.solid(Vector3(0.5, 2.0, 0.5), Vector3(cos(a) * 2.3, 0, sin(a) * 2.3)), true)
	grua.add_child(_rollo_vh(0.2, 0.7, "hierro", Vector3(0, 5.2, 0)), true)
	_palo_vh(grua, Vector3(0.1, 5.2, 0), Vector3(0.1, 2.5, 0), 0.07, "soga")
	grua.add_child(_aro_vh(0.78, 0.2, "piedra", Vector3(0.1, 1.75, 0), Vector3(PI * 0.5, 0.4, 0)), true)
	_armazon_ao(grua, 4.4, 2.2, 0.4)
	var pared := Node3D.new() # la casilla del pocero, hecha con medios brocales
	for k in 4:
		for i in 7:
			var a := PI + i * PI / 6.0 # media vuelta; el otro lado queda abierto
			var pz := _caja_vh(Vector3(1.34, 0.72, 0.4), "piedra" if (i + k) % 3 else "teja_viva", Vector3(cos(a) * 2.5, -0.3 + k * 0.7, -sin(a) * 2.5))
			pz.rotation.y = a - PI * 0.5
			pared.add_child(pz, true)
	for s: float in [-1.0, 1.0]:
		pared.add_child(kit.solid(Vector3(0.6, 2.4, 2.2), Vector3(s * 2.3, 0, 1.0)), true)
	pared.add_child(kit.solid(Vector3(4.0, 2.4, 0.6), Vector3(0, 0, 2.3)), true)
	_sesgo_vh(pared, Vector3(6.0, 0.18, 4.2), "paja", Vector3(0, 2.62, 0.7), Vector3(0.1, 0, 0))
	for s: float in [-1.0, 1.0]:
		pared.add_child(_tubo_vh(0.1, 0.08, 3.2, "madera_osc", Vector3(s * 2.6, -0.4, -1.1)), true)
	_armazon_ao(pared, -14.6, 11.4, RegionKit.face(-14.6, 11.4, -4, 2))
	pon("cama", -14.9, 11.9, RegionKit.face(-14.6, 11.4, -4, 2) + PI * 0.5, 0.9)
	pon("costal", -10.8, 12.6, 0.3)
	pon("carro", 13.6, -8.0, 2.6)
	fogata(-8.4, 9.4)
	farol(1.0, -5.8)
	farol(9.4, 6.0)
	_etiqueta_vh("BROCALES VENCIDOS\nTODAVÍA SIRVEN", Vector2(2.6, 0.8), -0.6, -18.6, RegionKit.face(-0.6, -18.6, 0, -28), "cal", 0.0038)
	inscripcion("brocales", 1.8, 7.0, "Lista del pocero, en una piedra", "Entraron: 214 bordes. Salieron: 0. Un señor preguntó qué hay adentro de un brocal sin pozo. Le dije: lugar.")
	manada("vh_brocales_b", ["brocal_errante"], 3, 18.6, 1.4, 1.6)
	manada("vh_lampreas_b", ["lamprea_flotante"], 2, -18.4, -9.6, 1.6)
	manada("vh_vizcachas_b", ["vizcacha_cuevera"], 3, 6.0, 19.4, 1.6)
	recurso("mineral", -17.4, 4.6)
	recurso("mineral", 11.0, -15.6)
	cofre(premio(2), -15.4, 13.4, RegionKit.face(-14.6, 11.4, -4, 2))
	plantas(["roca_f", "roca_e"], 7, 20.0, 23.0, 0.8, 1.2)
	zona_mision("vh_brocales", "El Potrero de los Brocales", 24.0)

## Alcornoque: tronco pelado hasta donde llega el brazo y copa oscura.
func _alcornoque_vh(dx: float, dz: float, alto: float, pelado: float, rumbo: float) -> void:
	var t := Node3D.new()
	t.add_child(_tubo_vh(0.62, 0.5, pelado + 0.6, "naranja", Vector3(0, -0.6, 0)), true)
	t.add_child(_tubo_vh(0.74, 0.56, alto - pelado, "corcho", Vector3(0, pelado, 0)), true)
	for k in 4:
		var a := k * TAU / 4.0 + 0.4
		var en := Vector3(cos(a) * 1.7, alto + 0.9 + 0.4 * (k % 2), sin(a) * 1.7)
		_palo_vh(t, Vector3(0, alto - 0.5, 0), en, 0.34, "corcho")
		t.add_child(_pintar_vh(kit.boulder(Vector3(4.0, 2.7, 3.8), "paja", k + int(absf(dx)), en + Vector3(0, 0.4, 0)), "hoja_osc" if k % 2 else "musgo"), true)
	t.add_child(kit.solid(Vector3(1.1, alto, 1.1)), true)
	_armazon_ao(t, dx, dz, rumbo)

func vh_tapones() -> void:
	giro = -1.1
	for q: Array in [[-11.6, -6.6, 3.8, 2.2, 0.0], [-6.4, -13.4, 4.4, 2.6, 0.8], [-14.0, 3.4, 3.4, 0.4, 1.7], [12.6, -9.0, 4.0, 1.8, 2.2], [4.0, -15.6, 3.6, 2.2, 0.5], [14.8, 4.8, 4.2, 2.6, 1.1]]:
		_alcornoque_vh(q[0], q[1], q[2], q[3], q[4])
	# La casa de Ovidio es media pipa de vino: un barril acostado con puerta en la tapa.
	var pipa := Node3D.new()
	pipa.add_child(_tapa_vh(2.7, 6.0, "madera_vieja", Vector3(0, 1.7, -3.0)), true)
	for k in 4:
		pipa.add_child(_tapa_vh(2.8, 0.26, "hierro", Vector3(0, 1.7, [-2.8, -1.1, 0.9, 2.6][k])), true)
	pipa.add_child(_tapa_vh(2.45, 0.12, "madera_osc", Vector3(0, 1.7, -3.08)), true)
	_bloque_vh(pipa, Vector3(1.3, 2.3, 0.2), "esmalte", Vector3(0, 0.1, -3.16))
	pipa.add_child(_aro_vh(0.14, 0.04, "bronce", Vector3(0.4, 1.2, -3.2), Vector3(PI * 0.5, 0, 0)), true)
	for s: float in [-1.0, 1.0]:
		pipa.add_child(_tapa_vh(0.36, 0.06, "llama", Vector3(s * 1.4, 2.2, -3.13)), true)
		pipa.add_child(_aro_vh(0.38, 0.07, "corcho", Vector3(s * 1.4, 2.2, -3.13), Vector3(PI * 0.5, 0, 0)), true)
		pipa.add_child(_caja_vh(Vector3(0.8, 1.3, 5.6), "madera_osc", Vector3(s * 2.2, -0.7, 0)), true)
	pipa.add_child(_tubo_vh(0.3, 0.26, 1.2, "teja_osc", Vector3(0.7, 4.1, 1.2)), true)
	pipa.add_child(_tubo_vh(0.3, 0.38, 0.5, "corcho", Vector3(0.7, 5.2, 1.2)), true)
	_bloque_vh(pipa, Vector3(1.7, 0.6, 0.7), "piedra", Vector3(0, -0.5, -3.5))
	pipa.add_child(kit.solid(Vector3(5.0, 4.2, 5.9)), true)
	_armazon_ao(pipa, 7.4, 9.6, RegionKit.face(7.4, 9.6, 0, 0))
	# El banco de tallar, con tapones para todo: botellas, orejas, volcanes chicos.
	var ta := Node3D.new()
	_bloque_vh(ta, Vector3(4.4, 0.16, 1.2), "madera_vieja", Vector3(0, 0.82, 0))
	for s: float in [-1.0, 1.0]:
		ta.add_child(_caja_vh(Vector3(0.2, 1.3, 1.0), "madera_osc", Vector3(s * 1.8, -0.44, 0)), true)
	for k in 6:
		ta.add_child(_tubo_vh(0.08 + 0.045 * k, 0.12 + 0.05 * k, 0.2 + 0.08 * k, "corcho", Vector3(-1.9 + k * 0.66, 0.98, 0.1 * (k % 2))), true)
	_sesgo_vh(ta, Vector3(0.7, 0.05, 0.14), "acero", Vector3(1.9, 1.02, -0.3), Vector3(0, 0.6, 0))
	_armazon_ao(ta, -2.6, 5.8, RegionKit.face(-2.6, 5.8, 0, -4))
	# El Tapón: dos años de trabajo sobre una zorra de madera.
	var gran := Node3D.new()
	for s: float in [-1.0, 1.0]:
		gran.add_child(_caja_vh(Vector3(0.3, 0.3, 5.6), "madera_osc", Vector3(s * 1.1, 0.5, 0)), true)
		for k: float in [-1.0, 1.0]:
			gran.add_child(_rollo_vh(0.55, 0.24, "madera_vieja", Vector3(s * 1.45, 0.44, k * 1.9)), true)
			gran.add_child(_rollo_vh(0.14, 0.3, "hueco", Vector3(s * 1.45, 0.44, k * 1.9)), true)
	for k in 5:
		gran.add_child(_caja_vh(Vector3(2.7, 0.12, 0.7), "madera_vieja", Vector3(0, 0.78, -2.1 + k * 1.05)), true)
	gran.add_child(_tubo_vh(1.5, 2.1, 2.9, "corcho", Vector3(0, 0.88, 0)), true)
	for k in 2:
		gran.add_child(_aro_vh(1.72 + 0.26 * k, 0.09, "hierro", Vector3(0, 1.7 + 1.2 * k, 0)), true)
	gran.add_child(_aro_vh(0.5, 0.1, "bronce", Vector3(0, 4.1, 0), Vector3(PI * 0.5, 0, 0)), true)
	gran.add_child(kit.solid(Vector3(3.2, 3.6, 4.6)), true)
	_armazon_ao(gran, 1.6, -6.0, 0.9)
	marca("tapon_grande", "tapon_grande", "obra", "Sacarle las cuñas al Tapón", -1.4, -4.4, "La zorra cruje y empieza a rodar para el norte. Ovidio se tapa los ojos con dos corchos.")
	# Planchas de corteza secándose, apoyadas de a dos, como cartas.
	for q: Array in [[-7.8, 10.0, 0.4], [-10.4, 8.0, 0.9], [2.0, 14.6, 1.5]]:
		var pl := Node3D.new()
		for s: float in [-1.0, 1.0]:
			_sesgo_vh(pl, Vector3(2.2, 2.0, 0.16), "corcho", Vector3(0, 0.84, s * 0.44), Vector3(s * -0.46, 0, 0))
		pl.add_child(kit.solid(Vector3(2.0, 1.4, 1.2)), true)
		_armazon_ao(pl, q[0], q[1], q[2])
	pon("barril", 2.6, 9.8, 0.3)
	pon("barril", 2.8, 11.2, 1.0, 0.9)
	pon("escalera_mano", -11.0, -5.4, 0.8)
	humo(6.6, 10.4, 5.8, 14, 0.4)
	farol(-5.6, 2.6)
	farol(5.4, 2.4)
	_etiqueta_vh("TAPONES OVIDIO\nTODO SE PUEDE TAPAR", Vector2(2.8, 0.8), 8.6, -14.0, RegionKit.face(8.6, -14.0, 12, -22), "teja_osc", 0.004)
	inscripcion("tapones", 4.8, 3.8, "Cuaderno de pedidos de Ovidio", "Un volcán (chico). Una gotera. Una boca, de parte de la cuñada. El Hoyo: medida 6 pasos. Corrección: 7. Corrección: 8. Corrección: es a propósito, me está cargando.")
	for q: Array in [["parada_ovidio1", -1.8, 4.0, -2.6, 5.8], ["parada_ovidio2", 0.4, -1.8, 1.6, -6.0], ["parada_ovidio3", 2.4, 5.4, 7.4, 9.6], ["parada_ovidio4", -7.0, -1.2, -11.6, -6.6], ["parada_ovidio5", -8.8, 7.0, -10.4, 8.0]]:
		_punto_pr(q[0], q[1], q[2], q[3], q[4])
	_vecino("ovidio", 0.4, 2.2)
	manada("vh_carpinteros_t", ["carpintero_taladro"], 4, -10.0, -17.0, 1.6)
	manada("vh_hormas_t", ["horma_ratonera"], 2, 17.0, -4.0, 1.4)
	manada("vh_jardineros_t", ["jardinero_sin_cara"], 2, 18.4, 7.0, 1.2)
	recurso("madera", 9.6, -12.6)
	recurso("madera", -17.8, 0.4)
	cofre(premio(2), 11.8, 13.6, RegionKit.face(7.4, 9.6, 0, 0))
	plantas(["roca_f", "roca_e"], 5, 17.0, 19.5, 0.7, 1.0)
	zona_mision("vh_tapones", "Los Tapones de Ovidio", 20.0)

func vh_compostera() -> void:
	giro = 0.4
	# Donde se pudren los huecos fallados. Todo lo que hay acá tiene agujeros, y ninguno es bueno.
	for q: Array in [[-9.6, -5.0, 0.7, "queso", "medias"], [-1.0, -10.4, 0.05, "hoja_seca", "botas"], [8.4, -6.6, -0.65, "tierra_negra", "coladores"]]:
		var ca := Node3D.new() # cajón de tablas, abierto adelante
		for k in 5:
			var y_ := -0.4 + k * 0.52
			ca.add_child(_caja_vh(Vector3(5.6, 0.4, 0.14), "madera_vieja" if k % 2 else "madera_osc", Vector3(0, y_, -2.0)), true)
			for s: float in [-1.0, 1.0]:
				ca.add_child(_caja_vh(Vector3(0.14, 0.4, 4.0), "madera_osc" if k % 2 else "madera_vieja", Vector3(s * 2.8, y_, 0)), true)
		for s: float in [-1.0, 1.0]:
			for k: float in [-1.0, 1.0]:
				ca.add_child(_caja_vh(Vector3(0.24, 2.9, 0.24), "madera_osc", Vector3(s * 2.8, -0.5, k * 2.0)), true)
			ca.add_child(kit.solid(Vector3(0.3, 2.2, 4.0), Vector3(s * 2.8, 0, 0)), true)
		ca.add_child(kit.solid(Vector3(5.6, 2.2, 0.3), Vector3(0, 0, -2.0)), true)
		ca.add_child(_pintar_vh(kit.boulder(Vector3(6.6, 4.0, 4.4), "paja", int(absf(q[0])), Vector3(0, 0.0, -0.4)), q[3]), true)
		for k in 9: # los agujeros, a la vista
			var a := k * 0.7
			var en := Vector3(-1.7 + 0.43 * k, 0.75 + 0.42 * sin(k * 1.9), 0.55 - 0.25 * (k % 3))
			ca.add_child(_pintar_vh(kit.boulder(Vector3(0.7, 0.6, 0.7), "paja", k, en), "queso_osc" if q[3] == "queso" else "hueco"), true)
			if q[4] == "coladores" and k % 3 == 0:
				ca.add_child(_tapa_vh(0.42, 0.12, "lata", en + Vector3(0, 0.2, 0.2)), true)
				ca.add_child(_tapa_vh(0.12, 0.05, "hueco", en + Vector3(0, 0.2, 0.31)), true)
			elif q[4] == "botas" and k % 3 == 0:
				_sesgo_vh(ca, Vector3(0.3, 0.7, 0.3), "cuero", en + Vector3(0, 0.3, 0.1), Vector3(0.2, a, 0.3))
				_sesgo_vh(ca, Vector3(0.3, 0.24, 0.6), "cuero", en + Vector3(0, 0.0, 0.3), Vector3(0.2, 0, 0.1))
			elif q[4] == "medias" and k % 3 == 0:
				_sesgo_vh(ca, Vector3(0.26, 0.9, 0.1), ["lana_roja", "lana_verde", "polen"][int(k / 3.0)], en + Vector3(0, 0.34, 0.1), Vector3(0.3, 0, 0.4 - 0.1 * k))
		_armazon_ao(ca, q[0], q[1], q[2])
		humo(q[0], q[1], 2.0, 12, 1.2)
	# La zaranda: por acá pasa todo antes de volver a ser tierra.
	var za := Node3D.new()
	for s: float in [-1.0, 1.0]:
		_palo_vh(za, Vector3(s * 1.5, -0.5, -1.0), Vector3(s * 1.5, 2.8, 0.2), 0.16, "madera_osc")
		_palo_vh(za, Vector3(s * 1.5, -0.5, 1.4), Vector3(s * 1.5, 2.8, 0.2), 0.16, "madera_osc")
		_sesgo_vh(za, Vector3(0.14, 0.3, 3.4), "madera_vieja", Vector3(s * 1.2, 1.3, 0.1), Vector3(0.42, 0, 0))
	_palo_vh(za, Vector3(-1.6, 2.7, 0.2), Vector3(1.6, 2.7, 0.2), 0.16, "madera_osc")
	for k in 7:
		_sesgo_vh(za, Vector3(2.4, 0.05, 0.06), "hierro", Vector3(0, 1.3 + (k - 3) * 0.2, 0.1 - (k - 3) * 0.45), Vector3(0.42, 0, 0))
		_sesgo_vh(za, Vector3(0.05, 0.05, 3.2), "hierro", Vector3(-1.05 + k * 0.35, 1.32, 0.1), Vector3(0.42, 0, 0))
	for s: float in [-1.0, 1.0]:
		_palo_vh(za, Vector3(s * 1.2, 2.7, 0.2), Vector3(s * 1.2, 1.5, -0.3), 0.05, "soga")
	za.add_child(kit.solid(Vector3(3.0, 1.6, 2.4), Vector3(0, 0, 0.2)), true)
	_armazon_ao(za, 2.2, 6.4, 0.5)
	_monton_vh(2.8, 9.2, 3.2, 0.9, 2.6, "tierra_negra", 0.4)
	_monton_vh(-6.6, 7.4, 2.6, 0.7, 2.2, "hoja_seca", 1.0)
	# Un tendedero de cosas agujereadas que alguien no se animó a tirar.
	var te := Node3D.new()
	for s: float in [-1.0, 1.0]:
		te.add_child(_tubo_vh(0.1, 0.08, 3.0, "madera_osc", Vector3(s * 3.6, -0.5, 0)), true)
	_palo_vh(te, Vector3(-3.6, 2.4, 0), Vector3(3.6, 2.4, 0), 0.04, "soga")
	for k in 6:
		var al := 0.8 + 0.25 * (k % 3)
		te.add_child(_caja_vh(Vector3(0.62, al, 0.05), ["camisa", "indigo", "lana_roja", "lino", "pollera", "arpillera"][k], Vector3(-2.8 + k * 1.1, 2.42 - al, 0)), true)
		te.add_child(_tapa_vh(0.1 + 0.03 * (k % 3), 0.08, "hueco", Vector3(-2.7 + k * 1.1, 2.42 - al * 0.6, -0.04)), true)
	_armazon_ao(te, -12.0, 6.6, 1.0)
	var red := Node3D.new() # la red de pescar, el único agujero honrado
	for s: float in [-1.0, 1.0]:
		red.add_child(_tubo_vh(0.1, 0.08, 3.1, "madera_osc", Vector3(s * 2.0, -0.5, 0)), true)
	for k in 6:
		_palo_vh(red, Vector3(-2.0, 0.3 + k * 0.4, 0), Vector3(2.0, 0.2 + k * 0.42, 0), 0.035, "soga")
		_palo_vh(red, Vector3(-1.6 + k * 0.64, 0.2, 0), Vector3(-1.6 + k * 0.64, 2.4, 0), 0.035, "soga")
	_armazon_ao(red, 12.4, 5.0, -0.8)
	marca("llave_perdida", "llave_perdida", "obra", "Buscar la llave entre los bolsillos rotos", -7.4, -1.4, "En el quinto bolsillo no hay llave. Hay papelitos enrollados, cientos, con partidas de tatetí. Y la llave está abajo de todos, envuelta en el último: «¿Seguimos mañana?»")
	pon("carro", 7.4, 9.0, 0.7)
	pon("barril", 13.6, -2.0, 0.6)
	pon("herramientas", 5.2, 2.6, 1.9)
	farol(-4.0, 1.6)
	farol(9.4, 1.6)
	_etiqueta_vh("COMPOSTERA\nHUECOS FALLADOS", Vector2(2.2, 0.8), 3.4, 14.4, RegionKit.face(3.4, 14.4, 0, 24), "teja_osc", 0.004)
	inscripcion("compostera", 0.4, 1.2, "Cartel de la compostera", "Acá van: medias, bolsillos rotos, promesas con agujeros, quesos (no comer), coladores. No van: huecos de personas. Ya sabemos por qué.")
	manada("vh_remolinos_p", ["remolino_podas"], 3, 17.4, -9.6, 1.6)
	manada("vh_manzanas_p", ["manzana_agusanada"], 3, -17.6, -6.0, 1.6)
	manada("vh_bejines_p", ["bejin_hinchado"], 3, 11.6, 16.0, 1.6)
	recurso("hierba", -18.8, 3.0)
	recurso("esencia", 18.8, 3.6)
	cofre(premio(2), -0.6, -15.4, PI)
	plantas(["roca_f", "roca_e"], 6, 20.0, 23.0, 0.8, 1.1)
	zona_mision("vh_compostera", "La Compostera", 24.0)

func vh_canas() -> void:
	giro = -0.8
	# El Órgano: cañas huecas plantadas en media rueda, de la más gruesa a la más fina. Toca el viento, y toca lo que quiere.
	var organo := Node3D.new()
	for i in 17:
		var a := 0.25 + i * (PI - 0.5) / 16.0
		var rc := 0.5 - 0.018 * i
		var alto := 8.6 - 0.36 * i
		var en := Vector3(cos(a) * 8.6, 0, sin(a) * 8.6)
		en.y = _cota(en.x, en.z + 1.0) - _cota(0, 1.0) - 0.6
		var muda := i == 3 or i == 8 or i == 13
		organo.add_child(_tubo_vh(rc, rc * 0.94, alto + 0.6, "cana_osc" if i % 2 else "cana_clara", en), true)
		organo.add_child(_tubo_vh(rc * 0.8, rc * 0.8, 0.04, "hueco", en + Vector3(0, alto + 0.58, 0)), true)
		for k in int(alto / 1.7):
			organo.add_child(_tubo_vh(rc * 1.08, rc * 1.08, 0.12, "madera_osc", en + Vector3(0, 1.9 + k * 1.6, 0)), true)
		var boca := Node3D.new() # la boca de cada caña mira al medio
		boca.position = en
		boca.rotation.y = PI * 0.5 - a
		boca.add_child(_caja_vh(Vector3(rc * 1.1, 0.3, 0.2), "musgo" if muda else "hueco", Vector3(0, 1.5, -rc * 0.92)), true)
		_sesgo_vh(boca, Vector3(rc * 1.2, 0.1, 0.3), "madera_vieja", Vector3(0, 1.4, -rc * 0.98), Vector3(-0.4, 0, 0))
		organo.add_child(boca, true)
		organo.add_child(kit.solid(Vector3(rc * 1.8, 3.0, rc * 1.8), en + Vector3(0, 0.6, 0)), true)
	for i in 16: # el atado de soga que las tiene juntas
		var a := 0.25 + i * (PI - 0.5) / 16.0
		var b := 0.25 + (i + 1) * (PI - 0.5) / 16.0
		_palo_vh(organo, Vector3(cos(a) * 8.1, 2.5, sin(a) * 8.1), Vector3(cos(b) * 8.1, 2.5, sin(b) * 8.1), 0.12, "soga")
	_armazon_ao(organo, 0, 1.0)
	_sin_pasto(0, 2.0, 9.0)
	var i_m := 0
	for i: int in [3, 8, 13]:
		i_m += 1
		var a := 0.25 + i * (PI - 0.5) / 16.0
		marca("cana_muda_%d" % i_m, "cana_muda", "obra", "Destapar la caña", cos(a) * 7.0, 1.0 + sin(a) * 7.0, ["Un nido de trapos. La caña bosteza y suelta un sol grave que se siente en las muelas.", "Un guante de jardinería metido a presión. Sale con un fa que sorprende a todos, sobre todo al fa.", "Un puñado de semillas verdes que alguien guardó y olvidó. La nota sale limpia, chiquita, como recién lavada."][i_m - 1])
	# La consola: fuelle, pedales y una banqueta para dos.
	var con := Node3D.new()
	_bloque_vh(con, Vector3(2.8, 1.3, 1.0), "madera_vieja", Vector3(0, -0.3, 0))
	con.add_child(_caja_vh(Vector3(2.6, 0.08, 0.5), "madera_osc", Vector3(0, 0.96, -0.6)), true)
	for k in 13:
		con.add_child(_caja_vh(Vector3(0.15, 0.06, 0.42), "cal" if k % 3 else "tela_osc", Vector3(-1.14 + k * 0.19, 1.03, -0.62)), true)
	for k in 3:
		_sesgo_vh(con, Vector3(0.3, 0.06, 0.5), "bronce", Vector3(-0.5 + k * 0.5, 0.12, -0.74), Vector3(-0.3, 0, 0))
	con.add_child(_caja_vh(Vector3(1.6, 0.9, 0.08), "papel", Vector3(0, 1.0, -0.1)), true)
	for k in 5: # la partitura no tiene notas: tiene agujeros
		con.add_child(_tapa_vh(0.06, 0.04, "hueco", Vector3(-0.6 + k * 0.3, 1.3 + 0.14 * (k * 2 % 3), -0.13)), true)
	for s: float in [-1.0, 1.0]: # los fuelles
		for k in 4:
			con.add_child(_caja_vh(Vector3(0.9 - 0.06 * (k % 2), 0.2, 1.1 - 0.06 * (k % 2)), "cuero" if k % 2 else "madera_osc", Vector3(s * 1.95, -0.1 + k * 0.2, 0.1)), true)
	_armazon_ao(con, 0, -1.2)
	var ban := Node3D.new()
	_bloque_vh(ban, Vector3(1.9, 0.12, 0.6), "madera_vieja", Vector3(0, 0.44, 0))
	for s: float in [-1.0, 1.0]:
		ban.add_child(_caja_vh(Vector3(0.12, 0.9, 0.5), "madera_osc", Vector3(s * 0.75, -0.4, 0)), true)
	_armazon_ao(ban, 0, -3.2)
	marca("nota_alma", "nota_alma", "obra", "Tocar la nota que falta", 1.7, -2.6, "Una tecla sola tiene el esmalte gastado, siempre del mismo dedo. La nota sale un poco baja. Todo el vivero se queda quieto. Después alguien, lejos, la silba.")
	# El cañaveral de repuesto y el fueguito de curar cañas.
	for i in 14:
		var en := Vector2(-15.0 + 2.1 * (i % 5) + 0.6 * (i % 2), -9.0 - 1.8 * int(i / 5.0))
		var ca := Node3D.new()
		ca.rotation.x = 0.0
		_palo_vh(ca, Vector3(0, -0.5, 0), Vector3(0.3 * (i % 3 - 1), 3.6 + 0.7 * (i % 4), 0.3 * (i % 2)), 0.17, "brote" if i % 3 else "cana_clara")
		for k in 3:
			_sesgo_vh(ca, Vector3(1.0, 0.03, 0.16), "brote", Vector3(0.1 * (i % 3 - 1) + 0.3 * (k - 1), 1.8 + 0.7 * k, 0.1), Vector3(0, i * 1.3 + k * 2.0, 0.4 * (k % 2 * 2 - 1)))
		_armazon_ao(ca, en.x, en.y)
	for q: Array in [[7.6, -8.6, 0.5], [9.8, -6.0, 1.3]]: # caballetes con cañas a medio agujerear
		var cb := Node3D.new()
		for s: float in [-1.0, 1.0]:
			_palo_vh(cb, Vector3(s * 1.0, -0.3, -0.4), Vector3(s * 1.0, 0.9, 0.15), 0.1, "madera_osc")
			_palo_vh(cb, Vector3(s * 1.0, -0.3, 0.4), Vector3(s * 1.0, 0.9, -0.15), 0.1, "madera_osc")
		cb.add_child(_rollo_vh(0.2, 3.2, "cana_clara", Vector3(0, 0.98, 0)), true)
		for k in 5:
			cb.add_child(_tubo_vh(0.07, 0.07, 0.04, "hueco", Vector3(-1.0 + k * 0.5, 1.16, 0)), true)
		cb.add_child(kit.solid(Vector3(3.2, 1.0, 0.8)), true)
		_armazon_ao(cb, q[0], q[1], q[2])
	fogata(4.2, -10.6)
	pon("lena", 2.6, -12.4, 0.5)
	pon("tienda_lona", 11.6, -11.6, RegionKit.face(11.6, -11.6, 4, -10))
	farol(-5.6, -4.2)
	farol(5.6, -4.2)
	_etiqueta_vh("ÓRGANO DE CAÑAS HUECAS\nSI SUENA, DÉJELO", Vector2(3.0, 0.8), -5.4, -15.6, RegionKit.face(-5.4, -15.6, -4, -24), "indigo", 0.0036)
	inscripcion("organo", 3.4, -6.2, "Papel clavado en el atril", "Afinación: la hace Alma, los martes. (Los martes siguientes no hay nada escrito. Son ciento cuatro martes.)")
	manada("vh_canutos_o", ["bicho_canuto"], 4, -16.0, 6.4, 1.8)
	manada("vh_quenas_o", ["quena_enroscada"], 3, 15.8, 6.0, 1.6)
	manada("vh_tucanes_o", ["tucan_podador"], 3, 1.0, 17.6, 1.8)
	recurso("madera", -18.0, -3.4)
	recurso("hierba", 16.4, -4.8)
	cofre(premio(2), 14.0, -13.4, RegionKit.face(14.0, -13.4, 4, -10))
	plantas(["roca_f", "roca_e"], 6, 18.0, 21.0, 0.8, 1.1)
	zona_mision("vh_canas", "El Órgano de Cañas", 22.0)
