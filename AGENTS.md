# Reglas para agentes (Codex y Claude)

Codex y Claude trabajan a la vez en el rework del mapa, cada uno en una zona distinta. El registro compartido es `docs/rework-mapa/rework-log.md`: ahí se lee qué zonas están tomadas y ahí se anota la propia.

## Rework del mapa

1. **Antes de elegir zona:** hacé `git fetch origin main` y leé el registro de `origin/main` (`git show origin/main:docs/rework-mapa/rework-log.md`). No elijas una zona que esté en "Hechas" o "En curso", ni un bloque que se superponga con alguno de esos (ver "Tamaño de la zona").
2. **Reservá antes de empezar:** agregá tu fila en "En curso" con zona, región, sectores (los 4, o el rango x, z completo), quién sos (Codex o Claude) y desde cuándo (fecha y hora de Argentina). Pusheá solo ese archivo a `main`, con `[skip ci]` en el mensaje del commit. Si el push es rechazado, hacé fetch y rebase y volvé a leer el registro: si la zona ya fue tomada, elegí otra.
3. **Antes del push final:** hacé fetch y rebase sobre `origin/main`, sin force push, y conservá los cambios del otro. Si los dos tocaron un mismo archivo, quien llega segundo espera el push del otro e integra lo suyo encima. La versión del juego sube desde la que esté en `main`.
4. **Al terminar:** pasá tu fila de "En curso" a "Hechas" con su commit, y actualizá la tabla "Avance por región" del registro (y "Fortalezas y ciudad", si tu zona es una), `docs/rework-mapa/zonas.json` y `docs/rework-mapa/mapa-rework.png`.
   - El mapa es uno solo y lo comparten Codex y Claude. Ya hecho el fetch y el rebase, agregá tu zona a `zonas.json` conservando las del otro y redibujalo: `python3 docs/rework-mapa/dibujar.py docs/rework-mapa/mapa-base.png docs/rework-mapa/mapa-rework.png`.
   - No edites la imagen a mano. Si el PNG choca en un rebase, resolvé `zonas.json` y volvé a dibujar.
5. **Reservas ajenas:** no borres ni completes una reserva que no sea tuya.

### Contenido mínimo por zona

Rige desde ahora para toda zona nueva o ampliada. Referencia de cantidad de contenido: La Costra Negra (commit `bb13614`).

- 5 NPC con diálogo.
- 5 misiones: una cadena principal más secundarias.
- 20 enemigos nuevos, cada uno con modelo o escena propia. No reutilices modelos existentes.
- En cada rework, incluidos los de ampliación, diseñá habilidades y ataques nuevos para cada enemigo. No recicles ataques o habilidades existentes ni los repitas entre especies. Darles otro nombre o variar solo sus estadísticas no alcanza.
- Construcciones e historia propias de la zona.

Una zona que no llega al mínimo no pasa a "Hechas". Para ampliar una zona tuya que ya está en "Hechas", reservala igual en "En curso" (regla 2); su fila de "Hechas" queda como está hasta que termines.

### Calidad de cada zona

Requisitos para toda zona nueva, de Codex o de Claude. Una zona que no los cumple no pasa a "Hechas".

- **Construcciones apoyadas:** en `src/world/build/region_kit.gd`, `box`, `block`, `solid` y `cylinder` reciben la altura de la **base** de la pieza, no la del centro. No les pases `alto / 2`: la pieza queda en el aire. Paredes, columnas y colisiones van apoyadas en el piso, y los techos sobre las paredes.
- **Enemigos:** movimientos y gestos de ataque propios por especie, no uno compartido por toda la zona. Ataques realmente distintos entre sí, no la misma función con otros números. Modelos con detalle.
- **Lugares:** variá la distribución y la orientación de un lugar a otro. Poné grupos de 2 a 4 enemigos, no uno de cada uno. Algunas especies tienen que aparecer también sueltas por la región (`GENTE` en `src/world/mundo/lugares.gd` y `data/region/`).
- **Misiones:** variá objetivos y cantidades. No siempre llegar, matar 1, tocar 1 y volver.
- **Vecinos:** respuestas propias del jugador en cada charla, rutinas con actividades y diálogos que cambien al terminar la historia, leyendo las marcas que la zona guarda.

### Lo que revisan las pruebas

Comprobá estas tres reglas leyendo los datos antes del push final. Si una falla, la corrida "Pruebas" de GitHub sale en rojo.

- **Cara propia para cada vecino:** la combinación de `cara`, `pelo`, `barba` y `color` del `aspecto` no puede ser igual a la de ningún otro archivo de `data/npc/`, tampoco de otras zonas. Cambiar solo `canas` o `sombrero` no alcanza. No uses una cara de `Rostro.DEL_JUGADOR`. Prueba: `test_every_neighbour_is_someone`, en `tests/unit/test_aspecto.gd`.
- **Dos respuestas como mínimo:** cada nodo de cada diálogo lleva 2 opciones o más, también los de cierre, como `fin` y `libre`. Si las dos cierran lo mismo, tienen que llevar los mismos efectos, para que la misión avance con cualquiera. Solo se salvan los diálogos `nota_` y `pista_`. Prueba: `test_dialogues_have_no_dead_ends`, en `tests/unit/test_story.gd`.
- **Tope de experiencia del Valle:** las misiones principales 1 a 5 más todas las de `region` `valle`, sin `path`, no repetibles y de nivel 20 o menos tienen que dejar al jugador entre nivel 17 y 22 solo con premios. El nivel 23 llega a los 64.034 de experiencia, y al 31/12/2026 esas misiones ya suman 63.378: quedan 655. Una zona nueva del Valle lleva misiones de nivel 21 o más, que no entran en la cuenta. Las demás regiones no tienen un tope que se pruebe. Prueba: `test_first_town_reaches_level_twenty`, en `tests/unit/test_story.gd`.

### Tamaño de la zona

Rige para las zonas que se reserven desde ahora. Las hechas y las que ya están en curso no cambian.

- **Bloque:** cada zona nueva ocupa 2 × 2 sectores (512 × 512 m), los 4 libres y de la misma región. El contenido mínimo no cambia: se reparte en todo el bloque, no se duplica.
- **Distancias:** entre 100 y 150 m de un lugar a otro, con terreno abierto en el medio. Repartí las guaridas por el bloque, no las amontones junto a la aldea.
- **Regiones chicas** (Marjal, Cordillera, Archipiélago): si ya no queda un bloque libre de 2 × 2, usá 2 sectores vecinos; si tampoco hay, 1. Siempre tiene que quedar lugar para llegar a las 8 zonas de la región.
- **Mapa:** en `zonas.json`, el contorno abarca el bloque entero.

### Fortalezas y ciudad

De las 88 zonas, 6 son un lugar grande propio de su bioma: cinco fortalezas de formatos distintos y una sola ciudad, una en cada una de estas regiones.

- **Desierto de Cristal:** la única ciudad. Amurallada, con calles, plaza y barrios.
- **Valle de Ceniza:** castillo sobre una loma, con patio y pocas casas afuera.
- **Cumbres Eternas:** fortaleza de un solo cuerpo contra la montaña, sin calles, con salas y adarves.
- **Tierras Calcinadas:** ciudadela vertical alrededor de un cráter, en niveles unidos por rampas.
- **Reino Sumergido:** palacio hundido en ruinas, sin población estable, tomado por criaturas.
- **Archipiélago Celestial:** fortaleza repartida en varias islas unidas por puentes.

Común a las 6:

- **Núcleo:** grande, que se reconozca de lejos, y con un formato distinto al de las otras cinco. Dentro del núcleo no rige la distancia de 100 a 150 m entre lugares; afuera sí.
- **Cupo y tamaño:** cada una es una de las 8 zonas de su región, no suma a las 88. Lleva el mismo bloque de 2 × 2 sectores y el mismo contenido mínimo. En el Archipiélago, reservá el bloque de 2 × 2 mientras quede uno libre.
- **Arquitectura:** propia del bioma, sin copiar la Ciudad de las Agujas.
- **Rendimiento:** reutilizá las piezas de construcción dentro del mismo lugar e instanciá lo repetido.
- **Turno:** mientras la fortaleza o ciudad de una de esas 6 regiones esté libre, la próxima zona que se tome en esa región es esa. Reservala con la regla 2 y marcala también en la tabla "Fortalezas y ciudad" del registro.

### Cuántas zonas

El rework termina con 8 zonas en cada una de las 11 regiones: 88 en total, entre Codex y Claude.

- **Regiones** (id en `data/mundo.json`): `valle`, `ciudad`, `marjal`, `cordillera`, `desierto_cristal`, `cumbres_eternas`, `pantano_almas`, `archipielago`, `calcinadas`, `sumergido`, `dimension_vacio`.
- **Cupo:** 8 por región, contando "Hechas" y "En curso". No lo pases. Ampliar una zona existente no suma.
- **Al elegir:** tomá la región con menos zonas (hechas más en curso) y, dentro de ella, un bloque libre lo más separado posible de los ya usados.
- **Final:** cuando las 11 regiones tengan 8 en "Hechas", el rework está terminado. No empieces otra zona.
