 DOCUMENTO DE DISEÑO DE VIDEOJUEGO / V0.1




 ARCANE: ABYSS
 Un RPG de fantasía oscura en primera persona
 Explorá un mundo abierto, descubrí magia prohibida, fabricá hechizos y evolucioná desde un
 aprendiz hasta una entidad de poder extraordinario.




 PC y Mac • Single player primero • Cooperativo futuro
 Nombre provisional. Propuesta creativa y técnica para desarrollo independiente. Las cifras,
 nombres y reglas son hipótesis de diseño que deberán validarse mediante prototipos.




 CONTENIDO
 01 Visión · 02 Mundo · 03 Bucle de juego · 04 Combate · 05 Magia · 06 Progresión · 07 Botín · 08
 Enemigos · 09 Mazmorras · 10 Economía · 11 Misiones · 12 Experiencia audiovisual · 13
 Arquitectura · 14 Multijugador · 15 MVP · 16 Validación




ARCANE: ABYSS / GDD v0.1                                                                            1
 01 / Visión y pilares
 Identidad
 La profundidad del botín de Diablo III, exploración libre, combate preciso en primera persona y
 experimentación mágica. No se pretende copiar personajes, mapas ni recursos de otras
 franquicias.

 Fantasía del jugador
 Ser un explorador que descubre poderes desconocidos, construye una identidad propia y cambia
 su forma de combatir mediante hallazgos.

 Cuatro pilares
 Combate satisfactorio; descubrimiento significativo; progresión que cambia la jugabilidad;
 libertad de especialización. Cada sistema debe reforzar al menos uno.

 Público y formato
 Jugadores de RPG de acción, exploración y construcción de personajes. Sesiones de 20 a 60
 minutos con guardado local. Sin conexión obligatoria ni monetización intrusiva.

 Límites
 No desarrollar un MMO, una economía global ni un planeta procedural en la primera versión.
 Priorizar calidad del combate y una región compacta.




ARCANE: ABYSS / GDD v0.1                                                                           2
 02 / Mundo y ambientación
 Premisa
 Una fractura arcana abrió el Abismo bajo el reino de Veyra. Las ciudades sobrevivientes
 comercian con reliquias extraídas de sus profundidades. El protagonista descubre que puede
 recombinar runas que otros magos no consiguen controlar.

 Regiones
 Valle de Ceniza: aldea, bosque y ruinas iniciales. Marjal de los Ecos: venenos y espectros.
 Cordillera de Cristal: hielo y gravedad. Ciudad de las Agujas: comercio y facciones. Abismo:
 estratos con biomas propios.

 Exploración
 Caminos principales, atajos desbloqueables, cuevas opcionales, santuarios y secretos
 ambientales. Los puntos de interés deben verse o insinuarse desde lejos.

 Estado del mundo
 Ciclo día/noche, clima y reacciones locales a misiones. En el MVP, usar cambios discretos y
 persistentes en vez de simular toda la sociedad.

 Historia
 Acto I: despertar y primera fractura. Acto II: rivalidad entre órdenes mágicas. Acto III: descubrir el
 origen del Abismo y decidir si sellarlo, dominarlo o limitar su expansión.




ARCANE: ABYSS / GDD v0.1                                                                                  3
 03 / Bucle de juego
 Minuto a minuto
 Explorar → detectar amenaza → elegir hechizo → esquivar o bloquear → derrotar → recoger
 recursos → decidir si continuar.

 Sesión
 Preparar equipo en la aldea, elegir una expedición, superar encuentros, hallar un objeto o runa,
 regresar, fabricar y probar una nueva combinación.

 Largo plazo
 Desbloquear regiones, especializar el personaje, completar colecciones, superar jefes y descubrir
 sinergias de equipamiento.

 Ejemplo
 El jugador encuentra una runa de encadenamiento en una cripta. La combina con hielo y área
 para congelar grupos; luego cambia un anillo que aumenta daño contra enemigos congelados. La
 siguiente expedición se juega de forma distinta.

 Muerte y guardado
 Reaparecer en el último santuario; conservar equipo y experiencia. Como penalización opcional,
 perder parte de recursos no asegurados de la expedición. Guardado al descansar, viajar y salir de
 forma segura.




ARCANE: ABYSS / GDD v0.1                                                                             4
 04 / Combate en primera persona
 Controles propuestos
 WASD movimiento, ratón cámara, clic izquierdo ataque principal, derecho secundario o bloqueo,
 Q/E habilidades, espacio salto, Shift esquiva o carrera según configuración, 1–4 accesos rápidos.
 Controles reasignables.

 Recursos
 Vida, maná y resistencia. Maná para hechizos; resistencia para esquiva, bloqueo y ataques físicos.
 Regeneración con demora breve tras gastar recursos. Evitar que el jugador quede indefenso
 durante demasiado tiempo.

 Respuesta
 Anticipación visible, impacto sonoro, partículas, retroceso moderado y reacción del enemigo. Los
 ataques fuertes deben tener señales claras y ventanas de respuesta.

 Armas
 Espadas para combate cercano, bastones para potencia mágica, varitas para velocidad, arcos
 para distancia y escudos para defensa. El arma modifica estadísticas y animaciones, no bloquea
 todas las escuelas.

 Balance inicial
 Vida base 100, maná 100, resistencia 100; esquiva 20 de resistencia; proyectil básico 12 de maná
 y 25 de daño. Valores de prueba, no definitivos. Evitar aturdimiento permanente con resistencia
 temporal a control.




ARCANE: ABYSS / GDD v0.1                                                                              5
 05 / Sistema de magia
 Composición
 Un hechizo combina elemento, forma y modificador. Seis elementos iniciales: fuego, hielo,
 electricidad, oscuridad, arcano y gravedad. Cuatro formas: proyectil, rayo, área y escudo. Cuatro
 modificadores: explosión, encadenamiento, persistencia y absorción.

 Reglas
 96 combinaciones nominales; no todas tienen que ser válidas. Cada combinación válida posee
 costo, alcance, duración, enfriamiento, daño y efecto. Escudo con encadenamiento puede
 proteger aliados cercanos en una futura versión cooperativa.

 Cálculo inicial
 Daño = potencia base × multiplicador de forma × multiplicador de modificador × (1 + poder
 mágico/100) × mitigación. Costo = costo base × factores de forma y modificador. Limitar
 objetivos y frecuencia de impactos.

 Descubrimiento
 Runas como recompensas de jefes, exploración y artesanía. Un banco de pruebas permite
 experimentar sin gastar consumibles. Guardar recetas descubiertas en un grimorio.

 Ejemplo elegido
 Área + hielo + encadenamiento: crea una zona de escarcha que ralentiza y propaga pulsos a
 enemigos próximos. Propuesta: 30 maná, 4 s de duración, 8 s de recarga, hasta 3 saltos; cada
 salto pierde 25% de daño. Validar en pruebas.




ARCANE: ABYSS / GDD v0.1                                                                             6
 06 / Progresión del personaje
 Atributos
 Vitalidad: vida. Intelecto: potencia mágica. Destreza: manejo de armas. Voluntad: maná y
 recuperación. Fortaleza: resistencia y defensa. Evitar atributos obligatorios para todas las
 configuraciones.

 Niveles
 Objetivo de largo plazo: nivel 100. MVP: niveles 1–10. Otorgar un punto de talento por nivel y
 recompensas relevantes en hitos. Curva provisional de XP para subir desde nivel L: 100 × L^1,35,
 redondeada.

 Escuelas
 Piromancia, criomancia, electromancia, nigromancia, magia arcana y gravitomancia.
 Cronomancia como expansión por su complejidad. Talentos con decisiones excluyentes y
 posibilidad de reasignación en la aldea.

 Identidad
 Ejemplos: caballero arcano (espada y escudo), tormenta glacial (área y control), invocador oscuro
 (criaturas), mago de gravedad (agrupación y daño de área). No son clases cerradas.

 Escala de poder
 Nivel 1: chispa; 10: bola de fuego; 20: muro; 35: meteoritos; 50: transformación elemental; 75:
 invocación de dragón; 100: tormenta devastadora. Hitos aspiracionales sujetos al balance y
 rendimiento.




ARCANE: ABYSS / GDD v0.1                                                                             7
 07 / Botín y equipamiento
 Ranuras
 Arma principal, secundaria, cabeza, torso, manos, piernas, botas, amuleto y dos anillos.
 Inventario por ranuras; comparación rápida y filtros de rareza.

 Rarezas
 Común: estadísticas base. Mágico: 1–2 afijos. Raro: 3–4 afijos. Legendario: efecto que cambia una
 habilidad. Mítico: efecto excepcional con restricciones de equipamiento.

 Generación
 Tablas por enemigo, región y nivel; semilla para resultados reproducibles. Probabilidades iniciales
 ilustrativas por objeto elegible: 55% común, 30% mágico, 13% raro, 1,9% legendario, 0,1%
 mítico. No aplicar a cada enemigo sin controlar frecuencia.

 Ejemplos legendarios
 Anillo del Invierno: enemigos congelados liberan una onda al morir. Bastón del Vacío: proyectiles
 atraen enemigos antes del impacto. Guantes de la Tormenta: cada tercer rayo encadena un
 objetivo adicional.

 Protección contra frustración
 Desmontar objetos, fabricar alternativas y aumentar gradualmente la posibilidad de recompensa
 destacada tras expediciones sin hallazgos. Evitar cajas de botín pagas.




ARCANE: ABYSS / GDD v0.1                                                                               8
 08 / Enemigos y jefes
 Arquetipos
 Bestia veloz: obliga a esquivar. Guardián pesado: exige flanqueo. Hechicero: presiona a distancia.
 Invocador: genera amenazas secundarias. Espectro: alterna fases vulnerables. Cada uno necesita
 una silueta y sonido reconocibles.

 IA
 Máquina de estados: patrulla, alerta, persecución, ataque, recuperación, retirada y muerte.
 Navegación mediante malla; percepción por distancia, visión y ruido. Coordinar ataques para
 evitar saturar al jugador.

 Primer jefe: Custodio de Ceniza
 Fase 1: golpes y proyectiles señalizados. Fase 2 al 65% de vida: invoca dos braseros que
 potencian sus ataques. Fase 3 al 30%: áreas de fuego y ventanas de vulnerabilidad. Destruir
 braseros es opcional, pero reduce presión.

 Cuerpos de jefe
 Coloso Prismático: una montaña de cristal que la Orden quiso usar de faro; guarda un fragmento en la
 cumbre. Puños como derrumbes, placas en pecho y brazos.
 Vigía de la Luna: centinela de piedra pálida que la Orden dejó mirando el cielo. Medialuna a la
 espalda, una luna en el pecho y otra en la mano, hoz de piedra, rocas en órbita.
 Gran Inquisidor Voss: juez y espada de la Orden. Alto, derecho, de guardia de esgrima; la hoja va
 siempre por delante.
 Archimaga Selene: la maga del Círculo del Vacío cuando deja de tomar notas. El mismo pelo ceniza,
 flota, abre un aro roto a la espalda y lleva un agujero en el bastón.
 El Primer Arcanista: el hechizo que nunca terminó de decirse. Túnica de páginas, máscara sin boca,
 un anillo al que le falta un tramo, el libro en el pecho y un cálamo por lanza.

 Recompensa
 Runa de explosión garantizada la primera vez, materiales y posibilidad de un objeto legendario.
 Repeticiones con recompensas variables, sin bloquear el avance por azar.

 Dificultad
 Variar patrones y composición antes que multiplicar vida. Permitir ajustar dificultad fuera del
 combate; ofrecer señales visuales y sonoras alternativas.




ARCANE: ABYSS / GDD v0.1                                                                              9
 09 / Mazmorras y Abismo
 Estructura
 Estratos conectados a la superficie mediante portales desbloqueables. Cada estrato tiene
 identidad, enemigos, recursos y jefe. Mezclar salas diseñadas a mano con conexiones variables.

 Primera mazmorra
 Cripta de la Fractura: entrada, sala de combate, bifurcación con cofre, santuario, sala de élite y
 arena del Custodio. Duración objetivo 12–20 minutos.

 Generación futura
 Grafo de salas con camino principal garantizado, ramas opcionales y restricciones de
 conectividad. Semilla por expedición; validar accesibilidad y posición de puertas antes de cargar.

 Rejugabilidad
 Modificadores de expedición: enemigos resistentes al fuego, niebla arcana, élites adicionales o
 recompensas de hielo. Mostrar reglas antes de entrar. No introducir inmunidades que invaliden
 por completo una configuración.

 Fin de juego
 Profundidades crecientes, jefes alternativos, colecciones y desafíos de tiempo opcionales.
 Implementar solo cuando la campaña básica funcione.




ARCANE: ABYSS / GDD v0.1                                                                              10
 10 / Economía y construcción
 Recursos
 Oro, madera, mineral, esencia arcana y fragmentos de runa. Cada material tiene fuentes y usos
 claros. Oro para servicios; materiales para fabricación y mejoras.

 Profesiones
 Herrería, encantamiento, alquimia y construcción. En el MVP, herrería y encantamiento
 simplificados mediante recetas. El jugador puede aprender todas, pero especializarse ofrece
 ventajas.

 Comercio
 Mercaderes con inventario rotativo y precios definidos por tablas. Evitar simulación económica
 completa hasta que exista suficiente contenido. Venta de objetos con valor inferior a compra.

 Vivienda
 Una casa personal con almacenamiento, banco de hechizos y decoración. Construcción modular
 futura con piezas ajustadas a cuadrícula, validación de colisiones y persistencia.

 Ejemplo de receta
 Bastón de aprendiz: 5 madera + 3 mineral + 2 esencia. Mejora glacial: bastón + 4 esencia + 1
 fragmento de hielo. Valores provisionales para probar ritmo de adquisición.




ARCANE: ABYSS / GDD v0.1                                                                          11
 11 / Misiones y narrativa
 Misiones principales
 Despertar en la aldea, investigar una fractura, recuperar una runa, entrar a la cripta y derrotar al
 Custodio. La historia introduce sistemas de forma natural.

 Secundarias
 Rescatar un explorador, recuperar herramientas, investigar un santuario y entregar materiales.
 Ofrecer recompensas alternativas y pistas sobre secretos.

 Facciones futuras
 Orden del Sello: contención de magia. Círculo del Vacío: investigación del Abismo. Liga de
 Artesanos: economía y tecnología. Reputación desbloquea recetas y diálogos, no ventajas
 irreversibles sin aviso.

 NPC
 Diálogos breves, opciones claras y rutinas sencillas. Registrar decisiones mediante identificadores
 persistentes. No depender de IA generativa para contenido esencial.

 Tutorial
 Enseñar movimiento, ataque, esquiva, botín y creación de hechizos mediante acciones. Permitir
 omitir tutoriales y consultar un grimorio de ayuda.




ARCANE: ABYSS / GDD v0.1                                                                                12
 12 / Dirección audiovisual y UX
 Arte
 Fantasía oscura estilizada, siluetas claras, piedra antigua, bosques húmedos y cristales arcanos.
 Paleta de entorno apagada con colores de magia intensos. Evitar fotorrealismo para reducir
 costos y carga gráfica.

 Efectos
 Fuego naranja, hielo cian, electricidad violeta, oscuridad púrpura, arcano magenta y gravedad
 índigo. Añadir formas y sonidos distintivos para no depender únicamente del color.

 Interfaz
 HUD mínimo con vida, maná, resistencia, retícula y accesos rápidos. Inventario, grimorio, talentos
 y mapa en pantallas separadas. Tooltips con daño, costo y efectos reales.

 Audio
 Capas ambientales por región, música dinámica al combatir, sonido diferenciado para impacto,
 bloqueo y lanzamiento. Controles independientes de volumen.

 Accesibilidad
 Subtítulos, tamaño de texto, sensibilidad, inversión de cámara, FOV ajustable, reducción de
 sacudidas y destellos, remapeo de teclas y alternativas a mantener pulsado.




ARCANE: ABYSS / GDD v0.1                                                                             13
 13 / Arquitectura técnica
 Motor
 Godot 4 con GDScript como propuesta inicial. Exportación Windows y macOS; probar temprano en
 Apple Silicon. Usar renderizador Mobile o Compatibility si Forward+ no cumple objetivos; verificar
 efectos compatibles.

 Escenas
 Player (CharacterBody3D), cámara, controlador de combate, inventario y atributos. Enemy con
 navegación y estados. SpellProjectile y SpellArea reutilizables. World, Dungeon, UI y GameSession
 separados.

 Datos
 Resources para SpellDefinition, RuneDefinition, ItemDefinition, EnemyDefinition y LootTable.
 Identificadores estables; separar definiciones inmutables de instancias con nivel, afijos y
 durabilidad.

 Servicios
 CombatResolver aplica daño y estados; SpellFactory valida combinaciones; InventoryService
 gestiona objetos; SaveService serializa estado; QuestService registra objetivos. Señales para
 comunicar UI sin acoplarla al combate.

 Persistencia
 Guardado versionado en user://, escritura temporal y reemplazo seguro, copia de respaldo,
 migraciones de esquema. Guardar ID de objetos y estados, no referencias directas a nodos.

 Control de versiones
 Git, ramas cortas, revisión de cambios, pruebas automatizadas de fórmulas y serialización. No
 incorporar archivos de caché ni secretos. Licencias verificadas para recursos externos.




ARCANE: ABYSS / GDD v0.1                                                                          14
 14 / Multijugador futuro
 Preparación desde el inicio
 Separar entrada del jugador, simulación y presentación. Usar comandos de acción y eventos de
 combate, IDs estables y datos serializables. No construir infraestructura online antes de validar el
 juego.

 Primera modalidad
 Cooperativo de 2–4 jugadores en expediciones instanciadas. Un anfitrión autoritativo puede servir
 para pruebas; para economía competitiva, migrar a servidor dedicado autoritativo.

 Sincronización
 Servidor valida movimiento, daño, costos, enfriamientos y botín. Clientes interpolan posiciones;
 predicción local y reconciliación para movimiento cuando sea necesario. No confiar en inventarios
 enviados por clientes.

 Persistencia online
 Separar personajes locales de personajes online verificados. No importar objetos locales sin
 validación. Definir reconexión, desconexiones, reparto de botín y guardado transaccional.

 Escalado
 Luego de cooperativo estable: ciudades sociales, comercio y PvP opcional. Capacidad de
 jugadores se decide por pruebas de latencia, ancho de banda y CPU, no por una cifra prometida.




ARCANE: ABYSS / GDD v0.1                                                                            15
 15 / MVP y hoja de ruta
 Alcance inicial
 Una aldea, un bosque, una cripta, un jefe, cuatro arquetipos enemigos, niveles 1–10, diez
 hechizos, tres armas, veinte objetos y un banco de runas. Single player, guardado local y menú
 de opciones.

 Diez hechizos iniciales
 Chispa, bola de fuego, muro ígneo, proyectil de hielo, zona glacial, hielo encadenado, rayo,
 descarga en cadena, escudo arcano y pulso gravitatorio. Implementar como datos reutilizables.

 Fase 1: prototipo
 Movimiento, cámara, colisiones, un enemigo, un proyectil, daño y esquiva. Usar geometría simple.
 Criterio: combate comprensible y entretenido durante cinco minutos.

 Fase 2: vertical slice
 Bosque, cripta, jefe, inventario, botín, runas, guardado y audio. Criterio: completar una expedición
 y regresar con una mejora útil.

 Fase 3: alfa
 Talentos, misiones, balance, opciones, más objetos y optimización. Fase 4: ampliar regiones y
 probar cooperativo por separado. No comprometer fechas sin conocer disponibilidad y
 experiencia del equipo.




ARCANE: ABYSS / GDD v0.1                                                                            16
 16 / Validación y decisiones abiertas
 Pruebas de aceptación
 Completar tutorial sin ayuda; lanzar diez hechizos sin errores; guardar y cargar conservando
 inventario; derrotar al jefe con al menos dos configuraciones; recuperar una partida tras cierre
 inesperado.

 Métricas propuestas
 Objetivo inicial de 60 FPS a 1080p con calidad ajustable en hardware de referencia, incluyendo
 MacBook Air M1; medir en compilación exportada. Registrar duración de expedición, muertes, uso
 de hechizos y mejoras equipadas, localmente durante pruebas.

 Riesgos
 Explosión combinatoria de hechizos: limitar combinaciones válidas. Mundo demasiado grande:
 región compacta. Combate sin impacto: prototipar antes del arte. Multijugador costoso: posponer
 y separar responsabilidades.

 Decisiones pendientes
 Nombre definitivo, estética exacta, historia final, monetización, tamaño de mundo, dificultad y
 alcance de construcción. Todas requieren aprobación o pruebas; este documento propone
 defaults, no decisiones irreversibles.

 Primer entregable técnico
 Proyecto Godot con una arena gris, movimiento FPS, un enemigo, bola de fuego, esquiva, barra
 de vida/maná y reinicio. Después incorporar el primer hechizo combinable. No comenzar por el
 mapa completo.




ARCANE: ABYSS / GDD v0.1                                                                            17
