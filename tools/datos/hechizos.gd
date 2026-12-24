extends RefCounted
## 120 hechizos: "elemento.forma" -> [ninguno, explosion, encadenamiento, persistencia, absorcion], cada uno "Nombre|Descripción".

const NAMES := {
	"fuego.proyectil": [
		"Chispa|Una llama mínima que igual alcanza para prender algo.",
		"Bola de fuego|Estalla al impactar y quema todo en tres metros y medio.",
		"Brasa saltarina|Rebota hasta tres veces, encendiendo a cada uno que toca.",
		"Lágrima de brea|Deja un charco ardiente donde cae.",
		"Ascua sanguijuela|Quema al blanco y te devuelve parte de su calor como vida."],
	"fuego.rayo": [
		"Lanza de llamas|Un dardo de fuego que llega antes de que lo veas.",
		"Aguja volcánica|El rayo detona donde termina.",
		"Látigo de fragua|Del primer blanco saltan arcos de fuego a los de al lado.",
		"Soplete del penitente|Chorro canalizado que marca lo que sostiene.",
		"Sed de la llama|Drena calor ajeno y lo convierte en tuyo."],
	"fuego.area": [
		"Hoguera|El suelo arde un rato bajo los que se quedan.",
		"Nova de cenizas|Una deflagración instantánea en círculo.",
		"Incendio errante|La zona escupe pulsos que saltan de cuerpo en cuerpo.",
		"Muro ígneo|Levanta una pared de fuego que tarda en apagarse.",
		"Rescoldo piadoso|Un anillo tibio que quema al enemigo y te cura."],
	"fuego.escudo": [
		"Manto de brasas|Una coraza caliente que aguanta golpes.",
		"Corazón de fragua|Al romperse, el escudo estalla en llamas.",
		"Vigilia ardiente|Cubre también a tus aliados y quema a quien los golpea.",
		"Piel de salamandra|La barrera vuelve a crecer mientras dura.",
		"Crisol|El daño que recibe la barrera se funde en maná."],
	"hielo.proyectil": [
		"Proyectil de hielo|Una esquirla que enfría; con insistencia, congela.",
		"Granada de escarcha|Revienta en astillas heladas alrededor del blanco.",
		"Piedra de río helado|Rebota entre hasta tres cuerpos, entumeciendo cada uno.",
		"Huella de invierno|Deja una estela de escarcha que frena a los que la pisan.",
		"Beso de la nieve|Enfría al blanco y te devuelve vida y aliento."],
	"hielo.rayo": [
		"Aliento boreal|Una línea de frío instantáneo.",
		"Carámbano reventado|El rayo detona en escarcha donde termina.",
		"Telaraña de escarcha|Arcos de frío que pasan de un enemigo al siguiente.",
		"Ventisca sostenida|Chorro canalizado que marca y congela de a poco.",
		"Sorbo glacial|Drena tibieza del blanco y la suma a la tuya."],
	"hielo.area": [
		"Escarchal|Un parche de hielo que muerde los tobillos.",
		"Nova helada|Estallido de frío en todas direcciones.",
		"Hielo encadenado|Zona de escarcha que ralentiza y lanza pulsos a los cercanos.",
		"Zona glacial|Un invierno pequeño que no se quiere ir.",
		"Cuna de nieve|La zona enfría a los demás y a vos te cierra las heridas."],
	"hielo.escudo": [
		"Coraza de escarcha|Placas de hielo que paran golpes.",
		"Cáscara quebradiza|Cuando se rompe, las esquirlas salen para todos lados.",
		"Guardia del invierno|Protege a los tuyos y congela la mano que los toca.",
		"Glaciar paciente|El hielo se vuelve a formar mientras dura.",
		"Hielo que bebe|Lo que golpea la barrera te vuelve como maná."],
	"electricidad.proyectil": [
		"Centella|Un nudo de rayo que deja al blanco más expuesto.",
		"Trueno embotellado|Estalla en una descarga a su alrededor.",
		"Chisporroteo errante|Rebota de cuerpo en cuerpo hasta tres veces.",
		"Nube rezagada|Deja un rastro cargado que sigue descargando.",
		"Sanguijuela estática|Roba pulso al blanco: vida y maná para vos."],
	"electricidad.rayo": [
		"Rayo|Un golpe seco en línea recta, sin aviso.",
		"Rayo de yunque|El rayo termina en una detonación.",
		"Descarga en cadena|La corriente busca al siguiente, y al siguiente.",
		"Arco sostenido|Corriente canalizada que marca al que atrapa.",
		"Pararrayos invertido|Arranca energía del blanco y te la mete en el cuerpo."],
	"electricidad.area": [
		"Campo crepitante|El piso chasquea y castiga al que se para encima.",
		"Trueno seco|Una nova eléctrica que sacude todo alrededor.",
		"Nido de víboras azules|La zona lanza pulsos que saltan entre enemigos.",
		"Cielo enjaulado|Una tormenta pequeña que persiste donde la dejes.",
		"Pila viva|Un campo que daña y recarga tu cuerpo."],
	"electricidad.escudo": [
		"Jaula de chispas|Una barrera que zumba a tu alrededor.",
		"Fusible|Al romperse, suelta toda la carga de golpe.",
		"Red de centinelas|Envuelve aliados y electrocuta al que los ataca.",
		"Dínamo|La barrera se recarga sola mientras dura.",
		"Condensador|Guarda el daño recibido y te lo devuelve como maná."],
	"oscuridad.proyectil": [
		"Susurro negro|Una sombra que maldice lo que toca.",
		"Cráneo hueco|Revienta en un grito que maldice a los cercanos.",
		"Cuervo sin dueño|Picotea un blanco y salta al que sigue.",
		"Rastro de luto|Deja una mancha de sombra que sigue royendo.",
		"Mordida del vacío|Se lleva un pedazo del blanco y te lo da."],
	"oscuridad.rayo": [
		"Dedo del sepulcro|Una línea de sombra que señala al condenado.",
		"Sentencia|El rayo estalla en penumbra donde cae.",
		"Rosario de ánimas|La maldición se encadena de uno a otro.",
		"Réquiem|Canto canalizado que marca mientras no termine.",
		"Sifón de almas|Drena vida en un hilo oscuro."],
	"oscuridad.area": [
		"Fosa|Sombra espesa que hiere a los que la pisan.",
		"Campanada fúnebre|Una onda negra que maldice al instante.",
		"Procesión|La zona manda pulsos de duelo que saltan entre enemigos.",
		"Cementerio prestado|Un terreno maldito que dura más de lo decente.",
		"Banquete de las raíces|Lo que sufren en la zona te alimenta."],
	"oscuridad.escudo": [
		"Mortaja|Te envuelve en sombra que recibe los golpes.",
		"Urna rajada|Al romperse libera una maldición en círculo.",
		"Cofradía|Cubre a tus ánimas y maldice a quien las hiera.",
		"Luto interminable|La mortaja se vuelve a tejer sola.",
		"Diezmo|Cada golpe contra la barrera te paga en maná."],
	"arcano.proyectil": [
		"Saeta arcana|Energía pura que atraviesa resistencias y marca.",
		"Glifo estallante|Se abre en un círculo de símbolos que revienta.",
		"Silogismo|Una conclusión que salta de un enemigo a otro.",
		"Tinta indeleble|Deja un trazo ardiente de runas en el suelo.",
		"Cobro antiguo|Arranca al blanco parte de lo que sos."],
	"arcano.rayo": [
		"Trazo del escriba|Una línea recta escrita sobre el enemigo.",
		"Punto final|El rayo termina en una detonación arcana.",
		"Constelación|Líneas de luz que unen enemigos entre sí.",
		"Letanía del Arcanista|Haz canalizado que deja su marca.",
		"Palimpsesto|Borra al blanco para reescribirte."],
	"arcano.area": [
		"Círculo de glifos|Un dibujo en el piso que lastima al que entra.",
		"Palabra rota|Una sílaba que estalla en todas direcciones.",
		"Teorema|La zona emite pulsos que saltan de prueba en prueba.",
		"Sello inconcluso|Un círculo que sigue lanzándose un buen rato.",
		"Scriptorium|La zona daña afuera tuyo y te repara adentro."],
	"arcano.escudo": [
		"Égida rúnica|Una barrera de letras que detiene golpes.",
		"Sello quebrado|Al romperse, sus runas estallan.",
		"Pacto de tiza|Protege aliados y devuelve el agravio al atacante.",
		"Cláusula perpetua|La barrera se reescribe sola.",
		"Escudo arcano|Convierte parte del daño recibido en maná."],
	"gravedad.proyectil": [
		"Plomada|Un peso invisible que empuja y frena.",
		"Estrella caída|Implosiona al impactar y arrastra lo cercano.",
		"Canto rodado|Rebota entre cuerpos, sacudiendo a cada uno.",
		"Ojo del pozo|Deja un remolino que no suelta.",
		"Peso robado|Le quita fuerza al blanco y te la queda."],
	"gravedad.rayo": [
		"Tirón|Una línea de fuerza que arrastra hacia vos.",
		"Martillo sin mango|El rayo termina en un golpe de gravedad.",
		"Cadena de anclas|Ata con peso a un enemigo tras otro.",
		"Abrazo del abismo|Haz canalizado que sujeta y marca.",
		"Marea baja|Se lleva la vida del blanco como una resaca."],
	"gravedad.area": [
		"Suelo pesado|Un parche donde cada paso cuesta.",
		"Pulso gravitatorio|Una onda instantánea que desplaza todo lo cercano.",
		"Órbita rota|La zona lanza pulsos que saltan y arrastran.",
		"Singularidad|Un punto que sigue tragando mientras dure.",
		"Pozo de los deseos|Lo que cae adentro te devuelve salud."],
	"gravedad.escudo": [
		"Lastre|Una cáscara densa que amortigua golpes.",
		"Colapso|Al romperse, implosiona sobre los que están cerca.",
		"Campo de guarda|Envuelve a los tuyos y aplasta al que los toca.",
		"Órbita menor|Escombros que vuelven a rodearte una y otra vez.",
		"Horizonte|Lo que golpea la barrera cae y sale como maná."],
}

const MODS: Array[String] = ["ninguno", "explosion", "encadenamiento", "persistencia", "absorcion"]

## Solo donde el doc da números o el balance lo pide.
const OVERRIDES := {
	"hielo.area.encadenamiento": {"cost": 30.0, "duration": 4.0, "cooldown": 8.0, "jumps": 3, "jump_falloff": 0.25},
	"fuego.proyectil.ninguno": {"damage": 25.0, "cost": 10.0},
}
