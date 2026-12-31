# Reglas para agentes (Codex y Claude)

Codex y Claude trabajan a la vez en el rework del mapa, cada uno en una zona distinta. El registro compartido es `docs/rework-mapa/rework-log.md`: ahí se lee qué zonas están tomadas y ahí se anota la propia.

## Rework del mapa

1. **Antes de elegir zona:** hacé `git fetch origin main` y leé el registro de `origin/main` (`git show origin/main:docs/rework-mapa/rework-log.md`). No elijas una zona que esté en "Hechas" o "En curso", ni un bloque que se superponga con alguno de esos (ver "Tamaño de la zona").
2. **Reservá antes de empezar:** agregá tu fila en "En curso" con zona, región, sectores (los 4, o el rango x, z completo), quién sos (Codex o Claude) y desde cuándo (fecha y hora de Argentina). Pusheá solo ese archivo a `main`, con `[skip ci]` en el mensaje del commit. Si el push es rechazado, hacé fetch y rebase y volvé a leer el registro: si la zona ya fue tomada, elegí otra.
3. **Antes del push final:** hacé fetch y rebase sobre `origin/main`, sin force push, y conservá los cambios del otro. Si los dos tocaron un mismo archivo, quien llega segundo espera el push del otro e integra lo suyo encima. La versión del juego sube desde la que esté en `main`.
4. **Al terminar:** pasá tu fila de "En curso" a "Hechas" con su commit, y actualizá la tabla "Avance por región" del registro, `docs/rework-mapa/zonas.json` y `docs/rework-mapa/mapa-rework.png`.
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

### Tamaño de la zona

Rige para las zonas que se reserven desde ahora. Las hechas y las que ya están en curso no cambian.

- **Bloque:** cada zona nueva ocupa 2 × 2 sectores (512 × 512 m), los 4 libres y de la misma región. El contenido mínimo no cambia: se reparte en todo el bloque, no se duplica.
- **Distancias:** entre 100 y 150 m de un lugar a otro, con terreno abierto en el medio. Repartí las guaridas por el bloque, no las amontones junto a la aldea.
- **Regiones chicas** (Marjal, Cordillera, Archipiélago): si ya no queda un bloque libre de 2 × 2, usá 2 sectores vecinos; si tampoco hay, 1. Siempre tiene que quedar lugar para llegar a las 8 zonas de la región.
- **Mapa:** en `zonas.json`, el contorno abarca el bloque entero.

### Cuántas zonas

El rework termina con 8 zonas en cada una de las 11 regiones: 88 en total, entre Codex y Claude.

- **Regiones** (id en `data/mundo.json`): `valle`, `ciudad`, `marjal`, `cordillera`, `desierto_cristal`, `cumbres_eternas`, `pantano_almas`, `archipielago`, `calcinadas`, `sumergido`, `dimension_vacio`.
- **Cupo:** 8 por región, contando "Hechas" y "En curso". No lo pases. Ampliar una zona existente no suma.
- **Al elegir:** tomá la región con menos zonas (hechas más en curso) y, dentro de ella, un bloque libre lo más separado posible de los ya usados.
- **Final:** cuando las 11 regiones tengan 8 en "Hechas", el rework está terminado. No empieces otra zona.
