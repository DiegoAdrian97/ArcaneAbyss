# 07 · IDs que el mundo debe colocar

## Reglas (mundo, mazmorra, jugador y UI)
1. `reach`: llamar `QuestService.notify(&"reach", id)` **cada vez** que el jugador entra al área (no solo al descubrirla; `poi_discovered` se emite una sola vez y dejaría misiones trabadas). Regiones: ya llega por `region_entered`.
2. `interact` del mundo: el interactuable se habilita solo si alguna misión activa tiene ese objetivo como paso actual (`QuestService.current_step(q).target == id`), llama `QuestService.notify(&"interact", id)` y queda marcado en `WorldState.opened` con su **id de instancia** (columna "instancias"). El ítem/runa lo da el dato, no el mundo.
3. `tutorial_action`: `QuestService.notify(&"tutorial_action", id)`.
4. Jefes de historia y enemigos pedidos por un paso `kill`/`boss`: deben existir (o reaparecer) mientras el paso esté activo.
5. Regiones cerradas por flag: `paso_agujas` (salida sur del Valle), `puerta_oeste` (Ciudad→Marjal), `puerta_este` (Ciudad→Cordillera), `portal_abismo` (ascensor/portal).
6. Diálogos sin NPC: emitir `EventBus.dialogue_requested(&"", id)` (tablón, notas, decisión final, pre-jefe).
7. Pre-jefe m9: con el paso `rival` activo, en `arena_ruptura`: flag `m9_rival` = `selene` → diálogo `selene_ruptura` + enemigo `archimaga_selene`; `voss` → `voss_ruptura` + `gran_inquisidor`. El NPC se ausenta mientras pelea.

## Diálogo y saludos (pantalla `dialogo`)
- Mostrar solo opciones cuyas `conditions` pasan `QuestService.check_conditions`; reevaluar al entrar a cada nodo. `next` vacío = cerrar. Aplicar `effects` al elegir; si un efecto abre otra pantalla (`open`: comercio, banco_hechizos, epilogo), no cerrarla.
- Nodo `inicio` de un NPC: su texto se reemplaza por un saludo de `NpcDefinition.greetings`. Claves `1,10,25,50,75` (nivel mínimo) → frases; clave `&"extra"` → `[{conditions, hours?:[desde,hasta], weather?:[ids], lines}]`. Candidatos: extras cuyas condiciones, hora (puede cruzar medianoche) y clima coinciden; si hay, usar uno con prob. 0,7; si no, la franja de nivel.
- Rutina: `[{hour, point, anim}]`, vale desde `hour` hasta la siguiente entrada (cíclico). NPC sin rutina: no tiene.

## Cambios persistentes (flags → qué se ve)
`m1_hecho` · `fractura_cerrada`/`ceniza_menos` (claro sin rocas flotantes, menos ceniza) · `atalaya_libre` (reja abierta) · `cripta_abierta` · `portal_abismo`/`paso_agujas`/`rescoldo_reconstruye` (andamios) · `puerta_oeste` · `puerta_este`/`marjal_en_silencio` · `aurora_quieta` · `ruptura_consumada`/`abismo_hondo` (plaza marcada, pozo más brillante) · `erudito_cree` · `verdad_revelada` · `arcanista_callado` · `final`=sellar|dominar|limitar, `cielo`, `abismo_regla` (ver `data/epilogo.json`) · `nara_rescatada` (Nara aparece en la taberna de día) · `herreria_encendida` · `descuento_bram` · `campana_suena` · `invierno_resuelto` · `luces_apagadas` · `palafitos_duerme`/`voz_libre`/`voz_guardada` · `alambique_humea` · `aludes_menos` · `cuencos_guardados`/`diario_leido`/`diario_vendido` · `grietas_selladas` (cera sobre las 3 grietas) · `muestras_archivadas` · `ascensor_reparado` (atajo: el ascensor baja a estratos ya visitados) · `receta_bram`, `receta_alambique` (desbloquean recetas).

## Tabla de IDs
| id | tipo | región / lugar | instancias y notas |
|---|---|---|---|
| `mirar` `mover` `saltar` `hablar` | tutorial_action | casa de Ysra | jugador / diálogo (`hablar` ya lo manda el diálogo) |
| `espada_mesa` | marcador | mesa de Ysra | interactuable; notifica `agarrar` |
| `agarrar` `golpear` `esquivar` `abrir_cofre` `bloquear` | tutorial_action | patio de Ysra | |
| `muneco_practica` | marcador | patio de Ysra | muñeco (golpear, bloquear) y bolsa (esquivar) |
| `cofre_ysra` | marcador | galpón de Ysra | notifica `abrir_cofre` |
| `crear_hechizo` | tutorial_action | grimorio / banco | UI al forjar y asignar |
| `banco_rescoldo` | POI/pieza | Rescoldo | banco de hechizos + banco de pruebas |
| `salida_sur` `tablon` | POI | Valle / Ciudad | paso sur; tablón de contratos (`tablon_contratos`) |
| `primera_fractura` | reach | Valle (−95,−35) | 3+ `acechador` mientras `cazar` |
| `fractura_primera_toque` | interact | primera_fractura | |
| `atalaya_rota` | reach | Valle (135,−25) | 1 `guardian` mientras `guardian` |
| `runa_hielo_atalaya` | interact | cima de la atalaya | |
| `cripta_fractura` | reach | Valle (10,−200) | entrada de la cripta |
| `cripta_cofre_bifurcacion` `cripta_sala_elite` | interact | cripta | el segundo se notifica al limpiar la sala élite |
| `ciudad` `marjal` `cordillera` | reach (región) | | automático |
| `puerta_norte` `puerta_oeste` `puerta_este` | marcador | Ciudad / Valle | |
| `plaza_pozo` `ascensor_pozo` `arena_ruptura` `nucleo_hechizo` | POI | plaza; estrato 5 | `nucleo_hechizo`: con m13 activa abre diálogo `decision_final` |
| `presentacion_orden` `charla_*` `entrega_mineral` | interact | (diálogo) | los notifican los diálogos: el mundo no hace nada |
| `piedra_eco` (marcador `piedra_eco_1`) | interact ×3 | Marjal (−150,40)(60,−20)(150,−120) | `piedra_eco_1..3` |
| `arbol_madre` | POI arena | Marjal (0,−130) | `madre_ecos` |
| `cristal_afinar` (marcador `cristal_1`) | interact ×3 | Cordillera, 3 cristales | `cristal_1..3` |
| `corona_prismatica` | POI arena | Cordillera (0,−200) | `coloso_prismatico` |
| `umbral_estrato_1` `umbral_estrato_2` `umbral_estrato_3` `umbral_estrato_4` `umbral_estrato_5` | reach | Umbral de cada estrato | notificar al entrar |
| `inscripcion_forja` | interact | Forja Dormida | mostrar además diálogo `nota_18` |
| `eco_arcanista` | NPC | Umbral estrato 4 | |
| `eco_aprendiz` `eco_escriba` | NPC | estratos 1–3 | opcionales |
| `arena_arcanista` | arena | estrato 5 | `primer_arcanista` |
| `campamento_nara` `campamento_nara_fuego` | reach / spot | Valle (−150,−130) | 2 `acechador` mientras `defender` |
| `mina_vieja` | reach | Valle (95,85) | 3 `esbirro_oseo` |
| `herramientas_mina` | interact | fondo de la mina | |
| `santuario_mudo` / `santuario_mudo_runa` | reach / interact | Valle (170,−150) | |
| `cueva_luces` | reach | Valle (−180,60) | |
| `luz_cueva` | interact ×3 | cueva | `luz_cueva_1..3` |
| `runa_gravedad_cueva` | interact | cueva | |
| `palafitos` | POI | Marjal (120,150) | |
| `voz_ahogada` | interact ×3 | pasarelas y agua | `voz_ahogada_1..3` |
| `osario_flotante` / `serpentin_osario` | reach / interact | Marjal (190,20) | |
| `alambique_marjal` / `reparar_alambique` | POI / interact | Marjal (−60,120) | 2 `espectro_pantano` |
| `refugio_escarcha` | POI | Cordillera (−40,170) | |
| `cristal_cantor` | interact ×3 | junto al refugio y lago | `cristal_cantor_1..3` |
| `expedicion_perdida` / `diario_nieve` | reach / interact | Cordillera (170,120) | 3 `acechador_hielo` |
| `grieta_ciudad` (marcador `grieta_1`) | interact ×3 | afueras de la Ciudad | `grieta_ciudad_1..3` |
| `muestra_grieta` | interact ×3 | las mismas 3 grietas | `muestra_grieta_1..3` |
| `almacen_quemado` | marcador | granja quemada (afueras) | 1 `guardian` |
| `engranaje_almacen` / `montar_engranaje` | interact | granja quemada / ascensor | |
| `runa_electricidad_torre` | secreto | veleta de la Atalaya, clima `tormenta` | el mundo llama `GameSession.unlock_rune(&"electricidad")` |
| `ermita_glifos` | secreto | Ermita Hundida (185,110) | orden cuervo, ojo, agua → `unlock_rune(&"arcano")` y `unlock_rune(&"escudo")` |
| `fisura_valle` | interact ×3 | Valle (−77,10) (52,−118) (150,38) | `v1_costuras`: 3 enemigos en cada una |
| `guarida_colmillo` / `guarida_botin` | reach / interact | Valle (−171,−88) | `v3_colmillo`: `acechador_colmillo` y 3 crías |
| `claro_rayo` / `mastil_rayo` / `tormenta_centro` | reach / interact ×3 / oleadas | Valle (151,−93) | `v4_tormenta`: 2 oleadas |
| `caravana_tobias` / `carga_caravana` | reach / interact ×3 | Valle (72,11) | `v5_caravana`: 3 `hechicero`, 2 `esbirro_oseo` |
| `camposanto` / `tumba_abierta` / `lapida_sin_nombre` | reach / interact ×4 / interact | Valle (63,170) | `v6_camposanto`: 4 `espectro` |
| `ermita_hundida` / `inscripcion_ermita` / `altar_ermita` | reach / interact ×3 / interact | Valle (185,110) | `v8_letra` |
| `badajo_mudo` | interact | Santuario Mudo | `v10_campanero`: `espectro_campanero` |
| `faro_rescoldo` / `asedio_rescoldo` | interact ×3 / oleadas | alrededores y puerta norte de Rescoldo | `v11_noche`: 4 oleadas |
| `corazon_fractura` | interact | Primera Fractura | `v12_primero`: `guardian_primero` |
| `control_norte` / `salvoconductos` | reach / interact | Ciudad (−16,−184) | `a1_papeles`: 5 desertores |
| `barril_dorotea` | interact ×3 | Ciudad: granja, camino del este, sur | `a2_barriles` |
| `los_callados` / `vela_callados` | reach / interact ×4 | Ciudad (104,158) | `a5_callados`: `invocador_viuda` |
| `cantera_agujas` / `polvora_cantera` / `detonar_cantera` | reach / interact ×3 / interact | Ciudad (112,−172) | `a6_cantera`; flag `cantera_abierta` saca el derrumbe |
| `observatorio` / `lente_observatorio` / `telescopio_mayor` | reach / interact ×3 / oleadas | Ciudad (−196,−122) | `a7_observatorio` |
| `fortin_desertores` / `lista_desertores` / `estandarte_ferro` | reach / interact / interact | Ciudad (184,−76) | `a8_lista`, `a12_ferro`: jefe `capitan_ferro`; flag `fortin_libre` |
| `parador_este` / `frasco_contrabando` | reach / interact ×3 | Ciudad (150,30) y callejones | `a9_frascos` |
| `aguja_caida` / `corazon_aguja` | reach / oleadas | Ciudad (−6,172) | `a11_caida` |
| `ascensor_portal` | portal de expedición | pozo de la plaza | se abre con `ascensor_reparado` (`s12`); `a13_bajada` |
| `ines` `dorotea` `modesta` `fermin` `brigida` | NPC | Ciudad | dan misiones; `modesta` vende los conjuntos del día |
| `guardia_puerta_oeste` `guardia_puerta_este` `novicio` `aprendiza` `operaria` `pregonero` `vecina_agujas` `vecino_agujas` `panadera` `librero` `aguatera` `peregrino` `herrero_agujas` `cartera` `estudiante` `carretero` | NPC | Ciudad | solo saludan |
| `puerta_norte_guardia` `puerta_oeste_guardia` `puerta_este_guardia` `mercado_telas` `taberna_agujas_barra` `cantera_capataz` `callados_casilla` `plaza_norte` `ronda_ne` `avenida_oeste` `avenida_este` `puesto_pan` `puesto_libros` `fuente_mercado` `calle_orden` `calle_liga` `ronda_este` `plaza_sur` `avenida_norte_b` | spot de rutina | Ciudad | |
| `huella_zaino` / `claro_zaino` / `zaino_suelto` | interact ×3 / zona / interact | Valle (−45,45) | `e1_zaino`: 3 acechadores; flag `montura_caballo` |
| `corral_jacinta` | interact | establo de Rescoldo | `e2_aniceto`; flag `montura_buey` |
| `huella_noche` / `claro_jaula` / `jaula_noche` | interact ×3 / zona / interact | Valle (77,−42) | `e3_noche`: 3 hechiceros; flag `montura_pantera` |
| `pluma_grifo` / `nido_alto` / `nido_grifo` / `heraldo_nido` | interact ×3 / zona / oleadas / interact | Ciudad (208,150) | `e4_heraldo`; flag `montura_grifo` |
| `jacinta` | NPC | establo de Rescoldo (`establo_jacinta`) | da `e1`, `e2` y abre la pantalla de monturas |
| `paso_norte` | zona | Ciudad (0,−228), salida del desfiladero | marca de `m6_agujas`: se llega a pie desde `salida_sur` |
| `banco_rescoldo` | banco de hechizos | Rescoldo | marca de `v9_mano` |
| `ysra` `bram` `lio` `tobias` `nara` `guardia` `aldeano` `aldeana` | NPC | Valle | |
| `aurelio` `selene` `vera` `erudito` `voss` `olmo` `perpetua` `sabas` | NPC | Ciudad | |
| `ona` `ciro` `mara` `beno` `rufina` | NPC | Palafitos | |
| `tadeo` | NPC | refugio_escarcha | |
| `casa_ysra_cocina` `casa_ysra_cama` `rescoldo_plaza` `rescoldo_herreria` `rescoldo_herreria_catre` `rescoldo_puestos` `rescoldo_torre` `rescoldo_huerta` `rescoldo_pozo` `casa_ramon` `capilla_banco` `taberna_barra` `taberna_mesa` `salida_sur` | spot de rutina | Rescoldo | |
| `plaza_pozo_borde` `sede_orden_altar` `sede_orden_estudio` `sede_orden_patio` `sede_circulo_mesa` `sede_liga_banco` `biblioteca_mesa` `biblioteca_estante` `mercado_armas` `mercado_botica` `mercado_botica_fondo` `mercado_joyas` `taberna_ciudad` `ascensor_pozo` | spot de rutina | Ciudad | |
| `palafitos_muelle` `palafitos_cocina` `palafitos_hamaca` `palafitos_barca` `palafitos_secadero` `alambique_marjal` | spot de rutina | Marjal | |
| `refugio_escarcha_hogar` `refugio_escarcha_puerta` `refugio_escarcha_catre` | spot de rutina | Cordillera | |
| `nota_01` … `nota_20` | diálogo (nota) | ver abajo | interactuable → diálogo del mismo id; flag `leida_<id>` |
| `pista_santuario` `pista_ermita` `pista_torre` `pista_tronco` `pista_reja` `pista_cuervos` `pista_pared` `pista_abismo` | diálogo (pista) | ver abajo | ídem |

### Dónde va cada nota
`nota_01` huerta de Rescoldo · `nota_02` pozo · `nota_03` Mina Vieja · `nota_04` Primera Fractura · `nota_05` campamento de Nara · `nota_06` Atalaya Rota · `nota_07` muralla de la Ciudad · `nota_08` biblioteca · `nota_09` sede de la Liga · `nota_10` mercado · `nota_11` muelle de Palafitos · `nota_12` Capilla Hundida · `nota_13` Alambique · `nota_14` Refugio de Escarcha · `nota_15` campamento de la expedición · `nota_16` cristales a afinar · `nota_17` Galerías de Hueso · `nota_18` Forja Dormida · `nota_19` Ciudad Invertida · `nota_20` El Vacío.
Pistas: `pista_santuario` campana · `pista_ermita` Ermita Hundida · `pista_torre` Atalaya · `pista_tronco` orilla del Pardo (atajo del tronco) · `pista_reja` Atalaya · `pista_cuervos` cofre oculto (tres cuervos) · `pista_pared` cripta (pared ilusoria) · `pista_abismo` El Vacío.

## Enemigos usados por pasos
`acechador` `guardian` `esbirro_oseo` `custodio` `madre_ecos` `coloso_prismatico` `archimaga_selene` `gran_inquisidor` `primer_arcanista` `espectro` `acechador_colmillo` `espectro_campanero` `guardian_primero` `invocador_viuda` `capitan_ferro` `guardia_orden` `adepto_circulo` `espectro_vacio` `espectro_pantano` `acechador_hielo` `guardian_hielo` `hechicero` `invocador` (y "élite" para `contrato_elite`).
