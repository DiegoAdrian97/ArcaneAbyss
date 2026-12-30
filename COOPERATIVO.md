# Cooperativo de Arcane Abyss

Rama codex/cooperativo basada en e0188fe (0.13.1). Prototipo de combate para redes de confianza, sin autenticación ni cifrado. No exponer el puerto públicamente. No es todavía una campaña compartida. Ver instrucciones de combat-4 al final.

## Probar

Con la misma revisión en ambos equipos, cargar personajes por separado en el mismo lugar de la misma región exterior. Esc → Cooperativo · Prueba → Crear grupo. En el otro equipo, ingresar la IP privada del anfitrión y elegir Unirme (UDP 27481). Volver al juego. Para chat o marcar posición abrir el mismo panel. Al volver al menú se abandona el grupo. Las expediciones quedan aisladas. No compartir una misma carpeta de partidas entre instancias.

## Checklist

- [x] ENet aislado, anfitrión y tres invitados, límite de versión y validación básica de mensajes.
- [x] Prueba local con cuatro procesos Godot 4.8, chat, posiciones y desconexión simultánea. Ejecutar bash run_isolated.sh con godot en PATH.
- [x] Integración inicial de Pausa, HUD, distancia, vida, marcas, cuerpo remoto interpolado y equipo visual por identificadores. Probada con dobles de servicios, pendiente validar en el juego completo.
- [ ] Verificar en Windows y Mac con dos partidas, cambio de región, monturas, rostro, reconexión y rendimiento.
- [ ] Extraer PlayerContext de GameSession. Resolver jugador por ID en CombatResolver, InventoryService y QuestService. Mantener modo offline. No usar perfiles visuales como autoridad de combate.
- [ ] Instanciar mundo del anfitrión y replicar entidades con ID estable, altas, bajas, interés por regiones, reloj y clima. Suspender simulación de enemigos del invitado antes de habilitar daño compartido.
- [ ] Validar movimiento, acciones, alcance, recursos y tiempos en anfitrión. Predicción y corrección, animaciones de habilidades, proyectiles, amenaza, escalado, derribo, curas, sinergias y definitivas.
- [ ] Separar guardado de mundo y personaje, respaldo, transacciones de loot, misiones compatibles, decisiones, comercio y recuperación ante caídas.
- [ ] Viaje, monturas, mazmorras, jefes y contenido de grupo. Coordinar con Claude antes de cambiar jefes.
- [ ] Salas autenticadas, invitaciones, relay, reingreso, moderación y pruebas de pérdida de paquetes. No publicar como multijugador completo antes de validar.

## Mundo compartido · primera etapa (histórico, reemplazado por combat-3)

- [x] Protocolo world-2. Ambos equipos deben usar esta revisión. Pausa → Cooperativo → Unirme → Observar enemigos del anfitrión. Vista opcional sin interacción. Para volver al combate local elegí Volver a enemigos locales.
- [x] El anfitrión envía hasta ocho muestras por segundo de enemigos comunes visibles en un radio de 80 m. Solo reciben la vista invitados en su región a 40 m o menos. Identidad de instancia válida durante la sesión, especie, variación, transformación, vida y clip de animación. Se retiran las réplicas ausentes. Los jefes se mantienen locales.
- [x] Mientras hay datos vigentes se suspenden y ocultan los enemigos locales de ese radio. Se recuperan al salir de la región, desconectarse, cancelar la vista o pasar 1,2 s sin una muestra válida. Con más de 128 enemigos se interrumpe el envío en lugar de recortar el grupo.
- [x] bash world_test.sh en Godot 4.8 con dos procesos ENet y modelos simulados. Prueba alta, interpolación, vida, baja, restauración y exclusión de jefes. bash run_isolated.sh para grupo de cuatro.
- [ ] Validar con recursos reales. El ID de instancia no persiste al recargar. Verificar señales, selección de objetivo, colisiones, animaciones, carga de modelos y tráfico en zonas densas. No hay simulación de combate compartido ni sincronización de hora, clima, misiones o guardado. No usar para una campaña.

## Combate compartido experimental · combat-3 (histórico)

Ambos equipos necesitan esta revisión. En una red privada de confianza, el anfitrión crea el grupo y el invitado se une desde Pausa → Cooperativo. En la misma región exterior y a menos de 40 m, elegir **Combatir juntos**. Esperar el HUD de combate compartido. Probar en partidas de prueba con respaldo, ya que el anfitrión puede matar enemigos y cambiar su mundo.

- [x] Mensajes de ataque con ID creciente y puntería. El anfitrión determina blancos, alcance, línea de visión, cadencia, presupuesto de recurso y daño de invitados. Las acciones propias del anfitrión solo se retransmiten para presentación. El invitado protege sus enemigos suspendidos contra daño local.
- [x] Golpes ligeros/pesados, arco, magia básica, técnicas ofensivas de proyectil, rayo y área. Réplicas visuales simplificadas y números de daño. Escudos solo visuales en remoto.
- [x] bash world_test.sh ejecuta dos procesos Godot con dobles de catálogo y combatiente. Verifica daño único, repetición, dirección inválida, pared, proyectil, rayo, área, cuerpo a cuerpo, salud del invitado local sin tocar y limpieza por región. bash run_isolated.sh prueba cuatro participantes.
- [ ] Validar el proyecto completo y cada clase en dos equipos. Protocolo experimental de confianza. El perfil y la posición vienen del cliente. Se normaliza el nivel al menor entre invitado y anfitrión, con atributos base y reserva simplificada. No replica atributos de equipo, pasivas, especialización ni el coste exacto de cada clase. Los impactos remotos llevan peer_id, sin Combatant de origen. No hay paridad de críticos, absorción, duración, rebotes, múltiples proyectiles, combos, definitivas, curas ni trayectorias complejas. El disparo local puede diferir del resultado autoritativo.
- [ ] Siguiente etapa: contexto y cuerpo de combate por participante, amenazas y ataques enemigos a invitados, sincronizar salud y recursos reales, atribución de bajas y loot. Mantener a Claude al tanto antes de cambiar jefes.

## Combat-4 · fichas y magia nativa

Usar la misma revisión en todos los equipos. Pausa → Cooperativo → Unirme → Combatir juntos, en exteriores a menos de 40 m del anfitrión. El protocolo cambió. La versión anterior es incompatible. Usar copias de prueba en una red de confianza.

- [x] Actor remoto sin cámara ni controles. Ficha independiente con nivel real, atributos, talentos, legado, renombre, especialización, maestría y equipo serializado por ranura. Los cambios reconstruyen CharacterStats y actualizan los efectos de conjunto. No se envían mochila ni partidas.
- [x] Las técnicas de clase pasan por SpellFactory y SpellCaster en el anfitrión. Se reutilizan los sistemas de proyectiles, rebotes, área, canalización y definitivas. Se transmiten la puntería y los cambios de carga. Las devoluciones de vida/maná y la curación de aliados vuelven al participante correspondiente.
- [x] El receptor usa SpellVfx, Firma y UltimateLook para lanzamientos, proyectiles, áreas, rayos, cadenas, drenaje, pulsos e impactos. No ejecuta daño al reproducir efectos. Se muestrean trayectorias en red, por lo que no se garantiza coincidencia cuadro por cuadro.
- [x] bash native_test.sh prueba el transporte de la ficha y el envío de una técnica, cese del canal, definitiva, recurso recuperado y cadena visual entre dos procesos con dependencias simuladas. bash world_test.sh cubre la ruta de compatibilidad sin adaptador nativo. bash run_isolated.sh cubre cuatro participantes.
- [ ] Validar con dos instalaciones completas. Comparar fichas y daño con y sin equipo, todas las ramas y conjuntos. Probar la recuperación con los recursos parcialmente vacíos, la carga de la definitiva y el cierre de la sala durante canalización. Contrastar efectos desde un tercer cliente.
- [ ] Revisar diferencias pendientes. Los ataques físicos mantienen detección y animaciones de red simplificadas, las transformaciones y desplazamientos requieren control local, y el cliente aún predice algunos efectos. Falta reconciliación completa de recursos y tiempos al salir y volver al radio. No se verifica la legitimidad del equipamiento local contra un servicio de personajes.
