# 05 · Mundo: planos y construcción

Cada región = 512×512 m, centro en (0,0), norte = −Z, alturas 1 muestra/m (513²). Bordes: riscos o agua, nunca pared invisible a la vista. Regla de oro: desde cada cruce se ven ≥ 2 puntos de interés (silueta alta, luz o humo). Santuario cada ~120 m de recorrido. Coordenadas aproximadas: ajustar al relieve.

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
Muralla r≈130 · Plaza del Pozo (0,0): enorme foso circular r=16 con luz del Abismo y **ascensor** (portal a estratos) · mercado (60,40) · taberna · Orden del Sello (−80,−40) blanco/oro · Círculo del Vacío (80,−60) púrpura · Liga de Artesanos (−60,70) bronce y engranajes · biblioteca · tablón de contratos · puertas N (Valle), O (Marjal), E (Cordillera). Afueras: 3 grietas, patrullas, granja quemada, cementerio.
## Abismo
**Umbral** de cada estrato: sala fija con portal, santuario, tablero de modificadores y vista impactante. Luego mazmorra generada.

## Mazmorras (`src/dungeon/`)
Plantillas de sala (`scenes/rooms/<bioma>/*.tscn`, celda 4 m, `DoorSocket` con dirección) hechas a mano por constructor: entrada, combate_s/m/l, bifurcación, cofre, santuario, élite, acertijo, trampa, recurso, vista, arena_jefe + corredores y escaleras. `DungeonGenerator` (semilla): grafo con camino principal garantizado + ramas; coloca en grilla sin solapes; valida alcanzabilidad, puertas enfrentadas y llaves ANTES de instanciar; reintenta con semilla derivada. `DungeonBuilder` instancia, cierra huecos, hornea navmesh y puebla según bioma, nivel, modificadores.
**Cripta de la Fractura**: grafo fijo del GDD (entrada → combate → bifurcación con cofre → santuario → élite → arena), 12–20 min.
Biomas de estrato reutilizan el kit cripta con otra paleta/acumulación + piezas propias: Galerías de Hueso, Bosque Hondo (hongos, raíces, agua), Forja Dormida (lava, engranajes, bronce), Ciudad Invertida (agujas colgando, hielo, gravedad), El Vacío (plataformas sobre la nada).
