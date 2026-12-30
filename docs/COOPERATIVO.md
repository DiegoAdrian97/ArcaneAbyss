# Cooperativo

De 2 a 4 jugadores. Se comparte el combate contra enemigos comunes a menos de 40 m del anfitrión, en regiones exteriores. Misiones, botín, jefes, clima, hora y guardado son de cada uno.

## Jugar

1. Cargar la partida cada uno en su equipo (Windows o Mac, da igual) y pararse en la misma región.
2. Uno: Esc → Cooperativo → Crear sala (contraseña opcional, hasta 2, 3 o 4 jugadores) y pasa el código `ABCD-EFGH-JKLM`.
3. Los demás: Esc → Cooperativo → escriben el código → Entrar → **Combatir juntos**.

En la misma red también sirve la IP del anfitrión (UDP 27481), con la contraseña si la hay. El anfitrión puede cerrar la entrada y sacar gente. Si se corta, el juego vuelve a entrar solo durante dos minutos y guarda el lugar.

## Cómo funciona

| Archivo (`src/multiplayer/`) | Qué hace |
|---|---|
| `invite.gd` | Código de 60 bits. De él salen el tema de encuentro y las claves AES + HMAC. |
| `rendezvous.gd` | Buzón MQTT sobre WebSocket (tres servidores públicos a la vez) donde se cruzan las direcciones, cifradas. |
| `link.gd` | Pregunta su dirección pública (STUN), abre paso desde los dos lados a la vez y, si no se puede, lleva la partida por el buzón. También reconecta. |
| `party.gd` | Sala: prueba de código y contraseña sin mandarlos, versión, lugares, expulsión, mensajes. |
| `presence.gd` | Autoload `Coop`: cuerpos, carteles y marcas de los demás. |
| `world_view.gd`, `combat.gd`, `native_spells.gd`, `spell_mirror.gd` | Enemigos del anfitrión en la pantalla del invitado y daño resuelto por el anfitrión. |

- `Party.VERSION` es la versión del protocolo, no la del juego: subirla solo cuando cambian los mensajes. Windows y Mac hablan lo mismo.
- `ARCANE_COOP=wss://servidor/mqtt` usa un servidor MQTT propio en lugar de los públicos.
- El camino directo va autenticado pero sin cifrar; el indirecto va cifrado.
- Los servidores públicos son gratuitos y no prometen estar siempre. Si va a jugar mucha gente, conviene uno propio.

## Pruebas (con `godot` en PATH)

- `tests/coop/partida.sh`: dos juegos completos; entran por código, se ven, el invitado pega, se corta y vuelve.
- `tests/coop/enlace.sh`: código, contraseña equivocada, expulsión, corte y camino indirecto.
- `tests/coop/grupo.sh` (cuatro participantes), `tecnicas.sh` y `mundo.sh`.
- `partida.sh` y `enlace.sh` necesitan Node y el paquete `ws` (`WS_DIR=carpeta` donde está `node_modules`).

## Falta

- [ ] Probar entre dos casas y entre un Windows y una Mac de verdad.
- [ ] Que los enemigos ataquen a los invitados.
- [ ] Botín, misiones, jefes y expediciones compartidos; hora y clima iguales.
- [ ] Al volver al radio, igualar maná y tiempos de recarga con el anfitrión.
- [ ] El anfitrión confía en la ficha que manda cada invitado: jugar con conocidos.
