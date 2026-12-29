extends RefCounted
## Tablas de las pruebas de clase. El motor es class_trial.gd.
##
## Paso: {text, hint ({acción} = tecla), say (frase del instructor), cond (String o Array), n, foes [[id, cuántos]],
##   waves [[[id, cuántos]]], tech [índices de class_kit; Q y E, prestadas], lend {ranura: objeto}, demo [clip, elemento],
##   distinct "target"|"cond", within, limit (s), frozen, goal "detras"|"pergamino", gate "capitan"|"elemental"|"control",
##   villagers, wounded, hurt, brazier, seq [índices], hp (multiplicador de vida)}
## cond: hit arma basic counter interrupt remate dominio vital sombras decoy kill cast move:N tech:X effect:X status:X elem:X
##   block dodge dash endure shielded heal selfheal form charged sneak take chain

const DAGGERS := {&"arma_principal": &"daga_hierro", &"arma_secundaria": &"daga_hierro"}
const KATANA := {&"arma_principal": &"katana"}
const GREAT := {&"arma_principal": &"mandoble", &"arma_secundaria": &""}

## Primeros pasos, iguales para todas: golpear, juntar el recurso, elegir la técnica, ponerla en Q y usarla.
## `id` marca qué resaltan el HUD y el Grimorio; `mana` es con cuánto recurso arranca el paso.
const HIT := {"id": &"golpear", "text": "Golpeá con tu arma", "hint": "Apuntale y apretá {atacar}.", "say": "Primero lo primero: pegale.",
	"cond": "hit", "n": 3, "foes": [["esbirro_oseo", 1]], "hp": 4.0, "demo": ["attack_a", "fisico"]}
const PICK := {"id": &"grimorio", "text": "Elegí tu primera técnica", "hint": "Abrí el Grimorio con {grimorio}.",
	"say": "Ya pegás. Ahora elegí qué más sabés hacer.", "cond": "grimorio", "n": 1}
const EQUIP := {"id": &"equipar", "text": "Ponela en la casilla Q", "hint": "En el Grimorio, tocá la casilla resaltada o apretá {habilidad_q}.",
	"say": "Lo que no tenés a mano no existe.", "cond": "equip_q", "n": 1}
const USE := {"id": &"usar", "text": "Usá tu técnica contra el enemigo", "hint": "Cerrá el Grimorio, apuntale y apretá {habilidad_q}.",
	"say": "Ahora mostrame.", "cond": "cast", "n": 2, "foes": [["esbirro_oseo", 1]], "hp": 6.0}

const TRIALS := {
	"Guerrero": {"title": "La prueba del acero", "npc": &"instructor_guerrero", "prize": &"prueba_guerrero",
		"end": "Aguantaste. Esto era mío; ahora es tuyo.", "steps": [
		HIT, {"id": &"recurso", "text": "Juntá furia", "hint": "Seguí golpeando con {atacar}: la barra de furia sube.",
			"say": "La furia no se pide. Se gana pegando. Mirá.", "cond": "hit", "n": 5, "mana": 0.0, "foes": [["esbirro_oseo", 2]], "hp": 3.0, "demo": ["attack_a", "fisico"]}, PICK, EQUIP, USE,
		{"text": "Bloqueá y contraatacá", "hint": "Mantené {secundario} y, apenas pare el golpe, respondé con {atacar}.",
			"say": "Primero el hierro, después la respuesta. En ese orden.", "cond": "counter", "n": 2, "foes": [["bandolero", 1]], "hp": 2.0, "demo": ["block", "fisico"]},
		{"text": "Interrumpí un ataque", "hint": "Cuando levante el arma, pegale antes de que baje: {atacar}.",
			"say": "Un golpe que no sale no lastima. Cortáselo.", "cond": "interrupt", "n": 2, "foes": [["bandolero", 1]], "hp": 2.5, "demo": ["attack_b", "fisico"]},
		{"text": "Rompé la guardia", "hint": "Tres golpes seguidos le abren la guardia. Rematá con {accion_clase}.",
			"say": "Tres seguidos y se abre. Ahí no dudes.", "cond": "remate", "n": 1, "foes": [["guardia_orden", 1]], "hp": 3.0, "demo": ["attack_c", "fisico"]},
		{"text": "Peleá contra varios", "hint": "Que no te rodeen. Bajá a los tres con {atacar} y {esquivar}.",
			"say": "Tres a la vez. Movete o sos el muñeco.", "cond": "kill", "n": 3, "foes": [["esbirro_oseo", 3]], "demo": ["attack_a", "fisico"]},
		{"text": "Probá el mandoble (prestado)", "hint": "Pesa. Mantené {atacar} para el golpe fuerte.",
			"say": "Te lo presto. Con dos manos no hay escudo: pegás primero.", "cond": "arma", "n": 4, "foes": [["guardia_orden", 1]], "hp": 3.0, "lend": GREAT, "demo": ["attack_c", "fisico"]},
		{"text": "Capitán acorazado", "hint": "La coraza aguanta casi todo. Esquivá su golpe fuerte y pegá mientras se recupera.",
			"say": "Última. Su coraza no se rompe: se espera.", "cond": "kill", "n": 1, "foes": [["guardia_orden", 1]], "hp": 3.0, "gate": "capitan", "demo": ["attack_c", "fisico"]},
	]},
	"Asesino": {"title": "El contrato silencioso", "npc": &"instructor_asesino", "prize": &"prueba_asesino",
		"end": "Contrato cumplido. Sin ruido, como me gusta.", "arms": DAGGERS, "steps": [
		HIT, {"id": &"recurso", "text": "Cuidá la energía", "hint": "Seguí golpeando con {atacar}: las técnicas gastan energía y vuelve sola.",
			"say": "Dos hojas. Una distrae, la otra cobra.", "cond": "arma", "n": 6, "mana": 0.0, "foes": [["esbirro_oseo", 2]], "hp": 3.0, "demo": ["attack_a", "fisico"]}, PICK, EQUIP, USE,
		{"text": "Desplazate rápido", "hint": "Apretá {esquivar} mientras te movés. Nunca te quedes plantado.",
			"say": "El que se queda quieto, paga.", "cond": "dash", "n": 3, "foes": [["bandolero", 1]], "demo": ["dodge", "fisico"]},
		{"text": "Veneno y sangrado", "hint": "{habilidad_q} tira la aguja con veneno. {habilidad_e} corta y deja sangrando.",
			"say": "Envenená primero, abrí después. El reloj trabaja para vos.", "cond": ["status:envenenado", "status:sangrado"], "n": 2, "distinct": "cond",
			"tech": [3, 0], "foes": [["guardia_orden", 1]], "hp": 3.0, "demo": ["attack_b", "veneno"]},
		{"text": "Encadená ejecuciones", "hint": "Tres bajas, con menos de 6 s entre una y otra.", "say": "Uno. Dos. Tres. Sin respirar en el medio.",
			"cond": "kill", "n": 3, "within": 6.0, "foes": [["esbirro_oseo", 3]], "hp": 0.5, "demo": ["attack_a", "fisico"]},
		{"text": "Administrá la energía", "hint": "Cortá con {habilidad_q} cuatro veces. Si te quedás sin energía, esperá un segundo.",
			"say": "La energía vuelve sola. La paciencia, no.", "cond": "move:0", "n": 4, "tech": [0], "foes": [["guardia_orden", 1]], "hp": 4.0, "demo": ["attack_b", "fisico"]},
		{"text": "Golpeá el punto vital", "hint": "Marcá con {accion_clase} y pegale al marcado.", "say": "Todos tienen un lugar donde duele de verdad.",
			"cond": "vital", "n": 3, "foes": [["guardia_orden", 1]], "hp": 4.0, "demo": ["attack_c", "fisico"]},
		{"text": "Tres objetivos antes de la guardia", "hint": "Bajá a los tres antes de que se acabe el reloj.",
			"say": "La guardia llega en noventa. Que no encuentren nada.", "cond": "kill", "n": 3, "limit": 90.0, "foes": [["bandolero", 3]], "hp": 1.5, "demo": ["attack_a", "fisico"]},
	]},
	"Ninja": {"title": "El camino de las sombras", "npc": &"instructor_ninja", "prize": &"prueba_ninja",
		"end": "Entraste y saliste. Nadie va a saber que estuviste.", "arms": KATANA, "steps": [
		HIT, {"id": &"recurso", "text": "Juntá ki", "hint": "Seguí golpeando con {atacar}: cada corte junta ki.",
			"say": "El ki se gana cortando.", "cond": "arma", "n": 4, "mana": 0.0, "foes": [["esbirro_oseo", 2]], "hp": 3.0, "demo": ["attack_a", "fisico"]}, PICK, EQUIP, USE,
		{"text": "Entrá en sigilo", "hint": "{habilidad_q} tira la cortina de humo y dejan de verte.", "say": "Primero desaparecé. Después decidí.",
			"cond": "move:1", "n": 1, "tech": [1], "foes": [["bandolero", 1]], "frozen": true, "demo": ["cast", "arcano"]},
		{"text": "Leé su campo de visión", "hint": "El cono del suelo es lo que ve. Llegá a su espalda sin pisarlo.",
			"say": "Sus ojos terminan donde termina el cono.", "cond": "sneak", "n": 1, "goal": "detras", "foes": [["bandolero", 1]], "frozen": true, "demo": ["dodge", "fisico"]},
		{"text": "Esquiva perfecta", "hint": "Apretá {esquivar} justo cuando el golpe está por llegar.", "say": "Ni antes ni después. Justo.",
			"cond": "dodge", "n": 2, "foes": [["bandolero", 1]], "hp": 3.0, "demo": ["dodge", "fisico"]},
		{"text": "Cortá con la katana", "hint": "Golpeá con {atacar}. Mantené para el corte fuerte.", "say": "Un corte entero vale más que cinco apurados.",
			"cond": "arma", "n": 5, "foes": [["guardia_orden", 1]], "hp": 3.0, "demo": ["attack_c", "fisico"]},
		{"text": "Distraé con un doble", "hint": "Apretá {accion_clase} justo antes de que te pegue: queda un doble en tu lugar.",
			"say": "Que le pegue al que no sos.", "cond": "decoy", "n": 1, "foes": [["bandolero", 1]], "hp": 3.0, "demo": ["cast", "arcano"]},
		{"text": "Atacá desde las sombras", "hint": "Entrá por la espalda, fuera del cono, y cortá con {atacar}.", "say": "El mejor golpe es el que no esperan.",
			"cond": "sombras", "n": 2, "foes": [["bandolero", 2]], "frozen": true, "demo": ["attack_b", "oscuridad"]},
		{"text": "Robá el pergamino", "hint": "Tres guardias. Que no te vean. Tomá el pergamino con {interactuar}. {habilidad_q} tira humo.",
			"say": "No quiero muertos. Quiero el pergamino.", "cond": "take", "n": 1, "goal": "pergamino", "tech": [1], "foes": [["bandolero", 3]], "frozen": true,
			"demo": ["dodge", "fisico"]},
	]},
	"Arcano": {"title": "El despertar elemental", "npc": &"instructor_arcano", "prize": &"prueba_arcano",
		"end": "Fascinante. No explotó nada que me importara.", "steps": [
		HIT, {"id": &"recurso", "text": "Juntá maná", "hint": "Acertá con {atacar}: el disparo del arma te devuelve maná.",
			"say": "Todo hechizo se paga. El arma es cómo cobrás.", "cond": "basic", "n": 6, "mana": 0.0, "foes": [["esbirro_oseo", 2]], "hp": 3.0, "demo": ["cast", "arcano"]}, PICK, EQUIP, USE,
		{"text": "Canalizá un torrente", "hint": "Mantené {habilidad_q} apuntando al enemigo.", "say": "No lo tires. Sostenelo.",
			"cond": "tech:stream", "n": 5, "tech": [3], "foes": [["guardia_orden", 1]], "hp": 4.0, "demo": ["cast_big", "hielo"]},
		{"text": "Fuego y hielo", "hint": "{habilidad_q} tira fuego y {habilidad_e} tira hielo. Acertá con los dos.",
			"say": "Alternar rinde más. La teoría es mía, el daño tuyo.", "cond": ["elem:fuego", "elem:hielo"], "n": 2, "distinct": "cond", "tech": [0, 3],
			"foes": [["bandolero", 1]], "hp": 3.0, "demo": ["cast", "fuego"]},
		{"text": "Cargá el hechizo", "hint": "Mantené {habilidad_q} hasta que crezca y soltá.", "say": "La paciencia también es una escuela.",
			"cond": "charged", "n": 2, "tech": [0], "foes": [["guardia_orden", 1]], "hp": 4.0, "demo": ["cast_big", "fuego"]},
		{"text": "Alcanzá a un grupo", "hint": "Apuntá al suelo, en el medio, y soltá con {habilidad_q}.", "say": "Tres juntos son un solo blanco, bien mirado.",
			"cond": "tech:nova", "n": 3, "distinct": "target", "tech": [4], "foes": [["esbirro_oseo", 4]], "hp": 2.0, "demo": ["cast_big", "fuego"]},
		{"text": "Protegete con la barrera", "hint": "Levantá la Égida con {habilidad_q} y aguantá un golpe.", "say": "Un sabio muerto no publica.",
			"cond": "shielded", "n": 2, "tech": [2], "foes": [["bandolero", 1]], "hp": 3.0, "demo": ["block", "arcano"]},
		{"text": "Tres oleadas y un elemental", "hint": "Mirá a qué es débil el elemental: {habilidad_q} fuego, {habilidad_e} hielo.",
			"say": "Examen final. Leé antes de tirar.", "cond": "kill", "n": 7, "tech": [0, 3], "gate": "elemental",
			"waves": [[["esbirro_oseo", 2]], [["esbirro_oseo", 3]], [["bandolero", 1]], [["hechicero", 1]]], "demo": ["cast_big", "fuego"]},
	]},
	"Mentalista": {"title": "Más allá de la percepción", "npc": &"instructor_mentalista", "prize": &"prueba_mentalista",
		"end": "Ya no mirás como antes. Se te nota.", "steps": [
		HIT, {"id": &"recurso", "text": "Juntá concentración", "hint": "Acertá con {atacar}: cada impacto te concentra.",
			"say": "Antes de mover algo, quedate quieto por dentro.", "cond": "basic", "n": 5, "mana": 0.0, "foes": [["esbirro_oseo", 2]], "hp": 3.0, "demo": ["cast", "arcano"]}, PICK, EQUIP, USE,
		{"text": "Levitá a un enemigo", "hint": "Apuntale y soltá {habilidad_q}.", "say": "Sin pies en el suelo, nadie es valiente.",
			"cond": "effect:lift", "n": 2, "tech": [1], "foes": [["bandolero", 1]], "hp": 4.0, "demo": ["cast", "gravedad"]},
		{"text": "Juntalos con gravedad", "hint": "Poné el pozo en el medio con {habilidad_q}.", "say": "Todo cae hacia donde vos digas.",
			"cond": "effect:pull", "n": 3, "distinct": "target", "tech": [4], "foes": [["esbirro_oseo", 4]], "hp": 2.0, "demo": ["cast_big", "gravedad"]},
		{"text": "Hacé que vea lo que no está", "hint": "{habilidad_q} crea un falso enemigo en su cabeza.", "say": "No le mientas al ojo. Mentile al miedo.",
			"cond": "effect:illusion", "n": 2, "tech": [2], "foes": [["bandolero", 1]], "hp": 4.0, "demo": ["cast", "oscuridad"]},
		{"text": "Que se ataquen entre ellos", "hint": "Dominá a uno con {accion_clase}, apuntá a otro y apretá {accion_clase} de nuevo.",
			"say": "No levantes la mano. Usá la de ellos.", "cond": "dominio", "n": 2, "foes": [["bandolero", 2]], "hp": 4.0, "demo": ["cast_big", "arcano"]},
		{"text": "Interrumpí un ataque", "hint": "Cuando levante el arma, tirá el pulso con {habilidad_q}.", "say": "La intención se ve antes que el brazo.",
			"cond": "interrupt", "n": 2, "tech": [0], "foes": [["bandolero", 1]], "hp": 3.0, "demo": ["cast", "gravedad"]},
		{"text": "Vencé al grupo con control", "hint": "Solo les duele controlados. {habilidad_q} levita, {habilidad_e} junta. Arrastralos al brasero.",
			"say": "No tenés fuerza para todos. No la necesitás.", "cond": "kill", "n": 4, "tech": [1, 4], "gate": "control", "brazier": true,
			"foes": [["bandolero", 4]], "hp": 1.5, "demo": ["cast_big", "gravedad"]},
	]},
	"Druida": {"title": "El pacto de las raíces", "npc": &"instructor_druida", "prize": &"prueba_druida",
		"end": "El bosque te anotó. Para bien.", "steps": [
		HIT, {"id": &"recurso", "text": "Juntá maná peleando", "hint": "Acertá con {atacar}: cada golpe te devuelve savia.",
			"say": "El monte da cuando le das algo, gurí.", "cond": "basic", "n": 6, "mana": 0.0, "foes": [["esbirro_oseo", 2]], "hp": 3.0, "demo": ["cast", "arcano"]}, PICK, EQUIP, USE,
		{"text": "Curá a un aliado", "hint": "El aldeano está herido. Curalo con {habilidad_q}.", "say": "Primero el que está al lado. Siempre.",
			"cond": "heal", "n": 2, "tech": [1], "villagers": 1, "wounded": true, "demo": ["cast", "arcano"]},
		{"text": "Atrapalos con raíces", "hint": "Apuntá al suelo y soltá {habilidad_q}.", "say": "Las raíces no corren, pero llegan.",
			"cond": "tech:grove", "n": 3, "tech": [3], "foes": [["esbirro_oseo", 3]], "hp": 3.0, "demo": ["cast_big", "arcano"]},
		{"text": "Tomá la forma del oso", "hint": "Elegí Oso con {elegir_forma} y transformate con {accion_clase}.", "say": "Cuando hay que aguantar, hacete grande.",
			"cond": "form", "n": 1, "foes": [["bandolero", 1]], "demo": ["cast_big", "arcano"]},
		{"text": "Recuperate con musgo", "hint": "Usá {habilidad_q} y dejá que el musgo te cierre las heridas.", "say": "Lo que crece despacio también salva.",
			"cond": "selfheal", "n": 3, "tech": [12], "hurt": 0.5, "demo": ["block", "arcano"]},
		{"text": "Aguantá el daño", "hint": "Recibí cinco golpes sin caer. {accion_clase} te endurece.", "say": "Un tronco no esquiva. Aguanta.",
			"cond": "endure", "n": 5, "foes": [["bandolero", 2]], "demo": ["block", "arcano"]},
		{"text": "Protegé a los aldeanos", "hint": "Que no caiga ninguno. {habilidad_q} cura y {habilidad_e} enraíza.",
			"say": "Vienen por la aldea. Parate en el medio.", "cond": "kill", "n": 5, "tech": [1, 3], "villagers": 3,
			"waves": [[["esbirro_oseo", 3]], [["bandolero", 2]]], "demo": ["cast_big", "arcano"]},
	]},
}

## Lección de la rama (nivel 20): una técnica por vez y después las tres en cadena. Sale de class_kit.GUIDE.
static func branch(role: String, path: String) -> Array:
	var moves: Array = SpellFactory.Kit.GUIDE[path][2]
	var out: Array = []
	var names := PackedStringArray()
	for i: int in moves:
		var title := SpellFactory.Kit.title(role, i)
		names.append(title)
		out.append({"text": "Lanzá " + title, "hint": "Apretá {habilidad_q}.", "say": "%s. Sentí cómo entra en tu rama." % title,
			"cond": "move:%d" % i, "n": 1, "tech": [i], "foes": [["esbirro_oseo", 2]], "hp": 3.0, "demo": ["cast", "arcano"]})
	out.append({"text": "Encadenalas: " + ", ".join(names), "hint": "Lanzá {habilidad_q} tres veces, con menos de 15 s entre una y otra.",
		"say": "Ahora seguidas. Ahí está tu rama.", "cond": "chain", "n": 1, "tech": [moves[0]], "seq": moves,
		"foes": [["guardia_orden", 1]], "hp": 6.0, "demo": ["cast_big", "arcano"]})
	return out
