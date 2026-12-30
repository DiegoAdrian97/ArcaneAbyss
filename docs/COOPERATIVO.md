# Cooperativo

De 2 a 4 jugadores. Los invitados entran al mundo del anfitrión a ayudarlo: enemigos, jefes y mazmorras, a menos de 70 m de él.

- Lo que mata un invitado cuenta para las misiones del anfitrión. El invitado cobra su propia experiencia y su propio botín (nivel del enemigo hasta el suyo + 5), y también le cuenta si tiene una misión que lo pida.
- Los enemigos atacan a cualquiera de los dos; el golpe se resuelve en la PC del que lo recibe, con su esquiva y su bloqueo.
- El invitado sigue solo al anfitrión al entrar y salir de una mazmorra si estaba cerca. **Ir con el anfitrión** lo lleva a su lado desde cualquier lugar.
- El invitado no abre rejas ni tiene enemigos propios en la mazmorra ajena; sus cofres son suyos. Si la sala se cierra, vuelve a donde estaba.
- Diálogos, decisiones, hora, clima y guardado son de cada uno.

## Jugar

1. Cargar la partida cada uno en su equipo (Windows o Mac, da igual).
2. Uno: Esc → Cooperativo → Crear sala (contraseña opcional, hasta 2, 3 o 4 jugadores) y pasa el código `ABCD-EFGH-JKLM`.
3. Los demás: Esc → Cooperativo → escriben el código → Entrar → **Ir con el anfitrión**.

En la misma red también sirve la IP del anfitrión (UDP 27481), con la contraseña si la hay. El anfitrión puede cerrar la entrada y sacar gente. Si se corta, el juego vuelve a entrar solo durante dos minutos y guarda el lugar.

## Cómo funciona

| Archivo (`src/multiplayer/`) | Qué hace |
|---|---|
| `invite.gd` | Código de 60 bits. De él salen el tema de encuentro y las claves AES + HMAC. |
| `rendezvous.gd` | Buzón MQTT sobre WebSocket (tres servidores públicos a la vez) donde se cruzan las direcciones, cifradas. |
| `link.gd` | Pregunta su dirección pública (STUN), abre paso desde los dos lados a la vez y, si no se puede, lleva la partida por el buzón. También reconecta. |
| `party.gd` | Sala: prueba de código y contraseña sin mandarlos, versión, lugares, expulsión, mensajes. |
| `presence.gd` | Autoload `Coop`: cuerpos, carteles y marcas de los demás. |
| `trip.gd` | El invitado acompaña: seguir, volver, golpes recibidos, experiencia y avisos de ataques. |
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
- [ ] Hora y clima iguales; diálogos a la vista del invitado; vida de los enemigos según cuántos juegan.
- [ ] Barra de jefe y sus partes rompibles en la pantalla del invitado (ve el cuerpo base, el nombre y la vida).
- [ ] Al volver al radio, igualar maná y tiempos de recarga con el anfitrión.
- [ ] El anfitrión confía en la ficha que manda cada invitado: jugar con conocidos.
