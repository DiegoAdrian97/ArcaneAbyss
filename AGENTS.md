# Reglas para agentes

El registro oficial del rework del mundo es `docs/rework-mapa/rework-log.md`.

Antes de elegir un bloque, Codex y Claude deben leer las reservas urbanas y las zonas en curso del registro oficial en la última versión de `main`. Los ocho distritos reservados tienen prioridad sobre las reglas generales de selección. Para trabajar en paralelo, anotá el responsable y el inicio del distrito en el registro compartido antes de construir.

## Rework del mapa

1. **Antes de elegir zona:** ejecutar `git fetch origin main` y consultar el registro actualizado. No repetir zonas terminadas, salvo ampliaciones planificadas, ni superponer bloques.
2. **Antes de empezar:** identificar la region, zona, sectores y coordenadas reales del area. Respetar los cupos y prioridades del plan.
3. **Antes del push:** integrar los cambios de `origin/main`, sin force push y sin descartar trabajo ajeno. Ejecutar las pruebas correspondientes.
4. **Al terminar:** actualizar el registro, el avance por region, la tabla de fortalezas y ciudad cuando corresponda, `zonas.json` y `mapa-rework.png`.
5. **Despues del push:** comprobar que el workflow Pruebas correspondiente al commit publicado termine correctamente en todos sus jobs.
6. **Si falla alguna prueba:** corregirla, volver a ejecutar las pruebas y publicar la correccion. No comenzar otra zona hasta que el workflow este completamente aprobado.
7. No utilizar `[skip ci]` en commits de rework, correcciones o actualizaciones cartograficas.
8. Si no se puede consultar GitHub Actions, detener el avance e informar que la validacion remota esta pendiente.

### Contenido mínimo por zona

Rige desde ahora para toda zona nueva o ampliada. Referencia de cantidad de contenido: La Costra Negra (commit `bb13614`).

- 5 NPC con diálogo.
- 5 misiones: una cadena principal más secundarias.
- 20 enemigos nuevos, cada uno con modelo o escena propia. No reutilices modelos existentes.
- En cada rework, incluidos los de ampliación, diseñá habilidades y ataques nuevos para cada enemigo. No recicles ataques o habilidades existentes ni los repitas entre especies. Darles otro nombre o variar solo sus estadísticas no alcanza.
- Construcciones e historia propias de la zona.

Una zona que no llega al mínimo no pasa a "Hechas". Para ampliar una zona existente, conservar su registro hasta finalizar la ampliacion. No incrementar el cupo de zonas.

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

Rige para las nuevas zonas del rework. Las hechas y las que ya están en curso no cambian.

- **Bloque:** cada zona nueva ocupa 2 × 2 sectores (512 × 512 m), los 4 libres y de la misma región. El contenido mínimo no cambia: se reparte en todo el bloque, no se duplica.
- **Distancias:** entre 100 y 150 m de un lugar a otro, con terreno abierto en el medio. Repartí las guaridas por el bloque, no las amontones junto a la aldea.
- **Regiones chicas** (Marjal, Cordillera, Archipiélago): si ya no queda un bloque libre de 2 × 2, usá 2 sectores vecinos; si tampoco hay, 1. Siempre tiene que quedar lugar para llegar a las 8 zonas de la región.
- **Mapa:** en `zonas.json`, el contorno abarca el bloque entero.

### Construcciones y senderos en el mapa

Toda zona terminada debe ser reconocible en el mapa del jugador y en el mapa interno de seguimiento.

- Las ciudades, fortalezas, edificios, murallas y caminos deben existir fisicamente en el mundo.
- Cada zona debe contar con un acceso transitable a pie, conectado con la red de caminos cuando corresponda.
- Los caminos deben evitar agua profunda, pendientes intransitables y construcciones.
- La cartografia se obtiene mediante capturas reales del Map Baker.
- No dibujar edificios, ciudades ni caminos ficticios sobre las imagenes del mapa.
- No es obligatorio crear planos o huellas manuales para representar construcciones.
- Conservar las huellas existentes si alguna herramienta o sistema del juego depende de ellas.
- El mapa interno debe mostrar las construcciones reales y las marcas de avance del rework.
- El mapa del jugador nunca debe contener marcas internas de desarrollo.


### Fortalezas y ciudad

El plan original incluye cinco fortalezas y La Andariega. Estas seis zonas se conservan y son independientes de las dos ciudades nuevas.

- **Desierto de Cristal:** La Andariega. Amurallada, con calles, plaza y barrios.
- **Valle de Ceniza:** castillo sobre una loma, con patio y pocas casas afuera.
- **Cumbres Eternas:** fortaleza de un solo cuerpo contra la montaña, sin calles, con salas y adarves.
- **Tierras Calcinadas:** ciudadela vertical alrededor de un cráter, en niveles unidos por rampas.
- **Reino Sumergido:** palacio hundido en ruinas, sin población estable, tomado por criaturas.
- **Archipiélago Celestial:** fortaleza repartida en varias islas unidas por puentes.

Común a las 6:

- **Núcleo:** grande, que se reconozca de lejos, y con un formato distinto al de las otras cinco. Dentro del núcleo no rige la distancia de 100 a 150 m entre lugares; afuera sí.
- **Cupo y tamaño:** cada una es una de las 8 zonas de su región, no suma a las 88. Lleva el mismo bloque de 2 × 2 sectores y el mismo contenido mínimo. En el Archipiélago, utiliza un bloque de 2 × 2 mientras quede uno libre.
- **Arquitectura:** propia del bioma, sin copiar la Ciudad de las Agujas.
- **Rendimiento:** reutilizá las piezas de construcción dentro del mismo lugar e instanciá lo repetido.
- **Turno:** mientras la fortaleza o ciudad de una de esas 6 regiones esté libre, la próxima zona que se tome en esa región es esa. Registrala tambien en la tabla "Fortalezas y ciudad".

### Dos ciudades nuevas de cuatro distritos cada una

Las reservas de [Ciudades nuevas](docs/rework-mapa/rework-log.md#ciudades-nuevas) son obligatorias. Excluí sus 32 sectores de toda selección ordinaria. Si surge una incompatibilidad de terreno, acordá y registrá un bloque sustituto completo antes de liberar el anterior. Un cambio de responsable nunca libera cupos para otro uso.

- Cada ciudad ocupa cuatro zonas contiguas en cuadrado. Diseñá la planta completa, accesos, alturas, calles, plazas, servicios y trama antes de construir el primer distrito. Comprobá en Godot el relieve, agua, rutas y lugares preexistentes. Conservá su acceso.
- Usá Ciudad de las Agujas como referencia de escala, densidad, barrios habitados y actividad. Cada ciudad tendrá arquitectura del bioma, un perfil reconocible, comercio, servicios, interiores accesibles, vecinos con rutinas y una historia propia con consecuencias en los cuatro barrios y vínculos con la historia del mundo.
- Cada distrito cumple por separado todos los mínimos de zona. En el núcleo urbano se permiten calles densas y barrios contiguos. Situá los encuentros hostiles en exteriores, subsuelos o áreas de conflicto sin convertir los servicios en zonas de combate. En el Valle respetá el límite de experiencia.
- Verificá cruces de distrito a pie, colisiones, continuidad de calles, rendimiento y misiones entre barrios. Actualizá la cartografía al construir. Al terminar la ciudad, incorporá un único hito urbano en ambos mapas.
- Cada distrito pasa de reservado a en curso y luego a hecho en la misma fila del registro. Contalo una sola vez. Cada ciudad queda terminada al completar sus cuatro distritos y validar su recorrido y desenlace conjunto.

### Cuántas zonas

El rework termina con 8 zonas en cada una de las 11 regiones: 88 en total.

- **Regiones** (id en `data/mundo.json`): `valle`, `ciudad`, `marjal`, `cordillera`, `desierto_cristal`, `cumbres_eternas`, `pantano_almas`, `archipielago`, `calcinadas`, `sumergido`, `dimension_vacio`.
- **Cupo:** 8 por región, contando hechas, en curso y reservas urbanas pendientes. No lo pases. Ampliar una zona existente no suma.
- **Al elegir una zona ordinaria:** tomá la región con menos cupos ocupados (incluidas reservas urbanas) y, dentro de ella, un bloque libre lo más separado posible de los ya usados.
- **Final:** cuando las 11 regiones tengan 8 en "Hechas", el rework está terminado. No empieces otra zona.

## Mantenimiento de la cartografía del mundo

El mapa del jugador debe mantenerse sincronizado con la geografía real del mundo.

### Regeneración parcial

Cuando un rework modifique el terreno, caminos, ciudades, fortalezas, vegetación, ríos, lagos u otros elementos geográficos visibles:

- Identificar las coordenadas reales de toda el área modificada.
- Incluir las zonas adyacentes afectadas por las modificaciones.
- Regenerar únicamente los mosaicos afectados mediante `bake_area()`.
- Conservar los mosaicos que no hayan sido modificados.
- Actualizar los sectores, regiones y continente mediante el generador incremental.
- Actualizar `docs/rework-mapa/mapa-base.png`.
- Regenerar `docs/rework-mapa/mapa-rework.png`.
- Verificar que las marcas de desarrollo no aparezcan en el mapa del jugador.

No regenerar la cartografía por modificaciones exclusivamente relacionadas con combate, habilidades, estadísticas, diálogos o misiones que no alteren la geografía.

### Regeneración completa

Realizar una regeneración completa mediante `bake_all(false)` cuando:

- Se finalice el rework de las 88 zonas del mundo.
- Se modifiquen globalmente los biomas o el terreno.
- Se modifique el sistema de renderizado cartográfico.
- Se cambien las dimensiones o coordenadas del continente.
- Se detecten inconsistencias generalizadas entre mosaicos.

### Validación

Las capturas deben realizarse en una partida descartable y sin cooperativo.

Después de cada actualización cartográfica, ejecutar las pruebas correspondientes, subir los cambios y verificar que todos los tests del workflow de GitHub hayan finalizado correctamente antes de continuar con otra zona.

Si el agente no dispone de un entorno gráfico compatible con Godot, debe informar que la captura cartográfica está pendiente. No debe inventar capturas ni declarar que el mapa está actualizado sin haberlo comprobado.

El mapa de seguimiento es exclusivamente una herramienta de desarrollo y nunca debe utilizarse como mapa del jugador.

### Comandos oficiales de cartografia

Ejecutar desde la raiz del proyecto con la version de Godot correspondiente.

Captura parcial:

    godot --path . -- --map-bake-area X Z ANCHO ALTO

Las coordenadas corresponden a metros reales del mundo.
Incluir toda la superficie modificada y los sectores vecinos afectados.

Publicacion incremental:

    python tools/mapa/generar_mapa.py --incremental

Captura completa:

    godot --path . -- --map-bake-full
    python tools/mapa/generar_mapa.py

Reanudar capturas faltantes o invalidas:

    godot --path . -- --map-bake-resume

La reanudacion no garantiza actualizar mosaicos antiguos validos.
Para una renovacion completa utilizar el modo full.

Validacion cartografica:

    python tools/mapa/generar_mapa.py --validar
    python -m unittest discover -s tests/python -v

Actualizar el mapa interno:

1. Copiar assets/maps/continente/mapa.png a docs/rework-mapa/mapa-base.png.
2. Actualizar zonas.json y el registro de avance.
3. Ejecutar:

    python docs/rework-mapa/dibujar.py docs/rework-mapa/mapa-base.png docs/rework-mapa/mapa-rework.png

### Seguridad cartografica

- No ejecutar dos capturas simultaneamente.
- No ejecutar dos generadores Python simultaneamente.
- No generar mapas mientras Godot captura mosaicos.
- Si una publicacion se interrumpe, ejecutar nuevamente el generador incremental.
- No eliminar manualmente el marcador de actualizacion pendiente.
- En Windows, utilizar tools/mapa/recuperar_bloqueo.ps1 para recuperar bloqueos abandonados, con Godot cerrado.
- No utilizar partidas personales ni sesiones cooperativas para capturar mapas.
- No publicar capturas incompletas, corruptas o visualmente incorrectas.
- Agregar tests de regresion al modificar los sistemas cartograficos.
- Realizar las pruebas graficas y de rendimiento con una GPU compatible.

### Control antes de publicar el mapa

- Para un cambio local, capturar con `--map-bake-area` y publicar con `--incremental`. Al completar las 88 zonas, usar `--map-bake-full` y generar de nuevo las tres escalas. El modo de reanudación conserva las capturas válidas aunque estén desactualizadas.
- Las capturas por línea de comandos requieren el ejecutable del editor con el proyecto fuente. Los atajos de captura solo se habilitan al arrancar con `-- --map-baker-hotkeys` en el editor y sin cooperativo. Nunca habilitarlos en una partida personal.
- Revisar los PNG publicados con `python tools/mapa/generar_mapa.py --validar --origen assets/maps/sectores --informe build/revision-mapa`. En CI consultar el artefacto `revision-cartografia`. Revisar las uniones enumeradas en el informe actual, aunque una revisión anterior haya encontrado un cambio de bioma en el mismo lugar.
- Comparar los dos lados del corte con la geometría y los materiales reales. Ver `docs/rework-mapa/revision-uniones.md`. Recapturar solo los sectores con errores confirmados. No retocar los píxeles ni ocultar alertas.
- Versionar las texturas y sus .import. El instalador debe verificar 273 texturas con sus dimensiones desde el PCK en un perfil nuevo antes de comprimirlo. Si falla, corregir la exportación sin copiar capturas a AppData.

### Exploración gradual del mapa

- Las máscaras de superficie y Abismo pertenecen al personaje en WorldState. No compartirlas con la partida anfitriona ni copiar activaciones de santuarios. Las mazmorras conservan su mapa de salas.
- Conservar origen, extensión, formato y precisión de las máscaras al actualizar sectores. Las capturas y los PNG del instalador siempre contienen el mundo completo. La niebla se aplica en la interfaz y no se hornea.
- Registrar los nuevos hitos físicos en Mundo.FIJOS y data/hitos_mapa.json. Las ciudades y fortalezas aparecen al avistarlas. El resto de los lugares exige descubrimiento propio. Comprobar misiones y marcadores con la niebla activa.
- Para inspeccionar el juego desde el editor usar `godot --path . -- --map-preview`, con ranuras separadas en user://test/map-preview/saves y sin cooperativo. En el mapa, F6 alterna cuadrícula y polígonos, F7 alterna la visibilidad completa, F8 reinicia la exploración de la capa de prueba actual y Ctrl+Shift+T permite el salto libre. No habilitar estas opciones en exportaciones.
- Ejecutar `godot --headless --path . -s res://tests/run.gd -- test_exploracion` y verificar el paquete con `--verify-map-package`. El workflow incluye la suite por descubrimiento automático. Revisar en GPU el borde animado de la niebla a tres escalas, el cambio de capa y las sesiones cooperativas cercanas y lejanas.
