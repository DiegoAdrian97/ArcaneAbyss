# 02 · Arte: dirección, nombres y presupuestos

## Dirección
Fantasía oscura estilizada, NO fotorrealista (GDD 12). Formas grandes y claras, proporciones algo exageradas, cantos biselados y gastados, superficies "pintadas a mano": masas de valor amplias, filo claro, cavidad oscura; poco ruido fino. Entorno apagado (saturación < 0.30, valor 0.15–0.55); la magia es lo único saturado. Prohibido aspecto "low-poly de juguete" y prohibido gris plano de prototipo.
Neutros: piedra `5b5a58 6f6a63 45474a`, madera `4a3a2c 6a5440`, musgo `4b5433`, tierra `3f352b`, ceniza `77726c`, hueso `b8ab8e`, hierro `3d4046`, bronce `7a5c34`.
Elementos: fuego `ff7a1a` · hielo `4fe3ff` · electricidad `a56bff` · oscuridad `6a1fb0` · arcano `ff2fb3` · gravedad `3a3cff`. Cada uno con FORMA propia: lenguas de llama / esquirlas facetadas / quebrada en zigzag / humo con zarcillos / círculos y glifos geométricos / anillos y lente que deforma con escombros en órbita.
Rarezas: común `b9b4a8` · mágico `5a8dff` · raro `f2d04e` · legendario `ff8a2a` · mítico `e0335a`.

## Convenciones
Metros. En Godot: Y arriba, frente = −Z, pivote en el centro de la BASE (muros: centro de la base del tramo). Aplicar transformaciones. GLB con materiales vacíos cuyo NOMBRE es el del material compartido (el juego los reemplaza). UV de entorno por proyección de caja: **1 unidad UV = 2 m** (roca: 4 m). Colores de vértice (COLOR_0): R = oclusión horneada (1 = libre), G = máscara de musgo/nieve/ceniza, B = desgaste de canto, A = peso de viento (0 en lo rígido). Colisión: malla extra con sufijo `-colonly` (cajas/convexas simples) o `-convcolonly`.
Muros, pisos y torres cercanos se MODELAN bloque a bloque (cada bloque con bisel y leve desorden) usando `piedra_tallada`; los sets con patrón (`piedra_sillar`, `piedra_rustica`…) son para superficies grandes o lejanas. Igual con madera: tablas y vigas modeladas con `madera_viga`.
Generadores en `tools/arte/` (Python: `/home/claude/tools/bl/bin/python`, bpy 5.3.1, numpy; C con gcc para lazos por píxel). Reproducibles con un comando. Helpers comunes en `tools/arte/lib/`.

## Texturas PBR → `assets/textures/pbr/<set>_{albedo,normal,orm}.png`
Tileables perfectas. Normal OpenGL (Y+). ORM: R AO, G rugosidad, B metal (en sets de terreno B = ALTURA). 2048 px (★) o 1024.
Construcción: `piedra_tallada★`(superficie de un bloque, SIN juntas: va sobre bloques modelados) `piedra_sillar★ piedra_rustica★ losa★ adoquin★ roca★ madera_tabla★ madera_viga corteza corteza_muerta teja paja revoque hierro bronce oro cuero tela hueso cera obsidiana marmol_aguja★ hielo cristal ladrillo_oscuro★`
Terreno (16 capas, índice fijo, 1024 c/u, además empaquetadas en tira vertical `terreno_{albedo,normal,orm}.png`): 0 suelo_bosque 1 pasto_tierra 2 sendero 3 barro 4 ceniza 5 roca 6 grava 7 adoquin 8 nieve 9 hielo_suelo 10 roca_helada 11 musgo 12 roca_volcanica 13 suelo_fungico 14 arena_cristal 15 losa_rota
VFX → `assets/textures/vfx/`: `humo llama(atlas 8x8 animado) chispa brillo anillo estela esquirla copo rayo grieta alma polvo runa_{fuego,hielo,electricidad,oscuridad,arcano,gravedad} ruido_rgba(512, 4 ruidos tileables) quemadura escarcha salpicadura telarana`

## Kit cripta/abismo → `assets/models/env/cripta/` (celda 4×4 m, muro 5 m alto × 0.6 m)
`muro muro_danado muro_arco_ciego muro_puerta(vano 2.4×3.2) pilar pilar_roto esquina piso_a piso_b piso_roto piso_runas escalera(4 m largo, sube 2 m) techo_boveda techo_plano arco_4m baranda reja puerta_hoja sarcofago sarcofago_tapa estatua_guardian estatua_llorona altar brasero antorcha candelabro velas cadena jaula estandarte escombros urna huesos calaveras libros estante cofre cofre_tapa portal circulo_piedra telarana columna_ritual trono losa_tumba`
## Kit aldea → `assets/models/env/aldea/`
Edificios completos (planta en m): `casa_a(7×6) casa_b(9×7) casa_c(6×6, 2 pisos) casa_jugador(10×8, interior real) taberna(14×10, interior real) herreria(9×7, abierta) capilla(8×12, interior real) torre_vigia establo`
Props: `pozo cerca cerca_puerta carro barril caja farol cartel yunque forja mesa silla cama estanteria baul mesa_alquimia mesa_encantamiento banco_hechizos tablon_misiones lena tienda fogata puente_madera puesto_mercado costal heno rueda olla herramientas escalera_mano`
## Kit ciudad → `assets/models/env/ciudad/`
`aguja_a aguja_b aguja_c(torres 40–90 m) edificio_a edificio_b edificio_c sede_orden sede_circulo sede_liga muralla muralla_torre puerta_ciudad puente_piedra(24 m) fuente farol_arcano escalinata plaza_monumento balcon toldo reja_ornamental`
## Kit ruinas → `assets/models/env/ruinas/`
`arco muro_a muro_b columna_a columna_b columna_caida torre escalinata menhir santuario(héroe, punto de reaparición) altar_antiguo fractura_marco piso_circular tumba_a tumba_b puerta_cripta(entrada monumental)`
## Naturaleza → `assets/models/nat/` (mallas `<nombre>_lod0/_lod1/_lod2`; lod2 = cruz de impostores)
`arbol_bosque_a/b/c arbol_muerto_a/b arbol_pantano_a/b pino_nevado_a/b arbusto_a/b helecho pasto_a pasto_b flor_a flor_b hongo_a/b/c(luz) hongo_gigante roca_a..f acantilado_a/b tronco_caido tocon raiz_a cristal_a/b/c(emisivo) cristal_gigante roca_flotante_a/b juncos nenufar enredadera estalagmita_a/b veta_mineral veta_cristal hierba_medicinal`
Presupuesto LOD0/LOD1: árbol 6k/1.5k tris, arbusto 800, roca 1.2k, pasto (mata) 40.
## Armas → `assets/models/armas/` (pivote en el agarre, hoja/astil hacia +Y, filo hacia −Z)
`espada_oxidada espada_hierro espada_runica espada_ceniza(legendaria) espada_abismo(mítica) baston_aprendiz baston_glacial baston_ceniza baston_vacio(legendario) varita_roble varita_cristal varita_tormenta arco_caza arco_tejo arco_espectral escudo_madera escudo_hierro escudo_runico escudo_custodio(legendario) flecha grimorio_mano orbe`
## Primera persona → `assets/models/fp/brazos.glb`
Dos brazos (antebrazo + mano con dedos), guante de cuero + brazal metálico con runa emisiva. Huesos por lado `.l/.r`: `antebrazo mano pulgar_1..3 indice_1..3 medio_1..3 anular_1..3 menique_1..3`. Animaciones de 1 cuadro (poses): `relajada agarre abierta punio conjuro cuerda varita escudo`.
## Personajes → `assets/models/chars/<id>.tscn`
Raíz Node3D con `AnimationPlayer` que contiene EXACTAMENTE nombres lógicos (`idle walk run attack_a attack_b attack_c cast cast_big summon hit stagger block death spawn taunt dodge` según arquetipo; NPC: `idle idle_b walk talk work sit cheer afraid`), `Skeleton3D`, `BoneAttachment3D` `mano_der`, `mano_izq`, y `Marker3D` `centro` y `boca_conjuro`. Texturas 2048 (jefes) o 1024–2048. LOD automático de Godot. Tris: común 8–14k, jefe 25–40k.
Rig humanoide común: huesos `root hips spine chest head upperarm lowerarm wrist hand handslot upperleg lowerleg foot toes` (`.l/.r`), MISMA orientación de reposo que KayKit (animaciones CC0) con proporción heroica (≈1.85 m).
Enemigos: `acechador`(bestia veloz, cuadrúpedo) `guardian`(pesado; núcleo débil brillante en la espalda) `hechicero` `invocador` `espectro` `esbirro_oseo`. Jefes: `custodio` (Custodio de Ceniza, 3.4 m) `madre_ecos` `coloso_prismatico` `gran_inquisidor` `primer_arcanista`. Aliado: `dragon`. Variantes regionales por textura/tinte: sufijo `_pantano _hielo _vacio`.
NPC: `anciana_ysra herrero_bram tabernera_lio mercader_tobias exploradora_nara guardia aldeano aldeana sacerdote_orden maga_circulo ingeniera_liga erudito`.
## Íconos → `assets/textures/iconos/<item_id>.png` 256², fondo transparente, render del modelo con luz de borde.

## Render (Forward+)
Tonemap AgX, exposición por región; glow suave (umbral 1.0); niebla volumétrica + niebla de altura; SSAO medio; sombras de contacto; oclusión multirebote. Emisivos de magia 3–8. Texturas importadas con compresión VRAM y mipmaps. Presupuesto en GTX 1650 Super a 1080p: < 2.5 M tris y < 2500 draw calls por cuadro, < 2.5 GB de VRAM, ≤ 4 luces omni con sombra a la vista.
