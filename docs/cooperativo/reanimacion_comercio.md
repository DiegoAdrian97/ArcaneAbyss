# Reanimación y comercio cooperativo

Revisión basada en main aa75e61 y compatible con las incorporaciones de Claude. Protocolo coop-7. Todos los participantes deben usar la misma revisión.

## Reanimación

- Un golpe mortal deja al personaje derribado durante 30 segundos si hay otro miembro compartiendo el encuentro.
- El derribado no puede moverse ni lanzar habilidades, y todavía no recibe la penalización de muerte.
- Un compañero abre Pausa → Cooperativo y elige Reanimar. Debe estar a 3 metros o menos y permanecer quieto 5 segundos.
- Moverse, recibir daño o alejarse interrumpe la reanimación.
- Al completarla, el jugador recupera 35 % de su vida y obtiene 2 segundos de protección de esquiva.
- Si se agota el tiempo o cae todo el grupo del encuentro, se aplica la muerte normal una sola vez. Cada jugador vuelve mediante el botón del santuario.
- El menú de muerte permite que los demás participantes continúen jugando.
- Salir al menú mientras se está derribado termina el derribo como una muerte antes del guardado.

## Comercio

1. Estar a menos de 5 metros, vivos y fuera de combate. En Cooperativo elegir Comerciar junto al compañero.
2. El otro jugador recibe un aviso y abre Cooperativo → Abrir comercio.
3. Seleccionar hasta 8 objetos de la mochila y una cantidad de oro. Se transfieren pilas completas.
4. Actualizar la oferta y revisar Entregás / Recibís. Ambos deben confirmar la misma revisión.
5. Cualquier cambio de oferta elimina las confirmaciones anteriores.
6. Al confirmar los dos, se guardan las preparaciones de ambos personajes. El anfitrión registra la decisión antes de aplicarla.
7. Mientras termina la operación se bloquean el movimiento y las modificaciones del inventario.
8. Si se corta una operación preparada, reconectar al anfitrión original para recuperar su decisión. No crear otra partida para resolver la operación.

Se excluyen el equipo puesto, los favoritos y los objetos marcados como misión, ligados o no comerciables. Solo hay un intercambio simultáneo por sala. El menú de vendedores sigue usando comercio.tscn; la nueva pantalla usa intercambio.tscn.

Los participantes conservan su propio guardado. El diario de decisión del anfitrión se almacena en user://coop_trade/decisions.json y su respaldo. La preparación se guarda en stats_log.coop_trade_pending de cada personaje. No borrar estos registros para resolver una interrupción. Una decisión repetida no vuelve a entregar objetos ni oro.

## Verificación

- tests/unit/test_group_services.gd verifica ofertas, oro, espacio, revisión de confirmaciones, intercambio aplicado una sola vez, conservación del oro ganado, preparación persistida, reanimación, cancelación del canal y derrota grupal.
- tests/unit/test_group_store.gd verifica recuperación del respaldo de decisiones.
- tests/coop/group_services.gd ejecuta dos procesos reales ENet con los servicios del proyecto. Transfiere objetos y oro, reanima al invitado y comprueba la derrota y la penalización única de ambos.
- Las partidas y los registros de estas pruebas se guardan bajo build/. El juego normal usa su carpeta de usuario.
- Falta la prueba manual con dos PC y una partida normal, incluidos latencia, animaciones, controles, interrupciones durante una mazmorra y desconexión del anfitrión.
