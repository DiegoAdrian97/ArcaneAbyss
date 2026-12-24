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
- UI: kit en `src/ui/ui_kit.gd` + `ui2.gd`; hechas: menu carga hud inventario personaje grimorio banco_hechizos dialogo opciones pausa muerte ayuda. Texto largo: `wrap_label` (no `wrap`, choca con la función global).
- Arte Blender: `tools/arte/{cripta,aldea,ruinas,naturaleza,armas,brazos}.py` + `lib/{kit,casa,nat,arma}.py`; criaturas `tools/arte/criaturas/`; personas `tools/arte/personajes/`.

## Ahorro (obligatorio: hay cupo de uso)
Leé solo lo que vas a tocar (grep + rangos). Salidas de comandos cortas (`| tail -20`). Máx. 2 vueltas visuales por asset. No reescribas lo que anda. Commits chicos con rutas explícitas. Informe final ≤10 líneas.
