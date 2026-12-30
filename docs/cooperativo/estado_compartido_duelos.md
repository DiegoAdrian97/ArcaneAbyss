# Estado compartido, HUD y duelos

Protocolo coop-8. Usar la misma revisión en todos los equipos. La zona compartida sigue el alcance de encuentro configurado en Party.

## Cambios

- Los NPC del invitado reciben posición, orientación del modelo, apariencia, marcador y tiempo de animación del anfitrión. La rutina local queda suspendida mientras se reciben muestras. Se restauran los NPC locales al salir.
- El radar del invitado dibuja las mismas réplicas de enemigos que aparecen en el escenario. Omite la simulación local suspendida.
- El diario, los marcadores y el rastreador consultan una copia temporal de las misiones y condiciones del anfitrión. La campaña guardada del invitado permanece separada.
- Las interacciones del invitado se solicitan al anfitrión, con validación de proximidad. Las decisiones de diálogo se verifican contra el nodo y la opción actuales del anfitrión.
- La hora, el día y el clima siguen al anfitrión. El reloj del invitado no avanza por su cuenta y su guardado conserva el reloj y pronóstico propios.
- Las conversaciones comparten texto y nodo. Las verificaciones adicionales de concurrencia y regresión se continúan después de esta publicación.
- El HUD del grupo usa tarjetas con color de clase, vida, recurso, distancia y estados. Las placas sobre los personajes muestran nombre y barra de vida.
- Desde Cooperativo se puede desafiar a un jugador a un duelo. Solo el desafiado puede aceptar. Los nombres y barras de la pareja se vuelven rojos. Los observadores no pueden causar daño ni curar a la pareja mediante las consultas de hechizos.
- Un duelo termina por derrota, rendición, desconexión, distancia o tiempo. La derrota del duelo no produce botín ni muerte de campaña.
- La vida de los enemigos del anfitrión se multiplica por 1 + 0,5 × (miembros conectados - 1). Los factores para 1/2/3/4 jugadores son 1/1,5/2/2,5. Al cambiar el grupo se conserva el porcentaje de vida.

## Verificación de esta publicación

- 9 casos en test_shared_group.gd cubren misión temporal, radar, NPC, aceptación del duelo, exclusión de observadores, placas rojas, reloj y clima, texto compartido y escalado.
- 41 casos de magia pasaron en Godot 4.8.
- Falta la validación manual en dos PC con una partida real. La interpolación compensa los intervalos de red, sin garantizar coincidencia cuadro por cuadro.
