# 08 · Estado y atajos (leé esto antes de explorar)

El juego YA corre: menú → `SceneRouter.start_game` → `scenes/regions/valle.tscn` con HUD → `SceneRouter.goto_dungeon` (cripta). Faltan piezas y pulido para la primera versión jugable (Acto I completo).

## Probar
- `tools/gd check` · `tools/gd run -s res://tests/run.gd -- <suite>` (formulas inventory combat quests loot save story review balance magic player enemies world_gameplay dungeon region_valle)
- Partida real con capturas: `T=1500 tools/gd flujo <carpeta> juego hora=17 ir=x,z,yaw,pitch esperar=4 foto=nombre cripta foto=c1 ui=inventario foto=inv cerrar accion=atacar …` (pasos en `tests/flujo_pasos.gd`; ~3–4 min cargar el valle; juntá muchas fotos en una sola corrida).
- Valle: `tools/mundo/build.sh` (reconstruye con los modelos que haya, ~80 s) y `tools/mundo/capturas.sh [cuadros] [vista…]` (16 vistas con nombre). Salas: `tools/gd run -s res://src/dungeon/build/build_rooms.gd`.

## Dónde está cada cosa
- Valle: `src/world/build/{build_valle,poi_rescoldo,poi_valle,poi_base,region_kit}.gd`; relieve `tools/mundo/valle.py`. Cripta: `src/dungeon/build/{crypt_rooms,room_composer}.gd`, `dungeon_builder.gd`, `dungeon_population.gd`.
- Render: `src/gfx/{atmosphere,material_library,gfx_quality}.gd`, `assets/shaders/`, perfiles `data/region_ambiente/`.
- VFX: `src/magic/vfx/` (API `SpellVfx`), shaders `assets/shaders/vfx/`; demo `tests/escenas/vfx.tscn`.
- Jugador: `src/player/` (`viewmodel.gd`, `viewmodel_poses.gd`). Brazos `assets/models/fp/brazos.glb`, armas `assets/models/armas/*.glb` (22, completas).
- Interactivos/NPC: `src/world/interact/`, `src/world/npc/`. IDs que piden las misiones: `docs/arq/07_ids_mundo.md`.
- Caras: 24 (8 del jugador, 16 de vecinos), 12 peinados y 4 barbas en `assets/models/caras/`, generadas por `tools/arte/personajes/caras.py [ids]`; el juego las pone con `src/gfx/rostro.gd`. El aspecto de cada vecino va en `aspecto` de su `data/npc/*.tres`, el del jugador en `CharacterState.look`. Hoja de prueba: `caras_prueba.sh`.
- Animaciones: todo clip humano pasa por `tools/arte/personajes/clips.gd` (`munecas.gd`: muñeca ≤ 17°, brazo desde el hombro con el codo abajo; `andar.gd`: caminar, correr, saltar y montar por cinemática inversa). Para rehacerlos: `reanimar.gd`.
- Monturas: `src/player/riding.gd`. No se pelea ni se tocan objetos montado (sí se habla), cualquier daño baja salvo en el aire. Pruebas: `tests/{monturas,refugio,ciudad_viva,alcance}.gd`.
- Animales sueltos y fieras: `tools/arte/criaturas/salvajes.py` (los cuerpos de `monturas.py` sin aperos, más el ciervo). Enemigos con cuerpo de vecino: campo `atuendo` de `EnemyDefinition` (clips, tinte, cara, arma).
- Historia de los confines: `tools/datos/historia/confines/*.txt` → `tools/gd run -s res://tools/datos/historia.gd -- confines` (solo pisa lo suyo). Bot: `tools/gd manos -- confines [ciudad]`.
- Historia principal entera (m6 a m13) en el mundo real: `tools/gd manos -- campana [circulo] [dominar|limitar]` (~6 min, sin ventana). Duelo de m9: `src/world/story/duelo_ruptura.gd`; placa, eco y núcleo: `DungeonBuilder._story` y `_victory`.
- Motion Matching del jugador: banco `assets/anim/pasos.res` (`tools/arte/personajes/pasos.py` + `pasos.gd`), búsqueda `src/player/motion_match.gd`, pose y pie clavado en `player_body.gd` (`_base_pose`, `_steps`). Enemigos y vecinos: `src/core/clip_match.gd` (entrada al clip) y `Enemy._gait`. Los pesos de `pasos.py` y `motion_match.gd` van juntos.
- Rendimiento: turnos de IA `src/enemies/ai_budget.gd`; mallas cercanas del terreno solo alrededor (`terrain.gd` `refine`); al soltar una región, `src/world/lod/purga.gd`; nodos reciclados `src/core/pool.gd`.
- Barras: 5 × 6 en `CharacterState` (`slot_at`, `action_at`), teclas `tecnica_7..30`; configuraciones `ConfigService`; daño por técnica `DamageLog`.
- Mundo abierto (8 × 8 km, 11 zonas pegadas): `src/world/mundo/` (ver 05_mundo). Jefes de zona: `umbral_boss.gd`, `EnemyFactory.LORDS`. Pruebas: `test_mundo_abierto.gd` y `tests/mundo.gd` (lo cruza entero a pie, ~6 min).
- Cooperativo (salas con código, sin abrir puertos): `src/multiplayer/`, ver docs/COOPERATIVO.md; prueba de dos juegos: `WS_DIR=/tmp/ws tests/coop/partida.sh`.
- Misiones de especialización: `tools/datos/historia/ramas/ramas.txt` → `historia.gd -- ramas`.
- UI: kit en `src/ui/ui_kit.gd` + `ui2.gd`; hechas: menu carga hud inventario personaje grimorio banco_hechizos dialogo opciones pausa muerte ayuda. Texto largo: `wrap_label` (no `wrap`, choca con la función global).
- Primera persona: clips en `assets/models/fp/brazos_anim.glb` (`tools/arte/brazos_anim.py`, lee las poses clave de `viewmodel_poses.gd`: si las cambiás, regeneralo); los lee `src/player/viewmodel_clips.gd`, nombres `<familia>__<clip>`.
- Arte Blender: `tools/arte/{cripta,aldea,ruinas,naturaleza,armas,brazos}.py` + `lib/{kit,casa,nat,arma}.py`; criaturas `tools/arte/criaturas/`; personas `tools/arte/personajes/`.

## Ahorro (obligatorio: hay cupo de uso)
Leé solo lo que vas a tocar (grep + rangos). Salidas de comandos cortas (`| tail -20`). Máx. 2 vueltas visuales por asset. No reescribas lo que anda. Commits chicos con rutas explícitas. Informe final ≤10 líneas.
