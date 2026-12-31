# 05 · Mundo: planos y construcción

Cada región es un cuadrado de `RegionDefinition.half` × 2 metros (Valle 768×768, Ciudad de las Agujas 1088×1088), centro en (0,0), norte = −Z, alturas 1 muestra/m . Bordes: riscos o agua, nunca pared invisible a la vista. Regla de oro: desde cada cruce se ven ≥ 2 puntos de interés (silueta alta, luz o humo). Santuario cada ~120 m de recorrido. Coordenadas aproximadas: ajustar al relieve.

## Mundo abierto
Un solo mapa de 8192 × 8192 m (X −4096…4096, Z −3328…4864) sin murallas entre zonas: solo el borde del mapa está cerrado, por cordilleras. Se cruza todo a pie menos el **Archipiélago Celestial**, rodeado por un río de 120 m que obliga a volar (`Mundo._corriente` devuelve a la orilla).
- `python3 tools/mundo/mundo.py` (~90 s): relieve cada 4 m, zonas, ríos, caminos y ~1340 lugares → `data/mundo.json`, `mapa.png` y crudos en `tools/mundo/out/mundo/`. Después `--import` y `godot --headless --path . -s res://tools/mundo/mundo.gd` → `assets/mundo/mundo.res` y `lejos.scn`. Rehacerlo si cambia el borde de una zona hecha a mano. Después de `region_builder` y antes de esto: `godot --headless --path . -s res://tools/mundo/suelos.gd` (mezcla el suelo donde dos zonas a mano se tocan).
- Nada cambia de golpe: suelo, flora y color de cada zona entran en la vecina a lo largo de cientos de metros (`mez` en mundo.py, `Sector._flora_de`), y el cielo tarda `Atmosphere.CROSS_SECONDS`.
- Valle, Ciudad, Marjal y Cordillera siguen hechas a mano en su cuadrado; lo demás se arma jugando: `Mundo` (hijo de `Continent`) pide sectores de 256 m a `Sector.armar`, en otro hilo (~0,1 s cada uno). Flora por zona: `Sector.FLORA`. Constructores de lugares: `lugares.gd` (una función por tipo). Hitos de Blender: `tools/arte/mundo.py`.
- `World.level_root` es el pedazo que se pisa (zona a mano o sector); `GameSession.world.region`, la zona. `Continent.at` da la zona de un punto, `at_mano` solo las hechas a mano, `under` el nodo cargado. El Abismo flota a 900 m (`Continent.SKY`).

Lugares a mano en el mundo abierto: `Mundo.FIJOS` (se suman a los de `mundo.json`, no tocan el relieve). Primero: la aldea de los barqueros del Pantano (x −2048…−1792, z 256…512).

## Canal de construcción
1. `tools/mundo/terreno.py <region>` (offline, numpy/C): relieve a mano (valles, mesetas de POI, cauces, senderos por splines) + ruido + erosión hidráulica → `assets/regions/<id>/`: `altura.res`, `control_a.png control_b.png` (pesos de 8 capas), `senderos.json`, `dispersion.res` (especie, posición, rotación, escala), `mapa.png` (mapa ilustrado 1024² para la UI), `poi.json`.
2. `src/world/build/region_builder.gd` (se corre headless): arma `scenes/regions/<id>.tscn` con mallas de terreno por trozos de 32 m con 4 LOD y faldones, HeightMapShape3D, MultiMesh de vegetación por celdas de 64 m y LOD, colisión de árboles y rocas, instancias de POI, spawners, navmesh horneada (guardada como recurso), zonas de audio. Escenas abribles y editables en el editor.
3. POI = `scenes/poi/<id>.tscn` hechas por constructores en `src/world/build/poi_*.gd`.
Pasto cercano: `GrassField` (celdas de 8 m alrededor del jugador, generadas en hilo desde control + altura).

## Valle de Ceniza (niv. 1–10) — bosque húmedo, ceniza que cae, luz ámbar baja
- **Rescoldo** (−20,150) r≈55: plaza con pozo y santuario; casa de Ysra (inicio), herrería, taberna, capilla, puestos, tablón, torre vigía, establo, 6–8 casas, muñecos de práctica, faroles. **Casa del jugador** (−65,125) con parcela 16×16 m.
- Sendero al norte: (−20,95)→(20,20) **Cruce** (santuario, cartel)→ oeste **Primera Fractura** (−95,−35) claro con rocas flotantes; este **Atalaya Rota** (135,−25) ruinas en colina, guardián, torre trepable; norte **Cripta de la Fractura** (10,−200) entrada monumental en el risco, visible desde el Cruce, con braseros y resplandor magenta. Santuario previo (−15,−165).
- **Campamento de Nara** (−150,−130) · **Mina Vieja** (95,85) herramientas de Bram, vetas · **Santuario Mudo** (170,−150) · **Cueva de las Luces** (−180,60) runa gravedad · **Ermita Hundida** (185,110) runas arcano y escudo (acertijo de 3 glifos).
- Río Pardo del NO al SE, puente de madera al norte de la aldea, laguna (120,190). Atajos: tronco que se derriba sobre el río, reja de la Atalaya que abre desde adentro, elevador de la mina. ≥ 8 secretos (cofre oculto, inscripción, pared ilusoria, cuervos que marcan).
- Salida sur (0,245) a la Ciudad (cerrada hasta terminar Acto I; se ve el derrumbe y los ingenieros).
## Marjal de los Ecos (12–22) — agua quieta, niebla verdosa, hongos cian
Palafitos (120,150) caserío sobre pilotes con pasarelas y 5 NPC · Árbol Madre (0,−130) arena de la Madre de los Ecos · 3 Piedras de Eco (−150,40) (60,−20) (150,−120) · Capilla Hundida (−120,−150) · Alambique (−60,120) · Osario Flotante (190,20) · gases venenosos, aguas que frenan, fuegos fatuos que guían (o engañan).
## Cordillera de Cristal (20–32) — nieve, cristal cian/violeta, aurora
Sube de z=230 (0 m) a z=−200 (110 m) en terrazas y pasos. Refugio de Escarcha (−40,170) · Lago Espejo (90,60) · 3 Cristales a afinar (−150,40) (30,−40) (160,−70) · Campo Ingrávido (−120,−110) rocas flotantes, gravedad 0.35 · Expedición perdida (170,120) · Corona Prismática (0,−200) arena del Coloso.
## Ciudad de las Agujas (centro social; afueras 10–35) — gótica, torres finísimas, adoquín mojado, ventanas cálidas
Muralla r≈130 · Plaza del Pozo (0,0): enorme foso circular r=16 con luz del Abismo y **ascensor** (portal a estratos) · mercado (60,40) · taberna · Orden del Sello (−80,−40) blanco/oro · Círculo del Vacío (80,−60) púrpura · Liga de Artesanos (−60,70) bronce y engranajes · biblioteca · tablón de contratos · puertas N (Valle), O (Marjal), E (Cordillera). Afueras: 3 grietas, patrullas, granja quemada, cementerio y un anillo exterior (Vadofrío, molino, aserradero, bastión, atalaya, túmulos, contrabandistas, laguna, ermitaño: `poi_anillo.gd`).

**Refugio.** Las puertas de la ciudad están siempre abiertas y ningún enemigo entra a una población ni persigue adentro (`src/world/town.gd`); solo las oleadas de misión (`raider`). No hay campamentos a menos de 60 m de la muralla.
**Calle de los Oficios** (avenida este): diez casas con la planta baja abierta, cada una un local con su gente y su mercadería (`poi_comercios.gd`, `Mannequin`, `Ware`). `CityLife` trae a los paseantes: caminan, entran a comprar, salen y charlan en corrillos.
## Abismo
**Umbral** de cada estrato: sala fija con portal, santuario, tablero de modificadores y vista impactante. Luego mazmorra generada.

## Mazmorras (`src/dungeon/`)
Plantillas de sala (`scenes/rooms/<bioma>/*.tscn`, celda 4 m, `DoorSocket` con dirección) hechas a mano por constructor: entrada, combate_s/m/l, bifurcación, cofre, santuario, élite, acertijo, trampa, recurso, vista, arena_jefe + corredores y escaleras. `DungeonGenerator` (semilla): grafo con camino principal garantizado + ramas; coloca en grilla sin solapes; valida alcanzabilidad, puertas enfrentadas y llaves ANTES de instanciar; reintenta con semilla derivada. `DungeonBuilder` instancia, cierra huecos, hornea navmesh y puebla según bioma, nivel, modificadores.
**Cripta de la Fractura**: grafo fijo del GDD (entrada → combate → bifurcación con cofre → santuario → élite → arena), 12–20 min.
Biomas de estrato reutilizan el kit cripta con otra paleta/acumulación + piezas propias: Galerías de Hueso, Bosque Hondo (hongos, raíces, agua), Forja Dormida (lava, engranajes, bronce), Ciudad Invertida (agujas colgando, hielo, gravedad), El Vacío (plataformas sobre la nada).

## Agua, relieve y ambientación (0.4.0)
- `tools/mundo/<region>.py` además de FLATS/HILLS/ROADS: `STREAMS` (arroyos; un punto con cuatro números es una cascada: nivel de arriba y de abajo), `PLATEAUS` (mesetas con borde de risco), `MEADOWS` (claros con flores), `WOODS` (especies por zona), `FIELDS` (cultivos en hileras), `PATCHES` (algo tupido en un lugar). `terreno.py <id> --cauces` imprime el suelo natural en cada punto del agua para elegir los niveles.
- Los caminos no pasan de 24 % de pendiente y donde cruzan un arroyo sale un puente solo (`bridges` en poi.json → `PoiDetalles.puentes`).
- Orden para rehornear: `terreno.py valle`, `terreno.py ciudad` (lee la costura del valle), `region_builder.gd -- valle | ciudad`, `fundir.gd` y después el mundo abierto (abajo), que se apoya en sus bordes.
- `poi_detalles.gd`: ~27 escenas chicas (carro volcado, corro de hongos, espantapájaros…) que se reparten solas donde hay lugar. `poi_confines.gd` y `poi_confines_agujas.gd`: los lugares con nombre de la mitad nueva.
- `region_assembler.gd`: `_free_roads` corre lo que quedó sobre un camino, `_calm_shrines` aleja las patrullas de santuarios y vecinos, `_weld` cose los mosaicos de la malla de caminar (sin eso el motor tarda medio minuto en unirlos).
- `src/world/terrain/{waterfall,river_voice,fauna}.gd`: cascadas, rumor del agua, manadas, bandadas, mariposas y luciérnagas.
- Prueba de caminos a galope: `tools/gd run --fixed-fps 60 -s res://tests/galope.gd -- valle|ciudad`.

## La ciudad densa y el botín por zona (0.5.0)
- `tools/mundo/ciudad.py`: `OUTLINE` es la muralla irregular, `STREETS` las calles (nombre → medio ancho y puntos) y las casas se acomodan solas contra los dos cordones; donde queda un hueco sale un patio (`PATIOS`). Agregar una calle = agregar una línea y rehornear. Los carteles de las calles los pone `poi_ciudad.gd` (`STREET_NAMES`).
- Oclusores: ninguna caja puede abarcar un lugar caminable (adentro de una, el mundo de afuera desaparece). `ciudad_viva.gd` lo comprueba punto por punto.
- Dibujos por cuadro: el suelo y las siluetas de árboles se juntan de lejos en bloques (`terrain.gd` BLOCKS, `vegetation.gd` BLOCK), y las piezas chicas distintas de cada lugar vienen fundidas en `assets/regions/fusion/`. **Después de cambiar una escena de `scenes/poi` o `scenes/regions`: `godot --headless --path . -s tools/mundo/fundir.gd`** (si se olvida, esas piezas se dibujan sueltas y avisa `test_dibujos.gd`). El mismo programa hornea las copias lejanas (`assets/regions/lejanos/`), los apoyos, sombras de contacto y adornos de fachada (`fusion/*_asiento.res`) y las mallas unidas (`fusion/lotes.res`): calcularlas en plena partida frenaba el juego hasta medio segundo. `horneado.json` guarda con qué escenas se hizo y `test_asiento.gd` avisa si quedó viejo. Un modelo cambiado no usa su malla unida vieja: se une en el momento.
- Especies: `veg_variar.gd` reparte árboles, rocas y acantilados por manchas y por región sobre la dispersión ya hecha (al rehornear lo llama `region_assembler`; suelto, `tools/mundo/variar.gd`). Una especie nueva va en `tools/arte/naturaleza.py`, `Vegetation.SPECIES` y `VegVariar.WOODS`.
- Reflejos: el agua usa `reflejo_plano.gd` (cámara espejada, un plano por vez) y lo demás, los reflejos en pantalla. Color: `gradacion.gd`, una tabla 3D por región y hora; una región nueva suma su fila en LOOKS. Fachadas: `fachadas.gd` pone los adornos de `tools/arte/adornos.py`; si cambia un edificio, correr esa herramienta. Bordes y herrajes finos usan la trim sheet `molduras` (ocho tiras).
- El botín de equipo se centra en el nivel del enemigo o cofre con una variación triangular de ±2, limitada a 1–100. La tabla regional o del estrato tiene un 70 % de preferencia para las familias y conjuntos elegibles. Los requisitos de equipo coinciden con la potencia. Los enemigos con nombre, élites y jefes suman respectivamente 25, 50 y 100 puntos de hallazgo mágico, sin acumular entre categorías.
- Los enemigos siguen el nivel del personaje hasta `RegionDefinition.level_max` + 5.
- Nada de guardar un nodo que puede borrarse sin un `get` que devuelva null: en la versión instalada, un `as` sobre algo borrado cierra el juego. Prueba: `manos.gd -- expedicion` con `-d`.
