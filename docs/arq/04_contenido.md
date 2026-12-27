# 04 · Biblia de contenido (lo que manda; el detalle lo completa quien haga los datos)

## Historia
Veyra. Hace 900 años el Primer Arcanista empezó un hechizo que nunca terminó. **El Abismo no es un lugar: es ese hechizo, todavía lanzándose.** Vos no tenés magia… pero cuando tocás una fractura podés recombinar runas, porque sos una sílaba suelta de ese conjuro. Tono: sobrio, melancólico, con humor seco en la gente común. Diálogos de 1–3 frases, 2–4 opciones.

### Acto I — Despertar (niv. 1–10) · Valle de Ceniza · aldea **Rescoldo**
- `m1_despertar` Despertás en lo de Ysra. Tutorial por acciones: mirar/moverse, hablar, agarrar espada, golpear muñeco, esquivar, abrir cofre, equipar. Omitible.
- `m2_fractura` Investigar la fractura del bosque: 3 acechadores, tocar fractura → runas **fuego** + **proyectil** (= Chispa).
- `m3_runa` Recuperar la runa de **hielo** en las ruinas (guardián). Volver, usar banco de hechizos, forjar Proyectil de hielo y probarlo en el banco de pruebas.
- `m4_cripta` Entrar a la Cripta de la Fractura (cofre bifurcación: **encadenamiento**; sala élite: **área**).
- `m5_custodio` Derrotar al Custodio de Ceniza → **explosión** garantizada. Se abre el portal del Abismo. Siguen los encargos de Rescoldo (`v1`…`v12`).
- `e4_heraldo` Última de El Abismo: arranca sola con `v12_primero`. El grifo anida en los Altos del Pardo; al ganarlo se abre el paso a las Agujas (`paso_agujas`).
### Acto II — Las órdenes (10–35)
- `m6_agujas` Arranca con el grifo ganado; de acá en más nada manda de vuelta a El Abismo (`QuestPlaces.here`). Ciudad de las Agujas: conocer Orden del Sello (padre Aurelio), Círculo del Vacío (maga Selene), Liga de Artesanos (ingeniera Vera).
- `m7_ecos` Marjal de los Ecos: 3 ecos, jefa **Madre de los Ecos** → runa **oscuridad** + fragmento del Sello I.
- `m8_cristal` Cordillera de Cristal: afinar 3 cristales, jefe **Coloso Prismático** → fragmento II.
- `m9_ruptura` Decisión con aviso previo: a quién entregar los fragmentos. La orden contraria te enfrenta: jefe **Gran Inquisidor Voss** (o **Archimaga Selene** si elegiste al Sello).
### Acto III — El Abismo (35–60)
- `m10_descenso` estratos 1–2 · `m11_origen` estratos 3–4 (se revela el hechizo inconcluso) · `m12_arcanista` estrato 5, **El Primer Arcanista** · `m13_decision` **sellar / dominar / limitar** → 3 epílogos con cambios persistentes (cielo, diálogos, reglas del Abismo).
Fin de juego: profundidades infinitas, jefes alternativos, colecciones, desafío contrarreloj opcional.
### Secundarias
Valle: `s1_nara` rescatar exploradora (elige: runa **rayo** o anillo) · `s2_herramientas` de Bram (descuento + receta) · `s3_santuario` mudo (runa **persistencia** + pista de secreto) · `s4_materiales` para el invierno (elige recompensa) · `s5_luces` en el bosque (cueva: runa **gravedad**).
Marjal: `s6_voces`, `s7_alambique` (alquimia). Cordillera: `s8_eco_cristal` (afinación), `s9_expedicion`. Ciudad: `s10_orden_grietas`, `s11_circulo_muestras`, `s12_liga_ascensor`, contratos repetibles del tablón.
Otras runas del valle: **electricidad** (cima de la torre en tormenta), **arcano** y **escudo** (cueva-santuario), **absorción** (receta de encantamiento con 5 fragmentos). La runa de rayo, si no la elegís con Nara, aparece en venta de Tobías.

## El mundo te mira (idea original: sentir el poder)
Saludos y actitud de NPC según nivel (1–9 desdén/cariño, 10–24 respeto, 25–49 admiración, 50–74 temor, 75+ reverencia o huida), reputación y decisiones. Desde nivel 25, cazadores de la orden opuesta te emboscan en caminos.

## Escala de poder (hitos, `milestone`)
1 Chispa · 3 ranura E · 5 ranuras 1–4 aceptan hechizos · **10 Bola de fuego / Sobrecarga** (mantener = ×1.6) · 15 doble salto · **20 Muro** (áreas alzan muros, +30 %) · 30 planeo · **35 Definitiva: Lluvia de meteoritos** · **50 Definitiva: Forma elemental** (vuelo 12 s) · 60 Sobrecarga II · **75 Definitiva: Dragón** · 90 lanzamiento doble · **100 Definitiva: Tormenta devastadora**. Las definitivas toman el color, estado y sonido del elemento dominante. Tecla `definitiva`, se carga con daño.

## Hechizos
14 runas; 24 formas simples (modificador `ninguno`) + 96 combinaciones, todas con nombre propio y descripción corta. Diez iniciales: Chispa f.p.– · Bola de fuego f.p.exp · Muro ígneo f.a.per · Proyectil de hielo h.p.– · Zona glacial h.a.per · Hielo encadenado h.a.enc (30 maná, 4 s, 8 s recarga, 3 saltos, −25 % c/u) · Rayo e.r.– · Descarga en cadena e.r.enc · Escudo arcano a.e.abs · Pulso gravitatorio g.a.exp.
Comportamiento — proyectil: exp=estalla (3.5 m), enc=rebota ≤3, per=deja charco/estela, abs=roba vida/maná. rayo: exp=detona al final, enc=arcos, per=canalizado con marca, abs=drena. area: exp=nova instantánea, enc=pulsos que saltan, per=zona larga o muro, abs=zona que cura. escudo: exp=estalla al romper, enc=protege aliados/invocaciones y castiga al atacante, per=se regenera, abs=convierte daño en maná.
Elementos — fuego: quema (DoT que contagia) · hielo: enfría→congela · electricidad: +15 % daño recibido, micro-corte · oscuridad: maldice; al morir deja ánima aliada (máx. 3 + talentos) · arcano: ignora 30 % resistencia, marca · gravedad: atrae/empuja, frena proyectiles.

## Enemigos
Base ×5 + esbirro; variantes `_pantano`(veneno) `_hielo` `_vacio`; humanos `guardia_orden`, `adepto_circulo`. Afijos de élite: veloz, blindado, vampírico, explosivo, glacial, tormentoso, espejado, regenerador, comandante. Jefes según 02_arte. Custodio: fases 100/65/30 % exactas del GDD.

## Botín
Base ~60 objetos (10 ranuras), ~40 afijos, ≥ 21 legendarios con efecto que cambia una habilidad, 5 míticos (máx. 1 equipado, con restricción). Obligatorios: Anillo del Invierno, Bastón del Vacío, Guantes de la Tormenta. Colecciones (conjuntos de reliquias) con bonus. Rareza 55/30/13/1.9/0.1 por objeto ELEGIBLE; frecuencia: común 12 % suelta objeto, élite 1 seguro, jefe 3. Piedad: +0.5 pp legendario por expedición sin destacado.

## Estratos del Abismo
1 Galerías de Hueso · 2 Bosque Hondo (fúngico) · 3 Forja Dormida (lava, civilización perdida) · 4 Ciudad Invertida (hielo/gravedad) · 5 El Vacío (plataformas, dimensión). Luego ciclan con profundidad y escala. Modificadores de expedición (visibles antes de entrar): enemigos resistentes a fuego (+50 %, nunca inmunes), niebla arcana, élites adicionales, recompensas de hielo, suelo inestable, enjambre, gravedad baja, contrarreloj.

## Economía
Oro (servicios, comercio) · madera (talar) · mineral (vetas) · esencia arcana (élites, desmontar, fracturas) · fragmentos de runa (jefes, desmontar raros). Venta = 25 % de compra. Mercaderes rotan por día (semilla). Oficios 1–10, especialización: −25 % costo y +1 calidad. Bastón de aprendiz: 5 madera + 3 mineral + 2 esencia. Mejora glacial: bastón + 4 esencia + 1 fragmento de hielo. Durabilidad: baja con uso y muerte; reparar cuesta oro.
Casa: baúl, banco de hechizos, decoración y modo construcción en la parcela (grilla 1 m, piezas, validación de colisión, persistencia).
