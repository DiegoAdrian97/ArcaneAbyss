extends RefCounted

const DISCIPLINES := {
	"Guerrero": [&"armadura", &"dano_arma_pct"], "Asesino": [&"critico_dano", &"vel_ataque"],
	"Ninja": [&"vel_mov", &"critico_prob"], "Arcano": [&"poder_magico", &"vel_lanzamiento"],
	"Mentalista": [&"mana_max", &"reduccion_enfriamiento"], "Druida": [&"vida_max", &"poder_magico"]
}

static func passives(role: String, level: int) -> Dictionary:
	var out := {}
	if DISCIPLINES.has(role):
		for i in floori(level / 10.0):
			var stat: StringName = DISCIPLINES[role][i % 2]
			out[stat] = out.get(stat, 0.0) + (1.0 if stat in [&"critico_prob", &"reduccion_enfriamiento"] else 3.0)
	return out

# La secuencia de cada rama sigue siendo útil después del examen.
const FLOW := {
	"Berserker":[&"dano_arma_pct",18,"daño de arma"],
	"Centinela":[&"bloqueo_pct",12,"bloqueo"],
	"Destripador":[&"dano_sangrado_pct",25,"daño de sangrado"],
	"Alquimista oscuro":[&"dano_veneno_pct",25,"daño de veneno"],
	"Sombra":[&"critico_dano",24,"daño crítico"],
	"Maestro de ilusiones":[&"vel_mov",18,"velocidad de movimiento"],
	"Piromante":[&"dano_quemados_pct",22,"daño contra quemados"],
	"Criomante":[&"dano_congelados_pct",25,"daño contra congelados"],
	"Dominador":[&"vel_lanzamiento",20,"velocidad de lanzamiento"],
	"Gravitatorio":[&"dano_total_pct",12,"daño total"],
	"Curación y Soporte":[&"vel_lanzamiento",22,"velocidad de lanzamiento"],
	"Tanque":[&"armadura",20,"armadura"]
}
const PATH_LEVEL := 20
## Para ids y flags de la rama.
static func slug(path: String) -> String:
	return path.to_lower().replace(" ", "_").replace("ó", "o")

## Premio de la secuencia de la rama; su cadena de misiones (maestría) lo sube un 50 %.
static func flow_value(path: String) -> float:
	return float(FLOW[path][1]) * (1.5 if GameSession.own_flag(StringName("maestria_" + slug(path)), false) else 1.0)

const PATHS := {
	"Druida": ["Curación y Soporte", "Tanque"],
	"Guerrero": ["Berserker", "Centinela"],
	"Asesino": ["Destripador", "Alquimista oscuro"],
	"Ninja": ["Sombra", "Maestro de ilusiones"],
	"Arcano": ["Piromante", "Criomante"],
	"Mentalista": ["Dominador", "Gravitatorio"]
}
const GUIDE := {
	"Curación y Soporte": ["Auxilio en duelos", "Tus curas directas restauran un 40 % más y limpian un efecto perjudicial. Todas las arboledas curan aliados.", [1,4,3]],
	"Tanque": ["Primera línea", "Recibís un 18 % menos de daño enemigo. Corteza absorbe un 60 % más. El rugido reduce un 20 % el daño enemigo durante 5 s.", [2,4,3]],
	"Berserker": ["Ofensiva de alto riesgo", "Infligís un 30 % más de daño directo y recibís un 20 % más de daño enemigo. Acumulá furia antes de entrar en el grupo.", [0,3,4]],
	"Centinela": ["Defensa y contraataque", "Recibís un 15 % menos de daño enemigo. Tus guardias absorben un 50 % más y Guardia alta duplica el daño del contraataque.", [2,0,7]],
	"Destripador": ["Ejecución de una víctima", "Tus cortes abren heridas de 4 s. Los remates infligen un 35 % más contra enemigos que sangran.", [0,7,4]],
	"Alquimista oscuro": ["Desgaste y debilitamiento", "Tus dagas y toxinas acumulan veneno durante 5 s. Cada víctima envenenada inflige un 20 % menos de daño.", [3,1,4]],
	"Sombra": ["Emboscada letal", "El sigilo dura 2 s más. Tus emboscadas desde el sigilo multiplican el daño por cuatro en lugar de tres.", [6,4,3]],
	"Maestro de ilusiones": ["Engaño y sustitución", "Al ocultarte dejás un doble durante 3 s que distrae hasta 5 enemigos comunes a 8 m. El doble evita el primer golpe esquivable durante ese tiempo.", [1,4,2]],
	"Piromante": ["Daño sostenido y explosiones", "El fuego acumula quemaduras de 5 s. Las novas de fuego ganan un 30 % de radio y el fuego causa un 25 % más contra víctimas en llamas.", [0,13,4]],
	"Criomante": ["Congelación y ruptura", "Los impactos de hielo suman 55 de frío. Tus novas ganan un 25 % de radio y duplican su daño contra enemigos congelados.", [10,3,4]],
	"Dominador": ["Confusión y miedo colectivo", "Las ilusiones se propagan hasta a 3 enemigos cercanos. Rompé el engaño con un pulso para extender el pánico.", [2,6,0]],
	"Gravitatorio": ["Control del terreno", "Los pozos atraen desde un 50 % más lejos. Suspensión y las ilusiones arrastran a los enemigos hacia la víctima.", [2,1,4]]
}

static func path_for(c: CharacterState) -> String:
	if c and c.level >= PATH_LEVEL and c.combat_path in PATHS.get(c.hero_class, []):
		return c.combat_path
	return ""

static func select_path(path: String) -> bool:
	var c := GameSession.character
	if GameSession.in_combat or c.level < PATH_LEVEL or path not in PATHS.get(c.hero_class, []):
		return false
	c.combat_path = path
	QuestService.notify(&"interact", &"elegir_rama")
	return true

static func specialize(s: SpellSpec, c: CharacterState) -> void:
	if not c or c.hero_class != s.role:
		return
	s.path = path_for(c)
	match s.path:
		"Tanque":
			if s.technique == "bark":
				s.shield *= 1.6
		"Centinela":
			if s.technique == "guard":
				s.shield *= 1.5
		"Destripador":
			if s.technique == "cut":
				s.statuses.append({"id": &"sangrado", "seconds": 4.0, "potency": s.damage * 0.16})
		"Alquimista oscuro":
			if s.technique in ["ricochet", "toxin"]:
				s.statuses.append({"id": &"envenenado", "seconds": 5.0, "potency": s.damage * 0.14})
		"Sombra":
			if s.stealth > 0:
				s.stealth += 2.0
				s.description = s.description.replace("4 s de sigilo", "6 s de sigilo")
			s.description = s.description.replace("el triple", "el cuádruple")
		"Piromante":
			if s.element == &"fuego":
				s.statuses.append({"id": &"quemado", "seconds": 5.0, "potency": s.damage * 0.12})
				if s.technique == "nova":
					s.radius *= 1.3
		"Criomante":
			if s.element == &"hielo":
				s.statuses.append({"id": &"helado", "seconds": 4.0, "potency": 55.0})
			if s.technique == "nova":
				s.radius *= 1.25

const WEAPONS := {
	"Druida": ["baston", "varita", "grimorio"],
	"Guerrero": ["espada", "escudo", "mandoble"],
	"Asesino": ["daga", "espada", "arco"],
	"Ninja": ["katana", "espada", "arco"],
	"Arcano": ["baston", "varita", "grimorio"],
	"Mentalista": ["varita", "baston", "grimorio"]
}
const PASSIVES := {
	"Druida": "Ciclo vital · Las semillas potencian tu próxima cura.",
	"Guerrero": "Última línea · Con menos del 40 % de vida, tus técnicas infligen un 20 % más de daño y tus barreras absorben un 30 % más.",
	"Asesino": "Sangre fría · Tus técnicas infligen un 25 % más de daño contra enemigos con menos del 35 % de vida.",
	"Ninja": "Primer golpe · Tus técnicas infligen un 30 % más de daño contra objetivos por encima del 85 % de vida.",
	"Arcano": "Confluencia · Alternar elementos en 6 s aumenta un 20 % el daño del siguiente lanzamiento.",
	"Mentalista": "Fractura mental · Levitar o provocar una ilusión expone al objetivo durante 5 s a un 25 % más de daño de tus técnicas."
}

const RESOURCES := {"Guerrero":"Furia", "Asesino":"Energía", "Ninja":"Ki", "Arcano":"Maná", "Mentalista":"Concentración", "Druida":"Maná"}
const SOURCES := {"Guerrero":"Golpes dados y recibidos.", "Asesino":"Regeneración rápida, remates y bajas.", "Ninja":"Esquivas perfectas, sigilo y emboscadas.", "Arcano":"El maná vuelve tras 1,25 s sin gasto, con rendimiento decreciente. También lo recuperás con básicos y absorción.", "Mentalista":"Control y efectos mentales sostenidos.", "Druida":"Daño infligido y recibido."}

static func summary(role: String) -> String:
	return ROLES[role] + "\n" + PASSIVES[role] + "\n" + RESOURCES[role] + " · " + SOURCES[role] + "\nEquipo compatible · " + ", ".join(WEAPONS[role]).replace("baston", "bastón")

static func accepts(role: String, category: StringName) -> bool:
	return not WEAPONS.has(role) or String(category) in WEAPONS[role]

const ROLES := {
	"Druida": "Protegé al grupo con raíces, curas y corteza viva.",
	"Mentalista": "Telequinesis, levitación y alucinaciones. Interrumpe ataques y dispersa grupos.",
	"Guerrero": "Combate cercano. Golpes de arma, barridos y aturdimientos.",
	"Asesino": "+18 % de velocidad a pie. Irrumpí, rematá y escapá con sigilo breve.",
	"Ninja": "+10 % de velocidad a pie. Movete bajo el humo y prepará emboscadas.",
	"Arcano": "Magia a distancia. Alterná elementos para potenciar el siguiente impacto."
}
const LEVELS := [1,2,3,4,5,6,7,8,9,10,12,14,16,18,20,22,24,26,28,30,33,36,39,42,45,50,55,60,65,70]
# Nombre, patrón de lanzamiento, tipo de daño, recarga, efecto propio.
const SKILLS := {
	"Druida": [
		["Semilla espinosa",0,"fisico",2,"bleed"],
		["Savia vital",1,"arcano",7,"heal"],
		["Corteza viva",2,"fisico",14,"heavy"],
		["Raíces profundas",3,"fisico",12,"slow"],
		["Rugido del oso",4,"fisico",10,"stun"],
		["Espina tóxica",0,"fisico",5,"poison"],
		["Brote protector",1,"arcano",12,"vigor"],
		["Piel de roble",2,"fisico",18,"thorns"],
		["Zarzal",3,"fisico",15,"bleed"],
		["Bramido salvaje",4,"fisico",12,"push"],
		["Semillas gemelas",0,"fisico",7,"fan"],
		["Purificación",1,"arcano",10,"cleanse"],
		["Manto de musgo",2,"arcano",16,"regen"],
		["Claro del alba",3,"arcano",17,"regen"],
		["Llamada de la manada",4,"fisico",15,"mark"],
		["Aguijón veloz",0,"fisico",3,"fast"],
		["Flor de invierno",1,"arcano",14,"vigor"],
		["Armadura de espinas",2,"fisico",20,"thorns"],
		["Bosque venenoso",3,"fisico",18,"venom"],
		["Garra sísmica",4,"fisico",15,"bleed"],
		["Cardo salvaje",0,"fisico",8,"stun"],
		["Renacer",1,"arcano",20,"rescue"],
		["Raíz ancestral",2,"fisico",22,"heavy"],
		["Prado sagrado",3,"arcano",19,"regen"],
		["Aullido del invierno",4,"fisico",16,"slow"],
		["Lluvia de púas",0,"fisico",11,"fan"],
		["Floración plena",1,"arcano",25,"group"],
		["Guardián del bosque",2,"arcano",24,"regen"],
		["Prisión de raíces",3,"fisico",22,"stun"],
		["Furia de la tierra",4,"fisico",20,"finish"],
	],
	"Mentalista": [
		["Pulso mental",0,"gravedad",2,"push"],
		["Suspensión",1,"gravedad",7,"lift"],
		["Falso enemigo",2,"oscuridad",9,"illusion"],
		["Mente blindada",3,"arcano",14,"heavy"],
		["Pozo de presión",4,"gravedad",15,"pull"],
		["Aguja psíquica",0,"arcano",3,"mark"],
		["Mirada perdida",1,"oscuridad",8,"illusion"],
		["Onda expansiva",2,"gravedad",10,"push"],
		["Espejo de miedo",3,"oscuridad",16,"illusion"],
		["Órbita rota",4,"gravedad",18,"lift"],
		["Vector inverso",0,"gravedad",5,"lift"],
		["Laguna mental",1,"arcano",9,"stun"],
		["Eco de pánico",2,"oscuridad",13,"illusion"],
		["Bloqueo sensorial",3,"arcano",18,"stun"],
		["Horizonte de sucesos",4,"gravedad",20,"pull"],
		["Fragmentos de memoria",0,"arcano",7,"fan"],
		["Mandato",1,"gravedad",11,"push"],
		["Estallido cerebral",2,"arcano",14,"stun"],
		["Repulsión",3,"gravedad",17,"push"],
		["Pesadilla colectiva",4,"oscuridad",21,"illusion"],
		["Duda",0,"oscuridad",6,"illusion"],
		["Ascenso forzado",1,"gravedad",12,"lift"],
		["Fractura espacial",2,"gravedad",16,"lift"],
		["Barrera inercial",3,"gravedad",22,"heavy"],
		["Colapso",4,"gravedad",23,"finish"],
		["Juicio interior",0,"oscuridad",8,"finish"],
		["Prisión mental",1,"arcano",15,"stun"],
		["Delirio",2,"oscuridad",18,"illusion"],
		["Reflejo imposible",3,"oscuridad",24,"illusion"],
		["Cielo invertido",4,"gravedad",26,"lift"]],
	"Guerrero": [
		["Tajo abierto", 0, "fisico", 2, "bleed"],
		["Pisotón", 1, "fisico", 9, "stun"],
		["Guardia alta", 2, "fisico", 13, "guard"],
		["Rompeyelmos", 3, "fisico", 8, "mark"],
		["Torbellino", 4, "fisico", 12, "bleed"],
		["Revés", 0, "fisico", 3, "push"],
		["Arremetida", 1, "fisico", 15, "push"],
		["Muralla de hierro", 2, "fisico", 18, "heavy"],
		["Golpe de pomo", 3, "fisico", 6, "stun"],
		["Círculo de acero", 4, "fisico", 14, "mark"],
		["Desgarro", 0, "fisico", 4, "wound"],
		["Martillo sísmico", 1, "fisico", 16, "push"],
		["Escudo remachado", 2, "fisico", 16, "heavy"],
		["Filo del verdugo", 3, "fisico", 13, "finish"],
		["Bastión de picas", 4, "fisico", 18, "slow"],
		["Hender", 0, "fisico", 5, "mark"],
		["Rugido de guerra", 1, "fisico", 11, "fear"],
		["Coraza de roca", 2, "fisico", 20, "heavy"],
		["Mazazo", 3, "fisico", 15, "stun"],
		["Foso de lanzas", 4, "fisico", 16, "wound"],
		["Barrido bajo", 0, "fisico", 4, "slow"],
		["Grito de asedio", 1, "fisico", 18, "bleed"],
		["Guardia del gigante", 2, "fisico", 22, "heavy"],
		["Quebrantahuesos", 3, "fisico", 11, "wound"],
		["Muralla de filos", 4, "fisico", 19, "push"],
		["Corte del campeón", 0, "fisico", 6, "finish"],
		["Choque de escudos", 1, "fisico", 14, "stun"],
		["Última defensa", 2, "fisico", 24, "heavy"],
		["Juicio del titán", 3, "fisico", 18, "finish"],
		["Avalancha", 4, "fisico", 21, "stun"],
	],
	"Asesino": [
		["Corte fugaz", 0, "fisico", 1.6, "bleed"],
		["Daga gemela", 1, "fisico", 4, "bounce"],
		["Sangre robada", 2, "oscuridad", 5, "drain"],
		["Aguja tóxica", 3, "fisico", 7, "poison"],
		["Degüello", 4, "fisico", 13, "finish"],
		["Paso de la víbora", 0, "fisico", 6, "rush"],
		["Abanico de cuchillos", 1, "fisico", 7, "fan"],
		["Mordedura", 2, "fisico", 6, "bleed"],
		["Ácido negro", 3, "fisico", 10, "mark"],
		["Punto ciego", 4, "oscuridad", 10, "stun"],
		["Picadura", 0, "fisico", 3, "poison"],
		["Cuchilla curva", 1, "fisico", 6, "bleed"],
		["Pacto carmesí", 2, "oscuridad", 8, "wound"],
		["Púa paralizante", 3, "fisico", 11, "stun"],
		["Misericordia", 4, "fisico", 15, "finish"],
		["Retirada fugaz", 0, "fisico", 8, "escape"],
		["Dardos de víbora", 1, "fisico", 8, "poison"],
		["Cosecha", 2, "fisico", 9, "finish"],
		["Nube de cicuta", 3, "fisico", 14, "venom"],
		["Tajo nocturno", 4, "oscuridad", 14, "mark"],
		["Doble filo", 0, "fisico", 4, "wound"],
		["Rebote mortal", 1, "fisico", 10, "bounce"],
		["Tributo", 2, "oscuridad", 11, "drain"],
		["Espina de acero", 3, "fisico", 12, "slow"],
		["Corte arterial", 4, "fisico", 16, "wound"],
		["Filo de viuda", 0, "fisico", 5, "venom"],
		["Lluvia de acero", 1, "fisico", 13, "fan"],
		["Último aliento", 2, "oscuridad", 14, "finish"],
		["Miasma", 3, "fisico", 18, "venom"],
		["Contrato final", 4, "fisico", 20, "finish"],
	],
	"Ninja": [
		["Shuriken", 0, "fisico", 2, "fast"],
		["Cortina de humo", 1, "fisico", 14, "hide"],
		["Bomba de clavos", 2, "fisico", 7, "bleed"],
		["Hoja oculta", 3, "fisico", 5, "ambush"],
		["Abrojos", 4, "fisico", 12, "slow"],
		["Estrella triple", 0, "fisico", 5, "fan"],
		["Paso velado", 1, "oscuridad", 11, "hide"],
		["Petardo", 2, "fisico", 8, "stun"],
		["Corte de seda", 3, "fisico", 4, "bleed"],
		["Hilo de alarma", 4, "fisico", 14, "mark"],
		["Kunai", 0, "fisico", 3, "mark"],
		["Reflejo de luna", 1, "fisico", 17, "heavy"],
		["Bomba de choque", 2, "fisico", 12, "push"],
		["Ataque fantasma", 3, "oscuridad", 8, "ambush"],
		["Red de espinas", 4, "fisico", 16, "slow"],
		["Aguja de viento", 0, "fisico", 3.5, "push"],
		["Niebla gris", 1, "fisico", 16, "hide"],
		["Carga sónica", 2, "fisico", 10, "stun"],
		["Golpe de garganta", 3, "fisico", 7, "stun"],
		["Círculo de sombras", 4, "oscuridad", 18, "wound"],
		["Disco serrado", 0, "fisico", 4, "wound"],
		["Manto de ceniza", 1, "fisico", 19, "hide"],
		["Mina de esquirlas", 2, "fisico", 15, "bleed"],
		["Danza silenciosa", 3, "fisico", 10, "finish"],
		["Trampa de alambre", 4, "fisico", 20, "push"],
		["Lluvia de kunais", 0, "fisico", 9, "fan"],
		["Noche sin luna", 1, "oscuridad", 22, "hide"],
		["Sol naciente", 2, "fisico", 18, "push"],
		["Ejecución silenciosa", 3, "oscuridad", 15, "ambush"],
		["Prisión de cadenas", 4, "fisico", 22, "stun"],
	],
	"Arcano": [
		["Chispa", 0, "fuego", 2, "burn"],
		["Relámpago", 1, "electricidad", 6, "bounce"],
		["Égida", 2, "arcano", 15, "drain"],
		["Lanza de hielo", 3, "hielo", 10, "slow"],
		["Estrella caída", 4, "fuego", 18, "burn"],
		["Orbe de fuerza", 0, "arcano", 3, "push"],
		["Enlace umbrío", 1, "oscuridad", 8, "mark"],
		["Piel glacial", 2, "hielo", 17, "heavy"],
		["Haz de plasma", 3, "electricidad", 12, "mark"],
		["Estallido astral", 4, "arcano", 18, "push"],
		["Cometa", 0, "hielo", 4, "slow"],
		["Arco voltaico", 1, "electricidad", 10, "stun"],
		["Velo astral", 2, "oscuridad", 16, "drain"],
		["Aliento solar", 3, "fuego", 14, "burn"],
		["Silencio del vacío", 4, "oscuridad", 16, "mark"],
		["Misiles arcanos", 0, "arcano", 6, "fan"],
		["Espiral", 1, "arcano", 12, "push"],
		["Corona de fuego", 2, "fuego", 19, "heavy"],
		["Desintegración", 3, "arcano", 16, "finish"],
		["Invierno eterno", 4, "hielo", 20, "stun"],
		["Esfera oscura", 0, "oscuridad", 5, "mark"],
		["Cadena de escarcha", 1, "hielo", 9, "slow"],
		["Barrera de fase", 2, "arcano", 20, "heavy"],
		["Río de estrellas", 3, "arcano", 15, "push"],
		["Tempestad", 4, "electricidad", 19, "stun"],
		["Fragmentación", 0, "hielo", 8, "fan"],
		["Resonancia", 1, "arcano", 14, "bounce"],
		["Firmamento", 2, "arcano", 23, "heavy"],
		["Vacío absoluto", 3, "oscuridad", 18, "finish"],
		["Supernova", 4, "fuego", 24, "burn"],
	],
}
# Forma, modificador, nombre, alcance, recarga, potencia, efecto.
const ROWS := {
	"Druida": [
		["proyectil","ninguno","",26,2,0.82,"seed"],
		["escudo","ninguno","",12,9,1.0,"bloom"],
		["escudo","persistencia","",0,15,0.8,"bark"],
		["area","ninguno","",16,14,0.55,"grove"],
		["area","explosion","",0,12,0.65,"roar"]],
	"Mentalista": [
		["proyectil","ninguno","",25,2,0.84,"pulse"],
		["rayo","ninguno","",20,7,0.8,"mind"],
		["proyectil","explosion","",22,10,0.85,"echo"],
		["escudo","ninguno","",0,14,1.0,"mindguard"],
		["area","explosion","",16,18,0.7,"collapse"]],
	"Guerrero": [
		["rayo","ninguno","Tajo",3.4,2.3,0.78,"slash"],
		["area","explosion","Ruptura",0,12,0.58,"quake"],
		["escudo","persistencia","Baluarte",0,16,1.0,"guard"],
		["rayo","explosion","Martillazo",3.8,10,0.66,"stun"],
		["area","ninguno","Cerco",0,14,1.12,"ring"]],
	"Asesino": [
		["rayo","ninguno","Puñalada",3.0,1.6,0.52,"cut"],
		["proyectil","encadenamiento","Daga errante",18,5,0.88,"ricochet"],
		["rayo","absorcion","Colmillo",3.4,5,1.05,"fang"],
		["proyectil","persistencia","Veneno",16,7,0.95,"toxin"],
		["rayo","explosion","Sentencia",4,13,0.85,"execute"]],
	"Ninja": [
		["proyectil","ninguno","Shuriken",22,2,0.9,"star"],
		["escudo","ninguno","Velo",0,14,1.0,"veil"],
		["proyectil","explosion","Bomba",18,7,1.05,"bomb"],
		["rayo","ninguno","Hoja oculta",3.5,5,1.05,"ambush"],
		["area","persistencia","Trampa",12,16,0.92,"trap"]],
	"Arcano": [
		["proyectil","ninguno","Orbe",30,2,1.0,"orb"],
		["rayo","encadenamiento","Arco",24,7,1.05,"chain"],
		["escudo","absorcion","Égida",0,17,1.0,"ward"],
		["rayo","persistencia","Torrente",20,13,1.0,"stream"],
		["area","explosion","Cataclismo",18,18,1.0,"nova"]]
}

static func row(role: String, i: int) -> Array:
	return ROWS[role][SKILLS[role][i][1]]

static func token(role: String, i: int) -> String:
	return "cl_" + role + "_" + str(i)

static func key(role: String, i: int) -> StringName:
	var r := row(role, i)
	return StringName("%s.%s.%s" % [SKILLS[role][i][2], r[0], token(role, i)])

static func title(role: String, i: int) -> String:
	return SKILLS[role][i][0]

static func index(role: String, k: StringName) -> int:
	if ROWS.has(role):
		var i := int(String(k).get_slice("_", 2))
		if i >= 0 and i < LEVELS.size() and key(role, i) == k:
			return i
	return -1

static func allowed(c: CharacterState, k: StringName) -> bool:
	var i := index(c.hero_class, k)
	return i >= 0 and c.level >= LEVELS[i]

## Maestría de la técnica `i`: sube a los 10, 20 y 30 niveles de haberla aprendido.
static func rank_at(level: int, i: int) -> int:
	return mini(3, floori(maxi(0, level - int(LEVELS[i])) / 10.0))

static func mastery(level: int) -> float:
	return 1.0 + 0.005 * clampi(level - 1, 0, 99)

const COMBOS := {
	"slash": "Cada enemigo herido genera 1 de furia (máx. 3, dura 8 s).",
	"guard": "Mientras te cubrís (4 s), recibir un golpe genera 2 de furia.",
	"quake": "Consume furia para ampliar la onda un 20 % por carga.",
	"stun": "Gasta la furia para quebrar la guardia (+25 % de daño por carga).",
	"ring": "Girá mientras avanzás. Cada carga de furia añade un pulso.",
	"cut": "Genera un punto de combo sobre la víctima (máx. 3, duran 7 s).",
	"ricochet": "Cada víctima de la daga recibe un punto de combo durante 7 s.",
	"toxin": "El impacto inicial prepara un punto de combo por víctima.",
	"fang": "Consume puntos de la víctima para recuperar un 3 % de vida por punto.",
	"execute": "Consume puntos de la víctima para infligir +35 % por punto. Recupera un 10 % de energía al rematar.",
	"trap": "La trampa queda armada 9 s. Se activa por proximidad o al lanzar una bomba.",
	"bomb": "Detona a distancia tus trampas activas con un 40 % más de radio.",
	"star": "Desde el sigilo, lanza dos estrellas adicionales en abanico.",
	"veil": "Prepará una trampa sin romper el sigilo, luego atacá desde las sombras.",
	"ambush": "Desde el sigilo, golpear vuelve a habilitar tus estrellas.",
	"pulse": "Derriba a los suspendidos. Rompe una ilusión y aturde a los enemigos cercanos.",
	"mind": "Combiná el control con un pulso antes de que el enemigo se recupere.",
	"echo": "Usá un pulso durante la ilusión para propagar el pánico.",
	"collapse": "Crea un pozo que arrastra enemigos durante 2 s antes del impacto.",
	"mindguard": "Con la barrera preparada, tu próximo pulso también levita (6 s).",
	"orb": "Tras una cadena, el orbe se divide en tres proyectiles.",
	"chain": "Tras un orbe, la descarga vuelve a saltar a dos enemigos más.",
	"ward": "Tras la barrera, el siguiente torrente consume la mitad de maná de mantenimiento.",
	"stream": "Después de una barrera cuesta menos mantenerlo. Prepara una segunda nova.",
	"nova": "Tras un torrente, repite la explosión al 50 % de potencia."
}

const GUARDS := [
	"Un bloqueo prepara el próximo contraataque frontal (+50 %).",
	"Bloquear empuja a los atacantes cercanos.",
	"Bloquear aturde al atacante durante 1 s.",
	"Bloquear recupera un 12 % de resistencia.",
	"Bloquear atrae al atacante hacia vos.",
	"Bloquear habilita otro pisotón."
]

## Potencia por impacto y coste en puntos a nivel 1. Las áreas explosivas
## ya detonan por dos, los campos y canales hacen varios impactos por uso.
const ECONOMY := {
	"slash": Vector2(0.94, 9), "quake": Vector2(0.82, 24), "guard": Vector2(1, 18),
	"stun": Vector2(0.80, 21), "ring": Vector2(0.84, 23),
	"cut": Vector2(0.96, 10), "ricochet": Vector2(0.94, 16), "fang": Vector2(0.85, 21),
	"toxin": Vector2(0.87, 18), "execute": Vector2(0.76, 26),
	"star": Vector2(0.92, 10), "veil": Vector2(1, 18), "bomb": Vector2(0.86, 22),
	"ambush": Vector2(0.89, 23), "trap": Vector2(0.89, 19),
	"orb": Vector2(1.0, 10), "chain": Vector2(0.94, 18), "ward": Vector2(1, 28),
	"stream": Vector2(0.88, 21), "nova": Vector2(0.78, 32),
	"pulse": Vector2(0.92, 9), "mind": Vector2(0.85, 15), "echo": Vector2(0.86, 18),
	"mindguard": Vector2(1, 19), "collapse": Vector2(0.78, 26),
	"seed": Vector2(0.92, 9), "bloom": Vector2(1, 17), "bark": Vector2(1, 21),
	"grove": Vector2(0.87, 23), "roar": Vector2(0.81, 24)
}

## Pausa entre variantes de un mismo estallido. Las otras familias y
## habilidades de preparación permanecen disponibles para encadenar.
static func shared_pause(s: SpellSpec) -> float:
	if s.technique in ["quake", "nova", "collapse", "roar"] and s.cooldown > 0.0:
		return minf(s.cooldown * 0.18, 2.6)
	return 0.0

static func technique_cost(s: SpellSpec, level: int, st: StatBlock, weight: float) -> float:
	var values: Vector2 = ECONOMY[s.technique]
	# Escala con la reserva natural, nunca con el maná ganado por equipo o voluntad.
	var natural := Formulas.BASE_MANA + Formulas.MANA_PER_LEVEL * (clampi(level, 1, Formulas.MAX_LEVEL) - 1)
	var reduction := clampf(st.get_stat(&"reduccion_costo") * 0.01, 0.0, 0.75)
	var points := values.y * sqrt(weight)
	if s.effect in ["rush", "escape"]:
		points = 14.0
	elif s.effect in ["group", "venom", "drain"]:
		points *= 1.10
	return natural * minf(points / Formulas.BASE_MANA, 0.40) * (1.0 - reduction)

static func tune(s: SpellSpec, role: String, level: int, st: StatBlock) -> void:
	var i := index(role, s.key)
	if i < 0:
		return
	var r := row(role, i)
	s.name = title(role, i)
	s.technique = r[6]
	s.role = role
	s.range = r[3]
	var skill: Array = SKILLS[role][i]
	s.effect = skill[4]
	s.physical = skill[2] == "fisico"
	if s.physical:
		s.statuses.clear()
		s.color = Color("dec394")
	s.cooldown = skill[3] * (1.0 - clampf(st.get_stat(&"reduccion_enfriamiento") / 100.0, 0.0, 0.6))
	var weight := clampf(pow(float(skill[3]) / float(r[4]), 0.55), 0.7, 1.8)
	s.damage *= float(r[5]) * weight
	s.cost = technique_cost(s, level, st, weight)
	s.shield *= weight
	s.description = {"proyectil":"Disparo a distancia.", "escudo":"Barrera defensiva.", "rayo":"Ataque dirigido.", "area":"Ataque de zona."}[s.form]
	if s.technique in ["slash","cut","stun","execute","ambush","fang"]:
		s.damage += st.get_stat(&"dano_arma") * 0.65
		s.description = "Golpe frontal a corta distancia. Suma parte del daño del arma."
	# El daño de arma comparte el ajuste de la técnica.
	var economy: Vector2 = ECONOMY[s.technique]
	s.damage *= economy.x
	if s.technique in ["quake","ring"]:
		s.description = "Golpea alrededor del guerrero."
	if s.effect == "stun":
		s.statuses.append({"id": &"aturdido", "seconds": 0.35 if s.technique == "slash" else 1.2, "potency": 1.0})
		s.description += " Aturde al impactar."
	if s.effect == "slow" and s.physical:
		s.description += " Lesiona las piernas y reduce la velocidad un 35 % durante 3 s."
	elif s.effect in ["bleed","wound","poison","venom","mark","slow","burn","fear"]:
		var status: StringName = {"bleed": &"sangrado","wound": &"sangrado","poison": &"envenenado","venom": &"envenenado","mark": &"marcado","slow": &"helado","burn": &"quemado","fear": &"aturdido"}[s.effect]
		var power := 35.0 if s.effect in ["slow","mark"] else s.damage * 0.12
		var duration := 5.0 if s.effect in ["wound","venom"] else (0.8 if s.effect == "fear" else 3.0)
		s.statuses.append({"id":status,"seconds":duration,"potency":power})
	if s.effect == "fan":
		s.count += 2
		s.damage *= 0.55
		s.description += " Dispara dos proyectiles extra."
	if s.effect == "bounce":
		s.jumps += 2
	if s.effect == "heavy":
		s.shield *= 1.3
	if s.effect == "drain":
		s.absorb *= 1.25
	if s.effect == "finish":
		s.description += " +100 % de daño base bajo el 35 % de vida." if s.technique == "execute" else " Doble daño contra objetivos por debajo del 35 % de vida."
	if role == "Guerrero" and s.technique == "stun":
		s.description += " +35 % de daño contra objetivos con sangrado."
	if role == "Asesino" and s.technique == "execute":
		s.description += " +40 % si el objetivo está envenenado. Los bonos del remate se suman."
	if s.technique == "guard":
		s.shield *= 1.4
	var rank := rank_at(level, i)
	s.mastery = rank
	if rank > 0:
		s.damage *= 1.0 + 0.06 * rank
		s.shield *= 1.0 + 0.06 * rank
		s.cooldown *= 1.0 - 0.03 * rank

	s.damage *= mastery(level)
	s.shield *= mastery(level)
	if s.effect == "lift":
		s.description += " Eleva al enemigo durante 1,5 s."
	if s.effect == "illusion":
		s.description += " " + String(MindEffect.TEXT[MindEffect.kind_of(s.name)])
	if s.effect == "push":
		s.description += " Empuja al objetivo."
	if s.effect == "pull":
		s.description += " Atrae a los enemigos al centro."
	if s.effect == "hide":
		s.stealth = 4.0
		s.shield = 0
		s.damage = 0
		s.description = "4 s de sigilo frente a enemigos comunes. Atacar rompe el sigilo."
	if s.effect == "ambush":
		s.description += " Desde el sigilo inflige el triple de daño."
	if s.effect == "fast":
		s.speed *= 1.5
	if role == "Arcano":
		s.description += " Alternar elemento en 6 s otorga +20 % de daño."
	s.description += " " + String(COMBOS.get(s.technique, ""))
	if (role == "Druida" and i in [3,13,23]) or (role == "Arcano" and i == 5):
		s.catalyst = &"agua"
		s.description += " Empapa durante 5 s. Combiná con hielo o electricidad."
	if (role == "Ninja" and i == 15) or (role == "Druida" and i == 9) or (role == "Arcano" and i == 16):
		s.catalyst = &"viento"
		s.description += " El viento propaga el fuego durante 5 s."
	if role == "Druida":
		s.color = Color("76dc90")
		match s.technique:
			"seed": s.description += " Un impacto mejora un 50 % tu próxima cura durante 6 s."
			"bloom":
				s.damage = 0
				s.shield = 0
				s.description = "Cura al aliado más herido en 12 m, incluyéndote." + str({"vigor":" También restaura resistencia.", "cleanse":" Limpia un efecto negativo.", "rescue":" Cura el doble por debajo del 35 %.", "group":" Alcanza hasta cinco aliados."}.get(s.effect, ""))
			"bark": s.description = "Corteza protectora." + (" Devuelve daño al atacante." if s.effect == "thorns" else (" Regenera vida." if s.effect == "regen" else " Absorción reforzada."))
			"grove": s.description += " Arboleda persistente." + (" Cura a los aliados." if s.effect == "regen" else "")
			"roar": s.description += " Rugido alrededor tuyo."
	if role in ["Ninja", "Mentalista", "Druida"] and i == 0:
		s.cost = 0.0
	if s.technique == "guard":
		s.description += " " + String(GUARDS[floori(i / 5.0)]) + " Una vez por guardia al absorber daño."
	if s.technique == "mindguard":
		s.description += " El primer atacante común que golpee la barrera persigue una ilusión."
	if role == "Arcano":
		s.description += " Ventana de combo: 6 s."
	if s.effect in ["rush", "escape"]:
		s.damage = 0.0
		s.statuses.clear()
		s.range = 0.0
		s.dash = Vector2(0, 5 if s.effect == "rush" else -4)
		s.stealth = 1.5 if s.effect == "rush" else 0.8
		s.description = "Avanzá 5 m con 1,5 s de sigilo." if s.effect == "rush" else "Retrocedé 4 m con 0,8 s de sigilo."
		s.description += " Desde el sigilo, tu próximo golpe cuerpo a cuerpo inflige +50 % de daño."
	elif role == "Ninja" and i == 6:
		s.dash = Vector2(0, 3.5)
		s.description += " Avanzá 3,5 m bajo el humo."
	elif role == "Ninja" and i == 16:
		s.dash = Vector2(3, 0)
		s.description += " Desplazate 3 m hacia el lado que pulses (derecha por defecto)."
	if shared_pause(s) > 0.0:
		s.description += " Pausa entre variantes de esta técnica de %.1f s." % shared_pause(s)
	if rank > 0:
		s.description += " Maestría %d · +%d %% daño y barrera, −%d %% enfriamiento." % [rank, 6 * rank, 3 * rank]
