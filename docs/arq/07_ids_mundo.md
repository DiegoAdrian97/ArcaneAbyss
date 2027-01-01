# 07 · IDs que el mundo debe colocar

## Reglas (mundo, mazmorra, jugador y UI)
1. `reach`: llamar `QuestService.notify(&"reach", id)` **cada vez** que el jugador entra al área (no solo al descubrirla; `poi_discovered` se emite una sola vez y dejaría misiones trabadas). Regiones: ya llega por `region_entered`.
2. `interact` del mundo: el interactuable se habilita solo si alguna misión activa tiene ese objetivo como paso actual (`QuestService.current_step(q).target == id`), llama `QuestService.notify(&"interact", id)` y queda marcado en `WorldState.opened` con su **id de instancia** (columna "instancias"). El ítem/runa lo da el dato, no el mundo.
3. `tutorial_action`: `QuestService.notify(&"tutorial_action", id)`.
4. Jefes de historia y enemigos pedidos por un paso `kill`/`boss`: deben existir (o reaparecer) mientras el paso esté activo.
5. Regiones cerradas por flag: `paso_agujas` (salida sur del Valle), `puerta_oeste` (Ciudad→Marjal), `puerta_este` (Ciudad→Cordillera), `portal_abismo` (ascensor/portal).
6. Diálogos sin NPC: emitir `EventBus.dialogue_requested(&"", id)` (tablón, notas, decisión final, pre-jefe).
7. Pre-jefe m9: con el paso `rival` activo, en `arena_campeones`: flag `m9_rival` = `selene` → diálogo `selene_ruptura` + enemigo `archimaga_selene`; `voss` → `voss_ruptura` + `gran_inquisidor`. El NPC se ausenta mientras pelea.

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
| `agarrar` `golpear_muneco` `esquivar` `abrir_cofre` `bloquear` | tutorial_action | patio de Ysra | El paso `golpear` cuenta solo los impactos directos en el muñeco de práctica. |
| `muneco_practica` | marcador | patio de Ysra | muñeco (golpear, bloquear) y bolsa (esquivar) |
| `cofre_ysra` | marcador | galpón de Ysra | notifica `abrir_cofre` |
| `crear_hechizo` | tutorial_action | grimorio / banco | UI al forjar y asignar |
| `elemento` / `frascos_ysra` | tutorial_action ×6 / interactuable | patio de Ysra | `m2_fractura`: `ElementTable` presta cada elemento contra el muñeco y la pantalla `elementos` lo explica; flags `probado_<elemento>` |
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
| `plaza_pozo` `ascensor_pozo` `arena_campeones` `nucleo_hechizo` | POI | plaza; estrato 5 | `nucleo_hechizo`: con m13 activa abre diálogo `decision_final` |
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
| `elegir_rama` | interact | Grimorio, pestaña Especialización | `elegir_rama`: se cumple al elegir rama (nivel 20) |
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
| `clemencia` `timoteo` `azucena` `zulma` `rogelia` `nemesio` `ambrosio` | NPC | Ciudad | tenderos de los barrios |
| `puerta_norte_guardia` `puerta_oeste_guardia` `puerta_este_guardia` `mercado_telas` `taberna_agujas_barra` `cantera_capataz` `callados_casilla` `plaza_norte` `ronda_ne` `avenida_oeste` `avenida_este` `puesto_pan` `puesto_libros` `fuente_mercado` `calle_orden` `calle_liga` `ronda_este` `plaza_sur` `avenida_norte_b` | spot de rutina | Ciudad | |
| `huella_zaino` / `claro_zaino` / `zaino_suelto` | interact ×3 / zona / interact | Valle (−45,45) | `e1_zaino`: 3 acechadores; flag `montura_caballo` |
| `pluma_grifo` / `nido_alto` / `nido_grifo` / `heraldo_nido` | interact ×3 / zona / oleadas / interact | Valle (−334,−232), Altos del Pardo | `e4_heraldo`, última de El Abismo (la da `evaristo`, arranca sola con `v12_primero`); flags `montura_grifo` y `paso_agujas` |
| `jacinta` | NPC | establo de Rescoldo (`establo_jacinta`) | da `e1` (desde nivel 6) y abre la pantalla de monturas |
| `paso_norte` | zona | Ciudad (0,−516), salida del desfiladero | marca de `m6_agujas`: se llega a pie desde `salida_sur` |
| `salto_pardo` / `hueco_salto` | reach / interact | Valle (−252,−150), detrás de la cascada | `v20_salto`: 3 `espectro` |
| `trigal` / `girasol_torcido` / `espantapajaros_trigal` | reach / interact ×3 / interact | Valle (276,−62) | `v21_girasoles`: `esbirro_oseo`, `hechicero` |
| `costillar` / `diente_coloso` | reach / interact ×3 | Valle (−262,246) | `v22_costillar`: 1 `guardian_musgo` de élite |
| `campo_batalla` / `bandera_batalla` / `dos_banderas` | reach / interact ×2 / oleadas | Valle (262,142) | `v23_batalla` |
| `hongal` / `hongo_cantor` / `caja_musica` | reach / interact ×3 / interact | Valle (−262,−262) | `v24_musica`: `espectro`, `invocador` |
| `vista_valle` (marcador `altos_pardo`) | interact ×5 | Valle: `vista_altos`, `vista_cuervos`, `vista_templo`, `vista_sur`, `vista_delta` | `v25_miradores` |
| `torre_cuervos` `templo_frio` `embarcadero_pardo` `carboneros` `mirador_sur` `cascada_alta` `arboleda` `acueducto` `claro_reinas` `hoguera_caminantes` | zona | Valle | lugares sin misión propia |
| `cataratas` / `botella_rio` / `hueco_catarata` | reach / interact ×3 / interact | Ciudad (−136,−446) y río abajo | `a20_catarata`: `espectro`, `invocador` |
| `villa_alba` | zona | Ciudad (−430,−230) | |
| `guarida_canada` / `barril_alba` | reach / interact ×3 | Ciudad (206,−446) | `a21_cosecha`: `bandolero`, `bandolera`, `bruto_camino` |
| `faro_sin_mar` / `espejo_faro` / `lampara_faro` | reach / interact ×3 / oleadas | Ciudad (446,−424) | `a22_faro` |
| `invernadero` / `semilla_flora` / `bulbo_flora` | reach / interact ×4 / interact | Ciudad (420,152) | `a23_invernadero`: 2 `guardian_musgo` |
| `arena_campeones` / `campana_arena` | reach / oleadas | Ciudad (−20,436) | `a24_arena`: 4 oleadas |
| `circo` / `cartel_circo` / `funcion_circo` | reach / interact ×3 / oleadas | Ciudad (−334,404) | `a25_circo`: 3 oleadas |
| `vista_faro` `vista_lago` `vista_este` | catalejo (`vista_agujas`) | Ciudad | `a26_catalejos` (la da `ulises`) |
| `termas_este` `bosque_cristal` `cementerio_barcos` `agujas_hundidas` `paseo_reyes` `posta_oeste` `lago_espejo` `arcadas_viejas` `mirador_este` `arbol_lamparas` `banos_viejos` `picota` | zona | Ciudad | lugares sin misión propia |
| `delfina` `hilario` `amparo` `evaristo` `sargento_montiel` | NPC | Valle | dan `v20`…`v25` |
| `nelida` `remedios` `eliseo` `flora` `gualberto` | NPC | Ciudad, afueras | dan `a20`…`a25` |
| `ramona` `aldo` `celeste` `gregorio` `benita` `ulises` `malva` `consuelo` | NPC | Ciudad, Calle de las Vidrieras | atienden cada uno su local |
| `tienda_joyeria` `tienda_arqueria` `tienda_varitas` `tienda_antiguedades` `tienda_panaderia` `tienda_libreria` `tienda_herboristeria` `tienda_posada` | spot de rutina | Ciudad, detrás de cada mostrador | |
| `salto_lavadero` `trigal_era` `trigal_mesa` `costillar_campo` `batalla_loma` `hoguera_mapas` `catarata_muelle` `villa_prensa` `villa_mesa` `faro_puerta` `invernadero_puerta` `arena_taquilla` | spot de rutina | Valle y afueras de la Ciudad | |
| `nota_v1` … `nota_v8` `nota_a1` … `nota_a8` | diálogo (nota) | lugares nuevos | se siembran con `historia.gd -- confines` |
| `ysra` `bram` `lio` `tobias` `nara` `guardia` `aldeano` `aldeana` | NPC | Valle | |
| `instructor_guerrero` `instructor_asesino` `instructor_ninja` `instructor_arcano` `instructor_mentalista` `instructor_druida` | NPC | claro al oeste de la casa de Ysra | prueba de clase (`ClassTrial` los crea según la clase) |
| `casa_ysra_patio` | punto | patio de la casa de Ysra | destino del paso "Salí al patio" de m1 |
| `aurelio` `selene` `vera` `erudito` `voss` `olmo` `perpetua` `sabas` | NPC | Ciudad | |
| `casilda` `baltasar` `medina` `anselmo` `leandro` `prudencio` `eulalia` `isaura` `narciso` `herminia` | NPC | Ciudad, Calle de los Oficios | atienden cada uno su local |
| `tienda_despensa` `tienda_armas` `tienda_corazas` `tienda_mejoras` `tienda_cueros` `tienda_banco` `tienda_tunicas` `tienda_encantos` `tienda_barberia` `tienda_establo` | spot de rutina | Ciudad, detrás de cada mostrador | |
| `tienda_veleria` `tienda_juguetes` `tienda_flores` `tienda_alfareria` `tienda_bodega` `tienda_pescaderia` `tienda_carniceria` | spot de rutina | Ciudad, detrás de cada mostrador (barrios) | |
| `ona` `ciro` `mara` `beno` `rufina` | NPC | Palafitos | |
| `tadeo` | NPC | refugio_escarcha | |
| `casa_ysra_cocina` `casa_ysra_cama` `rescoldo_plaza` `rescoldo_herreria` `rescoldo_herreria_catre` `rescoldo_puestos` `rescoldo_torre` `rescoldo_tranquera` `rescoldo_huerta` `rescoldo_pozo` `casa_ramon` `capilla_banco` `taberna_barra` `taberna_mesa` `salida_sur` | spot de rutina | Rescoldo | |
| `plaza_pozo_borde` `sede_orden_altar` `sede_orden_estudio` `sede_orden_patio` `sede_circulo_mesa` `sede_liga_banco` `biblioteca_mesa` `biblioteca_estante` `mercado_armas` `mercado_botica` `mercado_botica_fondo` `mercado_joyas` `taberna_ciudad` `ascensor_pozo` | spot de rutina | Ciudad | |
| `palafitos_muelle` `palafitos_cocina` `palafitos_hamaca` `palafitos_barca` `palafitos_secadero` `alambique_marjal` | spot de rutina | Marjal | |
| `refugio_escarcha_hogar` `refugio_escarcha_puerta` `refugio_escarcha_catre` | spot de rutina | Cordillera | |
| `nota_01` … `nota_20` | diálogo (nota) | ver abajo | interactuable → diálogo del mismo id; flag `leida_<id>` |
| `pista_santuario` `pista_ermita` `pista_torre` `pista_tronco` `pista_reja` `pista_cuervos` `pista_pared` `pista_abismo` | diálogo (pista) | ver abajo | ídem |

### Dónde va cada nota
`nota_01` huerta de Rescoldo · `nota_02` pozo · `nota_03` Mina Vieja · `nota_04` Primera Fractura · `nota_05` campamento de Nara · `nota_06` Atalaya Rota · `nota_07` muralla de la Ciudad · `nota_08` biblioteca · `nota_09` sede de la Liga · `nota_10` mercado · `nota_11` muelle de Palafitos · `nota_12` Capilla Hundida · `nota_13` Alambique · `nota_14` Refugio de Escarcha · `nota_15` campamento de la expedición · `nota_16` cristales a afinar · `nota_17` Galerías de Hueso · `nota_18` Forja Dormida · `nota_19` Ciudad Invertida · `nota_20` El Vacío.
Pistas: `pista_santuario` campana · `pista_ermita` Ermita Hundida · `pista_torre` Atalaya · `pista_tronco` orilla del Pardo (atajo del tronco) · `pista_reja` Atalaya · `pista_cuervos` cofre oculto (tres cuervos) · `pista_pared` cripta (pared ilusoria) · `pista_abismo` El Vacío.

## Aldea de los Barqueros (Pantano, mundo abierto)
Lugares puestos a mano en `Mundo.FIJOS`, sector x −2048…−1792, z 256…512.

| id | tipo | región / lugar | instancias y notas |
|---|---|---|---|
| `muelle_barqueros` | zona | aldea (−1944,430) | |
| `jaulas_barqueros` / `jaula_anima` / `cuaderno_jaulero` | reach / interact ×3 / interact | (−2022,356) | `p1_animas`, `p2_cuaderno`; `jaula_anima_1..3`; 3 `jaulero` |
| `campanario_ahogado` | zona | (−1850,295) | `p2_cuaderno`: `campanero_ahogado` |
| `claro_polillas` | zona | (−1832,372) | `p2_cuaderno`: `polilla_mortaja` |
| `charco_sanguijuelas` / `red_hundida` | zona / interact ×3 | (−2022,436) | `ps1_redes`: `sanguijuela_reina`; `red_hundida_1..3` |
| `orilla_garzas` | zona | (−1852,448) | `ps2_garzas`: `garza_hueso` |
| `anacleta` `lucio` `benigno` `candelaria` `severino` | NPC | aldea (−1944,385) | dan `p1`, `ps1`, `ps2`, `p2`, `p3` |
| `barqueros_fogata` `barqueros_mesa` `barqueros_redes` `barqueros_muelle` `barqueros_jaulas` `barqueros_puesto` `barqueros_lena` `barqueros_orilla` | spot de rutina | aldea | |

## El Turbal Hondo (Pantano, mundo abierto)
Lugares puestos a mano en `Mundo.FIJOS`, sector x −2048…−1792, z 1792…2048. Lo de `mundo.json` que se les pisa (las Ánimas del sector) se saca al cargar. Criaturas nuevas con cuerpo armado en código (`src/enemies/turbal/cuerpo_turbal.gd`) y golpe `turbal` (`turbal_attacks.gd`).

| id | tipo | región / lugar | instancias y notas |
|---|---|---|---|
| `aldea_turberos` | lugar | aldea (−1884,1836) | casas de turba, horno de cera, secaderos; fauna propia |
| `cortaderos_turba` / `bancal_marcado` | zona / interact ×3 | (−1990,1878) | `tb1_momios`: 2 `cavaturba`, 4 `momio_turba`; `bancal_marcado_1..3` |
| `relicario_turba` / `momio_dormido` | zona / interact ×3 | (−1955,2024) | `tb2_relicario`: `libelula_cirio`, `momio_turba`; `momio_dormido_1..3` |
| `nido_cirios` / `cirio_robado` | zona / interact ×3 | (−1840,1948) | `tbs1_cirios`: 5 `libelula_cirio`; `cirio_robado_1..3` |
| `pozo_vejigas` / `tapon_pozo` | zona / interact | (−2020,1958) | `tbs2_vejigas`: 3 `sapo_vejiga` |
| `zanja_anguilas` / `tablilla_zanja` | zona / interact | (−1915,1930) | `tb3_silabas`: 3 `anguila_lodo` |
| `juncal_tejedores` / `tablilla_juncal` | zona / interact | (−1885,1988) | `tb3_silabas`: 3 `tejedor_juncos`; flag `turbal_callado` |
| `rosaura` `odilon` `clotilde` `eleuterio` `baudilio` | NPC | aldea | dan `tb1`, `tb2`, `tbs1`, `tbs2`, `tb3` |
| `turberos_fogata` `turberos_mesa` `turberos_horno` `turberos_banco` `turberos_secadero` `turberos_pilas` `turberos_tabla` `turberos_borde` | spot de rutina | aldea | |

## La Vidriera del Espejismo (Desierto de Cristal, mundo abierto)
Lugares puestos a mano en `Mundo.FIJOS`, sector x 1792…2048, z 1792…2048. Lo de `mundo.json` que se les pisa (oasis, aguja, torre y tumbas del sector) se saca al cargar. Criaturas nuevas con cuerpo armado en código (`src/enemies/vidriera/cuerpo_vidriera.gd`) y golpe `vidriera` (`vidriera_attacks.gd`).

| id | tipo | región / lugar | instancias y notas |
|---|---|---|---|
| `aldea_vidrieros` | lugar | aldea (1905,1930) | casas de adobe, horno de vidrio, crisol con espejos; fauna propia |
| `horno_sol` / `espejo_torcido` | zona / interact ×3 | (1985,1812) | `vd1_espejos`: 3 `cernicalo_espejo`; `espejo_torcido_1..3` |
| `osario_cantor` / `costal_cantor` | zona / interact ×3 | (2010,2012) | `vd2_arena`: 3 `vitralero`, 2 `diapason_eco`; `costal_cantor_1..3` |
| `aguja_cantora` / `nota_aguja` | zona / interact ×3 | (1832,1810) | `vd3_cantora`: 2 `basilisco_cuarzo`; `nota_aguja_1..3`; flag `vidriera_callada` |
| `taller_hundido` / `cana_maestro` | zona / interact | (1955,2008) | `vds1_cana`: 3 `soplador_hueco` |
| `caravana_enterrada` / `anfora_sellada` | zona / interact ×3 | (1830,1905) | `vds2_anforas`: 3 `cangrejo_anfora`, 2 `alacran_sal`, 2 `culebra_duna`; `anfora_sellada_1..3` |
| `celestina` `abundio` `eusebia` `filomena` `saturnino` | NPC | aldea | dan `vd1`, `vd2`, `vd3`, `vds1`, `vds2` |
| `vidrieros_pozo` `vidrieros_puesto` `vidrieros_mesa` `vidrieros_horno` `vidrieros_espejos` `vidrieros_banco` `vidrieros_sombra` `vidrieros_fogon` `vidrieros_tabla` | spot de rutina | aldea | |

## La Costra Negra (Tierras Calcinadas, mundo abierto)
Lugares puestos a mano en `Mundo.FIJOS`, sector x 2560…2816, z −1536…−1280. La torre de `mundo.json` que se pisa con el patio se saca al cargar. Veinte criaturas con cuerpo armado en código (`src/enemies/calcinada/cuerpo_calcinada.gd`, sobre el de la Vidriera) y golpe `calcinada` (`calcinada_attacks.gd`), un `fx` por especie.

| id | tipo | región / lugar | instancias y notas |
|---|---|---|---|
| `aldea_fundidores` | lugar | aldea (2600,−1372) | casas de basalto, boca de colada con canales y moldes; fauna propia |
| `patio_moldes` / `molde_cerrado` | zona / interact ×3 | (2679,−1465) | `cn1_moldes`: 2 `moldero`, 2 `crisolero`; `molde_cerrado_1..3` |
| `fuelles_muertos` / `valvula_fuelle` | zona / interact ×3 | (2626,−1436) | `cn2_fuelles`: 3 `fuelle_vivo`, 2 `esmeril_loco`; además `cigarra_fragua`; `valvula_fuelle_1..3` |
| `boca_durmiente` / `vena_honda` | zona / interact | (2784,−1452) | `cn3_yunque`: 2 `topo_basalto`; además `imantado` |
| `yunque_mayor` / `golpe_yunque` | zona / interact ×3 | (2676,−1318) | `cn3_yunque`: 2 `yunquero`; además `tenazon`; `golpe_yunque_1..3`; flag `costra_callada` |
| `escorial` / `huevo_costra` | zona / interact ×3 | (2776,−1398) | `cns1_huevos`: 2 `ciempies_eslabon`; además `tortuga_costra`, `pulga_ascua`; `huevo_costra_1..3` |
| `chimeneas_hollin` / `velo_quemado` | zona / interact | (2636,−1336) | `cns2_velo`: 2 `novia_hollin`; además `arana_clavera` |
| `colada_vieja` | zona | (2696,−1395) | `vagoneta_hambrienta`, `salamandra_mecha`, `medusa_escoria` |
| `cenizal_hondo` | zona | (2736,−1440) | `carbonizado`, `buitre_ceniza`, `zorro_tizne` |
| `leocadia` `hermogenes` `casimiro` `ignacia` `petrona` | NPC | aldea | dan `cn1`, `cn2`, `cn3`, `cns1`, `cns2` |
| `fundidores_boca` `fundidores_yunque` `fundidores_moldes` `fundidores_fuelle` `fundidores_mesa` `fundidores_hierbas` `fundidores_puesto` `fundidores_pozo` `fundidores_fogon` | spot de rutina | aldea | |

## Villa Callada (Cumbres Eternas, mundo abierto)
Lugares puestos a mano en `Mundo.FIJOS`, sector x 256…512, z −1792…−1536. Veinte criaturas con cuerpo armado en código (`src/enemies/alud/cuerpo_alud.gd`, sobre el de la Costra Negra) y golpes `alud` (`alud_attacks.gd`), dos `fx` por especie. Las lanas teñidas de los edificios salen de los mismos materiales.

| id | tipo | región / lugar | instancias y notas |
|---|---|---|---|
| `aldea_callados` | lugar | aldea (334,−1606) | casas de tronco con puerta de manta, mástil de hablar con banderines; fauna propia |
| `villa_enterrada` / `umbral_alud` | zona / interact ×3 | (344,−1666) | `cu1_umbrales`: 2 `abrigo_vacio`; además `estufa_fria`, `ventisquero_manos`; `umbral_alud_1..3` |
| `campanario_callado` / `libro_campanero` | zona / interact | (436,−1570) | `cu2_libro`: 1 `campana_muda`; además `cucu_helado` |
| `campanario_callado` / `nudo_bufanda` `toque_callado` | interact ×3 y ×1 | (436,−1570) | `cu3_toque`; `nudo_bufanda_1..3`; flag `campana_suelta` |
| `lengua_alud` | zona | (348,−1722) | `cu3_toque`: 2 `gusano_nieve`; además `trineo_astado`, `esquiador_hondo` |
| `la_cordada` / `clavo_cordada` | zona / interact ×3 | (495,−1701) | `cus1_clavos`: 2 `soga_perdida`; además `cabra_cornisa`; `clavo_cordada_1..3` |
| `corral_lana` / `vellon_yak` | zona / interact ×3 | (440,−1634) | `cus2_vellon`: 2 `yak_cencerro`; además `ovillo_agujas`; `vellon_yak_1..3` |
| `plaza_munecos` | zona | (288,−1650) | `muneco_alud`, `liebre_sorda` |
| `dientes_hielo` | zona | (408,−1716) | `erizo_carambano`, `copo_errante`, `buho_nival` |
| `aliento_alud` | zona | (300,−1764) | `oso_techo`, `marmota_vigia`, `farol_errante` |
| `olegario` `eudosia` `nicanor` `etelvina` `crisanta` | NPC | aldea | dan `cu1`, `cu2` y `cu3`, `cus1`, `cus2`; Crisanta cuenta lo del túnel |
| `callados_mastil` `callados_mesa` `callados_fogon` `callados_casa` `callados_campanita` `callados_estufa` `callados_sogas` `callados_telar` `callados_pozo` `callados_tunel` | spot de rutina | aldea | |

## Cadenas de especialización
36 misiones `r_<rama>_1..3` (niveles 20, 26, 32), de la especialización activa. Las da y las cierra el instructor de la clase; el cierre es un `interact` `charla_r_<rama>_<n>` que notifica su diálogo. Fuente: `tools/datos/historia/ramas/ramas.txt` (`historia.gd -- ramas`). La 3.ª da el flag `maestria_<rama>` (+50 % al premio de `FLOW`).
Ramas (`<rama>`): `berserker` `centinela` `destripador` `alquimista_oscuro` `sombra` `maestro_de_ilusiones` `piromante` `criomante` `dominador` `gravitatorio` `curacion_y_soporte` `tanque`.
Zonas que usan como `reach` o marcador: `torre_cuervos` `templo_frio` `carboneros` `acueducto` `hongal` `costillar` `campo_batalla`.

## Enemigos usados por pasos
`acechador` `guardian` `esbirro_oseo` `custodio` `madre_ecos` `coloso_prismatico` `archimaga_selene` `gran_inquisidor` `primer_arcanista` `espectro` `acechador_colmillo` `espectro_campanero` `guardian_primero` `invocador_viuda` `capitan_ferro` `guardia_orden` `adepto_circulo` `espectro_vacio` `espectro_pantano` `acechador_hielo` `guardian_hielo` `hechicero` `invocador` (y "élite" para `contrato_elite`). Cadenas de especialización: además `bandolero` `bruto_camino` `toro_ceniza` `fiera_monte` `guardian_musgo`.

## La Posta del Eco (Valle)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `posta_eco` | zona | (−3000,−1870) | Posada, establo y talleres; mesa común `eco_mesa1`, `eco_mesa2`, `eco_mesa3` |
| `alda` | NPC | posta | `eco_alda1`, `eco_alda2`, `eco_alda3`, `eco_sacos`, `charla_alda_eco` |
| `beltran` | NPC | posta | `eco_beltran1`, `eco_beltran2`, `eco_beltran3`, `eco_prensa` (decisión `fundir`/`guardar`), `charla_beltran_eco` |
| `nereida` | NPC | posta | `eco_nereida1`, `eco_nereida2`, `eco_nereida3`, `eco_padron`, `charla_nereida_eco`; lee la matriz en `eco_prensa` por `charla_signos_eco` |
| `cosme` | NPC | posta | `eco_cosme1`, `eco_cosme2`, `eco_cosme3`, `eco_cera`, `charla_cosme_eco` |
| `bruna` | NPC | posta | `eco_bruna1`, `eco_bruna2`, `eco_bruna3`, `eco_relevo`, `charla_bruna_eco` |
| `carro_eco` / `carta_barro_eco` / `saca_eco` | zona / interact ×3 (`carta_barro_1` a `3`) / interact | (−2880,−1870) | `eco_sacos`: 3 `rastreador_lacre` de 4; además `galgo_hilo` |
| `torre_eco` / `matriz_eco` | zona / interact | (−2940,−1970) | `eco_prensa`: 3 `copista_hueco`; además `tintero_errante`, `polilla_margen` |
| `puntada_eco` | interact ×4 | `puntada_1` archivo, `puntada_2` imprenta, `puntada_3` camposanto, `puntada_4` pórtico | `eco_padron` |
| `archivo_eco` | zona | (−3032,−2010) | Archivo de las Ausencias · `lechuza_actas`, `escribano_ciego`, `polilla_margen` |
| `prensa_eco` | zona | (−3032,−1945) | Imprenta de las Hojas · `cizalla_andante`, `tintero_errante`, `mordaza_tipo` |
| `apiario_eco` / `colmena_lacrada_eco` / `reina_eco` | zona / interact ×3 (`lacre_1` a `3`) / interact | (−2856,−1945) | Colmenas del Lacre, `eco_cera`: 4 `avispon_cera`, 2 `panalero`; además `babosa_miel` |
| `corral_eco` / `brida_eco` | zona / interact | (−3032,−1819) | Corral de las Bridas, `eco_relevo`: 2 `ciervo_timbres` de 3; además `liebre_plica`, `galgo_hilo` |
| `duelo_eco` | zona | (−2944,−1819) | Camposanto de Cartas · `corneja_luto`, `velon_duelo`, `sepulturero_sobres` |
| `relevo_eco` / `silbato_eco` | zona / interact | (−2856,−1819) | Pórtico del Silbato, `eco_relevo` · `rueda_relevo`, `caracol_buzon`, `grillo_clave` |
| `tribunal_eco` / `padron_eco` | zona / interact | (−2856,−2010) | Tribunal del Porte, `eco_padron`: 1 `notario_final`; además `sello_real`, `escribano_ciego`, `mordaza_tipo` |

Lo que cambia después de la historia (charlas y saludos) mira `quest_state` de `eco_padron` en `completada`: la zona no guarda marca propia.
Sueltos en el Valle: `liebre_plica`, `polilla_margen`, `rastreador_lacre`, `tintero_errante`.

## El Astillero Inverso (Dimensión del Vacío)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `ai_astillero` | zona | (3200,4224) | aldea; taller bajo el casco dado vuelta, sin manadas |
| `ai_grada` / `astilla_ai` | zona / interact ×4 | (3115,4139) | `ai_quilla`: 3 de 4 `teredo_lunar`, 1 de 2 `proa_huerfana`; además `sierra_sorda` |
| `ai_anclaje` / `lingote_ai` / `accion_ai_lastre` | zona / interact ×3 / ×1 | (3200,4139) | `ai_lastre`: 4 `grillete_gemelo`, 2 `cabrestante_viudo`; además `ancla_hambre` |
| `ai_puente` / `accion_ai_rol` | zona / interact ×1 | (3285,4139) | `ai_rol`: 3 `vigia_inverso`, 1 de 2 `almirante_hueco`; además `timon_suelto` |
| `ai_osario` / `renglon_ai` | zona / interact ×3 | (3200,4309) | `ai_rol`; `carena_hueso` y la manada mixta `ai_carroneros` (`gaviota_clavos`, `teredo_lunar`) |
| `ai_velamen` / `viento_ai` | zona / interact ×5 | (3115,4309) | `ai_rumbo`; `gaviota_clavos`, `cometa_jarcia`, `vela_despierta` |
| `ai_rosa` / `accion_ai_rumbo` | zona / interact ×1 | (3115,4224) | `ai_rumbo`: 2 de 3 `aguja_boreal`; además `rosa_hendida` |
| `ai_aduana` / `frasco_ai` | zona / interact ×5 | (3285,4309) | `ai_aire`; `cajon_naufrago`, `boya_funebre` con `raya_bodega` |
| `ai_campana` / `accion_ai_aire` | zona / interact ×3 (`valvula_ai_1` a `3`) | (3285,4224) | `ai_aire`: 3 `buzo_seco`; además `raya_bodega`, `farol_abismal` |
| `lidia` | vecino | astillero | da `ai_quilla`, cierra `charla_ai_lidia`; pone el parche de `ai_aire` (`charla_ai_lidia_parche`) |
| `remo` | vecino | astillero | da `ai_lastre`, cierra `charla_ai_remo` |
| `sila` | vecino | astillero | da `ai_rol`, cierra `charla_ai_sila`; decisión `ai_rol` = `hija` o `blanco`; marca `astillero_a_pique` |
| `nadir` | vecino | astillero | da `ai_rumbo`, cierra `charla_ai_nadir`; decisión `ai_rumbo` = `norte` o `perales` |
| `maura` | vecino | astillero | da `ai_aire`, cierra `charla_ai_maura`; prueba la astilla de `ai_quilla` (`charla_ai_maura_veta`) |
| `ai_lidia1` `ai_lidia2` `ai_remo1` `ai_remo2` `ai_sila1` `ai_sila2` `ai_nadir1` `ai_nadir2` `ai_maura1` `ai_maura2` `ai_fogon1` `ai_fogon2` `ai_fogon3` `ai_viruta` `ai_cadenas` | spot de rutina | astillero | |

## Las Salinas del Llanto (Reino Sumergido)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `sl_eras` | zona | (-3797,3627) | Eras de la Costra · manadas `sl_rastrillo_ciego`, `sl_ostra_huerfana` (con alfiler_rojo), `sl_alfiler_rojo` |
| `sal_probada` ×3 `accion_sl_grano` | objetivos | eras | los tres cortes, la palada limpia |
| `sl_noria` | zona | (-3712,3627) | Noria de Agua Dulce · manadas `sl_noria_sedienta`, `sl_cantaro_mudo` (con sifon_vivo), `sl_sifon_vivo` |
| `accion_sl_cauce` | objetivo | noria | la compuerta del tercer canal |
| `sl_altar` | zona | (-3627,3627) | Altar de las Pupilas · manadas `sl_pez_exvoto`, `sl_recaudador_lagrimas`, `sl_madre_salmuera` (con pez_exvoto) |
| `accion_sl_deuda` | objetivo | altar | la vasija del tributo |
| `sl_loza` | zona | (-3797,3712) | Horno del Azul · manadas `sl_salamanquesa_azul`, `sl_caracola_tono`, `sl_loza_mixta` |
| `accion_sl_tono` | objetivo | hornos | la fuente sin afinar |
| `sl_salinas` | zona | (-3712,3712) | Las Salinas del Llanto · el pueblo, sin manadas |
| `salma` | vecino | salinas | `sl_salma1`, `sl_salma2`, `sl_salma3` (era), `sl_salma4` (asiento), `sl_grano`, `charla_sl_salma` |
| `dario` | vecino | salinas | `sl_dario1`, `sl_dario2`, `sl_dario3` (pozo), `sl_dario4` (asiento), `sl_cauce`, `charla_sl_dario` |
| `irene` | vecino | salinas | `sl_irene1`, `sl_irene2`, `sl_irene3` (velas), `sl_irene4` (asiento), `sl_deuda`, `charla_sl_irene` |
| `milo` | vecino | salinas | `sl_milo1`, `sl_milo2`, `sl_milo3` (torno), `sl_milo4` (asiento), `sl_tono`, `charla_sl_milo` |
| `yara` | vecino | salinas | `sl_yara1`, `sl_yara2`, `sl_yara3` (bastidor), `sl_yara4` (asiento), `sl_dedal`, `charla_sl_yara` |
| `sl_dedal` | zona | (-3627,3712) | Mercado del Dedal · manadas `sl_ermitanio_dedal`, `sl_pepino_marfil`, `sl_estrella_manca` (con pepino_marfil) |
| `prenda_bordada` ×3 `accion_sl_dedal` | objetivos | mercado | las prendas colgadas, el dedal en la balanza |
| `sl_escuela` | zona | (-3797,3797) | Escuela de Cal · manadas `sl_pez_lagrima`, `sl_manta_de_cal`, `sl_esponja_fiebre` (con pez_lagrima) |
| `abecedario_cal` | objetivo | escuela | el pizarrón que completa la frase de la compuerta |
| `sl_coro` | zona | (-3712,3797) | Coro de los Pólipos · manadas `sl_basilica_coral`, `sl_coro_desafinado` (caracola_tono, pez_lagrima) |
| `nombre_pagado` ×4 | objetivo | coro | las familias que ya pagaron |
| `sl_cuentas` | zona | (-3627,3797) | Lonja del Minuto · manadas `sl_garrafa_perlas`, `sl_bogavante_reloj`, `sl_cuentas_mixta` |
| `recibo_pasaje` | objetivo | lonja | el recibo del dedal empeñado |

`sl_deuda` guarda la decisión con Irene (`casa` o `mar`) y, al cerrar, la marca `tributo_roto`.

## El Teatro de las Sombras (Ciudad de las Agujas)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `ts_luces` / `accion_ts_mecha` / `ts_lente` | zona / interact / interact | (-211,1604) | Galería de Candilejas, `ts_mecha`: 4 `candileja_fugaz`; además `telonero_roto`, `farandula_doble` |
| `ts_poleas` / `nudo_luna` / `accion_ts_cuerda` / `ts_contrapeso` | zona / interact ×4 / ×1 / ×1 | (-156,1581) | Patio de Tramoya, `ts_cuerda`: 2 `tramoya_violin`; además `contrapeso_seda`, `nudo_italiano` |
| `ts_escena` / `accion_ts_bis` | zona / interact | (-63,1588) | Escenario del Último Acto, `ts_bis`: 4 `aplauso_hueco`, 1 `primera_sombra`; además `dama_abanico` |
| `ts_ropa` / `pisada_bota` / `accion_ts_bota` | zona / interact ×3 / ×1 | (-207,1673) | Sastrería de Mimbre, `ts_bota`: 4 `percha_curva`, 2 `sastre_mimbre` |
| `ts_foso` / `atril_foso` / `accion_ts_silencio` | zona / interact ×3 / ×1 | (-45,1643) | Foso de los Músicos, `ts_silencio`: 2 `fagot_viudo`; además `timbal_parche`, `clave_de_pico` |
| `ts_platea` / `ts_pulsos` | zona / interact ×4 | (-194,1747) | Platea de las Viudas, `ts_silencio`: 3 `platea_dentada`; además `monoculo_iris`, `boletero_cobre` |
| `ts_ensayo` / `ts_acotacion` | zona / interact ×3 | (-104,1743) | Sala de Ensayo, `ts_mecha`: 3 `libreto_suelto`; además `farandula_doble` |
| `ts_humo` / `ts_rostro` | zona / interact | (-44,1720) | Camerino de Humo, `ts_bis`: 3 `escotilla_mimo`; además `mascara_humo`, `dama_abanico` |
| `ts_teatro` | zona | (-121,1663) | El Teatro de las Sombras: fachada, cinco puestos y la mesa larga |
| `irina` `justo` `perla` `polo` `marta` | NPC | `ts_teatro` | dan `ts_mecha`, `ts_cuerda`, `ts_bis`, `ts_bota`, `ts_silencio`; Polo reconoce la trenza en `ts_cuerda` (`charla_ts_trenza`) y Marta da el vals en `ts_bota` (`charla_ts_vals`) |
| `ts_irina1` `ts_irina2` `ts_justo1` `ts_justo2` `ts_perla1` `ts_perla2` `ts_polo1` `ts_polo2` `ts_marta1` `ts_marta2` `ts_marquesina` `ts_mesa1` `ts_mesa2` `ts_mesa3` `ts_mesa4` `ts_mesa5` | spot de rutina | `ts_teatro` | |

`ts_bis` guarda la decisión con Perla (`saludo` o `corte`) y, al cerrar, la marca `funcion_terminada`. `ts_silencio` guarda la decisión con Marta (`palmada` o `sueno`).

## La Huerta del Trueno (Archipiélago Celestial)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `ht_huerta` | zona | (-88,3968) | La Huerta del Trueno · las casas, el embudo, el vivero, la mesa de las seis |
| `ht_mesa1` `ht_mesa2` `ht_mesa3` `ht_mesa4` `ht_mesa5` `ht_pozo` `ht_cerezo` `ht_embudo` | puntos | huerta | merienda y paseos |
| `tula` | vecino | huerta | `ht_tula1`, `ht_tula2` · da `ht_brote` · `charla_ht_tula`, `charla_ht_merienda` |
| `siro` | vecino | huerta | `ht_siro1`, `ht_siro2` · da `ht_cable` · `charla_ht_siro` |
| `cora` | vecino | huerta | `ht_cora1`, `ht_cora2` · da `ht_techo` · `charla_ht_cora` |
| `nela` | vecino | huerta | `ht_nela1`, `ht_nela2` · da `ht_polen` · `charla_ht_nela` |
| `dante` | vecino | huerta | `ht_dante1`, `ht_dante2` · da `ht_infusion` · `charla_ht_dante` |
| `ht_surco` | zona | (-128,3888) | Surcos de Invierno · manadas `ht_rabanito_rayo`, `ht_espiga_granizo` (con rabanito_rayo), `ht_lima_rodante` |
| `accion_ht_brote` ×3 | objetivo | surco | los injertos que se desentierran |
| `ht_cobre` | zona | (-88,3908) | Bosque de Pararrayos · manadas `ht_pararrayos_tuerto`, `ht_veleta_loca` (con pararrayos_tuerto), `ht_poste_raices` |
| `accion_ht_cable` ×2 `ht_loza` | objetivos | cobre | los postes que se aíslan y el último manguito |
| `ht_silo` | zona | (-28,3908) | Granero de las Nubes · manadas `ht_granero_errante`, `ht_espantacielo` (con espiga_granizo), `ht_nube_semilla` |
| `accion_ht_techo` `ht_salida` | objetivos | silo | compuertas de barlovento y de sotavento |
| `ht_flor` | zona | (-188,3968) | Cantero de Cobre · manadas `ht_abeja_cobre`, `ht_pistilo_electrico` (con abeja_cobre), `ht_pistilo_bajo` |
| `accion_ht_polen` `ht_cruce` | objetivos | flor | la flor verde y la dorada |
| `ht_tetera` | zona | (-28,3988) | Casa del Rocío · manadas `ht_taza_tempestad`, `ht_cucharon_cielo` (con taza_tempestad), `ht_caldera_rocio` |
| `accion_ht_infusion` ×3 | objetivo | tetera | las palanganas de rocío |
| `ht_parra` | zona | (-148,4048) | Parral de los Soles · manadas `ht_comadreja_vid`, `ht_oruga_siete`, `ht_racimo_ojo` (con comadreja_vid) |
| `ht_uva` ×2 | objetivo | parra | las uvas que se exprimen |
| `ht_riego` | zona | (-108,4028) | Riego de Medianoche · manadas `ht_regadera_noche`, `ht_regadera_alta` (con nube_semilla) |
| `ht_llave` | objetivo | riego | la llave del aljibe |
| `ht_hilo` | zona | (-48,4068) | Loma de los Barriletes · manadas `ht_azadon_fugitivo`, `ht_barrilete_nimbo`, `ht_barrilete_alto` (con azadon_fugitivo, veleta_loca) |
| `ht_viento` | objetivo | hilo | el carretel de los barriletes |

`ht_brote` guarda qué se hizo con la raíz (`entera` o `abierta`), `ht_polen` la flor que manda (`verde` o `dorada`) y `ht_techo` el reparto (`secas` o `parejo`). Al cerrar, `ht_techo` deja la marca `lluvia_repartida`.

## El Batán de la Niebla (Marjal de los Ecos)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `bn_nombre` / `bn_lista` | zona / interact | (-896,470) | Depósito de Estopa, `bn_lana`; `estopa_blanda`, `bobina_mellada`, `alfiletero_erizo`, `tijereta_lana` |
| `bn_esquila` / `bn_cencerro` / `accion_bn_lana` | zona / interact ×4 / ×1 | (-984,303) | Majada del Norte, `bn_lana`: 3 `cordero_vaho`; además `esquila_larga`, `tijereta_lana` |
| `bn_mazos` / `bn_huella` / `accion_bn_mazos` / `bn_palanca` | zona / interact ×3 / ×1 / ×1 | (-896,303) | Batán Viejo, `bn_mazos`: 3 `mazo_tierno`, 2 `leva_de_molino`; además `rata_jabon` |
| `bn_trama` / `bn_lanzadera` | zona / interact | (-810,470) | Patio de las Lanzaderas, `bn_memoria`; `huso_espiral`, `lanzadera_rota` |
| `bn_manta` / `accion_bn_memoria` / `bn_borde` | zona / interact / interact | (-810,303) | Telar Mayor, `bn_memoria`: 2 `manton_viuda`, 1 `devanadora_madre`; además `ovillo_fatuo` |
| `bn_lavadero` / `bn_anil` / `accion_bn_azul` / `bn_oscuro` | zona / interact ×4 / ×1 / ×1 | (-984,384) | Lavadero Azul, `bn_azul`: 2 `lavandera_agua`; además `sapo_azulete`, `rata_jabon` |
| `bn_secado` / `bn_tendido` / `bn_ventana` | zona / interact ×3 / ×1 | (-984,470) | Tendederos del Sur, `bn_azul` y `bn_zurcido`; `golondrina_nudo`, `sabanon`, `sombrero_fieltro` |
| `bn_aguja` / `accion_bn_zurcido` | zona / interact | (-810,384) | Casa de los Remiendos, `bn_zurcido`: 3 `alfiletero_erizo`, 2 `costurero_flaco`; además `bobina_mellada` |
| `bn_aldea` | zona | (-896,384) | El Batán de la Niebla: cinco galpones, la tina de los ovillos y la mesa de todos |
| `adela` `leon` `luna` `mica` `nico` | NPC | `bn_aldea` | dan `bn_lana`, `bn_mazos`, `bn_memoria`, `bn_azul`, `bn_zurcido` y las cierran con `charla_bn_<vecino>`; Adela, León y Mica dan su hilo en `bn_memoria` (`charla_bn_hilos`, marcas `bn_hilo_<vecino>`) y Luna la hebra en `bn_zurcido` (`charla_bn_hebra`). `bn_memoria` deja `memorias_sueltas` |
| `bn_adela1` `bn_adela2` `bn_leon1` `bn_leon2` `bn_luna1` `bn_luna2` `bn_mica1` `bn_mica2` `bn_nico1` `bn_nico2` `bn_mesa1` `bn_mesa2` `bn_mesa3` `bn_mesa4` `bn_mesa5` `bn_olla` `bn_pozo` `bn_tina` `bn_camino` | spot de rutina | `bn_aldea` | |

## El Pozo de los Minutos (Desierto de Cristal)
Veinte criaturas con cuerpo propio (`src/enemies/pozo/azofar.gd`) y golpes `minutero` (`minutero.gd`): cada ataque lleva su `fx`, una manera distinta de mover las agujas. Flag final `rey_depuesto`; la elección deja `pm_minutos_devueltos` o `pm_pozo_libre`.

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `pm_boca` / `accion_pm_asa` / `pm_medida` | zona / interact ×1 / ×2 | (3628,1068) | Boca de la Siesta, `pm_asa`: 3 `baldista`; además `torno_solar`, `avispa_aljibe` |
| `pm_balanza` / `accion_pm_pesos` | zona / interact | (3712,1068) | Plaza de las Pesas, `pm_pesos`: 2 `pesador_ayer`; además `escudilla_tiempo`, `polvo_azul` |
| `pm_reloj` / `pm_aguja` / `accion_pm_instante` | zona / interact ×3 / ×1 | (3796,1068) | Cámara del Instante, `pm_instante`: 2 `custodia_siesta`, 1 `rey_instante`; además `escriba_duna`, `polvo_azul` |
| `pm_jarros` / `pm_jarro` / `accion_pm_grifo` | zona / interact ×3 / ×1 | (3628,1152) | Alfar de los Grifos, `pm_grifo`: 4 `iguana_jarro`; además `alacran_grifo` |
| `pm_toldos` / `pm_tensar` / `accion_pm_soplo` | zona / interact ×3 / ×1 | (3796,1152) | Calle de los Toldos, `pm_soplo`: 2 `abanico_sed`, 3 `cuerda_danza`; además `toldo_plegado` |
| `pm_lagar` / `pm_parra` | zona / interact | (3628,1236) | Lagar de Piedra, `pm_grifo`: 3 `mirlo_ocre`; además `uva_piedra`, `acordeon_duna` |
| `pm_camino` / `pm_soga` | zona / interact | (3712,1236) | Casa de las Leguas, `pm_asa`; `alfombra_larga`, `escriba_duna` |
| `pm_ceca` / `pm_cuno` | zona / interact ×4 | (3796,1236) | Ceca de Arena, `pm_pesos`; `lagarto_clepsidra`, `moneda_ultima` |
| `pm_pozo` / `pm_panuelo` | zona / interact ×3 | (3712,1152) | El Pozo de los Minutos: cinco casas, el brocal y la sombra de todos; `pm_asa` |
| `mora` `yago` `elisa` `maite` `anibal` | NPC | `pm_pozo` | dan `pm_asa`, `pm_pesos`, `pm_instante`, `pm_grifo`, `pm_soplo`; Elisa reconoce el cuño en `pm_pesos` (`charla_pm_cuno`); Mora, Yago y Maite regalan una hora en `pm_instante` (`charla_pm_hora`, marcas `pm_hora_mora`, `pm_hora_yago`, `pm_hora_maite`) |
| `pm_mora1` `pm_mora2` `pm_mora3` `pm_yago1` `pm_yago2` `pm_yago3` `pm_elisa1` `pm_elisa2` `pm_elisa3` `pm_maite1` `pm_maite2` `pm_maite3` `pm_anibal1` `pm_anibal2` `pm_anibal3` `pm_mesa1` `pm_mesa2` `pm_mesa3` `pm_mesa4` `pm_mesa5` `pm_olla` `pm_sombra` | spot de rutina | `pm_pozo` | |

## El Mirador de las Lentes (Cordillera de Cristal)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 1280…1792, z 256…768. Veinte criaturas con cuerpo de vidrio armado en código, uno por especie con su andar y sus gestos (`src/enemies/lentes/talla.gd`, sobre el de la Costra) y golpes `lente` (`destellos.gd`): cada ataque lleva su `fx` propio, una función distinta por golpe (cortes, focos, rayos, cortinas, copias). Flag final `lente_tapada`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `ml_aldea` | lugar | (1356,280) | casas de talladores, muela, tendederos de lentes; fauna propia |
| `ml_cantera` / `lente_tirada` | zona / interact ×3 | (1314,410) | `ml1_copias`: 2 `copia_tallador`; además `cuarzo_bruto`, `prisma_reptante`; `lente_tirada_1..3` |
| `ml_taller` / `pagina_ventura` | zona / interact ×3 | (1456,342) | `ml2_cuaderno`: 2 `reflejo_tardio`; además `buril_saltarin`; `pagina_ventura_1..3` |
| `ml_nido` / `campamento_ventura` | zona / interact | (1566,557) | `ml3_velo`; `polilla_aurora`, `aurora_caida`, `ciervo_vitral` |
| `ml_lente` / `velo_lente` | zona / interact ×3 | (1584,400) | `ml3_velo`: 2 `marco_vacio`; además `copia_nino`, `ojo_buey`; `velo_lente_1..3`; flag `lente_tapada` |
| `ml_lago` / `agujero_ojo` | zona / interact ×3 | (1414,590) | `mls1_ojo`: 2 `garza_escarcha`; además `gota_lente`, `zorro_facetado` |
| `ml_pulidero` / `eje_pulidero` | zona / interact ×3 | (1708,662) | `mls2_muelas`: 2 `muela_suelta`; `eje_pulidero_1..3` |
| `ml_galeria` | zona | (1744,394) | `velo_pulidor`, `halo_errante`, `anteojo_largo` |
| `ml_camposanto` | zona | (1446,472) | `caracol_espiral`, `lupa_andante` |
| `genaro` `florinda` `socorro` `olimpia` `teodoro` | NPC | aldea | dan `ml1`, `ml2`, `ml3`, `mls1`, `mls2` |
| `ml_muela` `ml_mesa` `ml_fogon` `ml_banco` `ml_tendedero` `ml_estante` `ml_pozo` `ml_camino` `ml_casa_socorro` `ml_tendedero_sur` | spot de rutina | aldea | |

## El Contrafuerte (Cumbres Eternas)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x −2304…−1792, z −3072…−2560. Fortaleza de un solo cuerpo, de espaldas al valle y abierta a la montaña, con adarve transitable y cinco puntales. Veinte criaturas con cuerpo armado en código (`src/enemies/contrafuerte/cuerpo_contrafuerte.gd`) y golpes `contrafuerte` (`contrafuerte_attacks.gd`), cada uno con su `fx` propio. Flag final `guardia_relevada`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `cf_fuerte` / `puntal_flojo` / `soltar_puntal` | lugar / interact ×4 / ×3 | (−2092,−2986) | núcleo; `co1_puntales`, `co3_relevo`; fauna propia; afuera 2 `gallo_diana` |
| `cf_boca` / `turno_cumplido` / `orden_relevo` | zona / interact ×3 / ×1 | (−1856,−3004) | `co3_relevo`: 2 `empujador_hondo`, 4 `centinela_perdido`; además `murcielago_cerrojo` |
| `cf_cantera` | zona | (−1884,−2860) | `co1_puntales`: 3 `hombro_cantera`, 2 `andamio_suelto`; además `ariete_escarabajo` |
| `cf_garita` / `hoja_parte` / `plomada_vieja` | zona / interact ×2 / ×1 | (−2192,−2752) | `co2_santo_y_sena`; `caracol_garita`, `plomada_viva` |
| `cf_polvorin` / `hoja_parte` / `raiz_sopa` | zona / interact ×2 / ×3 | (−2000,−2708) | `co2_santo_y_sena`: 2 `tambor_ordenes`; además `quirquincho_canon` |
| `cf_potrero` / `raiz_sopa` | zona / interact ×3 | (−2112,−2836) | `cos1_rancho`: 3 `marmita_brava`; además `mula_canto` |
| `cf_botas` / `bota_suelta` / `hoja_parte` | zona / interact ×7 / ×1 | (−2252,−2634) | `cos2_botas`: 5 de 6 `botas_huerfanas`; además `estandarte_jirones` |
| `cf_cuna` | zona | (−1872,−2702) | `mariscal_pedestal`, `arco_andante` |
| `cf_caido` | zona | (−2096,−2650) | `ballesta_zancuda`, `gato_tornillo`, `gargola_desague` |
| `griselda` `praxedes` `leopoldo` `ciriaco` `casto` | NPC | fuerte | dan `co1` y `co3`, `co2`, `cos1`, `cos2`; Casto traduce el santo y seña en `co2` |
| `fuerte_plomo` `fuerte_patio` `fuerte_porton` `fuerte_rueda` `fuerte_puntal` `fuerte_rancho` `fuerte_brasero` `fuerte_olla` `fuerte_pozo` `fuerte_archivo` | spot de rutina | fuerte | |

## El Castillo sin Blasón (Valle de Ceniza)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x −1792…−1280, z −1280…−768. Castillo con planta de escudo sobre una loma, patio y tres casas afuera. Veinte bestias heráldicas con cuerpo armado en código (`src/enemies/blason/cuerpo_blason.gd`) y golpes `blason` (`particiones.gd`), cada uno con su `fx`: lo pintado pega y el campo vacío es lugar seguro, siempre en el orden rojo, azul, verde, púrpura, plata. Flag final `campo_devuelto`; la decisión de `bl3_un_campo` (`libre` o `pintado`) cambia la charla de Urraca. Sueltas por la región: `leon_rampante`, `jabali_defensa`, `mirleta_sembrada`, `lis_errante`, `avestruz_herradura`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `bl_castillo` / `escudo_picado` / `piedra_color` | zona / interact ×4 / ×5 | (−1648,−920) | núcleo; `bl1_sin_campo`, `bl3_un_campo`; fauna propia; afuera 3 `leon_rampante` |
| `bl_liza` / `huella_justa` / `yegua_nuno` | zona / interact ×3 / ×1 | (−1512,−996) | `bls2_la_yegua`: 3 `avestruz_herradura`; además `unicornio_barda`, `leon_rampante` |
| `bl_canteria` / `cascote_escudo` | zona / interact ×5 | (−1500,−1160) | `bl1_sin_campo`, `bl2_el_cincel`: 3 `brazo_armado`; además `oso_collarin`, `torre_donjonada` |
| `bl_tumba` / `lapida_hijo` | zona / interact | (−1408,−1072) | `bl2_el_cincel`; `guiverno_anudado`, `bicha_coronada`, `creciente_volteado` |
| `bl_tinas` / `pigmento` | zona / interact ×5 | (−1488,−884) | `bls1_cinco_tinas`: 4 `mirleta_sembrada`; además `pantera_jironada`, `sol_figurado` |
| `bl_yelmos` | zona | (−1364,−860) | `bl3_un_campo`: 3 `yelmo_lambrequin`, 2 `torre_donjonada`; además `brazo_armado` |
| `bl_halconera` | zona | (−1456,−792) | `grifo_tenante`, `aguila_bicefala`, `mirleta_sembrada` |
| `bl_estanque` | zona | (−1568,−816) | `delfin_ondeado`, `cisne_cadena`, `lis_errante` |
| `bl_encina` | zona | (−1632,−1136) | `arbol_arrancado`, `jabali_defensa`, `lis_errante` |
| `fadrique` `gertrudis` `urraca` `jimena` `nuno` | NPC | castillo | dan `bl1`, `bl2`, `bl3`, `bls1`, `bls2`; Urraca lee el calco en `bl2` (`charla_urraca_calco`) y pide la decisión en `bl3` |
| `blason_trono` `blason_mesa` `blason_campo` `blason_rey` `blason_fogon` `blason_cuadra` `blason_pozo` `blason_pinturas` `blason_banco` `blason_porton` `blason_heno` | spot de rutina | castillo | |

## El Palacio de la Última Pieza (Reino Sumergido)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x −1792…−1280, z 3840…4352. Palacio hundido en ruinas, tomado por la vajilla y los muebles; los cinco vecinos acampan afuera, al norte. Veinte criaturas con cuerpo armado en código (`src/enemies/ultima_pieza/cuerpo_salon.gd`) y golpes `resaca` (`resaca.gd`), cada uno con su `fx`: la ida turquesa empuja y la vuelta coral pega. Flag final `baile_terminado`; la decisión de `pu3_ultima_pieza` (`linda` o `nadie`) cambia la charla de Matilde. Sueltas por la región: `pez_abanico`, `copa_anemona`, `globo_polvera`, `raya_alfombra`, `medusa_mirinaque`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `pu_palacio` / `compas_vals` / `libro_visitas` / `atril_orquesta` | zona / interact ×3 / ×1 / ×1 | (−1648,4044) | núcleo; `pu1_invitacion`, `pu2_atriles`, `pu3_ultima_pieza`: 4 `lacayo_percha`, 2 `morsa_mayordomo`; además `pareja_vals`, `chelo_espada`, `arana_caireles`, `morena_cortina`, `armario_ballenato`; fauna propia |
| `pu_campamento` | zona | (−1664,3900) | los cinco vecinos |
| `pu_embarcadero` / `pedazo_invitacion` / `burbuja_aire` | zona / interact ×1 / ×3 | (−1519,3985) | `pu1_invitacion`, `pus2_aire`: `lenguado_espejo` |
| `pu_guardarropa` / `pedazo_invitacion` / `abrigo_abuelo` | zona / interact ×1 / ×1 | (−1404,3930) | `pu1_invitacion`, `pu2_atriles` |
| `pu_barca` / `atril_orquesta` | zona / interact ×2 | (−1316,4008) | `pu2_atriles`: `chelo_espada` |
| `pu_glorieta` / `atril_orquesta` / `cuchara_plata` | zona / interact ×1 / ×1 | (−1444,4114) | `pu2_atriles`, `pus1_cubiertos`; calesita ladeada |
| `pu_colina` / `pedazo_invitacion` | zona / interact ×1 | (−1484,4250) | `pu1_invitacion`, `pus2_aire` |
| `pu_jardin` / `pedazo_invitacion` / `cuchara_plata` | zona / interact ×1 / ×1 | (−1600,4216) | `pu1_invitacion`, `pus1_cubiertos` |
| `pu_cocinas` / `cuchara_plata` | zona / interact ×4 | (−1724,4160) | `pus1_cubiertos`: 7 `cangrejo_sopera`; además `tortuga_mesa`, `pulpo_candelabro` |
| `matilde` `teofilo` `berta` `eufemia` `gaspar` | NPC | campamento | dan `pu1` y `pu3`, `pu2`, `pus2`, `pus1`; Gaspar da la marea en `pu2` y ve las cucharas en `pus1`; Matilde reconoce la risa en `pus2` |
| `salon_palco` `salon_silla` `salon_tablero` `salon_remate` `salon_regla` `salon_taller` `salon_arpa` `salon_fogon` `salon_ollas` `salon_mesa` `salon_cabria` `salon_barril` `salon_orilla` `salon_catre` | spot de rutina | campamento | |

## El Alcázar Repartido (Archipiélago Celestial)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 0…512, z 3072…3584. Un castillo serruchado en cuatro por una herencia, un cuarto por isla, con la torre entera en el medio y cuatro puentes. Veinte criaturas con cuerpo armado en código (`src/enemies/reparto/cuerpo_reparto.gd`) y golpes `mitad` (`mitad.gd`), cada uno con su `fx`: aparecen dos marcas amarillas separadas y pega lo que queda entre las dos. Flag final `raya_borrada`, que cambia la charla de los cinco vecinos; `rp2_no_cierra` tiene decisión (`juntos` o `ramiro`). Sueltas por la región: `grulla_escritura`, `hormiga_mudanza`, `perro_tironeado`, `murcielago_paraguas`, `mojon_caminante`, `caballo_carretilla`. La altura del suelo se corta en el borde del sector: cada lugar va entero dentro del suyo.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `rp_indiviso` / `raya_tiza` / `silla_giratoria` | zona / interact ×2 / ×1 | (235,3160) | la torre; `rp1_media_palabra`, `rp3_la_raya`; arma los puentes la Olla (norte) y Hacete el Dormido (medio); 2 `media_armadura`, 2 `balanza_zancuda`, 3 `murcielago_paraguas` |
| `rp_norte` / `media_campana` / `sobre_volado` / `vellon_lana` | zona / interact ×1 / ×1 / ×1 | (38,3117) | cuarto de Sabina; `rp1_media_palabra`: 3 `media_armadura`; además `llave_sin_puerta`, `gallina_inventario` |
| `rp_noreste` / `papel_ofelia` | zona / interact ×1 | (460,3092) | cuarto vacío de Ofelia; `rp2_no_cierra`; `puerta_sin_llave`, `murcielago_paraguas`, `escalera_huerfana` |
| `rp_portazo` / `raya_tiza` | zona / interact ×1 | (384,3084) | cabecera y puente del este (el Portazo); 2 `llave_sin_puerta` |
| `rp_medio` / `raya_tiza` | zona / interact ×1 | (118,3354) | isla de Renata y Lisandro; `rp3_la_raya`; `ciempies_tablones`, `perro_tironeado`, `hormiga_mudanza` |
| `rp_sur` / `media_campana` | zona / interact ×1 | (38,3508) | cuarto de Ramiro; `rp1_media_palabra`; `torta_repartida`, `guante_zurdo`, `buey_yugo` |
| `rp_cebolla` | zona | (25,3412) | puente del sur (la Cebolla); 2 `alambrado_errante` |
| `rp_medianera` / `torno_hilo` / `sobre_volado` | zona / interact ×1 / ×1 | (334,3246) | `rp3_la_raya`: 6 `mojon_caminante`; `rp2_no_cierra`, `rps2_acuse`; además `alambrado_errante` |
| `rp_restos` / `vellon_lana` / `sobre_volado` | zona / interact ×4 / ×1 | (430,3372) | `rps1_media_cama`: 5 `colchon_dividido`; `rps2_acuse`: 4 `grulla_escritura`; además `carreta_coja`, `caballo_carretilla` |
| `rp_aserradero` / `torno_hilo` | zona / interact ×1 | (385,3510) | aserradero de Amílcar; `rp2_no_cierra`: 4 `metro_plegable`; además `balanza_zancuda`, `ciempies_tablones` |
| `rp_barca` / `torno_hilo` / `sobre_volado` | zona / interact ×1 / ×1 | (185,3471) | `rp2_no_cierra`, `rps1_media_cama`, `rps2_acuse`: 3 `grulla_escritura`; además `llave_sin_puerta`, `perro_tironeado` |
| `sabina` `ramiro` `renata` `amilcar` `lisandro` | NPC | `rp_norte`, `rp_sur`, `rp_medio`, `rp_aserradero`, `rp_medio` | dan `rp1`, `rps1`, `rp3`, `rp2`, `rps2` |
| `reparto_fogon` `reparto_media_mesa` `reparto_ventana` `reparto_campana_norte` `reparto_huerta` `reparto_mate` `reparto_porton` `reparto_campana_sur` `reparto_media_cama` `reparto_banco` `reparto_cabecera` `reparto_fogata` `reparto_tablones` `reparto_casilla` `reparto_silla` `reparto_pizarra` `reparto_sierra` `reparto_taburete` `reparto_linde` | spot de rutina | cuartos, isla del medio y aserradero | |

## Punta de Rieles (Ciudad de las Agujas)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 512…1024, z 2304…2816. Un barrio que creció donde se termina la tierra y la vía. La Línea Cero (`src/world/build/linea_cero.gd`, un tranvía con script: el batcher lo saltea) pasa llena de vecinos y no frena hasta que la parada tiene nombre. Veinte criaturas con cuerpo armado en código (`src/enemies/rieles/cuerpo_rieles.gd`) y golpes `via` (`via.gd`), cada uno con su `fx`: se tienden rieles que avisan, después corre un coche por ahí, y donde hay farol verde no pasa nada. Flag final `parada_aca`, que frena el tranvía y cambia la charla de los cinco vecinos; `pr3_aca` tiene decisión (`aca` o `todos`), que cambia lo pintado en el cartel. `prs1` y `prs2` tienen charla aparte si se empiezan con la parada ya puesta. Sueltas por la región: `mono_pasamanos`, `pelicano_equipaje`, `bicho_bolita`, `pavo_boletos`, `zorra_manivela`, `tranvia_cachorro`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `pr_punta` / `farol_parada` / `cartel_aca` / `canasto_via` | zona / interact ×1 / ×1 / ×1 | (716,2600) | el andén, la plaza y las casas; `pr1`, `pr3_aca`, `prs1_ventana`; 3 `grillo_timbre`, 4 `bicho_bolita` |
| `pr_cochera` / `articulo_uno` / `abrigo_catorce` / `cuenta_tiza` | zona / interact ×1 c/u | (850,2405) | `pr1_ultima_parada`: 3 `inspector_linterna`; `prs2_cuaderno`; además `tranvia_cachorro`, `mono_pasamanos` |
| `pr_agujas` / `palanca_ramal` | zona / interact ×1 | (960,2500) | casilla de Casiana; `pr3_aca`: 2 `semaforo_zancudo`; además `vibora_cambio`, `zorra_manivela` |
| `pr_viaducto` / `cuenta_tiza` | zona / interact ×1 (arriba) | (566,2452) | `prs2_cuaderno`: 3 `banco_espera`; además `carnero_tope`, `ciguena_trole` |
| `pr_mesa` / `palanca_ramal` | zona / interact ×1 | (940,2752) | mesa giratoria; `pr3_aca`; `rino_quitapiedras`, `riel_encabritado`, `yacare_pinza` |
| `pr_subestacion` / `palanca_ramal` / `cuenta_tiza` | zona / interact ×1 / ×1 | (556,2655) | la usina; `pr3_aca`, `prs2_cuaderno`; `mantis_pantografo`, `ciguena_trole`, `grillo_timbre` |
| `pr_letreros` / `nombre_tachado` | zona / interact ×5 | (636,2350) | la loma de los nombres; `pr2_diecinueve_nombres`: 4 `pavo_boletos`; además `mono_pasamanos` |
| `pr_durmientes` / `vianda_perdida` | zona / interact ×1 | (812,2756) | `prs1_ventana`; `durmiente_sonambulo`, `yacare_pinza`, `zorra_manivela` |
| `pr_oficina` / `plano_ingeniera` | zona / interact ×1 | (742,2332) | oficina de la compañía; `pr2_diecinueve_nombres`; `inspector_linterna`, `pavo_boletos`, `banco_espera` |
| `pr_curva` / `farol_parada` / `vianda_perdida` | zona / interact ×1 / ×1 | (640,2752) | la Curva del Saludo; `pr1`, `prs1_ventana`: 4 `pelicano_equipaje`; además `elefante_arenero`, `bicho_bolita` |
| `pr_cruce` / `farol_parada` / `vianda_perdida` / `cuenta_tiza` | zona / interact ×1 c/u | (905,2588) | paso a nivel; `pr1`, `prs1`, `prs2`; `pr3_aca`: 2 `semaforo_zancudo`; además `jirafa_barrera`, `carnero_tope` |
| `remigio` `hortensia` `wenceslao` `casiana` `pilar` | NPC | `pr_punta`, `pr_punta`, `pr_letreros`, `pr_agujas`, `pr_curva` | dan `pr1`, `prs1`, `pr2`, `pr3`, `prs2` |
| `parada_remigio1` `parada_remigio2` `parada_remigio3` `parada_remigio4` `parada_hortensia1` `parada_hortensia2` `parada_hortensia3` `parada_hortensia4` `parada_wenceslao1` `parada_wenceslao2` `parada_wenceslao3` `parada_wenceslao4` `parada_casiana1` `parada_casiana2` `parada_casiana3` `parada_casiana4` `parada_pilar1` `parada_pilar2` `parada_pilar3` `parada_pilar4` | spot de rutina | donde vive cada uno | |

## Los Señuelos (Marjal de los Ecos)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x −1536…−1024, z 768…1280. Un pueblo de tabla pintada, hecho para que el eco llamara ahí, y el pueblo de verdad abandonado enfrente. Veinte criaturas con cuerpo armado en código (`src/enemies/senuelos/cuerpo_senuelos.gd`) y golpes `reclamo` (`reclamo.gd`), cada uno con su `fx`: marcan de ocre un lugar donde no pega nada y pegan donde el piso ondula de verde agua. Flag final `senuelos_saben`, que cambia la charla de los cinco vecinos; `sn3_noche_del_reclamo` tiene decisión (`leer` o `guardar`). `sns1` y `sns2` tienen charla aparte si se empiezan con la historia ya terminada. Sueltas por la región: `pato_senuelo`, `rana_trompo`, `reclamo_ronco`, `carpincho_tablon`, `coipo_formon`, `mosquito_barreno`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `sn_pueblo` / `libro_atril` | zona / interact ×1 | (−1410,890) | la calle de fachadas y la luna de tabla; `sn3`; 3 `rana_trompo`, 2 `carpincho_tablon` |
| `sn_muelle` / `linea_muelle` / `tirar_linea` | zona / interact ×3 / ×1 | (−1490,800) | muelle de Eustaquio; `sns2`: 4 `carpa_cuchara`, 4 maderas; además `nasa_hambrienta`, `martin_plomada` |
| `sn_puestos` / `lengueta_cana` | zona / interact ×1 | (−1258,808) | puestos de caza; `sn3`; `sns1`: 4 `perro_cobrador`; además `escopeta_zancuda`, `bote_emboscado` |
| `sn_campo` / `lengueta_cana` | zona / interact ×1 | (−1148,872) | la Flota; `sn3`; `pato_senuelo`, `ganso_trapo`, `garza_plana` |
| `sn_taller` | zona | (−1303,1002) | galpón de Quiroz, casa y farol de Leonor; `cangrejo_cepillo`, `mosquito_barreno` |
| `sn_orilla` / `cosa_gastada` / `espejo_barberia` | zona / interact ×4 / ×1 | (−1228,1066) | la Orilla Vieja; `sn1`: 4 `vecino_sin_pintar`; `sns1`; además `carpincho_tablon`, `perro_cobrador` |
| `sn_tocones` / `tronco_contado` | zona / interact ×5 | (−1482,1000) | el Monte Contado; `sn2`: 4 `coipo_formon`; además `tortuga_tocon`, `mosquito_barreno` |
| `sn_reclamo` / `gran_reclamo` | zona / interact ×1 (tarima) | (−1400,1130) | el Gran Reclamo; `sn3`: 4 `reclamo_ronco`; además `juncal_andante`, `mosquito_barreno` |
| `sn_descanso` / `libro_tallas` | zona / interact ×1 | (−1482,1222) | el Descanso de Nadie; `sn2`; `trofeo_ofendido`, `tortuga_tocon`, `garza_plana` |
| `sn_partida` / `amarra_bote` / `anzuelo_viejo` | zona / interact ×1 / ×1 | (−1098,1098) | la Noche de los Botes; `sn3`: 4 `anguila_viruta`; `sns2`; además `juncal_andante`, `bote_emboscado` |
| `domitila` `isidro` `nicasia` `eustaquio` `leonor` | NPC | `sn_pueblo` ×3, `sn_muelle`, `sn_taller` | dan `sn1` y `sn3`, `sns1`, —, `sns2`, `sn2` |
| `parada_domitila1` `parada_domitila2` `parada_domitila3` `parada_domitila4` `parada_isidro1` `parada_isidro2` `parada_isidro3` `parada_isidro4` `parada_nicasia1` `parada_nicasia2` `parada_nicasia3` `parada_nicasia4` `parada_eustaquio1` `parada_eustaquio2` `parada_eustaquio3` `parada_eustaquio4` `parada_leonor1` `parada_leonor2` `parada_leonor3` `parada_leonor4` | spot de rutina | donde vive cada uno | |

## Mañana Mejora (Cumbres Eternas)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 768…1280, z −2816…−2304. Hace veintitrés años Lázaro subió con un globo sonda y avisó con la lámpara que no mejoraba; Primitivo guardó la señal y leyó al aire «mañana mejora», así que nadie salió a buscarlo. El temporal obedece los partes: sigue clavado a mitad de camino, y el pueblo vive esperando mañana. Veinte criaturas con cuerpo armado en código (`src/enemies/manana/cuerpo_manana.gd`) y golpes `pronostico` (`pronostico.gd`), cada uno con su `fx`: se pinta un frente naranja, cálido, y uno azul, frío, que solos no hacen nada; donde uno pisa al otro cae el golpe. Flag final `parte_de_hoy`, que cambia la charla de los cinco vecinos; `mm3_el_parte_de_hoy` tiene decisión (`verdad` o `nieves`). Sueltas por la región: `anemometro_brincon`, `rana_de_frasco`, `tero_pluviometro`, `oveja_cumulo`, `globo_sonda`, `topo_sinfin`, `saltamontes_esqui`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `mm_oficina` / `pizarra_parte` / `microfono_serena` | zona / interact ×1 / ×1 | (920,-2358) | la torre barómetro, la sala del parte y la cabina de Serena; `mm3`, `mms2`; `altavoz_pregonero`, `casilla_de_persianas` |
| `mm_calle` | zona | (978,-2444) | la calle donde todo es para mañana; `mms1`: hierba; `barrilito_fiel`, `osa_estufa` |
| `mm_terraza` / `instrumento_clavado` | zona / interact ×5 | (810,-2342) | los instrumentos clavados en buen tiempo; `mm1`: 3 `anemometro_brincon`; además `tero_pluviometro` |
| `mm_fiesta` / `carta_aclare` / `sombrilla_amarilla` | zona / interact ×4 / ×1 | (810,-2456) | la fiesta de bienvenida, servida hace veintitrés años; `mms1`, `mms2`: 2 `cocodrilo_acordeon`; además `pavo_almanaque` |
| `mm_parada` / `valija_cansada` | zona / interact ×3 | (828,-2588) | la parada del micro a la costa; `mms1`: 4 `paraguas_dado_vuelta`; además `reposera_mordelona` |
| `mm_globo` / `libreta_lazaro` | zona / interact ×1 | (876,-2690) | la casilla del globo y la nube con forma de perro; `mm2`: 2 `rana_de_frasco`; además `globo_sonda` |
| `mm_busqueda` / `estaca_soga` | zona / interact ×3 | (996,-2720) | el campamento de la búsqueda que no salió; `mm2`; `carpa_desarmada`, `topo_sinfin` |
| `mm_ojo` | zona | (1150,-2620) | nueve rayos parados en ronda; `mm3`: 1 `temporal_clavado`; además `saltamontes_esqui` |
| `mm_pararrayos` | zona | (1200,-2462) | los pararrayos que señalan el ojo; `mm1`; `ciempies_pararrayos`, `oveja_cumulo` |
| `mm_molinos` / `altavoz_molino` | zona / interact ×4 | (1104,-2492) | los cuatro molinos y la usina; `mm3`, `mms2`: 2 `buzon_lleno`; además `manga_hambrienta` |
| `abril` `primitivo` `nieves` `bonifacio` `serena` | NPC | `mm_terraza`, `mm_oficina`, `mm_calle`, `mm_parada`, `mm_oficina` | da `mm1`; cierra `mm1`, da `mm2` y puede llevar la decisión; cierra `mm2` y `mm3`, da `mm3`; `mms1`; `mms2` |
| `parada_abril1` `parada_abril2` `parada_abril3` `parada_abril4` `parada_abril5` `parada_primitivo1` `parada_primitivo2` `parada_primitivo3` `parada_primitivo4` `parada_primitivo5` `parada_nieves1` `parada_nieves2` `parada_nieves3` `parada_nieves4` `parada_nieves5` `parada_bonifacio1` `parada_bonifacio2` `parada_bonifacio3` `parada_bonifacio4` `parada_bonifacio5` `parada_serena1` `parada_serena2` `parada_serena3` `parada_serena4` `parada_serena5` | spot de rutina | donde vive cada uno | |


## Fuego Viejo (Tierras Calcinadas)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 3072…3584, z −512…0. Villa Retama se quemó hace cuarenta y un años sin víctimas; el pueblo se hizo cuartel de bomberos y sale todas las noches a las 3:10 a apagar nada, y cada uno de los cinco vecinos cree en secreto que el incendio fue culpa suya. Fue un rayo. Veinte criaturas con cuerpo armado en código (`src/enemies/fuego_viejo/cuerpo_fuego_viejo.gd`) y golpes `quema` (`quema.gd`), cada uno con su `fx`: lo que ya se quemó no se quema dos veces, así que la primera quema, anaranjada, deja ceniza gris, y la segunda, roja, arde en todos lados menos en la ceniza. Flag final `fuego_extinguido`, que cambia la charla de los cinco vecinos; `fv3_fuego_extinguido` tiene decisión. Sueltas por la región: `dalmata_hollin`, `pajaro_hacha`, `pava_silbadora`, `toscano_olvidado`, `canita_voladora`, `matafuegos_hormiguero`, `brasero_zancudo`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `fv_cuartel` / `parte_guardia` / `hornalla_medio` / `campana_extinguido` | zona / interact ×4 / ×1 / ×1 | (3248,-288) | el cuartel y las casas con caño; `fv1`, `fvs1`, `fv3`; `casco_ermitano` |
| `fv_villa` / `foco_apagado` | zona / interact ×5 | (3224,-162) | la Villa vieja, en ruinas; `fv1`, `fv2`: 2 `palmatoria_insomne`; además `cortina_encendida`, `toscano_olvidado`, `plancha_brasas`, `pava_silbadora` |
| `fv_plaza` / `boca_hidrante` | zona / interact ×4 | (3136,-96) | la plaza de los hidrantes; `fv3`; `hidrante_guardian`, `matafuegos_hormiguero`, `autobomba_desbocada` |
| `fv_secadero` | zona | (3228,-444) | el secadero de mangueras; `fv1`: 3 `manguera_suelta`; además `sirena_manivela`, `dalmata_hollin` |
| `fv_baldes` | zona | (3428,-308) | la cadena de baldes, que nunca se cortó; `fvs1`: 3 `olla_rebalsada`, hierba; además `cadena_baldes`, `pava_silbadora` |
| `fv_archivo` / `cajon_trabado` | zona / interact ×3 | (3408,-472) | cuarenta y un años de partes; `fv3`; `fosforera_rapida`, `pajaro_hacha`, `plancha_brasas` |
| `fv_torre` / `mecha_torre` | zona / interact ×1 | (3552,-444) | la torre de práctica; `fvs2`; `pajaro_hacha`, `caldera_rinoceronte`, `sirena_manivela` |
| `fv_tala` / `tala_partido` | zona / interact ×1 | (3528,-224) | el tala que partió el rayo; `fv2`; `brasero_zancudo`, `fosforera_rapida`, `toscano_olvidado` |
| `fv_casa` | zona | (3416,-152) | la última casa, que sigue ardiendo; `fv3`: 1 `casa_retama`; además `caldera_rinoceronte`, `cortina_encendida` |
| `fv_polvorin` / `cajon_polvora` | zona / interact ×3 | (3516,-72) | el polvorín y el castillo de fuegos; `fvs2`: 4 `canita_voladora`; además `autobomba_desbocada`, `casco_ermitano` |
| `obdulia` `eladio` `aparicio` `candela` `fulgencio` | NPC | `fv_cuartel` | dan `fv1`, `fvs1`, `fv2`, `fv3` y `fvs2`; `obdulia` también cierra `fv3` y lleva la decisión |
| `parada_obdulia1` `parada_obdulia2` `parada_obdulia3` `parada_obdulia4` `parada_obdulia5` `parada_eladio1` `parada_eladio2` `parada_eladio3` `parada_eladio4` `parada_eladio5` `parada_aparicio1` `parada_aparicio2` `parada_aparicio3` `parada_aparicio4` `parada_aparicio5` `parada_candela1` `parada_candela2` `parada_candela3` `parada_candela4` `parada_candela5` `parada_fulgencio1` `parada_fulgencio2` `parada_fulgencio3` `parada_fulgencio4` `parada_fulgencio5` | spot de rutina | `fv_cuartel` | |


## La Kermés de la Última Rifa (Pantano de las Almas)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x −3840…−3328, z 768…1280. Una kermés que vino por una noche y se quedó sesenta años en el barro: nadie se va sin saber si ganó la rifa, y no había premio. Veinte criaturas con cuerpo armado en código (`src/enemies/kermes/cuerpo_kermes.gd`) y golpes `estatuas` (`estatuas.gd`), cada uno con su `fx`: en la marca azul se salva el que se queda quieto, en la naranja el que se mueve, y la rosada pega siempre. Flag final `kermes_rifa_sorteada`, que cambia la charla de los cinco vecinos y para la calesita (`src/world/mundo/gira.gd`); `kr3_la_ultima_rifa` tiene decisión (`todos` o `nadie`). `krs1` y `krs2` tienen charla aparte si se empiezan con la historia ya terminada. Sueltas por la región: `globo_rencoroso`, `caballito_desbocado`, `zancudo_feria`, `sapo_tejero`, `guirnalda_viva`, `copo_pegajoso`, `payaso_resorte`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `kr_boleteria` / `afiche_sorteo` | zona / interact ×5 | (-3366,818) | la boca de entrada y el portón de salida; `kr1`: 4 `mono_platillero`; además `cartel_asomado` |
| `kr_carromatos` | zona | (-3552,840) | la aldea de carromatos hundidos; `kr1`; `guirnalda_viva`, `payaso_resorte` |
| `kr_calesita` / `freno_calesita` | zona / interact ×1 | (-3666,992) | la calesita, que gira hasta el sorteo; `kr3`; `caballito_desbocado`, `copo_pegajoso` |
| `kr_tiro` / `pliego_patos` / `nido_pato` | zona / interact ×1 / ×3 | (-3708,806) | el tiro al blanco; `krs1`: 5 `pato_hojalata`, hierba; además `pochoclera_furiosa` |
| `kr_vuelta` / `papelito_vuelta` / `motor_vuelta` / `canasta_vuelta` | zona / interact ×4 / ×1 / ×1 | (-3440,936) | la vuelta al mundo parada; `krs2`: 2 `zancudo_feria`; además `pulpo_sillas`, `globo_rencoroso` |
| `kr_carpa` / `manija_bolillero` | zona / interact ×1 | (-3440,1236) | la carpa mayor y el bolillero; `kr3`: 1 `premio_mayor`; además `cabezudo_bailon`, `ruleta_tramposa` |
| `kr_autitos` / `llave_corriente` | zona / interact ×3 | (-3534,1180) | la pista de autitos; `kr3`; `autito_chocador`, `campanazo_forzudo`, `guirnalda_viva` |
| `kr_tunel` / `cinta_perdida` | zona / interact ×6 | (-3624,1090) | el Tren Fantasma; `kr2`; `gusano_loco`, `cartel_asomado`, `globo_rencoroso` |
| `kr_sapo` / `bolilla_tragada` | zona / interact ×4 | (-3732,1110) | el juego del sapo y la torre de fuerza; `kr3`; `sapo_tejero`, `campanazo_forzudo`, `pez_bolsita` |
| `kr_deposito` / `caja_mayor` | zona / interact ×1 | (-3410,1104) | el galpón de los premios; `kr2`: 2 `peluche_remendado`; además `payaso_resorte` |
| `fausto` `ubaldo` `mirta` `herculano` `edelmira` | NPC | `kr_boleteria`, `kr_carromatos`, `kr_calesita`, `kr_carromatos` ×2 | da `kr1` y cierra `kr3`; cierra `kr1`, da `kr2` y la decisión; da `kr3` y `krs2`; `krs1`; cierra `kr2` |
| `parada_fausto1` `parada_fausto2` `parada_fausto3` `parada_fausto4` `parada_fausto5` `parada_ubaldo1` `parada_ubaldo2` `parada_ubaldo3` `parada_ubaldo4` `parada_ubaldo5` `parada_mirta1` `parada_mirta2` `parada_mirta3` `parada_mirta4` `parada_mirta5` `parada_herculano1` `parada_herculano2` `parada_herculano3` `parada_herculano4` `parada_herculano5` `parada_edelmira1` `parada_edelmira2` `parada_edelmira3` `parada_edelmira4` `parada_edelmira5` | spot de rutina | donde vive cada uno | |

## El Vivero de Huecos (Dimensión del Vacío)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 3072…3584, z 2560…3072. Todo hueco del mundo (el pozo, el ojal, el ojo de la cerradura, el bolsillo) se siembra acá y se vende con su borde. Bernarda plantó uno sin borde, la falta de su hija, y se comió medio invernadero. Veinte criaturas con cuerpo armado en código (`src/enemies/vivero/cuerpo_vivero.gd`) y golpes `siembra` (`siembra.gd`), cada uno con su `fx`: la semilla verde se apaga si se la pisa a tiempo; la que nadie pisa se abre en hueco violeta y pega. Flag final `vivero_brocal_puesto`, que cambia la charla de los cinco vecinos; `hv3_el_brocal` tiene decisión (`balde` o `silla`). `hvs1` y `hvs2` tienen charla aparte si se empiezan con la historia ya terminada. Sueltas por la región: `chancha_alcancia`, `vizcacha_cuevera`, `picaflor_sacabocado`, `brocal_errante`, `lamprea_flotante`, `manzana_agusanada`, `tucan_podador`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `vh_vivero` / `costurero_jovita` | zona / interact ×1 | (3258,2914) | la Regadera, las casas maceta y los talleres; `hvs1`; `chancha_alcancia`, `vizcacha_cuevera` |
| `vh_almacigos` / `hueco_suelto` | zona / interact ×4 | (3372,2950) | las camas de repique; `hv1`: 3 `bejin_hinchado`; además `almaciguera_inquieta`, `manzana_agusanada` |
| `vh_invernadero` / `raiz_madre` | zona / interact ×1 | (3276,2758) | el Invernadero Grande, la mitad que quedó; `hv1`; `nepente_goloso`, `floripondio_ronco`, `picaflor_sacabocado` |
| `vh_cerraduras` / `ojo_cerradura` / `cerradura_grande` | zona / interact ×4 / ×1 | (3168,2966) | el huerto en abanico y la garita candado; `hv2`; `hvs1`: 2 `horma_ratonera`; además `tucan_podador`, `chancha_alcancia` |
| `vh_ojalera` / `puntada_ojal` | zona / interact ×3 | (3100,2750) | el sobretodo del gigante y los bastidores; `hv3`; `perforadora_mordedora`, `migala_tapadera`, `picaflor_sacabocado` |
| `vh_hoyo` / `remedio_tirado` / `medida_hoyo` / `brocal_nuevo` / `boca_hoyo` | zona / interact ×3 / ×1 / ×3 / ×1 | (3390,2692) | el Hoyo Madre; `hv2`; `hv3`: 1 `hortelana_mayor`; además `jardinero_sin_cara`, `lamprea_flotante`, `remolino_podas` |
| `vh_brocales` / `piedra_prestada` | zona / interact ×5 | (3534,2722) | el potrero de los pozos secos; `hv3`; `brocal_errante`, `lamprea_flotante`, `vizcacha_cuevera` |
| `vh_tapones` / `tapon_grande` | zona / interact ×1 | (3474,2962) | alcornoques y el Tapón con ruedas; `hv2`: 4 `carpintero_taladro`; `hvs2`: madera; además `horma_ratonera`, `jardinero_sin_cara` |
| `vh_compostera` / `llave_perdida` | zona / interact ×1 | (3104,2884) | los cajones de huecos fallados; `hvs1`; `remolino_podas`, `manzana_agusanada`, `bejin_hinchado` |
| `vh_canas` / `cana_muda` / `nota_alma` | zona / interact ×3 / ×1 | (3236,2644) | el órgano de diecisiete cañas; `hvs2`: 4 `bicho_canuto`; además `quena_enroscada`, `tucan_podador` |
| `bernarda` `jovita` `evelio` `ovidio` `pancracio` | NPC | `vh_vivero` ×3, `vh_tapones`, `vh_cerraduras` | dan `hv3`; cierre de `hv2`; `hv1` y `hvs2`; `hv2` y cierre de `hv3`; `hvs1` |
| `parada_bernarda1` `parada_bernarda2` `parada_bernarda3` `parada_bernarda4` `parada_bernarda5` `parada_jovita1` `parada_jovita2` `parada_jovita3` `parada_jovita4` `parada_jovita5` `parada_evelio1` `parada_evelio2` `parada_evelio3` `parada_evelio4` `parada_evelio5` `parada_ovidio1` `parada_ovidio2` `parada_ovidio3` `parada_ovidio4` `parada_ovidio5` `parada_pancracio1` `parada_pancracio2` `parada_pancracio3` `parada_pancracio4` `parada_pancracio5` | spot de rutina | donde vive cada uno | |

## La Andariega (Desierto de Cristal)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 2048…2560, z 1024…1536. La ciudad amurallada del Desierto: cada noche cada vecino saca un ladrillo de atrás y lo pone adelante, y hace 211 años que camina en círculo sin saberlo. Veinte criaturas con cuerpo armado en código (`src/enemies/andariega/cuerpo_andariega.gd`) y golpes `mudanza` (`mudanza.gd`), cada uno con su `fx`: la marca de tiza camina y no lastima; pega solo donde se detiene y se pone color ladrillo. Flag final `andariega_vuelta_entera`, que cambia la charla de los cinco vecinos; `an3_la_vuelta_entera` tiene decisión (`quedarse` o `mar`). `ans1` y `ans2` tienen charla aparte si se empiezan con la historia ya terminada. Sueltas por la región: `jerbo_balde`, `fenec_teja`, `hiena_escombro`, `suricata_nivel`, `saltamontes_escuadra`, `tero_estaca`, `cardon_maceta`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `an_ciudad` / `cimiento_viejo` / `hilada_nueva` / `carretel` / `punta_cordel` | zona / interact ×3 / ×1 / ×1 / ×1 | (2156,1456) | en el lecho de una laguna seca: murallas, Barrio de Adelante, plaza y Barrio de Atrás; `an1`, `an2`, `an3`; `hiena_escombro`, `fenec_teja`, `suricata_nivel`, `jerbo_balde` |
| `an_primera` / `vara_puerta` / `ladrillo_fundadora` | zona / interact ×3 / ×1 | (2104,1360) | la Primera Plaza; `an2`; `an3`: 1 `capataz_primero`; además `peon_arena`, `jerbo_balde` |
| `an_rastro` / `ladrillo_marcado` | zona / interact ×5 | (2330,1436) | el Rastro; `an1`: 4 `hiena_escombro`; además `muro_rezagado`, `dromedario_azotea` |
| `an_cementerio` / `tumba_amaranta` | zona / interact ×1 | (2438,1504) | los Quietos; `an3`; `fuente_cansada`, `peon_arena`, `termita_viga` |
| `an_quedada` / `vereda_quiteria` | zona / interact ×1 | (2534,1402) | Calle Larga 14, la casa que no se mudó; `ans1`; `cardon_maceta`, `fenec_teja` |
| `an_mar` / `libro_muelle` | zona / interact ×1 | (2502,1310) | el Mar de Mentira, con faro y olas de tabla; `an3`; `jerbo_balde`, `fuente_cansada`, `termita_viga` |
| `an_trastos` / `trasto_ajeno` / `mecedora_buena` | zona / interact ×3 / ×1 | (2330,1100) | la Loma de los Trastos; `ans1`: 3 `mecedora_dejada`; `ans2`: madera; además `cardon_maceta`, `termita_viga` |
| `an_corte` / `greda_buena` | zona / interact ×3 | (2360,1308) | el Barrial; `ans2`: 3 `lombriz_desague`; además `hormiguero_rodillo`, `zaranda_hambrienta` |
| `an_horno` / `nido_hornero` / `ladrillo_pisado` | zona / interact ×1 / ×3 | (2276,1254) | el Horno Viejo; `ans2`; `hornero_nido`, `cal_viva`, `batea_revuelta` |
| `an_cordel` / `estaca_cordel` / `mira_curva` | zona / interact ×4 / ×1 | (2076,1254) | el Tendido; `an2`: 4 `tero_estaca`; además `saltamontes_escuadra`, `suricata_nivel` |
| `eduviges` `meliton` `transito` `quiteria` `rosendo` | NPC | `an_ciudad` ×3, `an_quedada`, `an_horno` | dan `an1` y `an3`, `an2`, cierre de `an3`, `ans1`, `ans2` |
| `parada_eduviges1` `parada_eduviges2` `parada_eduviges3` `parada_eduviges4` `parada_meliton1` `parada_meliton2` `parada_meliton3` `parada_meliton4` `parada_transito1` `parada_transito2` `parada_transito3` `parada_transito4` `parada_transito5` `parada_quiteria1` `parada_quiteria2` `parada_quiteria3` `parada_quiteria4` `parada_quiteria5` `parada_rosendo1` `parada_rosendo2` `parada_rosendo3` `parada_rosendo4` `parada_rosendo5` | spot de rutina | donde vive cada uno | |

## El Hielo Prometido (Cordillera)
Lugares en `Mundo.FIJOS`, bloque de 2 × 2 sectores, x 768…1280, z 768…1280. Un pueblo de cortadores de hielo que manda cien barras por verano a un lazareto que cerró hace treinta años. Veinte criaturas con cuerpo armado en código (`src/enemies/hielo/cuerpo_hielo.gd`) y golpes `helada` (`helada.gd`), cada uno con su `fx`: el piso se escarcha por turnos, se descongela por turnos, y al crujir solo pega lo que sigue blanco. Flag final `fiebre_terminada`, que cambia la charla de los cinco vecinos; `hp3_fiebre_terminada` tiene decisión (`laguna` o `convidar`). `hps1` y `hps2` tienen charla aparte si se empiezan con la historia ya terminada. Sueltas por la región: `flamenco_termometro`, `abejorro_granizo`, `foca_barril`, `oso_escarchero`, `langostino_pica`, `alce_serrador`.

| id | tipo | (x,z) | uso |
|---|---|---|---|
| `hp_pueblo` / `remito` / `ultima_carga` | zona / interact ×3 / ×1 | (886,988) | muelle de carga, oficina de tres paredes y puesto de helados; `hp2`, `hp3`; `pinguino_sifon`, `flamenco_termometro` |
| `hp_camara` / `fila_nevera` | zona / interact ×4 | (1072,994) | la Nevera Grande; `hp1`; `oso_escarchero`, `langostino_pica`, `repartidor_vacio` |
| `hp_laguna` / `barra_cortada` | zona / interact ×3 | (934,1120) | el Corte; `hp1`: 3 `alce_serrador`; además `narval_punzon`, `foca_barril` |
| `hp_tranquera` | zona | (1054,1110) | la Tranquera Abierta, campamento de Bautista; `abejorro_granizo`, `barquillo_zancudo` |
| `hp_lazareto` / `marca_altura` | zona / interact ×1 | (1084,1216) | el Lazareto del Bajo; `hp3`; `bolsa_fiebre`, `dama_compresas`, `frasco_tos`; hierba |
| `hp_aserrin` / `cucharita_perdida` | zona / interact ×5 | (820,1120) | el Monte de Aserrín; `hps2`: 3 `armino_aserrin`; además `pangolin_rallador`, `sorbetera_loca` |
| `hp_postres` / `molde_postre` | zona / interact ×3 | (872,1230) | la Mesa Helada; `hps1`: 4 `gloton_granizado`; además `budin_temblon`; hierba |
| `hp_termometro` / `termometro_mayor` | zona / interact ×1 | (1216,802) | el Termómetro Mayor; `hps2`; `flamenco_termometro`, `abejorro_granizo` |
| `hp_posta` / `huella_carro` | zona / interact ×4 | (1162,934) | la Parada del Carrero; `hp2`; `barquillo_zancudo`, `pinguino_sifon` |
| `hp_barranco` / `carta_lazareto` | zona / interact ×1 | (1222,1078) | el Barranco de los Cajones; `hp2`: 3 `carro_hielero`; `hp3`: 2 `mamut_nevera`; además `oso_escarchero` |
| `ildefonsa` `romulo` `hipolita` `telesforo` `bautista` | NPC | `hp_pueblo` ×3, `hp_posta`, `hp_tranquera` | dan `hp1`, `hp2`, `hps1`, `hp3`, `hps2` |
| `parada_ildefonsa1` `parada_ildefonsa2` `parada_ildefonsa3` `parada_ildefonsa4` `parada_romulo1` `parada_romulo2` `parada_romulo3` `parada_romulo4` `parada_hipolita1` `parada_hipolita2` `parada_hipolita3` `parada_hipolita4` `parada_telesforo1` `parada_telesforo2` `parada_telesforo3` `parada_telesforo4` `parada_bautista1` `parada_bautista2` `parada_bautista3` `parada_bautista4` | spot de rutina | donde vive cada uno | |

## La Aduana del Olvido (Dimensión del Vacío)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `ao_sello` / `pera_mordida` / `accion_ao_rastro` | zona / interact ×3 / ×1 | (1344,3392) | Garita del Lacre, `ao_rastro`: 3 `lebrel_lacre`; además `pasaporte_alado`, `mosca_rubrica` |
| `ao_llaves` / `llave_suelta` / `accion_ao_caja` | zona / interact ×4 / ×1 | (1600,3392) | Consigna de las Mil Llaves, `ao_caja`: 2 `ordenador_llaves`; además `candado_sordo`, `valija_viuda` |
| `ao_juicio` / `accion_ao_fallo` | zona / interact | (1728,3520) | Tribunal de Nadie, `ao_fallo`: 3 `testigo_hueco`, 1 `prefecto_nadie`; además `ujier_pliegue` |
| `ao_sastre` / `accion_ao_forro` | zona / interact | (1344,3648) | Taller del Forro, `ao_forro`: 2 `canilla_hueso`; además `sastre_bolsillo` |
| `ao_discos` / `accion_ao_surco` | zona / interact | (1600,3648) | Fonoteca de las Partidas, `ao_surco`: 2 `gramofono_ciego`; además `polilla_vinilo` |
| `ao_canal` / `ao_tinta` | zona / interact | (1472,3392) | Canal del Tintero, `ao_rastro`; `aguatero_tinta`, `cangrejo_sellos`, `mosca_rubrica` |
| `ao_anden` / `senal_anden` / `ao_musica` | zona / interact ×3 / ×1 | (1472,3776) | Andén sin Tren, `ao_surco`: 2 `farol_ausentes`; además `valija_viuda` |
| `ao_paso` / `ao_cruce` | zona / interact | (1344,3520) | Paso de los Arrepentidos, `ao_caja`; `torniquete_vivo`, `pasaporte_alado` |
| `ao_indice` / `ao_ficha` | zona / interact | (1600,3520) | Índice de Nidos, `ao_caja`; `buho_indice`, `polilla_vinilo`, `cangrejo_sellos` |
| `ao_horno` / `ao_quema` | zona / interact ×3 | (1728,3648) | Horno de las Actas, `ao_fallo`; `salamandra_folio`, `mosca_rubrica` |
| `ao_perchas` / `ao_abrigo` | zona / interact ×3 | (1472,3648) | Perchero de Invierno, `ao_forro`: 4 `boton_equipaje`; además `sastre_bolsillo` |
| `ao_patio` | zona | (1472,3520) | La Aduana del Olvido: cinco cuartos, comedor y ventanilla |
| `dalia` `edgar` `felisa` `omar` `rita` | NPC | `ao_patio` | dan `ao_rastro`, `ao_caja`, `ao_fallo`, `ao_forro`, `ao_surco`; Edgar lee el número en `ao_rastro` (`charla_ao_sello`), Omar y Rita declaran en `ao_fallo` (`charla_ao_testimonio`, marcas `ao_testimonio_omar` y `ao_testimonio_rita`) |
| `ao_dalia1` `ao_dalia2` `ao_edgar1` `ao_edgar2` `ao_felisa1` `ao_felisa2` `ao_omar1` `ao_omar2` `ao_rita1` `ao_rita2` `ao_mesa1` `ao_mesa2` `ao_mesa3` `ao_mesa4` `ao_mesa5` `ao_olla` `ao_campana` `ao_puerta` `ao_pozo` | spot de rutina | `ao_patio` | |

## La Corona de Escoria (Tierras Calcinadas)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `ce_sonda` | zona | (3392,-2880) | Sismógrafo de Hueso · grillo_sonda, mantis_caldera, perro_pumita |
| `ce_valvula` | zona | (3648,-3008) | Válvula del Carnero · carnero_tapon, molino_azufre, caracol_toba |
| `ce_puerta` | zona | (3648,-2880) | Puerta de los Fieles · alabardero_rojo, regente_colada, mascara_escoria |
| `ce_puente` | zona | (3520,-2752) | Puente de las Cargas · hormiga_clavo, grua_febril |
| `ce_corona` | zona | (3520,-2880) | La Corona de Escoria ·  |
| `violeta` | vecino | La Corona de Escoria | `ce_violeta1`, `ce_violeta2`, `ce_temblor`, `accion_ce_temblor`, `charla_ce_violeta` |
| `isaac` | vecino | La Corona de Escoria | `ce_isaac1`, `ce_isaac2`, `ce_presion`, `accion_ce_presion`, `charla_ce_isaac` |
| `ada` | vecino | La Corona de Escoria | `ce_ada1`, `ce_ada2`, `ce_salida`, `accion_ce_salida`, `charla_ce_ada` |
| `silvio` | vecino | La Corona de Escoria | `ce_silvio1`, `ce_silvio2`, `ce_carga`, `accion_ce_carga`, `charla_ce_silvio` |
| `iris` | vecino | La Corona de Escoria | `ce_iris1`, `ce_iris2`, `ce_vuelo`, `accion_ce_vuelo`, `charla_ce_iris` |
| `ce_senales` | zona | (3392,-2752) | Patio de Señales · cobra_humo, cometa_carbon |
| `ce_mina` | zona | (3392,-3008) | Mina de Oro Falso · cabra_pirita, erizo_bomba |
| `ce_pirita` | interacción | Mina de Oro Falso | Raspá la veta |
| `ce_chimenea` | zona | (3520,-3008) | Chimenea de Guardia · buitre_yesca |
| `ce_pulso` | interacción | Chimenea de Guardia | Apoyá la vara |
| `ce_fosa` | zona | (3520,-2624) | Fosa del Capataz · pala_huerfana |
| `ce_chapa` | interacción | Fosa del Capataz | Enterrá la chapa |
| `ce_torre` | zona | (3776,-2880) | Atalaya del Relevo · torre_latido |
| `ce_corte` | interacción | Atalaya del Relevo | Seccioná la cuerda |
| `ce_filtro` | zona | (3648,-2752) | Cañaveral de Piedra · junco_basaltico |
| `ce_aire` | interacción | Cañaveral de Piedra | Limpiá el filtro |
| `ce_pozos` | zona | (3776,-2752) | Pozos de Vuelo · raya_termica |
| `ce_hilo` | interacción | Pozos de Vuelo | Soltá la cometa |
| `ce_alto` | interacción | La Corona | campana a 24 m de altura |

## El Colmenar de las Viudas (Valle de Ceniza)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `cv_cajon` | zona | (-3008,-832) | Cajones del Luto · obrera_luto, taladro_miel, zangano_ciego |
| `cv_velas` | zona | (-2880,-960) | Cerería de la Mecha Corta · topillo_mecha, cirio_tuerto, pinza_pabilo |
| `cv_panal` | zona | (-2624,-832) | Panal de las Ausencias · dama_alveolo, madre_operculo, larva_reliquia |
| `cv_olmo` | zona | (-2880,-704) | Olmo de los Anillos · urraca_alianza, nido_errante |
| `cv_plaza` | zona | (-2880,-832) | El Colmenar de las Viudas ·  |
| `selma` | vecino | El Colmenar de las Viudas | `cv_selma1`, `cv_selma2`, `cv_cera`, `accion_cv_cera`, `charla_cv_selma` |
| `elvira` | vecino | El Colmenar de las Viudas | `cv_elvira1`, `cv_elvira2`, `cv_luz`, `accion_cv_luz`, `charla_cv_elvira` |
| `nora` | vecino | El Colmenar de las Viudas | `cv_nora1`, `cv_nora2`, `cv_canto`, `accion_cv_canto`, `charla_cv_nora` |
| `flavio` | vecino | El Colmenar de las Viudas | `cv_flavio1`, `cv_flavio2`, `cv_aro`, `accion_cv_aro`, `charla_cv_flavio` |
| `delia` | vecino | El Colmenar de las Viudas | `cv_delia1`, `cv_delia2`, `cv_cardo`, `accion_cv_cardo`, `charla_cv_delia` |
| `cv_cardal` | zona | (-2752,-704) | Cardal de los Gritos · cardo_mudo, oruga_tul |
| `cv_prensa` | zona | (-3008,-960) | Prensa de la Primera Miel · sapo_melaza, azucarillo |
| `cv_muestra` | interacción | Prensa de la Primera Miel | Recogé el primer goteo |
| `cv_humo` | zona | (-2752,-960) | Patio de los Ahumadores · vencejo_ceniza |
| `cv_ahumar` | interacción | Patio de los Ahumadores | Acercá la miel al humo |
| `cv_tul` | zona | (-2880,-576) | Tendal de los Velos · huso_polen |
| `cv_diente` | interacción | Tendal de los Velos | Revisá el bordado |
| `cv_frasco` | zona | (-2752,-832) | Galería de los Frascos · tapon_corchero |
| `cv_guardar` | interacción | Galería de los Frascos | Tapá el frasco |
| `cv_brezo` | zona | (-2624,-704) | Bancal del Brezo · liebre_brezo |
| `cv_liberar` | interacción | Bancal del Brezo | Destapá el frasco |
| `cv_risa` | interacción | Bancal del Brezo | Sacudí el peine |
| `cv_careta` | zona | (-3008,-704) | Taller de Caretas · escudo_apicola |
| `cv_mascara` | interacción | Taller de Caretas | Tomá una careta |

## La Imprenta del Revés (Ciudad de las Agujas)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `ir_quiosco` | zona | (-960,2368) | Quiosco del Madrugador · rata_gaceta, rodillo_chico, letra_fugitiva |
| `ir_censura` | zona | (-704,2496) | Oficina de Tachas · censor_bizco, plumin_viudo, escarabajo_tipo |
| `ir_rotativa` | zona | (-576,2624) | Rotativa del Espejo · celador_galera, editor_espejo, guillotina_papel |
| `ir_anuncios` | zona | (-960,2624) | Plazoleta de Alquileres · gorrion_anuncio, poste_pregon |
| `ir_patio` | zona | (-832,2496) | La Imprenta del Revés ·  |
| `olga` | vecino | La Imprenta del Revés | `ir_olga1`, `ir_olga2`, `ir_edicion`, `accion_ir_edicion`, `charla_ir_olga` |
| `teo` | vecino | La Imprenta del Revés | `ir_teo1`, `ir_teo2`, `ir_coma`, `accion_ir_coma`, `charla_ir_teo` |
| `ursula` | vecino | La Imprenta del Revés | `ir_ursula1`, `ir_ursula2`, `ir_tirada`, `accion_ir_tirada`, `charla_ir_ursula` |
| `abdon` | vecino | La Imprenta del Revés | `ir_abdon1`, `ir_abdon2`, `ir_cuarto`, `accion_ir_cuarto`, `charla_ir_abdon` |
| `odila` | vecino | La Imprenta del Revés | `ir_odila1`, `ir_odila2`, `ir_novela`, `accion_ir_novela`, `charla_ir_odila` |
| `ir_tinas` | zona | (-704,2752) | Tinas de Tinta · lagartija_tinta, calamar_prensa |
| `ir_secado` | zona | (-832,2368) | Secadero de Cartas · abanico_cartas, sapo_secante |
| `ir_secar` | interacción | Secadero de Cartas | Tendé el ejemplar |
| `ir_lomos` | zona | (-960,2496) | Encuadernación del Puente · gusano_lomo |
| `ir_coser` | interacción | Encuadernación del Puente | Pasá la aguja por el lomo |
| `ir_placas` | zona | (-960,2752) | Galería de Negativos · arana_fotograbado |
| `ir_foto` | interacción | Galería de Negativos | Revelá el negativo |
| `ir_lupa` | zona | (-704,2368) | Torre de Lectura · lupa_marchante |
| `ir_leer` | interacción | Torre de Lectura | Leé la marca de agua |
| `ir_comas` | zona | (-704,2624) | Caja de los Signos · diablillo_coma |
| `ir_signo` | interacción | Caja de los Signos | Sacá la coma |
| `ir_cierre` | zona | (-832,2624) | Campanario del Reparto · campana_cierre |
| `ir_tocar` | interacción | Campanario del Reparto | Tirá de la soga |

## El Faro de las Ballenas (Reino Sumergido)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `fb_oido` | zona | (-2752,3008) | Escucha del Oeste · arenque_badajo, vieira_oido, caracola_fuelle |
| `fb_boyas` | zona | (-2496,2880) | Boya de los Tres Nudos · rata_boya, pulpo_morse, sierra_quilla |
| `fb_varadero` | zona | (-2368,3136) | Varadero del Silbato · buzo_campana, patron_varadero, tiburon_remache |
| `fb_socorro` | zona | (-2752,3264) | Caseta de Socorro · gaviota_naufragio, barril_andante |
| `fb_faro` | zona | (-2624,3008) | El Faro de las Ballenas ·  |
| `sira` | vecino | El Faro de las Ballenas | `fb_sira1`, `fb_sira2`, `fb_oido`, `accion_fb_oido`, `charla_fb_sira` |
| `mateo` | vecino | El Faro de las Ballenas | `fb_mateo1`, `fb_mateo2`, `fb_cabo`, `accion_fb_cabo`, `charla_fb_mateo` |
| `noemi` | vecino | El Faro de las Ballenas | `fb_noemi1`, `fb_noemi2`, `fb_rumbo`, `accion_fb_rumbo`, `charla_fb_noemi` |
| `raul` | vecino | El Faro de las Ballenas | `fb_raul1`, `fb_raul2`, `fb_caja`, `accion_fb_caja`, `charla_fb_raul` |
| `ema` | vecino | El Faro de las Ballenas | `fb_ema1`, `fb_ema2`, `fb_boton`, `accion_fb_boton`, `charla_fb_ema` |
| `fb_coral` | zona | (-2496,3264) | Jardín de Botones · anemona_coralina, caballito_marfil |
| `fb_cabos` | zona | (-2624,2880) | Cordelería del Estrecho · langosta_cuerda, manta_aceite |
| `fb_soga` | interacción | Cordelería del Estrecho | Desenrollá un cabo |
| `fb_carta` | zona | (-2624,3136) | Mesa de Derrotas · estrella_piloto |
| `fb_mapa` | interacción | Mesa de Derrotas | Trazá la ruta |
| `fb_luz` | zona | (-2752,3136) | Almacén de Mechas · pez_candela |
| `fb_mecha` | interacción | Almacén de Mechas | Tomá la última mecha |
| `fb_tono` | zona | (-2496,3008) | Afinador de Bajamar · medusa_diapason |
| `fb_afinar` | interacción | Afinador de Bajamar | Afiná la bocina |
| `fb_vela` | zona | (-2368,3264) | Dique de Nácar · ostra_velero |
| `fb_nacar` | interacción | Dique de Nácar | Probá el botón |
| `fb_timon` | zona | (-2624,3264) | Muelle del Regreso · cangrejo_timon |
| `fb_respuesta` | interacción | Muelle del Regreso | Dejá tu respuesta |

## La Cantera de los Violines (Cordillera de Cristal)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `lv_veta` | zona | (1344,960) | Frente de las Vetas · topo_clavija, polilla_resina, cortador_veta |
| `lv_torno` | zona | (1472,832) | Torno del Segundo Turno · mula_traste, grillo_crin, polea_rapaz |
| `lv_foso` | zona | (1728,1088) | Foso del Director · peon_cuarzo, maestro_tallon, atril_huesudo |
| `lv_barniz` | zona | (1472,1216) | Fogón de Laca · liron_caja, escoria_barniz |
| `lv_cantera` | zona | (1472,960) | La Cantera de los Violines ·  |
| `amalia` | vecino | La Cantera de los Violines | `lv_amalia1`, `lv_amalia2`, `lv_molde`, `accion_lv_molde`, `charla_lv_amalia` |
| `roque` | vecino | La Cantera de los Violines | `lv_roque1`, `lv_roque2`, `lv_turno`, `accion_lv_turno`, `charla_lv_roque` |
| `hilda` | vecino | La Cantera de los Violines | `lv_hilda1`, `lv_hilda2`, `lv_bis`, `accion_lv_bis`, `charla_lv_hilda` |
| `oscar` | vecino | La Cantera de los Violines | `lv_oscar1`, `lv_oscar2`, `lv_laca`, `accion_lv_laca`, `charla_lv_oscar` |
| `basilia` | vecino | La Cantera de los Violines | `lv_basilia1`, `lv_basilia2`, `lv_dedos`, `accion_lv_dedos`, `charla_lv_basilia` |
| `lv_dedal` | zona | (1728,832) | Nidal de Plata · urraca_dedal, cabra_voluta |
| `lv_arce` | zona | (1344,1088) | Secadero de Arce · oruga_viruta, zorro_alma |
| `lv_molde_arce` | interacción | Secadero de Arce | Superponé el papel |
| `lv_sierra` | zona | (1600,1088) | Patio del Serrucho · espejo_sierra |
| `lv_tiza` | zona | (1600,960) | Pizarra de Cortes · rana_tiza |
| `lv_lista` | interacción | Pizarra de Cortes | Leé la pizarra |
| `lv_prensa` | zona | (1600,832) | Prensa Alta · buitre_prensa |
| `lv_ajuste` | interacción | Prensa Alta | Ajustá el dedal |
| `lv_caja` | zona | (1728,1216) | Depósito de Estuches · duende_bisagra |
| `lv_mancha` | interacción | Depósito de Estuches | Compará la mancha |
| `lv_puente` | zona | (1472,1088) | Puente de las Cuatro Cuerdas · ciervo_puente |
| `lv_desarmar` | interacción | Puente de las Cuatro Cuerdas | Soltá las clavijas |

## El Lavadero de Nubes (Archipiélago Celestial)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `ln_anil` | zona | (-832,3392) | Pileta de Añil · caracol_jabon, colibri_tinte, sapo_tacho |
| `ln_pinzas` | zona | (-576,3392) | Tendal de las Garzas · percha_garza, raton_pinza, tijera_viento |
| `ln_plancha` | zona | (-576,3776) | Casa de la Plancha Real · perro_almidon, planchador_real, cuello_duro |
| `ln_lana` | zona | (-816,3488) | Peinadero de Lana · lana_erizada, urraca_hebilla |
| `ln_lavadero` | zona | (-704,3520) | El Lavadero de Nubes ·  |
| `lila` | vecino | El Lavadero de Nubes | `ln_lila1`, `ln_lila2`, `ln_azul`, `accion_ln_azul`, `charla_ln_lila` |
| `gaston` | vecino | El Lavadero de Nubes | `ln_gaston1`, `ln_gaston2`, `ln_pedido`, `accion_ln_pedido`, `charla_ln_gaston` |
| `enriqueta` | vecino | El Lavadero de Nubes | `ln_enriqueta1`, `ln_enriqueta2`, `ln_lluvia`, `accion_ln_lluvia`, `charla_ln_enriqueta` |
| `rodolfo` | vecino | El Lavadero de Nubes | `ln_rodolfo1`, `ln_rodolfo2`, `ln_colcha`, `accion_ln_colcha`, `charla_ln_rodolfo` |
| `melina` | vecino | El Lavadero de Nubes | `ln_melina1`, `ln_melina2`, `ln_pulso`, `accion_ln_pulso`, `charla_ln_melina` |
| `ln_manga` | zona | (-576,3648) | Taller de Puños · pez_manga, gato_cesto |
| `ln_sal` | zona | (-704,3392) | Patio de Sal · mariposa_sal, escoba_lluvia |
| `ln_prueba` | interacción | Patio de Sal | Aplicá la sal |
| `ln_hielo` | zona | (-704,3776) | Depósito de Granizo · bolsa_granizo |
| `ln_abrir` | interacción | Depósito de Granizo | Abrí el saco |
| `ln_vaho` | zona | (-576,3520) | Conducto de Vaho · molinete_vaho |
| `ln_cerrar` | interacción | Conducto de Vaho | Cerrá el escape |
| `ln_hilo` | zona | (-704,3648) | Zurcidero · comadreja_hilo |
| `ln_direccion` | interacción | Zurcidero | Retirá la dirección |
| `ln_mantel` | zona | (-960,3776) | Tendal de la Otra Orilla · mantel_fugitivo |
| `ln_trebol` | interacción | Tendal de la Otra Orilla | Compará los tréboles |
| `ln_rayo` | zona | (-816,3776) | Probador del Rayo · maniqui_rayo |

## Los Hornos de Junco (Marjal de los Ecos)

| ID | Tipo | (x,z) | Uso |
|---|---|---|---|
| `hj_greda` | zona | (-1360,304) | Barranca de Greda · babosa_engobe, libelula_torno, pez_sello |
| `hj_pozo` | zona | (-1088,304) | Pozo de los Sellos · ciguenal_barro, cuis_molde, cangrejo_asa |
| `hj_horno` | zona | (-1192,672) | Horno de las Copias · larva_humero, alfarero_ciego, tinaja_cienpies |
| `hj_nido` | zona | (-1472,560) | Brasero del Pato · pato_tizne, rana_ocho |
| `hj_junco` | zona | (-1472,432) | Los Hornos de Junco · caserío alfarero |
| `magda` | vecino | Los Hornos de Junco | `hj_magda1`, `hj_magda2`, `hj_palma`, `accion_hj_palma`, `charla_hj_magda` |
| `hector` | vecino | Los Hornos de Junco | `hj_hector1`, `hj_hector2`, `hj_balde`, `accion_hj_balde`, `charla_hj_hector` |
| `gilda` | vecino | Los Hornos de Junco | `hj_gilda1`, `hj_gilda2`, `hj_rostro`, `accion_hj_rostro`, `charla_hj_gilda` |
| `domingo` | vecino | Los Hornos de Junco | `hj_domingo1`, `hj_domingo2`, `hj_huevo`, `accion_hj_huevo`, `charla_hj_domingo` |
| `ximena` | vecino | Los Hornos de Junco | `hj_ximena1`, `hj_ximena2`, `hj_farol`, `accion_hj_farol`, `charla_hj_ximena` |
| `hj_azul` | zona | (-1096,544) | Casa del Azul · polilla_sarmiento, ratona_esmalte |
| `hj_semilla` | zona | (-1496,304) | Patio de Macetas · maceta_mandibula, aguila_crisol |
| `hj_silbo` | zona | (-1224,304) | Secadero de Ocarinas · escarabajo_silbo |
| `hj_ocarina` | interacción | Secadero de Ocarinas | Probá la ocarina |
| `hj_hilo` | zona | (-1360,432) | Torno del Canal · garza_alambre |
| `hj_girar` | interacción | Torno del Canal | Calzá la placa |
| `hj_luz` | zona | (-1360,560) | Patio de Faroles · jarra_luciernaga |
| `hj_mecha` | interacción | Patio de Faroles | Probá la luz |
| `hj_fuelle` | zona | (-1088,432) | Sala de Soplado · nutria_fuelle |
| `hj_aire` | interacción | Sala de Soplado | Aflojá el fuelle |
| `hj_sauce` | zona | (-1360,672) | Tejar del Sauce · sauce_tejas |
| `hj_teja` | interacción | Tejar del Sauce | Buscá al pollito |

## Observatorio de la Nieve Roja

| ID | Tipo | Lugar | Acción |
|---|---|---|---|
| `nr_cielo` | zona | (-588,-2852) | Observatorio de la Nieve Roja |
| `nr_criba` | zona | (-720,-2908) | Criba del Oeste |
| `nr_polvo0` | interacción | Criba del Oeste | Sacudí la criba |
| `nr_aguja` | zona | (-472,-2856) | Aguja de Cobre |
| `nr_polvo1` | interacción | Aguja de Cobre | Probá la aguja |
| `nr_vidrio` | zona | (-420,-2980) | Vidriería Polar |
| `nr_lente1` | interacción | Vidriería Polar | Retirá la lente |
| `nr_foco` | zona | (-548,-2980) | Foco del Norte |
| `nr_lente2` | interacción | Foco del Norte | Encajá la lente |
| `nr_techo` | zona | (-292,-2908) | Techo del Mundo |
| `nr_faro0` | interacción | Techo del Mundo | Leé el código |
| `nr_nudo` | zona | (-568,-2732) | Nudo de Rescate |
| `nr_soga1` | interacción | Nudo de Rescate | Desatá el cabo |
| `nr_taza` | zona | (-420,-2732) | La Última Taza |
| `nr_te0` | interacción | La Última Taza | Recogé la taza |
| `nr_plazoleta` | zona | (-316,-2728) | Plaza de los Grados |
| `nr_pozo` | zona | (-560,-2628) | Pozo de Luz |
| `nr_te1` | interacción | Pozo de Luz | Llená la taza |
| `nr_escala` | zona | (-456,-2628) | Escala Sorda |
| `nr_eje` | zona | (-684,-2604) | Eje de la Noche |
| `nr_faro2` | interacción | Eje de la Noche | Cerrá el obturador tres veces |
| `elva` | vecino | `nr_elva1`, `nr_elva2` | `nr_polvo`, `charla_nr_elva` |
| `sixto` | vecino | `nr_sixto1`, `nr_sixto2` | `nr_lente`, `charla_nr_sixto` |
| `ilda` | vecino | `nr_ilda1`, `nr_ilda2` | `nr_faro`, `charla_nr_ilda` |
| `edmundo` | vecino | `nr_edmundo1`, `nr_edmundo2` | `nr_soga`, `charla_nr_edmundo` |
| `silvina` | vecino | `nr_silvina1`, `nr_silvina2` | `nr_te`, `charla_nr_silvina` |
